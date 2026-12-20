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
-- viewport's rows alone (modules/WindowSpan.lua), so every ScrollFrame here is made VIEWPORT px
-- tall, as the client lays the default window's (600 px, less its title, filter bar, column heads
-- and footer) out.
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two over two runs each:
-- bytes and API calls plus about 2%, rounded up; rows and frames at the larger figure exactly (they
-- are counts, and the same run to run). The Forever profile draws more, shorter rows: it has no
-- Trade window column, whose countdown makes a Retail row taller. The before figures are in each fix's
-- commit and in docs/performance.md -> `## Frame budgets`.

local VIEWPORT = 440

local CEIL = {
    -- VIRT (the Drops table and the compact cards draw the viewport's rows alone)
    drops200Repaint      = { bytes = 665500, api = 642, rows = 28, frames = 0 },
    drops200Search       = { bytes = 666700, api = 642, rows = 28, frames = 0 },
    drops200Card         = { bytes = 414300, api = 424, rows = 14, frames = 0 },
    drops200Scroll       = { bytes = 839400, api = 783, rows = 38, frames = 0 },
    compact200First      = { bytes = 7267500, api = 2002, frames = 164 },
    compact200Repaint    = { bytes = 255300, api = 344, frames = 0 },
    full200Switch        = { bytes = 696700, api = 650, rows = 28, frames = 0 },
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
    -- holds, the chrome) is that layout's first open: the open budget, as the window's.
    B:open("compact200First", function() NS.SetWindowMode("compact"); flush() end, spec("compact200First"))
    B:repaint("compact200Repaint", function() W.Refresh(); flush() end, spec("compact200Repaint", { iters = 5 }))
    B:transition("full200Switch", rowsOf(function() NS.SetWindowMode("full") end), spec("full200Switch", {
        iters = 5, setup = function() NS.SetWindowMode("compact"); flush() end }))
    NS.SetWindowMode("full"); flush()

    return B, function()
        api.restore()
        return B:finish(true)
    end
end
