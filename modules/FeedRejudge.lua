local _, NS = ...
-- modules/FeedRejudge.lua — the feed's re-judge path (design spec §6, §7; peeled out of
-- modules/LootFeed.lua, DRW-19): a shown drop judged again, never shown or hidden anew. It extends
-- NS.LootFeed (above), so the feed keeps one surface: SweepTrade, ArmTradeSweep, ScoreRetries,
-- OnInspectDone, Refresh, ApplyBagItem, ReadBagItems, OnGearChanged, and NotePending (the feed's
-- own call when a drop is added or merged).
--
-- THE SCORE RETRY. A scorer answering "pending" is retried on one shared SCORE_RETRY timer,
-- SCORE_TRIES times per drop (NotePending starts a drop's retries once); each retry sends
-- DropUpdated(id, `score`).
--
-- THE TRADE OVER TIME. The estimate is made again at read time's pace: one shared ticker, every
-- TRADE_SWEEP seconds while a live drop's trade is not `no`, re-estimates every drop (so a drop past
-- its rule's window turns `no expired`), and each TradeTimerTick re-estimates your own drops. A
-- changed estimate sends DropUpdated(id, `trade`); your own drop moving off `no` asks for its
-- candidates' inspects then.
--
-- UPDATES. InspectDone(guid) re-judges the drops that looter received and your own drops'
-- candidate of that GUID; GearChanged re-judges you on every drop (and your own drops' trade); your
-- own drop the trade timer matched to its bag item is read from it on each TradeTimerTick
-- (ReadBagItems: the exact level and quality); Refresh reads a shown drop's facts again for its
-- changed link (a merge, modules/CollectFeed.lua's re-read). Each sends DropUpdated(id, cause):
-- `inspect`, `gear`, `bag`, or the cause Refresh is given. Test drops are never updated.
--
-- Stood down, the timers are dropped and the receivers taken down; the stand-up arms the sweep
-- again. The judging itself is modules/FeedJudge.lua's; the drops are the feed's store
-- (NS.LootFeed.Store), read, never replaced.

local LF = NS.LootFeed
local FJ = NS.FeedJudge
local State = NS.State

local TAG = "FEED"

local timers = {}

local function stoodDown()
    return NS.IsStoodDown ~= nil and NS.IsStoodDown()
end

local function send(msg, id, cause)
    NS.addon:SendMessage(msg, id, cause)
end

local function liveDrops() return LF.Store().live.drops end

-- ── the score retry ─────────────────────────────────────────────────────────────────────────

local function scorePending(rec) return NS.FeedRecords.ScorePending(rec) end

local retryScores

local function armScoreRetry()
    if timers.score or stoodDown() then return end
    timers.score = C_Timer.NewTimer(LF.SCORE_RETRY, function()
        timers.score = nil
        retryScores()
    end)
end

--- A drop's first pending score starts its retries; a drop that has used them up keeps its answer.
--- The feed's own call (a drop added, merged or re-judged); a view never calls it.
--- @param rec table
function LF.NotePending(rec)
    if rec.test or rec.scoreTries ~= nil or not scorePending(rec) then return end
    rec.scoreTries = 0
    NS.Debug("SCORE", "drop %s: the scorer is not ready, retrying up to %d times", rec.id, LF.SCORE_TRIES)
    armScoreRetry()
end

retryScores = function()
    local cfg, again, n = LF.Config(), false, 0
    for _, rec in ipairs(liveDrops()) do
        if rec.scoreTries and rec.scoreTries < LF.SCORE_TRIES then
            rec.scoreTries = rec.scoreTries + 1
            n = n + 1
            FJ.JudgeMe(rec, cfg.verdict)
            FJ.JudgeLooter(rec, cfg, false)
            if scorePending(rec) and rec.scoreTries < LF.SCORE_TRIES then again = true end
            send(NS.MSG.DROP_UPDATED, rec.id, "score")
        end
    end
    NS.Debug("SCORE", "score retry: %d drops re-scored, still pending=%s", n, again)
    if again then armScoreRetry() end
end

--- The score retry's state (diagnostics): drops still retrying a pending score, drops that used
--- up their tries still pending, and whether the shared timer is armed. Read-only.
--- @return table { pending, spent, armed }
function LF.ScoreRetries()
    local s, out = State.feed, { pending = 0, spent = 0, armed = timers.score ~= nil }
    if not s then return out end
    for _, rec in ipairs(s.live.drops) do
        if rec.scoreTries and scorePending(rec) then
            if rec.scoreTries < LF.SCORE_TRIES then out.pending = out.pending + 1 else out.spent = out.spent + 1 end
        end
    end
    return out
end

-- ── the trade over time ─────────────────────────────────────────────────────────────────────

-- One drop's trade made again; true when it moved. Your own drop moving off `no` asks for its
-- candidates' inspects (they were skipped while it could not trade).
local function reestimate(rec, cfg)
    local old = rec.trade
    if rec.isMine then FJ.Estimate(rec, rec.me, cfg, nil) else FJ.Estimate(rec, rec.them, cfg, rec.inspect) end
    if NS.FeedRecords.SameTrade(old, rec.trade) then return false end
    if rec.isMine and old and old.state == "no" and rec.trade.state ~= "no" then
        FJ.JudgeCandidates(rec, cfg, true)
    end
    return true
end

-- Someone else's collectible stays out: its `unknown` would keep the sweep ticking all session.
local function mayChange(rec)
    if rec.test or rec.trade == nil then return false end
    return rec.isMine or (rec.trade.state ~= "no" and not NS.Collectibles.IsFeedOnly(rec))
end

--- Re-estimate the live drops' trade (your own only, with `mineOnly`), sending DropUpdated(id,
--- `trade`) for each that moved. Answers how many moved.
--- @param mineOnly boolean|nil
--- @return number
function LF.SweepTrade(mineOnly)
    if stoodDown() then return 0 end
    local cfg, n = LF.Config(), 0
    for _, rec in ipairs(liveDrops()) do
        if mayChange(rec) and (rec.isMine or not mineOnly) and reestimate(rec, cfg) then
            n = n + 1
            send(NS.MSG.DROP_UPDATED, rec.id, "trade")
        end
    end
    if n > 0 then NS.Debug("TRADE", "trade re-estimated: %d drops moved%s", n, mineOnly and " (your own)" or "") end
    return n
end

-- Whether any live drop's trade may still move (a group drop not yet `no`).
local function sweepWanted()
    for _, rec in ipairs(liveDrops()) do
        if mayChange(rec) and not rec.isMine then return true end
    end
    return false
end

local function stopSweep()
    if timers.sweep then timers.sweep:Cancel() end
    timers.sweep = nil
end

--- Start the shared trade sweep when a live drop needs it and none runs; it stops itself once
--- every group drop's trade is `no`.
function LF.ArmTradeSweep()
    if timers.sweep or stoodDown() or not sweepWanted() then return end
    timers.sweep = C_Timer.NewTicker(LF.TRADE_SWEEP, function()
        LF.SweepTrade(false)
        if not sweepWanted() then stopSweep() end
    end)
end

-- ── updates ─────────────────────────────────────────────────────────────────────────────────

--- An inspect job ended: re-judge that looter's drops and your own drops' candidate of that GUID.
--- @param guid any
function LF.OnInspectDone(guid)
    if stoodDown() or not NS.Compat.IsSafeKey(guid) then return end
    local cfg, n = LF.Config(), 0
    for _, rec in ipairs(liveDrops()) do
        local hit = rec.looter.guid == guid and not rec.isMine
        if hit or (rec.isMine and rec.candidates and rec.candidates[guid]) then
            FJ.JudgeLooter(rec, cfg, false)
            LF.NotePending(rec)
            n = n + 1
            send(NS.MSG.DROP_UPDATED, rec.id, "inspect")
        end
    end
    if n > 0 then NS.Debug("EVAL", "re-judged %d drops after an inspect", n) end
end

-- A shown drop judged again on new facts: for you, its looter (no inspect asked) and the trade.
local function rejudge(rec, facts, cause)
    rec.facts = facts
    local cfg = LF.Config()
    FJ.JudgeMe(rec, cfg.verdict)
    FJ.JudgeLooter(rec, cfg, false)
    LF.NotePending(rec)
    if NS.DebugLog:IsEnabled() then   -- the level and the estimate are written out: never while logging is off
        NS.Debug("EVAL", "drop %s re-judged (%s): ilvl %s, me=%s them=%s trade=%s", rec.id, cause,
            FJ.IlvlOf(rec), FJ.VerdictOf(rec.me), FJ.VerdictOf(rec.them), FJ.TradeOf(rec))
    end
    send(NS.MSG.DROP_UPDATED, rec.id, cause)
end

--- Read a shown drop's facts again for its (changed) link and re-judge it, sending
--- DropUpdated(id, cause) once they are in. Answers `merged` (the merge's status).
--- @param rec table
--- @param cause string
--- @return string
function LF.Refresh(rec, cause)
    local gen, link = LF.Generation(), rec.link
    local facts = NS.ItemFacts.Request(link, function(f)
        if gen == LF.Generation() and not stoodDown() and f and rec.link == link then rejudge(rec, f, cause) end
    end)
    if facts then rejudge(rec, facts, cause) end
    return "merged"
end

--- Your own drop matched to its bag item (the trade timer's entry `e`, ui spec §0): it keeps the
--- bag item's link when that is more complete, and reads its level and quality from the bag item
--- (NS.ItemRead.ItemLevelAt / QualityAt, always exact). Re-judged, with DropUpdated(id, `bag`),
--- only when something moved. Answers whether it did.
--- @param rec table
--- @param e table { link, bag, slot }
--- @return boolean
function LF.ApplyBagItem(rec, e)
    local IR = NS.ItemRead
    local link = IR.BetterLink(rec.link, e.link) or rec.link
    local base = NS.ItemFacts.Get(link)
    if not base then return false end
    local ilvl, quality = IR.ItemLevelAt(e.bag, e.slot), IR.QualityAt(e.bag, e.slot)
    local new, f = NS.FeedRecords.Overlay(base, ilvl, quality), rec.facts
    if link == rec.link and f and f.ilvl == new.ilvl and f.quality == new.quality and f.ilvlSource == new.ilvlSource
        and f.qualitySource == new.qualitySource then
        return false
    end
    NS.Debug(TAG, "drop %s: read from its bag item %s:%s, ilvl %s, quality %s", rec.id, e.bag, e.slot,
        ilvl, quality)
    rec.link = link
    rejudge(rec, new, "bag")
    return true
end

--- Every own live drop the trade timer matched to a bag item, read from it (ApplyBagItem).
function LF.ReadBagItems()
    local TT = NS.TradeTimer
    if stoodDown() or not TT then return end
    for _, rec in ipairs(liveDrops()) do
        local e = rec.isMine and not rec.test and TT.ForDrop(rec.id)
        if e and e.bag and e.slot then LF.ApplyBagItem(rec, e) end
    end
end

-- THE GEAR RE-JUDGE IS STEPPED (PL-R-DropWatcher STEP). On WoW Forever with Pawn a gear drop's
-- judge costs ~20 ms (LibKa0s#152), so every live drop in one frame was a second's stall on a weapon
-- swap, in combat too. A change takes the live drops newest first (the rows on screen) and judges
-- them about Stepper.BUDGET_MS of clock a step: the first step in the change's own frame, the rest
-- a step a frame through LibKa0s-Stepper-1.0 (paused in combat, canceled at the stand-down). A
-- change while one runs starts over on the newest gear; a drop a clear removed meanwhile is skipped.
local gear          -- { gen, drops (newest first), i, n }
local gearStepper
local STEP_MS = 5   -- LibKa0s-Stepper-1.0's BUDGET_MS, the owner's step budget

--- One step of the gear re-judge: drops judged until `budget` ms of clock have passed (one at
--- least); true once every drop is judged (or nothing is left to judge).
--- @param budget number ms
--- @return boolean done
function LF.GearStep(budget)
    local run = gear
    if not run or stoodDown() or run.gen ~= LF.Generation() then
        gear = nil
        return true
    end
    local clock = debugprofilestop
    local t0 = clock and clock()
    if not FJ.WarmScorer(t0, budget) then return false end
    if t0 and clock() - t0 >= budget then return false end
    local cfg = LF.Config()
    while run.i <= #run.drops do
        local rec = run.drops[run.i]
        run.i = run.i + 1
        -- A drop the feed no longer holds (a clear, a RemoveWhere; neither moves the generation)
        -- is never judged again.
        if LF.Get(rec.id) == rec then
            FJ.JudgeMe(rec, cfg.verdict)
            if rec.isMine then FJ.JudgeLooter(rec, cfg, false) end
            LF.NotePending(rec)
            send(NS.MSG.DROP_UPDATED, rec.id, "gear")
        end
        if t0 and clock() - t0 >= budget and run.i <= #run.drops then return false end
    end
    NS.Debug("EVAL", "re-judged %d drops after a gear change", #run.drops)
    gear = nil
    return true
end

--- The gear re-judge's stepper, for the suites: nil before the first change that needed one.
--- @return table|nil
function LF.GearRejudge() return gearStepper end

local function newGearStepper()
    local S = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    if not S then return nil end
    return S:New{ name = "DropWatcher gear re-judge", step = LF.GearStep, lifecycle = NS.Lifecycle,
        debug = function(tag, msg) NS.Debug(tag, "%s", msg) end }
end

--- Your gear moved: re-judge you on every drop, and your own drops' trade, a step at a time.
function LF.OnGearChanged()
    if stoodDown() then return end
    local drops, order = liveDrops(), {}
    if #drops == 0 then return end
    for i = #drops, 1, -1 do order[#order + 1] = drops[i] end
    gear = { gen = LF.Generation(), drops = order, i = 1 }
    if gearStepper then gearStepper:Cancel() end
    if LF.GearStep(STEP_MS) then return end
    gearStepper = gearStepper or newGearStepper()
    if gearStepper then
        gearStepper:Start()
    else
        while not LF.GearStep(math.huge) do end   -- no stepper library: the rest at once, as before
    end
end

-- ── messages and the lifecycle ──────────────────────────────────────────────────────────────

-- The bus receivers: tracked, so the stand-down takes them down and the stand-up replays them.
-- Without the bus library they are bare targets, unregistered here instead
-- (NS.Bus.tracked, core/Bus.lua's answer, says which).
local target = NS.Bus:NewTarget()

local function listen()
    if not target then return end
    target:RegisterMessage(NS.MSG.INSPECT_DONE, function(_, guid) LF.OnInspectDone(guid) end)
    target:RegisterMessage(NS.MSG.GEAR_CHANGED, function() LF.OnGearChanged() end)
    target:RegisterMessage(NS.MSG.TRADE_TIMER_TICK, function()
        LF.ReadBagItems()
        LF.SweepTrade(true)
    end)
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    if gearStepper then gearStepper:Cancel() end
    gear = nil
    if timers.score then timers.score:Cancel() end
    stopSweep()
    timers = {}
    if target and not NS.Bus.tracked then target:UnregisterAllMessages() end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
    LF.ArmTradeSweep()
end
