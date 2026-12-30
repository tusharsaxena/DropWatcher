local addonName, NS = ...
-- settings/OptionsSetup.lua — the panel descriptor; Settings.Helpers IS the LibKa0s-Options instance.
--
-- The canvas shell, widget makers, flow engine, tab strip, header, Defaults button and scrollbar
-- patch are the library's (options-ui-§1). This file says where values live (the schema seam) and
-- what the landing page shows. The library-absent branch is LOAD-COMPLETING: every member a
-- settings file touches at load answers, the composers are hollow ({}), and opening the panel says
-- once that it is unavailable.
local DW = NS.addon
local Settings  = DW.Settings
local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)
if not lib then
    local missing = NS.L["%s, so the settings panel is unavailable."]:format(NS.LIBKA0S_MISSING)
    local function announcer()
        local said = false
        return function()
            if said then return end
            said = true
            if NS.Print then NS.Print(missing) end
        end
    end
    local sayAtLoad, sayOnConfig = announcer(), announcer()
    local H = Settings.Helpers
    H.CreatePanel          = function() return { refreshers = {} } end
    H.EnsureDefaultsButton = function() end
    H.EnsureScroll         = function() return nil end
    H.ClearScroll          = function() end
    H.AddSpacer            = function() end
    H.Section              = function() end
    H.TextRow              = function() end
    H.AttachTooltip        = function() end
    H.InlineButtonPair     = function() end
    H.RenderField          = function() end
    H.SessionCheckbox      = function() end
    H.RenderRows           = function() end
    H.RenderSchema         = function() end
    H.RenderGrid           = function() end
    H.RenderTabbedSchema   = function() end
    H.ViewSwitch           = function(ctx, fn) if type(fn) == "function" then return fn(ctx) end end   -- LibKa0s v1.137.0, OptionsTabbed minor 4
    H.ForgetTabs           = function() end                                                         -- LibKa0s v1.137.0, OptionsTabbed minor 4
    H.KeepProbe            = function() end                                                         -- LibKa0s v1.138.0, OptionsTabbed minor 5
    H.KeepOwn              = function() return false end                                            -- LibKa0s v1.139.0, OptionsTabbed minor 6
    H.KeepDefer            = function()                                                             -- LibKa0s v1.139.0, OptionsTabbed minor 6
        return function(fn) if type(fn) == "function" then fn() end return true end, function() end, false
    end
    H.TabStrip             = function() end
    H.PageBanner           = function() end
    H.PageHeader           = function() end
    H.SubTabStrip          = function() end
    H.SetChromeHeight      = function() end
    H.__bannerBand         = function() end
    H.__tabBand            = function() end
    H.__tabPlacement       = function() end
    H.__layoutTabs         = function() end
    H.__scrollTopInset     = function() end
    H.__releaseSubTabs     = function() end
    H.__tabArtHeight       = function() return 0 end
    H.__resetTabArtHeight  = function() end
    H.ColorPair            = function() return {} end
    H.FontGroup            = function() return {} end
    H.BorderGroup          = function() return {} end
    H.BarGroup             = function() return {} end
    H.PositionBlock        = function() return {}, function() end end
    H.LabelFont            = function() end   -- LibKa0s v1.85.0, OptionsWidgets minor 43
    H.MasterControls       = function() return {}, function() end end
    H.ChoiceGrid           = function() end
    H.IdInput              = function() end
    H.IdList               = function() end
    H.ResolveId            = function() return nil end
    H.UnnamedCandidates    = function() return nil end
    H.ID_NAME_HINT         = {}
    H.SelectTab            = function() end
    H.NavRail              = function() end
    H.SideTabs             = function() return nil end   -- LibKa0s v1.100.0, OptionsNav minor 7
    H.Drawer               = function() end
    H.SetRenderer          = function() end
    H.RegisterOptionsPage  = function() end
    H.RefreshAllPanels     = function() end
    H.RefreshPanel         = function() end
    H.RefreshScalars       = function() end
    H.RestoreAllDefaults   = H.RestoreAllDefaults or function() end
    H.LSMValues            = function() return function() return {} end end
    H.StrataTooltip        = function() return "" end
    H.ResetAllTooltip      = function() return "" end
    H.KeybindingsTab       = function() return nil end
    H.KeybindRows          = function() return nil end
    H.KEYBINDS_UNCHANGED   = ""
    -- The Skin tab (OptionsAppearance, LibKa0s v1.78.0) and the first-run skin picker
    -- (OptionsSkinPicker, v1.79.0): no tab, no rows and no picker without the library, as
    -- KeybindingsTab answers; HideSkinPicker has nothing to take down.
    H.AppearanceTab        = function() return nil end
    H.AppearanceRows       = function() return nil end
    H.SkinPicker           = function() return nil end
    H.HideSkinPicker       = function() end
    -- The General › Window tab's fade rows (LibKa0s v1.134.0, OptionsAppearance minor 9, O.FadeRows)
    -- and its Tool window scale: without the library there is no fader and no tool window, so no rows
    -- and no tab.
    H.FadeRows             = function() return {} end
    -- The reserved `/dw skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker minor 3, O.SkinVerb):
    -- without the library there is no picker, so it answers nil, "absent" and NS.RunSkinVerb prints
    -- the library-absent line.
    H.SkinVerb             = function() return nil, "absent" end
    H.SkinNotice = function() return nil, "unavailable" end
    H.PatchAlwaysShowScrollbar = function() end
    -- The icon chooser row and its lease (LibKa0s v1.123.0, OptionsIconChooser minor 1, attached by
    -- Options minor 39): no row, no lease and nothing to stand down without the library.
    H.IconChooser          = function() end
    H.IconChooserLease     = function() return nil end
    H.IconChooserStandDown = function() end
    H.IconChooserStandUp   = function() end
    H.IconChooserIsStoodDown = function() return false end
    -- The combat refusal a settings-page confirmation asks (LibKa0s v1.130.0, Options minor 41,
    -- options-ui-§2): without the library there is no page and no lock, so nothing is refused.
    H.RefuseInCombat       = function() return false end
    -- The save box (LibKa0s v1.151.0, OptionsSaveBox minor 1, options-ui-§36): without the library no
    -- page draws a text box, so none is made, none has a state and no unsaved text is kept.
    H.SaveBox              = function() return nil end
    H.SaveBoxState         = function() return nil end
    H.DropSaveDrafts       = function() end
    H.__pages              = function() return {} end
    H.__panels             = function() return {} end
    H.__panelFor           = function() return nil end
    H.CreateOptionsPanel   = function() sayAtLoad() end
    H.OpenOptionsPanel     = function() sayOnConfig() end
    return
end
local host = Settings.Helpers
local O = lib:New({
    parentTitle = NS.BRAND,
    mainPanelName = addonName .. "ParentPanel",
    addonName = addonName,
    print = function(line) NS.Print(line) end,
    debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,
    get          = NS.SchemaRuntime.Get,
    set          = NS.SchemaRuntime.Set,
    applyDefault = NS.SchemaRuntime.ApplyDefault,
    -- A page's rows are those whose `page` is its key; `group` is the tab within it (options-ui-§13).
    -- The whole schema here would hand every page every tab, and a page's Defaults button every row.
    rowsForPage = function(pageKey) return Settings.RowsForPage(pageKey) end,
    allRows     = function() return Settings.Schema end,
    validate = function() host.ValidateSchema() end,
    buildMain = function(ctx) Settings.Helpers.BuildMainContent(ctx) end,
    bulkBegin = NS.SchemaRuntime.BulkBegin,
    bulkEnd   = NS.SchemaRuntime.BulkEnd,
    getLSM        = function() return LibStub("LibSharedMedia-3.0", true) end,
    scheduleTimer = function(fn, delay) return DW:ScheduleTimer(fn, delay) end,
    resetProfile = function() DW.db:ResetProfile() end,
    profilesPage = true,
    skipRestoreAll = Settings.VetoedFromResetAll,
})
for k, v in pairs(host) do
    O[k] = v
end
Settings.Helpers = O
function O.RefreshAll() O.RefreshScalars() end
