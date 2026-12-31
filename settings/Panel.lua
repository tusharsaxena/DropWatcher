local addonName, NS = ...
-- settings/Panel.lua — the landing page and the General page.
--
-- The landing page is the library's BuildLandingPage (logo, TOC notes, the slash command list) and
-- draws no tab strip (options-ui-§5/§13). The General page renders through the tabbed renderer, its
-- first tab `Master controls`, composed from one declaration with the canonical rows in canonical
-- order (options-ui-§15): the window is positionable, so every frame row is present, plus the
-- Minimap button and Test mode rows. The General page's second tab, `Simulator`, is the simulator's
-- step delay (settings/SchemaRows.lua), and its last, `Keybindings`, is LibKa0s's key editor
-- (options-ui-§20); When to show moved to the Situations page in feedback-24, and that page into Drops ›
-- Situations in item 020 (settings/Pages.lua). WoW Forever's Role tab moved to Comparison › Scoring in
-- the settings rework of 2026-12-09, so the strip is the same on both clients.
-- The design spec's other pages (§12.2) are DW-41's.

local DW       = NS.addon
local Settings = DW.Settings
local Helpers  = Settings.Helpers
local C        = NS.C
local L        = NS.L

-- The landing page's logo: the larger render of the launcher logo, in the same folder.
local MAIN_LOGO_TEXTURE = ("Interface\\AddOns\\%s\\media\\logos\\%s.logo.tga"):format(addonName, addonName:lower())

-- The landing page body, through the library's builder (options-ui-§5): logo at the library's
-- 300x300 default, the TOC notes line, then the Slash Commands heading and one row per NS.COMMANDS
-- entry. The builder keeps one texture per frame and hides it in the group's OnRelease
-- (options-ui-§19).
function Helpers.BuildMainContent(ctx)
    Helpers.BuildLandingPage(ctx, {
        logo     = MAIN_LOGO_TEXTURE,
        notes    = function() return NS.Meta("Notes") or "" end,
        sections = { {
            heading = L["Slash Commands"],
            rows    = function()
                local Sl = NS.SlashCommands
                return Sl and Sl:LandingRows() or {}
            end,
        } },
    })
end

-- Reset all settings' press, from the Master controls button and General's header Defaults: refused
-- in combat through the library (options-ui-§2), and its popup carries RESET_FROM_PANEL so the Yes
-- refuses too (settings/Schema.lua).
local function showResetPopup()
    if Settings.RefusedInCombat("reset", "all settings") then return end
    Settings.EnsureResetPopup()
    StaticPopup_Show(Settings.RESET_POPUP, nil, nil, Settings.RESET_FROM_PANEL)
end

-- The host's own row after the canonical ones, through the composer's `extra` slot (options-ui-§16):
-- the load-time indexing notice (LN-AD-DropWatcher), where Ka0s Search Master and TradeCraft have
-- it. On by default (owner, 2026-12-23): one end line in chat, with the time and no start line, for
-- the indexing a load runs. A General › Chat tab of its own until the settings review of 2026-12-30
-- (D-1). Read at each announcement (modules/FeedRestore.lua's FR.AnnounceEnabled), so no reaction.
local ANNOUNCE_TIP = L["Prints one line in chat when the indexing Drop Watcher runs at load (after a /reload, rebuilding the Drops tab from History) is done, with the time it took. Work the Ka0s addons share, such as the ForeverDB load or the recipe index, is announced once, by one addon."]
local ANNOUNCE_ROW = {
    path = "announce.indexing", type = "bool", default = C.PROFILE.announce.indexing, startsLine = true,
    label = L["Announce load-time indexing in chat"], tooltip = ANNOUNCE_TIP, defaultAfter = ANNOUNCE_TIP,
    validate = Settings.Checks.isBool,
}

local MASTER_ROWS, MASTER_TAIL = Helpers.MasterControls{
    prefix           = "",
    page             = "general",
    addonName        = NS.BRAND,
    debugConsolePath = "state.debugConsole",
    minimapPath      = Settings.MINIMAP_PATH,
    testModePath     = "state.testMode",
    -- The Sim mode box beside Test mode (LibKa0s OptionsCompose minor 19): the launcher's own pair
    -- (core/DropWatcher.lua), so ticking it is `/dw sim` and unticking it stops the sim. The row is
    -- session-only at `state.sim` with these as its get / set; modules/Sim.lua's listener refreshes it.
    isSimMode        = NS.IsSimMode,
    toggleSim        = NS.ToggleSim,
    defaults         = {
        enabled = C.PROFILE.enabled, visibility = C.PROFILE.visibility, scale = C.PROFILE.scale,
        alpha = C.PROFILE.alpha, locked = C.PROFILE.locked, debugConsole = false,
        -- No `testMode`: the composed Test mode row declares `default = false` itself from LibKa0s
        -- v1.130.0 (OptionsComposeMaster minor 2, G-11), so Reset all settings ends test mode
        -- (options-ui-§15; TS-5 of docs/test-sim/2026-12-09/ passed it here until then).
    },
    onResetPosition  = function() if NS.Window then NS.Window.ResetPosition() end end,
    onResetAll       = showResetPopup,
    extra            = { ANNOUNCE_ROW },
}

-- Each composed row reacts the way every other surface's write to the same path does.
for _, row in ipairs(MASTER_ROWS) do
    row.onChange = Settings.REACTIONS[row.path]
end
Settings.StampClosureRows(MASTER_ROWS)
NS.SchemaRuntime.AddRows(MASTER_ROWS, 1)

-- General › Window (LibKa0s#98, options-ui v2.133.0): the library's three fade rows and its Tool window
-- scale (LibKa0s#167) over the profile's `general` table, which core/WidgetsSetup.lua registers as this
-- addon's fade config: read at every fade, and the scale row's own onChange, the library's, resizes the
-- open windows, so no row needs a reaction. The tab sits after Master controls and Simulator, the schema-drawn
-- tabs, and before Skin and Keybindings: the rows go in right after the last Simulator row. The stub's
-- FadeRows answers no rows: no tab.
--
-- The scale row's tooltip names what TOOL_SCALE lists (LibKa0s#179): the library windows this addon opens
-- and no others, so an export window or an icon browser added here one day joins the list. masterScale
-- because Master controls hold a Master scale row.
local TOOL_SCALE = {
    windows = { "debugConsole", "copy", "simulator", "performance", "skinPicker" },
    masterScale = true,
}
local function windowRowsAt()
    local at
    for i, row in ipairs(Settings.Schema) do
        if row.page == "general" and row.group == L["Simulator"] then at = i + 1 end
    end
    return at
end
local WINDOW_ROWS = Helpers.FadeRows{ base = "general", toolScale = TOOL_SCALE } or {}
Settings.StampClosureRows(WINDOW_ROWS)
NS.SchemaRuntime.AddRows(WINDOW_ROWS, windowRowsAt())

-- Master controls closes with the composer's reset pair.
local AFTER_GROUP = {}
if Helpers.MASTER_GROUP then AFTER_GROUP[Helpers.MASTER_GROUP] = MASTER_TAIL end

-- The Skin tab (skinning-§3): the library's own entry, O.AppearanceTab, over the owner
-- core/SkinSetup.lua registered: the skin source, the skins, the Font and texture overrides, the
-- Scope, "Copy to every Ka0s addon..." and the note. `get` and `set` are that file's read and
-- write seams, so a pick lands through NS.SchemaRuntime.Set like every other setting; the tab
-- calls Skin:SetChoice first, so the live repaint is the library's and the rows' onChange finds
-- nothing left to apply. Its key, "Appearance", is the group of settings/SchemaRows.lua's skin.*
-- rows (all skipRender), so the entry takes that group's place in the strip, after Simulator and
-- before Keybindings. The stub's AppearanceTab answers nil: no tab.
local function appearanceTab()
    return Helpers.AppearanceTab({
        owner = NS.Skin and NS.Skin.owner, get = NS.SkinChoice, set = NS.WriteSkinChoice,
    })
end

-- The General page's render, a tab click's included (`rerender`). Its last tab is Keybindings
-- (options-ui-§20): the library's host tab over NS.BINDINGS (core/LauncherSetup.lua), with no
-- `before`, so it follows every schema tab. The stub's KeybindingsTab answers nil: no tab.
local function renderGeneral(c)
    Helpers.ClearScroll(c)
    local tabs = {}
    local function addTab(tab) if tab then tabs[#tabs + 1] = tab end end
    addTab(appearanceTab())
    addTab(Helpers.KeybindingsTab({ bindings = NS.BINDINGS }))
    Helpers.RenderTabbedSchema(c, "general", AFTER_GROUP, nil, {
        rerender = renderGeneral,
        tabs     = tabs,
    })
end

-- The General page's header Defaults is the global reset (showResetPopup), so its tooltip is the
-- very text Reset all settings carries (options-ui-§12, U-04), read from the library, then its
-- "Key bindings are not changed." (options-ui-§20): keys are the game's, not a setting, so no reset
-- reaches them. No host wording around it (item 020, DRO-L-new4).
local function generalDefaultsTooltip()
    return Helpers.ResetAllTooltip(Helpers.KEYBINDS_UNCHANGED)
end

local function buildGeneralPage(parentCategory)
    local ctx = Helpers.CreatePanel(addonName .. "GeneralPanel", L["General"], {
        pageKey         = "general",
        defaultsButton  = true,
        defaultsTooltip = generalDefaultsTooltip(),
    })
    ctx.panel.defaultsOnClick = showResetPopup
    Helpers.SetRenderer(ctx, renderGeneral)
    return _G.Settings.RegisterCanvasLayoutSubcategory(parentCategory, ctx.panel, L["General"])
end

Helpers.RegisterOptionsPage("general", L["General"], buildGeneralPage)

--- Register the settings category. Idempotent; called from OnEnable and from `/dw config`.
function Settings.Register()
    if DW._settingsRegistered or not _G.Settings
       or not _G.Settings.RegisterCanvasLayoutCategory
       or not _G.Settings.RegisterCanvasLayoutSubcategory then
        return
    end
    Helpers.CreateOptionsPanel()
    DW._settingsRegistered = true
end
