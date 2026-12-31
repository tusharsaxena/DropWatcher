-- tests/test_role_override.lua — Comparison › Scoring › Role, WoW Forever's role override (Forever
-- port design §11.4): the `char.role` row, saved per character in `db.char.role` through
-- Role.SetOverride, on Forever alone (clients-§4); Automatic is Role.Resolve's ladder, and the row's
-- tooltip names what Automatic answers now and where from. The role decides the Druid's Feral scale
-- (Pawn 2 or 3), so a Feral tank whose group role reads NONE can pick Tank. General › Role until the
-- settings rework of 2026-12-09, which put it on the Comparison page's Scoring tab, last, beside the
-- scale it picks between, and kept it out of that page's Defaults. Each case runs on both profiles
-- (`KA0S_KIT_CLIENT=forever lua tests/run.lua`) and picks its expectation by ClientKey() (clients-§6).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local FOREVER = (os.getenv("KA0S_KIT_CLIENT") or "retail") == "forever"

local function boot()
    local NS, _, m = T.enableAddon()
    NS.addon.db.char = NS.addon.db.char or {}   -- AceDB's per-character table (the kit's fake seeds none)
    m.UnitGroupRolesAssigned = function() return "NONE" end
    return NS, m
end

test("role override: the Role row is Comparison › Scoring's on WoW Forever alone", function()
    local NS = boot()
    local row = NS.SchemaRuntime.FindRow("char.role")
    if not FOREVER then
        -- Retail never reads the role (design §11.4): the row is not in the schema at all.
        assertNil(row, "no Role row on Retail")
        return
    end
    -- red under: no Role row (whole-run review: SetRoleOverride had no caller)
    assertTrue(row ~= nil, "the Role row exists on Forever")
    -- red under: General › Role, a one-line tab a page away from the Feral scale (settings rework
    -- 2026-12-09, D1)
    assertEqual(row.page, "comparison"); assertEqual(row.group, "Scoring"); assertEqual(row.label, "Role")
    local values = {}
    for i, e in ipairs(row.values) do values[i] = e.value .. "=" .. e.text end
    assertEqual(table.concat(values, ","), "auto=Automatic,tank=Tank,healer=Healer,damage=Damage")
    assertEqual(NS.addon.Settings.Helpers.ValidateSchema(), 0)
    -- Not a profile path: nothing at `char` in the profile defaults.
    assertNil(NS.addon.Settings.BuildDefaults().profile.char, "no profile default for a per-character row")
end)

test("role override: a pick lands in db.char.role through SetOverride, and Automatic clears it", function()
    if not FOREVER then return end
    local NS, m = boot()
    local Compat = NS.Compat
    assertEqual(NS.SchemaRuntime.Get("char.role"), "auto", "Automatic while no override is set")
    -- The Feral tank of the finding: no group role, so the ladder falls to the talents.
    assertTrue(NS.SchemaRuntime.Set("char.role", "tank"))
    assertEqual(NS.addon.db.char.role.override, "TANK", "saved per character")
    local role, source = Compat.PlayerRole()
    assertEqual(role, "TANK"); assertEqual(source, "override")
    assertEqual(NS.SchemaRuntime.Get("char.role"), "tank")
    assertTrue(NS.SchemaRuntime.Set("char.role", "damage"))
    assertEqual(NS.addon.db.char.role.override, "DAMAGER")
    assertTrue(not NS.SchemaRuntime.Set("char.role", "pilot"), "not one of the four")
    assertEqual(NS.addon.db.char.role.override, "DAMAGER", "a refused value stores nothing")
    assertTrue(NS.SchemaRuntime.Set("char.role", "auto"))
    assertNil(NS.addon.db.char.role.override, "Automatic is no override")
    m.UnitGroupRolesAssigned = function() return "HEALER" end
    assertEqual((Compat.PlayerRole()), "HEALER", "Automatic follows the ladder again")
end)

test("role override: the CLI reaches the row, and Reset all leaves a per-character pick", function()
    if not FOREVER then return end
    local NS = boot()
    NS.addon:OnSlashCommand("set char.role healer")
    assertEqual(NS.addon.db.char.role.override, "HEALER", "/dw set char.role healer")
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(NS.addon.db.char.role.override, "HEALER", "a profile reset cannot reach db.char")
    NS.addon:OnSlashCommand("reset char.role")
    assertNil(NS.addon.db.char.role.override, "/dw reset char.role is Automatic")
end)

test("role override: the tooltip names what Automatic answers now, and its source", function()
    if not FOREVER then return end
    local NS, m = boot()
    m.UnitGroupRolesAssigned = function() return "HEALER" end
    NS.SchemaRuntime.Set("char.role", "tank")
    NS.addon.Settings.RefreshRoleTooltip()
    local tip = NS.SchemaRuntime.FindRow("char.role").tooltip
    -- The override does not hide what Automatic would pick.
    assertTrue(tip:find("Automatic now picks Healer: the role your group gave you.", 1, true) ~= nil, tip)
    assertEqual(NS.addon.db.char.role.override, "TANK", "reading Automatic leaves the override set")
    m.UnitGroupRolesAssigned = function() return "NONE" end
    NS.addon.Settings.RefreshRoleTooltip()
    tip = NS.SchemaRuntime.FindRow("char.role").tooltip
    -- The kit's character has no talent role to give, so the ladder has nothing left to answer.
    assertTrue(tip:find("Automatic has no answer yet.", 1, true) ~= nil, tip)
    assertTrue(tip:find("picks Healer", 1, true) == nil, "no group role now: " .. tip)
end)

-- ── where the row is drawn (settings rework 2026-12-09, amendment 5) ─────────────────────────

local function gui(m) return m.__libs["AceGUI-3.0"] end

-- Show a settings page; answer its ctx and the widgets its first render drew.
local function openPage(NS, m, key)
    local ctx = NS.addon.Settings.Helpers.__panelFor(key)
    assertTrue(ctx ~= nil, "page " .. key .. " was built")
    local before = #gui(m).__created
    ctx.panel:Show()
    ctx.panel:__fire("OnShow")
    local out, list = {}, gui(m).__created
    for i = before + 1, #list do out[#out + 1] = list[i] end
    return ctx, out
end

-- The strip's tabs in order, read as the active tab each button selects, then back to the first.
local function stripOf(ctx)
    local out, buttons = { ctx.activeTab }, ctx.__tabLayout.buttons
    for i = 2, #buttons do
        buttons[i]:__fire("OnClick")
        out[i] = ctx.activeTab
    end
    buttons[1]:__fire("OnClick")
    return table.concat(out, "|")
end

local function indexOf(list, wtype, label)
    for i, w in ipairs(list) do
        if w.type == wtype and (w.labelText == label or w.text == label) then return i end
    end
end

test("role override: General's strip is the same on both clients, and Comparison's is Scoring, Weights, Unwanted types", function()
    local NS, m = boot()
    -- red under: the Role tab still on General (WoW Forever), a one-line tab that is not the page's first
    assertEqual(stripOf((openPage(NS, m, "general"))), "Master controls|Simulator|Window|Appearance|Keybindings")
    -- red under: the Role row with a group of its own, which opens a fourth tab rather than joining Scoring
    local ctx, drawn = openPage(NS, m, "comparison")
    assertEqual(stripOf(ctx), "Scoring|Weights|Unwanted types")
    local role = indexOf(drawn, "Dropdown", "Role")
    if not FOREVER then
        assertNil(role, "no Role row on Retail")
        return
    end
    -- Declared after the library's four rows (settings/SchemaRows.lua), so it is drawn last on Scoring.
    assertTrue(role ~= nil, "Scoring draws the Role row")
    for _, label in ipairs({ "Score with", "Sidegrade band", "Compare against items in my bags", "Protect heirlooms" }) do
        local i = indexOf(drawn, "Dropdown", label) or indexOf(drawn, "Slider", label) or indexOf(drawn, "CheckBox", label)
        assertTrue(i ~= nil and i < role, label .. " is drawn before Role")
    end
    local scoring = {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage("comparison")) do
        if row.group == "Scoring" then scoring[#scoring + 1] = row.path end
    end
    assertEqual(scoring[#scoring], "char.role", "the last row on Scoring")
end)

test("role override: Comparison's Defaults keeps the role and says so; /dw reset char.role still resets it", function()
    local NS, m = boot()
    local ctx = openPage(NS, m, "comparison")
    local kept = ctx.panel.defaultsTooltip:find("Your role is kept.", 1, true) ~= nil
    -- The sentence is WoW Forever's alone, where the row is drawn (options-ui-§14).
    assertEqual(kept, FOREVER, "the Defaults tooltip names the row it keeps")
    if not FOREVER then return end
    assertTrue(NS.SchemaRuntime.Set("char.role", "tank"))
    assertTrue(NS.SchemaRuntime.Set("comparison.sidegradeBand", 7))
    ctx.panel.defaultsOnClick()
    m.StaticPopupDialogs.DROPWATCHER_RESET_COMPARISON.OnAccept()   -- it asks first (D-4)
    -- red under: char.role missing from resetExempt, so the page's Defaults clears a per-character pick
    assertEqual(NS.addon.db.char.role.override, "TANK", "the page's Defaults leaves the role alone")
    assertTrue(NS.Setting("comparison.sidegradeBand") ~= 7, "and still resets the page's own rows")
    NS.addon:OnSlashCommand("reset char.role")
    assertNil(NS.addon.db.char.role.override, "a named reset still reaches it")
end)

test("role override: the Comparison page rewrites the Automatic sentence on each render, a tab click's included", function()
    if not FOREVER then return end
    local NS, m = boot()
    m.UnitGroupRolesAssigned = function() return "HEALER" end
    local ctx = openPage(NS, m, "comparison")
    local tip = NS.SchemaRuntime.FindRow("char.role").tooltip
    -- red under: the refresh left in the General page's render, which no longer draws the row
    assertTrue(tip:find("Automatic now picks Healer", 1, true) ~= nil, tip)
    m.UnitGroupRolesAssigned = function() return "NONE" end
    ctx.__tabLayout.buttons[2]:__fire("OnClick")
    ctx.__tabLayout.buttons[1]:__fire("OnClick")
    tip = NS.SchemaRuntime.FindRow("char.role").tooltip
    assertTrue(tip:find("Automatic has no answer yet.", 1, true) ~= nil, "a tab click refreshes it: " .. tip)
end)
