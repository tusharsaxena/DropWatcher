local _, NS = ...
-- modules/Diagnostics.lua — the addon's sections of `/dw diagnostics` (debug-logging-§14).
--
-- Sections only: the markers, the identity header's library half, the per-section pcall, the cap
-- and the Add loop are LibKa0s-DebugLog-1.0's. Every section READS state and never acts: no hold,
-- no event, no timer, safe in combat and while stood down. `out:add` formats %s-only and runs every
-- argument through safeToString, so raw values are passed, never pre-built strings. Every section
-- of design spec §13 is here: State, Feed, Inspect, Gear, Trade, Scoring and Messaging (and, from
-- ui spec §0, one Drops line per drop), beside the standard's identity, settings, registration
-- and integrations, and the simulator's (simulator spec §6). The Feed section's `collect:` lines
-- name the item kinds that are on and the item lists' sizes, and each drop line its kind (issue #13).

NS.Diagnostics = NS.Diagnostics or {}

local TAG = "Diag"

local function stoodDown() return NS.IsStoodDown and NS.IsStoodDown() or false end

local function read(fn, ...)
    if type(fn) ~= "function" then return "unavailable" end
    local ok, v = pcall(fn, ...)
    if not ok then return "unreadable" end
    return v
end

-- The report runs after OnInitialize, so the db exists; a section that raises costs one line
-- (the library pcalls each section).
local function identity(out)
    local db = NS.addon.db
    out:add(TAG, "schema stored=%s code=%s", db.global.schemaVersion, NS.SCHEMA_VERSION)
    out:add(TAG, "profile=%s", db:GetCurrentProfile())
    out:add(TAG, "enabled=%s stoodDown=%s", db.profile.enabled, stoodDown())
    out:joined(TAG, "holds", NS.Lifecycle:Holds())
end

local function settings(out)
    local S = NS.SchemaRuntime
    local Settings = NS.addon and NS.addon.Settings
    out:nonDefaults(Settings and Settings.Schema, function(row) return S.Get(row.path) end, nil, nil,
        { always = { "enabled" } })
end

local function profile()
    local db = NS.addon and NS.addon.db
    return db and db.profile or {}
end

-- Design spec §13's State section: the one line that answers "is it on, where am I, can it talk".
-- The situation is classified live (the classifier's edge only reads); the rest is stored state.
local function state(out)
    local p = profile()
    local key = read(function() return NS.Situations.Classify(NS.Situations.ReadInputs()) end)
    local snap = NS.Restrictions.Snapshot()
    out:add(TAG, "state: enabled=%s situation=%s testMode=%s restriction=%s queuedSends=%s",
        p.enabled ~= false, key, NS.State.testMode == true, snap.reason or "none", NS.Asks.Stats().queued)
end

-- window()'s compact-layout lines: the mode, the run, the fit and each mode's stored geometry.
local function windowCompact(out, State)
    local WC = NS.WindowCompact
    out:add(TAG, "window: layout=%s stored=%s run=%s compactInRuns=%s", read(WC.Mode), read(WC.StoredMode),
        State.compactRun and tostring(State.compactRun.key) or "none", NS.Setting("window.compactInRuns"))
    out:add(TAG, "window: compactFit=%s fitting=%s fitted=%s", NS.Setting("window.compactFit"), read(WC.Fitting),
        WC.FittedHeight() or "none")
    for _, mode in ipairs(WC.MODES) do
        local mg = WC.Geometry(mode)
        out:joined(TAG, "window: " .. mode .. " point", type(mg.point) == "table" and mg.point or { "default" })
        out:add(TAG, "window: %s size=%sx%s", mode, mg.width or "default", mg.height or "default")
    end
end

-- window()'s toast lines: the toast's switch, its anchor, its stack and what it holds.
local function windowToast(out)
    local t = NS.Toast.Stats()
    out:add(TAG, "toast: enabled=%s built=%s shown=%s drop=%s waiting=%s held=%s", NS.Setting("toast.enabled"),
        t.built, t.shown, t.dropId or "none", t.waiting, t.held)
    out:joined(TAG, "toast: point", type(t.point) == "table" and t.point or { "default" })
    out:add(TAG, "toast: stack=%s grow=%s visible=%d", t.stack, t.grow, #t.visible)
    if #t.visible > 0 then out:joined(TAG, "toast: on screen", t.visible) end
    if t.waiting > 0 then out:joined(TAG, "toast: queue", t.queue) end
end

-- The window's show decision and its inputs, so "why is the window not showing" is one read.
local function window(out)
    local W, State, p = NS.Window, NS.State, profile()
    out:add(TAG, "window: built=%s shown=%s shouldShow=%s", W.Frame() ~= nil, read(W.IsShown),
        read(W.ShouldShow))
    out:add(TAG, "window: open=%s testMode=%s visibility=%s locked=%s", State.windowOpen,
        State.testMode, p.visibility, p.locked)
    local g = type(p.window) == "table" and p.window or {}
    windowCompact(out, State)
    out:add(TAG, "window: tab=%s minimized=%s new=%s", read(W.ActiveTab), g.minimized == true, read(W.NewCount))
    windowToast(out)
end

-- The situation's two input lines, per client (clients-§4, as settings/SlashVerbs.lua's
-- INPUT_LINES): WoW Forever has no keystone, delve or follower dungeon to name.
local INPUT_LINES = {
    retail = function(out, i)
        out:add(TAG, "situation inputs: inInstance=%s type=%s difficulty=%s challengeMode=%s",
            i.inInstance, i.instanceType, i.difficultyID or "none", i.isChallengeModeActive)
        out:add(TAG, "situation inputs: delve=%s follower=%s group=%s raid=%s pvp=%s", i.isDelve,
            i.isFollowerDungeon, i.inGroup, i.inRaid, i.isPvP)
    end,
    forever = function(out, i)
        out:add(TAG, "situation inputs: inInstance=%s type=%s difficulty=%s",
            i.inInstance, i.instanceType, i.difficultyID or "none")
        out:add(TAG, "situation inputs: group=%s raid=%s pvp=%s", i.inGroup, i.inRaid, i.isPvP)
    end,
}
local inputLines = INPUT_LINES[NS.Compat.ClientKey() == "forever" and "forever" or "retail"]

-- Where the addon thinks the player is, the inputs it read and that situation's settings
-- (design spec §6.1, §13). The inputs are read live: the classifier's edge only reads.
local function situation(out)
    local Sit = NS.Situations
    local i = Sit.ReadInputs()
    local key = Sit.Classify(i)
    local s = Sit.Settings(key)
    out:add(TAG, "situation: %s (last announced %s) track=%s autoOpen=%s quality=%s", key,
        NS.State.situation or "none", s.track, s.autoOpen, s.quality or "global")
    inputLines(out, i)
end

-- What the restrictions allow now, every reason in effect (sorted, the Map type included) and
-- what was last announced (design spec §4, §13). Read live: the tracker only reads.
local function restrictions(out)
    local Rs = NS.Restrictions
    local snap = Rs.Snapshot()
    out:add(TAG, "restrictions: reason=%s canSendChat=%s canInspect=%s canTrade=%s",
        snap.reason or "none", snap.canSendChat, snap.canInspect, snap.canTrade)
    local active = {}
    for reason in pairs(Rs.ActiveSet()) do active[#active + 1] = reason end
    table.sort(active)
    out:joined(TAG, "restrictions: active", active)
    out:add(TAG, "restrictions: last announced %s", NS.State.restrictionSignature or "none")
end

-- The group as the roster last read it (design spec §4): stored state only, so the report never
-- triggers the roster's lazy read. One line per member.
local function roster(out)
    local r = NS.State.roster
    if not r then return out:add(TAG, "roster: not read yet") end
    out:add(TAG, "roster: %s members", #r.list)
    for _, m in ipairs(r.list) do
        out:add(TAG, "roster: %s unit=%s class=%s online=%s spec=%s player=%s", m.fullName or "?",
            m.unit, m.classFile or "?", m.online, m.specID or "unknown", m.isPlayer)
    end
end

-- The inspect broker (design spec §8, §13): the queue's length, the job in flight, whether it is
-- parked and the spacing left, then one line per entry with its status, reason, spec, slots read
-- and age. Stored state only.
local function inspect(out)
    local s = NS.State.inspect
    if not s then return out:add(TAG, "inspect: nothing asked yet") end
    local q = NS.Inspect.QueueState()
    out:add(TAG, "inspect: queued=%s inFlight=%s parked=%s spacingLeft=%s", q.queued,
        q.inFlight or "none", q.parked, ("%.1f"):format(q.spacingLeft))
    local r = NS.State.roster
    for guid, e in pairs(s.entries) do
        local m = r and r.byGUID[guid]
        out:add(TAG, "inspect: %s status=%s reason=%s spec=%s slots=%s age=%ss stale=%s",
            m and m.fullName or guid, e.status, e.reason or "none", e.specID or "unknown", e.worn or 0,
            e.at and math.floor(GetTime() - e.at) or "never", e.stale == true)
    end
end

-- Inventory slot id -> its C.SLOT name, for the gear lines.
local function slotNames()
    local names = {}
    for name, id in pairs(NS.Constants.SLOT) do names[id] = name end
    return names
end

-- One worn slot as the gear line shows it: the level and quality, "empty" or "loading".
local function wornText(e)
    if e == false then return "empty" end
    if e == nil then return "loading" end
    return ("ilvl=%s quality=%s"):format(tostring(e.ilvl), tostring(e.quality))
end

-- The player's gear snapshot as last read (design spec §4, §13): stored state only, so the report
-- never triggers the snapshot's lazy read. One line per slot, with the owned best when it is not
-- the worn item.
local function gear(out)
    local s = NS.State.gear
    if not s then return out:add(TAG, "gear: not read yet") end
    out:add(TAG, "gear: class=%s spec=%s dualWield=%s titanGrip=%s loading=%s tree=%s level=%s",
        s.classFile or "?", s.specID or "unknown", s.dualWield, s.titanGrip, s.loading, s.tree or "none",
        s.level or "unknown")
    local names = slotNames()
    for _, id in ipairs(NS.Gear.SLOTS) do
        local worn, owned = s.equipped[id], s.owned[id]
        local better = owned and owned ~= worn and (" owned=" .. tostring(owned.ilvl)) or ""
        out:add(TAG, "gear: %s %s%s", names[id], wornText(worn), better)
    end
end

-- What the loot parser has read since login: the lines it turned into loot, the ones it ignored,
-- rejected (upgrade and crafting echoes) and found secret, and the last loot seen.
local function parserLines(out)
    local s = NS.State.lootParser
    if not s then return out:add(TAG, "feed: parser has read no loot line yet") end
    out:add(TAG, "feed: parser hits=%s ignored=%s rejected=%s secret=%s", s.hits, s.ignored,
        s.rejected, s.secret)
    if not s.lastAt then return out:add(TAG, "feed: no loot seen yet") end
    out:add(TAG, "feed: last loot %ss ago (chat, %s) by %s", math.floor(GetTime() - s.lastAt),
        s.lastKind, s.lastLooter or "?")
end

-- The feed's drops per tab, its groups, merges and pending loads, the drops hidden by reason, and
-- the encounter and keystone run in progress.
local function dropLines(out)
    local st = NS.LootFeed.Stats()
    if not st then return out:add(TAG, "feed: no drop received yet") end
    out:add(TAG, "feed: drops group=%s mine=%s test=%s groups=%s merged=%s loading=%s", st.group,
        st.mine, st.test, st.groups, st.merged, st.loading)
    out:joined(TAG, "feed: hidden", NS.FeedCounts.Parts(st.hidden))
    out:add(TAG, "feed: encounter=%s run=%s", st.encounter or "none", st.run or "none")
    local ctx = NS.State.feed and NS.State.feed.ctx or {}
    local enc = ctx.encounter
    if enc then
        out:add(TAG, "feed: last encounter id=%s ended=%s kill=%s", enc.id or "?", enc.endedAt ~= nil,
            enc.success == true)
    end
end

-- The quality mode in force here and its threshold; for the per-slot mode, each slot's (compact).
-- The worn qualities come from the stored gear snapshot, so the report never triggers a read.
local function qualityLine(out)
    local QG, cfg, g = NS.QualityGate, NS.LootFeed.Config(), NS.State.gear
    local mode = QG.ResolveMode(cfg.qualityMode, NS.Situations.QualityOverride())
    local worn = {}
    for slot, e in pairs(g and g.equipped or {}) do worn[slot] = e and e.quality or false end
    local ctx = { fixed = cfg.fixed, floor = cfg.floor, gear = worn }
    if mode ~= "dynamicSlot" then
        return out:add(TAG, "feed: quality mode=%s threshold=%s (%s)", mode, QG.Threshold(mode, ctx))
    end
    local names, parts = slotNames(), {}
    for _, slot in ipairs(NS.Gear.SLOTS) do
        if not NS.Constants.QUALITY_IGNORED_SLOT[slot] then
            ctx.baselineSlot = slot
            parts[#parts + 1] = names[slot] .. "=" .. QG.Threshold(mode, ctx)
        end
    end
    out:joined(TAG, "feed: quality mode=dynamicSlot thresholds", parts)
end

-- The history (design spec §10, feedback-2 spec §5): the groups and drops kept, the drops against
-- the safety ceiling, how many days they are kept (0 = never delete), the drops this session
-- recorded, and the open trade's state. Stored state only.
local function historyLine(out)
    local H = NS.History
    local st, t = H.Stats(), H.OpenTrade()
    out:add(TAG, "feed: history groups=%s drops=%s/%s keep=%sd session=%s trade=%s", st.groups, st.drops,
        st.ceiling, st.days, st.tracked, t and (t.accepted and "accepted" or "open") or "none")
end

-- The item kinds (issue #13, categories design spec §6.1): the categories that are on, in
-- C.CATEGORIES' order, and how many items each item list holds. Stored state only.
local function count(map)
    local n = 0
    for _ in pairs(type(map) == "table" and map or {}) do n = n + 1 end
    return n
end

local function collectLines(out)
    local cfg, on = NS.LootFeed.Config(), {}
    for _, cat in ipairs(NS.Constants.CATEGORIES) do
        if cfg.categories[cat.key] ~= false then on[#on + 1] = cat.key end
    end
    out:joined(TAG, "collect: on", on)
    out:add(TAG, "collect: whitelist=%s blacklist=%s", count(cfg.whitelist), count(cfg.blacklist))
end

-- Design spec §13's Feed section. Stored state only, apart from the situation read live.
local function feed(out)
    parserLines(out)
    dropLines(out)
    qualityLine(out)
    historyLine(out)
    collectLines(out)
end

-- One line per live drop, newest first, the newest DROP_LINES (ui spec §0, BUG-1): its sources, the
-- stored link's item string and whether it is complete, the level and the quality with where each
-- came from (ItemFacts' and the feed's ilvlSource / qualitySource), and whether a bag item matched
-- it, then its looter, both verdicts and the trade estimate with its reason. What the owner pastes
-- when a drop reads wrongly. Stored state only.
local DROP_LINES = 20

-- A verdict as the drop line shows it: the verdict, its item-level difference, and an off-spec
-- part's verdict and spec when your spec can't use it (`cantUse offSpec=upgrade+20 spec=65`).
local function signed(v)
    if type(v) ~= "number" or v ~= v then return "" end
    return (v >= 0 and "+" or "") .. tostring(v)
end

local function verdict(e)
    if type(e) ~= "table" then return "-" end
    local s = tostring(e.verdict or "-") .. signed(e.ilvlDelta)
    local off = NS.OffSpec.Of(e)
    if off then
        s = s .. " offSpec=" .. tostring(off.verdict) .. signed(off.ilvlDelta) .. " spec=" .. tostring(off.specID)
    end
    return s
end

-- A drop's sources, sorted and comma-joined.
local function sourcesOf(rec)
    local sources = {}
    for k in pairs(rec.sources or {}) do sources[#sources + 1] = k end
    table.sort(sources)
    return table.concat(sources, ",")
end

-- The drop's item line: its link, its facts and where each came from, whether it is yours and
-- matched to a bag item.
local function itemLine(out, rec)
    local f = type(rec.facts) == "table" and rec.facts or {}
    local d = NS.ItemRead.LinkDetail(rec.link)
    local matched = rec.isMine and NS.TradeTimer.ForDrop(rec.id) ~= nil
    out:add(TAG, "drops: %s sources=%s item=%s complete=%s kind=%s ilvl=%s (%s) quality=%s (%s) mine=%s bag=%s",
        rec.id, sourcesOf(rec), d and d.itemString or "?", d ~= nil and d.complete, f.category or "none", f.ilvl,
        f.ilvlSource or "?", f.quality, f.qualitySource or "?", rec.isMine == true, matched and "yes" or "no")
    if f.isTierToken then   -- the slot a token makes and the rung that read it (TT-1)
        out:add(TAG, "drops: %s token slot=%s source=%s", rec.id, f.tokenSlot or "none", f.tokenSlotSource or "none")
    end
end

local function dropLine(out, rec)
    itemLine(out, rec)
    local tr = type(rec.trade) == "table" and rec.trade or {}
    out:add(TAG, "drops: %s looter=%s me=%s them=%s trade=%s (%s)", rec.id,
        type(rec.looter) == "table" and rec.looter.name or "?", verdict(rec.me), verdict(rec.them),
        tr.state or "-", tr.reasonKey or "none")
end

-- First what the feed turned away by reason (feedback-2 spec §0: nothing dropped silently), then
-- the drops themselves.
local function drops(out)
    local s = NS.State.feed
    if s then
        out:joined(TAG, "drops: hidden", NS.FeedCounts.Parts(s.hidden))
        out:joined(TAG, "drops: refused", NS.FeedCounts.Parts(s.refused))
    end
    local list = s and s.live.drops or {}
    if #list == 0 then return out:add(TAG, "drops: none") end
    for i = #list, math.max(1, #list - DROP_LINES + 1), -1 do dropLine(out, list[i]) end
end

-- The rolls and master-loot items still open (Forever port design §5.2, §6), the newest PENDING_LINES,
-- oldest first: each one's state, its leading roll and whether you have its popup. A roll everyone
-- passed stays listed while it lingers. Stored state only.
local PENDING_LINES = 20

local function leaderOf(item)
    local lead = type(item.roll) == "table" and item.roll.leader
    if type(lead) ~= "table" then return "none" end
    return lead.name or "?", lead.roll
end

local function pending(out)
    local st = NS.Pending.Stats()
    if not st then return out:add(TAG, "pending: nothing seen yet") end
    out:add(TAG, "pending: open=%s popups=%s ticker=%s", st.open, st.popups, st.ticking and "on" or "off")
    local list = NS.Pending.All()
    for i = math.max(1, #list - PENDING_LINES + 1), #list do
        local item = list[i]
        local leader, roll = leaderOf(item)
        out:add(TAG, "pending: %s %s %s state=%s leader=%s roll=%s popup=%s changes=%s age=%ss", item.id, item.kind,
            item.link, item.state, leader, roll or "none", item.rollID ~= nil and "yes" or "no", item.changes or 0,
            math.floor(GetTime() - item.at))
    end
end

-- The trade helper's counts (once it has been used), then the trade timer's entries (design spec
-- §7.4, §13): the live and expired counts, the scans and the ticker's period, then one line per
-- entry. Stored state only.
local function trade(out)
    local th = NS.TradeHelper.Stats()
    if th then
        out:add(TAG, "trade helper: opens=%s refused=%s last=%s", th.opens, th.refused,
            th.lastReason or "none")
    end
    -- WoW Forever: the bag match alone, every entry permanent (Forever port design §4.4).
    if not NS.TradeTimer.Initialized() then out:add(TAG, "trade: no countdown on this client (bag match only)") end
    local st = NS.TradeTimer.Stats()
    if not st then return out:add(TAG, "trade: no scan yet") end
    out:add(TAG, "trade: timers live=%s expired=%s boe=%s scans=%s ticker=%s", st.live, st.expired,
        st.permanent, st.scans, st.period and (st.period .. "s") or "off")
    for guid, e in pairs(NS.TradeTimer.Entries()) do
        out:add(TAG, "trade: drop %s %s left=%ss expired=%s boe=%s warned=%s guid=%s", e.dropID, e.link,
            math.floor(NS.TradeTimer.Remaining(e)), e.expired, e.permanent == true, e.warned, guid)
    end
end

-- The messaging edge (design spec §9.2, §13): the one-ask registry by state, the sends, failures,
-- refusals and flushes, each template's length, one line per queued ask, then auto-ask's settings
-- and its waiting asks (design spec §9.4). Stored state only.
local function messaging(out)
    local A, M = NS.Asks, NS.Messaging
    local st = A.Stats()
    out:add(TAG, "messaging: asks=%s queued=%s sent=%s failed=%s ready=%s", st.asks, st.queued, st.sent,
        st.failed, st.ready)
    out:add(TAG, "messaging: sends=%s failures=%s refusals=%s flushes=%s flushing=%s", st.sends,
        st.failures, st.refusals, st.flushes, st.flushing)
    local cfg = A.Settings()
    local lengths = {}
    for i, name in ipairs(NS.Constants.MESSAGE_TEMPLATES) do
        lengths[i] = name .. "=" .. #M.Template(name, cfg.templates)
    end
    out:joined(TAG, "messaging: template lengths", lengths)
    -- The transmog opt-in is Retail's alone (Forever port design §4.4).
    if NS.Constants.FEATURE.transmog then
        out:add(TAG, "messaging: oneAsk=%s announceChannel=%s transmogAsk=%s", cfg.oneAsk, cfg.announceChannel,
            cfg.transmogAsk)
    else
        out:add(TAG, "messaging: oneAsk=%s announceChannel=%s", cfg.oneAsk, cfg.announceChannel)
    end
    -- A master-loot ask is filed against a pending item, not a drop (DW-FP19).
    for _, a in ipairs(A.Queued()) do
        out:add(TAG, "messaging: queued %s to %s, %s %s", a.kind, a.target, a.kind == "askML" and "pending" or "drop",
            a.dropID)
    end
    local aa = NS.AutoAsk.Stats()
    out:add(TAG, "auto-ask: enabled=%s delay=%s minGain=%s waiting=%s nextDue=%s inEncounter=%s", aa.enabled,
        aa.delay, aa.minGain, aa.waiting, aa.nextDue and math.floor(aa.nextDue) or "none", aa.inEncounter)
    out:add(TAG, "auto-ask: scheduled=%s prompted=%s canceled=%s", aa.scheduled, aa.prompted, aa.canceled)
    -- The off-spec word is Retail's alone (Forever port design §4.4): no Forever ask is off-spec.
    local offSpec = NS.Constants.FEATURE.offSpec
    for _, w in ipairs(NS.AutoAsk.Waiting()) do
        local due = w.due and (math.floor(w.due) .. "s") or "held"
        if offSpec then
            out:add(TAG, "auto-ask: waiting drop %s to %s due=%s offSpec=%s", w.id, w.target or "?", due, w.offSpec == true)
        else
            out:add(TAG, "auto-ask: waiting drop %s to %s due=%s", w.id, w.target or "?", due)
        end
    end
end

-- Your Pawn scale, read from the stored gear snapshot's class, spec and talent tree (never a fresh
-- read): the one you show in Pawn, else your spec's (on WoW Forever your tree's) starter scale, as
-- the scorer falls back (libs/LibKa0s/VerdictScore.lua).
local function pawnScale()
    local g = NS.State.gear
    local classID = g and NS.ClassData.CLASS_ID[g.classFile]
    if not (classID and g.specID) then return nil end
    local role = g.tree and (NS.Compat.PlayerRole()) or nil
    return NS.Compat.PawnVisibleScale(classID, g.specID, g.tree, role)
        or NS.Compat.PawnScaleForSpec(classID, g.specID, g.tree, role)
end

-- The adapter actually in use (libs/LibKa0s/VerdictScore.lua), which can differ from the one configured:
-- `pawn` without Pawn initialized is none, `auto` falls back to your weights, then to none.
local function scorerInUse()
    local S = NS.Scoring
    if type(S) == "table" and type(S.InUse) == "function" then return S.InUse(NS.LootFeed.VerdictConfig()) end
    return "none"
end

-- Design spec §5.4, §13's Scoring section: the scorer configured and the one in use, Pawn's
-- readiness and your scale, and the score retries.
local function scoring(out)
    out:add(TAG, "scoring: scorer=%s inUse=%s", NS.SchemaRuntime.Get("comparison.scorer"),
        read(scorerInUse) or "none")
    out:add(TAG, "scoring: pawn ready=%s scale=%s", NS.Compat.PawnIsReady(), read(pawnScale) or "none")
    local r = NS.LootFeed.ScoreRetries()
    out:add(TAG, "scoring: retries pending=%s spent=%s timer=%s", r.pending, r.spent, r.armed and "on" or "off")
end

-- The simulator (simulator spec §6): whether one runs, its scenario and situation, its members,
-- its pool's size and source, the timeline's position and the sends it printed instead of sending.
-- Stored state only.
local function sim(out)
    local st = NS.SimHost.Status()
    if not st.active then
        return out:add(TAG, "sim: active=false sendsPrinted=%s handOvers=%s", st.sends, st.handOvers)
    end
    out:add(TAG, "sim: active=true scenario=%s situation=%s members=%s events=%s", st.scenario,
        st.situation or "none", #NS.SimRoster.Get(), st.events)
    local p = NS.SimPool.Status()
    out:add(TAG, "sim: pool size=%s source=%s building=%s pending=%s", p.size, p.source or "none",
        p.building, p.pending)
    -- The library's timeline fields (NS.Sim:Status(), merged into st by NS.SimHost.Status).
    local nxt = NS.Sim:Steps()[st.pos + 1]
    out:add(TAG, "sim: timeline step=%s/%s next=%s ready=%s playing=%s", st.pos, st.total,
        nxt and nxt.kind or "none", st.ready, st.playing)
    out:add(TAG, "sim: sendsPrinted=%s handOvers=%s lockdown=%s restrictions=%s", st.sends, st.handOvers,
        st.lockdown, st.restrictions)
end

local function registration(out)
    local names = NS.FeatureEventNames and NS.FeatureEventNames() or {}
    out:joined(TAG, "feature events (declared)", names)
    -- Stood down, the latch has unregistered them; the declared list is printed either way.
    out:add(TAG, "feature events registered=%s", not stoodDown())
    out:list(TAG, "rejected events", NS.rejectedEvents or {})
end

local function integrations(out)
    local Lc = NS.Launcher
    out:add(TAG, "launcher: registered=%s shown=%s", Lc and read(Lc.IsRegistered, Lc),
        Lc and read(Lc.IsShown, Lc))
    -- Transmog, and CanIMogIt with it, is Retail's alone (Forever port design §4.4).
    if not NS.Constants.FEATURE.transmog then
        out:add(TAG, "optional: Pawn=%s", read(NS.Compat.IsAddOnLoaded, "Pawn"))
        return
    end
    out:add(TAG, "optional: Pawn=%s CanIMogIt=%s", read(NS.Compat.IsAddOnLoaded, "Pawn"),
        read(NS.Compat.IsAddOnLoaded, "CanIMogIt"))
    out:add(TAG, "transmog: source=%s", NS.Compat.TransmogSource())
end

-- The timed opens and transitions (NS.Timed, LibKa0s-DebugLog-1.0's TimingSection), each stepped
-- build's last run (LibKa0s-Stepper-1.0's Stats) and the large loads: none, so it says so
-- (performance-§13, PL-R-DropWatcher MEASURE).
local STEPPERS = {
    { "history warm", function() return NS.WindowHistory.Warmer() end },
    { "insights warm", function() return NS.WindowInsights.Warmer() end },
    { "gear re-judge", function() return NS.LootFeed.GearRejudge() end },
    { "feed restore", function() return NS.FeedRestore.Stepper() end },
}

local function timing(out)
    local D = NS.DebugLog
    if D and D.TimingSection then D.TimingSection(out) end
    for _, s in ipairs(STEPPERS) do
        local st = s[2]()
        local stats = st and st.Stats and st:Stats()
        if stats then
            out:add(TAG, "steps: %s state=%s runs=%s steps=%s ms=%s largest=%s over=%s skipped=%s", s[1],
                tostring(stats.state), tostring(stats.runs), tostring(stats.steps), tostring(stats.ms),
                tostring(stats.largest), tostring(stats.over), tostring(stats.skipped))
        else
            out:add(TAG, "steps: %s not run", s[1])
        end
    end
    out:add(TAG, "large loads: none (no load-on-demand data; the History log is SavedVariables, at most %d entries)",
        NS.History.CEILING)
end

--- The sections, in report order. Read at RUN time by core/DebugLogSetup.lua's descriptor.
--- @return table
function NS.Diagnostics.Sections()
    return {
        { "identity",     identity },
        { "state",        state },
        { "settings",     settings },
        { "window",       window },
        { "situation",    situation },
        { "restrictions", restrictions },
        { "roster",       roster },
        { "inspect",      inspect },
        { "gear",         gear },
        { "feed",         feed },
        { "drops",        drops },
        { "pending",      pending },
        { "trade",        trade },
        { "scoring",      scoring },
        { "messaging",    messaging },
        { "sim",          sim },
        { "registration", registration },
        { "integrations", integrations },
        { "timing",       timing },
    }
end
