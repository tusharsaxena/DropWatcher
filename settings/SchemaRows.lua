local _, NS = ...
-- settings/SchemaRows.lua — every hand-written schema row of design spec §12.1.
--
-- One row per setting: its stored path, type, label, tooltip, the page and the tab it draws on
-- (design spec §12.2; `group` is the tab, options-ui-§13), its widget hints and the check the write
-- seam runs before storing it. Every `default` references defaults/Profile.lua (savedvariables-§2),
-- never a literal here (the Comparison rows' are the library's, as defaults/Profile.lua's are). The composed Master controls rows are settings/Panel.lua's; these are
-- appended after them, so the General page's `Master controls` tab stays first. Within a page, a
-- tab's place in the strip is its first row's place here, so the makers below run in page order
-- (feedback-24 regrouped the pages; item 020 folded Situations into Drops: Drops, Comparison,
-- Messages, Window, Alerts).
-- Window › Icons' composed border block is settings/ComposedRows.lua's, appended after these (it
-- needs the Options instance, made after this file), so it follows this file's Zoom row on that
-- tab; it takes this file's checks from Settings.Checks.
--
-- The Comparison page's six rows are the verdict engine's (LibKa0s-Verdict-1.0's Settings.Rows):
-- their defaults, checks and words are the library's, two of them whole-value `map` rows its editors
-- draw (`skipRender`). Drops › Situations'
-- per-situation rows (`situations.<key>.track`, `.autoOpen`, `.quality` and `trade.rules.<key>`)
-- are `skipRender` too: its table draws them, one line per situation. The window's geometry, its minimized flag and the toast's position have no
-- row: they are named non-setting state (docs/schema.md -> State written outside the seam). Alerts › Upgrade glow's
-- `glow.<main|offSpec>.color` rows are typed `color`, stored {r=,g=,b=,a=} (the library's codec).

local DW       = NS.addon
local Settings = DW.Settings
local L        = NS.L
local K        = NS.Constants
local P        = NS.C.PROFILE

local Rows = {}
Settings.Rows = Rows

-- ── the checks ──────────────────────────────────────────────────────────────────────────────

local function isBool(v) return type(v) == "boolean" end

local function inRange(lo, hi)
    return function(v) return type(v) == "number" and v == v and v >= lo and v <= hi end
end

-- A value list in the ordered-array shape the Options dropdown and the Slash parser read.
local function choices(pairs_)
    local out = {}
    for i = 1, #pairs_, 2 do out[#out + 1] = { value = pairs_[i], text = pairs_[i + 1] } end
    return out
end

local function oneOf(list)
    local ok = {}
    for _, e in ipairs(list) do ok[e.value] = true end
    return function(v) return v ~= nil and ok[v] == true end
end

-- A whole number from lo to hi: a count, where the slider's step alone would let the CLI store 2.5.
local function wholeIn(lo, hi)
    local within = inRange(lo, hi)
    return function(v) return within(v) and v == math.floor(v) end
end

local function nonEmptyString(v) return type(v) == "string" and v:match("%S") ~= nil end

local function unit(n) return type(n) == "number" and n == n and n >= 0 and n <= 1 end

-- A color in the library's default {r=,g=,b=,a=} shape, each channel 0 to 1 (alpha optional).
local function isColor(v)
    return type(v) == "table" and unit(v.r) and unit(v.g) and unit(v.b) and (v.a == nil or unit(v.a))
end

-- The checks a composed block's rows take too (settings/ComposedRows.lua): the composer emits none.
Settings.Checks = { isBool = isBool, inRange = inRange, nonEmptyString = nonEmptyString, isColor = isColor }

-- An item list (feed.whitelist, feed.blacklist): { [itemID] = true }. The shape alone: the two lists
-- exclude each other in their one writer (modules/ItemLists.lua) and at read time, never here, so a
-- profile with one overlapping ID keeps both lists (categories design spec §5.1).
local function validItemSet(v)
    if type(v) ~= "table" then return false end
    for id, on in pairs(v) do
        if type(id) ~= "number" or id < 1 or id ~= math.floor(id) or on ~= true then return false end
    end
    return true
end

-- ── the reactions ───────────────────────────────────────────────────────────────────────────

-- What the open window shows follows the row: its columns, its layout, its Quality label; and
-- Window › Layout › Cards' preview cards (DW-9), drawn in the tables' font and the card style.
local function repaintWindow()
    local W = NS.Window
    if W and W.IsShown and W.IsShown() then W.Refresh() end
    local PE = Settings.PageEditors
    if PE and PE.RepaintCardPreviews then PE.RepaintCardPreviews() end
end
Settings.RepaintWindow = repaintWindow   -- settings/ComposedRows.lua's tables font block too

-- A glow row repaints every glowing icon: the window's surfaces (modules/Glow.lua).
local function refreshGlow()
    local G = NS.Glow
    if G and G.Refresh then G.Refresh() end
end

-- A Window › Icons row gives every item icon its new look (modules/IconStyle.lua).
local function refreshIcons()
    local IS = NS.IconStyle
    if IS and IS.Refresh then IS.Refresh() end
end
Settings.RefreshIcons = refreshIcons

-- ── the value lists ─────────────────────────────────────────────────────────────────────────

local QUALITY_MODES = choices{
    "fixed", L["Fixed minimum"], "dynamicSlot", L["Match each slot"], "dynamicCharacter", L["Match my gear"],
}
local SITUATION_QUALITY = choices{
    "global", L["Use global"], "fixed", L["Fixed minimum"], "dynamicSlot", L["Match each slot"],
    "dynamicCharacter", L["Match my gear"],
}
local function qualityChoices(from, to)
    local out = {}
    for q = from, to do out[#out + 1] = { value = q, text = NS.QualityGate.QualityName(q) } end
    return out
end
local FIXED_QUALITIES = qualityChoices(K.QUALITY.UNCOMMON, K.QUALITY.LEGENDARY)
local FLOOR_QUALITIES = qualityChoices(K.QUALITY.COMMON, K.QUALITY.EPIC)
-- The View's values as rows: `feed.view.<key>` (modules/WindowFilterBar.lua FB.VIEWS), each labeled
-- by its value alone under Window › Starting view's View subsection (feedback-24).
local VIEW_ROWS = {
    { key = "interesting", label = L["Interesting"],
      tip = L["A fresh tab lists only the drops that are an upgrade for you, or that their looter is likely to give away and can trade. With none ticked, a fresh tab lists every drop."] },
    { key = "likely", label = L["Likely tradeable"],
      tip = L["A fresh tab lists only the drops whose trade estimate is yes or likely. With none ticked, a fresh tab lists every drop."] },
    { key = "usable", label = L["Usable by me"],
      tip = L["A fresh tab hides the drops you can't use and the item types you marked as unwanted. With none ticked, a fresh tab lists every drop."] },
    { key = "upgrade", label = L["Upgrade for me"],
      tip = L["A fresh tab lists only the drops that are an upgrade for you. With none ticked, a fresh tab lists every drop."] },
    -- issue #13 (categories design spec §5.1): a mount, pet, toy, recipe or look you lack
    { key = "newCollect", label = L["New to my collection"],
      tip = L["A fresh tab lists only the drops new to your collection. With none ticked, a fresh tab lists every drop."] },
}
-- Drops › Items › Kinds (issue #13, categories design spec §5.1): one switch per category, in
-- C.CATEGORIES' order (test_schema_rows pins the two lists to each other).
local CATEGORY_ROWS = {
    { key = "equipment", label = L["Equipment"], tip = L["Armor, weapons, jewelry and trinkets."] },
    { key = "tierToken", label = L["Tier tokens"],
      tip = L["Tokens you turn in for a tier piece, judged against what you wear in that slot."] },
    { key = "mount", label = L["Mounts"], tip = L["Mount items, marked new or already collected."] },
    { key = "pet", label = L["Battle pets"], tip = L["Companion pet items, marked new or already collected."] },
    { key = "toy", label = L["Toys"], tip = L["Toys, marked new or already collected."] },
    { key = "recipe", label = L["Recipes and patterns"],
      tip = L["Recipes, patterns and formulas, marked new or known, and can't use when you lack the profession."] },
    { key = "cosmetic", label = L["Cosmetics"], tip = L["Cosmetic armor and weapons: a look to collect, never gear."] },
    -- RX-04 (rolls UX design §3.5, ruling 3); RX-15 (plan M6): lockboxes are their own kind
    { key = "lockbox", label = L["Lockboxes"],
      tip = L["Lockboxes and other boxes that open, shown as Lockbox: no gain for anyone."] },
    { key = "container", label = L["Containers"],
      tip = L["Bags, and on WoW Forever quivers and ammo pouches, shown as Container: no gain for anyone."] },
    -- DW-RG1: crafting reagents are their own kind, no longer only the catch-all's
    { key = "reagent", label = L["Crafting reagents"],
      tip = L["Trade goods such as gems, cloth, herbs and ore, shown as Reagent: no gain for anyone."] },
    -- DW-26A (DropWatcher#26): quest items that do not bind are their own kind, on by default
    { key = "questItem", label = L["Tradeable quest items"],
      tip = L["Quest items that are not soulbound, such as Darkmoon cards and Zul'Gurub coins, shown as Quest item or Darkmoon card: no gain for anyone."] },
    { key = "other", label = L["Everything else that is rolled on"],
      tip = L["Any other item a group rolls on, such as a soulbound quest item, shown as Item: no gain for anyone."] },
}
-- Drops' Content values (feedback-15 spec §1): History's All is no Drops value, so no seed.
local CONTENTS = choices{ "instance", L["This instance"], "session", L["This session"] }
local SORTS    = choices{ "newest", L["Newest"], "oldest", L["Oldest"], "ilvl", L["Item level"], "gain", L["Gain"] }
local ILVL_MODES = choices{ "off", L["Off"], "absolute", L["Absolute"], "relative", L["Relative to my gear"] }
local CHANNELS = choices{
    "auto", L["Automatic"], "INSTANCE_CHAT", L["Instance"], "RAID", L["Raid"], "PARTY", L["Party"],
}
local LAYOUTS = choices{ "full", L["Full"], "compact", L["Compact"] }
-- The compact cards' styles (DW-9; NS.CompactCards.STYLES' order), as the owner chose them.
local CARD_STYLES = choices{
    "detailed", L["Detailed"], "two", L["Two lines"], "three", L["Three lines"], "four", L["Four lines, no numbers"],
}
local RULES = choices{ "personal", L["Personal loot"], "group", L["Group loot"], "legacy", L["Legacy loot"] }
-- Where each stacked toast after the first goes (issue #14): the shell's DOWN and UP.
local STACK_GROW = choices{ "down", L["Down"], "up", L["Up"] }
-- The shell's three channels (LibKa0s-Toast-1.0 CHANNELS), in the library's words.
local SOUND_CHANNELS = choices{ "Master", L["Master"], "SFX", L["Sound effects"], "Dialog", L["Dialog"] }
local PANEL_SIDES = choices{ "right", L["Right"], "left", L["Left"] }
-- LibCustomGlow-1.0's four effects, named as KickCD's glow style dropdown names them, in the order
-- the Upgrade glow tab's style subsections read (Pixel border first, feedback-24; the default is
-- Proc since DW-03, D-18, and the order did not move).
local GLOW_STYLES = choices{
    "pixel", L["Pixel border"], "autocast", L["Auto cast sparkles"], "button", L["Button (rotating rays)"],
    "proc", L["Proc (flipbook)"],
}

-- ── the dimming predicates ──────────────────────────────────────────────────────────────────

-- A row drawn disabled while it has nothing to do (the library's `disabledIf` predicate form): the
-- value is kept and the CLI still reaches it.
local function unless(path, want)
    return function() return NS.Setting(path) ~= want end
end

local function with(base, fields)
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    for k, v in pairs(fields) do out[k] = v end
    return out
end

-- ── the row makers ──────────────────────────────────────────────────────────────────────────

-- A row declaring `clients` (clients-§4) is registered only where NS.Compat.ForClient(clients) is
-- true: on the other client it is not in the schema at all, so the panel, `/dw list|get|set|reset`
-- and the defaults reset never see it (Forever port design §4.4's Retail-only rows).
--
-- `needs` is the row's dependent tail ("Needs <row>.", options-ui-§21), written after its words. The
-- library puts the default sentence between the two at the hover: every row is stamped with
-- `defaultAfter`, its words, and the sentence is read from the row's `default` (options-ui-§32), so no
-- tooltip here types its default. A checkbox says on or off, a dropdown its choice, a slider its number.
local function add(row)
    if not NS.Compat.ForClient(row.clients) then return row end
    row.defaultAfter = row.defaultAfter or row.tooltip
    if row.needs then row.tooltip = row.tooltip .. " " .. row.needs end
    Rows[#Rows + 1] = row
    return row
end

local function bool(path, default, label, tip, extra)
    local row = { path = path, type = "bool", default = default, label = label, tooltip = tip,
                  validate = isBool }
    for k, v in pairs(extra or {}) do row[k] = v end
    return add(row)
end

local function pick(path, default, list, label, tip, extra)
    local row = { path = path, type = type(default) == "number" and "number" or "string",
                  default = default, values = list, label = label, tooltip = tip, validate = oneOf(list) }
    for k, v in pairs(extra or {}) do row[k] = v end
    return add(row)
end

-- The default sentence prints two decimals at most, so a default finer than that carries its own words,
-- and one drawn as a word at 0 (`zeroText`) says the word.
local function sliderDefaultText(default, zeroText)
    if default == 0 then return zeroText end
    if default and default ~= tonumber(("%.2f"):format(default)) then return tostring(default) end
    return nil
end

local function slider(path, default, lo, hi, step, label, tip, extra)
    local row = { path = path, type = "number", default = default, min = lo, max = hi, step = step,
                  label = label, tooltip = tip, validate = inRange(lo, hi) }
    for k, v in pairs(extra or {}) do row[k] = v end
    row.defaultText = row.defaultText or sliderDefaultText(default, row.zeroText)
    return add(row)
end

local function text(path, default, label, tip, extra)
    local row = { path = path, type = "string", default = default, label = label, tooltip = tip,
                  validate = nonEmptyString, wide = true, dialogControl = "EditBox",
                  defaultText = default and '"' .. default .. '"' }
    for k, v in pairs(extra or {}) do row[k] = v end
    return add(row)
end

local function map(path, default, validate, label, tip, extra)
    local row = { path = path, type = "map", default = default, label = label, tooltip = tip,
                  validate = validate, skipRender = true }
    for k, v in pairs(extra or {}) do row[k] = v end
    return add(row)
end

-- ── Drops › Situations (design spec §6.1, §7; feedback-24, item 020) ───────────────────────

-- Drops › Rolls › Panel (rolls panel design §3.5, RX-17): the Rolls panel docked beside the window,
-- on both clients. It lists Rolling now's rolls, so every row dims while Show rolls is off (RX-20),
-- and the sub-rows while the panel is off too, each tooltip ending "Needs <row>." (options-ui-§21).
local function rollsPanel(D)
    local at = { page = "feed", group = L["Rolls"], subgroup = L["Panel"],
        onChange = function() if NS.RollsPanel then NS.RollsPanel.Refresh() end end }
    local rollsOff = unless("rolls.show", true)
    bool("rolls.panel.enabled", D.enabled, L["Show the Rolls panel beside the window"],
        L["While loot is rolled, show every watched roll and every player's roll on it in a panel docked beside the window, and keep it open for the time set below after the last roll. Read-only: you roll on the game's own popup. /dw rolls shows or hides it by hand."],
        with(at, { disabledIf = rollsOff, solo = true, needs = L["Needs Show rolls."] }))   -- alone on its line, its knobs under it (RX-30)
    local sub = with(at, { needs = L["Needs Show the Rolls panel beside the window."],
        disabledIf = function() return rollsOff() or NS.Setting("rolls.panel.enabled") ~= true end })
    pick("rolls.panel.side", D.side, PANEL_SIDES, L["Side"],
        L["Which side of the window the Rolls panel docks on. It flips to the other side when the screen has no room."],
        sub)
    slider("rolls.panel.linger", D.linger, 0, 60, 1, L["Panel close delay (seconds, 0 = at once)"],
        L["Finished rolls stay in the Rolls panel until every roll is over; then the panel stays open this many seconds (0 to 60) and closes. A new roll cancels the count, and nothing closes while the pointer is over the panel."],
        with(sub, { validate = wholeIn(0, 60) }))
    bool("rolls.panel.foldInRaid", D.foldInRaid, L["Fold Pass and Waiting in a raid"],
        L["In a group of more than 5, show the players who passed, and those still to roll, as one line each; hover the line for every name."],
        sub)
end

-- Everything set per situation, on one tab: the global Auto-open, then a table line per situation
-- (Track, Auto-open, Quality and its loot rule). General › When to show and Trade › Rules until
-- feedback-24; its own Situations page until item 020, which made it the Drops page's first tab (it
-- runs before feed(), so it lands first in the strip). Two subjects, two headings (options-ui-§7,
-- settings rework 2026-12-09 D2): Opening and closing, the window opening and closing by itself;
-- then Tracking, the table's rows, whose heading the library draws for a skipRender row too, so the
-- table (the group's afterGroup hook) lands under it. Not "Rules": on Retail that reads as the Loot
-- rule column, and WoW Forever has no rule column at all; Track is the column every other one needs.
local function situations()
    local at = { page = "feed", group = L["Situations"], subgroup = L["Opening and closing"] }
    bool("autoOpen", P.autoOpen, L["Auto-open the window"],
        L["Open the window whenever a drop is added to the feed, your own included, or a loot-roll popup comes up for an item it would show, in a situation set to auto-open. A minimized window stays minimized and counts each new drop. Off, no situation opens it."], at)
    -- Auto-close (rolls UX design §3.6, RX-10), on the line beneath Auto-open the window, which it
    -- needs: a window it opened closes by itself (modules/WindowAutoClose.lua).
    local autoOpenOff = unless("autoOpen", true)
    bool("window.autoClose.enabled", P.window.autoClose.enabled, L["Auto-close the window"],
        L["Close a window that opened by itself once nothing is rolling and no new drop has come for the time set beside it. Hovering the window starts the count again; opening it yourself, dragging it or clicking in it keeps it open."],
        with(at, { startsLine = true, disabledIf = autoOpenOff, needs = L["Needs Auto-open the window."] }))
    slider("window.autoClose.seconds", P.window.autoClose.seconds, 5, 120, 1, L["Auto-close delay (seconds)"],
        L["How long a window that opened by itself stays once nothing is rolling and no new drop has come."],
        with(at, { needs = L["Needs Auto-close the window."], disabledIf = function() return autoOpenOff() or NS.Setting("window.autoClose.enabled") ~= true end }))
    -- The loot-spec reminder (issue #7, DW-7; modules/LootSpec.lua): Retail's alone, WoW Forever has
    -- no loot specialization (clients-§4). Off by default; it never changes the loot spec.
    bool(NS.LootSpec.SETTING, P.lootSpecReminder, L["Loot specialization reminder"],
        L["When you enter a dungeon, raid, Mythic+ key or delve, say so in chat if your loot specialization is set to a specialization other than the one you are playing. It never changes your loot specialization, and it waits until combat ends. /dw sim start dungeon shows it."],
        { page = "feed", group = L["Situations"], subgroup = L["Loot specialization"], clients = K.FEATURE_CLIENTS.lootSpec })
    local T = P.trade
    for _, s in ipairs(K.SITUATIONS) do
        local key, d = s.key, P.situations[s.key]
        local base = "situations." .. key .. "."
        -- Drawn by the Situations table (settings/PageEditors.lua SituationTable), one table row per
        -- situation: still schema rows, so the CLI, the resets and profiles reach them as before. Each
        -- grayed cell names what it needs (the settings review of 2026-12-31, D-1).
        local sit = { page = "feed", group = L["Situations"], subgroup = L["Tracking"], skipRender = true }
        local untracked = unless(base .. "track", true)
        bool(base .. "track", d.track, L["Track"],
            L["Watch the loot in this situation. Off, drops here are ignored and nobody is inspected for them."], sit)
        bool(base .. "autoOpen", d.autoOpen, L["Auto-open"],
            L["Open the window whenever a drop here is added to the feed."],
            with(sit, { needs = L["Needs Track."] .. " " .. L["Needs Auto-open the window."],
                disabledIf = function() return untracked() or NS.Setting("autoOpen") ~= true end }))
        pick(base .. "quality", d.quality, SITUATION_QUALITY, L["Quality"],
            L["The minimum quality here: the feed's own mode, or one of its own."],
            with(sit, { needs = L["Needs Track."], disabledIf = untracked }))
        -- Its label stays the situation's name: `/dw list` reads it under the Drops page's `feed` section.
        -- Retail's alone: WoW Forever has one rule, `soulbound` (Forever port design §4.4, §4.6).
        pick("trade.rules." .. key, T.rules[key], RULES, NS.WindowFooter.SituationLabel(key),
            L["The loot rule that decides whether a drop here can be traded."],
            with(sit, { needs = L["Needs Track."], disabledIf = untracked, clients = K.FEATURE_CLIENTS.tradeRuleRows }))
    end
end

-- ── History (feedback-2 spec §5): kept by days, account-wide ────────────────────────────────

local function history(at)
    local row = pick(Settings.HISTORY_RETENTION_PATH, NS.C.GLOBAL_DEFAULTS.history.retentionDays,
        NS.HistoryRetention.Choices(), L["Keep history for"],
        L["Account-wide: shared by every profile. How long the History tab keeps a group (an encounter or a run) after its last drop, on every character. A shorter time that would delete groups asks first."],
        with(at, { onChange = function(v)
            -- A shorter window that would delete something asks first (modules/HistoryRetention.lua).
            NS.HistoryRetention.OnChanged(v)
        end }))
    Settings.StampClosureRows({ row })
end

-- ── Drops › Quality, Items and Retention (design spec §6.2, §6.3; feedback-24) ──────────────
--
-- What the addon lists at all, and how long it keeps it. A mode's own value is drawn only while a
-- selector picks it (LibKa0s#67, options-ui-§22): the Quality values while the feed's mode or any
-- situation's own Quality picks them, so both are drawn when the two differ; Absolute minimum or
-- Levels under my average, or neither under Off. The hidden rows stay schema rows, so `/dw set` and
-- Defaults still reach them. The View, Content and Sort a fresh tab opens on are Window › Starting view's.

--- `shownWhen` for a Quality value: the feed's mode or any situation's own selector picking `modes`.
--- The situation rows are skipRender, so the library watches only the feed's mode: their table sits
--- on another tab, and coming back here renders afresh.
local function qualityValueShown(modes)
    local any = { { path = "feed.quality.mode", equals = modes } }
    for _, s in ipairs(K.SITUATIONS) do
        any[#any + 1] = { path = "situations." .. s.key .. ".quality", equals = modes }
    end
    return { any = any }
end

local function feed()
    local F, Q = P.feed, P.feed.quality
    local quality = { page = "feed", group = L["Quality"], onChange = repaintWindow }
    pick("feed.quality.mode", Q.mode, QUALITY_MODES, L["Minimum quality"],
        L["Fixed: one quality for every drop. Match each slot: the quality of what the drop would replace. Match my gear: the quality most of your gear is."], quality)
    bool("feed.quality.upgradeOverride", Q.upgradeOverride, L["Always show upgrades for me"],
        L["A drop below the minimum still shows when it is an upgrade for you or new to your collection."], quality)
    pick("feed.quality.fixed", Q.fixed, FIXED_QUALITIES, L["Fixed minimum"],
        L["The least quality a drop needs in the fixed mode."],
        with(quality, { shownWhen = qualityValueShown("fixed") }))
    pick("feed.quality.floor", Q.floor, FLOOR_QUALITIES, L["Quality floor"],
        L["The least quality the two matching modes ever ask for, and what an empty slot asks for."],
        with(quality, { shownWhen = qualityValueShown({ "dynamicSlot", "dynamicCharacter" }) }))

    -- Kinds, not "Item kinds": a subsection never restates its tab's subject (options-ui-§7). Item
    -- level is the game's own compound term, which §7 lets share the tab's word (v2.129.0; settings
    -- rework 2026-12-09, D3).
    local kinds = { page = "feed", group = L["Items"], subgroup = L["Kinds"] }
    for _, row in ipairs(CATEGORY_ROWS) do
        bool("feed.categories." .. row.key, F.categories[row.key], row.label, row.tip, kinds)
    end
    local ilvl = with(kinds, { subgroup = L["Item level"] })
    pick("feed.minIlvlMode", F.minIlvlMode, ILVL_MODES, L["Minimum item level"],
        L["Off, absolute (the level below), or relative (how far under your average equipped level a drop may be)."],
        with(ilvl, { solo = true }))
    slider("feed.minIlvl", F.minIlvl, 0, 1000, 1, L["Absolute minimum"],
        L["The least item level a drop needs in the absolute mode."],
        with(ilvl, { shownWhen = { path = "feed.minIlvlMode", equals = "absolute" } }))
    slider("feed.relativeIlvl", F.relativeIlvl, 0, 100, 1, L["Levels under my average"],
        L["How far under your average equipped item level a drop may be in the relative mode."],
        with(ilvl, { shownWhen = { path = "feed.minIlvlMode", equals = "relative" } }))

    -- Drops › Item lists (categories design spec §5.1): the two lists, drawn by the tab's own editor
    -- (settings/ListEditors.lua). Declared after Items, so the tab follows it in the strip.
    local lists = { page = "feed", group = L["Item lists"] }
    map("feed.whitelist", F.whitelist, validItemSet, L["Always watch"],
        L["The items always watched, whatever their kind."], lists)
    map("feed.blacklist", F.blacklist, validItemSet, L["Never watch"],
        L["The items never watched, gear included."], lists)

    -- Retention, not History: the tab holds a second lifetime subject (the session's clear), so it
    -- is Retention with History and Session subsections (options-ui-§21, v2.129.0). History reads
    -- Keep history for, the storage readout, then Purge history… last (settings/Pages.lua's
    -- afterSubgroup); Window › Layout's until feedback-24.
    local retention = { page = "feed", group = L["Retention"], subgroup = L["History"] }
    history(retention)
    bool("feed.clearOnBossKill", F.clearOnBossKill, L["Clear this session's drops on boss kill"],
        L["Clear the session's drops when a boss dies."], with(retention, { subgroup = L["Session"] }))

    -- Drops › Rolls (Forever port design §5.3): everyone's group-loot rolls, on both clients. Two
    -- subjects since RX-17 (options-ui-§7): the window and popup switches, then the Rolls panel
    -- (`Panel`: a subsection never restates its tab's name, so not `Rolls panel`).
    local R = P.rolls
    local rolls = { page = "feed", group = L["Rolls"], subgroup = L["Window, history and popup"], onChange = repaintWindow }
    -- Rolling now is the Rolls panel's list too: turned off, the panel lets its rolls go at once.
    bool("rolls.show", R.show, L["Show rolls"],
        L["Show the drops still being rolled for above the boss groups, and each rolled drop's rolls on its detail card."],
        with(rolls, { onChange = function()
            repaintWindow()
            if NS.RollsPanel then NS.RollsPanel.Refresh() end
        end }))
    bool("rolls.keep", R.keep, L["Keep rolls in history"],
        L["Keep each rolled drop's rolls in the History tab."], rolls)
    bool("rolls.popupMark", R.popupMark, L["Mark the roll popup"],
        L["Show your verdict on the game's Need and Greed roll popup."],
        with(rolls, { onChange = function() if NS.RollPopup then NS.RollPopup.Refresh() end end }))
    rollsPanel(R.panel)
end

-- ── Comparison › Scoring, Weights and Unwanted types (design spec §5) ───────────────────────
--
-- The verdict engine's six rows (LibKa0s-Verdict-1.0's Settings.Rows, owner ruling R10 of the Item
-- Search split): Scoring's four, then the two `map` rows its editors draw (settings/Pages.lua's
-- Comparison tabs), at `comparison.*`, in this addon's words. None when the library is absent.
-- WoW Forever's Role row (role(), below) is declared after them and joins Scoring last.

local function comparison()
    local VS = NS.Verdict.Settings
    if not VS then return end
    for _, row in ipairs(VS.Rows({ root = "comparison", L = L, page = "comparison" })) do
        -- The default is defaults/Profile.lua's (the same Settings.Defaults() values, the stored
        -- table itself), and the schema keys a row by its path.
        row.default, row.key = P.comparison[row.key], nil
        add(row)
    end
end

-- ── Messages › Sending, Auto-ask and Templates (design spec §9) ─────────────────────────────
--
-- The switches first, the template editors last (feedback-24).

local function messages()
    local M = P.messages
    -- The two per-send switches share line one, then Announce channel | Offer transmog asks (item 020,
    -- DRO-L08): each line one thought.
    local sending = { page = "messages", group = L["Sending"] }
    bool("messages.oneAsk", M.oneAsk, L["Ask once"],
        L["Send each ask or offer for a drop to a player once."], sending)
    bool("messages.editFirst", M.editFirst, L["Edit before sending"],
        L["Open the message in an edit box before it is sent."], sending)
    pick("messages.announceChannel", M.announceChannel, CHANNELS, L["Announce channel"],
        L["Automatic picks the instance channel, then raid, then party. Never say or yell."], sending)
    -- Transmog and off-spec are Retail's alone (Forever port design §4.4): their rows declare it.
    local transmog = { clients = K.FEATURE_CLIENTS.transmog }
    bool("messages.transmogAsk", M.transmogAsk, L["Offer transmog asks"],
        L["Also offer an ask on a drop that is no gain for you but whose look you have not collected, with the Ask for transmog template."],
        with(sending, transmog))

    local A = M.autoAsk
    local auto = { page = "messages", group = L["Auto-ask"] }
    local autoOff = with(auto, { needs = L["Needs Ask automatically."], disabledIf = unless("messages.autoAsk.enabled", true) })
    -- Turned on, the one-time notice and a fresh start; turned off, the waiting asks go (DW-54).
    -- Alone on its line, its two knobs paired under it (feedback-24).
    bool("messages.autoAsk.enabled", A.enabled, L["Ask automatically"],
        L["After a delay, show a prompt for a likely tradeable upgrade for you; its Ask whispers your ask template when you click it."],
        with(auto, { solo = true, onChange = function(v) NS.AutoAsk.OnEnabledChanged(v) end }))
    slider("messages.autoAsk.delay", A.delay, 3, 30, 1, L["Prompt delay (seconds)"],
        L["How long after the boss kill, or the drop, the prompt waits."], autoOff)
    slider("messages.autoAsk.minGain", A.minGain, 1, 50, 1, L["Gain threshold (item levels)"],
        L["The least item-level gain for you an auto-ask prompt needs."], autoOff)

    local templates = { page = "messages", group = L["Templates"], maxLetters = K.MESSAGE_MAX_LEN }
    text("messages.templates.ask", M.templates.ask, L["Ask"],
        L["What you whisper a looter to ask for their drop."], templates)
    text("messages.templates.transmog", M.templates.transmog, L["Ask for transmog"],
        L["What you whisper a looter to ask for a drop that is no gain for you but whose look you have not collected."],
        with(templates, with(transmog, { needs = L["Needs Offer transmog asks (Messages > Sending)."] })))
    text("messages.templates.askOffSpec", M.templates.askOffSpec, L["Ask for off-spec"],
        L["What you whisper a looter to ask for a drop your current spec can't use but another of your specs gains from."],
        with(templates, { clients = K.FEATURE_CLIENTS.offSpec }))
    -- Both clients (Forever port design §11.2): wherever the group's method is master loot.
    text("messages.templates.askML", M.templates.askML, L["Ask the master looter"],
        L["What you whisper the master looter to ask for an item waiting for them to hand out. Never sent automatically."],
        templates)
    text("messages.templates.offer", M.templates.offer, L["Offer"],
        L["What you whisper someone your own drop would help."], templates)
    text("messages.templates.announce", M.templates.announce, L["Announce"],
        L["What you tell the group about a drop you can trade."], templates)
end

-- ── Window › Layout, Columns and Starting view (design spec §11; feedback-24) ───────────────

local function window()
    local W, F = P.window, P.feed
    local layout = { page = "window", group = L["Layout"], onChange = repaintWindow }
    -- Compact mode (compact spec §1): the stored layout, and the run override's switch.
    -- Two subjects on one tab (options-ui-§7, item 020 DRO-L07): Mode, the layout and its run
    -- override; Tables, the drop tables' row height and font. The row order is unchanged.
    layout = with(layout, { subgroup = L["Mode"] })
    pick("window.mode", W.mode, LAYOUTS, L["Window layout"],
        L["Full shows the drop tables with every column. Compact shows the same drops in a narrow window, so it stays out of the way during a run. The title bar's toggle, /dw compact and /dw full switch it too."],
        with(layout, { onChange = function() NS.WindowCompact.OnModeChanged() end }))
    -- Per client (clients-§4): WoW Forever has no Mythic+ key or delve to name. It acts only after an
    -- auto-open, a row on another page, so its tooltip ends with that row's location (options-ui-§21,
    -- settings rework 2026-12-09 D5); wording only, no disabledIf.
    bool("window.compactInRuns", W.compactInRuns, L["Compact view when it auto-opens in a run"],
        NS.Compat.ClientKey() == "forever"
            and L["When the window opens by itself inside a dungeon or raid, it opens in compact view, whatever the Layout. After the run ends it opens in the Layout again."]
            or L["When the window opens by itself inside a dungeon, raid, Mythic+ key or delve, it opens in compact view, whatever the Layout. After the run ends it opens in the Layout again."],
        with(layout, { needs = L["Needs Auto-open the window (Drops > Situations)."] }))
    -- Fit to the drops (DW-23, issue #23; the owner's ruling 2026-12-13): the compact Drops tab's
    -- height follows its cards (modules/WindowCompact.lua); a drag sets the tallest.
    bool("window.compactFit", W.compactFit, L["Fit the compact view to its drops"],
        L["On the Drops tab in compact view, the window is as tall as its cards: it grows when a drop arrives and shrinks when one is resolved or cleared, its top edge staying in place. Dragging the corner sets the tallest it grows; past that the cards scroll. Until you drag it, the tallest is the height the window already has. Reset position sets it back to the default. History and Insights keep the height you give them. Off, Drops keeps that height too."],
        with(layout, { onChange = function() NS.WindowCompact.OnFitChanged() end }))
    -- Cards (DW-9, issue #9): how much a compact card says; the preview under it is
    -- settings/PageEditors.lua's (CardPreview, the page's afterSubgroup hook).
    pick("window.cardStyle", W.cardStyle, CARD_STYLES, L["Card style"],
        L["How much each card says in the compact view, on the Drops and History tabs. Detailed shows every number. Two lines, Three lines and Four lines, no numbers say less, and each piece's tooltip still has the full numbers. The preview below shows the style you pick."],
        with(layout, { subgroup = L["Cards"] }))
    layout = with(layout, { subgroup = L["Tables"] })
    -- The countdown bar's sentence is Retail's alone, like the Trade window column (clients-§4).
    slider("window.rowHeight", W.rowHeight, K.WINDOW.ROW_H_MIN, K.WINDOW.ROW_H_MAX, 1, L["Row height (px)"],
        K.FEATURE.tradeTimer
            and L["The height of one row in the drop tables: Drops and History. While the Trade window column shows, a Drops row adds room for its countdown bar."]
            or L["The height of one row in the drop tables: Drops and History."], layout)
    -- The tables' font follows Row height: the whole font setting (DW-01, the lead's ruling on
    -- D-07), the library's composed block, so settings/ComposedRows.lua declares it (it needs the
    -- Options instance). `window.fontSize` keeps its path, its 0 (Default) and its range there.

    -- The full layout's Drops table columns, then the Trade window column's ending-soon mark (Trade ›
    -- Timers until feedback-24: it tints that column's countdown on your own drops, and
    -- modules/TradeTimer.lua prints one chat line at it). The mark is Retail's alone: WoW Forever has no countdown (Forever port design §4.4).
    local columns = { page = "window", group = L["Columns"], subgroup = L["Drops table"], onChange = repaintWindow }
    for _, col in ipairs(NS.WindowGroup.COLUMNS) do
        if col.key ~= "item" then
            -- A column's declaration is its row's (the Trade window column is Retail's alone).
            bool("window.columns." .. col.key, W.columns[col.key], col.label, col.desc,
                col.clients and with(columns, { clients = col.clients }) or columns)
        end
    end
    slider("trade.warnAt", P.trade.warnAt, 0, 1800, 60, L["Ending soon threshold (seconds, 0 = off)"],
        L["When your own drop has this many seconds left to trade, its Trade window countdown turns to the warning color and one line is printed in chat. 0 turns both off."],
        { page = "window", group = L["Columns"], subgroup = L["Trade window"], clients = K.FEATURE_CLIENTS.tradeTimer })

    -- What a fresh Drops tab opens on (Feed › Filters until feedback-24): the View, a set
    -- (feedback-2 spec §1: one row per value, all off is All, combined as AND, as the filter bar's
    -- multi-select View does), then Content and Sort.
    local start = { page = "window", group = L["Starting view"], subgroup = L["Show only"] }
    for _, v in ipairs(VIEW_ROWS) do
        bool("feed.view." .. v.key, F.view[v.key], v.label, v.tip, start)
    end
    start = with(start, { subgroup = L["Content and sort"] })
    pick("feed.content", F.content, CONTENTS, L["Content"],
        L["Which drops the Drops tab lists when it opens: this instance's or this session's. History always opens on All."], start)
    pick("feed.sort", F.sort, SORTS, L["Sort"], L["How a fresh tab sorts its rows."], start)
end

-- ── Alerts › Toast (design spec §11; Window › Toast until feedback-24) ──────────────────────

local function toast()
    local T = P.toast
    local at = { page = "alerts", group = L["Toast"] }
    -- Turned off, the toast on screen goes and the queue empties (DW-62 review F-004). Alone on its
    -- line, its knobs paired under it (feedback-24).
    bool("toast.enabled", T.enabled, L["Show a toast"],
        L["Pop up a toast for a likely tradeable upgrade for you."],
        with(at, { solo = true, onChange = function(v) NS.Toast.OnEnabledChanged(v) end }))
    -- Its knobs dim while it is off, each tooltip ending "Needs Show a toast." (options-ui-§21,
    -- settings rework 2026-12-09 S3), as Auto-ask's two and the glow's Style rows do.
    at = with(at, { disabledIf = unless("toast.enabled", true), needs = L["Needs Show a toast."] })
    slider("toast.minGain", T.minGain, 1, 50, 1, L["Gain threshold (item levels)"],
        L["The least item-level gain for you a toast needs."], at)
    slider("toast.duration", T.duration, 2, 30, 1, L["Toast duration (seconds)"],
        L["How long a toast stays on screen."], at)
    -- Live in combat: on shows what waits, off holds what follows the toast on screen (AT-A3).
    bool("toast.inCombat", T.inCombat, L["Show in combat"], L["Show toasts in combat too."],
        with(at, { onChange = function() NS.Toast.OnInCombatChanged() end }))
    bool("toast.sound", T.sound, L["Play a sound"], L["Play a sound with each toast."], at)
    -- Which sound, and the game's volume slider it follows (settings review 2026-12-30, D-3): both read
    -- as a toast plays, so neither needs a reaction. Any string is taken, as skin.font's row does: a
    -- media pack may register its key after this file loads.
    local soundOff = with(at, { needs = L["Needs Play a sound."],
        disabledIf = function() return NS.Setting("toast.enabled") ~= true or NS.Setting("toast.sound") ~= true end })
    add(with(soundOff, { path = "toast.soundFile", type = "string", default = T.soundFile, label = L["Toast sound"],
        tooltip = L["The sound a toast plays."], dialogControl = "Ka0sMedia_Sound",
        values = function() return NS.Toast.SoundValues() end, validate = function(v) return type(v) == "string" end }))
    pick("toast.soundChannel", T.soundChannel, SOUND_CHANNELS, L["Sound channel"],
        L["The game's volume slider the sound follows."], soundOff)
    -- The stack (issue #14): how many show at once (1 is one at a time) and which way they grow,
    -- both live on the toasts on screen (NS.Toast.ApplyStack, the shell's SetStack).
    local restack = with(at, { onChange = function() NS.Toast.ApplyStack() end })
    slider("toast.stack", T.stack, 1, 5, 1, L["Maximum toasts"],
        L["How many toasts show on screen at once, stacked. 1 shows one at a time; the rest wait their turn."],
        with(restack, { validate = wholeIn(1, 5) }))
    pick("toast.stackGrow", T.stackGrow, STACK_GROW, L["Growth direction"],
        L["Where each toast after the first goes: below the one before it, or above it."], restack)
    -- 50 to 200 %, about the toast's saved anchor; live on a toast on screen (feedback-21 G10). The
    -- readout is a percentage, so the label names no unit (options-ui-§33).
    slider("toast.scale", T.scale, 0.5, 2, 0.05, L["Toast scale"],
        L["The toast's size, from half to double. It grows or shrinks about the place you put it."],
        with(at, { isPercent = true, onChange = function() NS.Toast.ApplyScale() end }))
    -- The shell's own range, so the slider cannot ask for less than a toast is drawn at (D-2).
    slider("toast.opacity", T.opacity, 0.1, 1, 0.05, L["Toast opacity"], L["How solid the toast is."],
        with(at, { isPercent = true, onChange = function() NS.Toast.ApplyOpacity() end }))
end

-- ── Alerts › Upgrade glow (feedback-21; Window's until feedback-24): the glow on an upgrade's icon

-- The two glows, side by side: each knob is a main | off-spec pair, so the left column is the main
-- spec's glow and the right the off-spec's. The tab mixes kinds of control, so each block carries a
-- subsection heading (options-ui-§7), a style's heading its name in the Style dropdown.
-- The off-spec glow is Retail's alone (Forever port design §4.4): its rows declare it, so on WoW
-- Forever the tab is the main spec's column alone. NS.Glow.KINDS is the glows this client has, so
-- a loop reads only a glow whose defaults exist (defaults/Profile.lua adds the off-spec's on Retail).
local GLOWS = NS.Glow.KINDS
local GLOW_CLIENTS = { offSpec = K.FEATURE_CLIENTS.offSpec }

-- Each style's knobs, with its ranges and the styles it applies to; the defaults are
-- defaults/Profile.lua's. `labels` is { main, off-spec }. Offset first, as it applies to three of the
-- four styles, then each style's own in the Style dropdown's order (feedback-24; the feedback-21
-- plan's knob table had Offset last).
local GLOW_KNOBS = {
    { key = "xOffset", kind = "slider", min = -10, max = 10, step = 1,
      styles = { pixel = true, autocast = true, proc = true },
      heading = L["Offset"], labels = { L["Main spec X offset (px)"], L["Off-spec X offset (px)"] },
      tip = L["How far the glow reaches past the icon's sides, in pixels. Pixel, Proc and Auto cast styles."] },
    { key = "yOffset", kind = "slider", min = -10, max = 10, step = 1,
      styles = { pixel = true, autocast = true, proc = true },
      heading = L["Offset"], labels = { L["Main spec Y offset (px)"], L["Off-spec Y offset (px)"] },
      tip = L["How far the glow reaches past the icon's top and bottom, in pixels. Pixel, Proc and Auto cast styles."] },
    { key = "pixelLines", kind = "slider", min = 1, max = 20, step = 1, styles = { pixel = true },
      heading = L["Pixel border"], labels = { L["Main spec lines"], L["Off-spec lines"] },
      tip = L["How many lines run around the icon. Pixel style only."] },
    { key = "pixelFrequency", kind = "slider", min = 0.05, max = 2, step = 0.05, styles = { pixel = true },
      heading = L["Pixel border"], labels = { L["Main spec speed"], L["Off-spec speed"] },
      tip = L["How fast the lines run around the icon. Higher is faster. Pixel style only."] },
    { key = "pixelLength", kind = "slider", min = 0, max = 20, step = 1, styles = { pixel = true },
      zeroText = L["Automatic"], heading = L["Pixel border"],
      labels = { L["Main spec length (px, 0 = automatic)"], L["Off-spec length (px, 0 = automatic)"] },
      tip = L["How long each line is, in pixels. 0 sizes the lines from the icon. Pixel style only."] },
    { key = "pixelThickness", kind = "slider", min = 1, max = 6, step = 1, styles = { pixel = true },
      heading = L["Pixel border"], labels = { L["Main spec thickness (px)"], L["Off-spec thickness (px)"] },
      tip = L["How thick each line is, in pixels. Pixel style only."] },
    { key = "pixelBorder", kind = "bool", styles = { pixel = true },
      heading = L["Pixel border"], labels = { L["Main spec dark border"], L["Off-spec dark border"] },
      tip = L["Draw a dark border inside the lines. Pixel style only."] },
    { key = "autocastParticles", kind = "slider", min = 1, max = 12, step = 1, styles = { autocast = true },
      heading = L["Auto cast sparkles"], labels = { L["Main spec particles"], L["Off-spec particles"] },
      tip = L["How many sparkles circle the icon in each ring. Auto cast style only."] },
    { key = "autocastFrequency", kind = "slider", min = 0.05, max = 2, step = 0.025, styles = { autocast = true },
      heading = L["Auto cast sparkles"], labels = { L["Main spec speed"], L["Off-spec speed"] },
      tip = L["How fast the sparkles circle the icon. Higher is faster. Auto cast style only."] },
    { key = "autocastScale", kind = "slider", min = 0.5, max = 3, step = 0.1, styles = { autocast = true },
      heading = L["Auto cast sparkles"], labels = { L["Main spec scale"], L["Off-spec scale"] },
      tip = L["How big the sparkles are. Auto cast style only."] },
    { key = "buttonFrequency", kind = "slider", min = 0.05, max = 2, step = 0.05, styles = { button = true },
      heading = L["Button (rotating rays)"], labels = { L["Main spec speed"], L["Off-spec speed"] },
      tip = L["How fast the rays turn. Higher is faster. Button style only."] },
    { key = "procDuration", kind = "slider", min = 0.25, max = 3, step = 0.25, styles = { proc = true },
      heading = L["Proc (flipbook)"], labels = { L["Main spec duration (seconds)"], L["Off-spec duration (seconds)"] },
      tip = L["How many seconds one loop of the flipbook takes. Proc style only."] },
    { key = "procStartAnim", kind = "bool", styles = { proc = true },
      heading = L["Proc (flipbook)"], labels = { L["Main spec start animation"], L["Off-spec start animation"] },
      tip = L["Play the burst that opens the proc glow when it starts. Proc style only."] },
}
Settings.GLOW_KNOBS = GLOW_KNOBS

local function glow()
    local G = P.glow
    local at = { page = "alerts", group = L["Upgrade glow"], subgroup = L["Effect"], onChange = refreshGlow }
    -- A glow's style is dimmed while it is off; a knob also while its glow is in a style the knob
    -- does not apply to. Its color pair never is (below).
    local function off(key) return unless("glow." .. key .. ".enabled", true) end
    local function knobOff(key, styles)
        local isOff = off(key)
        return function() return isOff() or not styles[NS.Setting("glow." .. key .. ".type")] end
    end
    local NEEDS = { main = L["Needs Main spec glow."], offSpec = L["Needs Off-spec glow."] }
    bool("glow.main.enabled", G.main.enabled, L["Main spec glow"],
        L["Glow a drop's icon when it is an upgrade for your current spec: in the drop table, the compact card and the drop's card. Only a drop whose trade estimate is Yes or Likely glows."], at)
    local GO = G.offSpec or {}   -- nil on WoW Forever, whose off-spec rows are not registered
    bool("glow.offSpec.enabled", GO.enabled, L["Off-spec glow"],
        L["Glow a drop's icon when your current spec can't use it but another of your specs gains from it: in the drop table, the compact card and the drop's card. Only a drop whose trade estimate is Yes or Likely glows."],
        with(at, { clients = GLOW_CLIENTS.offSpec }))
    pick("glow.main.type", G.main.type, GLOW_STYLES, L["Main spec style"],
        L["How the main spec glow looks."], with(at, { disabledIf = off("main"), needs = NEEDS.main }))
    pick("glow.offSpec.type", GO.type, GLOW_STYLES, L["Off-spec style"],
        L["How the off-spec glow looks."], with(at, { disabledIf = off("offSpec"), needs = NEEDS.offSpec, clients = GLOW_CLIENTS.offSpec }))
    -- Main spec left, off-spec right on every line, the colors too (feedback-21 H6, the owner's
    -- choice): the two swatches share a line and their Use class color companions the next,
    --     [Main spec color]             | [Off-spec color]
    --     [Use class color (main spec)] | [Use class color (off-spec)]
    -- so each companion sits BELOW its swatch, not immediately to its right: a documented deviation
    -- from options-ui-§17 (docs/ARCHITECTURE.md -> Documented deviations). `startsLine` on each
    -- left-column row keeps a line from shifting by one, written out here because this file loads
    -- before the Options instance exists.
    -- PLAYER-SCOPED: the glow says a drop is an upgrade for you, whoever looted it. Never dimmed,
    -- even while the glow is off: a color and its companion carry no `disabledIf` (anti-pattern
    -- #74, the swatch's alpha is read under either mode).
    local CLASS_COLOR = {
        main    = { L["Use class color (main spec)"],
                    L["Glow in your class color instead of Main spec color, the swatch above. The swatch's alpha still applies."] },
        offSpec = { L["Use class color (off-spec)"],
                    L["Glow in your class color instead of Off-spec color, the swatch above. The swatch's alpha still applies."] },
    }
    for i, key in ipairs(GLOWS) do
        add{ path = "glow." .. key .. ".color", type = "color", default = G[key].color, hasAlpha = true,
             label = i == 1 and L["Main spec color"] or L["Off-spec color"],
             tooltip = L["The glow's color. Its alpha makes the glow fainter. Not read while Use the skin's color is on, or while Use class color is on, except for its opacity, which then applies."],
             validate = isColor, startsLine = i == 1 or nil, classColorSource = "player",
             -- It starts on the skin's color, so its default sentence says that (options-ui-§32).
             defaultSkin = function() return G[key].colorFromSkin == true and "color" or nil end,
             page = at.page, group = at.group, subgroup = at.subgroup, onChange = refreshGlow, clients = GLOW_CLIENTS[key] }
    end
    for i, key in ipairs(GLOWS) do
        bool("glow." .. key .. ".useClassColor", G[key].useClassColor, CLASS_COLOR[key][1], CLASS_COLOR[key][2],
            with(at, { classColorSource = "player", startsLine = i == 1 or nil, clients = GLOW_CLIENTS[key] }))
    end
    -- The skin's companions (FS-DW-FLIP, cause D5): the same two columns, one line down. No
    -- `disabledIf`, as for the swatch above. Use class color comes first.
    local FROM_SKIN = {
        main    = { L["Use the skin's color (main spec)"],
                    L["Glow in the skin's color for the main spec. Main spec color, the swatch above, is not read while this is on. Use class color comes first."] },
        offSpec = { L["Use the skin's color (off-spec)"],
                    L["Glow in the skin's color for the off-spec. Off-spec color, the swatch above, is not read while this is on. Use class color comes first."] },
    }
    for i, key in ipairs(GLOWS) do
        bool("glow." .. key .. ".colorFromSkin", G[key].colorFromSkin, FROM_SKIN[key][1], FROM_SKIN[key][2],
            with(at, { startsLine = i == 1 or nil, clients = GLOW_CLIENTS[key] }))
    end
    -- A style's section is drawn only while EITHER glow's style selects it (DW-04, owner ruling D-17,
    -- image-40/41; LibKa0s OptionsSwitch minor 1's `shownWhen = { any = ... }`): both rows of every
    -- main | off-spec pair carry the same OR switch, so the pairing never breaks. It follows the
    -- style alone, never the on/off box: a glow turned off still opens its section, dimmed by
    -- knobOff, which also keeps dimming the column whose glow is in the other style. The Offset
    -- rows serve three styles and are not one style's section (D-17 names the four), so they keep
    -- the dimming alone. The hidden rows stay schema rows: `/dw set` and Defaults still reach them.
    local function chosen(styles)
        local list = {}
        for style in pairs(styles) do list[#list + 1] = style end
        table.sort(list)
        local any = {}
        for _, key in ipairs(GLOWS) do
            if NS.Compat.ForClient(GLOW_CLIENTS[key]) then any[#any + 1] = { path = "glow." .. key .. ".type", equals = list } end
        end
        return { any = any }
    end
    for _, knob in ipairs(GLOW_KNOBS) do
        local switch = knob.heading ~= L["Offset"] and chosen(knob.styles) or nil
        for i, key in ipairs(GLOWS) do
            local path = "glow." .. key .. "." .. knob.key
            local extra = with(at, { subgroup = knob.heading, disabledIf = knobOff(key, knob.styles),
                                     zeroText = knob.zeroText, needs = NEEDS[key], shownWhen = switch, clients = GLOW_CLIENTS[key] })
            if knob.kind == "bool" then
                bool(path, G[key][knob.key], knob.labels[i], knob.tip, extra)
            else
                slider(path, G[key][knob.key], knob.min, knob.max, knob.step, knob.labels[i], knob.tip, extra)
            end
        end
    end
end

-- ── Window › Icons (feedback-21 G11): every item icon's look ────────────────────────────────

-- The zoom, KickCD's shape (cropped off each side, to 0.25); 0.1 the default (feedback-21 H6) trims
-- the edge baked into most item icons. It starts at Core's ICON_CROP, 0.08 (skinning-§11, the
-- owner's R11): game icon art is never drawn looser, and a stored value under it draws at it
-- (modules/IconStyle.lua). The tab's Border block is composed (settings/ComposedRows.lua) and follows it.
local function icons()
    slider("icons.zoom", P.icons.zoom, NS.ICON_CROP, 0.25, 0.01, L["Icon zoom"],
        L["Crop each item icon's edges: 0.08 trims the dark edge baked into most item icons, 0.25 crops a quarter off each side."],
        { page = "window", group = L["Icons"], subgroup = L["Zoom"], onChange = refreshIcons })
end

-- ── Comparison › Scoring › Role (Forever port design §11.4): the role you play, WoW Forever alone ─
--
-- Saved per character in `db.char.role` through LibKa0s Role.SetOverride (settings/Schema.lua's
-- CHAR closure row); Automatic is Role.Resolve's ladder. On a Druid it decides the Feral scale
-- (Pawn 2 or 3), which is what a Feral tank whose group role reads none needs to correct. Retail
-- never reads the role, so the row is not registered there (clients-§4). Its tooltip names what
-- Automatic answers now: RefreshRoleTooltip rewrites it each time the Comparison page draws, a tab
-- click included (settings/Pages.lua). General › Role until the settings rework of 2026-12-09, which
-- put it beside the Feral scale it picks between. Its group is the library's Scoring string, the
-- same L key VS.Rows reads, so it joins that tab rather than opening a second; the page's Defaults
-- keeps it (settings/Schema.lua's resetExempt), as no reset reached it on General.

local ROLE_CHOICES = choices{
    "auto", L["Automatic"], "tank", L["Tank"], "healer", L["Healer"], "damage", L["Damage"],
}
local ROLE_NAME = { TANK = L["Tank"], HEALER = L["Healer"], DAMAGER = L["Damage"] }
local ROLE_TIP = L["The role your gear is judged for, saved for this character. On a Druid it picks the Feral scale: the cat's for Damage, the bear's for Tank. Automatic takes the role your group gave you, else your talents."]

-- Where Automatic's answer came from, in words (LibKa0s Role.Resolve's `source` and `detail`).
local function roleSource(source, detail)
    if source == "assigned" then return L["the role your group gave you"] end
    if source == "talents" then
        return detail and L["your talents (%s)"]:format(detail) or L["your talents"]
    end
    if source == "spec" then
        return detail and L["your specialization (%s)"]:format(detail) or L["your specialization"]
    end
    if source == "saved" then return L["the last role it found"] end
    return nil
end

--- The Role row's tooltip with what Automatic answers now and its source (NS.Compat.AutomaticRole).
--- A no-op where the row is not registered (Retail).
function Settings.RefreshRoleTooltip()
    local row = NS.SchemaRuntime.FindRow(Settings.ROLE_PATH)
    if not row then return end
    local role, source, detail = NS.Compat.AutomaticRole()
    local why = roleSource(source, detail)
    local now = (ROLE_NAME[role] and why) and L["Automatic now picks %s: %s."]:format(ROLE_NAME[role], why)
        or L["Automatic has no answer yet."]
    row.tooltip = ROLE_TIP .. "\n\n" .. now
end

local function role()
    local row = pick(Settings.ROLE_PATH, NS.C.ROLE_DEFAULT, ROLE_CHOICES, L["Role"], ROLE_TIP,
        { page = "comparison", group = L["Scoring"], clients = { "forever" } })
    Settings.StampClosureRows({ row })
end

-- ── General › Simulator (feedback-2 spec §8): the simulator's pace ─────────────────────────────
--
-- Its own one-row tab: General holds nothing else schema-drawn (Master controls, Skin, Keybindings),
-- the case options-ui-§13 and §21 allow since v2.129.0.

local function simulation()
    local SC = NS.SimScenario
    slider("sim.stepDelay", P.sim.stepDelay, SC.STEP_DELAY_MIN, SC.STEP_DELAY_MAX, SC.STEP_DELAY_STEP,
        L["Simulation step delay (seconds)"],
        L["Paces /dw sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step."],
        { page = "general", group = L["Simulator"], validate = SC.ValidStepDelay })
end

-- ── General › Skin (skinning-§2/§3): the skin this addon wears ──────────────────────────────
--
-- Per addon, per profile. The tab is the library's O.AppearanceTab (settings/Panel.lua), which
-- draws every row below as its own choice grids, check boxes and dropdowns, so each row carries
-- `skipRender`; they stay schema rows so the defaults resolve, the global reset reaches them, and
-- `/dw get|set skin.skin` validates against `values`. Their group is "Appearance", the library
-- tab's key, so the tab takes the group's place in the strip: after Simulator, before Keybindings.
--
-- Each onChange moves ONLY its own half (core/SkinSetup.lua says why): the tab and another addon's
-- "Copy to every Ka0s addon" call Skin:SetChoice before they write, so the write is a no-op, and a
-- bare `/dw set` still repaints. Nothing here sends SettingsChanged.
local SKIN_GROUP = "Appearance"

local function isString(v) return type(v) == "string" end

local function skin()
    local at = { page = "general", group = SKIN_GROUP, skipRender = true }
    pick("skin.source", P.skin.source, NS.SKIN_SOURCE_OPTIONS, L["Skin source"],
        L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."],
        with(at, { onChange = function(v) NS.ApplySkinChoice(v, nil) end }))
    pick("skin.skin", P.skin.skin, NS.SKIN_OPTIONS, L["Skin"],
        L["The Ka0s skin this addon wears. Changes every window and panel right away."],
        with(at, { onChange = function(v) NS.ApplySkinChoice(nil, v) end }))
    -- The Scope's two exceptions, drawn by the same tab as check boxes.
    bool("skin.ignorePanel", P.skin.ignorePanel, L["Ignore settings panel"],
        L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."],
        with(at, { onChange = function(v) NS.ApplySkinIgnore(v, nil) end }))
    bool("skin.ignoreFonts", P.skin.ignoreFonts, L["Ignore fonts"],
        L["Keep every font in this addon as the game draws it. The skin still colors the text."],
        with(at, { onChange = function(v) NS.ApplySkinIgnore(nil, v) end }))
    -- The Font and texture section's two overrides, drawn by the same tab as dropdowns of
    -- LibSharedMedia keys; "" is the skin's own. Free text rather than a `values` list: a media pack
    -- may register its keys after this file loads, and `/dw set` takes any key.
    add(with(at, { path = "skin.font", type = "string", default = P.skin.font, label = L["Font"],
        tooltip = L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."],
        validate = isString, onChange = function(v) NS.ApplySkinOverride(v, nil) end }))
    add(with(at, { path = "skin.texture", type = "string", default = P.skin.texture, label = L["Texture"],
        tooltip = L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."],
        validate = isString, onChange = function(v) NS.ApplySkinOverride(nil, v) end }))
    -- The Font outline (LibKa0s-Skin-1.0 minor 9, ruling D-06), drawn by the same tab as its "Font
    -- outline" dropdown: where the skin outlines this addon's text. The library's three modes, in
    -- its order; `/dw set skin.outline` validates against them.
    pick("skin.outline", P.skin.outline, NS.SKIN_OUTLINE_OPTIONS, L["Font outline"],
        L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. The window, the cards and the toast are window text."],
        with(at, { onChange = function(v) NS.ApplySkinOutline(v) end }))
    -- The first-run skin picker's memory: set when the picker closes, so it shows once per
    -- profile (O3). Drawn by nothing; a reset puts it back to false.
    bool("skin.pickerSeen", P.skin.pickerSeen, L["Skin picker seen"],
        L["Whether the first-run skin picker was closed on this profile."], at)
end

simulation()
skin()
situations()
feed()
comparison()
role()   -- after comparison(): it joins the library's Scoring tab, last
messages()
window()
icons()
toast()
glow()

NS.SchemaRuntime.AddRows(Rows)
