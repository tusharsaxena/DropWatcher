-- tests/test_compact_fit.lua — the compact view's fit to the drops (DW-23, issue #23; the owner's
-- ruling of 2026-12-13): on the Drops tab in the compact layout the window's height follows its
-- cards, from its top edge, within COMPACT_MIN_H and the fit's tallest, which a corner drag sets and
-- Reset position forgets; History and Insights keep the stored height; `window.compactFit` turns it off.
--
-- The mock lays nothing out (an anchored frame answers 0 for its height), so a case gives the cards'
-- scroll view its height (the frame's less the chrome) and the scroll child its cards' height.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local CHROME = 150   -- a made-up chrome: the title bar, tabs, filters and footer over the cards

-- The window shown in the compact layout on Drops, its cards' view sized as the client lays it out.
local function compact()
    local NS, _, m = T.enableAddon()
    NS.ShowWindow()
    NS.SetWindowMode("compact")
    local f = NS.Window.Frame()
    local cv = f.panes.group.compactView
    assertTrue(cv ~= nil, "the Drops pane drew its cards' view")
    rawset(cv.scroll, "GetHeight", function() return f:GetHeight() - CHROME end)
    return NS, f, cv, m
end

-- The cards' height, held through the repaints a case runs (each draw sets the scroll child's).
local function cards(cv, height) rawset(cv.content, "GetHeight", function() return height end) end

local function pointOf(f) return table.concat({ f:GetPoint(1) }, ",", 1, 1) .. "," ..
    table.concat({ select(3, f:GetPoint(1)) }, ",") end

-- ── pure ────────────────────────────────────────────────────────────────────────────────────

test("fit: the tallest is a drag's height, else the stored height, else 560, within compact's bounds", function()
    local WC = T.newAddon().WindowCompact
    assertEqual(WC.FitMax(nil), 560); assertEqual(WC.FitMax("tall"), 560)
    assertEqual(WC.FitMax(nil, 646), 646, "the stored height"); assertEqual(WC.FitMax(600, 646), 600, "a drag wins")
    assertEqual(WC.FitMax(600), 600)
    assertEqual(WC.FitMax(1400), 900, "capped at COMPACT_MAX_H")
    assertEqual(WC.FitMax(100), 220, "raised to COMPACT_MIN_H")
end)

test("fit: the height is the chrome plus the cards, within the least and the tallest", function()
    local WC = T.newAddon().WindowCompact
    assertEqual(WC.FitHeight(CHROME, 300, 900), 450)
    assertEqual(WC.FitHeight(CHROME, 30, 900), 220, "never under COMPACT_MIN_H")
    assertEqual(WC.FitHeight(CHROME, 2000, 900), 900, "capped: the cards scroll")
    assertEqual(WC.FitHeight(CHROME, 2000, 600), 600, "a drag's tallest caps it")
    -- red under: an empty view sized to its chrome alone
    assertEqual(WC.FitHeight(CHROME, 1, 900), 220, "no drops: the least, and the empty state")
    assertEqual(WC.FitHeight(CHROME, nil, 900), 220)
end)

test("fit: every card style's cards fit with no gap (DW-9's shorter cards measured, not counted)", function()
    local NS = T.newAddon()
    local WC, CG, CC, K = NS.WindowCompact, NS.CompactGroup, NS.CompactCards, NS.Constants.WINDOW
    for _, style in ipairs(CC.STYLES) do
        local m = CG.Metrics(nil, CC.STYLE_LINES[style])
        for _, n in ipairs({ 1, 3 }) do
            -- one group header, then n cards (CG.Draw's y)
            local content = K.GROUP_H + n * (m.height + CG.GAP)
            local want = math.max(CHROME + content, 220)
            assertEqual(WC.FitHeight(CHROME, content, 900), want, style .. " x" .. n)
        end
        assertEqual(WC.FitHeight(CHROME, K.GROUP_H + 30 * (m.height + CG.GAP), 900), 900, style .. ": many cap")
    end
end)

-- ── the edge ────────────────────────────────────────────────────────────────────────────────

test("fit: on by default, the Drops tab's window takes its cards' height and keeps its top edge", function()
    local NS, f, cv = compact()
    assertTrue(NS.Setting("window.compactFit"), "on by default")
    assertEqual(f:GetHeight(), 560, "before the fit: the stored height")
    cards(cv, 300)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 450)
    assertEqual(pointOf(f), "TOPRIGHT,CENTER,540,300", "a TOP* point stays as it is")
    cards(cv, 1)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 220, "no drops: the least")
    cards(cv, 4000)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 560, "many: the stored (default) height, and the cards scroll")
    assertEqual(NS.addon.db.profile.window.geometry, nil, "the fitted height is never stored")
end)

test("fit: a window stored at its center turns to TOPLEFT where it stands before it resizes", function()
    local NS, f, cv = compact()
    f:ClearAllPoints()
    f:SetPoint("CENTER", nil, "CENTER", 0, 0)
    rawset(f, "GetLeft", function() return 700 end)
    rawset(f, "GetTop", function() return 820 end)
    cards(cv, 300)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(pointOf(f), "TOPLEFT,BOTTOMLEFT,700,820")
    assertEqual(table.concat(NS.addon.db.profile.window.geometry.compact.point, ","), "TOPLEFT,BOTTOMLEFT,700,820",
        "the same place, stored")
    assertEqual(f:GetHeight(), 450)
end)

test("fit: a repaint queues one fit for the next frame, however many come", function()
    local NS, f, cv, m = compact()
    cards(cv, 300)
    local queued = #m.__timers
    NS.Window.Refresh(); NS.Window.Refresh(); NS.Window.Refresh()
    assertTrue(#m.__timers <= queued + 1, "one fit queued for the burst")
    m.advance(0.01)
    assertEqual(f:GetHeight(), 450)
end)

test("fit: History and Insights keep the stored height; back on Drops it fits again", function()
    local NS, f, cv = compact()
    cards(cv, 300)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 450)
    NS.Window.SelectTab("history")
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 560, "History: the stored height")
    NS.Window.SelectTab("group")
    cards(cv, 300)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 450)
end)

test("fit: the full layout and a minimized window are left alone", function()
    local NS, f, cv = compact()
    cards(cv, 300)
    NS.WindowCompact.ApplyFit(f)
    NS.Window.SetMinimized(true)
    local h = f:GetHeight()
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), h, "minimized: the title bar alone")
    NS.Window.SetMinimized(false)
    assertEqual(f:GetHeight(), 450, "the expand takes the fitted height, with no flash of the stored one")
    NS.SetWindowMode("full")
    assertEqual(f:GetHeight(), 600)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 600, "the full layout never fits")
end)

test("fit: a corner drag on Drops sets the tallest and leaves the stored height; Reset forgets it", function()
    local NS, f, cv = compact()
    cards(cv, 4000)
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    f:SetSize(480, 640)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 640, "no fit fights the drag")
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    local g = NS.addon.db.profile.window.geometry.compact
    assertEqual(g.fitMax, 640); assertEqual(g.width, 480)
    assertEqual(g.height, nil, "History's height is not the drag's")
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 640, "capped at the drag's height")
    cards(cv, 100)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 250, "fewer cards still shrink it")
    NS.Window.ResetPosition()
    assertEqual(NS.addon.db.profile.window.geometry, nil)
    cards(cv, 4000)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 560, "Reset: the default height again")
end)

test("fit: with no tallest dragged, the window's stored height caps the fit, else its default", function()
    -- red under: a fit whose tallest falls back to COMPACT_MAX_H (900): the owner's window, stored at
    -- 646 before the fit existed, grew past it to 900 (owner report, 2026-12-15).
    local NS, f, cv = compact()
    local W = NS.addon.db.profile.window
    W.geometry = { compact = { height = 646 } }
    cards(cv, 4000)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 646, "never past the height the player gave the window")
    cards(cv, 100)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 250, "fewer cards still shrink it")
    W.geometry = nil
    cards(cv, 4000)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 560, "nothing stored: compact's default height")
end)

test("fit: a drag on History stores the height, as without the fit", function()
    local NS, f = compact()
    NS.Window.SelectTab("history")
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    f:SetSize(440, 700)
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    local g = NS.addon.db.profile.window.geometry.compact
    assertEqual(g.width .. "x" .. g.height, "440x700"); assertEqual(g.fitMax, nil)
end)

test("fit: off, Drops keeps the stored size and a drag stores the height", function()
    local NS, f, cv = compact()
    cards(cv, 300)
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 450)
    assertTrue(NS.SchemaRuntime.Set("window.compactFit", false))
    assertEqual(f:GetHeight(), 560, "the row's reaction lays the window out at its stored size")
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 560)
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    f:SetSize(400, 700)
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    assertEqual(NS.addon.db.profile.window.geometry.compact.height, 700)
    assertTrue(NS.SchemaRuntime.Set("window.compactFit", true))
    NS.WindowCompact.ApplyFit(f)
    assertEqual(f:GetHeight(), 450, "on again: it fits")
end)

test("fit: Window › Layout › Mode's row, a bool on by default", function()
    local NS = T.newAddon()
    local row = NS.SchemaRuntime.FindRow("window.compactFit")
    assertTrue(row ~= nil)
    assertEqual(row.type, "bool"); assertEqual(row.default, true)
    assertEqual(row.page, "window"); assertEqual(row.group, "Layout"); assertEqual(row.subgroup, "Mode")
    assertEqual(row.label, "Fit the compact view to its drops")
    assertFalse(row.tooltip:find("height the window already has", 1, true) == nil, "the tooltip names the tallest with no drag")
end)

test("fit: a fit and a queued one allocate nothing (the compact refresh pair's ceiling, tests/perf.lua)", function()
    local NS, f, cv = compact()
    local heights = { 300, 120, 2000 }
    local WC = NS.WindowCompact
    for i = 1, 30 do cards(cv, heights[i % 3 + 1]); WC.ApplyFit(f) end
    collectgarbage("collect"); collectgarbage("stop")
    local before = collectgarbage("count")
    for i = 1, 300 do
        cards(cv, heights[i % 3 + 1])
        WC.ApplyFit(f)
        WC.RequestFit()   -- one already queued: nothing more
    end
    local after = collectgarbage("count")
    collectgarbage("restart")
    -- the case's own closures (cards) are 300 small allocations; the fit adds none
    collectgarbage("collect"); collectgarbage("stop")
    local b2 = collectgarbage("count")
    for i = 1, 300 do cards(cv, heights[i % 3 + 1]) end
    local own = collectgarbage("count") - b2
    collectgarbage("restart")
    assertTrue((after - before) - own < 1, string.format("the fit allocated %.2f KB", (after - before) - own))
end)

-- ── test mode and the simulator (docs/test-sim/2026-12-14 TS-6, TS-7) ───────────────────────

-- The window shown compact on Drops, its cards' view laid out as the client lays it: the body (and
-- the scroll view in it) moves down by the TEST or SIM strip's height (f.body's offset), so the
-- chrome the fit measures counts the strip. The cards' height is what the pane last drew.
local function laidOut(pre)
    local NS, _, m = T.enableAddon()
    if pre then pre(NS, m) end
    NS.ShowWindow()
    NS.SetWindowMode("compact")
    local f = NS.Window.Frame()
    local cv = f.panes.group.compactView
    rawset(cv.scroll, "GetHeight", function()
        local pt = f.body.__points[1]
        return f:GetHeight() - CHROME + (pt and pt[5] or 0)
    end)
    return NS, f, cv, m
end

test("fit: test mode on fills to the tallest and scrolls, the TEST strip in the chrome; off, back to the least and the empty state", function()
    -- red under: a test-mode switch whose repaint asks for no fit (planted: Window's RequestFit call
    -- removed), and a strip left out of the chrome (the body not moved down by it)
    local NS, f, cv, m = laidOut(function(_, mock) mock.seedGearJournal() end)
    m.advance(0.01)
    assertEqual(f:GetHeight(), 220, "no drops: the least")
    NS.SetTestMode(true)
    m.advance(0.01)
    assertTrue(f.banner:IsShown(), "the TEST strip shows")
    local strip = f.banner:GetHeight()
    assertTrue(strip > 0)
    assertEqual(f.body.__points[1][5], -strip, "the body, and the first card, start under the strip")
    assertTrue(cv.content:GetHeight() > 560 - CHROME - strip, "test mode's drops overflow the tallest")
    assertEqual(f:GetHeight(), 560, "filled to the tallest at once; the cards scroll")
    NS.SetTestMode(false)
    m.advance(0.01)
    assertFalse(f.banner:IsShown())
    assertEqual(f:GetHeight(), 220, "off: the least again")
    assertTrue(NS.WindowGroup.Drawn().empty:IsShown(), "and the empty state")
end)

test("fit: a simulation's loot step grows the window by its cards, the SIM strip counted", function()
    -- red under: no fit request on the simulation's repaint, or a SIM strip left out of the chrome
    local NS, f, cv, m = laidOut(function(_, mock) mock.seedGearJournal() end)
    assertTrue(NS.SimScenario.Start("dungeon", nil, { seed = 1 }))
    m.advance(0.01)
    assertTrue(f.simBanner:IsShown(), "the SIM strip shows")
    local strip = f.simBanner:GetHeight()
    assertEqual(f.body.__points[1][5], -strip, "the cards start under the SIM strip")
    local before = f:GetHeight()
    assertTrue(NS.Sim:Run(), "the timeline plays")
    for _ = 1, 60 do
        if #NS.LootFeed.Drops("live") > 0 then break end
        m.advance(1)
    end
    assertTrue(#NS.LootFeed.Drops("live") > 0, "a loot step played")
    m.advance(0.01)
    local content = cv.content:GetHeight()
    local want = math.min(560, math.max(220, CHROME + strip + content))
    assertEqual(f:GetHeight(), want, "the chrome, the SIM strip and the cards")
    assertTrue(f:GetHeight() >= before, "it grew (or held) with the loot")
    NS.Sim:Stop("stop")
end)

test("fit: a fit runs while combat answers true (the window holds no secure child)", function()
    -- red under: a fit gated on combat (planted: ApplyFit returning while NS.Restrictions.InCombat())
    local NS, f, cv, m = compact()
    m.inCombat = true
    m.__fire("PLAYER_REGEN_DISABLED")
    assertTrue(NS.Restrictions.InCombat(), "combat answers true")
    cards(cv, 300)
    NS.Window.Refresh()
    m.advance(0.01)
    assertEqual(f:GetHeight(), 450, "resized in combat")
    m.inCombat = false
    m.__fire("PLAYER_REGEN_ENABLED")
end)
