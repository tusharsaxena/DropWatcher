local _, NS = ...
-- modules/LootFeed.lua — the feed (design spec §3, §5.3, §6): every drop the group receives, merged
-- from three sources, grouped by encounter or run, gated, judged for you and for its looter, and
-- estimated for trade.
--
--   drop = { id, feed, link, itemID, qty, kind, bonusRoll, looter = { name, guid, classFile, isSelf },
--            isMine, at, situation, encounterID, groupKey, sources = { [source] = n }, source,
--            facts, me, them, inspect = { status, reason, at, specID, gear } | nil, trade, quality = {
--            mode, threshold, reason }, candidates = { [guid] = { guid, name, classFile, status, eval } },
--            test, sim (made while a simulation runs), scoreTries }
--
-- `inspect` is the looter's read as the drop was last judged with it: its `specID` and `gear` are
-- the broker's entry's (its slot table is replaced, never edited, by a later read), so the drop
-- still shows the spec and worn items its verdict came from once the broker has forgotten a
-- looter who left the group (feedback-21 H2; NS.TestMode.InspectOf reads it then).
-- `facts` is the item facts cache's own table (read, never write); `me` and `them` are
-- NS.Evaluate's answers for you and for the looter (`them` nil until the looter's inspect read
-- exists, and always nil for your own drop); `trade` is NS.TradeRules' estimate; `candidates`,
-- for your own drops only, holds every other member's verdict (status `ready`, `checking` while
-- an inspect is queued, `unavailable` otherwise) for the Offer panel and the Best candidates
-- column. A drop's tables are the feed's own: read them, never write them.
--
-- THE SOURCES. CHAT_MSG_LOOT through the loot parser's sink (`chat`), ENCOUNTER_LOOT_RECEIVED
-- (`encounter`, which names the encounter) and C_LootHistory's won group-loot drops, which
-- modules/Pending.lua hands over with their final roll table (`history`, each drop taken once;
-- `rec.roll`, `rec.pendingKey`); a chat or encounter receipt that assigns a master-loot item
-- (NS.Pending.ClaimML) carries its `pendingKey` and `askedML`. Your own `pushed` lines (quest
-- rewards, containers, purchases) are not drops and are skipped. Add(link, looter, opts) is the
-- fourth door (`manual`): `/dw add`; Restore(r, adopt) the fifth (`restore`, modules/FeedRestore.lua,
-- feedback-15 spec §0): past the situation gate and the filters, never merged with another restored
-- drop. Test mode's placeholders come through AddTest(spec), put in the test feed as given.
--
-- DEDUPE. One drop is reported by up to all three sources. A receipt merges into a drop seen in
-- the last DEDUPE_WINDOW seconds with the same item id and the same looter (the same GUID; when
-- either side lacks one, the same name without its realm, ignoring case) that this source has not
-- already reported; anything else is a new drop, so two copies of one item from one source stay
-- two. A merge can teach the drop its looter's GUID, which then asks for their inspect, and keeps
-- the more complete link (NS.FeedRecords.PreferredLink, ui spec §0: a link without its bonus data
-- reads as the base item), reading the facts again from it. Manual and test drops never merge. The
-- matching and the record logic are modules/FeedRecords.lua's (pure).
--
-- GROUPING. ENCOUNTER_START / ENCOUNTER_END and CHALLENGE_MODE_START / CHALLENGE_MODE_COMPLETED keep
-- the context. Inside a keystone run, and after it completes while you are still in its instance
-- (else for LOOT_GRACE seconds), every drop joins the run's group (the chest and a late bonus roll
-- included). Otherwise a drop joins the encounter it names, else
-- the encounter in progress or killed in the last LOOT_GRACE seconds (a wipe opens no loot window),
-- else the area's group: the instance's name, or "Open world", continued while it is the latest
-- group. Groups are made by their first drop, so no group is empty.
--
-- THE GATES, in spec §6.2's order: the situation (not tracked there: hidden, nothing loaded), the
-- item facts (loaded through ItemFacts.Request when uncached; the drop waits), spec §6.3's filters
-- (NS.FeedFilter.Filter, pure, modules/FeedFilter.lua), the verdict for you (your gear only),
-- the quality gate with that verdict for its upgrade override, then the inspect request for the
-- looter, the looter's verdict and the trade estimate (the judge: modules/FeedJudge.lua, which this
-- file hands the drop and its config). A hidden drop costs no inspect; it is
-- counted by reason and logged under FEED (modules/FeedCounts.lua), as is every receipt a door
-- refuses (no item, no looter, your own pushed line, a history drop seen or without a winner). Manual drops
-- skip the situation gate; test drops skip every gate and ask for no inspect.
--
-- UPDATES. A new drop sends DropAdded(id). A merge sends DropUpdated(id, `source`). Everything
-- else that re-judges a shown drop is the re-judge path (modules/FeedRejudge.lua, which extends this
-- table): InspectDone, GearChanged, the score retry (SCORE_RETRY, SCORE_TRIES), the bag item read
-- on each TradeTimerTick, Refresh (`collection`, modules/CollectFeed.lua's re-read) and the trade
-- over time (TRADE_SWEEP), each sending DropUpdated(id, cause): `inspect`, `gear`, `score`, `bag`,
-- `collection` or `trade`. Updates re-judge the verdicts and the trade only: a drop once shown stays
-- shown. Test drops are never updated. Your own drop's estimate folds in the trade timer's exact
-- read (spec §7.1's `timer` basis, NS.FeedJudge.FoldTimer).
--
-- Each feed (live and test) keeps MAX_DROPS drops, the oldest dropped first. Stood down, the
-- pending loads are dropped with the dedupe window and the encounter context (the re-judge path
-- drops its timers); the
-- drops recorded so far are kept for the session, and the stand-up's GearChanged re-judges them.
--
-- REMOVAL. A drop leaves a feed only through Clear (`/dw clear`, clear on boss kill, the end of
-- test mode), RemoveWhere (the simulator's stop takes its `sim` drops) or the cap's trim. Each tells the removal sinks (AddRemovalSink, the loot parser's
-- AddSink shape) with the feed's name, so a view of one drop (the toast) can let it go. The sinks run
-- through NS.RunIsolated: one that raises costs only itself, and its error is raised once every sink
-- has run (DW-2), after the feed's own change is complete (the cap's trim tells them last).

NS.LootFeed = NS.LootFeed or {}
local LF = NS.LootFeed
local C = NS.Constants
local L = NS.L
local State = NS.State
local Perf = NS.Perf
local FJ = NS.FeedJudge

local TAG = "FEED"

LF.DEDUPE_WINDOW = 120
LF.LOOT_GRACE = 120
LF.MAX_DROPS = 200
LF.SCORE_RETRY = 1
LF.SCORE_TRIES = 5
LF.TRADE_SWEEP = 30
-- How NS.Evaluate decides, picked once by client (Forever port design §4.5): score first on Forever.
LF.VERDICT_MODE = NS.Compat.ClientKey() == "forever" and "scoreFirst" or "ilvlFirst"

local removalSinks = {}

-- Bumped at every stand-down: an item load answering after it is ignored.
local generation = 0

-- How deep LF.Receive is open: evaluate and quality.gate note `feed.add` as their parent inside it
-- and `false` (Perf 15: top level) outside. A depth, not a flag, so a synchronous DropAdded listener
-- re-entering Receive cannot clear it early; Receive runs under pcall so a raise cannot leave it set.
local receiving = 0

--- Whether LF.Receive is open: the judge's Perf parent (modules/FeedJudge.lua notes `evaluate` and
--- `quality.gate` within `feed.add` while it is). Read-only.
--- @return boolean
function LF.Receiving() return receiving > 0 end

--- The item-load generation, bumped at every stand-down: a load answering under an older one is
--- ignored (here and in the re-judge path's Refresh, modules/FeedRejudge.lua). Read-only.
--- @return number
function LF.Generation() return generation end

local function stoodDown()
    return NS.IsStoodDown ~= nil and NS.IsStoodDown()
end

local function newFeed()
    return { drops = {}, byId = {}, groups = {}, groupByKey = {} }
end

local function store()
    local s = State.feed
    if not s then
        s = { seq = 0, live = newFeed(), test = newFeed(), recent = {}, ctx = {}, names = {},
            history = {}, merged = 0, hidden = {}, refused = {} }
        State.feed = s
    end
    return s
end

--- The feed's stored state (State.feed, made on first use): the re-judge path's read
--- (modules/FeedRejudge.lua), which walks the live drops in place. A view reads Drops, Groups and Get.
--- @return table
LF.Store = store

local function plainString(v)
    if NS.Compat.IsSecret(v) or type(v) ~= "string" or v == "" then return nil end
    return v
end

local function plainNumber(v)
    if NS.Compat.IsSecret(v) or type(v) ~= "number" then return nil end
    return v
end

local function send(msg, id, cause)
    NS.addon:SendMessage(msg, id, cause)
end

-- ── the settings ────────────────────────────────────────────────────────────────────────────

-- One setting, through the schema seam (NS.Setting): the stored value, or its default.
local function get(path) return NS.Setting(path) end

-- The per-situation trade rules (`trade.rules.<situation>`) as the map TradeRules reads.
local function tradeRules()
    local rules = {}
    for _, s in ipairs(C.SITUATIONS) do rules[s.key] = get("trade.rules." .. s.key) end
    return rules
end

-- The item kinds (`feed.categories.<key>`, issue #13) as the map FeedFilter reads.
local function categories()
    local kinds = {}
    for _, cat in ipairs(C.CATEGORIES) do kinds[cat.key] = get("feed.categories." .. cat.key) end
    return kinds
end

--- The settings your verdict reads, and nothing else: the six `comparison.*` values through the
--- schema seam, and the client's verdict mode (LF.VERDICT_MODE). The shape the verdict engine's
--- host config takes (Item Search split plan, task A2).
--- @return table vcfg { sidegradeBand, compareOwned, undesired, heirloomProtect, scorer, weights, verdictMode }
function LF.VerdictConfig()
    return {
        sidegradeBand = get("comparison.sidegradeBand"), compareOwned = get("comparison.compareOwned"),
        undesired = get("comparison.undesired"), heirloomProtect = get("comparison.heirloomProtect"),
        scorer = get("comparison.scorer"), weights = get("comparison.weights"),
        verdictMode = LF.VERDICT_MODE,
    }
end

--- The settings the feed reads: `feed.*` and `trade.rules.*` through the schema seam, and the
--- verdict's own (LF.VerdictConfig) whole under `verdict` and only there, so a verdict read cannot
--- take the feed's table for the verdict's (`feed.clearOnBossKill` is read at each kill instead).
--- @return table cfg
function LF.Config()
    return {
        categories = categories(), minIlvlMode = get("feed.minIlvlMode"), minIlvl = get("feed.minIlvl"),
        whitelist = get("feed.whitelist"), blacklist = get("feed.blacklist"),
        relativeIlvl = get("feed.relativeIlvl"),
        qualityMode = get("feed.quality.mode"), fixed = get("feed.quality.fixed"),
        floor = get("feed.quality.floor"), upgradeOverride = get("feed.quality.upgradeOverride"),
        rules = tradeRules(), verdict = LF.VerdictConfig(),
    }
end

-- ── looters ─────────────────────────────────────────────────────────────────────────────────

-- A looter as the roster knows them, else as the source named them.
local function resolveLooter(name, guid, classFile)
    local m = (guid and NS.Roster.Get(guid)) or (name and NS.Roster.Resolve(name, classFile))
    if m then
        return { name = m.fullName or m.name, guid = m.guid, classFile = m.classFile, isSelf = m.isPlayer == true }
    end
    return { name = name, guid = guid, classFile = classFile, isSelf = false }
end

local function you()
    local me = NS.Roster.Player()
    if me then return resolveLooter(nil, me.guid) end
    return { name = plainString(NS.Compat.UnitCharacterName("player")), isSelf = true }
end

-- ── grouping ────────────────────────────────────────────────────────────────────────────────

local function now() return GetTime() end

local function encounterLabel(s, id)
    return (id and s.names[id]) or (id and L["Encounter %s"]:format(id)) or L["Encounter"]
end

local function areaName()
    if NS.Compat.InstanceState() then
        local name = plainString((NS.Compat.InstanceInfo()))
        if name then return name end
    end
    return L["Open world"]
end

-- The instance you are in, as a key a run is compared with: its instance map id, else its name;
-- nil outside an instance.
local function instanceKey()
    if not NS.Compat.InstanceState() then return nil end
    local name, _, _, _, id = NS.Compat.InstanceInfo()
    return plainNumber(id) or plainString(name)
end

-- Where a drop received now belongs: { key, label, kind, encounterID, mapID }.
local function placeOf(s, encounterID, t)
    local run = NS.FeedRecords.ActiveRun(s.ctx, t, LF.LOOT_GRACE, instanceKey())
    if run then return { key = run.key, label = run.label, kind = "run", mapID = run.mapID } end
    local enc = NS.FeedRecords.ActiveEncounter(s.ctx, t, LF.LOOT_GRACE)
    if encounterID and not (enc and enc.id == encounterID) then
        return { key = "enc:" .. encounterID, label = encounterLabel(s, encounterID), kind = "encounter",
            encounterID = encounterID }
    end
    if enc then return { key = enc.key, label = enc.label, kind = "encounter", encounterID = enc.id } end
    local area = areaName()
    return { key = "area:" .. area, label = area, kind = "area" }
end

-- ... with the instance and difficulty you are in (modules/GroupPlace.lua, feedback-3 spec §4).
local function groupSpec(s, encounterID, t) return NS.GroupPlace.Stamp(placeOf(s, encounterID, t)) end

-- ── judging ─────────────────────────────────────────────────────────────────────────────────

-- The judge itself is modules/FeedJudge.lua's (your verdict, the gates' context, the looter's side
-- and the trade estimate); the feed hands it the drop and its config.

--- The feed's pre-looter gates for an item with no looter yet (modules/Pending.lua): `situation`'s
--- on/off, then PassesForMe with your verdict (`rolled`: a group rolls on it). Answers pass, why and
--- { forced, me, quality }.
function LF.GateFor(facts, situation, rolled)
    local ctx = FJ.GateCtx({ facts = facts, situation = situation, rolled = rolled }, LF.Config())
    ctx.tracking = NS.Situations.IsTracking(situation)
    return NS.FeedFilter.PassesForMe(facts, ctx)
end

--- Your verdict on an item with no looter yet (modules/Pending.lua's re-judge): the feed's judge,
--- with `forced` (GateFor's answer) kept as a shown drop keeps it.
function LF.JudgeMe(facts, forced)
    local rec = { facts = facts, forced = forced }
    FJ.JudgeMe(rec, LF.VerdictConfig())
    return rec.me
end


-- ── the records ─────────────────────────────────────────────────────────────────────────────

local function feedOf(rec)
    return store()[rec.feed]
end

--- Be told `fn(feedName)` whenever drops leave a feed: a Clear, a RemoveWhere, or the cap's trim.
--- @param fn function
function LF.AddRemovalSink(fn)
    removalSinks[#removalSinks + 1] = fn
end

local function notifyRemoved(name)
    NS.RunIsolated(removalSinks, TAG, "removal sink", name)
end

-- A full list's line, once per list a session: from then on each new drop pushes the oldest out.
local FULL_KEY = { live = "feed.full.live", test = "feed.full.test" }

-- The level and the estimate are written out for the line, so never while logging is off.
local function logAdded(rec, g, trimmed)
    if not NS.DebugLog:IsEnabled() then return end
    if trimmed then
        NS.DebugOnce(FULL_KEY[rec.feed], TAG, "list full (%d): the oldest drop leaves with each new one", LF.MAX_DROPS)
    end
    NS.Debug(TAG, "drop %s: %s ilvl %s by %s (%s) in %s: me=%s them=%s trade=%s", rec.id, rec.link, FJ.IlvlOf(rec),
        rec.looter.name, rec.source, g.label, FJ.VerdictOf(rec.me), FJ.VerdictOf(rec.them), FJ.TradeOf(rec))
end

local function add(rec)
    local feed = feedOf(rec)
    local g = NS.FeedRecords.Materialize(feed, rec)
    NS.GroupRoster.Note(g, rec)
    rec.state, rec.groupKey = "added", g.key
    g.drops[#g.drops + 1] = rec.id
    feed.drops[#feed.drops + 1] = rec
    feed.byId[rec.id] = rec
    local trimmed = #feed.drops > LF.MAX_DROPS
    while #feed.drops > LF.MAX_DROPS do NS.FeedRecords.RemoveAt(feed, 1) end
    LF.NotePending(rec)
    if not rec.test then LF.ArmTradeSweep() end
    logAdded(rec, g, trimmed)
    send(NS.MSG.DROP_ADDED, rec.id)
    -- Last, so a raising removal sink (re-raised by NS.RunIsolated, DW-2) never leaves the drop half added.
    if trimmed then notifyRemoved(rec.feed) end
    return rec.id, "added"
end

-- Counted by reason and logged under FEED (modules/FeedCounts.lua): nothing is hidden or refused
-- silently.
local function hide(rec, why)
    NS.FeedCounts.Hide(store(), rec, why)
    return nil, why
end

local function refuse(why, what)
    return NS.FeedCounts.Refuse(store(), why, what)
end

local start

-- The gates after the facts are in (or given up on), then the looter's side.
local function judge(rec, facts)
    rec.facts = facts
    local cfg = LF.Config()
    local ok, why, out = NS.FeedFilter.PassesForMe(facts, FJ.GateCtx(rec, cfg))
    rec.quality = out.quality
    if not ok then return hide(rec, why) end
    FJ.JudgeLooter(rec, cfg, true)
    return add(rec)
end

start = function(rec)
    if not (rec.test or rec.force) and not NS.Situations.IsTracking(rec.situation) then
        return hide(rec, "notTracking")
    end
    local gen, link = generation, rec.link
    local facts, status = NS.ItemFacts.Request(link, function(f)
        if gen ~= generation or stoodDown() then return end
        if rec.link ~= link then return start(rec) end   -- a more complete link merged in meanwhile
        judge(rec, f)
    end)
    if status == "loading" then
        rec.state = "loading"
        return rec.id, "loading"
    end
    return judge(rec, facts)
end

-- Simulated only while NS.Sim:Fire delivers (spec §5); a real drop during a sim keeps the real situation.
local function origin()
    local Sim, Sit = NS.Sim, NS.Situations
    if Sim:IsDelivering() or not Sim:IsActive() then return Sim:IsDelivering() or nil, Sit.Current() end
    return nil, NS.SimSeam:Live(function() return Sit.Classify(Sit.ReadInputs()) end)
end

-- A simulated drop of yours names the sample "you" (LibKa0s#138, NS.SampleYouName; the plain "You"
-- label with the library absent), never your character: a copy of the looter with that name, its
-- GUID, class and isSelf (the keys `[YOU]` and isMine read) kept. Anyone else's, and every real drop,
-- as given.
local function shownLooter(looter, sim)
    if not (sim and type(looter) == "table" and looter.isSelf == true) then return looter end
    local out = {}
    for k, v in pairs(looter) do out[k] = v end
    out.name = NS.SampleYouName() or L["You"]
    return out
end

local function newRecord(s, r)
    s.seq = s.seq + 1
    local t = r.at or now()
    local sim, situation = origin()
    -- Stamped with who saw it (seenBy, seenByClass: the Character dropdown, feedback-2 spec §4).
    return NS.CharFilter.Stamp({
        id = s.seq, feed = r.test and "test" or "live", test = r.test, force = r.force, link = r.link,
        itemID = r.itemID, qty = r.qty or 1, kind = r.kind or "loot", bonusRoll = r.kind == "bonus",
        looter = shownLooter(r.looter, sim), isMine = r.looter.isSelf == true, at = t, situation = r.situation or situation,
        encounterID = r.encounterID, sources = { [r.source] = 1 }, source = r.source, roll = r.roll,
        pendingKey = r.pendingKey, askedML = r.askedML, group = r.group or groupSpec(s, r.encounterID, t), state = "new", sim = sim,
    })
end

-- ── dedupe ──────────────────────────────────────────────────────────────────────────────────

local function prune(s)
    local cutoff, keep = now() - LF.DEDUPE_WINDOW, {}
    for _, rec in ipairs(s.recent) do
        if rec.at >= cutoff then keep[#keep + 1] = rec end
    end
    s.recent = keep
end

-- A hidden drop whose link changed (a more complete one merged in) runs the gates again on it, its
-- hidden count given back. A loading one loads the new link (start's callback); a shown one is
-- re-judged (LF.Refresh).
local function rerun(rec)
    NS.FeedCounts.Unhide(store(), rec)
    return start(rec)
end

-- What a second source adds: its count, the looter's GUID, the encounter when missing, and its link
-- when more complete (ui spec §0, BUG-1).
local function merge(rec, r)
    local s = store()
    s.merged = s.merged + 1
    rec.sources[r.source] = 1
    local learned = not rec.looter.guid and r.looter.guid ~= nil
    if learned then rec.looter = r.looter end
    rec.encounterID = rec.encounterID or r.encounterID
    local rolled = rec.roll == nil and r.roll ~= nil   -- a hidden drop now rolled on: its gates again
    rec.roll, rec.pendingKey = rec.roll or r.roll, rec.pendingKey or r.pendingKey
    local link = NS.FeedRecords.PreferredLink(rec.link, r.link, r.source)
    local relinked = link ~= rec.link
    rec.link = link
    NS.Debug(TAG, "drop %s: %s also reported by %s%s", rec.id, rec.link, r.source,
        relinked and " (its more complete link taken)" or "")
    if (relinked or rolled) and rec.state == "hidden" then
        rerun(rec)
        return rec.id, "merged"
    end
    if rec.state ~= "added" then return rec.id, "merged" end
    local cfg = LF.Config()
    if learned then FJ.JudgeLooter(rec, cfg, true) end
    if relinked then return rec.id, LF.Refresh(rec, "source") end
    LF.NotePending(rec)
    send(NS.MSG.DROP_UPDATED, rec.id, "source")
    return rec.id, "merged"
end

local function validItem(link)
    link = plainString(link)
    if not link or not link:find("|Hitem:", 1, true) then return nil end
    return link, NS.Item.ItemIDFromLink(link)
end

-- One receipt: { link, qty, kind, source, looter, encounterID, force, test }.
local function receive(r)
    if stoodDown() then return refuse("stoodDown", r.link) end
    local link, itemID = validItem(r.link)
    if not itemID or type(r.looter) ~= "table" then return refuse("notItem", r.link) end
    r.link, r.itemID = link, itemID
    local s = store()
    prune(s)
    if r.source ~= "manual" then
        local hit = NS.FeedRecords.FindRecent(s.recent, r)
        if hit then return merge(hit, r) end
    end
    if r.source == "chat" or r.source == "encounter" then r.pendingKey, r.askedML = NS.Pending.ClaimML(itemID) end
    local rec = newRecord(s, r)
    if not rec.test and not rec.force then s.recent[#s.recent + 1] = rec end
    return start(rec)
end

--- Take one receipt into the feed. Answers the drop's id and `added`, `loading` (its item facts
--- are loading; DropAdded follows once it passes) or `merged`; or nil and why not (`stoodDown`,
--- `notItem`, `notTracking`, a filter's reason, or `quality`), each counted by reason.
--- @param r table { link, qty, kind, source, looter = { name, guid, classFile, isSelf }, encounterID }
--- @return number|nil id, string status
function LF.Receive(r)
    local t0 = Perf.on and debugprofilestop()
    receiving = receiving + 1
    local ok, id, status = NS.Rethrowable(receive, r)
    receiving = receiving - 1
    if not ok then error(id, 0) end
    if t0 then Perf.Note("feed.add", debugprofilestop() - t0) end
    return id, status
end

--- A drop of this session rebuilt from its History entry after a reload (modules/FeedRestore.lua):
--- `r` as Receive's plus `at`, `situation` and `group`. No situation gate, filter or merge;
--- `adopt(id)` runs before its DropAdded. Answers as Receive.
function LF.Restore(r, adopt)
    local s = store()
    local rec = newRecord(s, r)
    s.recent[#s.recent + 1] = rec
    adopt(rec.id)
    return start(rec)
end

--- Inject a drop: `/dw add` and test mode. `looter` is a name, "Name-Realm" or GUID (you when nil);
--- one the roster cannot place is judged without an inspect. A manual drop skips the situation
--- gate and never merges; `opts.test` puts it in the test feed and skips every gate and inspect.
--- @param link string
--- @param looter string|nil
--- @param opts table|nil { test }
--- @return number|nil id, string status (as Receive)
function LF.Add(link, looter, opts)
    opts = type(opts) == "table" and opts or {}
    local who = looter == nil and you() or resolveLooter(plainString(looter), nil, nil)
    return LF.Receive({ link = link, qty = 1, kind = "loot", source = "manual", looter = who,
        force = true, test = opts.test == true })
end

--- Put one placeholder drop in the test feed as given (test mode, modules/TestMode.lua): its
--- verdicts, trade estimate, inspect state and candidates are the spec's, never judged, and no
--- gate, inspect or timer touches it. `spec.group` is { key, label, kind } (`encounter` or `run`);
--- `spec.ago` dates it that many seconds back. Sends DropAdded.
--- @param spec table { link, looter = { name, guid, classFile, isSelf }, group, situation, ago,
---   kind, facts, me, them, trade, inspect, candidates, testAsk, testInspect, testGear, testOffGear, testLeft, roll }
--- @return number|nil id, string status (`added`, or `stoodDown` / `notItem`)
function LF.AddTest(spec)
    if stoodDown() then return nil, "stoodDown" end
    local link, itemID = validItem(type(spec) == "table" and spec.link or nil)
    if not itemID or type(spec.looter) ~= "table" or type(spec.group) ~= "table" then return nil, "notItem" end
    local s = store()
    s.seq = s.seq + 1
    return add(NS.CharFilter.Stamp(NS.FeedRecords.TestRecord(s.seq, spec, link, itemID, now())))
end

-- ── reading the feed ────────────────────────────────────────────────────────────────────────

local function feedNamed(name)
    return store()[name == "test" and "test" or "live"]
end

--- A drop by id, from either feed, or nil.
--- @param id number
--- @return table|nil
function LF.Get(id)
    local s = store()
    return s.live.byId[id] or s.test.byId[id]
end

--- A feed's drops, oldest first: `live` (the default) or `test`.
--- @param name string|nil
--- @return table
function LF.Drops(name)
    return feedNamed(name).drops
end

--- A feed's groups, oldest first, each { key, label, kind, encounterID, mapID, situation, at,
--- roster (NS.GroupRoster's snapshot), drops = { id, ... } }.
--- @param name string|nil
--- @return table
function LF.Groups(name)
    return feedNamed(name).groups
end

--- The live group a drop received now would join, when it exists (its roster grows, spec §3).
--- @return table|nil
function LF.OpenGroup()
    local s = store()
    return NS.FeedRecords.Existing(s.live, groupSpec(s, nil, now()))
end

--- Empty a feed (`/dw clear`, clear on boss kill, the end of test mode), then tell the removal sinks.
--- @param name string|nil
function LF.Clear(name)
    local s = store()
    local which = name == "test" and "test" or "live"
    s[which] = newFeed()
    if which == "live" then NS.Session.MarkCleared() end   -- a reload keeps it cleared (FeedRestore)
    NS.Debug(TAG, "feed cleared: %s", which)
    notifyRemoved(which)
end

--- Remove every live drop `pred(rec)` answers true for, from the feed and the dedupe window, then
--- tell the removal sinks (the simulator's stop, which also resets the encounter and run context
--- with `resetContext`). Answers how many drops left.
--- @param pred function
--- @param resetContext boolean|nil
--- @return number
function LF.RemoveWhere(pred, resetContext)
    local s, n = store(), 0
    for i = #s.live.drops, 1, -1 do
        if pred(s.live.drops[i]) then NS.FeedRecords.RemoveAt(s.live, i); n = n + 1 end
    end
    local keep = {}
    for _, rec in ipairs(s.recent) do
        if not pred(rec) then keep[#keep + 1] = rec end
    end
    s.recent = keep
    if resetContext then s.ctx = {} end
    NS.Debug(TAG, "removed %d drops", n)
    if n > 0 then notifyRemoved("live") end
    return n
end

--- The counts the diagnostics report shows (NS.FeedCounts.Stats): { group, mine, test, groups,
--- merged, hidden, refused, loading, encounter, run }. Reads stored state only.
--- @return table|nil
function LF.Stats()
    return NS.FeedCounts.Stats(State.feed, now(), LF.LOOT_GRACE)
end


-- ── the encounter context ───────────────────────────────────────────────────────────────────

--- ENCOUNTER_START: the encounter in progress, named for its group.
function LF.OnEncounterStart(encounterID, encounterName)
    local s, id, t = store(), plainNumber(encounterID), now()
    local name = plainString(encounterName)
    if id and name then s.names[id] = name end
    s.ctx.encounter = { id = id, key = "enc:" .. tostring(id) .. ":" .. t, label = encounterLabel(s, id),
        startedAt = t }
    NS.Debug(TAG, "encounter %s started: %s", id, s.ctx.encounter.label)
end

local function isKill(success)
    return not NS.Compat.IsSecret(success) and (success == 1 or success == true)
end

-- Clear this session's drops on boss kill (`feed.clearOnBossKill`): a kill empties the live feed before its loot
-- arrives, so the table starts over with that boss's drops. The window repaints at once.
local function clearOnKill()
    if get("feed.clearOnBossKill") ~= true or #store().live.drops == 0 then return end
    LF.Clear("live")
    if NS.Window then NS.Window.Refresh() end
end

--- ENCOUNTER_END: a kill opens the loot window for LOOT_GRACE seconds (and, with
--- `feed.clearOnBossKill` on, first empties the live feed); a wipe closes it.
function LF.OnEncounterEnd(encounterID, _, _, _, success)
    local kill = isKill(success)
    NS.Debug(TAG, "encounter %s ended: %s", plainNumber(encounterID), kill and "kill" or "wipe")
    if kill then clearOnKill() end
    local enc, id = store().ctx.encounter, plainNumber(encounterID)
    if not enc or (id and enc.id and id ~= enc.id) then return end
    enc.endedAt = now()
    enc.success = kill
end

--- CHALLENGE_MODE_START: a keystone run, named for its group.
function LF.OnRunStart(mapID)
    local t, id = now(), plainNumber(mapID)
    local label = NS.Compat.ChallengeMapName(id) or areaName()
    store().ctx.run = { mapID = id, key = "run:" .. tostring(id) .. ":" .. t, label = label, startedAt = t,
        instance = instanceKey() }
    NS.Debug(TAG, "keystone run started: %s (map %s)", label, id)
end

--- CHALLENGE_MODE_COMPLETED: the run's group stays open while you are in its instance, else
--- LOOT_GRACE seconds, for the chest and a late bonus roll.
function LF.OnRunEnd()
    local run = store().ctx.run
    if run and not run.endedAt then
        run.endedAt = now()
        NS.Debug(TAG, "keystone run completed: %s", run.label)
    end
end

-- ── the sources ─────────────────────────────────────────────────────────────────────────────

--- The loot parser's sink: one CHAT_MSG_LOOT receipt.
--- @param loot table the parser's { looterName, looterGUID, link, qty, kind, isSelf }
function LF.OnChatLoot(loot)
    if loot.isSelf and loot.kind == "pushed" then return refuse("pushed", loot.link) end
    local who = resolveLooter(loot.looterName, loot.looterGUID, nil)
    if loot.isSelf then who.isSelf = true end
    return LF.Receive({ link = loot.link, qty = loot.qty, kind = loot.kind, source = "chat", looter = who })
end

--- ENCOUNTER_LOOT_RECEIVED(encounterID, itemID, itemLink, quantity, playerName, classFile).
function LF.OnEncounterLoot(encounterID, _, link, qty, playerName, classFile)
    local name = plainString(playerName)
    if not name then return refuse("noLooter", link) end
    local who = resolveLooter(name, nil, plainString(classFile))
    return LF.Receive({ link = link, qty = plainNumber(qty), kind = "loot", source = "encounter",
        looter = who, encounterID = plainNumber(encounterID) })
end

--- A group-loot drop (LOOT_HISTORY_UPDATE_DROP through modules/Pending.lua), taken once it has a
--- winner, with its final roll table and the pending item's id when one was open. A trash roll's
--- entry names encounter 0 (owner's Forever smoke, 2026-11-29): that is no encounter, so the drop
--- is grouped as any unnamed receipt is (the active encounter, else the area), never as "Encounter 0".
function LF.OnLootHistoryDrop(encounterID, lootListID, roll, pendingKey)
    local drop = NS.Compat.LootHistoryDrop(encounterID, lootListID)
    if not drop then return refuse("noWinner", lootListID) end
    local key = encounterID .. ":" .. lootListID
    local seen = store().history
    if seen[key] then return refuse("seen", drop.link) end
    seen[key] = true
    local who = resolveLooter(drop.name, drop.guid, drop.classFile)
    if drop.isSelf then who.isSelf = true end
    return LF.Receive({ link = drop.link, qty = 1, kind = "loot", source = "history", looter = who,
        encounterID = (plainNumber(encounterID) or 0) > 0 and encounterID or nil, roll = roll,
        pendingKey = pendingKey })
end

-- ── events, messages and the lifecycle ──────────────────────────────────────────────────────

NS.LootParser.AddSink(function(loot) LF.OnChatLoot(loot) end)

-- CHALLENGE_MODE_START and CHALLENGE_MODE_COMPLETED are shared with modules/Situations.lua
-- (core/DropWatcher.lua's dispatcher); its rows come first, so the situation is fresh. Both are
-- Retail's alone (`clients`, Forever port design §4.4).
local RETAIL = { "retail" }
local EVENTS = {
    { "ENCOUNTER_START", "OnFeedEncounterStart", LF.OnEncounterStart },
    { "ENCOUNTER_END", "OnFeedEncounterEnd", LF.OnEncounterEnd },
    { "CHALLENGE_MODE_START", "OnFeedRunStart", LF.OnRunStart, RETAIL },
    { "CHALLENGE_MODE_COMPLETED", "OnFeedRunEnd", LF.OnRunEnd, RETAIL },
    { "ENCOUNTER_LOOT_RECEIVED", "OnFeedEncounterLoot", LF.OnEncounterLoot },
}
for _, row in ipairs(EVENTS) do
    local fn = row[3]
    NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { row[1], row[2], clients = row[4] }
    NS.addon[row[2]] = function(_, _, ...) fn(...) end
end


-- The timers, the bus receivers and the stand-up's sweep are the re-judge path's
-- (modules/FeedRejudge.lua, whose steps run right after this one).
NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    generation = generation + 1
    local s = State.feed
    if s then s.recent, s.ctx = {}, {} end
end
