-- tests/perf_budgets.lua -- the frame-budget scenarios of tests/perf.lua (performance-§13,
-- LibKa0s#149), on an environment of their own.
--
-- Not a suite (tests/run.lua does not list it): tests/perf.lua calls it after its own scenarios and
-- before its report, and folds the breach count into its exit code. It builds a FRESH addon through
-- perf.lua's one loader and mock builder (perf.lua's scenarios leave a raid group, a shown Rolls
-- panel and a compact round trip behind), with the mock's gear journal seeded, so test mode fills
-- from real-looking items as tests/test_test_mode.lua's cases do.
--
-- Every check goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line. Wall
-- clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine factor:
-- first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic figures
-- are held strictly to CEIL: bytes allocated (gross, the collector stopped), client API calls
-- (PB.countCalls, wrapped before the files load so a file that captures a global at load counts
-- too), frames created, AceGUI widgets acquired, and per scenario the rows drawn or the report
-- lines written. The frames are the mock's, so the ms is this addon's Lua alone; the frame, row and
-- widget counts carry the in-client cost, and a count that grows is the regression this file exists
-- to catch. Each timed body ends with `m.advance(0)`, so the work a message or a coalesced repaint
-- defers to the next frame is charged to the check that caused it.
--
-- WHAT IS COVERED, by the audit's rows (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS,
-- inputs/audit/DropWatcher.md):
--   W1      the main window's first open (empty feed), hide and re-show;
--   S-4     test mode's start (its first in the session, and again) and end (the 40 samples, eight
--           groups), and a simulation's start (solo);
--   W2/W3   the Drops tab's repaint over test mode's 40 rows, every group open;
--   W4      a search write and a View pick on Drops (the filter repaint; the box's own debounce is
--           LibKa0s's, test_window_shell);
--   W5      the tab switches Drops -> History -> Insights -> Drops, first and again;
--   W6/W7   the History tab's repaint and Collapse all over test mode's sample log;
--   W8      an Insights filter pick and Reset filters over the same log;
--   W9      full -> compact (first, the cards' build, and again) -> full, and the compact repaint;
--   W10     fold and unfold;
--   W11     a Drops row's detail card and a History entry's card, opened and closed;
--   W12     the Offer panel's first open and a re-open (Seta in the group, so a drop of yours offers);
--   W15     the message editor's first open;
--   settings every page's first draw and each tab of it: the host-built pieces (Drops' Situations
--           table, Quality readout, Item lists tab and History tail; Messages' Templates tab;
--           Window's Columns note and Cards preview) draw inside them;
--   reports the verbs that walk SavedVariables or can pass REPORT_SYNC_LINES: `/dw diagnostics`,
--           `/dw situation`, `/dw list`, `/dw profile`, `/dw whitelist list`, `/dw blacklist list`.
-- AT THE CEILINGS (tests/perf_ceilings.lua, which tests/perf.lua runs next): Drops at 200 rows in one
-- group, History and Insights at 5,000 kept entries (their warms as B:stepped checks, the first
-- switches as transitions), full <-> compact at 200, and the reload's restore and the gear re-judge
-- a step at a time with a Forever-with-Pawn stand-in scorer. Every stepped build is measured there.
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two over two runs each,
-- plus about 2%, rounded up (a byte ceiling never below 200). A count that has to grow moves its row
-- in the same commit, and the commit says why.
--
-- DW-26B (DropWatcher#26): test mode's fortieth sample, the Darkmoon card, is one more row wherever the
-- samples draw, on the full window, the compact one and under the offer dialog, so testModeOn*, drops*,
-- offer*, compact*, fullSwitch, unfold and tabDrops each moved by that row (11130100 bytes and 297
-- frames before for the first start). page_comparison_Unwantedtypes took a string table's growth of
-- 327680 bytes that landed elsewhere before the new words (on Forever it moved to page_messages_Templates,
-- off page_window).
--
-- TS-1 and TS-3 of docs/test-sim/2026-12-30/: test mode's History went from 26 groups to 30, so the
-- History rows (four more headers), insightsPick (six more bar frames) and insightsReset moved. The
-- interned-string table's growth of 327680 bytes now lands in page_feed_Itemlists on Retail and
-- page_feed_Rolls on Forever (157700 and 367000 before), and 41000 bytes more in page_feed; no page changed.

local CEIL = {
    windowFirstOpen               = { bytes = 4156000, api = 927, rows = 0, frames = 118, widgets = 0 },
    windowHide                    = { bytes = 800, api = 2, frames = 0, widgets = 0 },
    -- PL-R-DropWatcher MEASURE: the reshow runs under the open timer (a clock and a heap read, one
    -- TIMING line), 14200 bytes and 32 API calls before.
    -- IR-R-DropWatcher #162: the tables draw through the library's W.VirtualBand, which keeps each
    -- entry's top, height and kind and a measured-height table a layout ({} a SetItems); 15500 before.
    windowReshow                  = { bytes = 15900, api = 35, rows = 0, frames = 0, widgets = 0 },
    -- PL-R-DropWatcher review: test mode's start measured (S-4). Its sample History is built on the
    -- log's first read (the History warm's step), and a synchronous repaint drops the queued one.
    testModeOnFirst               = { bytes = 11957600, api = 6424, rows = 11, frames = 319, widgets = 0 },
    testModeOn                    = { bytes = 1312000, api = 1732, rows = 11, frames = 0, widgets = 0 },
    -- PL-R-DropWatcher review: one repaint, not two (41900 bytes and 92 API calls before).
    testModeOff                   = { bytes = 20100, api = 33, rows = 0, frames = 0, widgets = 0 },
    dropsRepaint                  = { bytes = 325000, api = 522, rows = 11, frames = 0, widgets = 0 },
    -- IR-R-DropWatcher #162: the tables draw through the library's W.VirtualBand, which keeps each
    -- entry's top, height and kind and a measured-height table a layout ({} a SetItems); 267600 before.
    dropsSearch                   = { bytes = 293600, api = 452, rows = 10, frames = 0, widgets = 0 },
    dropsViewPick                 = { bytes = 138200, api = 265, rows = 2, frames = 0, widgets = 0 },
    -- IR-R-DropWatcher #162: the tables draw through the library's W.VirtualBand, which keeps each
    -- entry's top, height and kind and a measured-height table a layout ({} a SetItems); 309100 before.
    dropsSortPick                 = { bytes = 337300, api = 522, rows = 11, frames = 0, widgets = 0 },
    dropsCardOpen                 = { bytes = 324700, api = 522, rows = 11, frames = 0, widgets = 0 },
    dropsCardClose                = { bytes = 324700, api = 522, rows = 11, frames = 0, widgets = 0 },
    editorFirstOpen               = { bytes = 377800, api = 60, frames = 10, widgets = 0 },
    offerFirstOpen                = { bytes = 933900, api = 679, frames = 21, widgets = 0 },
    offerReopen                   = { bytes = 343900, api = 584, frames = 0, widgets = 0 },
    compactSwitchFirst            = { bytes = 9925200, api = 3045, frames = 223, widgets = 0 },
    compactSwitch                 = { bytes = 400800, api = 739, frames = 0, widgets = 0 },
    compactRepaint                = { bytes = 378700, api = 729, frames = 0, widgets = 0 },
    fullSwitch                    = { bytes = 352200, api = 583, rows = 11, frames = 0, widgets = 0 },
    fold                          = { bytes = 15600, api = 24, frames = 0, widgets = 0 },   -- IR-RV: the title's point read (CompactChrome placedAt)
    unfold                        = { bytes = 341800, api = 585, rows = 11, frames = 0, widgets = 0 },
    -- PL-R-DropWatcher review: the entry card waits for its first open, and the Character rows come
    -- from the warm (6465700 bytes, 1969 API calls and 176 frames before).
    -- IR-R-DropWatcher #162: the tables draw through the library's W.VirtualBand, which keeps each
    -- entry's top, height and kind and a measured-height table a layout ({} a SetItems); and its
    -- bands built with the pane, 4131800 before.
    tabHistoryFirst               = { bytes = 4669000, api = 2208, rows = 6, frames = 103, widgets = 0 },
    -- DW-169: the heatmap When items drop, 168 cells, 13 labels and 9 legend steps made once (9536200
    -- bytes, 1984 API calls and 238 frames before); a pick and a Reset place and shade the cells again
    -- and make each its hover (556200 and 656800 bytes, 735 and 965 calls before), and no frame.
    tabInsightsFirst              = { bytes = 13850300, api = 2964, frames = 423, widgets = 0 },
    tabDrops                      = { bytes = 344100, api = 586, rows = 11, frames = 0, widgets = 0 },
    tabHistory                    = { bytes = 374800, api = 787, rows = 6, frames = 0, widgets = 0 },
    tabInsights                   = { bytes = 20800, api = 27, frames = 0, widgets = 0 },
    historyRepaint                = { bytes = 359900, api = 775, rows = 6, frames = 0, widgets = 0 },
    -- PL-R-DropWatcher review: the card's first open builds it (it moved here from the tab's first
    -- switch; 430000 bytes, 709 API calls and no frame before).
    historyCardOpen               = { bytes = 3264600, api = 1477, rows = 6, frames = 73, widgets = 0 },
    historyCollapseAll            = { bytes = 289700, api = 730, rows = 0, frames = 0, widgets = 0 },
    insightsPick                  = { bytes = 952500, api = 1383, frames = 6, widgets = 0 },
    insightsReset                 = { bytes = 945800, api = 1612, frames = 0, widgets = 0 },
    simStart                      = { bytes = 2382600, api = 1333, frames = 48, widgets = 0, lines = 4 },
    -- LN-AD-DropWatcher: General gains its Chat tab (the load-time notice switch), one more tab button
    -- drawn on every General transition and the AceGUI pool left one deeper for Window › Columns
    -- (364300, 62000, 99000, 107800 and 303100 bytes before; measured on both kit profiles, +2%).
    -- DRW-31 (2026-12-31): the settings review's growth, measured on both kit profiles, +2%. General: the
    -- load-time notice moved in from the Chat tab, which is gone (380400 bytes, 26 widgets before).
    -- Appearance, page_feed: the defaults written into the tooltips (498400 and 1002700 bytes before).
    -- page_alerts: the three toast settings (253500 bytes, 21 widgets before). reportList: `/dw list`
    -- prints those settings (132500 bytes, 210 calls, 209 lines before).
    page_general                  = { bytes = 396900, api = 16, frames = 8, widgets = 29 },
    page_general_Simulator        = { bytes = 65900, api = 3, frames = 0, widgets = 4 },   -- IR-RV: LibKa0s v1.138.0 (Options 43)
    -- RV-DW (LibKa0s#167): the tab draws its fourth row, Tool window scale (102034 -> 126890 bytes on both
    -- kit profiles, 7 -> 8 widgets).
    page_general_Window           = { bytes = 129500, api = 3, frames = 0, widgets = 9 },
    page_general_Appearance       = { bytes = 527500, api = 3, frames = 0, widgets = 49 },
    page_general_Keybindings      = { bytes = 111700, api = 6, frames = 0, widgets = 9 },
    page_feed                     = { bytes = 1065900, api = 37, frames = 29, widgets = 65 },
    page_feed_Quality             = { bytes = 123200, api = 3, frames = 0, widgets = 10 },
    -- DW-26A: the tab draws its twelfth Kinds switch, Tradeable quest items (330859 -> 340803 bytes, 32 ->
    -- 33 widgets), and on Retail the row moves a table growth of 114688 bytes onto Rolls (245106 ->
    -- 359794; without the row it is 245106 again).
    page_feed_Items               = { bytes = 347700, api = 3, frames = 0, widgets = 33 },
    page_feed_Itemlists           = { bytes = 491500, api = 5, frames = 3, widgets = 11 },
    page_feed_Retention           = { bytes = 211900, api = 3, frames = 0, widgets = 18 },
    page_feed_Rolls               = { bytes = 582700, api = 3, frames = 0, widgets = 24 },
    page_comparison               = { bytes = 202200, api = 14, frames = 5, widgets = 14 },
    page_comparison_Weights       = { bytes = 363800, api = 12, frames = 4, widgets = 20 },
    page_comparison_Unwantedtypes = { bytes = 514900, api = 12, frames = 4, widgets = 13 },
    page_messages                 = { bytes = 173100, api = 13, frames = 5, widgets = 11 },
    -- RV-DW: on Retail the extra General row moves a table growth of 327680 bytes onto this tab (84621 ->
    -- 412301; without the row it is 84621 again), as LN-AD-DropWatcher's moved one onto Window, below.
    page_messages_Autoask         = { bytes = 420600, api = 3, frames = 0, widgets = 8 },
    page_messages_Templates       = { bytes = 805200, api = 9, frames = 0, widgets = 43 },
    -- LN-AD-DropWatcher: the Forever kit profile's first draw of Window takes a table growth the extra
    -- General row moved onto it (1114007 -> 1441687 bytes; Retail 1172604, and Messages › Templates and
    -- Alerts › Upgrade glow fell by 230-330 KB): 1197200 before.
    page_window                   = { bytes = 1470600, api = 291, frames = 35, widgets = 48 },
    page_window_Columns           = { bytes = 347400, api = 3, frames = 0, widgets = 31 },
    page_window_Startingview      = { bytes = 261500, api = 3, frames = 0, widgets = 22 },
    page_window_Icons             = { bytes = 277100, api = 7, frames = 0, widgets = 28 },
    page_alerts                   = { bytes = 308300, api = 12, frames = 4, widgets = 26 },
    page_alerts_Upgradeglow       = { bytes = 683100, api = 3, frames = 0, widgets = 46 },
    -- PL-R-DropWatcher MEASURE: the timing section (the timed labels, the four stepped builds, the
    -- large loads), 390600 bytes, 214 API calls and 104 lines before. DC-7: the pending section, 111 lines before.
    reportDiagnostics             = { bytes = 404400, api = 224, frames = 18, widgets = 0, lines = 113 },
    reportSituation               = { bytes = 6000, api = 12, frames = 0, widgets = 0, lines = 5 },
    reportList                    = { bytes = 135700, api = 213, frames = 0, widgets = 0, lines = 212 },
    reportProfile                 = { bytes = 2200, api = 5, frames = 0, widgets = 0, lines = 4 },
    reportWhitelist               = { bytes = 4000, api = 6, frames = 0, widgets = 0, lines = 4 },   -- IR-RV: LibKa0s v1.138.0 (DebugLog 27)
    reportBlacklist               = { bytes = 4000, api = 6, frames = 0, widgets = 0, lines = 4 },   -- IR-RV: LibKa0s v1.138.0 (DebugLog 27)
}

return function(loadAddon)
    local PB = dofile("tests/_kit/perf_budget.lua")

    -- Frames created and client calls, both wrapped on the fresh mock before any source loads.
    local framesMade, api = 0, nil
    local NS, m = loadAddon({ mock = function(mock)
        local real = mock.CreateFrame
        mock.CreateFrame = function(...) framesMade = framesMade + 1; return real(...) end
        api = PB.countCalls(mock)
    end })
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    if NS.ArmSkinPicker then NS.ArmSkinPicker(false) end
    m.seedGearJournal()
    m.advance(0)

    local gui = m.LibStub("AceGUI-3.0", true)
    local function widgets() return gui and gui.__created and #gui.__created or 0 end

    -- Lines written: every line a `D:Report` body writes (the debug console) and every line the
    -- addon prints to chat (NS.Print, which the schema CLI and the verbs' acks go through).
    local lines = 0
    do
        local D = NS.DebugLog
        local real = D.Report
        D.Report = function(self, cat, title, fn, ...)
            return real(self, cat, title, function(out, ...)
                return fn(function(line, ...) lines = lines + 1; return out(line, ...) end, ...)
            end, ...)
        end
        local diag = D.RunDiagnostics
        D.RunDiagnostics = function(self, ...)
            local n = diag(self, ...)
            lines = lines + (tonumber(n) or 0)
            return n
        end
        local print = NS.Print
        NS.Print = function(...) lines = lines + 1; return print(...) end
    end

    local B = PB.new{ counters = {
        api     = api.count,
        frames  = function() return framesMade end,
        widgets = widgets,
    } }
    local function flush() m.advance(0) end
    local function spec(name, t)
        t = t or {}
        t.ceilings = CEIL[name]
        return t
    end
    local W, WG, WH, FB = NS.Window, NS.WindowGroup, NS.WindowHistory, NS.WindowFilterBar
    local function dropsRows() local d = WG.Drawn(); return d and #d.rows or 0 end
    local function historyRows() local d = WH.Drawn(); return d and #d.rows or 0 end
    -- Rows drawn by the check: the active table's rows after the body (a count, not a delta).
    local function rowsOf(fn) return function() fn(); flush(); return W.ActiveTab() == "history" and historyRows() or dropsRows() end end

    -- ── W1: the main window ──
    B:open("windowFirstOpen", rowsOf(function() NS.ShowWindow() end), spec("windowFirstOpen"))
    B:frame("windowHide", function() NS.HideWindow(); flush() end, spec("windowHide"))
    B:frame("windowReshow", rowsOf(function() NS.ShowWindow() end), spec("windowReshow", {
        iters = 5, setup = function() NS.HideWindow(); flush() end }))

    -- ── S-4: test mode on and off ──
    -- Its first start in the session (the samples' rows, the toasts and the Rolling now rows made),
    -- then a start again; its end is measured from a warm start.
    B:transition("testModeOnFirst", rowsOf(function() NS.SetTestMode(true) end), spec("testModeOnFirst"))
    B:transition("testModeOn", rowsOf(function() NS.SetTestMode(true) end), spec("testModeOn", {
        iters = 5, setup = function() NS.SetTestMode(false); flush() end }))
    B:transition("testModeOff", rowsOf(function() NS.SetTestMode(false) end), spec("testModeOff", {
        iters = 5, setup = function() NS.SetTestMode(true); flush() end }))
    NS.SetTestMode(true); flush()
    assert(#NS.LootFeed.Drops("test") > 0, "test mode filled the test feed")

    -- ── W2/W3: the Drops tab over test mode's samples ──
    B:repaint("dropsRepaint", rowsOf(function() W.Refresh() end), spec("dropsRepaint", { iters = 10 }))
    -- ── W4: the filter repaints ──
    B:repaint("dropsSearch", rowsOf(function() FB.Set("group", "search", "Vault") end), spec("dropsSearch", {
        iters = 10, setup = function() FB.Set("group", "search", ""); flush() end }))
    FB.Set("group", "search", ""); flush()
    B:repaint("dropsViewPick", rowsOf(function() FB.Set("group", "view", { interesting = true }) end), spec("dropsViewPick", {
        iters = 10, setup = function() FB.Set("group", "view", {}); flush() end }))
    FB.Set("group", "view", {}); flush()
    B:repaint("dropsSortPick", rowsOf(function() FB.Set("group", "sort", "ilvl") end), spec("dropsSortPick", {
        iters = 10, setup = function() FB.Set("group", "sort", "newest"); flush() end }))
    FB.Set("group", "sort", "newest"); flush()

    -- ── W11: a Drops row's detail card ──
    do
        local id = NS.LootFeed.Drops("test")[1].id
        B:transition("dropsCardOpen", rowsOf(function() WG.ToggleExpand(id) end), spec("dropsCardOpen", {
            iters = 10, setup = function() if WG.Expanded() then WG.ToggleExpand(WG.Expanded()); flush() end end }))
        B:transition("dropsCardClose", rowsOf(function() WG.ToggleExpand(id) end), spec("dropsCardClose", {
            iters = 10, setup = function() if not WG.Expanded() then WG.ToggleExpand(id); flush() end end }))
        if WG.Expanded() then WG.ToggleExpand(WG.Expanded()); flush() end
    end

    -- ── W15: the message editor's first open ──
    do
        local id = NS.LootFeed.Drops("test")[1].id
        B:frame("editorFirstOpen", function() NS.DetailCard.OpenEditor(id); flush() end, spec("editorFirstOpen"))
        NS.DetailCard.CloseEditor(); flush()
    end

    -- ── W12: the Offer panel, for a drop of yours with another player in the group ──
    do
        m.setGroup({ { guid = "Player-1-0000000A", name = "Seta", class = "PRIEST", classFile = "PRIEST" } })
        m.__fire("GROUP_ROSTER_UPDATE"); flush()
        local mine
        for _, d in ipairs(NS.LootFeed.Drops("test")) do
            if d.isMine and not NS.WindowOwn.Alone(d) and not NS.Collectibles.IsFeedOnly(d) then mine = d.id; break end
        end
        assert(mine ~= nil, "test mode holds a drop of yours the Offer panel opens for")
        B:frame("offerFirstOpen", function() NS.OfferPanel.Open(mine); flush() end, spec("offerFirstOpen"))
        B:frame("offerReopen", function() NS.OfferPanel.Open(mine); flush() end, spec("offerReopen", {
            iters = 10, setup = function() NS.OfferPanel.Close(); flush() end }))
        NS.OfferPanel.Close(); flush()
    end

    -- ── W9: full <-> compact ──
    B:transition("compactSwitchFirst", function() NS.SetWindowMode("compact"); flush() end, spec("compactSwitchFirst"))
    NS.SetWindowMode("full"); flush()
    B:transition("compactSwitch", function() NS.SetWindowMode("compact"); flush() end, spec("compactSwitch", {
        iters = 5, setup = function() NS.SetWindowMode("full"); flush() end }))
    B:repaint("compactRepaint", function() W.Refresh(); flush() end, spec("compactRepaint", { iters = 10 }))
    B:transition("fullSwitch", rowsOf(function() NS.SetWindowMode("full") end), spec("fullSwitch", {
        iters = 5, setup = function() NS.SetWindowMode("compact"); flush() end }))
    NS.SetWindowMode("full"); flush()

    -- ── W10: fold and unfold ──
    B:transition("fold", function() W.SetMinimized(true); flush() end, spec("fold", {
        iters = 10, setup = function() W.SetMinimized(false); flush() end }))
    B:transition("unfold", rowsOf(function() W.SetMinimized(false) end), spec("unfold", {
        iters = 10, setup = function() W.SetMinimized(true); flush() end }))
    W.SetMinimized(false); flush()

    -- ── W5: the tab switches, first (the pane's build) and again ──
    B:transition("tabHistoryFirst", rowsOf(function() W.SelectTab("history") end), spec("tabHistoryFirst"))
    B:transition("tabInsightsFirst", function() W.SelectTab("insights"); flush() end, spec("tabInsightsFirst"))
    B:transition("tabDrops", rowsOf(function() W.SelectTab("group") end), spec("tabDrops", {
        iters = 10, setup = function() W.SelectTab("history"); flush() end }))
    B:transition("tabHistory", rowsOf(function() W.SelectTab("history") end), spec("tabHistory", {
        iters = 10, setup = function() W.SelectTab("group"); flush() end }))
    B:transition("tabInsights", function() W.SelectTab("insights"); flush() end, spec("tabInsights", {
        iters = 10, setup = function() W.SelectTab("group"); flush() end }))

    -- ── W6/W7: the History tab over test mode's sample log ──
    W.SelectTab("history"); flush()
    B:repaint("historyRepaint", rowsOf(function() W.Refresh() end), spec("historyRepaint", { iters = 10 }))
    local function entries() return WH.Drawn() and WH.Drawn().entries or {} end
    -- A History entry's card (W11's twin), on the tab's default folds.
    do
        local e
        for _, row in ipairs(WH.Drawn().rows) do if row.entry then e = row.entry; break end end
        assert(e ~= nil, "the History tab drew a sample entry")
        B:transition("historyCardOpen", rowsOf(function() WH.ToggleExpand(e) end), spec("historyCardOpen", {
            iters = 10, setup = function() if WH.Expanded() then WH.ToggleExpand(WH.Expanded()); flush() end end }))
        if WH.Expanded() then WH.ToggleExpand(WH.Expanded()); flush() end
    end
    -- Collapse all from every group open (the opening, Expand all, is audit row 1: step 3).
    B:transition("historyCollapseAll", rowsOf(function() WH.FoldAll(entries(), true) end), spec("historyCollapseAll", {
        iters = 5, setup = function() WH.FoldAll(entries(), false); flush() end }))

    -- ── W8: Insights' filter pick and Reset over the same log ──
    W.SelectTab("insights"); flush()
    local WI = NS.WindowInsights
    B:repaint("insightsPick", function() WI.SetFilter("date", "14"); flush() end, spec("insightsPick", {
        iters = 10, setup = function() WI.SetFilter("date", "all"); flush() end }))
    B:repaint("insightsReset", function() WI.ResetFilters(); flush() end, spec("insightsReset", {
        iters = 10, setup = function() WI.SetFilter("date", "14"); flush() end }))
    W.SelectTab("group"); flush()

    -- ── S-4: a simulation's start (test mode off first: a simulation turns it off anyway) ──
    NS.SetTestMode(false); flush()
    m.setGroup({}); m.__fire("GROUP_ROSTER_UPDATE"); flush()   -- a simulation starts only solo
    B:transition("simStart", function() NS.Sim:RunVerb("start dungeon"); flush() end, spec("simStart", {
        iters = 5, setup = function() NS.Sim:RunVerb("stop"); flush() end,
        counters = { lines = function() return lines end } }))
    NS.Sim:RunVerb("stop"); flush()

    -- ── the settings pages: each page's first draw, then each tab of it from the first ──
    local H = NS.addon.Settings.Helpers
    for _, key in ipairs({ "general", "feed", "comparison", "messages", "window", "alerts" }) do
        local ctx = H.__panelFor(key)
        assert(ctx ~= nil, "settings page " .. key .. " was built")
        B:open("page_" .. key, function() ctx.panel:Show(); ctx.panel:__fire("OnShow"); flush() end, spec("page_" .. key))
        local buttons = ctx.__tabLayout and ctx.__tabLayout.buttons or {}
        for i = 2, #buttons do
            buttons[i]:__fire("OnClick"); flush()                    -- untimed: the tab's label
            local name = ("page_%s_%s"):format(key, tostring(ctx.activeTab):gsub("%W", ""))
            B:transition(name, function() buttons[i]:__fire("OnClick"); flush() end, spec(name, {
                iters = 5, setup = function() buttons[1]:__fire("OnClick"); flush() end }))
        end
        if buttons[1] then buttons[1]:__fire("OnClick"); flush() end
        ctx.panel:Hide()
    end

    -- ── the report verbs, each into an emptied console ──
    local D = NS.DebugLog
    local function report(name, line)
        B:frame(name, function() NS.addon:OnSlashCommand(line); flush() end, spec(name, {
            iters = 5, setup = function() D:Clear() end, counters = { lines = function() return lines end } }))
    end
    report("reportDiagnostics", "diagnostics")
    report("reportSituation", "situation")
    report("reportList", "list")
    report("reportProfile", "profile")
    report("reportWhitelist", "whitelist list")
    report("reportBlacklist", "blacklist list")
    D:Hide()

    return B, function()
        api.restore()
        return B:finish(true)
    end
end
