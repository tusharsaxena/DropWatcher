-- tests/test_window.lua — the main window's shell: the show decision, geometry, lock and test mode
-- (standalone-windows, preview-mode, options-ui-§15).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

test("window: built lazily, on the first show, and not before", function()
    local NS = T.enableAddon()
    assertTrue(NS.Window.Frame() == nil)
    NS.ShowWindow()
    local f = NS.Window.Frame()
    assertTrue(f ~= nil and f:IsShown())
    assertEqual(f.__name, "DropWatcherWindow")
end)

test("window: a tooltip shows on a disabled button too, so the gray No action says why", function()
    local NS, _, m = T.newAddon()
    local b = m.CreateFrame("Button")
    local motion
    rawset(b, "SetMotionScriptsWhileDisabled", function(_, v) motion = v end)
    NS.Window.AttachTooltip(b, function() return "No action", "why" end)
    -- red under: a disabled button fires no OnEnter, so the reason never showed
    assertEqual(motion, true)
end)

test("window: Escape closes it (UISpecialFrames) and it wears the shared close mark", function()
    local NS, _, m = T.enableAddon()
    NS.ShowWindow()
    local listed = false
    for _, name in ipairs(m.UISpecialFrames) do if name == "DropWatcherWindow" then listed = true end end
    assertTrue(listed)
    assertTrue(NS.Window.Frame().closeButton ~= nil)
end)

test("window: General visibility `never` keeps it hidden even when opened", function()
    local NS = T.enableAddon()
    NS.SchemaRuntime.Set("visibility", "never")
    NS.ShowWindow()
    assertFalse(NS.IsWindowShown())
    NS.SchemaRuntime.Set("visibility", "always")
    assertTrue(NS.IsWindowShown(), "the player's choice is kept for the next show")
end)

test("window: `inCombat` shows it only in combat, re-read on both combat edges", function()
    local NS, _, m = T.enableAddon()
    NS.SchemaRuntime.Set("visibility", "inCombat")
    NS.ShowWindow()
    assertFalse(NS.IsWindowShown())
    m.inCombat = true
    m.__fire("PLAYER_REGEN_DISABLED")
    assertTrue(NS.IsWindowShown())
    m.inCombat = false
    m.__fire("PLAYER_REGEN_ENABLED")
    assertFalse(NS.IsWindowShown())
end)

test("window: a drag stores the point, and Reset position forgets it", function()
    local NS = T.enableAddon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", nil, "TOPLEFT", 40, -60)
    f.titleBar:GetScript("OnDragStop")(f.titleBar)
    local pt = NS.addon.db.profile.window.geometry.full.point
    assertEqual(table.concat(pt, ","), "TOPLEFT,TOPLEFT,40,-60")
    NS.Window.ResetPosition()
    assertTrue(NS.addon.db.profile.window.geometry == nil)
    assertEqual(f:GetPoint(1), "CENTER")
end)

test("window: locked, a drag does not start", function()
    local NS = T.enableAddon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    NS.SetLocked(true)
    f.__userPlaced = false
    f.titleBar:GetScript("OnDragStart")(f.titleBar)
    assertFalse(f.__userPlaced, "StartMoving was not called")
    NS.SetLocked(false)
    f.titleBar:GetScript("OnDragStart")(f.titleBar)
    assertTrue(f.__userPlaced)
end)

test("window: resizable from the corner grip, with the design's minimum size", function()
    local NS = T.enableAddon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    assertTrue(f:IsResizable())
    local minW, minH = f:GetResizeBounds()
    assertEqual(minW, 1080, "the least width is the default width (feedback-4 spec §4)")
    assertEqual(minH, 260)
end)

test("window: test mode shows the banner (not the TEST MODE text), and its rows replace the empty state", function()
    local NS = T.enableAddon()
    NS.SetTestMode(true)
    local f = NS.Window.Frame()
    local empty = NS.WindowGroup.Drawn().empty
    assertTrue(f.banner:IsShown())
    assertFalse(f.fold:MarkerShown(), "the strip is the marker (DW-10)")
    assertFalse(empty:IsShown())
    NS.SetTestMode(false)
    NS.ShowWindow()
    assertFalse(f.banner:IsShown())
    assertFalse(f.fold:MarkerShown())
    assertTrue(empty:IsShown())
end)

-- DW-06 (LibKa0s#48): the strip is the library's; DW passes its words and its info mark, anchors it
-- and tips it.
test("window: the test banner is LibKa0s-Widgets' TestStrip with DW's text and the info mark", function()
    local NS, _, m = T.enableAddon()
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    local real, calls = W.TestStrip, {}
    W.TestStrip = function(parent, opts)
        calls[#calls + 1] = { parent = parent, opts = opts }
        return real(parent, opts)
    end
    NS.ShowWindow()
    W.TestStrip = real
    -- red under: buildBanner drawing its own band
    assertEqual(#calls, 2, "one strip per mode, built once with the window")
    local opts = calls[1].opts
    assertEqual(opts.text, "TEST MODE: sample drops of real items in every state. Nothing is whispered. Combat ends it.")
    assertTrue(opts.kind ~= "sim", "the test flavor")
    local sopts = calls[2].opts
    assertEqual(sopts.kind, "sim")
    assertEqual(sopts.text, "SIM: a made-up group session through the real engine. Nothing is sent. /dw sim stop ends it.")
    assertEqual(sopts.icon, NS.Icon("info"))
    assertTrue(type(opts.icon) == "string" and opts.icon:find("info", 1, true) ~= nil, "the catalog's info mark")
    assertEqual(opts.icon, NS.Icon("info"))
    local f = NS.Window.Frame()
    assertTrue(calls[1].parent == f.body)
    -- red under: a strip anchored by hand, between the filter bar and the body (anti-pattern #118)
    assertEqual(opts.dock, "title", "docked by the library under the title bar")
    assertTrue(opts.titleBar == f.titleBar and opts.window == f)
    local p1, p2 = f.banner.__points[1], f.banner.__points[2]
    assertEqual(p1[1] .. "," .. p1[3], "TOPLEFT,BOTTOMLEFT"); assertEqual(p1[4], 0); assertEqual(p1[5], 0)
    assertEqual(p2[1] .. "," .. p2[3], "TOPRIGHT,BOTTOMRIGHT"); assertEqual(p2[4], 0); assertEqual(p2[5], 0)
    assertTrue(p1[2] == f.titleBar and p2[2] == f.titleBar, "directly under the title bar")
    assertEqual(NS.Window.TooltipOf(f.banner)[1], "Test mode", "DW still tips it")
    assertTrue(calls[2].parent == f.body)
    local s1, s2 = f.simBanner.__points[1], f.simBanner.__points[2]
    assertEqual(sopts.dock, "title")
    assertEqual(s1[1] .. "," .. s1[3], "TOPLEFT,BOTTOMLEFT", "the sim strip at the same anchor")
    assertEqual(s1[5], 0); assertEqual(s2[1] .. "," .. s2[3], "TOPRIGHT,BOTTOMRIGHT"); assertEqual(s2[4], 0)
    assertTrue(s1[2] == f.titleBar and s2[2] == f.titleBar)
    assertEqual(f.simBanner.kind, "sim")
    assertEqual(NS.Window.TooltipOf(f.simBanner)[1], "SIM")
end)

test("window: the chrome heights are the library's, never copied into the constants file", function()
    local NS, _, m = T.newAddon()
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    -- red under: a host copy of TEST_STRIP.HEIGHT or FOOTER.HEIGHT (standalone-windows, anti-pattern #118)
    assertTrue(NS.Constants.WINDOW.BANNER_H == nil, "no strip height in the constants file")
    assertTrue(NS.Constants.WINDOW.STRIP_H == nil, "no footer height in the constants file")
    assertEqual(NS.TestStripHeight(), W.TEST_STRIP.HEIGHT)
    assertEqual(NS.FooterMetric("HEIGHT"), W.FOOTER.HEIGHT)
    assertEqual(W.FOOTER.HEIGHT, 24)
end)

test("window: the body moves down by the strip in force, and back when it hides", function()
    local NS = T.enableAddon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    local function top() return f.body.__points[1][5] end
    assertEqual(top(), 0, "no mode: the body under the title bar")
    NS.SetTestMode(true)
    -- red under: a body that stays put under a docked strip
    assertEqual(f.banner:BodyOffset(), NS.TestStripHeight())
    assertEqual(top(), -NS.TestStripHeight(), "the body moves down by the strip")
    assertTrue(f.body.__points[1][2] == f.divider)
    NS.SetTestMode(false)
    assertEqual(top(), 0, "and back when it hides")
end)

test("compact chrome: the full layout's text has a RIGHT point and no wrap; compact wraps", function()
    local NS = T.enableAddon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    NS.SetTestMode(true)
    local text = f.banner.text
    local function hasRight()
        for _, pt in ipairs(text.__points) do if pt[1] == "RIGHT" then return true end end
        return false
    end
    -- red under: layoutStrip clearing the text's points and re-anchoring LEFT only in full
    assertTrue(hasRight(), "full: a long line truncates against the strip's right edge")
    assertFalse(text:GetWordWrap(), "full: one line")
    NS.SetWindowMode("compact")
    assertTrue(hasRight())
    assertTrue(text:GetWordWrap(), "compact: the short words may take two lines")
    assertEqual(text:GetText(), "TEST: sample drops in every state. Nothing is whispered; combat ends it.")
    NS.SetWindowMode("full")
    assertFalse(text:GetWordWrap())
    assertTrue(hasRight())
end)

-- The loaded files minus LibKa0s-Widgets-1.0's, for a load with no Widgets library.
local function noWidgets()
    local skip = {}
    for _, rel in ipairs(T.loadAddon.libFiles) do
        if rel:find("/Widgets") then skip[#skip + 1] = rel end
    end
    assertTrue(#skip >= 1)
    return skip
end

test("window: with no Widgets the window builds, test mode on raises nothing, f.banner is nil and the panes reserve 0", function()
    local NS, _, m = T.enableAddon({ skip = noWidgets() })
    assertTrue(NS.MakeDropdown(nil, 100) == nil, "no Widgets library: the dropdown seam builds nothing")
    assertTrue(NS.MakeTestStrip(m.UIParent, "x") == nil, "the seam answers nil")
    NS.ShowWindow()
    local f = NS.Window.Frame()
    -- red under: a buildBanner that draws its own band when the library is absent
    assertTrue(f.banner == nil, "no strip")
    assertTrue(f.simBanner == nil, "no sim strip")
    NS.SetTestMode(true)
    assertTrue(NS.State.testMode == true)
    assertTrue(f.fold == nil, "no library fold")
    local K = NS.Constants.WINDOW
    assertEqual(NS.CompactChrome.BannerH(), 0)
    assertEqual(f.panes.group.__points[1][5], -(K.TAB_H + 4 + K.FILTER_H), "no reserve")
    NS.SetWindowMode("compact")
    NS.Window.Refresh()
    assertEqual(NS.CompactChrome.BannerH(), 0)
    NS.SetTestMode(false)
    NS.SetWindowMode("full")
    NS.Sim.IsActive = function() return true end
    NS.Window.Refresh()
    assertTrue(f.simBanner == nil and f.fold == nil, "no sim strip and no fold either")
    assertEqual(NS.CompactChrome.BannerH(), 0)
    assertEqual(f.panes.group.__points[1][5], -(K.TAB_H + 4 + K.FILTER_H), "no reserve in a sim either")
end)

test("window: with no Widgets, test mode and a simulation mark the title with their word, expanded and minimized, in both layouts", function()
    -- TS2-1 (preview-mode, *One marker per mode*: "a load with no Widgets library" keeps the header
    -- word; anti-pattern #97). No strip and no fold on this path, so the title word is the one marker.
    local NS = T.enableAddon({ skip = noWidgets() })
    NS.ShowWindow()
    local f = NS.Window.Frame()
    local TB = NS.WindowTitleBar
    local function word() return TB.ModeWord(f) end
    local function counterAnchor() return f.newChip.__points[#f.newChip.__points][2] end
    NS.SetTestMode(true)
    -- red under: FF-3's no-fold path (no strip, no fold and no word: test data drawn unmarked)
    assertTrue(word() ~= nil and word():IsShown(), "full, expanded: a word beside the title")
    assertEqual(word():GetText(), "TEST MODE")
    local onBar = false
    for _, region in ipairs(f.titleBar.__regions) do if region == word() then onBar = true end end
    assertTrue(onBar, "a region of the title bar")
    local r, g, b = word():GetTextColor()
    assertTrue(math.abs(r - 1) < 1e-6 and math.abs(g - 0.65) < 1e-6 and math.abs(b - 0.15) < 1e-6,
        "the test strip's amber at full strength: " .. tostring(r) .. "," .. tostring(g) .. "," .. tostring(b))
    local fp, fs = word():GetFont()
    local tp, ts = f.title:GetFont()
    assertEqual(fp, tp, "the title's face"); assertEqual(fs, ts, "the title's size")
    NS.SetWindowMode("compact")
    NS.Window.Refresh()
    assertEqual(word():GetText(), "TEST", "compact: the short word")
    NS.Window.SetMinimized(true)
    NS.Window.Refresh()
    assertTrue(word() ~= nil and word():IsShown(), "compact, minimized: still marked")
    NS.SetWindowMode("full")
    NS.Window.Refresh()
    assertEqual(word():GetText(), "TEST MODE", "full, minimized")
    assertTrue(counterAnchor() == word(), "the `n new` counter follows the word")
    NS.Window.SetMinimized(false)
    NS.SetTestMode(false)
    NS.Sim.IsActive = function() return true end
    NS.Window.Refresh()
    assertTrue(word() ~= nil and word():IsShown(), "a simulation: marked")
    assertEqual(word():GetText(), "SIM")
    r, g, b = word():GetTextColor()
    assertTrue(math.abs(r - 0.35) < 1e-6 and math.abs(g - 0.8) < 1e-6 and math.abs(b - 1) < 1e-6, "the sim strip's cyan")
    NS.Sim.IsActive = function() return false end
    NS.Window.Refresh()
    assertTrue(word() == nil, "neither mode: no word")
    assertFalse(f.modeWord:IsShown())
    assertTrue(counterAnchor() == f.title, "the counter follows the title alone")
end)

test("window: combat ends test mode, and test mode cannot start in combat", function()
    local NS, _, m = T.enableAddon()
    NS.SetTestMode(true)
    m.inCombat = true
    m.__fire("PLAYER_REGEN_DISABLED")
    -- red under: drop the OnCombatStart test-mode branch in core/DropWatcher.lua
    assertFalse(NS.State.testMode)
    assertFalse(NS.SetTestMode(true), "refused in combat")
    assertFalse(NS.State.testMode)
end)

test("window: with test mode on, Close and Toggle still change what is shown", function()
    local NS = T.enableAddon()
    NS.SetTestMode(true)
    assertTrue(NS.IsWindowShown(), "turning test mode on opens the window")
    -- red under: ShouldShow answering true for test mode alone
    NS.HideWindow()
    assertFalse(NS.IsWindowShown(), "Close wins over test mode")
    NS.ToggleWindow()
    assertTrue(NS.IsWindowShown())
    NS.ToggleWindow()
    assertFalse(NS.IsWindowShown())
    NS.SchemaRuntime.Set("alpha", 0.5)
    assertFalse(NS.IsWindowShown(), "a settings repaint does not bring it back")
end)

test("window: turning test mode off closes the window only when test mode opened it", function()
    local NS = T.enableAddon()
    NS.SetTestMode(true)
    NS.SetTestMode(false)
    assertFalse(NS.IsWindowShown(), "test mode opened it, so off closes it")
    NS.ShowWindow()
    NS.SetTestMode(true)
    NS.SetTestMode(false)
    assertTrue(NS.IsWindowShown(), "the player opened it, so it stays")
end)

test("window: the combat edge decides, even while the player's combat flag lags it", function()
    local NS, _, m = T.enableAddon()
    NS.SchemaRuntime.Set("visibility", "outOfCombat")
    NS.ShowWindow()
    m.inCombat = true
    m.__fire("PLAYER_REGEN_DISABLED")
    assertFalse(NS.IsWindowShown())
    -- the flag still reads "in combat" (a pet, a DoT) when the regen edge arrives
    m.__fire("PLAYER_REGEN_ENABLED")
    assertTrue(NS.IsWindowShown(), "PLAYER_REGEN_ENABLED shows it")
    m.inCombat = false
end)

test("window: a resize saves the anchor with the size, so a settings repaint does not move it", function()
    local NS = T.enableAddon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    -- the client re-anchors the frame while it is sized from the corner
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", nil, "BOTTOMLEFT", 300, 700)
    f:SetSize(640, 400)
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    local g = NS.addon.db.profile.window.geometry.full
    assertEqual(g.width, 640)
    assertEqual(table.concat(g.point, ","), "TOPLEFT,BOTTOMLEFT,300,700")
    NS.SetLocked(true)
    local point, _, rel, x, y = f:GetPoint(1)
    assertEqual(table.concat({ point, rel, x, y }, ","), "TOPLEFT,BOTTOMLEFT,300,700")
end)

test("window: the least width is the sum of Drops' columns, their gaps, the row lead and the chrome (feedback-5 §4, feedback-6 §1)", function()
    local NS = T.newAddon()
    local K, WG = NS.Constants.WINDOW, NS.WindowGroup
    local cols, fixed = WG.COLUMNS, 0
    for _, col in ipairs(cols) do fixed = fixed + (col.width or 0) + K.CELL_GAP end
    -- clients-§6: the Trade window column (76 and its gap) is Retail's alone (Forever port design
    -- §4.4). WoW Forever keeps the same least width, and its Item column takes that room.
    local spare = T.forever and (76 + K.CELL_GAP) or 0
    assertEqual(fixed + spare, 866, "nine fixed columns (Me and Them 127, Trade 112, Trade window 76, Actions 84) and ten gaps")
    assertEqual(WG.LEAD, K.ROW_INDENT + K.CHEVRON_X + K.ROW_CHEVRON + K.CHEVRON_GAP)
    assertEqual(K.MIN_WIDTH, fixed + spare + K.ITEM_MIN + WG.LEAD + K.SCROLL_W + 2 * K.INSET)
    assertEqual(K.MIN_WIDTH, 1080); assertEqual(K.WIDTH, 1080)
    local byKey = {}
    for _, col in ipairs(cols) do byKey[col.key] = col end
    assertEqual(byKey.tradeWindow and byKey.tradeWindow.width, not T.forever and 76 or nil)
    assertEqual(byKey.actions.width, 84)
    assertEqual(byKey.me.width, 127); assertEqual(byKey.them.width, 127)
    -- RX-24: Sort on the bar's right edge (150 and its gap) takes 158 of the search box's 374.
    assertEqual(NS.WindowFilterBar.SearchWidth(K.MIN_WIDTH), 216, "the search box keeps its room")
end)
