local addonName, NS = ...
-- settings/Pages.lua — the Drops, Comparison, Messages, Window and Alerts pages (design spec §12.2;
-- regrouped by feedback-24, which added Situations and Alerts and folded Trade's rows into them and
-- Window's; item 020 folded the Situations page into Drops as its first tab).
--
-- Each page is one canvas subcategory drawn by the library's tabbed renderer from the rows whose
-- `page` is its key (settings/SchemaRows.lua), one tab per `group` in declaration order
-- (options-ui-§13). Where a tab has rows the flow engine cannot draw, a host tab keyed by that group
-- takes its place in the strip (settings/PageEditors.lua); Drops › Situations closes with its
-- per-situation table and Drops › Quality with its "in force now" readout through `afterGroup`
-- hooks, Drops › Retention's History subsection closes with its storage readout and Purge history…
-- through an `afterSubgroup` hook (options-ui-§21; feedback-15 spec §3), and Window › Columns opens with a note through the page's `chrome`. Each
-- page's Defaults button resets that page's rows only (options-ui-§13), so Drops' Defaults resets the
-- situations table too, though not Drops › Item lists, whose two lists it keeps (plan #13, Q9). Registered here, in the order the settings list shows them: General
-- (settings/Panel.lua) before, Profiles (settings/Profiles.lua) after. The Drops page's key stays
-- `feed`: a page key is no stored path, but it names the page's section in `/dw list`, which since
-- item 020 holds the situation rows as well.

local DW       = NS.addon
local Settings = DW.Settings
local Helpers  = Settings.Helpers
local L        = NS.L
local PE       = Settings.PageEditors
local LE       = Settings.ListEditors

--- The pages after General, in list order: key, title, the Defaults tooltip, and the render's
--- host tabs, afterGroup hooks, pairWith partners, afterSubgroup hooks, `chrome` (drawn under the strip, before the
--- tab's rows), `beforeClear` (run before each render's ClearScroll) and `beforeRender` (run first
--- in each render, a tab click's included) and `confirm` (its Defaults asks through this popup first).
-- The Comparison section's spec (LibKa0s-Verdict-1.0's Settings): this addon's paths, words, class
-- list and reads, its schema seam for every write and its printer for the import's line.
local VS = NS.Verdict.Settings
-- Its `client` is the class list in force (NS.ClassData.ClientKey), read at each draw.
local COMPARISON = setmetatable({
    root = "comparison", L = L, reads = NS.Compat,
    get = function(path) return NS.Setting(path) end,
    set = function(path, value) return NS.SchemaRuntime.Set(path, value) end,
    print = function(line) NS.Print(line) end,
}, { __index = function(_, k) if k == "client" then return NS.ClassData.ClientKey() end end })

local PAGES = {
    { key = "feed", title = L["Drops"],
      tip = L["Restore every Drops setting on this profile to its default: situations, quality, item kinds and item level, how long drops are kept, and rolls. The item lists are kept."],
      -- Item lists' two map rows (feed.whitelist, feed.blacklist) are drawn by this host tab, and the
      -- page's Defaults keeps them (settings/Schema.lua's resetExempt; plan #13, Q9).
      tabs = { { key = LE.TAB, render = function(ctx) LE.ItemListsTab(ctx) end } },
      afterGroup = {
          [L["Situations"]] = function(ctx) PE.SituationTable(ctx) end,
          [L["Quality"]]    = function(ctx) PE.QualityReadout(ctx) end,
      },
      afterSubgroup = { [L["History"]] = function(ctx, group) PE.HistoryTail(ctx, group) end },
      -- The table is parked first, before ClearScroll hands the placeholder it sits on back to
      -- AceGUI's pool. The placeholder's own OnRelease is the canonical undo (settings/PageEditors.lua);
      -- this park is belt-and-braces, and a click to another of the page's tabs runs it too.
      beforeClear = function(ctx) PE.ParkSituationTable(ctx) end },
    -- Its Defaults asks first: the weights and the unwanted types are the player's own work
    -- (options-ui-§13; settings review 2026-12-30, D-4).
    -- WoW Forever's Role row sits on Scoring (settings/SchemaRows.lua), and the page's Defaults keeps
    -- it (settings/Schema.lua's resetExempt), so the tooltip says so there (options-ui-§14). Each
    -- render, a tab click's included, rewrites the row's "Automatic now picks …" sentence first.
    { key = "comparison", title = L["Comparison"], confirm = "DROPWATCHER_RESET_COMPARISON",
      confirmText = L["Reset the Comparison page to its defaults? Every spec's stat weights and unwanted types are discarded, with the scoring settings."],
      tip = NS.Compat.ClientKey() == "forever"
          and L["Restore every Comparison setting on this profile to its default: every spec's stat weights and unwanted types, and the scoring. Your role is kept."]
          or L["Restore every Comparison setting on this profile to its default: every spec's stat weights and unwanted types, and the scoring."],
      beforeRender = function() if Settings.RefreshRoleTooltip then Settings.RefreshRoleTooltip() end end,
      -- The Weights and Unwanted types editors are the verdict engine's (LibKa0s-Verdict-1.0's
      -- Settings.Tabs), drawn on this addon's Options instance and written through the schema seam.
      tabs = VS and VS.Tabs(Helpers, COMPARISON) or nil },
    { key = "messages", title = L["Messages"],
      tip = L["Restore every Messages setting on this profile to its default: your templates, sending and auto-ask."],
      tabs = { { key = L["Templates"], render = function(ctx, rows) PE.TemplatesTab(ctx, rows) end } } },
    { key = "window", title = L["Window"],
      tip = L["Restore every Window setting on this profile to its default: layout, columns, starting view and icons."],
      chrome = function(ctx) PE.ColumnsNote(ctx) end,
      -- Layout › Cards' live preview (DW-9), parked before each ClearScroll as the situations table is.
      afterSubgroup = { [L["Cards"]] = function(ctx, group) PE.CardPreview(ctx, group) end },
      beforeClear = function(ctx) PE.ParkCardPreview(ctx) end },
    { key = "alerts", title = L["Alerts"],
      tip = L["Restore every Alerts setting on this profile to its default: the toast and the upgrade glow."] },
}

--- A page's Defaults behind a question (`confirm`): the popup sits above the page's combat cover, so
--- the press and the Yes each refuse in combat, as Reset all settings does (options-ui-§2).
local function askFirst(page, reset)
    local function refused() return Settings.RefusedInCombat("reset", "the " .. page.key .. " page") end
    return function()
        if refused() then return end
        if not StaticPopupDialogs[page.confirm] then
            StaticPopupDialogs[page.confirm] = {
                text = page.confirmText, button1 = YES or "Yes", button2 = NO or "No",
                timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
                OnAccept = function() if not refused() then reset() end end,
            }
        end
        StaticPopup_Show(page.confirm)
    end
end

local function builder(page)
    return function(parentCategory)
        local ctx = Helpers.CreatePanel(addonName .. page.key .. "Panel", page.title, {
            pageKey = page.key, defaultsButton = true, defaultsTooltip = page.tip,
        })
        local function reset() Helpers.RestoreDefaults(page.key, ctx) end
        ctx.panel.defaultsOnClick = page.confirm and askFirst(page, reset) or reset
        local opts = { tabs = page.tabs, chrome = page.chrome, afterSubgroup = page.afterSubgroup }
        local function render(c)
            if page.beforeRender then page.beforeRender(c) end
            if page.beforeClear then page.beforeClear(c) end
            Helpers.ClearScroll(c)
            Helpers.RenderTabbedSchema(c, page.key, page.afterGroup, page.pairWith, opts)
        end
        -- A tab click renders the same way, its park and its refresh included (`rerender`).
        if page.beforeClear or page.beforeRender then opts.rerender = render end
        Helpers.SetRenderer(ctx, render)
        return _G.Settings.RegisterCanvasLayoutSubcategory(parentCategory, ctx.panel, page.title)
    end
end

for _, page in ipairs(PAGES) do
    Helpers.RegisterOptionsPage(page.key, page.title, builder(page))
end
