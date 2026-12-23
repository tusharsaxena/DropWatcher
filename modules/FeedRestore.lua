local _, NS = ...
-- modules/FeedRestore.lua — the Drops tab survives a reload (feedback-15 spec §0, DW-Q0): after a
-- /reload, this session's drops come back into the live feed from the History log, under their
-- headers, judged again and linked to the entries that recorded them.
--
-- WHEN. Once per load, after the first PLAYER_ENTERING_WORLD (a step a frame from the next frame on,
-- FR.Step, PL-R-DropWatcher STEP), and only when it says isReloadingUi: an
-- initial login starts an empty feed, which is what "since login" means (the session is the login,
-- modules/Session.lua). Its row runs after modules/Situations.lua's and modules/HistoryRetention.lua's
-- (the TOC loads it after them), so the situation is fresh; the retention's prune is deferred anyway.
--
-- WHAT. The account's log (NS.History.Store, never a test-mode or simulation log): the groups whose
-- key ends in `@<session start>`, their entries the current character saw (`seenBy ==
-- CharFilter.CurrentKey()`), entries marked `gone` skipped, and those dated before the live feed's
-- last clear (`/dw clear`, Clear this session's drops on boss kill: NS.Session.Cleared), so a clear outlasts a reload,
-- oldest first by `at`, the newest LootFeed.MAX_DROPS of them.
--
-- HOW. Each entry is one receipt for LootFeed.Restore (`restore`): the link, the looter (Name-Realm,
-- classFile, and the GUID when the roster places them now, else none), your own when `isMine`; its
-- time the epoch `at` turned into the client clock (GetTime() - (time() - at)); its group the
-- History group's (the feed key without its `@<start>` suffix, the label, kind, situation,
-- instance, difficulty and roster), so the boss and key headers return as they were. The feed
-- judges it as a fresh drop (the item facts, Me against your gear now, Them through the inspect
-- broker, the trade estimate anew) past the situation gate and the filters, which it passed when
-- it was first recorded; the quality gate still runs. History.Adopt links it to its entry before
-- its DropAdded, so nothing is recorded twice and DropUpdated refreshes that entry. The trade timer
-- matches your restored drops to their bag items as it does any (it reads LootFeed.Drops).
--
-- PURE: Pick and Receipt take plain tables and the clocks as arguments; test_feed_restore drives
-- them through the edge.

NS.FeedRestore = NS.FeedRestore or {}
local FR = NS.FeedRestore

local TAG = "FEED"

local done = false   -- the first PLAYER_ENTERING_WORLD of this load has been answered

local function num(v)
    if type(v) == "number" and v == v then return v end
    return nil
end

-- ── the pure core ───────────────────────────────────────────────────────────────────────────

-- The feed key of a group of this session (its key ends in `suffix`, `@<start>`), without the
-- suffix; nil for any other group.
local function sessionFeedKey(g, suffix)
    local key = type(g.key) == "string" and g.key or ""
    if #key > #suffix and key:sub(-#suffix) == suffix then return key:sub(1, -#suffix - 1) end
    return nil
end

-- Whether an entry comes back: not gone, not dated before the clear, seen by `current`, a link.
local function pickable(e, current, cleared)
    if e.gone or e.seenBy ~= current or type(e.itemLink) ~= "string" then return false end
    return not (cleared and (num(e.at) or 0) < cleared)
end

--- The entries to restore: this session's (`@<start>`), seen by `current`, not gone, not dated
--- before `cleared` (a drop in the clear's own second is kept), oldest first by `at` (a tie keeps
--- the log's order), the newest `max`.
--- @param groups table the log's groups, oldest first
--- @param start number the session start
--- @param current string|nil your recorder key
--- @param max number
--- @param cleared number|nil the live feed's last clear (time()), or nil
--- @return table { { group, entry, feedKey }, ... }
function FR.Pick(groups, start, current, max, cleared)
    local suffix, out = "@" .. tostring(start), {}
    if not current then return out end
    for _, g in ipairs(type(groups) == "table" and groups or {}) do
        local feedKey = sessionFeedKey(g, suffix)
        if feedKey then
            for _, e in ipairs(type(g.drops) == "table" and g.drops or {}) do
                if pickable(e, current, cleared) then
                    out[#out + 1] = { group = g, entry = e, feedKey = feedKey, n = #out + 1 }
                end
            end
        end
    end
    table.sort(out, function(a, b)
        local x, y = num(a.entry.at) or 0, num(b.entry.at) or 0
        if x ~= y then return x < y end
        return a.n < b.n
    end)
    local cut = {}
    for i = math.max(1, #out - max + 1), #out do cut[#cut + 1] = out[i] end
    return cut
end

--- One pick as LootFeed.Restore's receipt: `looter` = { name, guid, classFile, isSelf } (the guid
--- given by the caller), the entry's epoch turned into the client clock, its History group's
--- place as the drop's group spec, and its kept roll table read back (`roll`, History.RollTable:
--- the restored drop's Rolls box, Forever port design §5.4).
--- @param pick table FR.Pick's
--- @param looter table
--- @param epochNow number time()
--- @param clockNow number GetTime()
--- @return table
function FR.Receipt(pick, looter, epochNow, clockNow)
    local g, e = pick.group, pick.entry
    return {
        link = e.itemLink, itemID = e.itemID, qty = 1, kind = "loot", source = "restore", force = true,
        looter = looter, at = clockNow - (epochNow - (num(e.at) or epochNow)), situation = g.situation,
        roll = NS.History.RollTable(e.rolls),
        group = { key = pick.feedKey, label = g.label, kind = g.kind, instance = g.instance,
            difficulty = g.difficulty, roster = NS.GroupRoster.Copy(g.roster) },
    }
end

-- ── the edge ────────────────────────────────────────────────────────────────────────────────

-- The looter as the roster places them now (their GUID while they are in the group), else as kept.
local function looterOf(e)
    local m = type(e.looter) == "string" and NS.Roster.Resolve(e.looter, e.class) or nil
    return { name = m and (m.fullName or m.name) or e.looter, guid = m and m.guid or nil,
        classFile = m and m.classFile or e.class, isSelf = e.isMine == true }
end

-- The restore in progress: { picks, i } (FR.Step), nil before the first step and after the last.
local run
local stepper

-- The picks, less the entries a live drop of this load already holds (H.Linked): a drop looted
-- between PLAYER_ENTERING_WORLD and the stepped restore's first step (a later frame, or after the
-- combat it waits out) is recorded in this session's group, and is in the feed already.
local function picksNow()
    local H, LF = NS.History, NS.LootFeed
    local hist = H.Store()
    if not hist then return {} end
    local picks = FR.Pick(hist.groups, H.SessionStart(), NS.CharFilter.CurrentKey(), LF.MAX_DROPS, NS.Session.Cleared())
    local linked, out = H.Linked(), {}
    for _, p in ipairs(picks) do
        if not linked[p.entry] then out[#out + 1] = p end
    end
    return out
end

-- One pick into the feed, unless a feed clear since the picks were read (`/dw clear`, Clear on boss
-- kill) dates it before the clear, or it was deleted meanwhile: the clear's rule, as FR.Pick's.
local function restoreOne(p)
    local H, e = NS.History, p.entry
    local cleared = NS.Session.Cleared()
    if e.gone or (cleared and (num(e.at) or 0) < cleared) then return end
    NS.LootFeed.Restore(FR.Receipt(p, looterOf(e), time(), GetTime()), function(id) H.Adopt(id, e) end)
end

--- Rebuild this session's drops from the History log at once (the reload's own path is FR.Step's,
--- a step a frame). Answers how many were handed to the feed.
--- @return number
function FR.Run()
    local picks = picksNow()
    for _, p in ipairs(picks) do restoreOne(p) end
    NS.Debug(TAG, "restored %d drops of this session after a reload", #picks)
    return #picks
end

--- One step of the reload's restore (PL-R-DropWatcher STEP): the picks read on the first step,
--- then drops handed to the feed, oldest first, until `budget` ms of clock have passed (one at
--- least); true once every pick is in. Each is judged as it lands (on WoW Forever with Pawn ~20 ms
--- a gear drop, LibKa0s#152), so 200 of them in the PLAYER_ENTERING_WORLD frame were a 4 s stall:
--- the rows now arrive a step a frame, never in that frame (the stepper's first step is a later
--- frame's), and wait out combat.
--- @param budget number ms
--- @return boolean done
function FR.Step(budget)
    if NS.IsStoodDown() then return true end
    local clock = debugprofilestop
    local t0 = clock and clock()
    if not run then
        run = { picks = picksNow(), i = 1 }
        return #run.picks == 0 and FR.Step(budget) or false   -- the walk is its own step
    end
    -- Your worn items valued first, a step's budget at a time (FeedJudge.WarmScorer).
    if not NS.FeedJudge.WarmScorer(t0, budget) then return false end
    if t0 and clock() - t0 >= budget then return false end
    while run.i <= #run.picks do
        restoreOne(run.picks[run.i])
        run.i = run.i + 1
        if t0 and clock() - t0 >= budget and run.i <= #run.picks then return false end
    end
    NS.Debug(TAG, "restored %d drops of this session after a reload", #run.picks)
    run = nil
    return true
end

--- The restore's progress while it runs: done, total; nil when none runs.
--- @return number|nil, number|nil
function FR.Progress()
    if not run then return nil end
    return run.i - 1, #run.picks
end

--- The reload restore's stepper, for the suites: nil before a reload.
--- @return table|nil
function FR.Stepper() return stepper end

--- PLAYER_ENTERING_WORLD(isInitialLogin, isReloadingUi): the first one of the load, when it is a
--- reload, starts the restore a step a frame (FR.Step); without LibKa0s-Stepper-1.0, at once.
function FR.OnEnteringWorld(isInitialLogin, isReloadingUi)
    if done then return end
    done = true
    if not (isReloadingUi == true and not isInitialLogin) then return end
    local S = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    stepper = S and S:New{ name = "DropWatcher feed restore", step = FR.Step, lifecycle = NS.Lifecycle,
        debug = function(tag, msg) NS.Debug(tag, "%s", msg) end,
        announce = FR.ANNOUNCE_JOB, host = FR.ANNOUNCE_HOST }
    if stepper then stepper:Start() else FR.Run() end
end

-- ── the load-time notice (LN-AD-DropWatcher, the owner's request of 2026-12-23) ───────────────
--
-- The reload's restore is this addon's one load-time indexing: its stepper announces itself as the
-- "drop feed" job through LibKa0s-Stepper-1.0's announcer (one start line, one end line with its time,
-- under the addon's chat prefix). Drop Watcher takes part in no shared library job (no ForeverDB load,
-- no recipe index), so its host lists none. The host is registered once at OnEnable and stays: like
-- the settings category it is setup, and `enabled()` reads the latch at every Begin and line, so a
-- stood-down addon is silent (its canceled run is dropped unprinted by the library) with no Unhost.

FR.ANNOUNCE_HOST = "DropWatcher"
FR.ANNOUNCE_JOB  = "feedRestore"

--- The announcer's `enabled()`: the "Announce load-time indexing in chat" setting, and not stood down,
--- not perf-held and not in test mode.
--- @return boolean
function FR.AnnounceEnabled()
    local db = NS.addon and NS.addon.db
    local p = db and db.profile
    if not (p and type(p.announce) == "table" and p.announce.indexing == true) then return false end
    if NS.IsStoodDown() then return false end
    if NS.Lifecycle and NS.Lifecycle:IsHeld(NS.HOLD_PERF) then return false end
    return NS.State.testMode ~= true
end

local function announceLabel(jobKey)
    if jobKey == FR.ANNOUNCE_JOB then return NS.L["drop feed"] end
    return nil
end

--- Register this addon on the announcer (OnEnable, core/DropWatcher.lua). A no-op when the winning
--- Stepper copy is older than minor 2 and has no Announce. Answers whether it registered.
--- @return boolean
function FR.HostAnnounce()
    local S = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    local A = S and S.Announce
    if type(A) ~= "table" or type(A.Host) ~= "function" then return false end
    A:Host(FR.ANNOUNCE_HOST, { print = function(text) NS.Print(text) end, enabled = FR.AnnounceEnabled,
        label = announceLabel, L = NS.L })
    return true
end

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    if stepper then stepper:Cancel() end   -- the progress is kept: the stand-up goes on from it
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if stepper and run then stepper:Start() end
end

-- ── events ──────────────────────────────────────────────────────────────────────────────────

-- PLAYER_ENTERING_WORLD is shared (core/DropWatcher.lua's dispatcher).
NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { "PLAYER_ENTERING_WORLD", "OnRestoreWorldEvent" }

function NS.addon.OnRestoreWorldEvent(_, _, isInitialLogin, isReloadingUi)
    FR.OnEnteringWorld(isInitialLogin, isReloadingUi)
end
