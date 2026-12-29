-- tests/perf_ceilings.lua -- the frame-budget scenarios at the addon's data ceilings (performance-§13,
-- LibKa0s#149; Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS, PL-R-DropWatcher step 3).
--
-- Not a suite: tests/perf.lua calls it after tests/perf_budgets.lua and folds its breaches into its
-- exit code. tests/perf_budgets.lua covers every window, transition, settings page and report verb
-- over test mode's samples; this file covers the audit's rows that are over budget only at the
-- ceilings: the live feed at its LootFeed.MAX_DROPS cap in one open group, and each row lands here
-- with the fix that brought it under (PL-R-DropWatcher: <tag>). Same kit, same counters, same
-- judging as tests/perf_budgets.lua (its header says how the figures are read).
--
-- THE VIEWPORT. The harness's frames answer only a height a case set, and the tables draw the
-- viewport's rows alone (the library's W.VirtualBand, LibKa0s#162), so every ScrollFrame here is made VIEWPORT px
-- tall, as the client lays the default window's (600 px, less its title, filter bar, column heads
-- and footer) out.
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two over two runs each:
-- bytes and API calls plus about 2%, rounded up; rows and frames at the larger figure exactly (they
-- are counts, and the same run to run). The Forever profile draws more, shorter rows: it has no
-- Trade window column, whose countdown makes a Retail row taller. The before figures are in each fix's
-- commit and in docs/performance.md -> `## Frame budgets`.

local VIEWPORT = 440
local STEP_DROPS = 50   -- the audit's Forever figures: 50 gear drops re-judged, about 1 s
local SLOW_MS = 7       -- a first valuation's cost; a judge on a fresh scorer values about three
-- The fixed clock: 2026-01-01 12:00 local time (noon in whatever zone the suite runs in), so the
-- log's span covers the same five calendar days everywhere and no day boundary falls near it.
local CLOCK = os.time({ year = 2026, month = 1, day = 1, hour = 12 })

local CEIL = {
    -- VIRT (the Drops table and the compact cards draw the viewport's rows alone)
    drops200Repaint      = { bytes = 665500, api = 642, rows = 28, frames = 0 },
    drops200Search       = { bytes = 666700, api = 642, rows = 28, frames = 0 },
    drops200Card         = { bytes = 414300, api = 424, rows = 14, frames = 0 },
    drops200Scroll       = { bytes = 839400, api = 783, rows = 38, frames = 0 },
    compact200First      = { bytes = 7267500, api = 2002, frames = 164 },
    compact200Repaint    = { bytes = 255300, api = 344, frames = 0 },
    full200Switch        = { bytes = 696700, api = 650, rows = 28, frames = 0 },
    -- CACHE (the History tab's entries kept per group; the warm)
    history5000Warm      = { bytes = 9000000, api = 400, frames = 0 },   -- its step count (and so these) follows the clock
    -- PL-R-DropWatcher review: the entry card waits for its first open and the Character rows come
    -- from the warm (13326000 bytes, 3013 API calls and 447 frames before).
    history5000TabFirst  = { bytes = 10399900, api = 2357, rows = 30, frames = 374 },
    history5000Repaint   = { bytes = 448200, api = 323, rows = 30, frames = 0 },
    history5000Search    = { bytes = 437600, api = 455, rows = 7, frames = 0 },
    -- IR-R-DropWatcher #162: the tables draw through the library's W.VirtualBand, which keeps each
    -- entry's top, height and kind and a measured-height table a layout ({} a SetItems); Expand all
    -- grows its three arrays from the folded log's 30 entries to 5,020 (577700 bytes before).
    history5000ExpandAll = { bytes = 970500, api = 323, rows = 30, frames = 0 },
    history5000Collapse  = { bytes = 134600, api = 488, rows = 0, frames = 0 },   -- IR-R-DropWatcher #162: 130900 before
    history5000Changed   = { bytes = 137600, api = 489, rows = 0, frames = 0 },
    -- CACHE+IDLE (Insights keeps its rows and each row's reads; the warm)
    -- PL-R-DropWatcher review: the warm keeps each row's place (an entry changed meanwhile reads
    -- again there), 5334248 bytes measured (5300000 before). Its step count follows the clock.
    insights5000Warm     = { bytes = 5650000, api = 3000, frames = 0 },
    -- DW-169: the heatmap's 190 frames on the first switch (4020000 bytes, 651 API calls and 94 frames
    -- before), and its 168 cells placed, shaded and given a hover on every layout: 1090000, 482100 and
    -- 496000 bytes and 418, 228 and 264 calls before for Pick, Reset and Changed.
    insights5000First    = { bytes = 8354100, api = 1706, frames = 284 },
    insights5000Pick     = { bytes = 1709800, api = 1248, frames = 18 },
    insights5000Reset    = { bytes = 847100, api = 1058, frames = 0 },
    insights5000Changed  = { bytes = 861400, api = 1094, frames = 0 },
    -- STEP (the reload's restore and the gear re-judge a step at a time; the slow stand-in scorer).
    -- Their step counts follow the clock, and so do the bytes and API calls each step reads.
    restore50Step        = { bytes = 1000000, api = 1600, frames = 0 },
    gear50Step           = { bytes = 450000, api = 340, frames = 0 },
}

return function(loadAddon)
    local PB = dofile("tests/_kit/perf_budget.lua")

    local framesMade, api = 0, nil
    local NS, m = loadAddon({ mock = function(mock)
        local real = mock.CreateFrame
        mock.CreateFrame = function(kind, ...)
            framesMade = framesMade + 1
            local f = real(kind, ...)
            if kind == "ScrollFrame" then f:SetHeight(VIEWPORT) end
            return f
        end
        -- A stepped build reads the clock to keep its step to the budget: the mock's is fixed.
        mock.debugprofilestop = function() return os.clock() * 1000 end
        -- The wall clock pinned (DW-16, issue #16, as tests/perf.lua pins its Insights pass): the
        -- History log below spans the 100 hours before time(), and Insights draws a bar per local
        -- calendar day it covers. Run before 03:00 local, that is six days, not five, and the
        -- Insights rows read 20 more API calls and make 2 more frames than at any other hour.
        -- time(table) still converts, so the day buckets (InsightsFilters.Midnight, DayAfter) work.
        mock.time = function(t) if t == nil then return CLOCK end return os.time(t) end
        api = PB.countCalls(mock)
    end })
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    if NS.ArmSkinPicker then NS.ArmSkinPicker(false) end
    m.seedGearJournal()
    m.advance(0)

    local B = PB.new{ counters = {
        api    = api.count,
        frames = function() return framesMade end,
    } }
    local function flush() m.advance(0) end
    local function spec(name, t)
        t = t or {}
        t.ceilings = CEIL[name]
        return t
    end
    local W, WG, FB, LF = NS.Window, NS.WindowGroup, NS.WindowFilterBar, NS.LootFeed
    local function dropsRows() local d = WG.Drawn(); return d and #d.rows or 0 end
    local function rowsOf(fn) return function() fn(); flush(); return dropsRows() end end

    -- ── the live feed at its cap: test mode's samples, copied into one open group ──
    NS.ShowWindow(); flush()
    NS.SetTestMode(true); flush()
    do
        local samples = LF.Drops("test")
        assert(#samples > 0, "test mode filled the test feed")
        local group = { key = "perf:cap", label = "Perf boss", kind = "encounter" }
        for i = 1, LF.MAX_DROPS do
            local src = samples[(i % #samples) + 1]
            LF.AddTest({ link = src.link, looter = src.looter, group = group, facts = src.facts, me = src.me,
                them = src.them, trade = src.trade, inspect = src.inspect, candidates = src.candidates })
        end
        flush()
        assert(#LF.Drops("test") == LF.MAX_DROPS, "the test feed holds the cap")
    end

    -- ── VIRT: Drops at the cap ──
    B:repaint("drops200Repaint", rowsOf(function() W.Refresh() end), spec("drops200Repaint", { iters = 5 }))
    B:repaint("drops200Search", rowsOf(function() FB.Set("group", "search", "a") end), spec("drops200Search", {
        iters = 5, setup = function() FB.Set("group", "search", ""); flush() end }))
    FB.Set("group", "search", ""); flush()
    do
        local id = LF.Drops("test")[LF.MAX_DROPS].id
        B:transition("drops200Card", rowsOf(function() WG.ToggleExpand(id) end), spec("drops200Card", {
            iters = 5, setup = function() if WG.Expanded() then WG.ToggleExpand(WG.Expanded()); flush() end end }))
        if WG.Expanded() then WG.ToggleExpand(WG.Expanded()); flush() end
    end
    do
        local scroll = W.Frame().panes.group.scroll
        local offset = 0
        rawset(scroll, "GetVerticalScroll", function() return offset end)
        local at = 0
        -- Warm: the band at the top holds fewer rows than one mid-list (its overscan above is
        -- empty), so the first jump grows the pool once to the band's size; later jumps make none.
        offset = 2000; scroll:__fire("OnVerticalScroll", offset); flush()
        offset = 0; scroll:__fire("OnVerticalScroll", offset); flush()
        B:frame("drops200Scroll", rowsOf(function()
            at = at + 1
            offset = (at % 2 == 1) and 2000 or 0   -- a jump past the band each time
            scroll:__fire("OnVerticalScroll", offset)
        end), spec("drops200Scroll", { iters = 6 }))
        offset = 0; scroll:__fire("OnVerticalScroll", 0); flush()
    end
    -- The compact layout's first build in the session (its scroll view, the cards the viewport
    -- holds, the chrome): a layout change, so a transition the first time too (performance-§13).
    B:transition("compact200First", function() NS.SetWindowMode("compact"); flush() end, spec("compact200First"))
    B:repaint("compact200Repaint", function() W.Refresh(); flush() end, spec("compact200Repaint", { iters = 5 }))
    B:transition("full200Switch", rowsOf(function() NS.SetWindowMode("full") end), spec("full200Switch", {
        iters = 5, setup = function() NS.SetWindowMode("compact"); flush() end }))
    NS.SetWindowMode("full"); flush()

    -- ── CACHE: the History log at its ceiling ──
    -- NS.History.CEILING entries in groups of NS.History.MAX_DROPS, newest last, one an hour.
    NS.SetTestMode(false); flush()
    local WH = NS.WindowHistory
    do
        local now, groups, link = m.time(), {}, LF.Drops("live")[1] and LF.Drops("live")[1].link
            or "|cffa335ee|Hitem:212::|h[Perf Crown]|h|r"
        local n = NS.History.CEILING / NS.History.MAX_DROPS
        for gi = 1, n do
            local at = now - (n - gi) * 3600
            local g = { key = "perf" .. gi, label = "Boss " .. gi, kind = "encounter", situation = "dungeon",
                instance = "Temple", at = at, seenBy = "Testchar-Testrealm", drops = {} }
            for di = 1, NS.History.MAX_DROPS do
                g.drops[di] = { itemLink = link, itemID = 212, looter = "M" .. (di % 7) .. "-Realm", class = "WARRIOR",
                    outcome = di % 5 == 0 and "asked" or "seen", at = at + di, quality = 4, equipLoc = "INVTYPE_HEAD",
                    ilvl = 300 + di % 9, me = { verdict = "upgrade", ilvlDelta = 3 }, trade = { state = "likely" },
                    seenBy = "Testchar-Testrealm" }
            end
            groups[gi] = g
        end
        NS.History.Store().groups = groups
        NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED)
        flush()
    end
    local function historyRows() local d = WH.Drawn(); return d and #d.rows or 0 end
    local function hrows(fn) return function() fn(); flush(); return historyRows() end end
    -- The warm, as the window shown on Drops runs it: a step a frame until every group is built.
    B:stepped("history5000Warm", WH.WarmStep, spec("history5000Warm", {
        start = function() NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED); flush() end }))
    -- The tab's first show builds its pane (the column heads, a pool of rows for the viewport): a
    -- tab switch, so a transition the first time too (performance-§13). Its entries and the filter
    -- bar's Character rows come from the warm, so it builds no group and walks no log; its entry
    -- card waits for its first open.
    B:transition("history5000TabFirst", hrows(function() W.SelectTab("history") end), spec("history5000TabFirst"))
    B:repaint("history5000Repaint", hrows(function() W.Refresh() end), spec("history5000Repaint", { iters = 5 }))
    -- Warm: the first search makes each hidden drop's line once (kept after) and the rows it shows.
    FB.Set("history", "search", "M3"); flush(); FB.Set("history", "search", ""); flush()
    B:repaint("history5000Search", hrows(function() FB.Set("history", "search", "M3") end), spec("history5000Search", {
        iters = 3, setup = function() FB.Set("history", "search", ""); flush() end }))
    FB.Set("history", "search", ""); flush()
    local function hentries() return WH.Drawn().entries end
    B:transition("history5000ExpandAll", hrows(function() WH.FoldAll(hentries(), false) end), spec("history5000ExpandAll", {
        iters = 3, setup = function() WH.FoldAll(hentries(), true); flush() end }))
    B:transition("history5000Collapse", hrows(function() WH.FoldAll(hentries(), true) end), spec("history5000Collapse", {
        iters = 3, setup = function() WH.FoldAll(hentries(), false); flush() end }))
    WH.FoldAll(hentries(), true); flush()
    -- One kept entry changed (a recorded drop's refresh, an ask sent): its group alone is built again.
    do
        local groups = NS.History.Store().groups
        local e = groups[#groups].drops[1]
        B:repaint("history5000Changed", hrows(function()
            e.outcome = e.outcome == "asked" and "seen" or "asked"
            NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED, e)
        end), spec("history5000Changed", { iters = 5 }))
    end
    -- ── CACHE+IDLE: Insights over the same log ──
    -- Its first switch (the pane's build and the first pass), a filter pick, Reset, and the pass a
    -- recorded drop's HistoryChanged moves once the burst settles.
    local WI = NS.WindowInsights
    W.SelectTab("group"); flush()
    -- The warm, as the window shown on Drops runs it once the History tab's is done.
    B:stepped("insights5000Warm", WI.WarmStep, spec("insights5000Warm", {
        start = function()
            NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED); flush()
            if WH.Warmer() then WH.Warmer():Cancel() end
        end }))
    -- A tab switch, so a transition the first time too (performance-§13).
    B:transition("insights5000First", function() W.SelectTab("insights"); flush() end, spec("insights5000First"))
    B:repaint("insights5000Pick", function() WI.SetFilter("date", "14"); flush() end, spec("insights5000Pick", {
        iters = 5, setup = function() WI.SetFilter("date", "all"); flush() end }))
    B:repaint("insights5000Reset", function() WI.ResetFilters(); flush() end, spec("insights5000Reset", {
        iters = 5, setup = function() WI.SetFilter("date", "14"); flush() end }))
    do
        local groups = NS.History.Store().groups
        local e = groups[#groups].drops[1]
        B:repaint("insights5000Changed", function()
            e.outcome = e.outcome == "asked" and "seen" or "asked"
            NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED, e)
            m.advance(NS.Constants.INSIGHTS_SETTLE + 0.1); m.__fireTimers(); flush()
        end, spec("insights5000Changed", { iters = 5 }))
    end
    W.SelectTab("group"); flush()

    -- ── STEP: the reload's restore and the gear re-judge on a slow scorer ──
    -- A stand-in for Pawn on WoW Forever (LibKa0s#152): each item a scorer values the first time
    -- costs SLOW_MS of clock (Pawn's own memo after that, per scorer), so a judge on a fresh scorer,
    -- the drop and the worn items it is weighed against, is about 20 ms. STEP_DROPS of this
    -- session's entries come back after a "reload" (FeedRestore.Step), then a gear change re-judges
    -- them (LootFeed.GearStep); each step is judged against the step budget.
    do
        local H, FR = NS.History, NS.FeedRestore
        NS.SetTestMode(true); flush()
        local samples, entries = {}, {}
        for i, d in ipairs(LF.Drops("test")) do samples[i] = d end
        NS.SetTestMode(false); flush()
        -- You wear a sample in each slot one is for, so each drop is weighed against a worn item.
        local SLOT = { INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CHEST = 5,
            INVTYPE_ROBE = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7, INVTYPE_FEET = 8, INVTYPE_WRIST = 9,
            INVTYPE_HAND = 10, INVTYPE_FINGER = 11, INVTYPE_TRINKET = 13, INVTYPE_CLOAK = 15, INVTYPE_WEAPON = 16 }
        for _, d in ipairs(samples) do
            local slot = d.facts and SLOT[d.facts.equipLoc]
            if slot then m.inventory.player[slot] = d.link end
        end
        m.__fire("PLAYER_EQUIPMENT_CHANGED"); m.advance(1); flush()
        for i = 1, STEP_DROPS do
            local src = samples[(i % #samples) + 1]
            entries[i] = { itemLink = src.link, itemID = 212, looter = "M" .. (i % 7) .. "-Realm", class = "WARRIOR",
                outcome = "seen", at = m.time() - STEP_DROPS + i, quality = 4, seenBy = NS.CharFilter.CurrentKey() }
        end
        local groups = H.Store().groups
        groups[#groups + 1] = { key = "perf:restore@" .. tostring(H.SessionStart()), label = "Perf boss",
            kind = "encounter", situation = "dungeon", at = m.time() - STEP_DROPS, drops = entries }
        local function spin(ms)
            local t = os.clock() + ms / 1000
            while os.clock() < t do end
        end
        local realScoring, scored = NS.Scoring, 0
        NS.Scoring = {
            InUse = function() return "pawn" end,
            Scorer = function()
                local valued = {}
                return function(f, _, drop)
                    -- The drop is a new item each time (the samples repeat their links); a worn
                    -- item is valued once per scorer, as Pawn's memo does.
                    if f == drop or not valued[f] then spin(SLOW_MS); valued[f] = true end
                    scored = scored + 1
                    return 100
                end
            end,
        }
        assert(#LF.Drops("live") == 0, "the live feed starts empty")
        B:stepped("restore50Step", FR.Step, spec("restore50Step"))
        assert(#LF.Drops("live") == STEP_DROPS, "every entry came back")
        B:stepped("gear50Step", LF.GearStep, spec("gear50Step", { start = function()
            LF.OnGearChanged()   -- arms the run and takes its first step, untimed here
            if LF.GearRejudge() then LF.GearRejudge():Cancel() end
        end }))
        NS.Scoring = realScoring
        assert(scored > 0, "the stand-in scorer valued the drops")
    end

    return B, function()
        api.restore()
        return B:finish(true)
    end
end
