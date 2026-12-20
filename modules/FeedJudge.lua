local _, NS = ...
-- modules/FeedJudge.lua — the feed's judge (design spec §6, §7; peeled out of modules/LootFeed.lua,
-- DRW-19): your verdict, the pre-looter gates' context, the looter's side (their inspect, their
-- verdict, and the trade estimate with the trade timer folded in), and your own drop's candidates.
--
-- Each function judges one drop table `rec` in place (`rec.me`, `rec.them`, `rec.inspect`,
-- `rec.trade`, `rec.candidates`) on the config the feed hands it (NS.LootFeed.Config, or its
-- `verdict` alone, NS.LootFeed.VerdictConfig); it keeps no state of its own. The feed
-- (modules/LootFeed.lua) calls it when a drop is admitted or merged, and its re-judge path
-- (modules/FeedRejudge.lua) on a score retry, a trade sweep, an inspect, a gear change or new facts.
--
-- PERF. `evaluate` and `quality.gate` note `feed.add` as their parent while NS.LootFeed.Receive is
-- open (NS.LootFeed.Receiving, its depth counter) and `false` (Perf 15: top level) outside it.

NS.FeedJudge = NS.FeedJudge or {}
local FJ = NS.FeedJudge
local C = NS.Constants
local Perf = NS.Perf

local function parent() return NS.LootFeed.Receiving() and "feed.add" or false end

local function now() return GetTime() end

local function scorer(vcfg)
    local S = NS.Scoring
    if type(S) == "table" and type(S.Scorer) == "function" then return S.Scorer(vcfg) end
    return nil
end

-- The kernel's opts from the verdict's config (LootFeed.VerdictConfig, or LootFeed.Config's `verdict`).
local function evalOpts(vcfg)
    return { sidegradeBand = vcfg.sidegradeBand, compareOwned = vcfg.compareOwned, scorer = scorer(vcfg),
        verdictMode = vcfg.verdictMode }
end

local function evaluate(facts, candidate, opts)
    local t0 = Perf.on and debugprofilestop()
    local out = NS.Evaluate.Evaluate(facts, candidate, opts)
    if t0 then Perf.Note("evaluate", debugprofilestop() - t0, parent()) end
    return out
end

-- LibKa0s#152 on the feed's own judge (it judges through the kernel views, never v:JudgeFacts, so
-- the library's judge cache is not on its path): your scorer and candidate kept per gear snapshot,
-- scorer in use, weights table and NS.Scoring table, for at most the library's SCORER_TTL seconds
-- (an edit in Pawn's own window tells no one). So a Pawn scorer's memo of each item it valued lives
-- across drops: the items you wear are valued once a snapshot, not once a drop (~20 ms a gear drop
-- on WoW Forever with Pawn before). The candidate's spec preferences are read each call.
local judge
local SCORER_TTL = NS.Verdict and NS.Verdict.Gear and NS.Verdict.Gear.SCORER_TTL or 10

local function judgeCache(vcfg)
    local S, snap = NS.Scoring, NS.Gear.Snapshot()
    local use = type(S) == "table" and type(S.InUse) == "function" and S.InUse(vcfg) or nil
    local t, c = now(), judge
    if c and c.S == S and c.snap == snap and c.use == use and c.weights == vcfg.weights and t - c.at < SCORER_TTL then
        return c
    end
    c = { S = S, snap = snap, use = use, weights = vcfg.weights, at = t, scorer = scorer(vcfg) }
    judge = c
    return c
end

local function cachedCandidate(vcfg, c)
    local cand = c.cand
    if not cand then
        cand = NS.Gear.Candidate()
        c.cand, c.key = cand, NS.ClassData.SpecKey(cand.classFile, cand.specID, cand.tree) or cand.specID
    end
    local undesired = vcfg.undesired and c.key and vcfg.undesired[c.key]
    cand.prefs = type(undesired) == "table" and { undesired = undesired } or nil
    cand.undesiredBySpec = vcfg.undesired
    return cand
end

--- Value the items you wear with the kept scorer, ahead of the drops (PL-R-DropWatcher STEP): the
--- first judge on a new snapshot values the drop and the worn item it is weighed against, ~20 ms on
--- WoW Forever with Pawn, more than a step's budget in one judge. A stepped re-judge calls this
--- first: it values worn items until `budget` ms of clock have passed since `t0` (one at least) and
--- answers true once every one is valued (at once with no scorer). The scorer's own memo (Pawn's)
--- keeps each value, so the judges after it value the drop alone.
--- @param t0 number|nil the step's start (debugprofilestop), nil with no clock
--- @param budget number ms
--- @return boolean done
function FJ.WarmScorer(t0, budget)
    local vcfg = NS.LootFeed.VerdictConfig()
    local c = judgeCache(vcfg)
    if not c.scorer then return true end
    local cand = cachedCandidate(vcfg, c)
    local w = c.warm
    if not w then
        w = { list = {}, i = 1 }
        for _, f in pairs(type(cand.gear) == "table" and cand.gear or {}) do
            if type(f) == "table" then w.list[#w.list + 1] = f end
        end
        c.warm = w
    end
    local clock = debugprofilestop
    while w.i <= #w.list do
        local f = w.list[w.i]
        w.i = w.i + 1
        pcall(c.scorer, f, cand, f)
        if t0 and clock and clock() - t0 >= budget and w.i <= #w.list then return false end
    end
    return true
end

--- Your verdict on `rec`, into `rec.me`. Heirloom protection (`comparison.heirloomProtect`) is
--- yours alone: a looter's heirloom slot is judged plainly, so a real upgrade for them never reads
--- as one they would give away. A collectible's is its collection verdict
--- (NS.Collectibles.Verdict), never the gear kernel's, and so are a lockbox's, a container's, a
--- reagent's and an item of no kind's (their kind word, RX-04), on Always watch or not. The list is
--- read once, when the drop is admitted (`rec.forced`: FeedFilter's answer, or the list itself for
--- a restored or test drop; Never watch wins), and every later judge (the score retry, a gear
--- change, a refresh) keeps that answer: a list change applies to new drops only, so a shown drop
--- never leaves the collect path untold.
--- @param rec table the drop (or a stand-in with `facts` and `forced`)
--- @param vcfg table the verdict's config alone (LootFeed.VerdictConfig, or LootFeed.Config()'s `verdict`)
function FJ.JudgeMe(rec, vcfg)
    rec.me = NS.Collectibles.Verdict(rec.facts, rec.forced == true)   -- nil for gear and a tier token
    if rec.me then return end
    local c = judgeCache(vcfg)
    local opts = { sidegradeBand = vcfg.sidegradeBand, compareOwned = vcfg.compareOwned, scorer = c.scorer,
        verdictMode = vcfg.verdictMode, heirloomProtect = vcfg.heirloomProtect == true }
    rec.me = evaluate(rec.facts, cachedCandidate(vcfg, c), opts)
end

-- Your average equipped item level (shirt and tabard aside), or nil (NS.FeedFilter.AverageIlvl).
local function myIlvl() return NS.FeedFilter.AverageIlvl(NS.Gear.Snapshot().equipped) end

local function timedGate(quality, mode, ctx)
    local t0 = Perf.on and debugprofilestop()
    local pass, threshold, reason = NS.QualityGate.Passes(quality, mode, ctx)
    if t0 then Perf.Note("quality.gate", debugprofilestop() - t0, parent()) end
    return pass, threshold, reason
end

--- The pre-looter gates' context for NS.FeedFilter.PassesForMe (Forever port design §11.1): a test
--- drop skips them, a restored one the filters; a drop with a roll table is rolled on (the catch-all
--- kind's, RX-04); your verdict lands on `rec` through JudgeMe.
--- @param rec table
--- @param cfg table LootFeed.Config()
--- @return table ctx
function FJ.GateCtx(rec, cfg)
    return { cfg = cfg, skipFilter = rec.test or rec.source == "restore", skipQuality = rec.test,
        rolled = rec.rolled or rec.roll ~= nil,
        myIlvl = cfg.minIlvlMode == "relative" and myIlvl() or nil, gear = NS.Gear.Qualities(), passes = timedGate,
        mode = NS.QualityGate.ResolveMode(cfg.qualityMode, NS.Situations.QualityOverride(rec.situation)),
        judge = function(forced) rec.forced = forced; FJ.JudgeMe(rec, cfg.verdict); return rec.me end }
end

local CHECKING = { pending = true, combatParked = true }

-- The looter's inspect as the drop shows it.
local function inspectState(guid)
    if not (guid and NS.Roster.Get(guid)) then return { status = "unavailable", reason = "notInGroup" } end
    local e = NS.Inspect.Get(guid)
    if not e then return { status = "pending" } end
    return { status = e.status, reason = e.reason, at = e.at, specID = e.specID, gear = e.gear }
end

--- Your own drop's estimate with the trade timer's exact read folded in (spec §7.1): `yes`
--- (`timer`, with `expiresAt` and the seconds left) while its countdown is live, `no expired`
--- (`timer`) once the window it showed has run out. An item that never showed a window (no
--- trade-time line from its first read) inside the rule's window is `no upgradeForYou` (`timer`):
--- the game took it as an upgrade for you, with the rule's item levels when it read one. The
--- rule's estimate stands for anyone else's
--- drop, a test drop, a bind answer (warbound, bonus roll, BoE), a drop no bag item has matched,
--- and a BoE entry, which has no window.
--- @param rec table the drop
--- @param est table NS.TradeRules.Estimate's answer
--- @return table
function FJ.FoldTimer(rec, est)
    local TT = NS.TradeTimer
    if not (rec.isMine and not rec.test and TT and est.basis ~= "bind") then return est end
    local e = TT.ForDrop(rec.id)
    if not e or e.permanent then return est end
    if e.expired and not e.hadWindow and est.reasonKey ~= "expired" then
        local args = est.reasonKey == "upgradeForLooter" and est.args or {}
        return { state = "no", reasonKey = "upgradeForYou", basis = "timer", args = args, rule = est.rule }
    end
    if e.expired then
        return { state = "no", reasonKey = "expired", basis = "timer", args = { 0, C.TRADE_WINDOW },
            rule = est.rule }
    end
    if not e.expiresAt then return est end
    return { state = "yes", reasonKey = "timer", basis = "timer", args = { TT.Remaining(e) },
        expiresAt = e.expiresAt, rule = est.rule }
end

--- The trade estimate of `rec` on `looterEval` (the looter's verdict: yours for your own drop, nil
--- while it has none), into `rec.trade`; `insp` is the looter's inspect state (nil for your own
--- drop and a collectible).
--- @param rec table
--- @param looterEval table|nil
--- @param cfg table LootFeed.Config()
--- @param insp table|nil
function FJ.Estimate(rec, looterEval, cfg, insp)
    local f = rec.facts
    local facts = f and { ilvl = f.ilvl, bindType = f.bindType, warbound = f.warbound, bonusRoll = rec.bonusRoll }
    local t = now()
    local ctx = { situation = rec.situation, rules = cfg.rules, now = t, droppedAt = rec.at,
        collectible = NS.Collectibles.IsFeedOnly(rec) }
    if insp then
        if looterEval then
            ctx.inspectAge = insp.at and t - insp.at
        else
            ctx.inspectReason = insp.reason or insp.status
        end
    end
    rec.trade = FJ.FoldTimer(rec, NS.TradeRules.Estimate(facts, looterEval, ctx))
end

-- One other member, judged for your own drop.
local function candidateEntry(rec, m, cfg, ask)
    if ask then NS.Inspect.Request(m.guid, NS.Inspect.PRIORITY.offer) end
    local e = { guid = m.guid, name = m.fullName or m.name, classFile = m.classFile }
    local cand = NS.Inspect.Candidate(m.guid)
    if cand then
        e.status, e.eval = "ready", evaluate(rec.facts, cand, evalOpts(cfg.verdict))
        return e
    end
    local entry = NS.Inspect.Get(m.guid)
    e.status = CHECKING[entry and entry.status] and "checking" or "unavailable"
    return e
end

--- Your own drop: every other member judged, into `rec.candidates`; their inspects asked for
--- (`request`) only while it may trade. A collectible is judged for nobody (none asked for, here and
--- through the re-judge path's re-estimate alike).
--- @param rec table
--- @param cfg table LootFeed.Config()
--- @param request boolean
function FJ.JudgeCandidates(rec, cfg, request)
    if NS.Collectibles.IsFeedOnly(rec) then
        rec.candidates = {}
        return
    end
    local ask = request and not rec.test and rec.trade.state ~= "no"
    local out = {}
    for _, m in ipairs(NS.Roster.Members()) do
        if not m.isPlayer and m.guid then out[m.guid] = candidateEntry(rec, m, cfg, ask) end
    end
    rec.candidates = out
end

--- The looter's side: their verdict and the trade estimate (yours, for your own drop). `request`
--- asks for the inspects the drop needs; a re-judge never does, so a failed inspect is not re-queued
--- by its own InspectDone. A looter who left the group after a read keeps that read and the
--- verdict judged from it (feedback-21 H2, R4): a later re-judge (a score retry, another source's
--- relink, an inspect job ending after the roster prune) has nothing newer to judge them on.
--- @param rec table
--- @param cfg table LootFeed.Config()
--- @param request boolean
function FJ.JudgeLooter(rec, cfg, request)
    if rec.isMine then
        FJ.Estimate(rec, rec.me, cfg, nil)
        return FJ.JudgeCandidates(rec, cfg, request)
    end
    if NS.Collectibles.IsFeedOnly(rec) then   -- judged for you alone: no inspect, no Them
        rec.them = nil
        return FJ.Estimate(rec, nil, cfg, nil)
    end
    local guid = rec.looter.guid
    local inGroup = guid and NS.Roster.Get(guid) ~= nil
    local kept = not inGroup and type(rec.inspect) == "table" and type(rec.inspect.gear) == "table"
    if not kept then
        if request and inGroup and not rec.test then NS.Inspect.Request(guid, NS.Inspect.PRIORITY.looter) end
        rec.inspect = inspectState(guid)
        local cand = inGroup and NS.Inspect.Candidate(guid) or nil
        rec.them = cand and evaluate(rec.facts, cand, evalOpts(cfg.verdict)) or nil
    end
    FJ.Estimate(rec, rec.them, cfg, rec.inspect)
end

-- ── how a judged drop reads in the log ──────────────────────────────────────────────────────

--- A verdict's word, or `-` without one.
function FJ.VerdictOf(eval) return eval and eval.verdict or "-" end

--- A drop's level and where it came from (`311 (detailed)`), for the FEED and EVAL lines: what a
--- misread drop is diagnosed from.
function FJ.IlvlOf(rec)
    local f = type(rec.facts) == "table" and rec.facts or {}
    return ("%s (%s)"):format(tostring(f.ilvl), tostring(f.ilvlSource or "?"))
end

--- A drop's trade estimate with its reason (`likely/notUpgrade`), or `-` without one.
function FJ.TradeOf(rec)
    local t = rec.trade
    if not t then return "-" end
    return t.reasonKey and (tostring(t.state) .. "/" .. tostring(t.reasonKey)) or tostring(t.state)
end
