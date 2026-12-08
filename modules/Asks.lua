local _, NS = ...
-- modules/Asks.lua — the messaging edge (design spec §9.2-§9.3): asks, offers and announces sent
-- through NS.Compat.ChatSender inside pcall, queued under a restriction, flushed when it lifts,
-- canceled by a click or when the looter leaves, and confirmed in chat.
--
-- THE SPLIT. modules/Messaging.lua is the pure core (templates, tokens, the length check, the
-- one-ask guard, the queue's state machine) and holds no state; this edge holds the one book, reads
-- the restriction tracker, the roster, the feed and the `messages.*` settings, sends, and reports
-- each result back to the core. The UI (DW-33) and auto-ask (DW-54) call Request, Press and Cancel;
-- the detail card's Edit message box (DW-32) reads Preview, which fills the template and sends nothing.
--
--   Request(kind, target, dropID, opts) -> state, reason
--     kind    "ask" | "offer" | "announce" | "askML"
--     target  a member's GUID, "Name-Realm" or bare name (the looter for an ask, the candidate for
--             an offer, the master looter for an askML); ignored for an announce, whose registry
--             target is "group"
--     dropID  the drop's id; for an askML the pending item's (NS.Pending.Get, kind `ml`), whose
--             ids are their own and may equal a feed drop's; Post my tradeables (DW-33,
--             NS.PostTradeables) files each of its lines under a key of its own instead,
--             `post:<n>:<i>`, which names no drop (no token context)
--     opts    { text = edited text (the edit-first popup), ctx = token overrides, pace = true to
--               queue it behind the flush's pacing (Post my tradeables' lines after the first, DW-6) }
--     state   "sent" | "queued" | "failed" | "refused"; reason says why for the last two
--
-- THE PIPELINE (spec §9.2). The recipient is resolved through the roster to its Name-Realm (not in
-- the group, yourself or offline is refused); the token context is built from the drop record; the
-- core guards, expands and checks the length; under a restriction (NS.Restrictions.CanSendChat) the
-- ask is queued, else sent at once: `ChatSender()(text, "WHISPER", nil, NameRealm)` in pcall, or
-- the announce channel for an announce (`messages.announceChannel`: `auto` is INSTANCE_CHAT, then
-- RAID, then PARTY; never SAY or YELL). A raise is a failure with its message as the reason, a
-- client without a sender fails `noApi`, an announce outside a group, or to a stored channel whose
-- group is missing, fails `noChannel` (a stored PARTY, RAID or INSTANCE_CHAT is never sent blind,
-- and a queued one is canceled once that group is gone); a failed ask may be retried.
--
-- THE MASTER-LOOT ASK (Forever port design §6, both clients). An `askML` whispers the master looter
-- for an item awaiting them (modules/PendingML.lua): its token context is the pending item's (your
-- gain as {mygain}, the master looter as {player}), and it is refused `noDrop` once the item no
-- longer awaits, `isML` when you are the master looter and `noUpgrade` when the item is neither an
-- upgrade nor a sidegrade for you. Sent, it marks the item asked (NS.Pending.NoteAskedML), which the
-- drop it turns into carries to History; a queued one is canceled when its item closes
-- (A.CancelFor). Auto-ask never sends it.
--
-- A SECRET MESSAGE (events-frames-taint-§11, DW-8): a request whose edited text or any token value
-- is secret is refused `secret` before the core sees it, so no message is built from a secret.
--
-- A COLLECTIBLE (issue #13) is feed-only: a request of any kind for a drop whose verdict for you is a
-- collection verdict (NS.Collectibles.IsFeedOnly) is refused `collectible`, Press included.
--
-- THE TRANSMOG ASK (design spec §4 transmog-known). An ask fills the template
-- NS.Messaging.AskTemplate picks for its drop: `ask` for an upgrade or sidegrade for you, else
-- `transmog` with `messages.transmogAsk` on and the drop's appearance not collected. It is still an
-- `ask`: one key per drop and looter, one history outcome, one button.
--
-- THE FLUSH. A RestrictionChanged that says chat may be sent, ENCOUNTER_END and
-- CHALLENGE_MODE_COMPLETED (each refreshing the restriction tracker first, since a lockdown can
-- lift with no event of its own) start a flush when something is queued: one ask at once, then one
-- every C.MESSAGE_FLUSH_INTERVAL seconds on a C_Timer, first in first out. A restriction that comes
-- back mid-flush stops it, and the rest wait for the next trigger. A request with `opts.pace` (Post
-- my tradeables' lines after its first, DW-6; events-frames-taint-§11's about one line a second) is
-- queued even when chat may be sent, and arms the same flush timer, so it goes
-- C.MESSAGE_FLUSH_INTERVAL seconds after the one before it, through the same queue and the same
-- stand-down; no timer of its own.
--
-- CANCEL. Press on a queued ask cancels it (its button clicked again); GROUP_ROSTER_UPDATE cancels
-- every ask queued to a member who left, and every queued announce once it has no channel (out of
-- a group, or out of the stored channel's kind of group).
--
-- CONFIRMATION (spec §9.3). One chat line per send through NS.Print ("Whispered Seta: [item]"); a
-- failure is logged under the MSG debug tag with its reason. AskStateChanged(dropID, state, kind,
-- target, reason) is sent on every move: queued, sent, failed, and "ready" after a cancel (reason
-- `canceled` or `left`).
--
-- TEST MODE (spec §11.6). In test mode, and for a test drop, nothing is sent: the text is printed
-- instead, the ask is marked sent, and no restriction queues it. The recipient is not looked up.
--
-- Stood down, a request is refused (`disabled`), the flush timer is canceled and every queued ask
-- is dropped: no trigger reaches it while down. The registry of sent asks is kept for the session.

NS.Asks = NS.Asks or {}
local A = NS.Asks
local M = NS.Messaging
local C = NS.Constants
local L = NS.L
local State = NS.State

local TAG = "MSG"

--- The registry target of an announce: one per drop, whatever the channel.
A.GROUP = "group"

A.FLUSH_INTERVAL = C.MESSAGE_FLUSH_INTERVAL

-- The channels an announce may name; SAY and YELL need a hardware event and are never used.
local CHANNELS = { INSTANCE_CHAT = true, RAID = true, PARTY = true }

local flushTimer
local scheduleNext   -- the flush's next step armed (defined with the flush, below)

local function stoodDown()
    return NS.IsStoodDown ~= nil and NS.IsStoodDown()
end

local function now() return GetTime() end

local function store()
    local s = State.asks
    if not s then
        s = { book = M.NewBook(), sent = 0, failed = 0, refused = 0, flushes = 0 }
        State.asks = s
    end
    return s
end

local function plainString(v)
    if NS.Compat.IsSecret(v) or type(v) ~= "string" or v == "" then return nil end
    return v
end

local function shortName(name)
    return name:match("^([^%-]+)") or name
end

-- ── settings ────────────────────────────────────────────────────────────────────────────────

--- The `messages.*` settings the edge reads, through the schema seam (NS.Setting):
--- { oneAsk, templates (each of C.MESSAGE_TEMPLATES), announceChannel, transmogAsk }.
--- @return table
function A.Settings()
    local templates = {}
    for _, name in ipairs(C.MESSAGE_TEMPLATES) do templates[name] = NS.Setting("messages.templates." .. name) end
    local channel = NS.Setting("messages.announceChannel")
    return {
        oneAsk = NS.Setting("messages.oneAsk") ~= false,
        templates = templates,
        announceChannel = CHANNELS[channel] and channel or "auto",
        -- Retail's alone (Forever port design §4.4): WoW Forever has no transmog, so no opt-in row.
        transmogAsk = C.FEATURE.transmog and NS.Setting("messages.transmogAsk") == true,
    }
end

--- The template a request for `kind` on drop record `rec` fills: an ask's is
--- NS.Messaging.AskTemplate's pick (`ask` when it picks none), any other kind's its own.
--- @param kind string
--- @param rec table|nil
--- @return string
function A.TemplateFor(kind, rec)
    if kind ~= "ask" then return kind end
    return M.AskTemplate(rec, A.Settings().transmogAsk) or "ask"
end

-- Whether you are in the kind of group a stored channel posts to.
local HAS = {
    INSTANCE_CHAT = function(Compat) return Compat.InGroup(Compat.InstanceGroupCategory()) end,
    RAID = function(Compat) return Compat.InRaid() end,
    PARTY = function(Compat) return Compat.InGroup() end,
}

--- The channel an announce goes to now: the stored one when it names a channel and you are in
--- that kind of group, else nil; or (auto) INSTANCE_CHAT in an instance group, then RAID, then
--- PARTY. Nil outside a group.
--- @return string|nil
function A.AnnounceChannel()
    local want, Compat = A.Settings().announceChannel, NS.Compat
    if want ~= "auto" then
        local has = HAS[want]
        return (has and has(Compat)) and want or nil
    end
    if Compat.InGroup(Compat.InstanceGroupCategory()) then return "INSTANCE_CHAT" end
    if Compat.InRaid() then return "RAID" end
    if Compat.InGroup() then return "PARTY" end
    return nil
end

-- ── the recipient and the tokens ────────────────────────────────────────────────────────────

local function isTest(rec)
    return State.testMode == true or (rec ~= nil and rec.test == true)
end

-- The record a request is filed against: an askML's pending item, any other kind's feed drop.
local function recordOf(kind, id)
    if id == nil then return nil end
    if kind == "askML" then return NS.Pending.Get(id) end
    return NS.LootFeed.Get(id)
end

-- The verdicts for you a master-loot ask is offered for.
local USEFUL = { upgrade = true, sidegrade = true }

-- Why a master-loot ask for pending item `rec` is refused, or nil: the item no longer awaits the
-- master looter, you are the master looter (read live), or it is no upgrade or sidegrade for you.
local function mlRefusal(rec)
    if not (rec and rec.kind == "ml" and rec.state == "awaiting") then return "noDrop" end
    local lm = not rec.test and NS.Compat.LootMethod() or nil
    if lm and lm.isML then return "isML" end
    local v = type(rec.me) == "table" and rec.me.verdict or nil
    if not USEFUL[v] then return "noUpgrade" end
    return nil
end

-- The whisper goes to the member's fullName (modules/Roster.lua): `Name-Realm` on Retail, the whole
-- name "First Surname" on WoW Forever (forever-quirks-§4), never split and never given a realm.
local function whisperRecipient(target)
    local m = NS.Roster.Resolve(target)
    if not (m and m.fullName) then return nil, "notInGroup" end
    if m.isPlayer then return nil, "self" end
    if m.online == false then return nil, "offline" end
    return { key = m.fullName, name = m.name, guid = m.guid }
end

-- Who an ask goes to: { key (the registry target), name, guid }, or nil and the refusal reason.
local function recipient(kind, target, test)
    if kind == "announce" then return { key = A.GROUP } end
    local plain = plainString(target)
    if not plain then return nil, "noTarget" end
    if test then return { key = plain, name = shortName(plain) } end
    return whisperRecipient(plain)
end

local function intoEmptySlot(eval)
    for _, r in ipairs(type(eval.reasons) == "table" and eval.reasons or {}) do
        if type(r) == "table" and r.key == "emptySlot" then return true end
    end
    return false
end

-- A verdict's item-level gain: its ilvlDelta, or for an upgrade into an empty slot (no baseline, so
-- no delta) the words `an empty-slot upgrade`, never the drop's item level, which is no gain;
-- Messaging.Expand drops the template's `+` before a worded gain, so `+{mygain}` never reads `+?`.
-- A main `cantUse` with an off-spec gain reads the off-spec result (NS.OffSpec.EvalFor,
-- feedback-19 spec §2), so the off-spec ask's `+{mygain}` is the off-spec difference.
-- A score-led upgrade (WoW Forever's scoreFirst verdict, `led = "score"`, Forever port design §4.5)
-- with no item-level gain reads `a score upgrade`, so a lower item level is never whispered `+-3`.
local function gainOf(eval)
    eval = NS.OffSpec.EvalFor(eval)
    if type(eval) ~= "table" then return nil end
    local d = eval.ilvlDelta
    if type(d) == "number" and d == d then
        if d <= 0 and eval.led == "score" and eval.verdict == "upgrade" then return L["a score upgrade"] end
        return d
    end
    if intoEmptySlot(eval) then return L["an empty-slot upgrade"] end
    return nil
end

-- The slot's localized name: the client's INVTYPE_* GlobalString, else nil.
local function slotText(equipLoc)
    local key = plainString(equipLoc)
    return key and plainString(NS.Compat.GlobalString(key)) or nil
end

-- The verdict whose gain is {gain}: the looter's for an ask, the candidate's for an offer; none
-- for a master-loot ask (the master looter gains nothing).
local function theirEval(kind, rec, who)
    if kind == "askML" then return nil end
    if kind ~= "offer" then return rec.them end
    local c = who.guid and type(rec.candidates) == "table" and rec.candidates[who.guid] or nil
    return c and c.eval
end

local function dropContext(ctx, kind, rec, who)
    local f = type(rec.facts) == "table" and rec.facts or {}
    ctx.item, ctx.ilvl, ctx.slot = rec.link, f.ilvl, slotText(f.equipLoc)
    ctx.track = type(f.track) == "table" and f.track.name or nil
    ctx.gain, ctx.mygain = gainOf(theirEval(kind, rec, who)), gainOf(rec.me)
end

-- The token values of spec §9.1, from the drop record, with `extra` laid over them.
local function context(kind, rec, who, extra)
    local ctx = { player = who.name }
    if rec then dropContext(ctx, kind, rec, who) end
    if type(extra) == "table" then
        for k, v in pairs(extra) do ctx[k] = v end
    end
    return ctx
end

--- The token values a request for `kind` fills its template from: the drop record's, for `who`
--- ({ name, guid }; for an offer the candidate whose gain is {gain}). Reads nothing else and sends
--- nothing; the Messages page's preview (settings/PageEditors.lua) writes its sample through it.
--- @param kind string
--- @param rec table|nil
--- @param who table|nil
--- @return table
function A.TokenContext(kind, rec, who)
    return context(kind, type(rec) == "table" and rec or nil, type(who) == "table" and who or {})
end

-- ── sending ─────────────────────────────────────────────────────────────────────────────────

local function changed(a, state, reason)
    NS.addon:SendMessage(NS.MSG.ASK_STATE_CHANGED, a.dropID, state or a.state, a.kind, a.target,
        reason or a.reason)
end

-- A raise's message as a reason; a secret or non-string one reads "error".
local function errorText(err)
    if NS.Compat.IsSecret(err) then return "error" end
    if type(err) == "string" and err ~= "" then return err end
    return "error"
end

-- The chat type and the whisper target of an ask, or nil when an announce has no channel.
local function route(a)
    if a.kind ~= "announce" then return "WHISPER", a.target end
    return A.AnnounceChannel(), nil
end

-- One send through the chat sender, in pcall. Answers ok and the chat type, or false and why.
local function send(a)
    local chatType, to = route(a)
    if not chatType then return false, "noChannel" end
    local sender = NS.Compat.ChatSender()
    if not sender then return false, "noApi" end
    local ok, err = pcall(sender, a.text, chatType, nil, to)
    if not ok then return false, errorText(err) end
    return true, chatType
end

-- A failed send's reason in words (DW-1): the two the edge names itself, then everything else (a
-- sender's raise, already reduced to its message by errorText) as the game's refusal.
local FAILURE = { noApi = L["This client cannot send chat."] }

--- A failed send's reason (NS.Asks.Request's `failed` reason, the book's `reason`) in words, for
--- the press's chat line and the Retry tooltip. `noChannel` is worded per case: in a group whose
--- kind the stored `messages.announceChannel` does not post to, it names that channel; else you
--- are not in a group. `noApi` is the client's; any other reason, a raw Lua error included, reads
--- as the game's refusal, so no internal key or file path reaches the player. The raw reason stays
--- in the MSG debug log (fail()).
--- @param reason string|nil
--- @return string
function A.FailureText(reason)
    if reason == "noChannel" then
        local want = A.Settings().announceChannel
        if CHANNELS[want] and NS.Compat.InGroup() then
            local label = plainString(NS.Compat.GlobalString(want)) or want
            return L["Your announce channel, %s, does not match your group."]:format(label)
        end
        return L["You are not in a group, so there is no channel to post in."]
    end
    return FAILURE[reason] or L["The game refused the message."]
end

local function itemOf(a)
    local rec = recordOf(a.kind, a.dropID)
    return rec and plainString(rec.link) or a.text
end

-- The confirmation line of spec §9.3.
local function confirm(a, chatType)
    if a.test then return NS.Print(L["Test mode, not sent: %s"]:format(a.text)) end
    if chatType == "WHISPER" then
        return NS.Print(L["Whispered %s: %s"]:format(shortName(a.target), itemOf(a)))
    end
    local label = plainString(NS.Compat.GlobalString(chatType)) or chatType
    NS.Print(L["Announced in %s: %s"]:format(label, itemOf(a)))
end

local function succeed(a, chatType)
    local s = store()
    M.MarkSent(s.book, a.key, now())
    s.sent = s.sent + 1
    NS.Debug(TAG, "sent %s to %s (%s), drop %s", a.kind, a.target, tostring(chatType), tostring(a.dropID))
    if a.kind == "askML" then NS.Pending.NoteAskedML(a.dropID) end
    confirm(a, chatType)
end

local function fail(a, reason)
    local s = store()
    M.MarkFailed(s.book, a.key, reason)
    s.failed = s.failed + 1
    NS.Debug(TAG, "send failed: %s to %s, drop %s: %s", a.kind, a.target, tostring(a.dropID), reason)
end

-- Sends one ready ask (a test ask is printed instead), reports the result to the core and on the bus.
local function deliver(a)
    local ok, detail = true, "test"
    if not a.test then ok, detail = send(a) end
    if ok then succeed(a, detail) else fail(a, detail) end
    changed(a)
end

-- ── requests ────────────────────────────────────────────────────────────────────────────────

local function refused(reason, length)
    local s = store()
    s.refused = s.refused + 1
    NS.Debug(TAG, "refused: %s%s", tostring(reason), length and (" (" .. length .. " bytes)") or "")
    return "refused", reason
end

-- Whether a message would be built from a secret value (events-frames-taint-§11, DW-8): the edited
-- text, or any token value. The core reads neither as text (a secret text is not a plain string,
-- so the template would go in its place; a secret token would expand to words), so it is refused
-- here, before the core measures or files anything.
local function carriesSecret(req)
    if NS.Compat.IsSecret(req.text) then return true end
    for _, v in pairs(req.ctx) do
        if NS.Compat.IsSecret(v) then return true end
    end
    return false
end

local function coreOpts(test, pace)
    local cfg = A.Settings()
    return { canSend = test or (not pace and NS.Restrictions.CanSendChat()), oneAsk = cfg.oneAsk,
        templates = cfg.templates, now = now() }
end

-- The core's answer acted on: a queued ask announced, a ready one sent.
local function act(res, test, pace)
    if res.action == "refuse" then return refused(res.reason, res.length) end
    local a = res.ask
    a.test = test
    if res.action == "queue" then
        NS.Debug(TAG, "queued %s to %s, drop %s (%s)", a.kind, a.target, tostring(a.dropID),
            pace and "paced" or tostring(NS.Restrictions.ActiveReason()))
        changed(a)
        -- Paced (DW-6): the flush timer takes it one interval after the send before it; under a
        -- restriction it waits for the lift's flush as any queued ask does.
        if pace and not flushTimer and NS.Restrictions.CanSendChat() then scheduleNext() end
        return "queued"
    end
    deliver(a)
    return a.state, a.reason
end

--- Ask, offer or announce (design spec §9.2 steps 1-4). See the header for the arguments.
--- @return string state  "sent" | "queued" | "failed" | "refused"
--- @return string|nil reason
function A.Request(kind, target, dropID, opts)
    if stoodDown() then return refused("disabled") end
    opts = type(opts) == "table" and opts or {}
    local rec = recordOf(kind, dropID)
    local mlWhy = kind == "askML" and mlRefusal(rec)
    if mlWhy then return refused(mlWhy) end
    if NS.Collectibles.IsFeedOnly(rec) then return refused("collectible") end
    local test = isTest(rec)
    local who, why = recipient(kind, target, test)
    if not who then return refused(why) end
    local req = { kind = kind, target = who.key, dropID = dropID, text = opts.text,
        template = A.TemplateFor(kind, rec), ctx = context(kind, rec, who, opts.ctx) }
    if carriesSecret(req) then return refused("secret") end
    return act(M.Request(store().book, req, coreOpts(test, opts.pace == true)), test, opts.pace == true)
end

--- What a request would send (the detail card's Edit message box): the template for `kind`,
--- filled in from the drop record for `target`, as NS.Messaging.Preview answers it ({ text,
--- length, tooLong, unknown, missing }). Sends nothing and files nothing. Nil and the refusal
--- reason for a recipient or a feed-only collectible Request would refuse, or while stood down.
--- @return table|nil preview
--- @return string|nil reason
function A.Preview(kind, target, dropID, opts)
    if stoodDown() then return nil, "disabled" end
    opts = type(opts) == "table" and opts or {}
    local rec = recordOf(kind, dropID)
    local mlWhy = kind == "askML" and mlRefusal(rec)
    if mlWhy then return nil, mlWhy end
    if NS.Collectibles.IsFeedOnly(rec) then return nil, "collectible" end   -- as A.Request (F-004)
    local who, why = recipient(kind, target, isTest(rec))
    if not who then return nil, why end
    return M.Preview(M.Template(A.TemplateFor(kind, rec), A.Settings().templates), context(kind, rec, who, opts.ctx))
end

-- The registry target a request for `target` was filed under: the target itself when an ask is
-- filed under it, else the member's Name-Realm.
local function filedTarget(kind, target, dropID)
    if kind == "announce" then return A.GROUP end
    local plain = plainString(target)
    if not plain then return nil end
    if store().book.asks[M.Key(kind, plain, dropID)] then return plain end
    local m = NS.Roster.Resolve(plain)
    return m and m.fullName or plain
end

--- The state of one ask ("ready" when never asked, or canceled) and its reason.
--- @return string state
--- @return string|nil reason
function A.StateOf(kind, target, dropID)
    local key = filedTarget(kind, target, dropID)
    if not key then return "ready" end
    return M.StateOf(store().book, kind, key, dropID)
end

--- The furthest state any `kind` ask for drop `dropID` has reached, whoever it went to
--- (Messaging.FurthestState): `sent`, `queued`, `failed` or `ready`.
--- @param kind string
--- @param dropID any
--- @return string
function A.FurthestStateOf(kind, dropID)
    return M.FurthestState(store().book, kind, dropID)
end

--- Cancel a queued ask (spec §9.2 step 6). Answers true when one was queued.
--- @return boolean
function A.Cancel(kind, target, dropID)
    local key = filedTarget(kind, target, dropID)
    local a = key and M.Cancel(store().book, M.Key(kind, key, dropID))
    if not a then return false end
    NS.Debug(TAG, "canceled %s to %s, drop %s", a.kind, a.target, tostring(a.dropID))
    changed(a, "ready", "canceled")
    return true
end

--- Cancel every queued `kind` ask for `dropID`, whoever it goes to (a master-loot item assigned or
--- expired before its queued ask went out). Answers how many were canceled.
--- @param kind string
--- @param dropID any
--- @return number
function A.CancelFor(kind, dropID)
    local book, n = store().book, 0
    for _, a in ipairs(A.Queued()) do
        if a.kind == kind and a.dropID == dropID and M.Cancel(book, a.key) then
            n = n + 1
            NS.Debug(TAG, "canceled %s to %s, drop %s: its item closed", a.kind, a.target, tostring(a.dropID))
            changed(a, "ready", "closed")
        end
    end
    return n
end

--- The ask button: a queued ask is canceled, anything else requested.
--- @return string state
--- @return string|nil reason
function A.Press(kind, target, dropID, opts)
    if A.StateOf(kind, target, dropID) == "queued" then
        A.Cancel(kind, target, dropID)
        return "ready", "canceled"
    end
    return A.Request(kind, target, dropID, opts)
end

-- ── the flush ───────────────────────────────────────────────────────────────────────────────

local function queuedCount()
    return M.Counts(store().book).queued
end

local flushStep

scheduleNext = function()
    if queuedCount() > 0 then flushTimer = C_Timer.NewTimer(A.FLUSH_INTERVAL, flushStep) end
end

-- One queued ask sent, the next one scheduled; stops while chat is restricted again.
flushStep = function()
    flushTimer = nil
    if stoodDown() or not NS.Restrictions.CanSendChat() then return end
    local a = M.Dequeue(store().book)
    if not a then return end
    deliver(a)
    scheduleNext()
end

--- Start a flush for `trigger` (C.MESSAGE_FLUSH_TRIGGERS) when chat may be sent and something is
--- queued. A flush in progress carries on. Answers true when one started.
--- @param trigger string
--- @return boolean
function A.Flush(trigger)
    if stoodDown() or flushTimer then return false end
    local s = store()
    if not M.ShouldFlush(s.book, trigger, NS.Restrictions.CanSendChat()) then return false end
    s.flushes = s.flushes + 1
    NS.Debug(TAG, "flush (%s): %d queued", tostring(trigger), queuedCount())
    flushStep()
    return true
end

--- Whether a flush is waiting for its next send.
--- @return boolean
function A.IsFlushing()
    return flushTimer ~= nil
end

-- ── the roster ──────────────────────────────────────────────────────────────────────────────

-- The distinct targets with a queued ask, in queue order.
local function queuedTargets(book)
    local out, seen = {}, {}
    for _, key in ipairs(book.queue) do
        local a = book.asks[key]
        if a and a.state == "queued" and not seen[a.target] then
            seen[a.target] = true
            out[#out + 1] = a
        end
    end
    return out
end

local function gone(a)
    if a.test then return false end
    if a.target == A.GROUP then
        local WO = NS.WindowOwn   -- the last other player gone (DW-07): nobody left to read it
        return A.AnnounceChannel() == nil or (WO ~= nil and WO.Alone() == true)
    end
    return NS.Roster.Resolve(a.target) == nil
end

--- GROUP_ROSTER_UPDATE: every ask queued to a member who left is canceled (spec §9.2 step 6), and
--- every queued announce once it has no channel (A.AnnounceChannel nil: out of a group, or out of
--- the stored channel's kind of group) or no other player is in the group to read it
--- (NS.WindowOwn.Alone, DW-07). A test ask is never canceled here. Answers how many were canceled.
--- @return number
function A.OnRosterChanged()
    local book, n = store().book, 0
    for _, first in ipairs(queuedTargets(book)) do
        if gone(first) then
            for _, a in ipairs(M.CancelTarget(book, first.target)) do
                n = n + 1
                NS.Debug(TAG, "canceled %s to %s, drop %s: left the group", a.kind, a.target, tostring(a.dropID))
                changed(a, "ready", "left")
            end
        end
    end
    return n
end

--- Cancel every queued ask, each told on the bus as `ready` with reason `why` (the simulator's
--- stop: nothing it queued may go out once it has ended). Answers how many were canceled.
--- @param why string
--- @return number
function A.CancelQueued(why)
    local book, n = store().book, 0
    for _, a in ipairs(A.Queued()) do
        if M.Cancel(book, a.key) then
            n = n + 1
            NS.Debug(TAG, "canceled %s to %s, drop %s: %s", a.kind, a.target, tostring(a.dropID), tostring(why))
            changed(a, "ready", why)
        end
    end
    return n
end

-- ── diagnostics ─────────────────────────────────────────────────────────────────────────────

--- Diagnostics: the registry by state ({ asks, ready, queued, sent, failed }) plus the edge's
--- counts (sends, failures, refusals, flushes) and whether a flush is in progress.
--- @return table
function A.Stats()
    local s = store()
    local c = M.Counts(s.book)
    c.sends, c.failures, c.refusals, c.flushes = s.sent, s.failed, s.refused, s.flushes
    c.flushing = flushTimer ~= nil
    return c
end

--- Every queued ask, first in first out. Read them, never write them.
--- @return table
function A.Queued()
    local book, out = store().book, {}
    for _, key in ipairs(book.queue) do
        local a = book.asks[key]
        if a and a.state == "queued" then out[#out + 1] = a end
    end
    return out
end

-- ── events, messages and the lifecycle ──────────────────────────────────────────────────────

-- ENCOUNTER_END and CHALLENGE_MODE_COMPLETED are shared with the feed and the situation edge, and
-- GROUP_ROSTER_UPDATE with the roster, whose row comes first so it is fresh here
-- (core/DropWatcher.lua's dispatcher). A key's completion is Retail's alone (Forever port design
-- §4.4, C.MESSAGE_FLUSH_TRIGGERS).
NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { "ENCOUNTER_END", "OnAskFlushEvent" }
NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { "CHALLENGE_MODE_COMPLETED", "OnAskFlushEvent", clients = { "retail" } }
NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { "GROUP_ROSTER_UPDATE", "OnAskRosterEvent" }

function NS.addon.OnAskFlushEvent(_, event)
    NS.Restrictions.Refresh(event)
    A.Flush(event)
end

function NS.addon.OnAskRosterEvent()
    A.OnRosterChanged()
end

-- The RestrictionChanged receiver: tracked, so the stand-down takes it down and the stand-up
-- replays it. Without the bus library it is a bare target, unregistered here instead
-- (NS.Bus.tracked, core/Bus.lua's answer, says which).
local target = NS.Bus:NewTarget()

local function listen()
    if not target then return end
    target:RegisterMessage(NS.MSG.RESTRICTION_CHANGED, function(_, _, canSendChat)
        if canSendChat == true then A.Flush("restrictionLifted") end
    end)
end
listen()

-- Every queued ask dropped, quietly: the bus is already down.
local function dropQueued()
    local book = store().book
    local n = 0
    for _, a in ipairs(A.Queued()) do
        if M.Cancel(book, a.key) then n = n + 1 end
    end
    if n > 0 then NS.Debug(TAG, "stand-down: %d queued asks dropped", n) end
end

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    if flushTimer then flushTimer:Cancel() end
    flushTimer = nil
    dropQueued()
    if target and not NS.Bus.tracked then target:UnregisterAllMessages() end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end
