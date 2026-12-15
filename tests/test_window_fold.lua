-- tests/test_window_fold.lua — the main window's minimize on the library's stock mark and fold (MIN-DW,
-- Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md; standalone-windows v2.132.0,
-- *The minimize mark*; LibKa0s-Widgets-1.0 WidgetsHeader minor 5's `spec.minimize` and `W.Fold`).
--
-- The first five cases are the characterization, green on the host's own mark before the move: a
-- fold hides the body and the grip and takes the window to its band, the state lives in the profile
-- (`window.minimized`), a fold writes no saved size, a window saved folded comes back folded, and the
-- window (no secure child) folds in combat. The rest pin the move itself: the mark is the strip's
-- stock `minimize` (inward of settings, the `minimise` / `expand` faces and the stock tips' words), one
-- `W.Fold` lays the window, and a repaint never turns the mark's face (MultiMeters' lesson: the face
-- turns only on a state change).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function shown(pre)
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    if pre then pre(NS) end
    NS.ShowWindow()
    return NS, NS.Window.Frame(), m
end

-- ── characterization ─────────────────────────────────────────────────────────────────────────

test("fold: the mark folds the window to its band and expands it, the state in the profile", function()
    local NS, f = shown()
    assertTrue(f.body:IsShown())
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertTrue(NS.Window.IsMinimized())
    assertEqual(NS.addon.db.profile.window.minimized, true, "kept in the profile, like Lock")
    assertFalse(f.body:IsShown(), "the body goes")
    assertEqual(f:GetHeight(), 32, "the band and its two edges")
    assertTrue(f:IsShown(), "the frame itself stays shown")
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertFalse(NS.Window.IsMinimized())
    assertTrue(NS.addon.db.profile.window.minimized == nil, "expanded: the key is cleared, as before")
    assertTrue(f.body:IsShown())
    assertEqual(f:GetHeight(), 600)
end)

test("fold: a fold and an expand leave the saved size and point as they were", function()
    local NS, f = shown()
    f.GetLeft = function() return 460 end
    f.GetTop = function() return 840 end
    NS.Window.SetMinimized(true)
    NS.Window.SetMinimized(false)
    local g = NS.addon.db.profile.window.geometry.full
    local point = table.concat(g.point, ",")
    local w, h = g.width, g.height
    NS.Window.SetMinimized(true)
    assertEqual(table.concat(g.point, ","), point, "folded: the same saved point")
    assertTrue(g.width == w and g.height == h, "folded: the folded height is never written")
    NS.Window.SetMinimized(false)
    assertEqual(table.concat(g.point, ","), point, "expanded: the same saved point")
    assertTrue(g.width == w and g.height == h, "expanded: the same saved size")
    assertEqual(f:GetHeight(), 600, "the expand gives the height back")
end)

test("fold: the resize grip hides while folded and comes back expanded", function()
    local NS, f = shown()
    assertTrue(f.resizeGrip:IsShown())
    NS.Window.SetMinimized(true)
    assertFalse(f.resizeGrip:IsShown())
    NS.Window.Refresh()
    assertFalse(f.resizeGrip:IsShown(), "a repaint keeps it hidden")
    NS.Window.SetMinimized(false)
    assertTrue(f.resizeGrip:IsShown())
end)

test("fold: a profile saved folded builds the window folded; one without the key builds it expanded", function()
    local NS, f = shown(function(ns) ns.addon.db.profile.window.minimized = true end)
    assertTrue(NS.Window.IsMinimized())
    assertFalse(f.body:IsShown())
    assertEqual(f:GetHeight(), 32)
    local NS2, f2 = shown()
    assertFalse(NS2.Window.IsMinimized(), "an existing profile with no key starts expanded")
    assertTrue(f2.body:IsShown())
end)

test("fold: the window hosts no secure child, so it folds and expands in combat", function()
    local NS, f, m = shown()
    m.inCombat = true
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertTrue(NS.Window.IsMinimized(), "folded in combat")
    assertFalse(f.body:IsShown())
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertFalse(NS.Window.IsMinimized(), "expanded in combat")
    m.inCombat = false
end)

-- ── the stock mark and the fold ──────────────────────────────────────────────────────────────

test("fold: the mark is the strip's stock minimize, inward of settings, not a host extra", function()
    local _, f = shown()
    local hb = f.headerButtons
    assertTrue(hb.minimize ~= nil and hb.minimize == f.minimizeButton, "hb.minimize is the window's mark")
    assertTrue(hb.extras.minimize == nil, "no host extra keyed minimize")
    assertEqual(table.concat(hb.order, ","), "lock,mode,minimize,settings,close")
    assertEqual(type(f.minimizeButton.SetMinimized), "function")
end)

test("fold: the mark's two faces and words follow the state", function()
    local NS, f = shown()
    local b = f.minimizeButton
    assertFalse(b:GetMinimized())
    assertEqual(b:GetArt(), "minimise")
    assertEqual(NS.Window.TooltipOf(b)[1], "Minimize window")
    NS.Window.SetMinimized(true)
    assertTrue(b:GetMinimized())
    assertEqual(b:GetArt(), "expand", "the library's expand face, declared on the icon line")
    assertEqual(NS.Window.TooltipOf(b)[1], "Expand window")
    NS.Window.SetMinimized(false)
    assertFalse(b:GetMinimized())
    assertEqual(b:GetArt(), "minimise")
end)

test("fold: one W.Fold lays the window, reading the profile", function()
    local NS, f = shown()
    assertTrue(type(f.fold) == "table" and f.fold.__isFold == true, "the window's fold")
    assertFalse(f.fold:IsFolded())
    NS.Window.SetMinimized(true)
    assertTrue(f.fold:IsFolded())
    NS.addon.db.profile.window.minimized = nil
    assertFalse(f.fold:IsFolded(), "the profile is the state")
end)

test("fold: a repaint does not turn the mark's face; a state change does, once", function()
    local NS, f = shown()
    local b = f.minimizeButton
    local calls = 0
    local set = b.SetMinimized
    b.SetMinimized = function(self, on) calls = calls + 1; return set(self, on) end
    NS.Window.Refresh(); NS.Window.Refresh()
    assertEqual(calls, 0, "a repaint leaves the face alone")
    NS.Window.SetMinimized(true)
    assertEqual(calls, 1, "the fold turns it once")
    NS.Window.Refresh()
    assertEqual(calls, 1)
end)

-- ── the stock mark in test mode and in a simulation (docs/test-sim/2026-12-14 TS-8) ─────────

-- Whether a frame is on screen: shown, and every parent shown (the mock's IsVisible looks at the
-- frame alone).
local function onScreen(frame)
    while frame do
        if not frame:IsShown() then return false end
        frame = frame:GetParent()
    end
    return true
end

local function press(f) f.minimizeButton:__fire("OnClick", "LeftButton") end

test("fold: the stock mark in test mode and during a simulation shows the TEST / SIM word on the band, the strip on expand", function()
    -- red under: a fold that hides the title-bar word with the body, or no marker on the fold (FF-3: the
    -- word is the fold's own, WidgetsHeader minor 6's spec.marker)
    for _, layout in ipairs({ "full", "compact" }) do
        local NS, f, m = shown(function(ns) ns.addon.db.profile.window.mode = layout end)
        NS.SetWindowMode(layout)
        m.seedGearJournal()
        NS.SetTestMode(true)
        assertTrue(onScreen(f.banner), layout .. ": the TEST strip marks the expanded window")
        press(f)
        assertTrue(NS.Window.IsMinimized(), layout .. ": folded by the stock mark")
        assertFalse(onScreen(f.banner), layout .. ": the strip goes with the body")
        assertTrue(f.fold:MarkerShown() and onScreen(f.titleBar), layout .. ": the word marks the band")
        assertEqual(f.fold:Marker():GetText(), layout == "compact" and "TEST" or "TEST MODE")
        press(f)
        assertFalse(NS.Window.IsMinimized())
        assertTrue(onScreen(f.banner), layout .. ": the strip again on expand")
        assertFalse(f.fold:MarkerShown(), layout .. ": the word goes")
        NS.SetTestMode(false)
    end
end)

test("fold: folded during a simulation, the SIM word marks the band and n new counts the simulated drops", function()
    -- red under: a fold that hides the SIM word with the body, or a counter blind to simulated drops
    for _, layout in ipairs({ "full", "compact" }) do
        local NS, f, m = shown()
        NS.SetWindowMode(layout)
        m.seedGearJournal()
        assertTrue(NS.SimScenario.Start("dungeon", nil, { seed = 1 }))
        NS.ShowWindow()
        NS.Window.Refresh()
        assertTrue(onScreen(f.simBanner), layout .. ": the SIM strip")
        press(f)
        assertTrue(NS.Window.IsMinimized())
        assertTrue(f.fold:MarkerShown() and onScreen(f.titleBar), layout .. ": the SIM word on the band")
        assertEqual(f.fold:Marker():GetText(), "SIM")
        assertFalse(onScreen(f.simBanner), layout .. ": the strip goes with the body")
        assertEqual(NS.Window.NewCount(), 0)
        assertTrue(NS.Sim:Run())
        for _ = 1, 60 do
            if #NS.LootFeed.Drops("live") > 0 then break end
            m.advance(1)
        end
        local n = #NS.LootFeed.Drops("live")
        assertTrue(n > 0, layout .. ": a loot step played while folded")
        assertEqual(NS.Window.NewCount(), n, layout .. ": n new counts the simulated drops")
        assertTrue(NS.Window.IsMinimized(), layout .. ": still folded")
        press(f)
        assertTrue(onScreen(f.simBanner), layout .. ": the SIM strip again on expand")
        assertEqual(NS.Window.NewCount(), 0, layout .. ": the counter clears")
        NS.Sim:Stop("stop")
    end
end)
