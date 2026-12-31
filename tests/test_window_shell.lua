-- tests/test_window_shell.lua — the main window's chrome (design spec §11.1, boards 01 and 06): the
-- title bar, the restriction badge, Scan group, the tabs and their lazy panes, the filter bar and
-- its per-tab state, the footer, minimize and auto-open; plus the pure predicates and composers
-- the tabs' bodies and the footer draw from. Built headless under the mock (tests/wow_mock.lua
-- records the window's whole frame tree).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- An enabled addon with the window shown.
local function shown(opts)
    -- Ka0s Default by name (DW-FP03): these cases pin the look before skins on both clients.
    local o = { skin = "ka0s" }
    for k, v in pairs(opts or {}) do o[k] = v end
    local NS, _, m = T.enableAddon(o)
    NS.ShowWindow()
    return NS, NS.Window.Frame(), m
end

-- A crafted drop record, for the predicates and for a DropAdded the feed is stubbed to answer.
local function drop(over)
    local d = { id = 1, at = 100, link = "|cffa335ee|Hitem:1::|h[Crown of Roaring Storms]|h|r",
        looter = { name = "Seta-Realm" }, me = { verdict = "upgrade", ilvlDelta = 19 },
        trade = { state = "likely" }, facts = { ilvl = 311 }, seenBy = "Testchar-Testrealm" }
    for k, v in pairs(over or {}) do d[k] = v end
    return d
end

-- Answer `rec` for every NS.LootFeed.Get, and announce it.
local function announce(NS, rec)
    NS.LootFeed.Get = function() return rec end
    NS.addon:SendMessage(NS.MSG.DROP_ADDED, rec.id)
end

local function textOf(region) return region and region:GetText() end

-- ── the title bar ───────────────────────────────────────────────────────────────────────────

test("shell: the library windows' titles read the plain name, without Ka0s (WT-DW)", function()
    -- The owner's ruling of 2026-12-18: every window title bar reads the addon's name without the
    -- brand word. NS.BRAND keeps "Ka0s Drop Watcher" for the launcher, the key-binding header, the
    -- settings category and the diagnostics markers; the title bars read NS.BRAND_SHORT.
    -- red under: title = NS.BRAND in core/DebugLogSetup.lua or core/PerfSetup.lua
    local NS = T.enableAddon({ skin = "ka0s" })
    assertEqual(NS.BRAND_SHORT, "Drop Watcher", "the plain name constant")
    assertEqual(NS.BRAND, "Ka0s Drop Watcher", "the brand stays for the listed surfaces")
    NS.DebugLog:Show()
    local console = NS.DebugLog._frameForTest
    NS.DebugLog:Hide()
    assertTrue(console ~= nil, "the library did not expose the console frame")
    assertEqual(console.titleText, "Drop Watcher \226\128\148 Debug")
    -- The perf panel composes its bar as `P.title .. " — Perf Run"` (libs/LibKa0s/PerfPanel.lua).
    assertEqual(NS.Perf.title, "Drop Watcher", "the perf panel's title")
end)

test("shell: the title bar holds the centered gold title, the badge, minimize and close, and no logo", function()
    local NS, f = shown()
    assertEqual(f.logo, nil, "no logo in the title bar: the launcher and the TOC keep it")
    for _, r in ipairs(f.titleBar.__regions) do
        local tex = r.__objType == "Texture" and r:GetTexture()
        assertTrue(not (type(tex) == "string" and tex:find("logo", 1, true)), "no logo texture on the bar")
    end
    -- WT-DW (the owner's ruling of 2026-12-18): a window title bar reads the name without "Ka0s".
    -- red under: f.title:SetText(NS.BRAND) in modules/WindowTitleBar.lua
    assertEqual(textOf(f.title), "Drop Watcher")
    assertEqual(f.title.__template, "GameFontNormal")
    local pt = f.title.__points[1]
    assertEqual(#f.title.__points, 1, "one anchor")
    assertEqual(pt[1], "CENTER"); assertEqual(pt[2], f.titleBar); assertEqual(pt[3], "CENTER")
    local r, g, b = f.title:GetTextColor()
    assertEqual(table.concat({ r, g, b }, ","), "1,0.82,0", "ApplySkin tints the title gold")
    assertFalse(f.badge:IsShown(), "no badge while nothing is restricted")
    assertTrue(f.scanButton == nil, "Scan group is the Drops strip's, not the title bar's")
    -- Re-pinned at MIN-DW: the mark is the library's stock minimize, its art the `minimise` face.
    assertTrue(f.minimizeButton.icon ~= nil and f.minimizeButton.icon:IsShown(), "the catalog mark, not the glyph")
    assertEqual(f.minimizeButton:GetArt(), "minimise")
    assertTrue(f.closeButton ~= nil)
    assertTrue(NS.MakeDropdown(f, 100) ~= nil, "the Widgets library loaded: the dropdown seam builds")
end)

-- R4-SEP (Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND4, the owner's "no separator line below
-- header", like the Skin Tester's showroom): the texture under the bar stays, since the body anchors
-- to it, but it never shows: not under Ka0s Default, not after a skin switch, not without the library.
test("shell: no line shows under the title bar, in any skin or without the library", function()
    local _, f, m = shown()
    assertTrue(f.divider ~= nil, "the anchor the body hangs from is still made")
    assertFalse(f.divider:IsShown(), "Ka0s Default: no line under the title")
    local Skin = m.LibStub("LibKa0s-Skin-1.0")
    for _, key in ipairs({ "obsidian", "glass", "ka0s" }) do
        if Skin:GetSkin(key) then
            Skin:SetChoice("DropWatcher", "ka0s", key)
            assertFalse(f.divider:IsShown(), key .. ": no line under the title")
        end
    end
    local bare = shown({ skip = T.loadAddon.libFiles })
    local g = bare.Window.Frame()
    assertTrue(g ~= nil and g.divider ~= nil, "the window builds without the library")
    assertFalse(g.divider:IsShown(), "without the library: no line under the title")
end)

-- Feedback spec §1 (FB-3), FF-3: the folded window's mode word sits 10px right of the title in
-- the title's own font and size (R8-DW1: no larger face than the title), in its strip's color at
-- full strength, with no box: it is the fold's marker (WidgetsHeader minor 6), a FontString on the
-- title bar.
local function assertModeText(fs, word, rgb, title, bar)
    assertEqual(fs:GetText(), word)
    assertTrue(fs.__template ~= "GameFontNormalLarge", "R8-DW1: never the large face")
    local tPath, tSize = title:GetFont()
    local wPath, wSize = fs:GetFont()
    assertEqual(wPath, tPath, "R8-DW1: the title's face")
    assertEqual(wSize, tSize, "R8-DW1: the title's size")
    local cr, cg, cb = fs:GetTextColor()
    assertEqual(table.concat({ cr, cg, cb }, ","), table.concat(rgb, ","))
    local pt = fs.__points[1]
    assertEqual(pt[1], "LEFT"); assertEqual(pt[2], title); assertEqual(pt[3], "RIGHT"); assertEqual(pt[4], 10)
    assertTrue(bar.__regions and (function()
        for _, r in ipairs(bar.__regions) do if r == fs then return true end end
    end)() == true, "a region of the title bar")
end

-- DW-10 (OWNER_SCOPE A): the strip marks the mode while expanded, so the word is drawn only while
-- minimized (the strip goes with the body). FF-3: the word is the fold's marker; TEST MODE takes the
-- amber of its strip (the hand-built word's red sem.modeTest went with it), SIM the cyan it had.
test("shell: folded, TEST MODE beside the title in the test strip's color, SIM the same in cyan, each only in its mode and only folded", function()
    local NS, f = shown()
    local TB = NS.WindowTitleBar
    assertFalse(f.fold:MarkerShown())
    NS.SetTestMode(true)
    NS.Window.Refresh()
    -- red under: a marker shown whenever the mode is on
    assertFalse(f.fold:MarkerShown(), "expanded: the strip is the marker")
    assertTrue(f.banner:IsShown(), "the yellow strip under the filter bar is kept")
    assertEqual(f.newChip.__points[1][2], f.title, "no word: the `n new` counter follows the title")
    NS.Window.SetMinimized(true)
    assertTrue(f.fold:MarkerShown(), "minimized: the word comes back")
    local amber = { NS.Skin.Color("strip.test") }
    assertModeText(f.fold:Marker(), "TEST MODE", { amber[1], amber[2], amber[3] }, f.title, f.titleBar)
    assertFalse(f.banner:IsShown(), "and the strip is hidden while folded")
    assertEqual(f.newChip.__points[1][2], f.fold:Marker(), "the `n new` counter follows the mode's word")
    NS.Window.SetMinimized(false)
    NS.SetTestMode(false)
    NS.Sim.IsActive = function() return true end
    NS.Window.Refresh()
    assertFalse(f.fold:MarkerShown(), "expanded: the sim strip is the marker")
    assertTrue(f.simBanner:IsShown())
    assertFalse(f.banner:IsShown())
    assertEqual(f.simBanner.kind, "sim", "the library's simulation flavor")
    assertEqual(NS.Window.TooltipOf(f.simBanner)[1], "SIM", "the strip carries SimTip")
    NS.Window.SetMinimized(true)
    TB.PaintModeText(f)
    assertTrue(f.fold:MarkerShown(), "minimized in a sim: the word comes back")
    assertModeText(f.fold:Marker(), "SIM", { 0.35, 0.8, 1 }, f.title, f.titleBar)
    assertEqual(f.newChip.__points[1][2], f.fold:Marker(), "the `n new` counter follows the mode's word")
end)

test("shell: the default size is 1080 x 600, the least width every column fits (feedback-4 spec §4)", function()
    local _, f = shown()
    assertEqual(f:GetWidth(), 1080)
    assertEqual(f:GetHeight(), 600)
end)

test("shell: Escape and every close path close the dropdowns' shared menu too", function()
    local NS, f = shown()
    local closed = 0
    NS.CloseMenu = function() closed = closed + 1 end
    f:Hide()   -- Escape (UISpecialFrames) hides the frame directly, and the client runs OnHide
    f:__fire("OnHide")
    assertTrue(closed >= 1)
    assertFalse(NS.State.windowOpen, "Escape is the player closing it")
end)

test("shell: the title bar is its own module, and the shell's BadgeText and TextButton are its", function()
    local NS = T.newAddon()
    local TB, W = NS.WindowTitleBar, NS.Window
    assertTrue(type(TB) == "table" and type(TB.Build) == "function", "modules/WindowTitleBar.lua publishes NS.WindowTitleBar")
    assertEqual(W.BadgeText("combat", 3), TB.BadgeText("combat", 3))
    local tip = { TB.TestTip() }
    assertEqual(tip[1], "Test mode")
    assertEqual(#tip, 4, "the chip and the banner share one four-line tooltip")
end)

-- Re-pinned at MIN-DW: the minimize mark's face is the window's fold's (tests/test_window_fold.lua);
-- PaintMinimized paints the counter and the layout toggle alone.
test("shell: minimized, the title bar wears the `n new` counter; expanded, none", function()
    local NS, f = shown()
    NS.WindowTitleBar.PaintMinimized(f, true, 2)
    assertTrue(f.newChip:IsShown())
    assertEqual(textOf(f.newChip.text), "2 new")
    NS.WindowTitleBar.PaintMinimized(f, true, 0)
    assertFalse(f.newChip:IsShown(), "no counter while nothing new arrived")
    NS.WindowTitleBar.PaintMinimized(f, false, 2)
    assertFalse(f.newChip:IsShown())
end)

-- ── the restriction badge ───────────────────────────────────────────────────────────────────

test("shell: BadgeText names the restriction and counts the queued asks", function()
    local NS = T.newAddon()
    local W = NS.Window
    assertTrue(W.BadgeText(nil, 3) == nil, "nothing restricted: no badge")
    assertEqual(W.BadgeText("encounter", 0), "Encounter")
    assertEqual(W.BadgeText("encounter", 2), "Encounter · 2 queued")
    assertEqual(W.BadgeText("challengeMode", 1), "Mythic+ key · 1 queued")
    assertEqual(W.BadgeText("somethingNew", nil), "somethingNew", "an unknown reason still says something")
end)

test("shell: RestrictionChanged shows the badge, AskStateChanged counts the queue, its tooltip lists it", function()
    local NS, f, m = shown()
    NS.addon:SendMessage(NS.MSG.RESTRICTION_CHANGED, "encounter", false)
    m.advance(0)   -- a bus message repaints on the next frame
    assertTrue(f.badge:IsShown())
    assertEqual(textOf(f.badge.text), "Encounter")
    NS.Asks.Queued = function() return { { kind = "ask", target = "Seta-Realm" } } end
    NS.addon:SendMessage(NS.MSG.ASK_STATE_CHANGED, 1, "queued", "ask", "Seta-Realm")
    assertEqual(textOf(f.badge.text), "Encounter · 1 queued")
    local tip = NS.Window.TooltipOf(f.badge)
    assertEqual(tip[1], "Encounter")
    assertEqual(T.tipPlain(tip[2]), "• Why: a boss encounter is in progress", "which restriction, in words")
    assertEqual(T.tipPlain(tip[#tip]), "• Queued: Ask to Seta-Realm")
    NS.addon:SendMessage(NS.MSG.RESTRICTION_CHANGED, nil, true)
    m.advance(0)
    assertFalse(f.badge:IsShown(), "lifted: the badge goes")
end)

-- ── Scan group ──────────────────────────────────────────────────────────────────────────────

test("shell: Scan group asks the inspect broker through the shared handler, and says what it did", function()
    local NS, _, m = shown()
    local causes = {}
    NS.Inspect.Scan = function(cause) causes[#causes + 1] = cause; return 3 end
    local scan = NS.FooterRow.Mark("scan")
    scan:__fire("OnClick")
    assertEqual(table.concat(causes, ","), "scan")
    assertTrue(m.prints[#m.prints]:find("Inspecting 3 group members") ~= nil)
    NS.Inspect.Scan = function() return 0 end
    scan:__fire("OnClick")
    assertTrue(m.prints[#m.prints]:find("Nothing to inspect") ~= nil)
end)

test("shell: Scan group is refused while the addon is disabled", function()
    local NS = T.enableAddon()
    local called = false
    NS.Inspect.Scan = function() called = true; return 1 end
    NS.SchemaRuntime.Set("enabled", false)
    assertEqual(NS.ScanGroup(), 0)
    assertFalse(called)
end)

-- ── the tabs ────────────────────────────────────────────────────────────────────────────────

-- The line S.Tab drew under a selected tab, from the library's record of the tab.
local function tabLine(m, tab) return m.LibStub("LibKa0s-Skin-1.0").painted[tab].regions.line end

test("shell: three tabs, Drops active in gold with its underline, History and Insights gray", function()
    local NS, f, m = shown()
    assertEqual(table.concat(NS.Window.TABS, ","), "group,history,insights")
    assertEqual(NS.Window.ActiveTab(), "group")
    assertEqual(textOf(f.tabs.group.label), "Drops")
    assertEqual(textOf(f.tabs.history.label), "History")
    assertEqual(textOf(f.tabs.insights.label), "Insights")
    local K = NS.Constants.WINDOW
    assertEqual(f.tabs.insights.__points[1][4], 2 * (K.TAB_W + K.TAB_GAP), "after History, in strip order")
    assertTrue(tabLine(m, f.tabs.insights) == nil or not tabLine(m, f.tabs.insights):IsShown())
    local r, g = f.tabs.group.label:GetTextColor()
    assertEqual(r .. "," .. g, "1,0.82")
    assertTrue(tabLine(m, f.tabs.group):IsShown(), "the skin's line under the active tab")
    assertTrue(tabLine(m, f.tabs.history) == nil or not tabLine(m, f.tabs.history):IsShown())
    assertTrue(f.panes.group:IsShown() and not f.panes.history:IsShown())
end)

test("shell: clicking a tab shows its pane and moves the gold underline; an unknown tab is refused", function()
    local NS, f, m = shown()
    f.tabs.history:__fire("OnClick")
    assertEqual(NS.Window.ActiveTab(), "history")
    assertTrue(f.panes.history:IsShown() and not f.panes.group:IsShown())
    assertTrue(tabLine(m, f.tabs.history):IsShown() and not tabLine(m, f.tabs.group):IsShown())
    assertFalse(NS.Window.SelectTab("nope"))
    assertEqual(NS.Window.ActiveTab(), "history")
end)

-- Feedback-5 spec §3 (DW-E3): the label counts nothing (the Drops strip says what you can trade),
-- and the tooltip says what the tab holds.
test("shell: the tab labels carry no count; their tooltips say what each holds", function()
    local NS, f = shown()
    NS.LootFeed.Drops = function()
        return { drop({ isMine = true, trade = { state = "yes" } }), drop({ isMine = true, trade = { state = "likely" } }), drop() }
    end
    NS.Window.Refresh()
    assertEqual(textOf(f.tabs.group.label), "Drops")
    local tip = NS.Window.TooltipOf(f.tabs.group)
    assertEqual(tip[1], "Drops"); assertEqual(#tip, 3, "what it holds and how it groups them, a row each")
    assertEqual(NS.Window.TooltipOf(f.tabs.history)[1], "History")
    assertEqual(NS.Window.TabLabel("group"), "Drops")
end)

-- Issue #12 (Insights design spec §4.1): the Insights tooltip is a function of the retention, so
-- it names the period the tab covers as the row moves.
test("shell: the Insights tooltip names what it holds and the period the kept history covers", function()
    local NS, f = shown()
    local tip = NS.Window.TooltipOf(f.tabs.insights)
    assertEqual(tip[1], "Insights"); assertEqual(#tip, 3)
    assertEqual(T.tipPlain(tip[2]), "• Holds: charts over the kept history")
    assertEqual(T.tipPlain(tip[3]), "• Covers: the last 90 days kept")
    NS.SchemaRuntime.Set("global.history.retentionDays", 0)
    assertEqual(T.tipPlain(NS.Window.TooltipOf(f.tabs.insights)[3]), "• Covers: every kept day")
end)

test("shell: a tab's body is built on its first show, and refreshed with the tab's view", function()
    local NS, f = shown()
    local built, seen = 0, nil
    NS.Window.RegisterTab("history", {
        build = function() built = built + 1 end,
        refresh = function(_, ctx) seen = ctx end,
    })
    assertEqual(built, 0, "not while another tab is shown")
    assertTrue(f.panes.history.placeholder ~= nil)
    NS.Window.SelectTab("history")
    NS.Window.SelectTab("group")
    NS.Window.SelectTab("history")
    assertEqual(built, 1, "once")
    assertEqual(seen.tab, "history")
    assertEqual(seen.feed, "live")
    assertFalse(f.panes.history.placeholder:IsShown(), "the body replaces the placeholder")
    assertTrue(seen.matches(drop()) and type(seen.compare) == "function")
end)

-- RX-27: the tab strip, its panes and the tabs' registry are modules/WindowTabs.lua's, so the shell
-- (modules/Window.lua) stays under the 1100-line split point its automated-test disposition set.
test("shell: the tab strip is its own module, and the shell stays under its split point", function()
    local NS, f = shown()
    local WT = NS.WindowTabs
    assertTrue(type(WT) == "table", "NS.WindowTabs")
    assertEqual(WT.Label("history"), "History")
    assertEqual(WT.Label("nope"), "nope")
    assertEqual(select(1, WT.Tip("group")), "Drops")
    assertTrue(WT.Known("insights") and not WT.Known("mine"))
    assertEqual(WT.Resolve("mine"), "group", "the retired key opens Drops")
    assertEqual(WT.Resolve("nope"), nil)
    assertTrue(f.tabStrip ~= nil and f.tabs.group ~= nil and f.panes.group ~= nil)
    assertFalse(WT.OwnsBar("group"))
    assertTrue(WT.OwnsBar("insights"), "Insights draws its own bar")
    local lines = 0
    for _ in io.lines("modules/Window.lua") do lines = lines + 1 end
    assertTrue(lines < 1100, "modules/Window.lua is " .. lines .. " lines")
end)

test("shell: a tab with no body says what it will hold, never a blank pane", function()
    local _, f = shown()
    for _, key in ipairs({ "group", "history", "insights" }) do
        local text = textOf(f.panes[key].placeholder)
        assertTrue(type(text) == "string" and #text > 10, key)
    end
    -- The Drops body has drawn itself: with no drop, its empty state (board 06 D).
    assertTrue(f.panes.group.emptyState:IsShown())
end)

-- ── the filter bar ──────────────────────────────────────────────────────────────────────────

-- The default Fixed threshold's label: Rare on Retail, Uncommon on WoW Forever (rolls UX ruling 7, RX-01).
local DEFAULT_QUALITY_LABEL = T.forever and "Quality: Uncommon+" or "Quality: Rare+"

test("shell: the filter bar holds View, Quality, Content and the search box, and no checkbox", function()
    local NS = shown()
    local c = NS.WindowFilterBar.Controls()
    assertEqual(textOf(c.view.text), "View: All", "All is the default View (FB2-1)")
    assertEqual(textOf(c.quality.text), DEFAULT_QUALITY_LABEL)
    assertEqual(textOf(c.content.text), "Content: This session", "the default since feedback-13 spec §0")
    assertTrue(c.likelyOnly == nil and c.usableOnly == nil and c.upgradeOnly == nil,
        "the checkboxes are View values now (FB2-2)")
    assertEqual(textOf(c.search.hint), "Filter looter or item…")
    assertTrue(c.search:IsShown(), "the default width leaves room for the search box")
end)

-- Feedback-2 spec §1 (FB2-2): the View is multi-select like Loot History's Direction.
local function pick(dd, value)
    dd:ToggleSelected(value)
    if dd.onMultiSelect then dd.onMultiSelect(dd._selected) end
end

test("shell: the View is multi-select: its values combine, the label counts them, and All clears them", function()
    local NS = shown()
    local FB, c = NS.WindowFilterBar, NS.WindowFilterBar.Controls()
    assertTrue(c.view.multi, "multi-select")
    local labels = {}
    for _, o in ipairs(c.view._options) do labels[#labels + 1] = o.label end
    assertEqual(table.concat(labels, ","), "View: All,Interesting,Likely tradeable,Usable by me,Upgrade for me,New to my collection")
    pick(c.view, "likely")
    assertEqual(textOf(c.view.text), "Likely tradeable", "one value: its name")
    assertTrue(FB.State("group").view.likely)
    pick(c.view, "usable")
    assertEqual(textOf(c.view.text), "View: 2 selected")
    local v = FB.State("group").view
    assertTrue(v.likely and v.usable and v.interesting == nil)
    pick(c.view, "likely")
    assertEqual(textOf(c.view.text), "Usable by me", "a second click takes a value out")
    pick(c.view, "all")
    assertEqual(textOf(c.view.text), "View: All")
    assertEqual(next(FB.State("group").view), nil, "All clears the others")
end)

test("shell: each tab grays the View values it does not use, and a grayed value does not toggle", function()
    local NS = shown()
    local FB, c = NS.WindowFilterBar, NS.WindowFilterBar.Controls()
    NS.Window.SelectTab("history")
    assertTrue(c.view:IsEnabled(), "History uses the View")
    local colors = {}
    for _, o in ipairs(c.view._options) do colors[o.value] = o.color end
    assertTrue(colors.likely ~= nil, "History has no Likely tradeable: grayed")
    assertTrue(colors.interesting == nil and colors.usable == nil and colors.upgrade == nil)
    pick(c.view, "likely")
    assertEqual(next(FB.State("history").view), nil, "a grayed value neither toggles nor filters")
    pick(c.view, "upgrade")
    assertTrue(FB.State("history").view.upgrade)
    NS.Window.SelectTab("group")
    assertTrue(c.view:IsEnabled(), "Drops uses the View")
    for _, o in ipairs(c.view._options) do assertTrue(o.color == nil, o.value .. " is used on Drops") end
    assertEqual(textOf(c.view.text), "View: All", "the Drops state comes back")
end)

-- FB2-3: the View tooltip is a bullet list, one row per value (feedback-21: TipMarks.Row).
test("shell: the View tooltip lists every value as a bullet, and grays the ones a tab does not use", function()
    local NS = shown()
    local W, c = NS.Window, NS.WindowFilterBar.Controls()
    local tip = W.TooltipOf(c.view)
    assertEqual(tip[1], "View")
    assertEqual(#tip, 7, "the title and six values")
    assertEqual(T.tipPlain(tip[2]), "• All: every drop past the situation and quality gates")
    assertTrue(T.tipPlain(tip[3]):find("^• Interesting: ") ~= nil)
    assertTrue(T.tipPlain(tip[4]):find("^• Likely tradeable: ") ~= nil)
    assertTrue(T.tipPlain(tip[5]):find("^• Usable by me: ") ~= nil)
    assertTrue(T.tipPlain(tip[6]):find("^• Upgrade for me: ") ~= nil)
    assertTrue(T.tipPlain(tip[7]):find("^• New to my collection: ") ~= nil)
    for i = 2, 7 do assertTrue(tip[i]:find("not on this tab", 1, true) == nil, "Drops uses them all") end
    NS.Window.SelectTab("history")
    tip = W.TooltipOf(c.view)
    assertTrue(tip[4]:find("(not on this tab)", 1, true) ~= nil and tip[4]:find("|cff8c8c94", 1, true) ~= nil,
        "History grays Likely tradeable")
    assertTrue(tip[5]:find("not on this tab", 1, true) == nil)
end)

-- Feedback-3 spec §1 (DW-B1), RE-PINNED by AD-92-DW (LibKa0s#92): a filter-bar control is chrome
-- (standalone-windows, *Tooltip placement*), so its tooltip is attached to it, centered, TIP_GAP
-- above it (LibKa0s-Tooltip-1.0's PlaceAttached), where these cases pinned DW-B1's corner offset
-- (its BOTTOMLEFT on the control's TOPRIGHT, else its BOTTOMRIGHT on the TOPLEFT), which the
-- standard rules out. Window.AboveSide and Window.AboveFits are gone with it; the cases that pinned
-- them now pin the library's centering and flip on the same controls.

-- Hover `w` at the rect `l, b, r, t` on a 1920 x 1080 screen with a `tipW` x `tipH` tooltip at
-- `tipScale`; answer where the tooltip went.
local function hoverAbove(m, w, rect, tipW, tipH, tipScale)
    T.tipScreen(m, { tipW = tipW or 300, tipH = tipH or 100, tipScale = tipScale })
    T.tipRect(w, rect[1], rect[2], rect[3], rect[4], rect[5])
    m.GameTooltip.__points = {}
    w:__fire("OnEnter")
    return T.tipPoint(m)
end

test("filter bar tooltip: centered on the control, slid sideways only as far as the screen's edge", function()
    local NS, _, m = shown()
    local view = NS.WindowFilterBar.Controls().view
    -- red under: DW-B1's corner (Window.AboveSide's side, BOTTOMLEFT>TOPRIGHT on the control)
    local pts, _, x = hoverAbove(m, view, { 800, 500, 900, 520 })
    assertEqual(pts, "BOTTOM>BOTTOMLEFT"); assertEqual(x, 850, "centered on the control")
    _, _, x = hoverAbove(m, view, { 1800, 500, 1900, 520 })
    assertEqual(x, 1920 - 150, "slid left: its right edge on the screen's")
    _, _, x = hoverAbove(m, view, { 10, 500, 60, 520 })
    assertEqual(x, 150, "slid right: its left edge on the screen's")
end)

test("filter bar tooltip: every bar control, Sort included, is attached centered above the control", function()
    local NS, _, m = shown()
    local spy = T.tipSpy(m)
    local c = NS.WindowFilterBar.Controls()
    for _, key in ipairs({ "view", "quality", "content", "char", "search", "sort" }) do
        local w = c[key]
        assertTrue(w ~= nil, key .. " is built")
        spy.reset()
        local pts, rel, x, y = hoverAbove(m, w, { 800, 500, 900, 520 })
        assertEqual(m.GameTooltip.__anchor, "ANCHOR_NONE", key)
        assertTrue(spy.first() and spy.first().fn == "PlaceAttached" and spy.first().el == w, key .. ": the chrome rule")
        assertEqual(pts, "BOTTOM>BOTTOMLEFT", key .. ": its bottom center above the control")
        assertTrue(rel == m.UIParent, key .. ": one absolute point")
        assertEqual(x, 850, key); assertEqual(y, 522, key .. ": TIP_GAP above it")
        assertEqual(#m.GameTooltip.__points, 1, key .. ": one point")
    end
end)

test("filter bar tooltip: near the screen's right edge it stays above the control, slid left", function()
    local NS, _, m = shown()
    local sort = NS.WindowFilterBar.Controls().sort
    local pts, rel, x, y = hoverAbove(m, sort, { 1800, 500, 1900, 520 })
    assertEqual(pts, "BOTTOM>BOTTOMLEFT", "still above")
    assertTrue(rel == m.UIParent)
    assertEqual(x, 1770); assertEqual(y, 522)
    pts, _, x = hoverAbove(m, NS.WindowFilterBar.Controls().view, { 1800, 500, 1900, 520 })
    assertEqual(pts, "BOTTOM>BOTTOMLEFT"); assertEqual(x, 1770)
end)

-- RX-24: Sort left the footer (WowAddonStandards v2.110.0, *The footer*: its controls are marks).
test("filter bar: Sort at the bar's right edge, the search box between, room for it at the least width (RX-24)", function()
    local NS, f = shown()
    local FB = NS.WindowFilterBar
    local c = FB.Controls()
    -- red under: Sort on the tab's strip over the footer (WindowFooter.Parts' second value)
    assertTrue(c.sort ~= nil, "Sort is a filter bar control")
    assertTrue(c.sort:GetParent() == f.filterHost, "on the bar")
    local p, rel, rp, x = c.sort:GetPoint(1)
    assertEqual(p, "RIGHT"); assertTrue(rel == f.filterHost); assertEqual(rp, "RIGHT"); assertEqual(x, 0)
    assertEqual(c.sort:GetWidth(), FB.SORT_W)
    local right
    for _, pt in ipairs(c.search.__points) do if pt[1] == "RIGHT" then right = pt end end
    assertTrue(right[2] == c.sort and right[3] == "LEFT", "the search box ends at Sort")
    local K = NS.Constants.WINDOW
    assertTrue(FB.SearchWidth(K.MIN_WIDTH) >= 80, "the least width still leaves the search box room to type")
    c.sort.onSelect("ilvl")
    assertEqual(FB.State("group").sort, "ilvl", "it sets the tab's order")
    NS.Window.SelectTab("history")
    assertEqual(textOf(c.sort.text), "Sort: Newest", "History keeps its own")
    assertTrue(c.sort:IsShown() and c.sort:IsEnabled())
    NS.Window.SelectTab("insights")
    assertFalse(f.filterHost:IsShown(), "Insights draws its own bar: no Sort")
end)

test("filter bar tooltip: the room is measured in screen pixels, at each frame's scale", function()
    local NS, _, m = shown()
    local view = NS.WindowFilterBar.Controls().view
    -- 3000..3200 units at 0.5 is 1500..1600 px: centered at 1550
    local _, _, x, y = hoverAbove(m, view, { 3000, 1000, 3200, 1040, 0.5 })
    assertEqual(x, 1550, "the control's center in screen pixels"); assertEqual(y, 522)
    -- a 300-unit tooltip at 2 is 600 px: centered at 1550 it reaches 1850, on screen; its point is
    -- written in its own units
    _, _, x, y = hoverAbove(m, view, { 3000, 1000, 3200, 1040, 0.5 }, 300, 100, 2)
    assertEqual(x * 2, 1550); assertEqual(y * 2, 522)
    _, _, x = hoverAbove(m, view, { 3400, 1000, 3600, 1040, 0.5 }, 300, 100, 2)
    assertEqual(x * 2, 1920 - 300, "a 600 px tooltip at 1750 is slid left to the screen's edge")
end)

-- Re-pinned by AD-92-DW (was: the tab strip kept ANCHOR_BOTTOM, only the bar moved): a tab is chrome.
test("filter bar tooltip: the tab strip's tabs are chrome too, attached above each tab", function()
    local _, f, m = shown()
    local spy = T.tipSpy(m)
    local pts, rel, x, y = hoverAbove(m, f.tabs.group, { 210, 760, 290, 780 })
    assertEqual(m.GameTooltip.__anchor, "ANCHOR_NONE")
    assertTrue(spy.first().fn == "PlaceAttached" and spy.first().el == f.tabs.group)
    assertEqual(pts, "BOTTOM>BOTTOMLEFT"); assertTrue(rel == m.UIParent)
    assertEqual(x, 250); assertEqual(y, 782)
end)

-- Ka0s Loot History's filter bar look (ui spec §2, FB-5): ../LootHistory/modules/BrowserFilterBar.lua.
local LH_FILL, LH_LINE = { 0.1, 0.1, 0.12, 0.9 }, { 0.24, 0.24, 0.27, 0.9 }

local function assertFlatSkin(w, what)
    assertEqual(w.__template, "BackdropTemplate", what .. ": no Blizzard template's rounded art")
    local b = w.__backdrop
    assertTrue(b ~= nil, what .. ": a backdrop")
    assertEqual(b.bgFile, "Interface\\Buttons\\WHITE8X8", what .. ": flat fill")
    assertEqual(b.edgeFile, "Interface\\Buttons\\WHITE8X8", what .. ": square edge")
    assertEqual(b.edgeSize, 1, what .. ": a 1px line")
    for i = 1, 4 do
        assertEqual(w.__backdropColor[i], LH_FILL[i], what .. ": fill " .. i)
        assertEqual(w.__backdropBorder[i], LH_LINE[i], what .. ": line " .. i)
    end
end

test("shell: the search box is Loot History's flat, square box (LibKa0s-Widgets' SearchBox)", function()
    local NS = shown()
    local eb = NS.WindowFilterBar.Controls().search
    assertEqual(eb.__frameType, "EditBox")
    assertFlatSkin(eb, "search")
    assertEqual(eb.__height, 20, "as tall as the dropdowns")
    assertEqual(eb.__fontObject, "GameFontHighlightSmall")
    assertEqual(eb.__textInsets[1], 6)
    assertEqual(eb.hint.__template, "GameFontDisableSmall")
    -- The library anchors the hint in SetPoint's short form, ("LEFT", x, y) against the box.
    local hp = eb.hint.__points[1]
    assertEqual(hp[1], "LEFT")
    assertEqual(type(hp[2]) == "number" and hp[2] or hp[4], 6, "the hint sits where the typed text starts")
    eb:__fire("OnEditFocusGained")
    assertEqual(eb.__backdropBorder[1], 1, "focus lights the line gold")
    eb:__fire("OnEditFocusLost")
    assertEqual(eb.__backdropBorder[1], LH_LINE[1], "and the line goes back")
end)

-- LibKa0s#52 (DW-07): the box is the library's; DW passes its hint and its filter write, and hooks
-- (never sets) the focus loss for its debug line.
test("shell: the search box is LibKa0s-Widgets' SearchBox with DW's hint, and a focus loss still writes the filter's debug line", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    local real, calls = W.SearchBox, {}
    W.SearchBox = function(parent, width, opts)
        local box = real(parent, width, opts)
        calls[#calls + 1] = { parent = parent, width = width, opts = opts, box = box }
        return box
    end
    NS.ShowWindow()
    W.SearchBox = real
    assertEqual(#calls, 1, "one search box, built by the library")
    local eb = NS.WindowFilterBar.Controls().search
    assertTrue(calls[1].box == eb)
    assertEqual(calls[1].width, 180)
    assertEqual(calls[1].opts.hint, "Filter looter or item…")
    assertEqual(calls[1].opts.icon, nil, "no icon: DW declares no search mark")
    local lines = {}
    NS.State.debug = true   -- the line and its key are built only while logging is on
    NS.DebugChanged = function(key, tag, fmt, ...) lines[#lines + 1] = { key = key, tag = tag, text = fmt:format(...) } end
    eb:SetText("crown")
    eb:__fire("OnTextChanged", true)
    W.SearchFlush(eb)   -- LibKa0s v1.137.0: onChange runs 0.15 s after the last key; flush it now
    assertEqual(NS.WindowFilterBar.State("group").search, "crown", "onChange writes the tab's filter")
    eb:__fire("OnEditFocusGained")
    eb:__fire("OnEditFocusLost")
    assertEqual(#lines, 1)
    assertEqual(lines[1].key, "filter.search.group")
    assertEqual(lines[1].tag, "UI")
    assertEqual(eb.__backdropBorder[1], LH_LINE[1], "the library's own focus-lost script still runs")
end)

test("shell: with no Widgets the filter bar builds without a search box and filters nothing by text", function()
    local skip = {}
    for _, rel in ipairs(T.loadAddon.libFiles) do
        if rel:find("/Widgets") then skip[#skip + 1] = rel end
    end
    local NS = shown({ skip = skip })
    local FB = NS.WindowFilterBar
    assertEqual(FB.Controls().search, nil, "no hand-built fallback box")
    FB.Anchor()
    FB.Layout(900)
    FB.Sync("group")
    NS.Window.SelectTab("history")
    assertEqual(FB.State("group").search, "")
    assertEqual(FB.HiddenBy(drop(), FB.State("group"), nil, { search = true }), nil, "no text filter applies")
end)

test("shell: the dropdowns are LibKa0s's, the widget Loot History's bar uses, spaced as it spaces them", function()
    local NS = shown()
    local c = NS.WindowFilterBar.Controls()
    for _, key in ipairs({ "view", "quality", "content" }) do
        assertEqual(c[key].__template, "BackdropTemplate", key)
        assertEqual(c[key].__height, 20, key)
    end
    local _, rel, _, x = c.quality:GetPoint(1)
    assertTrue(rel == c.view, "Quality follows View")
    assertEqual(x, 8, "Loot History's 8px gap")
end)

test("shell: each tab keeps its own filter state, and grays what it does not use", function()
    local NS, _, m = shown()
    local FB, c = NS.WindowFilterBar, NS.WindowFilterBar.Controls()
    pick(c.view, "interesting")
    assertTrue(FB.State("group").view.interesting)
    NS.Window.SelectTab("history")
    assertEqual(next(FB.State("history").view), nil, "a separate state")
    assertEqual(T.tipPlain(NS.Window.TooltipOf(c.quality)[2]), "• On this tab: not used",
        "History does not use Quality: grayed, not hidden")
    assertTrue(c.quality:IsShown())
    assertTrue(c.search:IsEnabled())
    c.search:SetText("crown")
    c.search:__fire("OnTextChanged", true)
    m.LibStub("LibKa0s-Widgets-1.0").SearchFlush(c.search)   -- LibKa0s v1.137.0: the typing debounce
    assertEqual(FB.State("history").search, "crown")
    NS.Window.SelectTab("group")
    assertEqual(textOf(c.view.text), "Interesting", "the tab's own state comes back onto the bar")
    assertEqual(c.search:GetText(), "")
    assertTrue(c.view:IsEnabled())
end)

test("shell: a filter change redraws the active tab with the new state", function()
    local NS = shown()
    local seen
    NS.Window.RegisterTab("group", { build = function() end, refresh = function(_, ctx) seen = ctx.filter end })
    local c = NS.WindowFilterBar.Controls()
    pick(c.view, "likely")
    assertTrue(seen.view.likely)
    assertFalse(NS.WindowFilterBar.Set("group", "view", "all"), "the View takes a set, not a string")
    assertFalse(NS.WindowFilterBar.Set("group", "view", { bogus = true }), "an unknown value is refused")
    assertFalse(NS.WindowFilterBar.Set("group", "view", { likely = "yes" }), "a member is true")
end)

-- PL-R-DropWatcher (LibKa0s v1.137.0, standalone-windows search boxes, ruling 3): the window's box
-- carries the library's clear mark (DW drew no clear control of its own, so nothing is removed) and
-- the box's own typing debounce (DW keeps no timer behind onChange). Typing repaints once, after
-- the debounce; the mark empties the filter and repaints at once.
test("shell: the search box wears the library's clear mark and debounce, typing repaints once and the mark clears at once", function()
    local NS, _, m = shown()
    local refreshes, seen = 0, nil
    NS.Window.RegisterTab("group", { build = function() end,
        refresh = function(_, ctx) refreshes = refreshes + 1; seen = ctx.filter.search end })
    local eb = NS.WindowFilterBar.Controls().search
    assertTrue(eb.clear ~= nil, "a window box (not panel) builds the library's clear mark")
    assertFalse(eb.clear:IsShown(), "hidden while the box is empty")
    refreshes = 0
    for _, text in ipairs({ "c", "cr", "cro" }) do
        eb:SetText(text)
        eb:__fire("OnTextChanged", true)
    end
    assertEqual(refreshes, 0, "no repaint per keystroke: onChange waits for the box's debounce")
    assertTrue(eb.clear:IsShown(), "the mark shows while there is text")
    m.advance(0.2)
    assertEqual(refreshes, 1, "one repaint after the debounce")
    assertEqual(seen, "cro")
    assertEqual(NS.WindowFilterBar.State("group").search, "cro")
    eb.clear:__fire("OnClick")
    assertEqual(eb:GetText(), "")
    assertEqual(NS.WindowFilterBar.State("group").search, "", "the mark empties the tab's filter at once")
    assertEqual(refreshes, 2, "and repaints at once, no debounce")
    assertFalse(eb.clear:IsShown())
end)

test("shell: each tab opens on its own defaults, Drops this session's and yours, History everything (feedback-13 spec §0)", function()
    local NS = shown()
    local c = NS.WindowFilterBar.Controls()
    local function bar()
        return table.concat({ textOf(c.view.text), textOf(c.quality.text), textOf(c.content.text),
            textOf(c.char.text) }, " | ")
    end
    local q = DEFAULT_QUALITY_LABEL
    assertEqual(bar(), "View: All | " .. q .. " | Content: This session | Character: Current")
    NS.Window.SelectTab("history")
    assertEqual(bar(), "View: All | " .. q .. " | Content: All | Character: All")
    assertFalse(c.quality:IsEnabled(), "History does not honor Quality")
    NS.Window.SelectTab("group")
    assertEqual(bar(), "View: All | " .. q .. " | Content: This session | Character: Current", "each tab its own")
end)

test("shell: a fresh tab's state is seeded from the profile's feed settings when valid", function()
    local NS = T.enableAddon()
    NS.addon.db.profile.feed = { view = { likely = true, usable = true, upgrade = "yes" },
        content = "nonsense", sort = "ilvl" }
    local st = NS.WindowFilterBar.State("group")
    assertTrue(st.view.likely and st.view.usable)
    assertTrue(st.view.upgrade == nil, "an invalid stored value falls back to off")
    assertEqual(st.content, "session", "an invalid stored value falls back")
    assertEqual(st.sort, "ilvl")
end)

test("shell: the Quality control shows the mode in force and sets it through the shared handler", function()
    local NS = shown()
    local c = NS.WindowFilterBar.Controls()
    c.quality.onSelect("dynamicSlot")
    assertEqual(NS.addon.db.profile.feed.quality.mode, "dynamicSlot")
    assertEqual(NS.LootFeed.Config().qualityMode, "dynamicSlot", "the feed reads what the control wrote")
    assertEqual(textOf(c.quality.text), "Quality: Match slot")
    assertFalse(NS.SetQualityMode("bogus"))
    local tip = NS.Window.TooltipOf(c.quality)
    assertEqual(tip[1], "Quality: Match slot")
end)

test("shell: IsInteresting is an upgrade for you, or a drop its looter has no use for and can trade", function()
    local FB = T.newAddon().WindowFilterBar
    -- Branch 1: an upgrade for you, whatever its trade estimate.
    assertTrue(FB.IsInteresting(drop()))
    assertTrue(FB.IsInteresting(drop({ trade = { state = "unknown" } })))
    assertTrue(FB.IsInteresting(drop({ trade = { state = "no" } })), "the union: your upgrade even when it cannot be traded")
    -- Branch 2: the looter has no use for it, and it can be traded.
    for _, v in ipairs({ "downgrade", "cantUse", "doesntWant" }) do
        for _, st in ipairs({ "yes", "likely" }) do
            assertTrue(FB.IsInteresting(drop({ me = { verdict = "sidegrade" }, them = { verdict = v }, trade = { state = st } })),
                v .. " for them, trade " .. st)
        end
        assertFalse(FB.IsInteresting(drop({ me = { verdict = "sidegrade" }, them = { verdict = v }, trade = { state = "unknown" } })),
            v .. " for them, trade unknown")
        assertFalse(FB.IsInteresting(drop({ me = { verdict = "sidegrade" }, them = { verdict = v }, trade = { state = "no" } })),
            v .. " for them, trade no")
    end
    assertFalse(FB.IsInteresting(drop({ me = { verdict = "sidegrade" }, them = { verdict = "upgrade" }, trade = { state = "yes" } })),
        "the looter's own upgrade, a sidegrade for you")
    assertFalse(FB.IsInteresting(drop({ me = { verdict = "sidegrade" } })), "no verdict for the looter")
    assertFalse(FB.IsInteresting(drop({ me = false })), "no verdict for anyone yet")
    assertTrue(FB.IsInteresting(drop({ isMine = true, me = false, trade = { state = "yes" } })))
    assertFalse(FB.IsInteresting(drop({ isMine = true, trade = { state = "no" } })))
    assertFalse(FB.IsInteresting(nil))
    assertTrue(FB.IsTradeableMine(drop({ isMine = true })))
    assertFalse(FB.IsTradeableMine(drop()))
end)

test("shell: Drops lists your own drops; a stored feed.showOwn is ignored", function()
    local NS = T.enableAddon()
    assertTrue(NS.WindowFilterBar.InGroup == nil, "retired with feed.showOwn (feedback-5 spec §2)")
    NS.addon.db.profile.feed.showOwn = false
    local ctx = NS.Window.TabContext("group")
    assertTrue(ctx.belongs == nil and ctx.onMine == nil)
    assertTrue(NS.WindowFilterBar.HONORS.mine == nil, "no row for the retired tab (feedback-5 spec §3)")
    assertTrue(ctx.matches(drop({ isMine = true })), "your own drop passes the default filters")
    assertTrue(ctx.matches(drop()))
    assertFalse(ctx.matches(nil))
    assertTrue(NS.Window.FeedView().showOwn == nil)
end)

test("shell: Matches applies only the controls a tab honors", function()
    local FB = T.newAddon().WindowFilterBar
    local st = { view = { interesting = true, likely = true }, content = "instance", search = "", sort = "newest" }
    local dull = drop({ me = { verdict = "downgrade" }, trade = { state = "unknown" } })
    assertEqual(FB.HiddenBy(dull, st, nil, FB.HONORS.group), "interesting", "not interesting, the first value")
    st.view = { likely = true }
    assertEqual(FB.HiddenBy(dull, st, nil, FB.HONORS.group), "likely", "not likely tradeable")
    assertTrue(FB.Matches(dull, st, nil, FB.HONORS.history), "History has no Likely tradeable")
    st.view = {}
    assertTrue(FB.Matches(dull, st, { instanceSince = 50 }, FB.HONORS.group))
    assertFalse(FB.Matches(dull, st, { instanceSince = 150 }, FB.HONORS.group), "before this instance")
    st.content = "all"
    assertTrue(FB.Matches(dull, st, { instanceSince = 150 }, FB.HONORS.group))
    st.search = "ROARING"
    assertTrue(FB.Matches(dull, st), "the item name, ignoring case")
    st.search = "seta"
    assertTrue(FB.Matches(dull, st), "the looter")
    st.search = "cloak"
    assertFalse(FB.Matches(dull, st))
    assertFalse(FB.Matches(nil, st))
end)

-- Feedback spec §3 (FB-8), now View values (feedback-2 spec §1): Usable by me hides can't use and
-- doesn't want; Upgrade for me keeps only your upgrades.
test("shell: Usable by me hides what you can't use or don't want; Upgrade for me keeps your upgrades", function()
    local FB = T.newAddon().WindowFilterBar
    local st = { view = { usable = true }, content = "all", search = "", sort = "newest" }
    local function v(verdict) return drop({ me = verdict and { verdict = verdict } or false }) end
    for _, verdict in ipairs({ "upgrade", "sidegrade", "downgrade", "unknown" }) do
        assertTrue(FB.Matches(v(verdict), st, nil, FB.HONORS.group), "usable: " .. verdict)
    end
    assertTrue(FB.Matches(v(nil), st, nil, FB.HONORS.group), "not judged yet: kept")
    assertFalse(FB.Matches(v("cantUse"), st, nil, FB.HONORS.group))
    assertFalse(FB.Matches(v("doesntWant"), st, nil, FB.HONORS.group), "your own preferences")
    st.view = { upgrade = true }
    assertTrue(FB.Matches(v("upgrade"), st, nil, FB.HONORS.group))
    for _, verdict in ipairs({ "sidegrade", "downgrade", "cantUse", "doesntWant", "unknown" }) do
        assertFalse(FB.Matches(v(verdict), st, nil, FB.HONORS.group), "upgrade only: " .. verdict)
    end
    assertFalse(FB.Matches(v(nil), st, nil, FB.HONORS.group), "not judged yet: not an upgrade")
    assertFalse(FB.Matches(v("downgrade"), st, nil, FB.HONORS.history), "History uses it")
    st.view = { usable = true, upgrade = true }
    assertEqual(FB.HiddenBy(v("cantUse"), st, nil, FB.HONORS.group), "usable", "AND: the first value that fails")
    assertEqual(FB.HiddenBy(v("sidegrade"), st, nil, FB.HONORS.group), "upgrade")
    assertTrue(FB.Matches(v("upgrade"), st, nil, FB.HONORS.group), "passes both")
    assertEqual(FB.ReasonLabel("usable", st), "View: Usable by me")
    assertEqual(FB.ReasonLabel("content", { content = "instance" }), "Content: This instance")
end)

test("shell: Comparator orders newest, oldest, by item level and by your gain", function()
    local FB = T.newAddon().WindowFilterBar
    local a = drop({ id = 1, at = 10, facts = { ilvl = 300 }, me = { ilvlDelta = 4 } })
    local b = drop({ id = 2, at = 20, facts = { ilvl = 311 }, me = { ilvlDelta = 19 } })
    local c = drop({ id = 3, at = 30, facts = {}, me = {} })
    local function order(sort)
        local list = { a, b, c }
        table.sort(list, FB.Comparator(sort))
        local ids = {}
        for i, d in ipairs(list) do ids[i] = d.id end
        return table.concat(ids, ",")
    end
    assertEqual(order("newest"), "3,2,1")
    assertEqual(order("oldest"), "1,2,3")
    assertEqual(order("ilvl"), "2,1,3", "an unread level sorts last")
    assertEqual(order("gain"), "2,1,3")
    assertEqual(order("bogus"), "3,2,1", "newest for an unknown order")
end)

-- ── the footer ──────────────────────────────────────────────────────────────────────────────

test("shell: the footer composer says inspect freshness, last loot, the situation and Pawn", function()
    local WF = T.newAddon().WindowFooter
    local s = WF.Compose({ members = 5, good = 4, outOfRange = 1, pending = 0, lastLootAgo = 12,
        situation = "mythicPlus", tracking = true, pawn = "on" })
    assertEqual(s.inspect.text, "Inspect 4/5 fresh · 1 out of range")
    assertEqual(s.loot.text, "Last loot 12s ago")
    assertEqual(s.situation.text, "Situation: Mythic+")
    assertEqual(s.pawn.text, "Pawn: on")
    local idle = WF.Compose({ members = 0, situation = "solo", tracking = false, pawn = "off" })
    assertEqual(idle.inspect.text, "Inspect: no group")
    assertEqual(idle.loot.text, "No loot seen yet")
    assertEqual(idle.situation.text, "Not tracking in Solo · change in settings")
    assertEqual(idle.pawn.text, "Pawn: off")
    for _, seg in pairs(WF.Compose(nil)) do
        assertTrue(type(seg.text) == "string" and #seg.tip >= 2, "every segment has words and a reason")
    end
    assertEqual(WF.Ago(59), "59s")
    assertEqual(WF.Ago(150), "2m")
    assertEqual(WF.Ago(7300), "2h")
end)

-- Item 020 (DW-LY): the Situations page folded into Drops as its first tab, so the not-tracking
-- tooltip routes the player to Drops > Situations, never to the retired page.
test("shell: the not-tracking situation tooltip points at Drops > Situations", function()
    local WF = T.newAddon().WindowFooter
    local idle = WF.Compose({ members = 0, situation = "solo", tracking = false, pawn = "off" })
    local found, stale = false, false
    for _, line in ipairs(idle.situation.tip) do
        local text = tostring(line)
        if text:find("Drops > Situations", 1, true) then found = true end
        if text:find("Settings >", 1, true) then stale = true end
    end
    assertTrue(found, "the tooltip names the Drops page's Situations tab")
    assertFalse(stale, "no route to the retired Situations page")
end)

test("shell: the live footer reads the client; the filter bar's Sort follows the active tab", function()
    local NS = T.enableAddon()
    NS.db.profile.situations.solo.track = false   -- Solo is tracked by default (DW-06); this reads an untracked one
    NS.ShowWindow()
    local status = NS.WindowFooter.Parts()
    local sort = NS.WindowFilterBar.Controls().sort
    assertEqual(textOf(status.text),
        "Inspect: no group · No loot seen yet · Not tracking in Solo · change in settings · Pawn: off")
    assertEqual(textOf(sort.text), "Sort: Newest")
    sort.onSelect("gain")
    assertEqual(NS.WindowFilterBar.State("group").sort, "gain")
    NS.Window.SelectTab("history")
    assertEqual(textOf(sort.text), "Sort: Newest", "History keeps its own order")
end)

test("shell: the footer's ticker runs only while the whole window is on screen", function()
    local NS, f, m = shown()
    local running = #m.__timers()
    assertTrue(running >= 1)
    NS.Window.SetMinimized(true)
    assertEqual(#m.__timers(), running - 1, "minimized: stopped")
    NS.Window.SetMinimized(false)
    assertEqual(#m.__timers(), running)
    NS.HideWindow()
    assertFalse(f:IsShown())
    assertEqual(#m.__timers(), running - 1, "hidden: stopped")
end)

-- ── minimize ────────────────────────────────────────────────────────────────────────────────

test("shell: minimize collapses to the title bar, keeps the size, and counts every drop added", function()
    local NS, f, m = shown()
    f.minimizeButton:__fire("OnClick")
    assertTrue(NS.Window.IsMinimized())
    assertTrue(NS.addon.db.profile.window.minimized, "kept in the profile")
    assertFalse(f.body:IsShown())
    assertEqual(f:GetHeight(), 32)
    assertEqual(f:GetWidth(), 1080)
    assertEqual(f.minimizeButton:GetArt(), "expand", "the stock mark's expand face (MIN-DW)")
    assertFalse(f.newChip:IsShown(), "nothing new yet")
    announce(NS, drop({ id = 7 }))
    announce(NS, drop({ id = 8, me = { verdict = "downgrade" } }))
    assertEqual(NS.Window.NewCount(), 2, "every drop added, not only the interesting ones (FB-12)")
    announce(NS, drop({ id = 9, test = true }))
    assertEqual(NS.Window.NewCount(), 2, "a test placeholder is not in the live feed shown")
    m.advance(0)
    assertTrue(f.newChip:IsShown())
    assertEqual(textOf(f.newChip.text), "2 new")
    f.minimizeButton:__fire("OnClick")
    assertTrue(f.body:IsShown())
    assertEqual(f:GetHeight(), 600)
    assertEqual(NS.Window.NewCount(), 0)
end)

test("shell: a double-click on the title bar expands a minimized window", function()
    local NS, f, m = shown()
    NS.Window.SetMinimized(true)
    f.titleBar:__fire("OnMouseUp", "LeftButton")
    m.advance(1)
    f.titleBar:__fire("OnMouseUp", "LeftButton")
    assertTrue(NS.Window.IsMinimized(), "two clicks a second apart are not a double-click")
    m.advance(0.2)
    f.titleBar:__fire("OnMouseUp", "LeftButton")
    assertFalse(NS.Window.IsMinimized())
end)

-- RX-08 (rolls UX design §3.7, ruling 8): the header lock button, bound to `locked`.
-- RX-14 (plan M6, the owner's smoke ruling): it moved to the right-hand cluster, left of the layout toggle.
test("shell: the lock button sits in the right-hand cluster left of the layout toggle, dimmed while unlocked, apart from the badge", function()
    local NS, f = shown()
    local b = f.lockButton
    assertTrue(b ~= nil and b ~= f.badge, "its own button, not the restriction badge")
    -- red under: the RX-08 anchor, LEFT on the title bar. Re-pinned at AD-86-DW (LibKa0s#86): the
    -- strip anchors each mark RIGHT on the bar at its offset, 6 px left of its neighbor.
    local hb = f.headerButtons
    assertEqual(b.__points[1][1], "RIGHT"); assertEqual(b.__points[1][2], f.titleBar)
    assertEqual(hb.offsets.lock, hb.offsets.mode - f.modeButton:GetWidth() - 6, "immediately left of the layout toggle")
    assertEqual(hb.order[1], "lock", "the cluster's first, on both clients")
    assertEqual(b.mark, "lock")
    assertTrue(b.art:IsShown(), "the catalog's lock mark")
    assertTrue(b.art:GetAlpha() < 1 and b.art:IsDesaturated(), "unlocked: the same mark, dimmed")
    assertEqual(NS.Window.TooltipOf(b)[1], "Lock the window")
    assertFalse(f.badge:IsShown(), "the restriction badge stays hidden while nothing is restricted")
end)

test("shell: a click on the lock button writes `locked` and hides the grip; a second click undoes both", function()
    local NS, f = shown()
    assertTrue(f.resizeGrip:IsShown())
    f.lockButton:__fire("OnClick", "LeftButton")
    assertEqual(NS.addon.db.profile.locked, true)
    assertFalse(f.resizeGrip:IsShown(), "locked: no grip")
    assertEqual(f.lockButton.art:GetAlpha(), 1, "locked: the mark at full strength")
    assertEqual(NS.Window.TooltipOf(f.lockButton)[1], "Unlock the window")
    f.lockButton:__fire("OnClick", "LeftButton")
    assertEqual(NS.addon.db.profile.locked, false)
    assertTrue(f.resizeGrip:IsShown())
    assertEqual(NS.Window.TooltipOf(f.lockButton)[1], "Lock the window")
end)

-- RX-27 (repaint headroom, bisected 2026-11-16): every pass handed the footer its grip again, and
-- W.Footer's SetGrip lays out its marks and both lines anew each time; every pass anchored the panes
-- again too. The footer is laid out again only when the grip turns on or off, and a pane only when
-- its top moves. The mock records each SetPoint, so an untouched anchor list is the same table.
test("shell: a repaint lays the footer out again only when its grip changes, and the panes only when they move", function()
    local NS, f = shown()
    local foot, pane = f.footerHost, f.panes.group
    local markPts, leftPts, panePts = foot.marks[1].__points, foot.left.__points, pane.__points
    NS.Window.Refresh(); NS.Window.Refresh()
    assertTrue(foot.marks[1].__points == markPts and foot.left.__points == leftPts, "the footer is not laid out again")
    assertTrue(pane.__points == panePts, "the pane is not anchored again")
    f.lockButton:__fire("OnClick", "LeftButton")
    assertTrue(foot.marks[1].__points ~= markPts, "locked: the footer gives the grip's corner back")
    assertEqual(foot.marks[1].__points[1][4], -NS.FooterMetric("PAD"), "the corner mark at the padding")
    f.lockButton:__fire("OnClick", "LeftButton")
    assertEqual(foot.marks[1].__points[1][4], -NS.FooterMetric("GRIP"), "unlocked: clear of the grip again")
    NS.Window.RegisterTab("group", { build = function() end, refresh = function() end, ownBar = true })
    NS.Window.Refresh()
    assertEqual(pane.__points[1][5], -(NS.Constants.WINDOW.TAB_H + 4), "a tab with its own bar moves its pane up")
end)

-- options-ui-§21 Location strings (RX-12 review fix): '<Page> > <Tab>' with ' > ', the control by
-- its on-screen label. red under: the comma form "General, Lock frame"
test("shell: the lock button's tooltip names Lock frame on its canonical location, in both states", function()
    local NS, f = shown()
    local want = "• Stored as: Lock frame on General > Master controls"
    assertTrue(T.tipPlainJoined(NS.Window.TooltipOf(f.lockButton)):find(want, 1, true) ~= nil, "unlocked")
    f.lockButton:__fire("OnClick", "LeftButton")
    assertTrue(T.tipPlainJoined(NS.Window.TooltipOf(f.lockButton)):find(want, 1, true) ~= nil, "locked")
end)

test("shell: `/dw lock` and `/dw unlock` repaint the lock button and the grip", function()
    local NS, f = shown()
    NS.addon:OnSlashCommand("lock")
    assertEqual(f.lockButton.art:GetAlpha(), 1)
    assertFalse(f.resizeGrip:IsShown())
    NS.addon:OnSlashCommand("unlock")
    assertTrue(f.lockButton.art:GetAlpha() < 1)
    assertTrue(f.resizeGrip:IsShown())
end)

test("shell: the grip shows only while the window is expanded and unlocked", function()
    local NS, f = shown()
    NS.SetLocked(true)
    NS.Window.SetMinimized(true)
    assertFalse(f.resizeGrip:IsShown())
    NS.SetLocked(false)
    assertFalse(f.resizeGrip:IsShown(), "minimized: still no grip")
    NS.Window.SetMinimized(false)
    assertTrue(f.resizeGrip:IsShown())
    NS.SetLocked(true)
    NS.Window.SetMinimized(true)
    NS.Window.SetMinimized(false)
    assertFalse(f.resizeGrip:IsShown(), "expanded but locked: no grip")
end)

test("shell: minimized, the corner grip does not resize and the stored size is kept", function()
    local NS, f = shown()
    NS.Window.SetMinimized(true)
    assertFalse(f.resizeGrip:IsShown())
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    f:SetSize(700, 32)
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    assertTrue(NS.addon.db.profile.window.geometry == nil, "nothing saved")
end)

test("shell: a minimized window comes back minimized after a settings repaint", function()
    local NS, f = shown()
    NS.Window.SetMinimized(true)
    NS.SchemaRuntime.Set("alpha", 0.8)
    assertEqual(f:GetHeight(), 32)
end)

test("shell: minimize and expand keep the title bar in place, whatever point it was saved at", function()
    local NS, f = shown()
    assertEqual(f:GetPoint(1), "CENTER", "the default point")
    -- Where the client draws it: 1000 x 600 centered on a 1920 x 1080 screen.
    f.GetLeft = function() return 460 end
    f.GetTop = function() return 840 end
    NS.Window.SetMinimized(true)
    local point, _, relPoint, x, y = f:GetPoint(1)
    assertEqual(table.concat({ point, relPoint, x, y }, ","), "TOPLEFT,BOTTOMLEFT,460,840")
    assertEqual(table.concat(NS.addon.db.profile.window.geometry.full.point, ","), "TOPLEFT,BOTTOMLEFT,460,840", "and kept")
    assertEqual(f:GetHeight(), 32)
    NS.Window.SetMinimized(false)
    assertEqual(table.concat({ f:GetPoint(1) }, ",", 3, 5), "BOTTOMLEFT,460,840", "the expand grows downward")
    assertEqual(f:GetHeight(), 600)
end)

-- ── a parent's hide ─────────────────────────────────────────────────────────────────────────

test("shell: a parent's hide (Alt-Z, a cinematic) is not the player closing the window", function()
    local NS, f = shown()
    -- UIParent hidden: the client runs the window's OnHide, but its own shown flag stays set.
    f:__fire("OnHide")
    assertTrue(NS.State.windowOpen, "the player's choice is kept")
    f:__fire("OnShow")
    NS.Window.UpdateVisibility(true)
    assertTrue(f:IsShown(), "a later show decision keeps it open")
    f:Hide()
    f:__fire("OnHide")
    assertFalse(NS.State.windowOpen, "a hide of the frame itself still closes it")
end)

-- ── batched repaints ────────────────────────────────────────────────────────────────────────

test("shell: a burst of bus messages repaints once, on the next frame", function()
    local NS, _, m = shown()
    local W, n = NS.Window, 0
    local refresh = W.Refresh
    W.Refresh = function(...) n = n + 1; return refresh(...) end
    for i = 1, 5 do NS.addon:SendMessage(NS.MSG.DROP_UPDATED, i) end
    NS.addon:SendMessage(NS.MSG.ASK_STATE_CHANGED, 1, "queued", "ask", "Seta-Realm")
    NS.addon:SendMessage(NS.MSG.RESTRICTION_CHANGED, "encounter", false)
    assertEqual(n, 0, "nothing repaints inside the burst")
    m.advance(0)
    assertEqual(n, 1, "one pass for the whole burst")
    m.advance(1)
    assertEqual(n, 1, "and nothing more queued")
end)

test("shell: a countdown tick on the Drops tab repaints nothing of the window", function()
    local NS, _, m = shown()
    local W, n = NS.Window, 0
    local refresh = W.Refresh
    W.Refresh = function(...) n = n + 1; return refresh(...) end
    assertEqual(W.ActiveTab(), "group")
    NS.addon:SendMessage(NS.MSG.TRADE_TIMER_TICK)
    m.advance(0)
    assertEqual(n, 0, "no countdown on screen, no repaint")
end)

-- ── auto-open ───────────────────────────────────────────────────────────────────────────────

local HEROIC = { inInstance = true, instanceType = "party", difficultyID = 2, inGroup = true }

local function inDungeon()
    local NS, _, m = T.enableAddon()
    m.__context.inInstance, m.__context.instanceType, m.__context.inGroup = true, "party", true
    m.instance.difficultyID = HEROIC.difficultyID
    m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(NS.Situations.Current(), "dungeon")
    return NS, m
end

-- Feedback spec §3 (FB-12): every drop added to the feed opens a hidden window, with no latch.
test("shell: every drop added in an auto-open situation opens the window, each time it is closed", function()
    local NS = inDungeon()
    announce(NS, drop({ id = 1, me = { verdict = "downgrade" }, trade = { state = "no" } }))
    assertTrue(NS.IsWindowShown(), "not interesting, still opens: it passed the feed's gates")
    NS.HideWindow()
    announce(NS, drop({ id = 2 }))
    assertTrue(NS.IsWindowShown(), "closed by the player: the next drop opens it again")
    NS.HideWindow()
    announce(NS, drop({ id = 3 }))
    assertTrue(NS.IsWindowShown(), "and again: no once-per-situation latch")
end)

test("shell: a drop opens a closed window on Drops; an open window keeps the tab it shows", function()
    local NS = inDungeon()
    NS.ShowWindow()
    NS.Window.SelectTab("history")
    NS.HideWindow()
    announce(NS, drop({ id = 1 }))
    -- red under: the window reopening on History, the tab it was closed on, with the drop out of sight
    assertTrue(NS.IsWindowShown()); assertEqual(NS.Window.ActiveTab(), "group")
    NS.Window.SelectTab("history")
    announce(NS, drop({ id = 2 }))
    assertEqual(NS.Window.ActiveTab(), "history", "browsing History: a drop does not pull you away")
end)

test("shell: your own drop opens the window too, whatever showOwn says, and counts as new", function()
    local NS = inDungeon()
    local mine = { isMine = true, me = false, trade = { state = "yes" } }
    local function own(id) local d = drop(mine); d.id = id; return d end
    announce(NS, own(1))
    assertTrue(NS.IsWindowShown(), "showOwn off: your own drop still opens the window")
    NS.Window.SetMinimized(true)
    announce(NS, own(2))
    assertEqual(NS.Window.NewCount(), 1)
    assertTrue(NS.Window.IsMinimized(), "a minimized window stays minimized")
end)

test("shell: a minimized window the player closed opens minimized, its count rising", function()
    local NS = inDungeon()
    NS.ShowWindow()
    NS.Window.SetMinimized(true)
    NS.HideWindow()
    announce(NS, drop({ id = 1 }))
    assertTrue(NS.IsWindowShown()); assertTrue(NS.Window.IsMinimized())
    assertEqual(NS.Window.NewCount(), 1)
end)

test("shell: a test placeholder opens the window while test mode is on, and a live drop does not then", function()
    local NS = inDungeon()
    NS.State.testMode = true
    announce(NS, drop({ id = 1 }))
    assertFalse(NS.IsWindowShown(), "a live drop is not in the test feed shown")
    announce(NS, drop({ id = 2, test = true }))
    assertTrue(NS.IsWindowShown(), "test mode's drops follow the same rule")
end)

-- The dungeon variant of test_window's close rule: test mode's own drops auto-open the window (the
-- pool is ready at once) before test mode marks it, and that open is still test mode's.
test("shell: in a dungeon, turning test mode off closes the window its drops opened", function()
    local NS, m = inDungeon()
    m.seedGearJournal()
    NS.SetTestMode(true)
    assertEqual(#NS.LootFeed.Drops("test"), 40, "the test drops are in"); assertTrue(NS.IsWindowShown())
    NS.SetTestMode(false)
    assertFalse(NS.IsWindowShown(), "test mode opened it, so off closes it")
    NS.ShowWindow()
    NS.SetTestMode(true)
    NS.SetTestMode(false)
    assertTrue(NS.IsWindowShown(), "the player opened it, so it stays")
end)

test("shell: a test drop that reopens a window the player closed in test mode closes with test mode", function()
    local NS = inDungeon()
    NS.SetTestMode(true)
    NS.HideWindow()
    announce(NS, drop({ id = 1, test = true }))
    assertTrue(NS.IsWindowShown())
    NS.SetTestMode(false)
    assertFalse(NS.IsWindowShown())
end)

test("shell: no auto-open for a test drop outside test mode, outside an auto-open situation, or with the master off", function()
    local NS = inDungeon()
    announce(NS, drop({ id = 1, test = true }))
    assertFalse(NS.IsWindowShown())
    NS.addon.db.profile.autoOpen = false
    announce(NS, drop({ id = 2 }))
    assertFalse(NS.IsWindowShown())
    local solo = T.enableAddon()
    solo.db.profile.situations.solo.autoOpen = false   -- Solo auto-opens by default (DW-06)
    announce(solo, drop({ id = 3 }))
    assertFalse(solo.IsWindowShown(), "solo, tracked with its auto-open off, is not an auto-open situation")
end)

-- ── reasons everywhere ──────────────────────────────────────────────────────────────────────

test("shell: every control on the chrome has a tooltip with a reason", function()
    local NS, f = shown()
    local W, c = NS.Window, NS.WindowFilterBar.Controls()
    local status, sort = NS.WindowFooter.Parts(), c.sort
    NS.addon:SendMessage(NS.MSG.RESTRICTION_CHANGED, "combat", true)
    local widgets = { NS.FooterRow.Mark("scan"), NS.FooterRow.Mark("fold"), f.minimizeButton, f.badge, f.newChip, f.tabs.group,
        f.tabs.history, c.view, c.quality, c.content, c.search, sort,
        status }
    for i, w in ipairs(widgets) do
        local tip = W.TooltipOf(w)
        assertTrue(#tip >= 2 and type(tip[1]) == "string" and type(tip[2]) == "string", "widget " .. i)
    end
    NS.Window.SelectTab("history")
    assertEqual(T.tipPlain(W.TooltipOf(c.quality)[2]), "• On this tab: not used", "a grayed control says why")
end)

-- ── degraded ────────────────────────────────────────────────────────────────────────────────

test("shell: without the Widgets library the window builds with no dead dropdown", function()
    local skip = {}
    for _, rel in ipairs(T.loadAddon.libFiles) do
        if rel:find("/Widgets") then skip[#skip + 1] = rel end
    end
    assertTrue(#skip >= 1)
    local NS = shown({ skip = skip })
    assertTrue(NS.MakeDropdown(nil, 100) == nil, "no Widgets library: the dropdown seam builds nothing")
    local c = NS.WindowFilterBar.Controls()
    assertTrue(c.view == nil and c.quality == nil and c.content == nil)
    assertTrue(c.search == nil, "no search box either: the bar degrades as the dropdowns do (LibKa0s#52)")
    assertTrue(c.sort == nil, "no Sort either")
    local line, foot = NS.WindowFooter.Parts()
    assertTrue(foot ~= nil and line ~= nil, "a footer of the same height, with its line")
    assertEqual(foot:GetHeight(), NS.FooterMetric("HEIGHT"))
    assertTrue(line.text:GetText():find("Inspect", 1, true) ~= nil, "the status still reads")
    NS.CloseMenu()
end)

-- red under: NS.BareFooter with no marks (RX-24), so a degraded install lost Scan group, Post my
-- tradeables and Announce to group (RX-30: the bare footer keeps the controls)
test("rx30: without the Widgets library the bare footer keeps the tab's controls as marks", function()
    local skip = {}
    for _, rel in ipairs(T.loadAddon.libFiles) do
        if rel:find("/Widgets") then skip[#skip + 1] = rel end
    end
    local NS = shown({ skip = skip })
    assertTrue(NS.MakeDropdown(nil, 100) == nil, "no Widgets library: the dropdown seam builds nothing")
    local _, foot = NS.WindowFooter.Parts()
    assertEqual(#foot.marks, NS.FooterRow.SLOTS, "every slot a tab can bind")
    assertEqual(table.concat(NS.FooterRow.Shown(), ","), "fold,scan", "Drops' controls, the toggle in the corner")
    local scan = NS.FooterRow.Mark("scan")
    assertTrue(scan:GetParent() == foot, "on the bare footer")
    assertEqual(scan:GetWidth(), NS.FooterMetric("MARK"), "the library's mark size")
    local asked = 0
    NS.ScanGroup = function() asked = asked + 1 end
    scan:__fire("OnClick")
    assertEqual(asked, 1, "the mark presses its control")
    assertEqual(NS.Window.TooltipOf(scan)[1], (NS.WindowTitleBar.ScanTip()), "and names it")
end)

test("rx30: the bare footer lays its marks right to left from the corner, the right line left of them", function()
    local NS, w = shown()
    local parent = w.body
    local pressed
    local foot = NS.BareFooter(parent, { marks = { { icon = "a", onClick = function() pressed = 1 end },
        { icon = "b" } } })
    assertEqual(#foot.marks, 2)
    local p1 = { foot.marks[1]:GetPoint(1) }
    assertEqual(p1[1] .. " " .. p1[3], "RIGHT RIGHT")
    assertTrue(p1[2] == foot, "the first mark in the corner")
    local p2 = { foot.marks[2]:GetPoint(1) }
    assertTrue(p2[2] == foot.marks[1] and p2[3] == "LEFT", "the next left of it")
    assertTrue(foot.right.__points[1][2] == foot.marks[2], "the right line left of the last mark")
    foot.marks[1]:__fire("OnClick")
    assertEqual(pressed, 1)
    assertEqual(foot.marks[1].icon:GetTexture(), "a", "its art")
    assertEqual(#NS.BareFooter(parent).marks, 0, "no marks asked: none")
end)

-- SD-DW-94 (LibKa0s#94): the bare footer lays out only its shown marks, as W.Footer does from Widgets
-- minor 30, so a degraded install's words reach the leftmost shown mark too. The mock fires no
-- OnShow or OnHide, so each change fires the script the client would. red under: the bare footer of
-- RX-30, which chained every mark whether it showed or not.
test("sd-dw-94: the bare footer gives a hidden mark no slot, and lays again on each show and hide", function()
    local NS, w = shown()
    local foot = NS.BareFooter(w.body, { marks = { { icon = "a" }, { icon = "b" }, { icon = "c" } } })
    local m1, m2, m3 = foot.marks[1], foot.marks[2], foot.marks[3]
    assertTrue(foot.right.__points[1][2] == m3, "all shown: the right line left of the third")
    m2:Hide(); m2:__fire("OnHide")
    m3:Hide(); m3:__fire("OnHide")
    assertTrue(foot.right.__points[1][2] == m1 and foot.right.__points[1][3] == "LEFT",
        "one shown: the right line left of it, no slot for the hidden two")
    assertTrue(foot.left.__points[2][2] == foot.right, "the words up to the right line")
    m3:Show(); m3:__fire("OnShow")
    local p3 = { m3:GetPoint(1) }
    assertTrue(p3[2] == m1 and p3[3] == "LEFT", "the third shown takes the hidden second's slot")
    assertTrue(foot.right.__points[1][2] == m3, "and the right line follows it")
    m1:Hide(); m3:Hide(); m3:__fire("OnHide")
    local pr = foot.right.__points[1]
    assertTrue(pr[2] == foot and pr[3] == "RIGHT", "none shown: the right line in the corner")
end)

-- M11 review leftover (feedback-3 spec §5, DW-B5): near the top of the screen the tooltip goes below.
-- Re-pinned by AD-92-DW (was Window.AboveFits, gone with Window.PlaceAbove): the room above is
-- measured on the tooltip's real height and the gap, by LibKa0s-Tooltip-1.0's PlaceAttached.
test("filter bar tooltip: it flips below only when the tooltip's real height has no room above", function()
    local NS, _, m = shown()
    local view = NS.WindowFilterBar.Controls().view
    -- the control's top at 878: 878 + 2 + 200 is 1080, exactly fits
    assertEqual((hoverAbove(m, view, { 800, 858, 900, 878 }, 300, 200)), "BOTTOM>BOTTOMLEFT", "exactly fits")
    assertEqual((hoverAbove(m, view, { 800, 859, 900, 879 }, 300, 200)), "TOP>BOTTOMLEFT", "one more: below")
    assertEqual((hoverAbove(m, view, { 800, 600, 900, 620 }, 300, 200)), "BOTTOM>BOTTOMLEFT")
end)

test("filter bar tooltip: near the top of the screen it opens below the control, never over it", function()
    local NS, _, m = shown()
    local view = NS.WindowFilterBar.Controls().view
    local pts, rel, x, y = hoverAbove(m, view, { 800, 1000, 900, 1020 }, 300, 120)
    assertEqual(pts, "TOP>BOTTOMLEFT", "its top center TIP_GAP under the control")
    assertTrue(rel == m.UIParent)
    assertEqual(x, 850); assertEqual(y, 998)
    pts, _, x = hoverAbove(m, view, { 1800, 1000, 1900, 1020 }, 300, 120)
    assertEqual(pts, "TOP>BOTTOMLEFT", "near the right edge too, slid left"); assertEqual(x, 1770)
    assertEqual((hoverAbove(m, view, { 800, 880, 900, 900 }, 300, 120)), "BOTTOM>BOTTOMLEFT", "room above: above")
end)
