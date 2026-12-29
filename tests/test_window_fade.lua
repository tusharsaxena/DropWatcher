-- tests/test_window_fade.lua — the window fade (LibKa0s#98; FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER, calls C1 to C5 and C8; LibKa0s-Widgets-1.0 WidgetsFade minor 1,
-- LibKa0s-Options-1.0 OptionsAppearance minor 9's FadeRows).
--
-- General › Window carries the library's three rows (Fade windows and displays, on; Fade-in and Fade-out
-- duration, 0.2 s each, 0 to 1 in 0.05 steps) at `general.fade`, `general.fadeIn` and `general.fadeOut`,
-- registered as this addon's fade config, so a write takes at the next show or hide. A fourth row, Tool
-- window scale (`general.toolScale`, LibKa0s#167), sizes the library's own windows. The main window
-- shows and hides through the fader: it fades in to the Master opacity and out before its real Hide, a
-- toggle reads the logical state (a second press during a fade-out reverses it), and the visibility
-- ladder's hide (combat) keeps the player's choice across the deferred Hide.
--
-- The kit runs every fade instantly (LIBKA0S_FADE_MODE = "instant", kit revision 76); these cases step
-- the ramp with W.FadeMode("live") and W.FadeStep, and put the mode back with W.FadeMode(nil).
-- Test mode's window (TS2-2 of docs/test-sim/2026-12-16): the window test mode opens fades in and out,
-- test mode off then on inside the fade-out keeps it, and combat ending test mode leaves no fade running.
-- The Offer panel, the Edit message box, the Rolls panel and the roll-popup cards have their own cases
-- in tests/test_offer_panel.lua, tests/test_rolls_panel.lua and tests/test_roll_popup.lua.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function near(a, b, what)
    assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6, (what or "") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end

-- An enabled addon with the fade live (stepped by the case), and the library's Widgets.
local function live(pre)
    local NS, _, m = T.enableAddon()
    if pre then pre(NS) end
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    return NS, W, m
end

local function done(W) W.FadeMode(nil) end

-- ── the Window tab ──────────────────────────────────────────────────────────────────────────

test("fade: General › Window holds the three fade rows after Simulator and before the Skin tab", function()
    -- red under: no Window tab (the rows never added, or added after Appearance)
    local NS = T.enableAddon()
    local groups, seen = {}, {}
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.page == "general" and row.group and not seen[row.group] then
            seen[row.group] = true
            groups[#groups + 1] = row.group
        end
    end
    local order = table.concat(groups, "|")
    assertTrue(order:find("Simulator|Window|Chat|Appearance", 1, true) ~= nil, "the strip's order: " .. order)
    local want = {
        { "general.fade", "bool", true, "Fade windows and displays" },
        { "general.fadeIn", "number", 0.2, "Fade-in duration (s)" },
        { "general.fadeOut", "number", 0.2, "Fade-out duration (s)" },
    }
    for _, w in ipairs(want) do
        local row = NS.SchemaRuntime.FindRow(w[1])
        assertTrue(row ~= nil, w[1] .. " is a schema row")
        assertEqual(row.type, w[2]); assertEqual(row.default, w[3]); assertEqual(row.label, w[4])
        assertEqual(row.page, "general"); assertEqual(row.group, "Window")
        assertEqual(NS.SchemaRuntime.Get(w[1]), w[3], w[1] .. ": the profile default")
    end
    local fadeIn = NS.SchemaRuntime.FindRow("general.fadeIn")
    assertEqual(fadeIn.min, 0); assertEqual(fadeIn.max, 1); assertEqual(fadeIn.step, 0.05)
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale = true` (three rows), or a profile default without the key
    local NS, _, m = T.enableAddon()
    local rows = {}
    for _, r in ipairs(NS.addon.Settings.Schema) do
        if r.page == "general" and r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4)
    local row = rows[4]
    assertEqual(row.path, "general.toolScale"); assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2); assertEqual(row.step, 0.05)
    assertNil(row.disabledIf, "the fade switch does not dim it")
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    assertEqual(NS.SchemaRuntime.Get("general.toolScale"), 1, "the profile default")
    assertEqual(NS.addon.db.profile.general.toolScale, 1, "stored in the profile")
    assertEqual(W.ToolScale("DropWatcher"), 1)
    NS.SchemaRuntime.Set("general.toolScale", 1.5)
    assertEqual(W.ToolScale("DropWatcher"), 1.5, "the fade source answers it")
end)

-- LK-179 (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/Panel.lua names. Drop
-- Watcher opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
    -- opens left out, or masterScale left out
    local NS = T.enableAddon()
    local tip = NS.SchemaRuntime.FindRow("general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, simulator = true, performance = true,
        ["skin picker"] = true, export = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.SchemaRuntime.FindRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, simulator, performance and skin picker windows. " ..
        "Separate from Master scale.")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened)
    local NS = T.enableAddon()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SchemaRuntime.Set("general.toolScale", 1.5)
    assertEqual(#got, 1, "resized while open"); near(got[1], 1.5, "the new scale")
    NS.SchemaRuntime.Set("general.toolScale", 1)
    assertEqual(#got, 2, "and back"); near(got[2], 1, "the default")
end)

test("fade: the rows are this addon's fade config, read at every fade", function()
    -- red under: no W.RegisterFade (the library's defaults answer whatever the profile says)
    local NS, _, m = T.enableAddon()
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    local on, fin, fout = W.FadeConfig("DropWatcher")
    assertTrue(on == true); near(fin, 0.2, "in"); near(fout, 0.2, "out")
    NS.SchemaRuntime.Set("general.fadeIn", 0.5)
    NS.SchemaRuntime.Set("general.fadeOut", 0)
    NS.SchemaRuntime.Set("general.fade", false)
    on, fin, fout = W.FadeConfig("DropWatcher")
    assertTrue(on == false, "the switch"); near(fin, 0.5, "fade-in"); near(fout, 0, "fade-out")
end)

-- ── the main window ─────────────────────────────────────────────────────────────────────────

test("fade: the window fades in to the Master opacity on open and out before its real Hide on close", function()
    -- red under: the window's plain Show and Hide (shown at once at full alpha, hidden at once)
    local NS, W = live(function(ns) ns.SchemaRuntime.Set("alpha", 0.8) end)
    NS.Window.Open()
    local f = NS.Window.Frame()
    assertTrue(f:IsShown())
    near(f:GetAlpha(), 0, "the fade-in starts at 0")
    assertTrue(NS.Window.IsShown())
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.4, "half way to the Master opacity")
    W.FadeStep(0.2)
    near(f:GetAlpha(), 0.8, "it ends at the Master opacity, never 1")
    NS.Window.Close()
    assertTrue(f:IsShown(), "still on screen while it fades out")
    assertFalse(NS.Window.IsShown(), "but logically hidden")
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.4, "half way out")
    W.FadeStep(0.2)
    assertFalse(f:IsShown(), "hidden after the fade-out")
    near(f:GetAlpha(), 0.8, "the resting alpha is back on the hidden frame")
    assertFalse(NS.State.windowOpen == true)
    done(W)
end)

test("fade: a second toggle during the fade-out reverses it, and the window stays open", function()
    -- red under: a toggle that reads the frame's own IsShown (the second press hides it again)
    local NS, W = live()
    NS.Window.Toggle()
    W.FadeFinish()
    local f = NS.Window.Frame()
    near(f:GetAlpha(), 1)
    NS.Window.Toggle()
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.5, "half way out")
    NS.Window.Toggle()
    assertTrue(NS.Window.IsShown(), "the second press shows it again")
    assertEqual(W.FadeIsFading(f), "in", "from where it was")
    W.FadeStep(0.2)
    assertTrue(f:IsShown()); near(f:GetAlpha(), 1, "back at rest, never hidden")
    assertTrue(NS.State.windowOpen == true, "the player's choice is open")
    done(W)
end)

test("fade: a duration of 0 and the switch off show and hide the window at once", function()
    -- red under: a fader that ignores the registered config (the 0.2 s defaults always)
    local NS, W = live(function(ns)
        ns.SchemaRuntime.Set("general.fadeIn", 0)
        ns.SchemaRuntime.Set("general.fadeOut", 0)
    end)
    NS.Window.Open()
    local f = NS.Window.Frame()
    near(f:GetAlpha(), 1, "0 s: at rest at once"); assertEqual(W.FadeActive(), 0)
    NS.Window.Close()
    assertFalse(f:IsShown(), "0 s: hidden at once")
    NS.SchemaRuntime.Set("general.fadeIn", 0.2)
    NS.SchemaRuntime.Set("general.fadeOut", 0.2)
    NS.SchemaRuntime.Set("general.fade", false)
    NS.Window.Open()
    near(f:GetAlpha(), 1, "off: at rest at once"); assertEqual(W.FadeActive(), 0)
    NS.Window.Close()
    assertFalse(f:IsShown(), "off: hidden at once")
    done(W)
end)

test("fade: the ladder's hide (out of combat only) fades the window out and keeps the player's choice", function()
    -- red under: the deferred Hide's OnHide reading the player's close (windowOpen false, auto-close disarmed)
    local NS, W = live(function(ns) ns.SchemaRuntime.Set("visibility", "outOfCombat") end)
    NS.Window.Open()
    W.FadeFinish()
    local f = NS.Window.Frame()
    NS.Window.UpdateVisibility(true)   -- the combat edge
    assertTrue(f:IsShown(), "fading out")
    W.FadeStep(0.3)
    assertFalse(f:IsShown(), "hidden by the ladder")
    f:__fire("OnHide")   -- the client runs the frame's OnHide on the real Hide
    assertTrue(NS.State.windowOpen == true, "the player's choice survives the deferred Hide")
    NS.Window.UpdateVisibility(false)   -- combat ends
    assertTrue(f:IsShown(), "back when the ladder allows it")
    W.FadeFinish()
    near(f:GetAlpha(), 1)
    done(W)
end)

test("fade: a Master opacity change while the window is shown takes at once and is the next fade's end", function()
    -- red under: a fader whose resting alpha is the frame's alpha when attached (the old opacity comes back)
    local NS, W = live()
    NS.Window.Open()
    W.FadeFinish()
    local f = NS.Window.Frame()
    NS.SchemaRuntime.Set("alpha", 0.6)
    near(f:GetAlpha(), 0.6, "applied at once")
    NS.Window.Close()
    W.FadeFinish()
    NS.Window.Open()
    W.FadeFinish()
    near(f:GetAlpha(), 0.6, "the fade-in ends at the new opacity")
    done(W)
end)

-- ── test mode (TS2-2 of docs/test-sim/2026-12-16) ───────────────────────────────────────────

test("fade: test mode opens the window with a fade-in and closes it with a fade-out, and off then on inside the fade-out keeps it open", function()
    -- red under: Window.UpdateVisibility showing and hiding with bare Show / Hide (shown at full
    -- alpha at once, hidden at once, so the reversal has nothing to reverse)
    local NS, W = live(function(ns) ns.SchemaRuntime.Set("alpha", 0.8) end)
    assertFalse(NS.Window.IsShown(), "closed to start")
    NS.SetTestMode(true)
    local f = NS.Window.Frame()
    assertTrue(f:IsShown(), "on screen")
    near(f:GetAlpha(), 0, "the fade-in starts at 0")
    assertTrue(NS.Window.IsShown(), "logically shown at once")
    W.FadeStep(0.3)
    near(f:GetAlpha(), 0.8, "it rests at the Master opacity")
    assertTrue(f.banner:IsShown(), "the TEST strip")
    NS.SetTestMode(false)
    assertFalse(NS.Window.IsShown(), "logically hidden at once")
    assertTrue(f:IsShown(), "still on screen while it fades out")
    W.FadeStep(0.3)
    assertFalse(f:IsShown(), "hidden at the end of the fade-out")
    -- Off, then on again before the fade-out ends: the fade reverses and the window stays.
    NS.SetTestMode(true)
    W.FadeFinish()
    NS.SetTestMode(false)
    W.FadeStep(0.1)
    near(f:GetAlpha(), 0.4, "half way out")
    NS.SetTestMode(true)
    assertTrue(NS.Window.IsShown(), "shown again")
    assertEqual(W.FadeIsFading(f), "in", "from where it was")
    W.FadeStep(0.3)
    assertTrue(f:IsShown(), "never hidden")
    near(f:GetAlpha(), 0.8, "back at rest")
    assertTrue(f.banner:IsShown(), "with the TEST strip")
    NS.SetTestMode(false)
    W.FadeFinish()
    done(W)
end)

test("fade: combat ending test mode leaves no window half-faded", function()
    -- red under: a fade-out left running past combat start (the fader's combat finish skipped)
    local NS, W, m = live()
    NS.SetTestMode(true)
    W.FadeFinish()
    local f = NS.Window.Frame()
    near(f:GetAlpha(), 1)
    m.inCombat = true
    m.__fire("PLAYER_REGEN_DISABLED")
    assertFalse(NS.State.testMode == true, "combat ended test mode")
    assertFalse(NS.Window.IsShown(), "the window test mode opened goes")
    assertTrue(W.FadeIsFading(f) == nil, "no fade left running into combat")
    assertFalse(f:IsShown(), "hidden before the lockdown")
    near(f:GetAlpha(), 1, "at its resting alpha")
    done(W)
end)
