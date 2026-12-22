-- tests/test_compact_chrome.lua — the window's chrome in the compact layout (compact spec §4, DW-C4):
-- the short title with TEST and SIM, the badge's lock and count, the icon Scan group, the short tabs,
-- the one-row filter bar with View, the search box and the Filters menu (LibKa0s-Widgets' cascade:
-- a child level per full-bar dropdown, Quality, Content and Character, and the footer's Sort, each
-- ticked from and picked through that dropdown), the shortened strip and the
-- one-line footer. The pure labels first, then the chrome drawn headless under the mock, and the
-- full layout taking every control back.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function shown(mode)
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    NS.ShowWindow()
    if mode then NS.SetWindowMode(mode) end
    return NS, NS.Window.Frame(), m
end

local function textOf(region) return region and region:GetText() end

-- ── pure ────────────────────────────────────────────────────────────────────────────────────

test("chrome: the tabs' labels are Drops, History and Insights in both layouts (feedback-5 spec §3)", function()
    local CC = T.newAddon().CompactChrome
    assertEqual(CC.TabText("group", true), "Drops")
    assertEqual(CC.TabText("history", true), "History")
    assertEqual(CC.TabText("insights", true), "Insights")
    assertEqual(CC.TabText("insights", false), "Insights")
    assertEqual(CC.TabText("group", false), "Drops")
    assertEqual(CC.TabText("history", false), "History")
end)

test("chrome: TEST MODE and SIM shorten to TEST and SIM", function()
    local CC = T.newAddon().CompactChrome
    assertEqual(CC.ModeWord("test", true), "TEST"); assertEqual(CC.ModeWord("test", false), "TEST MODE")
    assertEqual(CC.ModeWord("sim", true), "SIM"); assertEqual(CC.ModeWord("sim", false), "SIM")
end)

test("chrome: the compact badge shows the queued count beside its lock, or nothing", function()
    local CC = T.newAddon().CompactChrome
    assertEqual(CC.BadgeShort(2), "2"); assertEqual(CC.BadgeShort(0), ""); assertEqual(CC.BadgeShort(nil), "")
end)

test("chrome: the footer's one line is inspect freshness and the situation", function()
    local CC = T.newAddon().CompactChrome
    assertEqual(CC.FooterLine({ members = 4, good = 4, situation = "mythicPlus" }), "Inspect 4/4 · Mythic+")
    assertEqual(CC.FooterLine({ members = 0, situation = "solo" }), "No group · Solo")
    assertEqual(CC.FooterLine({ members = 2, good = 1, situation = "raid", sim = { members = 2 } }),
        "Inspect 1/2 · Sim: Raid")
    assertEqual(CC.FooterLine({ members = 3, good = 0, situation = "pvp", tracking = false }),
        "Inspect 0/3 · PvP (not tracked)")
    assertEqual(CC.FooterLine(nil), "No group · ?")
end)

test("chrome: the footer's tooltip carries every full segment, its words then its reasons (RX-09)", function()
    local NS = T.newAddon()
    local tip = NS.WindowFooter.StatusTip({ members = 4, good = 3, outOfRange = 1,
        lastLootAgo = 75, situation = "dungeon", tracking = true, pawn = "on" })
    assertEqual(tip[1], "Status")
    assertEqual(T.tipPlain(tip[2]), "• Inspect 3/4 fresh · 1 out of range", "a row per segment (feedback-21)")
    assertEqual(T.tipPlain(tip[3]), "• Read recently: 3/4", "then that segment's own rows")
    local plain = {}
    for i = 2, #tip do plain[#plain + 1] = T.tipPlain(tip[i]) end
    local joined = table.concat(plain, "\n")
    for _, want in ipairs({ "• Last loot 1m ago", "• Situation: Dungeon", "• Pawn: on", "• Status: ready" }) do
        assertTrue(joined:find(want, 1, true) ~= nil, want)
    end
    assertEqual(plain[#plain], "Scan group asks for the rest.", "the hints last")
end)

local HONORS_ALL = { quality = true, content = true, char = true }

local function defaults(over)
    local d = { quality = "fixed", qualityDefault = "fixed", content = "instance", current = "Me-Realm" }
    for k, v in pairs(over or {}) do d[k] = v end
    return d
end

test("chrome: the Filters count is Quality, Content and Character off their default, on a tab that honors them", function()
    local CC = T.newAddon().CompactChrome
    local st = { content = "instance", char = { ["Me-Realm"] = true }, sort = "ilvl" }
    assertEqual(CC.CountActive(st, HONORS_ALL, defaults()), 0, "Sort is not counted")
    assertEqual(CC.CountActive({ content = "instance", char = { current = true } }, HONORS_ALL, defaults()), 0,
        "the Current sentinel is the default too")
    st = { content = "all", char = {} }
    assertEqual(table.concat(CC.ActiveKeys(st, HONORS_ALL, defaults({ quality = "dynamicSlot" })), ","),
        "quality,content,char")
    assertEqual(CC.CountActive(st, { content = true, char = true }, defaults({ quality = "dynamicSlot" })), 2,
        "a tab that does not honor Quality does not count it")
    assertEqual(CC.CountActive(st, HONORS_ALL, defaults({ content = "all" })), 1, "the seeded Content is the default")
    assertFalse(CC.IsActive("sort", st, HONORS_ALL, defaults()))
    assertFalse(CC.IsActive("content", nil, HONORS_ALL, defaults()))
end)

test("chrome: the Filters label counts, and its tooltip lists each value, the active ones in yellow", function()
    local CC = T.newAddon{ skin = "ka0s" }.CompactChrome
    assertEqual(CC.FiltersLabel(0), "Filters"); assertEqual(CC.FiltersLabel(2), "Filters · 2")
    local tip = CC.FiltersTip({ quality = "Quality: Rare+", content = "Content: All", char = "Character: Current",
        sort = "Sort: Newest" }, { "content" })
    assertEqual(tip[1], "Filters")
    -- a row per control, its name once (feedback-21); the one off its default in yellow
    assertEqual(T.tipPlain(tip[2]), "• Quality: Rare+")
    assertEqual(T.tipPlain(tip[3]), "• Content: All")
    assertTrue(tip[3]:find("|cfffff56bAll|r", 1, true) ~= nil, "Content is off its default: yellow")
    assertTrue(tip[2]:find("|cfffff56b", 1, true) == nil, "Quality is at its default: plain")
    assertEqual(T.tipPlain(tip[4]), "• Character: Current")
    assertEqual(T.tipPlain(tip[5]), "• Sort: Newest")
    assertEqual(T.tipPlain(tip[6]), "Yellow: off its default.")
end)

-- ── the title bar ───────────────────────────────────────────────────────────────────────────

test("chrome: compact shows the short title; in test mode the strip marks it, so the title stays centered alone", function()
    local NS, f = shown("compact")
    assertEqual(textOf(f.title), "Drop Watcher")
    NS.SetTestMode(true)
    -- red under: the fold's word showing TEST beside the title while the strip is on screen
    assertFalse(f.fold:MarkerShown(), "the strip is the marker (DW-10)")
    assertTrue(f.banner:IsShown())
    assertEqual(NS.WindowTitleBar.FoldWord("test"), "TEST", "the folded word compact would say")
    local pt = f.title.__points[1]
    assertEqual(pt[1], "CENTER"); assertEqual(pt[4], 0, "no word: the title alone, centered")
    NS.SetTestMode(false)
    assertEqual(f.title.__points[1][4], 0, "alone, the title is centered")
    NS.SetWindowMode("full")
    assertEqual(textOf(f.title), "Drop Watcher", "the full title reads no Ka0s either (WT-DW)")
    assertEqual(NS.WindowTitleBar.FoldWord("test"), "TEST MODE")
    assertEqual(NS.WindowTitleBar.FoldWord("sim"), "SIM")
end)

test("chrome: compact and minimized in test mode, TEST shows beside the title and the two center together", function()
    local NS, f = shown("compact")
    NS.SetTestMode(true)
    NS.Window.SetMinimized(true)
    assertTrue(f.fold:MarkerShown(), "minimized: the strip is gone with the body, the word comes back")
    assertEqual(textOf(f.fold:Marker()), "TEST")
    local pt = f.title.__points[1]
    assertEqual(pt[1], "CENTER"); assertTrue(pt[4] < 0, "shifted left by half the word")
    NS.Window.SetMinimized(false)
    assertFalse(f.fold:MarkerShown())
    assertEqual(f.title.__points[1][4], 0)
    NS.SetTestMode(false)
end)

-- red under: no title-bar OnSizeChanged hook of the addon's (the library's SkinPaintTitle lays the
-- title again on every size change, centered at 0, and the drag kept that until onResizeStop)
test("chrome: a resize drag keeps the compact title where the window places it, the word beside it", function()
    local NS, f = shown("compact")
    NS.SetTestMode(true)
    NS.Window.SetMinimized(true)
    local want = f.title.__points[#f.title.__points]
    assertTrue(want[4] < 0, "placed left of center by half the word")
    f.titleBar:__setGeom(300, 24)
    f.titleBar:__fire("OnSizeChanged", 300, 24)
    local pts = f.title.__points
    assertEqual(#pts, 1, "one point, the window's")
    assertEqual(pts[1][1], "CENTER"); assertTrue(pts[1][2] == f.titleBar)
    assertTrue(pts[1][4] < 0, "still shifted by the word, mid-drag: " .. tostring(pts[1][4]))
    NS.Window.SetMinimized(false)
    NS.SetTestMode(false)
end)

test("chrome: a simulation reads SIM in compact, in its cyan; expanded, the sim strip marks it with the short wrapped line", function()
    local NS, f = shown("compact")
    assertEqual(NS.WindowTitleBar.FoldWord("sim"), "SIM", "the folded word (its cyan: tests/test_window_shell.lua)")
    assertTrue(T.simBare(NS):Start({ scenario = "test" }))
    NS.Window.Refresh()
    -- red under: no sim strip, the SIM word beside the title as the marker
    assertFalse(f.fold:MarkerShown(), "the sim strip is the marker (DW-10)")
    assertTrue(f.simBanner:IsShown())
    assertFalse(f.banner:IsShown())
    assertEqual(textOf(f.simBanner.text), "SIM: a made-up session. Nothing is sent. /dw sim stop ends it.")
    assertTrue(f.simBanner.text:GetWordWrap(), "compact: the short words may take two lines")
    assertEqual(f.title.__points[1][4], 0, "the title alone, centered")
    assertTrue(NS.CompactChrome.ModeStrip(f) == f.simBanner)
    NS.SetWindowMode("full")
    assertEqual(textOf(f.simBanner.text),
        "SIM: a made-up group session through the real engine. Nothing is sent. /dw sim stop ends it.")
    assertFalse(f.simBanner.text:GetWordWrap())
    NS.Sim:Stop()
    NS.Window.Refresh()
    assertFalse(f.simBanner:IsShown(), "gone with the simulation")
    assertTrue(NS.CompactChrome.ModeStrip(f) == f.banner, "no mode: the test strip (hidden)")
end)

test("chrome: the body moves down by the sim strip's height while a simulation runs", function()
    local NS, f = shown()
    local K = NS.Constants.WINDOW
    local base = -(K.TAB_H + 4 + K.FILTER_H)
    assertEqual(f.panes.group.__points[1][5], base, "the panes under the filter bar")
    assertEqual(f.body.__points[1][5], 0, "no mode: the body under the title bar")
    assertTrue(T.simBare(NS):Start({ scenario = "test" }))
    NS.Window.Refresh()
    -- red under: a body offset only in test mode
    assertEqual(f.body.__points[1][5], -NS.TestStripHeight())
    assertEqual(f.panes.group.__points[1][5], base, "the panes move with the body")
    assertEqual(f.simBanner:GetHeight(), NS.TestStripHeight(), "CC.Paint sizes the strip in force")
    NS.Sim:Stop()
    NS.Window.Refresh()
    assertEqual(f.body.__points[1][5], 0)
end)

test("chrome: the badge collapses to its lock and the queued count at the bar's left, its tooltip unchanged", function()
    local NS, f, m = shown("compact")
    NS.addon:SendMessage(NS.MSG.RESTRICTION_CHANGED, "encounter", false)
    m.advance(0)
    assertTrue(f.badge:IsShown())
    assertEqual(textOf(f.badge.text), "", "the lock alone")
    -- RX-14: where the lock button left it, at the bar's left edge
    assertEqual(f.badge.__points[1][1], "LEFT"); assertEqual(f.badge.__points[1][2], f.titleBar)
    assertEqual(f.badge.__points[1][3], "LEFT"); assertEqual(f.badge.__points[1][4], 6)
    NS.Asks.Queued = function() return { { kind = "ask", target = "Seta-Realm" }, { kind = "offer", target = "Bo-Realm" } } end
    NS.addon:SendMessage(NS.MSG.ASK_STATE_CHANGED, 1, "queued", "ask", "Seta-Realm")
    assertEqual(textOf(f.badge.text), "2")
    local tip = NS.Window.TooltipOf(f.badge)
    assertEqual(tip[1], "Encounter"); assertEqual(T.tipPlain(tip[5]), "• Queued: Ask to Seta-Realm")
    NS.SetWindowMode("full")
    assertEqual(textOf(f.badge.text), "Encounter · 2 queued")
    assertEqual(f.badge.__points[1][1], "RIGHT")
    assertEqual(f.badge.__points[1][2], f.lockButton, "full: left of the cluster, the lock its first button")
end)

-- RX-14 (plan M6, the owner's smoke ruling): the lock button joins the right-hand cluster in both
-- layouts, immediately left of the layout toggle: lock, layout toggle, minimize, close.
test("chrome: the lock button sits left of the layout toggle in both layouts, the badge apart; a click locks", function()
    local NS, f, m = shown("compact")
    local b = f.lockButton
    -- red under: the RX-08 anchor, LEFT on the title bar. Re-pinned at AD-86-DW (LibKa0s#86): the
    -- strip anchors each mark RIGHT on the bar at its offset, 6 px left of its neighbor.
    local hb = f.headerButtons
    local function leftOfToggle()
        return b.__points[1][1] == "RIGHT" and b.__points[1][2] == f.titleBar
            and hb.offsets.lock == hb.offsets.mode - f.modeButton:GetWidth() - 6
    end
    assertTrue(leftOfToggle(), "compact: immediately left of the layout toggle")
    NS.addon:SendMessage(NS.MSG.RESTRICTION_CHANGED, "encounter", false)
    m.advance(0)
    assertTrue(f.badge.__points[1][2] ~= b, "compact: the badge stays at the left, not on the lock")
    b:__fire("OnClick", "LeftButton")
    assertEqual(NS.addon.db.profile.locked, true)
    assertFalse(f.resizeGrip:IsShown())
    NS.SetWindowMode("full")
    assertTrue(leftOfToggle(), "full: the same place")
    assertEqual(f.badge.__points[1][2], b)
    assertEqual(f.badge.__points[1][3], "LEFT", "full: the badge left of the lock, never under it")
end)

-- How far a cluster button's left edge stands from the bar's right edge, down its RIGHT anchors.
local function fromRight(f, b)
    local p = b.__points[1]
    assertEqual(p[1], "RIGHT", "a cluster button hangs off its right edge")
    assertTrue(p[4] <= 0, "each gap opens leftward")
    local base = 0
    if p[2] ~= f.titleBar then
        assertEqual(p[3], "LEFT", "off its neighbor's left edge, so the two never overlap")
        base = fromRight(f, p[2])
    end
    assertTrue(b:GetWidth() > 0)
    return base - p[4] + b:GetWidth()
end

test("chrome: at the minimum width the cluster's buttons do not overlap and the centered title clears them", function()
    local NS, f, m = shown("compact")
    m.textCharWidth = 9   -- generous: GameFontNormal's widest glyphs
    local K = NS.Constants.WINDOW
    for _, mode in ipairs({ "compact", "full" }) do
        NS.SetWindowMode(mode)
        local minW = mode == "compact" and K.COMPACT_MIN_W or K.MIN_WIDTH
        local order = { f.closeButton, f.minimizeButton, f.modeButton, f.lockButton }
        local last = 0
        for i, b in ipairs(order) do
            local edge = fromRight(f, b)
            assertTrue(edge > last, mode .. ": button " .. i .. " left of the one before")
            last = edge
        end
        local half = (minW - 2) / 2   -- the bar is inset 1 px on each side
        local title = f.title:GetUnboundedStringWidth()
        local word = 11 * #NS.CompactChrome.ModeWord("test", mode == "compact")
        -- TEST beside the title, the two centered together in compact; the title alone centered in full.
        -- Re-pinned at AD-86-DW (LibKa0s#86): the settings mark widened the cluster, so the title is
        -- measured where it is placed (minimized in test mode, the word up at the same generous
        -- width), no longer where centering alone would put it: it moves left as far as it must.
        NS.SetTestMode(true)
        NS.Window.SetMinimized(true)
        f.fold:Marker().GetStringWidth = function() return word end
        f.titleX = nil
        NS.CompactChrome.PlaceTitle(f)
        assertTrue(f.fold:MarkerShown(), mode .. ": the word beside the title")
        local p = f.title.__points[#f.title.__points]
        assertEqual(p[1], "CENTER", mode .. ": centered")
        local gap = NS.WindowTitleBar.MODE_GAP
        local reach = p[4] + title / 2 + gap + word
        assertTrue(reach < half - last, mode .. ": the title clears the lock button at " .. minW .. " px")
        NS.Window.SetMinimized(false)
        NS.SetTestMode(false)
    end
end)

test("chrome: the title bar has no Scan group in either layout; compact's is the footer's mark", function()
    local NS, f = shown("compact")
    -- red under: compact's title bar carrying a second Scan group beside the strip's (feedback-16)
    assertTrue(f.scanButton == nil, "no Scan group in the title bar")
    local b = NS.FooterRow.Mark("scan")
    assertTrue(b:IsShown(), "the footer's mark (RX-24)")
    assertEqual(NS.Window.TooltipOf(b)[1], "Scan group")
    local scanned = 0
    NS.ScanGroup = function() scanned = scanned + 1 end
    b:__fire("OnClick", "LeftButton")
    assertEqual(scanned, 1)
    NS.SetWindowMode("full")
    assertTrue(f.scanButton == nil)
end)

-- ── the tabs ────────────────────────────────────────────────────────────────────────────────

test("chrome: the three tabs keep a reduced width, their names in their tooltips", function()
    local NS, f = shown("compact")
    local CC = NS.CompactChrome
    assertEqual(textOf(f.tabs.group.label), "Drops")
    assertEqual(textOf(f.tabs.history.label), "History")
    assertEqual(f.tabs.group:GetWidth(), CC.TAB_W)
    assertEqual(f.tabs.history.__points[1][4], CC.TAB_W + NS.Constants.WINDOW.TAB_GAP)
    assertEqual(f.tabs.insights.__points[1][4], 2 * (CC.TAB_W + NS.Constants.WINDOW.TAB_GAP))
    assertTrue(3 * CC.TAB_W + 2 * NS.Constants.WINDOW.TAB_GAP <= NS.Constants.WINDOW.COMPACT_MIN_W - 2 * NS.Constants.WINDOW.INSET,
        "three tabs fit the least compact width")
    assertEqual(NS.Window.TooltipOf(f.tabs.insights)[1], "Insights")
    assertEqual(NS.Window.TooltipOf(f.tabs.group)[1], "Drops")
    assertEqual(NS.Window.TooltipOf(f.tabs.history)[1], "History")
    NS.SetWindowMode("full")
    assertEqual(textOf(f.tabs.group.label), "Drops")
    assertEqual(f.tabs.group:GetWidth(), NS.Constants.WINDOW.TAB_W)
end)

-- ── the filter bar ──────────────────────────────────────────────────────────────────────────

-- THE FILTERS MENU is LibKa0s-Widgets' cascade (minor 23, V89A-DW): W.ContextMenu on the Filters
-- button, one `submenu` row per full-bar dropdown. The rows the seam hands the library are captured
-- (and passed on, so the library's own menu opens): their labels, their nesting, and each child's
-- radio, keepOpen and selected, the tick read from the dropdown itself.

local function captureMenu(NS)
    local seen, open = {}, NS.ContextMenu
    NS.ContextMenu = function(anchor, rows, opts)
        local menu = open(anchor, rows, opts)
        seen[#seen + 1] = { anchor = anchor, rows = rows, opts = opts, menu = menu }
        return menu
    end
    return seen
end

local function child(sub, value)
    for _, r in ipairs(sub) do if r.value == value then return r end end
end

local function ticked(sub)
    local out = {}
    for _, r in ipairs(sub) do if r.selected(r) then out[#out + 1] = r.value end end
    return table.concat(out, ",")
end

local function pick(r) r.onClick(r.value, r) end

test("chrome: the bar is one row: View, the search box (Filter…) and Filters on the right", function()
    local NS, f = shown("compact")
    local c, p = NS.WindowFilterBar.Controls(), NS.CompactChrome.Parts()
    assertTrue(p.filters:IsShown())
    assertEqual(textOf(p.filters.label), "Filters")
    assertEqual(p.filters.__points[1][2], f.filterHost)
    assertEqual(c.view:GetWidth(), NS.CompactChrome.VIEW_W)
    assertTrue(c.search:IsShown())
    assertEqual(textOf(c.search.hint), "Filter…")
    local pts = c.search.__points
    assertEqual(pts[1][2], c.view); assertEqual(pts[2][2], p.filters)
    -- red under: the hand-built panel the dropdowns were reparented into
    assertTrue(p.panel == nil, "no hand-built panel: the Filters menu is the library's cascade")
    for _, key in ipairs({ "quality", "content", "char" }) do
        assertTrue(c[key]:GetParent() == f.filterHost, key .. " stays on the full bar")
        assertFalse(c[key]:IsShown(), key .. " hidden in compact: the cascade lists it")
    end
    assertTrue(c.sort:GetParent() == f.filterHost, "Sort stays on the full bar (RX-24)")
    assertFalse(c.sort:IsShown(), "Sort hidden in compact too")
end)

test("chrome: Filters opens the library's cascade on its button, one submenu per dropdown, its rows the dropdown's own", function()
    local NS = shown("compact")
    local c, p = NS.WindowFilterBar.Controls(), NS.CompactChrome.Parts()
    local sort = c.sort
    local seen = captureMenu(NS)
    p.filters:__fire("OnClick")
    assertEqual(#seen, 1, "one W.ContextMenu call")
    local call = seen[1]
    assertTrue(call.anchor == p.filters, "anchored on the Filters button")
    assertTrue(call.menu ~= nil and call.menu:IsShown(), "the library's shared menu is open")
    local rows = call.rows
    assertEqual(#rows, 4, "Quality, Content, Character and Sort")
    local want = { { "Quality", c.quality }, { "Content", c.content }, { "Character", c.char }, { "Sort", sort } }
    for i, w in ipairs(want) do
        local r = rows[i]
        assertEqual(r.label, w[1], "the control's name")
        assertEqual(type(r.submenu), "table", w[1] .. " opens a child level")
        assertEqual(#r.submenu, #w[2]._options, w[1] .. ": one row per option of its dropdown")
        for j, opt in ipairs(w[2]._options) do
            assertEqual(r.submenu[j].label, opt.label, w[1] .. " row " .. j)
            assertEqual(r.submenu[j].value, opt.value)
            assertEqual(type(r.submenu[j].selected), "function", "the tick is read live")
        end
    end
    for _, i in ipairs({ 1, 2, 4 }) do
        for _, r in ipairs(rows[i].submenu) do
            assertTrue(r.radio == true, rows[i].label .. ": single-select rows are radio")
            assertFalse(r.keepOpen == true, rows[i].label .. ": a pick closes the menu")
        end
    end
    for _, r in ipairs(rows[3].submenu) do
        assertTrue(r.keepOpen == true, "Character is multi-select: a pick keeps the menu open")
        assertFalse(r.radio == true, "a multi-select row is no radio")
    end
end)

test("chrome: each child's tick reads its own dropdown, and a pick goes through it, count and tooltip in step", function()
    local NS, f = shown("compact")
    local FB, c, p = NS.WindowFilterBar, NS.WindowFilterBar.Controls(), NS.CompactChrome.Parts()
    local sort = c.sort
    local seen = captureMenu(NS)
    p.filters:__fire("OnClick")
    local rows, menu = seen[1].rows, seen[1].menu
    local quality, content, char, sorts = rows[1].submenu, rows[2].submenu, rows[3].submenu, rows[4].submenu
    assertEqual(ticked(content), "session", "Content ticks the tab's value")
    assertEqual(ticked(sorts), FB.State("group").sort, "Sort ticks the tab's order")
    assertEqual(ticked(quality), c.quality._value, "Quality ticks the mode in force")
    -- Current is the preset that selects exactly you: its own predicate and your row, both lit, as
    -- the dropdown's own menu lights them.
    assertEqual(ticked(char), "current," .. T.ME, "Character: Current")
    pick(child(content, "instance"))
    assertEqual(FB.State("group").content, "instance", "through the dropdown's own onSelect")
    assertEqual(c.content._value, "instance", "the full bar's dropdown holds the pick")
    assertEqual(ticked(content), "instance")
    assertEqual(textOf(p.filters.label), "Filters · 1")
    pick(child(char, "all"))
    assertEqual(next(FB.State("group").char), nil, "Character: All")
    assertEqual(next(c.char._selected), nil, "the dropdown's own set, emptied by its ToggleSelected")
    assertEqual(ticked(char), "all", "All ticked, as the dropdown highlights it")
    assertEqual(textOf(p.filters.label), "Filters · 2")
    assertTrue(menu:IsShown(), "a multi-select pick leaves the menu open")
    local tip = NS.Window.TooltipOf(p.filters)
    assertEqual(tip[1], "Filters")
    assertEqual(T.tipPlain(tip[3]), "• Content: This instance")
    assertTrue(tip[3]:find("|cfffff56b", 1, true) ~= nil, "off its default: yellow")
    assertEqual(T.tipPlain(tip[4]), "• Character: All")
    assertEqual(T.tipPlain(tip[5]), "• Sort: Newest")
    pick(child(sorts, "ilvl"))
    assertEqual(FB.State("group").sort, "ilvl", "Sort in the menu sorts the tab")
    assertEqual(sort._value, "ilvl")
    assertEqual(ticked(sorts), "ilvl", "one choice ticked")
    assertEqual(textOf(p.filters.label), "Filters · 2", "Sort is not counted")
    pick(child(quality, "dynamicSlot"))
    assertEqual(c.quality._value, "dynamicSlot", "Quality through its own onSelect")
    assertEqual(ticked(quality), "dynamicSlot")
    NS.Window.SelectTab("history")
    assertEqual(textOf(p.filters.label), "Filters", "History starts from its own defaults, none counted (feedback-13 spec §0)")
    assertTrue(f:IsShown())
end)

test("chrome: a control the tab does not honor is a disabled row, as its dropdown is grayed", function()
    local NS = shown("compact")
    NS.Window.SelectTab("history")
    local seen = captureMenu(NS)
    NS.CompactChrome.Parts().filters:__fire("OnClick")
    local rows = seen[1].rows
    assertTrue(rows[1].disabled == true, "History does not honor Quality")
    for i = 2, 4 do assertFalse(rows[i].disabled == true, rows[i].label) end
end)

test("chrome: a second click on Filters closes the menu, and so do hiding, minimizing and going back to full", function()
    local NS, f = shown("compact")
    local p = NS.CompactChrome.Parts()
    local seen = captureMenu(NS)
    p.filters:__fire("OnClick")
    local menu = seen[1].menu
    assertTrue(menu:IsShown())
    p.filters:__fire("OnClick")
    assertFalse(menu:IsShown(), "a second click closes it")
    p.filters:__fire("OnClick")
    NS.Window.SetMinimized(true)
    assertFalse(menu:IsShown(), "minimized")
    NS.Window.SetMinimized(false)
    p.filters:__fire("OnClick")
    f:GetScript("OnHide")(f)
    assertFalse(menu:IsShown(), "hidden")
    NS.ShowWindow()
    p.filters:__fire("OnClick")
    assertTrue(menu:IsShown())
    NS.SetWindowMode("full")
    assertFalse(menu:IsShown(), "full")
end)

test("chrome: without LibKa0s-Widgets there is no dropdown to list, so no Filters button and no menu", function()
    local NS = T.enableAddon{ skip = { "libs/LibKa0s/Widgets.lua" } }
    NS.ShowWindow()
    NS.SetWindowMode("compact")
    local p = NS.CompactChrome.Parts()
    assertFalse(p.filters:IsShown(), "nothing to hold")
    assertTrue(NS.ContextMenu(p.filters, { { label = "x" } }) == nil, "the seam answers nil")
    NS.CompactChrome.ToggleFilters()   -- no error, nothing opened
end)

test("chrome: the full layout takes every control back to its place on the bar, Sort at its right edge", function()
    local NS, f = shown("compact")
    NS.SetWindowMode("full")
    local c, p = NS.WindowFilterBar.Controls(), NS.CompactChrome.Parts()
    assertFalse(p.filters:IsShown())
    assertEqual(c.view:GetWidth(), 132)
    assertTrue(c.quality:GetParent() == f.filterHost)
    assertEqual(c.quality.__points[1][2], c.view)
    assertEqual(c.char.__points[1][2], c.content)
    assertEqual(c.char:GetWidth(), 168)
    assertEqual(#c.search.__points, 2, "both edges anchored (feedback-4 spec §4)")
    assertEqual(c.search.__points[1][1], "LEFT"); assertEqual(c.search.__points[1][2], c.char)
    assertEqual(c.search.__points[1][4], 8, "the gap between the dropdowns")
    assertEqual(c.search.__points[2][1], "RIGHT"); assertTrue(c.search.__points[2][2] == c.sort)
    assertEqual(textOf(c.search.hint), "Filter looter or item…")
    assertTrue(c.search:GetWidth() > 0)
    local sort = c.sort
    -- red under: Sort on Drops' strip over the footer (feedback-10 spec §3; RX-24 moved it)
    assertTrue(sort:GetParent() == f.filterHost and sort:IsShown(), "Sort back on the bar")
    assertEqual(sort.__points[1][1], "RIGHT"); assertEqual(sort:GetWidth(), 150)
end)

-- ── the strip and the footer ────────────────────────────────────────────────────────────────

test("chrome: the test-mode strip keeps its tooltip with shorter words that may wrap", function()
    local NS, f = shown("compact")
    NS.SetTestMode(true)
    assertTrue(f.banner:IsShown())
    assertEqual(textOf(f.banner.text), "TEST: sample drops in every state. Nothing is whispered; combat ends it.")
    assertEqual(NS.Window.TooltipOf(f.banner)[1], "Test mode")
    local h = NS.CompactChrome.BannerH()
    assertTrue(h >= NS.TestStripHeight())
    assertEqual(f.banner:GetHeight(), h)
    NS.SetWindowMode("full")
    assertEqual(textOf(f.banner.text), "TEST MODE: sample drops of real items in every state. Nothing is whispered. Combat ends it.")
    assertEqual(NS.CompactChrome.BannerH(), NS.TestStripHeight())
    assertEqual(f.banner:GetHeight(), NS.TestStripHeight())
end)

-- Retail bounds GetStringWidth by the width the strip's anchors give its words (the window's less
-- the insets and the art), so only the unbounded width tells a wrap.
test("chrome: the compact strip takes a second line exactly when its words wrap at the window's width", function()
    local NS, f, m = shown("compact")
    local K, CC = NS.Constants.WINDOW, NS.CompactChrome
    NS.SetTestMode(true)
    m.textCharWidth = 5   -- the compact words, 72 characters: 360 wide on one line
    local function at(width)
        f:SetWidth(width)
        f.banner.text.__boundWidth = width - 2 * K.INSET - 30
        NS.Window.Refresh()
        return CC.BannerH()
    end
    local one = NS.TestStripHeight()
    assertEqual(at(380), one + CC.WRAP_H, "380 wide: the words wrap")
    assertEqual(f.banner:GetHeight(), one + CC.WRAP_H)
    assertEqual(f.body.__points[1][5], -(one + CC.WRAP_H), "the body moves down by both lines")
    assertEqual(at(520), one, "520 wide: one line")
    assertEqual(f.banner:GetHeight(), one)
end)

test("chrome: the compact sim strip takes a second line when its words wrap at 380 px", function()
    local NS, f, m = shown("compact")
    local K, CC = NS.Constants.WINDOW, NS.CompactChrome
    assertTrue(T.simBare(NS):Start({ scenario = "test" }))
    m.textCharWidth = 6   -- the compact sim words, 63 characters: 378 wide on one line
    local function at(width)
        f:SetWidth(width)
        f.simBanner.text.__boundWidth = width - 2 * K.INSET - 30
        NS.Window.Refresh()
        return CC.BannerH()
    end
    -- red under: BannerH measuring f.banner, whose words are not the ones on screen
    local one = NS.TestStripHeight()
    assertEqual(at(380), one + CC.WRAP_H, "380 wide: the words wrap")
    assertEqual(f.simBanner:GetHeight(), one + CC.WRAP_H)
    assertEqual(f.body.__points[1][5], -(one + CC.WRAP_H), "the body moves down")
    assertEqual(f.panes.group.__points[1][5], -(K.TAB_H + 4 + K.FILTER_H), "the panes with it")
    assertEqual(at(520), one, "520 wide: one line")
    NS.Sim:Stop()
end)

test("chrome: the footer is one line, inspect and situation, the rest in its tooltip, ticker included", function()
    local NS = T.enableAddon()
    NS.db.profile.situations.solo.track = false   -- Solo is tracked by default (DW-06); this reads an untracked one
    NS.ShowWindow()
    NS.SetWindowMode("compact")
    local status = NS.WindowFooter.Parts()
    assertEqual(textOf(status.text), "No group · Solo (not tracked)")
    local tip = NS.Window.TooltipOf(status)
    assertEqual(tip[1], "Status"); assertEqual(T.tipPlain(tip[2]), "• Inspect: no group")
    NS.WindowFooter.Refresh()   -- the ticker's own repaint stays compact
    assertEqual(textOf(status.text), "No group · Solo (not tracked)")
    NS.SetWindowMode("full")
    assertEqual(textOf(status.text), "Inspect: no group · No loot seen yet · Not tracking in Solo · change in settings · Pawn: off")
end)

test("chrome: switching the chrome keeps every tab's filter state and builds no second window", function()
    local NS, f = shown()
    local FB = NS.WindowFilterBar
    FB.Set("group", "content", "session")
    FB.Set("group", "search", "crown")
    NS.ToggleWindowMode()
    assertEqual(FB.State("group").content, "session")
    assertEqual(NS.WindowFilterBar.Controls().search:GetText(), "crown")
    assertTrue(NS.Window.Frame() == f)
    NS.ToggleWindowMode()
    assertEqual(FB.State("group").search, "crown")
end)

-- ── the Filters menu closes on an outside press (R5-DD) ──────────────────────────────────────
-- Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND5, feedback item 6: a press anywhere outside the
-- Filters menu closes it. The cascade is the library's shared menu, which LISTENS for GLOBAL_MOUSE_DOWN
-- while shown; the Filters button is its anchor, so a press on it is no outside press and its click
-- stays the toggle.

local function openFilters()
    local NS, _, m = shown("compact")
    local p = NS.CompactChrome.Parts()
    local seen = captureMenu(NS)
    p.filters:__fire("OnClick")
    local menu = seen[1].menu
    assertTrue(menu:IsShown(), "open")
    return NS, p, menu, m
end

local function press(menu) menu:__fire("OnEvent", "GLOBAL_MOUSE_DOWN", "LeftButton") end

test("chrome: a press outside the Filters menu closes it", function()
    local _, _, menu = openFilters()
    press(menu)
    assertFalse(menu:IsShown(), "the game world, the window body: closed")
end)

test("chrome: a press on the Filters button keeps the menu open, and the button still toggles", function()
    local _, p, menu = openFilters()
    p.filters.__mouseOver = true
    press(menu)
    assertTrue(menu:IsShown(), "the press on the button leaves its click to toggle")
    p.filters:__fire("OnClick")
    assertFalse(menu:IsShown(), "and the click closes it")
end)

-- ── the selected row's color (FB2-DW-01; LibKa0s v1.113.0, WidgetsDropdown 4; decision D3) ──
-- The Filters menu's Character level is a W.ContextMenu child whose rows carry a tick and the
-- dropdown's class colors: a ticked row paints the selected color beside its tick, never its class
-- color, and an unticked one keeps its own.

test("chrome: the Character level's ticked rows paint the selected color, not their class color", function()
    -- red under: LibKa0s v1.112.0 (WidgetsDropdown 3), where a ticked context-menu row kept its text
    for _, key in ipairs({ "ka0s", "azeroth", "forever" }) do
        local NS, _, m = shown("compact")
        dofile("tests/_kit/mock_paint.lua")(m)
        local W, Skin = m.LibStub("LibKa0s-Widgets-1.0"), m.LibStub("LibKa0s-Skin-1.0")
        Skin:SetChoice("DropWatcher", "ka0s", key)
        local seen = captureMenu(NS)
        NS.CompactChrome.Parts().filters:__fire("OnClick")
        local menu = seen[1].menu
        menu.buttons[3]:__fire("OnClick")   -- Character opens its level
        local sub = menu.__child
        assertTrue(sub ~= nil and sub:IsShown(), key .. ": the Character level is open")
        local r, g, b = W.SelectedColor("DropWatcher")
        local sel = ("%.3f,%.3f,%.3f"):format(r, g, b)
        assertEqual(sel, "1.000,0.820,0.000", key .. ": the selection is Ka0s Default's gold (FB2-LK-04)")
        local function col(btn) local c = m.__paint(btn.fs).textColor; return ("%.3f,%.3f,%.3f"):format(c[1], c[2], c[3]) end
        local rows = seen[1].rows[3].submenu
        local plain = ("%.3f,%.3f,%.3f"):format(unpack(Skin:ResolveSkin(key)["menu.text"]))
        local cr, cg, cb = NS.Compat.ClassColor("MAGE")
        local class = ("%.3f,%.3f,%.3f"):format(cr, cg, cb)
        for i, row in ipairs(rows) do
            local got = col(sub.buttons[i])
            if row.selected(row) then
                assertEqual(got, sel, key .. ": ticked " .. tostring(row.value) .. " paints selected")
                assertTrue(got ~= plain and got ~= class, key .. ": selected differs from plain and class")
            elseif row.value == "all" then
                assertEqual(got, plain, key .. ": an unticked plain row is menu.text")
            end
        end
        assertEqual(ticked(rows), "current," .. T.ME, key .. ": Current and you are the ticked rows")
        W.CloseMenu()
    end
end)
