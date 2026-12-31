-- tests/test_confirm_combat.lua — the settings pages' confirmations refuse in combat (options-ui-§2,
-- "A host confirmation is refused in combat too", MUST from the LibKa0s v1.130.0 re-vendor;
-- anti-pattern #132). Each StaticPopup a settings-page control opens sits above the page's combat
-- cover, so its accept can arrive mid-pull where the library's write seam never sees it. Reset all
-- settings (General's Master controls button and the page's header Defaults), Comparison's Defaults, Drops › Retention's
-- Purge history… and Keep history for's shorter-window confirmation each ask the options instance's
-- O.RefuseInCombat on the press and again at the top of OnAccept: in combat nothing is shown or
-- written, the library prints its gray notice once and writes one `Cfg` line per refused act.
-- `/dw resetall` is not the options surface and keeps the addon's own rule (no refusal).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local NOTICE = "settings are locked during combat"
local DAY = 86400

local function notices(m)
    local n = 0
    for _, line in ipairs(m.prints) do
        if line:find(NOTICE, 1, true) then n = n + 1 end
    end
    return n
end

-- The `Cfg` lines the library writes through the descriptor's debug (late-bound NS.Debug).
local function spyDebug(NS)
    local lines = {}
    NS.Debug = function(tag, fmt, ...)
        if tag == "Cfg" then lines[#lines + 1] = select("#", ...) > 0 and fmt:format(...) or fmt end
    end
    return lines
end

local function has(list, text)
    for _, s in ipairs(list) do if s == text then return true end end
    return false
end

-- Show a page and answer its ctx and the widgets its first render drew.
local function open(NS, m, key)
    local ctx = NS.addon.Settings.Helpers.__panelFor(key)
    local list = m.__libs["AceGUI-3.0"].__created
    local before = #list
    ctx.panel:Show()
    ctx.panel:__fire("OnShow")
    local drawn = {}
    for i = before + 1, #list do drawn[#drawn + 1] = list[i] end
    return ctx, drawn
end

local function button(drawn, text)
    for _, w in ipairs(drawn) do
        if w.type == "Button" and (w.text == text or w.labelText == text) then return w end
    end
end

-- Drops › Retention's widgets, reached by clicking the strip's tab.
local function retentionTab(NS, m)
    local ctx = open(NS, m, "feed")
    local list = m.__libs["AceGUI-3.0"].__created
    for _, b in ipairs(ctx.__tabLayout.buttons) do
        local before = #list
        b:__fire("OnClick")
        if ctx.activeTab == "Retention" then
            local drawn = {}
            for i = before + 1, #list do drawn[#drawn + 1] = list[i] end
            return drawn
        end
    end
end

local function popupsNamed(m, which)
    local n = 0
    for _, p in ipairs(m.popupsShown) do if p[1] == which then n = n + 1 end end
    return n
end

-- ── Reset all settings ──────────────────────────────────────────────────────────────────────

-- red under: showResetPopup with no refusal (the popup opened mid-pull)
test("confirm combat: Reset all settings and General's Defaults open no popup in combat", function()
    local NS, _, m = T.enableAddon()
    local cfg = spyDebug(NS)
    local S = NS.addon.Settings
    local ctx, drawn = open(NS, m, "general")
    local reset = button(drawn, "Reset all settings")
    assertTrue(reset ~= nil, "Master controls draws Reset all settings")
    m.inCombat = true
    reset:__fire("OnClick")
    ctx.panel.defaultsOnClick()
    assertEqual(popupsNamed(m, S.RESET_POPUP), 0, "no popup in combat")
    assertEqual(notices(m), 1, "the library's gray notice, once per combat")
    assertTrue(has(cfg, "reset all settings refused (in combat)"), "its Cfg line")
    m.inCombat = false
    reset:__fire("OnClick")
    assertEqual(popupsNamed(m, S.RESET_POPUP), 1, "out of combat it asks as before")
end)

-- red under: an OnAccept that resets without asking (a popup left open into a pull)
test("confirm combat: Reset all settings' Yes in combat resets nothing; out of combat it resets", function()
    local NS, _, m = T.enableAddon()
    local S = NS.addon.Settings
    assertTrue(NS.SchemaRuntime.Set("scale", 1.5))
    local _, drawn = open(NS, m, "general")
    button(drawn, "Reset all settings"):__fire("OnClick")
    local shown = m.popupsShown[#m.popupsShown]
    local popup = m.StaticPopupDialogs[S.RESET_POPUP]
    m.inCombat = true
    popup.OnAccept(nil, shown[4])
    assertEqual(NS.Setting("scale"), 1.5, "nothing written")
    assertEqual(notices(m), 1)
    m.inCombat = false
    popup.OnAccept(nil, shown[4])
    assertFalse(NS.Setting("scale") == 1.5, "reset to the default")
end)

test("confirm combat: /dw resetall is the slash surface and keeps the addon's own rule", function()
    local NS, _, m = T.enableAddon()
    local S = NS.addon.Settings
    assertTrue(NS.SchemaRuntime.Set("scale", 1.5))
    NS.addon:OnSlashCommand("resetall")
    local shown = m.popupsShown[#m.popupsShown]
    assertEqual(shown[1], S.RESET_POPUP)
    m.inCombat = true
    m.StaticPopupDialogs[S.RESET_POPUP].OnAccept(nil, shown[4])
    assertFalse(NS.Setting("scale") == 1.5, "the slash path's Yes is not the settings page's")
    assertEqual(notices(m), 0)
end)

-- ── Comparison's Defaults ───────────────────────────────────────────────────────────────────

local WEIGHTS = { [62] = { ITEM_MOD_HASTE_RATING_SHORT = 2 } }
local ASK = "DROPWATCHER_RESET_COMPARISON"

-- red under: a Defaults that resets on the press (settings review 2026-12-30, D-4; options-ui-§13)
test("comparison defaults: it asks first, names what goes, and only Yes discards the weights", function()
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "comparison")
    assertTrue(NS.SchemaRuntime.Set("comparison.weights", WEIGHTS))
    ctx.panel.defaultsOnClick()
    assertEqual(popupsNamed(m, ASK), 1, "the question")
    assertTrue(next(NS.Setting("comparison.weights")) ~= nil, "nothing reset while it is open")
    local popup = m.StaticPopupDialogs[ASK]
    assertEqual(popup.text, "Reset the Comparison page to its defaults? Every spec's stat weights and unwanted types are discarded, with the scoring settings.")
    assertTrue(popup.OnCancel == nil and popup.whileDead and popup.hideOnEscape, "No and Escape do nothing")
    popup.OnAccept()
    assertTrue(next(NS.Setting("comparison.weights")) == nil, "Yes resets the page")
    -- The other pages hold nothing you typed for each spec: theirs still act at once.
    local before = #m.popupsShown
    open(NS, m, "window").panel.defaultsOnClick()
    assertEqual(#m.popupsShown, before)
end)

test("confirm combat: Comparison's Defaults opens no popup in combat, and its Yes resets nothing", function()
    local NS, _, m = T.enableAddon()
    local cfg = spyDebug(NS)
    local ctx = open(NS, m, "comparison")
    assertTrue(NS.SchemaRuntime.Set("comparison.weights", WEIGHTS))
    m.inCombat = true
    ctx.panel.defaultsOnClick()
    assertEqual(popupsNamed(m, ASK), 0, "no popup in combat")
    assertTrue(has(cfg, "reset the comparison page refused (in combat)"), "its Cfg line")
    m.inCombat = false
    ctx.panel.defaultsOnClick()
    assertEqual(popupsNamed(m, ASK), 1)
    m.inCombat = true
    -- red under: an OnAccept that leaves the refusal to the page reset
    m.StaticPopupDialogs[ASK].OnAccept()
    assertFalse(has(cfg, "defaults comparison refused (in combat)"), "the popup refuses before the reset is asked")
    assertTrue(next(NS.Setting("comparison.weights")) ~= nil, "a Yes in combat resets nothing")
    assertEqual(notices(m), 1, "one notice for the whole combat")
end)

-- ── Purge history… ──────────────────────────────────────────────────────────────────────────

test("confirm combat: Purge history… opens no popup in combat, and its Yes purges nothing", function()
    local NS, _, m = T.enableAddon()
    local cfg = spyDebug(NS)
    local H = NS.History
    H.Store().groups = { { key = "enc:1@1", label = "Boss A", kind = "encounter", at = 1, drops = {} } }
    local purge = button(retentionTab(NS, m), "Purge history…")
    assertTrue(purge ~= nil, "Drops › Retention draws Purge history…")
    m.inCombat = true
    purge:__fire("OnClick")
    assertEqual(popupsNamed(m, H.CLEAR_POPUP), 0, "no popup in combat")
    assertTrue(has(cfg, "purge history refused (in combat)"), "its Cfg line")
    m.inCombat = false
    purge:__fire("OnClick")
    assertEqual(popupsNamed(m, H.CLEAR_POPUP), 1, "out of combat it asks as before")
    m.inCombat = true
    m.StaticPopupDialogs[H.CLEAR_POPUP].OnAccept()
    assertEqual(#H.Store().groups, 1, "a Yes in combat purges nothing")
    assertEqual(notices(m), 1, "one notice for the whole combat")
    m.inCombat = false
    m.StaticPopupDialogs[H.CLEAR_POPUP].OnAccept()
    assertEqual(#H.Store().groups, 0, "out of combat the Yes purges")
end)

-- ── Keep history for ────────────────────────────────────────────────────────────────────────

test("confirm combat: a shorter window's Yes in combat deletes nothing and keeps the agreed window", function()
    local NS, _, m = T.enableAddon()
    local cfg = spyDebug(NS)
    local now = m.time()
    local function group(key, age)
        return { key = key, label = key, at = now - age * DAY,
            drops = { { itemLink = "x", outcome = "seen", at = now - age * DAY, seenBy = "Testchar-Testrealm" } } }
    end
    NS.History.Store().groups = { group("old", 100), group("new", 0) }
    local R = NS.HistoryRetention
    assertTrue(NS.SchemaRuntime.Set(R.PATH, 14))
    local shown = m.popupsShown[#m.popupsShown]
    assertEqual(shown[1], R.POPUP)
    m.inCombat = true
    m.StaticPopupDialogs[R.POPUP].OnAccept(nil, shown[4])
    assertEqual(#NS.History.Store().groups, 2, "nothing deleted")
    assertEqual(NS.addon.db.global.history.retentionDays, 90, "the agreed window kept")
    assertEqual(notices(m), 1)
    assertTrue(has(cfg, "prune history refused (in combat)"), "its Cfg line")
    m.inCombat = false
    m.StaticPopupDialogs[R.POPUP].OnAccept(nil, shown[4])
    assertEqual(#NS.History.Store().groups, 1, "out of combat the Yes prunes")
    assertEqual(NS.addon.db.global.history.retentionDays, 14)
end)
