-- tests/test_card_styles.lua — the compact cards' Card style (DW-9, issue #9; the owner's ruling of
-- 2026-12-13): Detailed (the cards as they were, the default), Two lines, Three lines and Four lines
-- with no numbers. First the pure reshape (NS.CompactCards.Styled and Plain: what each style says,
-- and that every piece it leaves out is still in a tooltip), then the cards drawn headless on both
-- tabs (their height, where the halves sit, what is hidden), then Window › Layout › Cards' live
-- preview on the settings page.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local LINK = "|cffa335ee|Hitem:212::|h[Vile Vial of Volatile Venom]|h|r"
local OLD1 = "|cffa335ee|Hitem:300::|h[Old Vial]|h|r"
local OLD2 = "|cffa335ee|Hitem:301::|h[Older Vial]|h|r"
local YOKE = "|cffa335ee|Hitem:230::|h[Yoke of the Charging Bear]|h|r"

local NONE = {}
local NOW = 100

local function with(d, over)
    for k, v in pairs(over or {}) do
        if v == NONE then d[k] = nil else d[k] = v end
    end
    return d
end

-- test_compact_cards' spec drop: a trinket Lysandra looted, a downgrade for you (you wear 321 and
-- 308), unusable for her, likely tradeable, inspected two minutes before NOW.
local function groupDrop(over)
    return with({
        id = 7, at = 90, link = LINK, isMine = false, sources = { chat = 1 },
        looter = { name = "Lysandra-Realm", guid = "Player-1-0000000L", classFile = "MAGE" },
        facts = { ilvl = 295, equipLoc = "INVTYPE_TRINKET", quality = 4 },
        me = { verdict = "downgrade", ilvlDelta = -13, either = true, reasons = {} },
        them = { verdict = "cantUse", reasons = { { key = "classRestricted" } } },
        trade = { state = "likely", reasonKey = "notUpgrade", args = { 295, 298 }, basis = "inspect", age = 120 },
        inspect = { status = "fresh", at = NOW - 120 },
    }, over)
end

local MY_GEAR = { [13] = { link = OLD1, ilvl = 321 }, [14] = { link = OLD2, ilvl = 308 } }
local HER_GEAR = { [13] = { link = OLD1, ilvl = 298 }, [14] = { link = OLD2, ilvl = 296 } }

local function groupCtx() return { now = NOW, equipped = MY_GEAR, gear = HER_GEAR, ownRealm = "Realm" } end

local function has(tip, words) return T.tipPlainJoined(tip):find(words, 1, true) ~= nil end

-- Plate legs: an armor type the four-line style keeps and the three-line style merges with the slot.
local function plateLegs(NS)
    local K = NS.Constants
    return { ilvl = 295, equipLoc = "INVTYPE_LEGS", quality = 4, classID = K.ITEM_CLASS.ARMOR,
        subClassID = K.ARMOR_SUBCLASS.PLATE }
end

-- ── pure ────────────────────────────────────────────────────────────────────────────────────

test("card styles: four styles, Detailed first; anything else reads Detailed; each style's line count", function()
    local C = T.newAddon().CompactCards
    assertEqual(table.concat(C.STYLES, ","), "detailed,two,three,four")
    assertEqual(C.Style(nil), "detailed"); assertEqual(C.Style("huge"), "detailed"); assertEqual(C.Style("three"), "three")
    assertEqual(C.Lines("detailed"), 4); assertEqual(C.Lines("two"), 2); assertEqual(C.Lines("three"), 3)
    assertEqual(C.Lines("four"), 4); assertEqual(C.Lines("bogus"), 4)
end)

test("card styles: the stored default is Detailed, and the seam refuses a style that is not one of the four", function()
    local NS = T.newAddon()
    local row = NS.SchemaRuntime.FindRow("window.cardStyle")
    assertTrue(row ~= nil, "a schema row")
    assertEqual(row.default, "detailed"); assertEqual(row.page, "window"); assertEqual(row.subgroup, "Cards")
    local values = {}
    for i, v in ipairs(row.values) do values[i] = v.value end
    assertEqual(table.concat(values, ","), "detailed,two,three,four", "the owner's four, in order")
    assertFalse(row.validate("huge")); assertTrue(row.validate("four"))
end)

test("card styles: Detailed is the card itself, its four lines unchanged", function()
    local C = T.newAddon().CompactCards
    local card = C.Group(groupDrop(), groupCtx())
    assertTrue(C.Styled(card, "detailed") == card, "no copy in the default style")
    local a, b = C.Plain(card), C.Plain(card, "detailed")
    assertEqual(#b, 4)
    for i = 1, 4 do assertEqual(b[i], a[i]) end
    assertEqual(b[4], "You 321 ▼26 / 308 ▼13  Them 298/296 ⊘ Can't use")
end)

test("card styles: Two lines says the item, then the looter, your verdict and Trade in words, and the action", function()
    local C = T.newAddon().CompactCards
    local card = C.Group(groupDrop(), groupCtx())
    local lines = C.Plain(card, "two")
    assertEqual(#lines, 2)
    assertEqual(lines[1], "295 Vile Vial of Volatile Venom (2m)")
    assertEqual(lines[2], "Lysandra  ▼ Downgrade  ↔ Likely  No action")
    local v = C.Styled(card, "two")
    assertTrue(v.slot == nil and v.armorType == nil and v.them == nil, "slot, type and Them are not drawn")
    assertEqual(v.you.tone, card.you.tone, "your verdict's own tone"); assertEqual(v.trade.tone, card.trade.tone)
    -- red under: a number a lighter card leaves out that no tooltip keeps
    assertTrue(has(v.you.tip, "308"), "your worn levels in your verdict's tooltip")
    assertTrue(has(v.you.tip, "For Lysandra"), "Them's tooltip folded under yours")
    assertTrue(has(v.looter.tip, "Trinket"), "the slot in the looter's tooltip")
    assertTrue(has(v.trade.tip, "Trade: Likely"), "Trade's own tooltip")
    assertEqual(#card.looter.tip < #v.looter.tip, true, "the card's own tooltip is not changed")
end)

test("card styles: Three lines merges slot and type, and keeps your difference beside Trade's word", function()
    local NS = T.newAddon()
    local C = NS.CompactCards
    local lines = C.Plain(C.Group(groupDrop(), groupCtx()), "three")
    assertEqual(#lines, 3)
    assertEqual(lines[2], "Lysandra · Trinket  No action", "a trinket's slot alone")
    assertEqual(lines[3], "You ▼13  Trade Likely", "the verdict's own difference, no worn level")
    local legs = C.Group(groupDrop({ facts = plateLegs(NS), me = { verdict = "upgrade", ilvlDelta = 9, reasons = {} } }),
        groupCtx())
    local v = C.Styled(legs, "three")
    assertEqual(C.Plain(legs, "three")[2], "Lysandra · Plate legs  Ask", "an upgrade for you: Ask")
    assertTrue(has(v.slot.tip, "Plate"), "the type's tooltip under the slot's")
    assertTrue(has(v.you.tip, "For Lysandra"), "Them folded into your verdict's tooltip")
    local cant = C.Group(groupDrop({ me = { verdict = "cantUse", reasons = {} } }), groupCtx())
    assertEqual(C.Plain(cant, "three")[3], "You ⊘ Can't use  Trade Can't use", "a worded verdict keeps ⊘")
end)

test("card styles: Four lines has today's shape with words for numbers, an armor type alone on line 2", function()
    local NS = T.newAddon()
    local C = NS.CompactCards
    local card = C.Group(groupDrop(), groupCtx())
    local lines = C.Plain(card, "four")
    assertEqual(#lines, 4)
    assertEqual(lines[2], "Lysandra  No action", "a trinket: no slot, and no type that is not an armor type")
    assertEqual(lines[3], "Trade Likely", "the estimate's word, no reason")
    assertEqual(lines[4], "You ▼ Downgrade  Them ⊘ Can't use")
    local v = C.Styled(card, "four")
    assertTrue(has(v.looter.tip, "Trinket"), "the slot in the looter's tooltip")
    assertTrue(has(v.you.tip, "308"), "your verdict's tooltip keeps the numbers")
    assertTrue(has(v.trade.tip, "Reason: Not their upgrade"), "Trade's short reason in its tooltip")
    local legs = C.Group(groupDrop({ facts = plateLegs(NS), them = { verdict = "upgrade", ilvlDelta = 24, reasons = {} } }),
        groupCtx())
    assertEqual(C.Plain(legs, "four")[2], "Lysandra · Plate  No action")
    assertEqual(C.Plain(legs, "four")[4], "You ▼ Downgrade  Them ▲ Upgrade")
end)

test("card styles: your own drop's Them reads ▲ Upgrade while it upgrades someone, its word otherwise", function()
    local C = T.newAddon().CompactCards
    local me = { name = "Me-Realm", classFile = "PALADIN" }
    local card = C.Group(groupDrop({ isMine = true, them = NONE, looter = me }), groupCtx())
    assertEqual(C.Plain(card, "four")[4], "You ▼ Downgrade  Them No upgrades")
    local half = C.WordHalf("Them", { text = "Upgrade for 2", tone = "good", upgrades = 2, tip = { "Them" } })
    assertEqual(half.glyph .. " " .. half.text, "▲ Upgrade")
    local unread = C.WordHalf("Them", { level = "range", levelTone = "muted", text = "", tone = "muted", tip = {} })
    assertEqual(unread.text, "range", "a verdict the gear part explains reads that word")
end)

-- ── the History card ────────────────────────────────────────────────────────────────────────

local function fakeDate(fmt, at)
    local h, m = math.floor(at / 3600) % 24, math.floor(at / 60) % 60
    local day = 11 - math.floor((1000000 - at) / 86400)
    return (fmt:gsub("%%H", ("%02d"):format(h)):gsub("%%M", ("%02d"):format(m)):gsub("%%b", "Oct")
        :gsub("%%d", ("%02d"):format(day)):gsub("%%Y", "2026"):gsub("%%m", "10"))
end

local function historyCard(NS)
    local e = { itemLink = YOKE, at = 1000000 - 120, looter = "Sàmple-Mock Haven", class = "DRUID", isMine = false,
        ilvl = 311, equipLoc = "INVTYPE_NECK", quality = 4, outcome = "seen",
        me = { verdict = "downgrade", ilvlDelta = -4, reasons = {} },
        them = { verdict = "sidegrade", ilvlDelta = 0, reasons = {} },
        trade = { state = "likely", reasonKey = "notUpgrade", args = {} } }
    return NS.CompactCards.History(NS.WindowHistory.AsDrop(e, 1), { nowEpoch = 1000000, dateFn = fakeDate })
end

test("card styles: the History card in each style; on two lines its time folds into the outcome's tooltip", function()
    local NS = T.newAddon()
    local C = NS.CompactCards
    local card = historyCard(NS)
    local clock = fakeDate("%H:%M", 1000000 - 120)
    local two = C.Plain(card, "two")
    assertEqual(#two, 2)
    assertEqual(two[1], "311 Yoke of the Charging Bear")
    assertEqual(two[2], "Sàmple  ▼ Downgrade  ↔ Likely  Seen")
    local v = C.Styled(card, "two")
    assertTrue(v.time == nil, "no time on a two-line card")
    assertTrue(has(v.outcome.tip, clock), "the time in the outcome's tooltip")
    local three = C.Plain(card, "three")
    assertEqual(three[2], "Sàmple · Neck  Seen"); assertEqual(three[3], "You ▼4  Trade Likely  " .. clock)
    local four = C.Plain(card, "four")
    assertEqual(four[2], "Sàmple  Seen"); assertEqual(four[3], "Trade Likely  " .. clock)
    assertEqual(four[4], "You ▼ Downgrade  Them ≈ Sidegrade")
end)

-- ── the cards drawn ─────────────────────────────────────────────────────────────────────────

local HEAD = "|cffa335ee|Hitem:212::|h[Crown of Roaring Storms]|h|r"

local function drop(over)
    return with({
        id = 1, at = 100, link = HEAD, isMine = false, sources = { chat = 1 },
        looter = { name = "Seta-Otherrealm", guid = "Player-1-0000000A", classFile = "PRIEST" },
        facts = { ilvl = 311, equipLoc = "INVTYPE_HEAD", quality = 4 },
        me = { verdict = "upgrade", ilvlDelta = 19, reasons = {}, baseline = { link = OLD1, ilvl = 292 } },
        them = { verdict = "downgrade", ilvlDelta = -13, reasons = {} },
        trade = { state = "likely", reasonKey = "notUpgrade", args = { 311, 324 }, basis = "inspect", age = 40 },
        inspect = { status = "fresh", at = 60 },
    }, over)
end

local GROUP = { key = "enc:3", label = "Commander Ri'mok", kind = "encounter", situation = "dungeon", at = 90, drops = { 1 } }

-- The Drops tab in the compact layout, one card, in `style`.
local function shown(style)
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.__now = 100
    m.normalizedRealm = "Testrealm"
    local d = drop()
    NS.LootFeed.Groups = function() return { GROUP } end
    NS.LootFeed.Get = function(id) return id == 1 and d or nil end
    NS.LootFeed.Drops = function() return { d } end
    if style then assertTrue(NS.SchemaRuntime.Set("window.cardStyle", style)) end
    NS.WindowFilterBar.Set("group", "view", "all")
    NS.SetWindowMode("compact")
    NS.ShowWindow()
    return NS, NS.WindowGroup.Drawn().rows[1]
end

local function textOf(region) return region and region:GetText() end
local function plain(s) return (tostring(s):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end

test("card styles drawn: a two-line card is 36 pixels, one-line button on line 2, You and Trade after the looter", function()
    local NS, card = shown("two")
    local CG, c = NS.CompactGroup, card.cells
    local m = CG.Metrics(nil, 2)
    assertEqual(m.height, 36); assertEqual(card:GetHeight(), 36)
    assertEqual(card.view.style, "two"); assertEqual(card.model.kind, "group", "the full card stays the model")
    assertEqual(card.ask:GetHeight(), m.line, "the button one line tall")
    assertEqual(select(5, card.ask:GetPoint(1)), CG.LineY(m, 2), "on line 2")
    assertEqual(textOf(c.slot.text), ""); assertEqual(textOf(c.armorType.text), "")
    assertFalse(c.slot.hit:IsShown()); assertFalse(c.armorType.hit:IsShown())
    assertEqual(textOf(c.you.glyph) .. " " .. textOf(c.you.text), "▲ Upgrade"); assertEqual(textOf(c.you.level), "")
    assertEqual(textOf(c.youLabel.text), "")
    assertEqual(c.youLabel.text.__points[1][2], c.armorType.text, "after line 2's last piece")
    assertEqual(textOf(c.trade.glyph) .. " " .. plain(textOf(c.trade.text)), "↔ Likely")
    assertEqual(textOf(c.themLabel.text), ""); assertEqual(textOf(c.them.text), "")
    assertFalse(c.them.hit:IsShown(), "Them is not drawn")
end)

test("card styles drawn: a three-line card is 50 pixels, You on line 3 and Trade after it; Them not drawn", function()
    local NS, card = shown("three")
    local CG, c = NS.CompactGroup, card.cells
    local m = CG.Metrics(nil, 3)
    assertEqual(card:GetHeight(), 50)
    assertEqual(card.ask:GetHeight(), 2 * m.line, "the button spans lines 2 and 3 as on today's card")
    assertEqual(plain(textOf(c.slot.text)), "· Head"); assertEqual(textOf(c.armorType.text), "")
    local p = c.youLabel.text.__points[1]
    assertEqual(p[2], card); assertEqual(p[5], CG.LineY(m, 3))
    assertEqual(c.tradeLabel.text.__points[1][2], c.you.text)
    assertEqual(textOf(c.you.glyph) .. textOf(c.you.text), "▲19")
    assertEqual(plain(textOf(c.trade.text)), "Likely")
    assertFalse(c.them.hit:IsShown())
end)

test("card styles drawn: a four-line card keeps today's height, with words for the numbers", function()
    local _, card = shown("four")
    local c = card.cells
    assertEqual(card:GetHeight(), 64)
    assertEqual(textOf(c.you.level), "", "no worn level")
    assertEqual(textOf(c.you.text), "Upgrade"); assertEqual(textOf(c.them.text), "Downgrade")
    assertEqual(textOf(c.themLabel.text), "Them"); assertTrue(c.them.hit:IsShown())
    assertEqual(plain(textOf(c.trade.text)), "Likely", "no reason after the word")
    assertEqual(textOf(c.slot.text), "", "a head piece of no armor type: neither slot nor type")
end)

test("card styles drawn: switching back to Detailed puts every piece back", function()
    local NS = shown("two")
    assertTrue(NS.SchemaRuntime.Set("window.cardStyle", "detailed"))
    NS.Window.Refresh()
    local card = NS.WindowGroup.Drawn().rows[1]
    local c = card.cells
    assertEqual(card:GetHeight(), 64)
    assertEqual(plain(textOf(c.slot.text)), "· Head"); assertTrue(c.slot.hit:IsShown())
    assertEqual(textOf(c.themLabel.text), "Them"); assertTrue(c.them.hit:IsShown())
    assertEqual(textOf(c.youLabel.text), "You")
    assertEqual(textOf(c.you.glyph) .. textOf(c.you.text), "▲19")
    assertEqual(c.youLabel.text.__points[1][2], c.tradeLabel.text, "You back under Trade")
end)

test("card styles drawn: the History tab's cards take the style; a two-line card draws no time", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.normalizedRealm = "Testrealm"
    local now = m.time()
    local hist = NS.History.Store()
    hist.groups = { { key = "new", label = "Boss New", kind = "encounter", situation = "dungeon", at = now - 120, drops = {
        { itemLink = YOKE, at = now - 120, looter = "Brakk-Testrealm", class = "WARRIOR", isMine = false, ilvl = 610,
          equipLoc = "INVTYPE_NECK", quality = 4, outcome = "asked",
          me = { verdict = "downgrade", ilvlDelta = -4, reasons = {} },
          them = { verdict = "sidegrade", ilvlDelta = 0, reasons = {} },
          trade = { state = "likely", reasonKey = "notUpgrade", args = {} } } } } }
    assertTrue(NS.SchemaRuntime.Set("window.cardStyle", "two"))
    NS.SetWindowMode("compact")
    NS.ShowWindow()
    NS.Window.SelectTab("history")
    local card = NS.WindowHistory.Drawn().rows[1]
    local c = card.cells
    assertEqual(card:GetHeight(), 36)
    assertEqual(textOf(c.time.text), ""); assertFalse(c.time.hit:IsShown())
    assertEqual(textOf(c.outcome.text), "Asked")
    local tp = c.trade.text.__points[2]
    assertEqual(tp[1], "RIGHT"); assertEqual(tp[2], c.outcome.text, "Trade cut before the outcome")
end)

-- ── the settings page's preview ─────────────────────────────────────────────────────────────

-- The page shown; its panel marked as the mock's window tree, so the preview's frames (built on the
-- first render) record their geometry and text as the window's do.
local function openWindowPage(NS)
    local ctx = NS.addon.Settings.Helpers.__panelFor("window")
    ctx.panel.__dwTree = true
    ctx.panel:Show()
    ctx.panel:__fire("OnShow")
    assertEqual(ctx.activeTab, "Layout")
    return ctx
end

test("card preview: Layout › Cards draws two sample drops as compact cards in the stored style", function()
    local NS = T.enableAddon{ skin = "ka0s" }
    local ctx = openWindowPage(NS)
    local t = ctx.dwCardPreview
    assertTrue(t ~= nil, "the preview is built")
    assertTrue(t.host:IsShown())
    assertEqual(#t.cards, 2)
    assertEqual(t.cards[1]:GetHeight(), 64); assertEqual(t.cards[1].view, t.cards[1].model, "Detailed")
    assertEqual(t.cards[1]:GetWidth(), NS.addon.Settings.PageEditors.PREVIEW_W)
    local want = NS.addon.Settings.Editors.CardPreviewDrops(0, {})   -- the library's crowd (TS-1)
    assertEqual(textOf(t.cards[1].cells.looter.text), want[1].looter.name)
    assertEqual(textOf(t.cards[2].cells.looter.text), want[2].looter.name)
    -- red under: a preview that keeps drawing the style it was built in
    assertTrue(NS.SchemaRuntime.Set("window.cardStyle", "two"))
    assertEqual(t.cards[1]:GetHeight(), 36, "repainted at once in the new style")
    assertEqual(t.cards[1].view.style, "two")
    assertEqual(t.height, 2 * (36 + NS.CompactGroup.GAP), "the placeholder takes both cards' height")
end)

test("card preview: a click on a preview card, its item or its button does nothing", function()
    local NS = T.enableAddon{ skin = "ka0s" }
    local t = openWindowPage(NS).dwCardPreview
    local card = t.cards[1]
    assertTrue(card:GetScript("OnClick") == nil)
    assertTrue(card.ask:GetScript("OnClick") == nil, "never an ask from the settings page")
    assertTrue(card.icon:GetScript("OnClick") == nil)
    assertTrue(card.onPiece == nil)
end)

test("card preview: the sample drops are a ring upgrade likely tradeable and plate legs that can't be traded", function()
    local NS = T.newAddon()
    local E = NS.addon.Settings.Editors
    local drops = E.CardPreviewDrops(500, {})
    assertEqual(#drops, 2)
    assertEqual(drops[1].me.verdict, "upgrade"); assertEqual(drops[1].trade.state, "likely")
    assertEqual(drops[2].me.verdict, "downgrade"); assertEqual(drops[2].trade.state, "no")
    assertTrue(drops[1].test and drops[2].test, "test mode's shape: their own inspect and worn gear")
    assertEqual(drops[1].sample.name, "Signet of the Hidden Door", "the mockup's item when nothing is worn")
    assertEqual(drops[1].link, nil, "a sample names no item: no link (TS-2)")
    assertEqual(drops[2].sample.name, "Greaves of Quiet Water"); assertEqual(drops[2].link, nil)
    local worn = { [11] = { link = OLD1, ilvl = 300 }, [7] = { link = OLD2, ilvl = 280 } }
    drops = E.CardPreviewDrops(500, worn)
    assertEqual(drops[1].link, OLD1); assertEqual(drops[1].facts.ilvl, 313, "your ring's level and 13")
    assertEqual(drops[2].link, OLD2); assertEqual(drops[2].facts.ilvl, 276)
    assertEqual(drops[1].sample, nil, "a worn item is no sample"); assertEqual(drops[2].sample, nil)
end)

-- The crowd row a preview looter's name is, in the client's identity shape (preview-mode, *Sample
-- characters*, rule 3): `First Surname` on WoW Forever, the one word on Retail.
local function crowdRowNamed(crowd, name)
    for _, row in ipairs(crowd) do
        local shaped = (T.forever and row.surname) and (row.name .. " " .. row.surname) or row.name
        if shaped == name then return row end
    end
    return nil
end

local PLATE = { WARRIOR = true, PALADIN = true, DEATHKNIGHT = true }

test("card preview: the two looters are the library's sample crowd, in the client's identity shape", function()
    -- red under: the literals Thrallgar and Lysaria (settings/Editors.lua's CardPreviewDrops before TS-1)
    local NS, _, m = T.newAddon()
    local E = NS.addon.Settings.Editors
    local Sim = m.LibStub("LibKa0s-Sim-1.0")
    local crowd = Sim.SampleCrowd(T.forever and "forever" or "retail", Sim.CROWD_MAX, 1)
    local drops = E.CardPreviewDrops(500, {})
    local ring = crowdRowNamed(crowd, drops[1].looter.name)
    local legs = crowdRowNamed(crowd, drops[2].looter.name)
    assertTrue(ring ~= nil, "the ring's looter is a crowd person: " .. tostring(drops[1].looter.name))
    assertTrue(legs ~= nil, "the legs' looter is a crowd person: " .. tostring(drops[2].looter.name))
    assertEqual(drops[1].looter.classFile, ring.classFile, "the ring's looter keeps the person's class")
    assertEqual(drops[2].looter.classFile, legs.classFile, "the legs' looter keeps the person's class")
    assertFalse(PLATE[ring.classFile] == true, "the ring's looter wears no plate")
    assertTrue(PLATE[legs.classFile] == true, "the plate legs are an upgrade for a plate wearer")
    if T.forever then
        assertTrue(drops[1].looter.name:find(" ", 1, true) ~= nil, "First Surname on WoW Forever")
    else
        assertTrue(drops[1].looter.name:find("[ %-]") == nil, "one word on Retail")
    end
    local again = E.CardPreviewDrops(900, {})
    assertEqual(again[1].looter.name, drops[1].looter.name, "deterministic: the crowd at seed 1")
    assertEqual(again[2].looter.name, drops[2].looter.name)
end)

test("card preview: without the library the cards name no looter", function()
    local NS, _, m = T.newAddon()
    local E = NS.addon.Settings.Editors
    local real = m.LibStub
    m.LibStub = function(major, silent)
        if major == "LibKa0s-Sim-1.0" then return nil end
        return real(major, silent)
    end
    local drops = E.CardPreviewDrops(500, {})
    m.LibStub = real
    assertEqual(drops[1].looter.name, nil, "never an invented person")
    assertEqual(drops[2].looter.name, nil)
end)

-- Every item `m` (the mock client) is asked about, from here on: each argument handed to a C_Item
-- member or an item global, and every game-tooltip setter (`m.tooltipSets`).
local function itemSpy(m)
    local asked = {}
    local function wrap(tbl, key)
        local real = tbl[key]
        tbl[key] = function(...)
            for i = 1, select("#", ...) do asked[#asked + 1] = (select(i, ...)) end
            return real(...)
        end
    end
    for key, fn in pairs(m.C_Item) do
        if type(fn) == "function" then wrap(m.C_Item, key) end
    end
    for _, key in ipairs({ "GetItemInfo", "GetItemInfoInstant", "GetItemIcon", "GetDetailedItemLevelInfo" }) do
        if type(m[key]) == "function" then wrap(m, key) end
    end
    m.tooltipSets = {}
    return asked
end

-- Whether `v` names the item id 0, the one no client holds.
local function namesItemZero(v)
    if v == 0 then return true end
    return type(v) == "string" and (v:find("item:0:", 1, true) ~= nil or v:find("item:0|", 1, true) ~= nil)
end

test("card preview: a slot you wear nothing in names no item id to the client", function()
    -- red under: the `|Hitem:0::…|h` fallback links (settings/Editors.lua's PREVIEW_RING and
    -- PREVIEW_LEGS before TS-2), which reach WG.SetItem's icon read and the item hover
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    NS.Gear.Snapshot = function() return { equipped = {} } end
    local asked = itemSpy(m)
    local t = openWindowPage(NS).dwCardPreview
    local ring, legs = t.cards[1], t.cards[2]
    for _, card in ipairs({ ring, legs }) do
        card.icon:__fire("OnEnter")
        card.icon:__fire("OnLeave")
        card.cells.item.hit:__fire("OnEnter")
        card.cells.item.hit:__fire("OnLeave")
    end
    for i, v in ipairs(asked) do
        assertFalse(namesItemZero(v), "asked about an invented id: " .. tostring(v) .. " (call " .. i .. ")")
    end
    assertEqual(#m.tooltipSets, 0, "no game tooltip setter is handed a sample: " .. table.concat(m.tooltipSets, ", "))
    -- still drawn: the sample's name in its quality color, a stock icon for the slot, a text tooltip
    assertEqual(textOf(ring.cells.item.text), "Signet of the Hidden Door")
    assertEqual(textOf(legs.cells.item.text), "Greaves of Quiet Water")
    assertEqual(ring.icon.art:GetTexture(), "Interface\\PaperDoll\\UI-PaperDoll-Slot-Finger")
    assertEqual(legs.icon.art:GetTexture(), "Interface\\PaperDoll\\UI-PaperDoll-Slot-Legs")
    assertTrue(ring.icon:IsShown() and legs.icon:IsShown(), "the item buttons still show")
    local drops = NS.addon.Settings.Editors.CardPreviewDrops(0, {})
    ring.icon:__fire("OnEnter")
    local lines = T.tipJoined(m.GameTooltip.__lines)
    assertTrue(lines:find("Signet of the Hidden Door", 1, true) ~= nil, "the tooltip names the sample: " .. lines)
    assertTrue(lines:find(tostring(drops[1].facts.ilvl), 1, true) ~= nil, "and its item level: " .. lines)
    ring.icon:__fire("OnLeave")
end)

-- red under: WindowGroup.SetItem's sample branch not setting `b.iconSrc` (IconStyle then crops the
-- slot picture at the player's zoom, cutting its frame: 03_SPEC 1.2, framed UI art stays whole)
test("card preview: the sample's paper-doll slot picture is drawn whole, at any Icon zoom", function()
    local NS = T.enableAddon{ skin = "ka0s" }
    NS.Gear.Snapshot = function() return { equipped = {} } end
    local t = openWindowPage(NS).dwCardPreview
    for _, card in ipairs({ t.cards[1], t.cards[2] }) do
        assertEqual(card.icon.iconSrc, card.icon.art:GetTexture(), "IconStyle reads the picture drawn")
        assertEqual(card.icon.iconZoom, 0, "a slot picture is never cropped")
        assertEqual(select(1, card.icon.art:GetTexCoord()), 0, "drawn whole")
    end
    assertTrue(NS.SchemaRuntime.Set("icons.zoom", 0.25))
    NS.IconStyle.Refresh()
    for _, card in ipairs({ t.cards[1], t.cards[2] }) do
        assertEqual(card.icon.iconZoom, 0, "the Icon zoom leaves it whole")
    end
end)

test("card preview: a slot you wear keeps your own item, its real tooltip and icon", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    NS.Gear.Snapshot = function()
        return { equipped = { [11] = { link = OLD1, ilvl = 300 }, [7] = { link = OLD2, ilvl = 280 } } }
    end
    local t = openWindowPage(NS).dwCardPreview
    m.tooltipSets = {}
    t.cards[1].icon:__fire("OnEnter")
    assertEqual(m.tooltipSets[1], "link:" .. OLD1, "your own ring's game tooltip")
    t.cards[1].icon:__fire("OnLeave")
    assertEqual(textOf(t.cards[1].cells.item.text), "Old Vial")
end)

test("card preview: on WoW Forever the legs' reason is the client's own rule, and with nothing worn the levels follow your gear", function()
    -- red under: Retail's constants (626, 640) and `reasonKey = "bonusRoll"` (settings/Editors.lua's
    -- CardPreviewDrops before TS-4 of docs/test-sim/2026-12-14)
    local NS = T.newAddon()
    local E = NS.addon.Settings.Editors
    local gear = { [1] = { link = OLD1, ilvl = 70 }, [5] = { link = OLD2, ilvl = 74 } }   -- head and chest
    local drops = E.CardPreviewDrops(500, gear)
    assertEqual(drops[1].facts.ilvl, 72 + 13, "the ring: your gear's average and 13")
    assertEqual(drops[2].facts.ilvl, 72 - 4, "the legs: your gear's average less 4")
    if T.forever then
        assertEqual(drops[2].trade.reasonKey, "soulbound", "WoW Forever's one rule, never a bonus roll")
    else
        assertEqual(drops[2].trade.reasonKey, "bonusRoll")
    end
    local bare = E.CardPreviewDrops(500, {})
    local want = T.forever and E.PREVIEW_LEVELS.forever or E.PREVIEW_LEVELS.retail
    assertEqual(bare[1].facts.ilvl, want.ring + 13, "a character wearing nothing: the client's own levels")
    assertEqual(bare[2].facts.ilvl, want.legs - 4)
    if not T.forever then
        assertEqual(bare[1].facts.ilvl, 639); assertEqual(bare[2].facts.ilvl, 636)
    end
    for _, d in ipairs(drops) do
        for _, worn in pairs(d.testInspect.gear) do assertTrue(worn.ilvl >= 1, "never a level under 1") end
    end
end)

-- ── test mode's samples in every style (docs/test-sim/2026-12-14 TS-5) ──────────────────────

test("card styles: test mode's every sample paints in each of the four styles, on Drops and History", function()
    -- red under: a style that stops drawing a field a test sample relies on (planted: CC.Styled
    -- answering nil for your own drop)
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.seedGearJournal()
    NS.SetTestMode(true)
    for _, g in ipairs(NS.LootFeed.Groups("test")) do NS.State.windowGroup.collapsed[g.key] = false end
    NS.SetWindowMode("compact")
    NS.ShowWindow()
    local CG, CC, WC = NS.CompactGroup, NS.CompactCards, NS.WindowCells
    local samples = NS.LootFeed.Drops("test")
    assertTrue(#samples > 20, "test mode's samples: " .. #samples)
    for _, style in ipairs(CC.STYLES) do
        assertTrue(NS.SchemaRuntime.Set("window.cardStyle", style))
        local h = CG.Metrics(NS.WindowRows.FontSize(NS.Setting("window.fontSize")), CC.STYLE_LINES[style]).height
        NS.Window.SelectTab("group")
        NS.Window.Refresh()
        local rows = NS.WindowGroup.Drawn().rows
        assertEqual(#rows, #samples, style .. ": every sample on Drops")
        for _, card in ipairs(rows) do
            local d = NS.LootFeed.Get(card.dropId)
            assertEqual(card:GetHeight(), h, style .. ": Drops card " .. tostring(card.dropId))
            assertEqual(card.view.style or "detailed", style, "Detailed draws the card itself")
            assertEqual(textOf(card.cells.item.text), WC.ItemName(d.link), style .. ": its name on line 1")
        end
        NS.Window.SelectTab("history")
        NS.Window.Refresh()
        local hrows = NS.WindowHistory.Drawn().rows
        assertTrue(#hrows > 0, style .. ": History draws test mode's groups")
        for i, card in ipairs(hrows) do
            assertEqual(card:GetHeight(), h, style .. ": History card " .. i)
            local name = textOf(card.cells.item.text)
            assertTrue(type(name) == "string" and name ~= "" and name ~= "?", style .. ": History card " .. i .. " named")
        end
    end
    NS.Window.SelectTab("group")
    NS.SetTestMode(false)
end)
