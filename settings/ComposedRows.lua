local _, NS = ...
-- settings/ComposedRows.lua — the composed blocks of the pages after General (options-ui-§16).
--
-- A block LibKa0s-Options composes is declared once and emitted as ordinary schema rows (the order,
-- the labels, the ranges and the class-color companion the library's), so it is written here, after
-- settings/OptionsSetup.lua has made the Options instance, and not in settings/SchemaRows.lua, which
-- loads before it. General's Master controls are settings/Panel.lua's for the same reason.
--
-- WINDOW › ICONS' BORDER (feedback-21 G11): Helpers.BorderGroup with its Show border toggle, under
-- `icons.` (`borderShow`, `borderStyle`, `borderSize`, `borderColor`, `useClassColorBorder`), as
-- ConsumableMaster's settings/MacroBar.lua builds its button border, then the composer's skin
-- companion `icons.borderStyleFromSkin` (DW-03: `fromSkin = "icon"`, the skin's icon border style
-- and thickness, on by default), then the block's two extras
-- after the mandated four, never among them: `icons.borderColorFromSkin` (FS-DW-FLIP, the skin's
-- `icon.outline` in a window and `icon.border` on the toast, R5-ICON, in place of the swatch, on by
-- default) and `icons.borderQuality`, the item's quality
-- color in place of the swatch (AuraMaster's dispel-colored border is the precedent). PLAYER-SCOPED: the
-- icons are the player's own view of the loot, whoever looted it. Appended after SchemaRows' rows,
-- so the block follows that file's Zoom row on the tab. Each row takes SchemaRows' checks
-- (Settings.Checks; the composer emits none) and the one reaction, modules/IconStyle.lua's Refresh.
-- Style, thickness and the quality toggle are dimmed while Show border is off; the color pair never
-- is (options-ui-§17, anti-pattern #74: the swatch's alpha is read under either mode).
--
-- THE WORDS go through the composers' own `tooltips = { <leaf> = ... }` seam and nowhere else
-- (options-ui-§16, anti-pattern #106; the settings rework of 2026-12-09, S1): a tooltip patched onto
-- a returned row would drop the swatch's class-color sentence the composer appends (options-ui-§17),
-- and the labels are the composer's canonical ones. Only non-word fields (validate, disabledIf, min,
-- max, zeroText, onChange) are set on the returned rows.
--
-- Without the library the composer is hollow and the block has no rows: modules/IconStyle.lua then
-- reads defaults/Profile.lua's values (feedback-21 H6: a Solid black border, 2 pixels, no class or
-- quality color), which no row can change.
--
-- WINDOW › LAYOUT › TABLES' FONT (DW-01 of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK,
-- the lead's ruling on D-07: every font setting carries size, color with a class-color option, flags
-- with From skin, and shadow). Helpers.FontGroup with `fromSkin` and `flagsFromSkin`, under `window.`,
-- after SchemaRows' Row height: Font (`tableFont`) | Font size (`fontSize`, its path, range and
-- `0 (Default)` unchanged), Font color (`tableFontColor`) | Use class color (`tableFontClassColor`),
-- Font flags (`tableFontFlags`, From skin by default) | Font shadow (`tableFontShadow`), then Use the
-- skin's font (`tableFontFromSkin`, on by default), Use the skin's color (`tableFontColorFromSkin`, the
-- swatch's companion the composer emits unasked from LibKa0s v1.108.0, OptionsCompose minor 20, on by
-- default: skinning-§9, the owner's R-2) and Use the skin's shadow (`tableFontShadowFromSkin`, on by
-- default, FS-DW-FLIP; the composer's own shadow companion, so it is emitted once, from `extra`, and
-- the composer disables Font shadow while it is on). modules/WindowRows.lua draws them on both tabs
-- and in both layouts; the color is plain text's (a verdict, a quality or a class keeps its own) and
-- the skin's while its companion is on. PLAYER-SCOPED like the icons. Without the library
-- there is no row and WindowRows reads defaults/Profile.lua's values: today's look. Font size also
-- repaints the Rolls panel, whose width scales with it (modules/RollsPanel.lua, RX-28).

local DW       = NS.addon
local Settings = DW.Settings
local Helpers  = Settings.Helpers
local L        = NS.L
local I        = NS.C.PROFILE.icons
local W        = NS.C.PROFILE.window
local K        = NS.Constants.WINDOW
local Check    = Settings.Checks

local function borderOff() return NS.Setting("icons.borderShow") ~= true end
-- The style and thickness rows are dimmed while Show border is off, and while the skin companion
-- (`fromSkin = "icon"`, DW-03) draws them from the skin's icon border family: the composer marks both
-- rows governed by the companion, and the CHECKS below keep the two reasons in one predicate.
local function styleOff()
    return borderOff() or NS.Setting("icons.borderStyleFromSkin") == true
end

-- The composer stamps its own rows for the default sentence and leaves an `extra` row to its host
-- (options-ui-§32), so each extra is stamped with its words, as settings/SchemaRows.lua's rows are,
-- and its `needs`, the dependent tail (options-ui-§21), follows them.
local function sayDefaults(rows)
    for _, row in ipairs(rows) do
        row.defaultAfter = row.defaultAfter or row.tooltip
        if row.needs then row.tooltip = row.tooltip .. " " .. row.needs end
    end
end

local BORDER = Helpers.BorderGroup{
    page = "window", group = L["Icons"], subgroup = L["Border"],
    show = true, prefix = "icons.",
    -- THE SKIN COMPANION (skinning-§6, LibKa0s-Options compose minor 13): `icons.borderStyleFromSkin`
    -- follows `icon.borderStyle` and `icon.borderSize` (Solid 1px in every skin since LibKa0s v1.85.0's R3-FIX). Its
    -- default is defaults/Profile.lua's TRUE (X3); the color has its own companion in `extra`.
    fromSkin = "icon",
    defaults = {
        borderShow          = I.borderShow,
        borderStyle         = I.borderStyle,
        borderSize          = I.borderSize,
        borderColor         = I.borderColor,
        useClassColorBorder = I.useClassColorBorder,
        borderStyleFromSkin = I.borderStyleFromSkin,
    },
    classColor = { source = "player" },
    -- This addon's words where the canonical ones say less about what the rows reach, keyed by the
    -- canonical leaf. The swatch keeps the composer's class-color sentence after its own words.
    tooltips = {
        borderShow = L["Draw a border around every item icon: the drop tables, the cards, the toast, the Offer panel and History."],
        borderStyle = L["The border's texture, from LibSharedMedia. Any border another addon registers shows up here too."],
        borderStyleFromSkin = L["Draw the border in the skin's icon border style and thickness. The Border style and Border thickness rows are not read while this is on. The Border color row has its own Use the skin's color."],
        borderColor = L["The border's color. Not read while Use the skin's color is on; for an item whose quality is known, only its opacity is read while Color by item quality is on."],
    },
    extra = { {
        path = "icons.borderColorFromSkin", type = "bool", default = I.borderColorFromSkin,
        label = L["Use the skin's color"],
        tooltip = L["Draw the border in the skin's color: its icon outline in the window, its HUD icon edge on the toast. The Border color row is not read while this is on. Use class color and Color by item quality come first."],
    }, {
        path = "icons.borderQuality", type = "bool", default = I.borderQuality,
        label = L["Color by item quality"],
        tooltip = L["Draw each icon's border in its item's quality color (green, blue, purple ...) instead of the swatch. The swatch's alpha still applies; an item whose quality is not known keeps the swatch."],
        needs = L["Needs Show border."],
    } },
}

-- Each row's check and its dimming: no words (they went through `tooltips`, above).
local CHECKS = {
    ["icons.borderShow"] = { validate = Check.isBool },
    ["icons.borderStyle"] = { validate = Check.nonEmptyString, disabledIf = styleOff },
    ["icons.borderSize"] = { validate = Check.inRange(1, 16), min = 1, disabledIf = styleOff },
    ["icons.borderStyleFromSkin"] = { validate = Check.isBool, disabledIf = borderOff },
    ["icons.borderColor"] = { validate = Check.isColor },
    ["icons.borderColorFromSkin"] = { validate = Check.isBool },
    ["icons.useClassColorBorder"] = { validate = Check.isBool },
    ["icons.borderQuality"] = { validate = Check.isBool, disabledIf = borderOff },
}

for _, row in ipairs(BORDER) do
    for k, v in pairs(CHECKS[row.path] or {}) do row[k] = v end
    row.onChange = Settings.RefreshIcons
end
sayDefaults(BORDER)
NS.SchemaRuntime.AddRows(BORDER)

-- ── Window › Layout › Tables' font ──────────────────────────────────────────────────────────

local FONT = Helpers.FontGroup{
    page = "window", group = L["Layout"], subgroup = L["Tables"], prefix = "window.",
    fromSkin = true, flagsFromSkin = true,
    keys = {
        font = "tableFont", fontColor = "tableFontColor", useClassColorFont = "tableFontClassColor",
        fontFlags = "tableFontFlags", fontShadow = "tableFontShadow",
    },
    defaults = {
        fontSize = W.fontSize, fontColor = W.tableFontColor, useClassColorFont = W.tableFontClassColor,
        fontShadow = W.tableFontShadow, fontFromSkin = W.tableFontFromSkin,
    },
    classColor = { source = "player" },
    -- This addon's words, keyed by the canonical leaf; the swatch keeps the class-color sentence.
    tooltips = {
        font = L["The face the drop tables' text is drawn in, on both tabs. Not read while Use the skin's font is on."],
        fontSize = L["The size of the drop tables' text, on both tabs. All the way left (0), shown as Default, is the game's own small table font, as in Ka0s Loot History."],
        fontColor = L["The color of the tables' plain text: item levels, slots, types and the like. A verdict, an item's quality and a looter's class keep their own colors. Not read while Use the skin's color is on."],
        fontColorFromSkin = L["Draw the tables' plain text in the skin's own text color. The Font color row is not read while this is on. Use class color comes first."],
        fontShadow = L["Draw a soft shadow behind the tables' text. Not read while Use the skin's shadow is on."],
        fontFromSkin = L["Draw the tables' text in the skin's face. The Font row is not read while this is on."],
    },
    extra = { {
        path = "window.tableFontShadowFromSkin", type = "bool", default = W.tableFontShadowFromSkin,
        label = L["Use the skin's shadow"],
        tooltip = L["Draw the tables' text shadow as the skin draws it. The Font shadow row is not read while this is on."],
    } },
}

--- A flags value the row offers (its own value map, "From skin" first).
local function flagsCheck(row)
    return function(v) return type(v) == "string" and type(row.values) == "table" and row.values[v] ~= nil end
end

local FONT_CHECKS = {
    ["window.tableFont"] = { validate = Check.nonEmptyString },
    ["window.fontSize"] = { validate = Check.inRange(0, K.FONT_MAX), min = 0, max = K.FONT_MAX,
        zeroText = L["Default"] },
    ["window.tableFontColor"] = { validate = Check.isColor },
    ["window.tableFontColorFromSkin"] = { validate = Check.isBool },
    ["window.tableFontClassColor"] = { validate = Check.isBool },
    ["window.tableFontShadow"] = { validate = Check.isBool },
    ["window.tableFontShadowFromSkin"] = { validate = Check.isBool },
    ["window.tableFontFromSkin"] = { validate = Check.isBool },
}

-- Font size: the window and the Rolls panel, whose width is in the window's layout unit (RX-28).
local function repaintWithPanel()
    Settings.RepaintWindow()
    if NS.RollsPanel then NS.RollsPanel.Refresh() end
end

for _, row in ipairs(FONT) do
    for k, v in pairs(FONT_CHECKS[row.path] or {}) do row[k] = v end
    if row.path == "window.tableFontFlags" then row.validate = flagsCheck(row) end
    row.onChange = Settings.RepaintWindow
    if row.path == "window.fontSize" then row.onChange = repaintWithPanel end
end
sayDefaults(FONT)
NS.SchemaRuntime.AddRows(FONT)
