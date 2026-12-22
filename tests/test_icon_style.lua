-- tests/test_icon_style.lua — every item icon's look (feedback-21 G11, Window › Icons): the
-- defaults (feedback-21 H6: zoom 0.1, a Solid border 1 pixel thick in the skin's window outline, the
-- toast's in its HUD edge, R5-ICON; the Solid name registered
-- with LibSharedMedia and drawn without it), a stored zoom under Core's ICON_CROP drawing at 0.08
-- (R11) and a glyph drawn whole, the zoom's crop, the composed
-- border (the swatch, its Use class color companion with the player's class and the swatch's
-- alpha, the item quality color in its place), the repaint that changes nothing costing nothing, a
-- row's write and a profile switch restyling every button made so far, and the surfaces painted
-- headless (the Drops row and its Me icons, the detail card's header, the compact card, the toast).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local EPIC = "|cffa335ee|Hitem:212::|h[Crown of Roaring Storms]|h|r"
local RARE = "|cff0070dd|Hitem:213::|h[Band of Embers]|h|r"
local PLAIN = "|Hitem:214::|h[Uncolored Thing]|h"

local QUALITY_COLORS = { [3] = { r = 0, g = 0x70 / 255, b = 0xdd / 255 }, [4] = { r = 0xa3 / 255, g = 0x35 / 255, b = 0xee / 255 } }

-- An item button as NS.IconStyle sees it: `art`, its texture, counting the crops it is given.
local function fakeButton()
    local art = { crops = 0 }
    function art:SetTexCoord(...) self.crops = self.crops + 1; self.tc = { ... } end
    -- An item button's level, which the border frame is set relative to (frame-layering-§3), and its
    -- object type, as every client frame answers (LibKa0s-Core-1.0's PixelSize reads a frame's scale
    -- only from a frame).
    return { art = art, GetFrameLevel = function() return 5 end, GetObjectType = function() return "Button" end }
end

local function near(a, b) return math.abs(a - b) < 1e-6 end

local function sameColor(c, r, g, b, a)
    return type(c) == "table" and near(c[1], r) and near(c[2], g) and near(c[3], b) and (a == nil or near(c[4], a))
end

-- Every BackdropTemplate frame made from here on, recording what it is told to draw.
local function borderFrames(m)
    local made, create = {}, m.CreateFrame
    m.CreateFrame = function(kind, name, parent, template)
        local f = create(kind, name, parent, template)
        if template == "BackdropTemplate" then
            made[#made + 1] = f
            f.SetBackdrop = function(s, bd) s.drawn = bd end
            f.SetBackdropBorderColor = function(s, ...) s.edge = { ... } end
            f.Show = function(s) s.on = true end
            f.Hide = function(s) s.on = false end
        end
        return f
    end
    return made
end

-- ── one button ──────────────────────────────────────────────────────────────────────────────

test("icon style: by default an item icon is cropped 0.1 a side in a Solid icon.outline border 1 pixel thick", function()
    -- The skin's icon family, which the border follows by default, is 1 px in every skin since
    -- LibKa0s v1.85.0's R3-FIX; it was 2.
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    local IS, frames = NS.IconStyle, borderFrames(m)
    local b = fakeButton()
    IS.Apply(b, EPIC)
    assertTrue(near(b.art.tc[1], 0.1) and near(b.art.tc[2], 0.9) and near(b.art.tc[3], 0.1)
        and near(b.art.tc[4], 0.9), "0.1 cropped off each side (feedback-21 H6)")
    assertEqual(b.iconZoom, 0.1)
    assertEqual(#frames, 1, "the border's frame made at the first paint")
    assertEqual(frames[1].drawn.edgeFile, IS.SOLID_EDGE, "no LibSharedMedia here: Solid still draws the flat edge")
    assertEqual(frames[1].drawn.edgeSize, 1)
    -- A window's icon outline (R5-ICON): Ka0s Default's #4D4D57, not the HUD's black.
    assertTrue(sameColor(b.iconBorder, 0x4d / 255, 0x4d / 255, 0x57 / 255, 1), "icon.outline, opaque")
    IS.Apply(nil, EPIC); IS.Apply({}, EPIC)   -- no button, or no texture: nothing
end)

-- R5-ICON of Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND5 (feedback item 7, images 53 to 56; the
-- lead's call 9): an icon in a window or on a settings page is edged in `icon.outline`, one on the HUD
-- or a toast in `icon.border`, each one physical pixel.

local function skinToken(m, name) return m.LibStub("LibKa0s-Skin-1.0"):Token("DropWatcher", name) end

test("icon style: a window's item icon is edged in icon.outline, a HUD one (the toast's) in icon.border", function()
    local NS, _, m = T.enableAddon()
    local IS = NS.IconStyle
    borderFrames(m)
    local win, hud = fakeButton(), fakeButton()
    hud.iconHud = true
    IS.Apply(win, EPIC); IS.Apply(hud, EPIC)
    local o, k = skinToken(m, "icon.outline"), skinToken(m, "icon.border")
    assertTrue(sameColor(win.iconBorder, o[1], o[2], o[3]), "the window's outline")
    assertTrue(sameColor(hud.iconBorder, k[1], k[2], k[3]), "the HUD's edge")
    assertTrue(not sameColor(win.iconBorder, k[1], k[2], k[3]), "Ka0s Default: the two differ (gray, black)")
    m.LibStub("LibKa0s-Skin-1.0"):SetChoice("DropWatcher", "ka0s", "forever")
    o, k = skinToken(m, "icon.outline"), skinToken(m, "icon.border")
    assertTrue(sameColor(win.iconBorder, o[1], o[2], o[3]), "WoW Forever's outline, not its card-colored edge")
    assertTrue(sameColor(hud.iconBorder, k[1], k[2], k[3]), "WoW Forever's HUD edge")
end)

test("icon style: a skin with no icon.outline edges a window icon in its icon.border", function()
    local NS, _, m = T.enableAddon()
    borderFrames(m)
    local color = NS.Skin.Color
    NS.Skin.Color = function(name)
        if name == "icon.outline" then return nil end
        if name == "icon.border" then return 0.3, 0.2, 0.1, 1 end
        return color(name)
    end
    NS.IconStyle.Refresh()
    local b = fakeButton()
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(sameColor(b.iconBorder, 0.3, 0.2, 0.1, 1), "the outline, else the HUD edge")
    NS.Skin.Color = color
end)

test("icon style: the edge is physical pixels, snapped at the button's scale, and re-snapped when it moves", function()
    local NS, _, m = T.enableAddon()
    local frames = borderFrames(m)
    m.PixelUtil = { GetPixelToUIUnitFactor = function() return 0.5 end }
    local b, scale = fakeButton(), 0.8
    b.GetEffectiveScale = function() return scale end
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(near(frames[1].drawn.edgeSize, 0.625), "1 px = 0.5 / 0.8 UI units, not 1 UI unit: " .. tostring(frames[1].drawn.edgeSize))
    scale = 1.25
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(near(frames[1].drawn.edgeSize, 0.4), "a new scale re-snaps at the next paint")
    assertTrue(NS.SchemaRuntime.Set("icons.borderStyleFromSkin", false))
    assertTrue(NS.SchemaRuntime.Set("icons.borderSize", 3))
    assertTrue(near(frames[1].drawn.edgeSize, 1.2), "a stored thickness is pixels too")
end)

-- red under: IconStyle's own pixel read (NS.Compat.PixelFactor) in place of LibKa0s-Core-1.0's
-- PixelSize (CorePixel minor 2, RV124A-DW)
test("icon style: the edge's pixel size is LibKa0s-Core-1.0's PixelSize, and its count without the library", function()
    local NS, _, m = T.enableAddon()
    local frames = borderFrames(m)
    m.PixelUtil = { GetPixelToUIUnitFactor = function() return 0.5 end }
    local core = m.LibStub("LibKa0s-Core-1.0")
    local real, asked = core.PixelSize, {}
    core.PixelSize = function(frame, n)
        asked[#asked + 1] = { frame = frame, n = n }
        return real(frame, n)
    end
    local b = fakeButton()
    b.GetEffectiveScale = function() return 0.8 end
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(#asked >= 1 and asked[1].frame == b and asked[1].n == 1, "asked for 1 px on the button")
    assertTrue(near(frames[1].drawn.edgeSize, 0.625), "0.5 / 0.8: " .. tostring(frames[1].drawn.edgeSize))
    core.PixelSize = nil   -- an install whose Core has no PixelSize: the count in UI units
    assertTrue(NS.SchemaRuntime.Set("icons.borderStyleFromSkin", false))
    assertTrue(NS.SchemaRuntime.Set("icons.borderSize", 2))
    assertEqual(frames[1].drawn.edgeSize, 2, "the pixel count itself")
    core.PixelSize = real
    assertTrue(NS.Compat.PixelFactor == nil, "the Compat shim is retired")
end)

test("icon style: a scale change re-snaps every icon on screen with no row repaint", function()
    -- The window's Scale row, the toast's Scale row, the client's UI scale and display size each move
    -- the effective scale under icons already painted; none of them repaints a row, so each re-snaps.
    local NS, _, m = T.enableAddon()
    local frames = borderFrames(m)
    m.PixelUtil = { GetPixelToUIUnitFactor = function() return 0.5 end }
    local b, scale = fakeButton(), 1
    b.GetEffectiveScale = function() return scale end
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(near(frames[1].drawn.edgeSize, 0.5), "1 px at scale 1")
    NS.ShowWindow()
    scale = 2
    assertTrue(NS.SchemaRuntime.Set("scale", 2))
    assertTrue(near(frames[1].drawn.edgeSize, 0.25), "the window's Scale re-snaps: " .. tostring(frames[1].drawn.edgeSize))
    scale = 0.5
    NS.Toast.ApplyScale()
    assertTrue(near(frames[1].drawn.edgeSize, 1), "the toast's Scale re-snaps")
    local rows = {}
    for _, row in ipairs(NS.FEATURE_EVENTS) do rows[row[1]] = row[2] end
    for _, event in ipairs({ "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do
        assertEqual(rows[event], "OnIconScaleEvent", event .. " is declared")
        scale = scale * 2
        NS.addon.OnIconScaleEvent()
        assertTrue(near(frames[1].drawn.edgeSize, 0.5 / scale), event .. " re-snaps")
    end
end)

-- red under: IS.Apply drawing the stored zoom as it is (no Core IconFloor): a stored 0 drew whole
test("icon style: a stored zoom under the crop draws game icon art at the crop, 0.08 (R11), and no border draws none", function()
    local NS, _, m = T.enableAddon()
    local frames = borderFrames(m)
    -- Written behind the seam, as a profile saved before the slider's floor was: never rewritten.
    NS.addon.db.profile.icons.zoom = 0
    NS.addon.db.profile.icons.borderShow = false
    NS.IconStyle.Refresh()
    local b = fakeButton()
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(near(b.art.tc[1], 0.08) and near(b.art.tc[2], 0.92) and near(b.art.tc[3], 0.08)
        and near(b.art.tc[4], 0.92), "floored at Core's ICON_CROP")
    assertEqual(b.iconZoom, NS.ICON_CROP)
    assertEqual(NS.addon.db.profile.icons.zoom, 0, "the stored value is left as saved")
    assertNil(b.iconBorder, "no border"); assertNil(b.iconBorderFrame, "and no frame made for one")
    assertEqual(#frames, 0)
end)

test("icon style: the zoom slider starts at the crop, 0.08, and the 0.1 default stands", function()
    local NS = T.enableAddon()
    local row = NS.SchemaRuntime.FindRow("icons.zoom")
    assertEqual(row.min, NS.ICON_CROP, "the slider shows the floor")
    assertEqual(row.default, 0.1, "above the floor: kept (R11)")
    assertTrue(not NS.SchemaRuntime.Set("icons.zoom", 0.05), "a write under the floor is refused")
end)

-- red under: WindowGroup.SetItem not telling IconStyle what it drew (the glyph took the item crop)
test("icon style: an item with no icon draws the gi:help glyph whole; the next item's art is cropped again", function()
    local NS, _, m = T.enableAddon()
    local b = NS.WindowGroup.ItemButton(m.CreateFrame("Frame"), 24)
    local get = m.C_Item.GetItemIconByID
    m.C_Item.GetItemIconByID = function() return nil end
    NS.WindowGroup.SetItem(b, EPIC)
    assertEqual(b.iconSrc, NS.Icon("gi:help"), "the glyph drawn")
    assertEqual(b.iconZoom, 0, "a Ka0s glyph is never cropped (03_SPEC 1.2)")
    m.C_Item.GetItemIconByID = get
    NS.WindowGroup.SetItem(b, RARE)
    assertEqual(b.iconZoom, 0.1, "item art at the player's zoom again")
end)

test("icon style: Solid is registered with LibSharedMedia as the flat white texture, so the dropdown offers it", function()
    local seen = {}
    local NS = T.enableAddon({ mock = function(m)
        local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
        LSM.Register = function(_, kind, name, path) seen[#seen + 1] = { kind, name, path } end
    end })
    local hit
    for _, r in ipairs(seen) do if r[1] == "border" and r[2] == "Solid" then hit = r end end
    assertTrue(hit ~= nil, "registered at load")
    assertEqual(hit[3], NS.IconStyle.SOLID_EDGE); assertEqual(NS.IconStyle.SOLID_EDGE, "Interface\\Buttons\\WHITE8X8")
    assertEqual(NS.C.PROFILE.icons.borderStyle, NS.IconStyle.SOLID, "the default names it")
end)

test("icon style: a repaint that changes nothing costs nothing; a row's write restyles every button made so far", function()
    local NS = T.enableAddon()
    local IS = NS.IconStyle
    local shown, unshown = fakeButton(), fakeButton()
    shown.link = EPIC
    IS.Apply(shown, EPIC); IS.Apply(unshown, nil)
    IS.Apply(shown, EPIC); IS.Apply(shown, RARE)
    assertEqual(shown.art.crops, 1, "the same settings again: no call")
    assertTrue(NS.SchemaRuntime.Set("icons.zoom", 0.15))
    assertEqual(shown.art.crops, 2, "the write restyled it at once")
    assertTrue(near(shown.art.tc[1], 0.15) and near(shown.art.tc[2], 0.85) and near(shown.art.tc[3], 0.15)
        and near(shown.art.tc[4], 0.85), "0.15 cropped off each side")
    assertTrue(near(unshown.art.tc[1], 0.15), "a button showing nothing (a pooled one) too")
    NS.addon.db.profile.icons.zoom = 0.6   -- written behind the seam, as a hand-edited file is
    IS.Refresh()
    assertEqual(shown.iconZoom, IS.ZOOM_MAX, "clamped to the slider's range")
end)

test("icon style: Show border draws the swatch over the icon; Use class color the player's class with its alpha", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    local S, frames = NS.SchemaRuntime.Set, borderFrames(m)
    -- The player's own thickness below: the skin's (DW-03) is tests/test_skin_hud.lua's.
    assertTrue(S("icons.borderStyleFromSkin", false))
    assertTrue(S("icons.borderShow", false))
    local b = fakeButton()
    NS.IconStyle.Apply(b, EPIC)
    assertEqual(#frames, 0, "none while the border is off")
    assertTrue(S("icons.borderShow", true))
    assertEqual(#frames, 1, "made on first use")
    local f = frames[1]
    assertTrue(b.iconBorderFrame == f and f.__parent == b, "a child frame of the button")
    assertTrue(f.on == true)
    assertEqual(f.drawn.edgeFile, NS.IconStyle.SOLID_EDGE, "no LibSharedMedia here: Solid's flat edge")
    assertEqual(f.drawn.edgeSize, 2)
    assertTrue(sameColor(f.edge, 0x4d / 255, 0x4d / 255, 0x57 / 255, 1), "the skin's window outline")
    assertTrue(S("icons.borderColorFromSkin", false))   -- the skin's is tests/test_skin_flip.lua's
    assertTrue(S("icons.borderColor", { r = 1, g = 0, b = 0, a = 0.5 })); assertTrue(S("icons.borderSize", 5))
    assertTrue(sameColor(b.iconBorder, 1, 0, 0, 0.5)); assertEqual(f.drawn.edgeSize, 5)
    assertTrue(S("icons.useClassColorBorder", true))
    local mage = m.RAID_CLASS_COLORS.MAGE
    assertTrue(sameColor(f.edge, mage.r, mage.g, mage.b, 0.5), "the player's Mage blue, the swatch's alpha")
    assertTrue(S("icons.borderShow", false))
    assertTrue(f.on == false, "hidden"); assertNil(b.iconBorder)
    assertEqual(#frames, 1, "and kept for the next time")
end)

test("icon style: a border style LibSharedMedia knows draws its texture", function()
    local NS, _, m = T.enableAddon()
    local frames = borderFrames(m)
    local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
    LSM.Fetch = function(_, kind, name) return kind == "border" and name == "Blizzard Tooltip" and "tex\\tooltip" or nil end
    NS.IconStyle.Apply(fakeButton(), EPIC)
    -- The player's own style: while the skin companion is on (DW-03) the skin's is drawn instead.
    assertTrue(NS.SchemaRuntime.Set("icons.borderStyleFromSkin", false))
    assertTrue(NS.SchemaRuntime.Set("icons.borderStyle", "Blizzard Tooltip"))
    assertEqual(frames[1].drawn.edgeFile, "tex\\tooltip")
    assertTrue(NS.SchemaRuntime.Set("icons.borderStyle", "Gone Addon's Border"))
    assertEqual(frames[1].drawn.edgeFile, NS.IconStyle.BORDER_FALLBACK, "a style nobody registers any more")
    assertTrue(NS.SchemaRuntime.Set("icons.borderStyle", "Solid"))
    assertEqual(frames[1].drawn.edgeFile, NS.IconStyle.SOLID_EDGE, "Solid, even where the library lost it")
end)

test("icon style: Color by item quality draws each item's quality color, the swatch's alpha kept", function()
    local NS, _, m = T.enableAddon()
    local S = NS.SchemaRuntime.Set
    m.ITEM_QUALITY_COLORS = QUALITY_COLORS
    m.addItem(EPIC, { name = "Crown of Roaring Storms", quality = 4, ilvl = 311 })
    local b = fakeButton()
    b.link = EPIC   -- SetItem's, which Refresh repaints it for
    NS.IconStyle.Apply(b, EPIC)
    assertTrue(S("icons.borderColorFromSkin", false))
    assertTrue(S("icons.borderShow", true)); assertTrue(S("icons.borderColor", { r = 1, g = 1, b = 1, a = 0.75 }))
    assertTrue(S("icons.borderQuality", true))
    assertTrue(sameColor(b.iconBorder, 0xa3 / 255, 0x35 / 255, 0xee / 255, 0.75), "epic purple, from the item's quality")
    assertTrue(S("icons.useClassColorBorder", true))
    assertTrue(sameColor(b.iconBorder, 0xa3 / 255, 0x35 / 255, 0xee / 255, 0.75), "the quality wins over the class color")
    b.link = RARE
    NS.IconStyle.Apply(b, RARE)   -- not cached: the link's own color, through LibKa0s-Item
    assertTrue(sameColor(b.iconBorder, 0, 0x70 / 255, 0xdd / 255, 0.75), "a new item, its color")
    local mage = m.RAID_CLASS_COLORS.MAGE
    b.link = PLAIN
    NS.IconStyle.Apply(b, PLAIN)
    assertTrue(sameColor(b.iconBorder, mage.r, mage.g, mage.b, 0.75), "no quality known: the swatch's mode")
    assertNil(NS.IconStyle.QualityColor(nil))
    local r, g, bl = NS.IconStyle.QualityColor(EPIC)
    assertTrue(near(r, 0xa3 / 255) and near(g, 0x35 / 255) and near(bl, 0xee / 255))
end)

-- ── the surfaces ────────────────────────────────────────────────────────────────────────────

local GROUP = { key = "enc:3", label = "Boss 3", kind = "encounter", situation = "dungeon", at = 90 }

local function drop(over)
    local d = {
        id = 1, at = 100, link = EPIC, isMine = false, sources = { chat = 1 },
        looter = { name = "Seta-Testrealm", guid = "Player-1-0000000A", classFile = "PRIEST" },
        facts = { ilvl = 311, equipLoc = "INVTYPE_HEAD", quality = 4 },
        me = { verdict = "upgrade", ilvlDelta = 19, reasons = {} },
        them = { verdict = "downgrade", ilvlDelta = -13, reasons = {} },
        trade = { state = "likely", reasonKey = "notUpgrade", args = { 311, 324 }, basis = "inspect", age = 40 },
        inspect = { status = "fresh", at = 60 },
    }
    for k, v in pairs(over or {}) do d[k] = v end
    return d
end

local function shown(drops, compact)
    local NS, _, m = T.enableAddon()
    m.__now = 100
    local byId, ids = {}, {}
    for i, d in ipairs(drops) do byId[d.id], ids[i] = d, d.id end
    local g = {}
    for k, v in pairs(GROUP) do g[k] = v end
    g.drops = ids
    NS.LootFeed.Groups = function() return { g } end
    NS.LootFeed.Get = function(id) return byId[id] end
    NS.LootFeed.Drops = function() return drops end
    NS.WindowFilterBar.Set("group", "view", "all")
    if compact then NS.SetWindowMode("compact") end
    NS.ShowWindow()
    return NS, m
end

local function rowFor(NS, id)
    for _, r in ipairs(NS.WindowGroup.Drawn().rows) do if r.dropId == id then return r end end
end

local function crop(b) return (b.art:GetTexCoord()) end

test("icon style: the Drops row's icon, its Me icons and the detail card's header take a row's write live", function()
    local NS = shown({ drop(), drop({ id = 2, link = RARE }) })
    local row = rowFor(NS, 1)
    assertTrue(near(crop(row.cells.item.button), 0.1), "the default zoom (feedback-21 H6)")
    NS.WindowGroup.ToggleExpand(1)
    local card = NS.WindowGroup.Drawn().card
    assertTrue(NS.SchemaRuntime.Set("icons.zoom", 0.08))
    assertTrue(near(crop(row.cells.item.button), 0.08), "the row's item icon")
    for i, icon in ipairs(row.cells.me.icons) do
        -- A worn item's art at the zoom; an empty slot's gi:help glyph whole (03_SPEC 1.2).
        local want = NS.IsIconArt(icon.iconSrc) and 0.08 or 0
        assertTrue(near(crop(icon), want), "Me icon " .. i)
    end
    assertTrue(near(crop(card.icon), 0.08), "the detail card's header")
    assertTrue(row.cells.item.button.iconBorder ~= nil and card.icon.iconBorder ~= nil, "the default border")
    assertTrue(NS.SchemaRuntime.Set("icons.borderShow", false))
    assertNil(row.cells.item.button.iconBorder); assertNil(card.icon.iconBorder)
    assertTrue(NS.SchemaRuntime.Set("icons.borderShow", true))
    assertTrue(row.cells.item.button.iconBorder ~= nil and card.icon.iconBorder ~= nil)
    assertEqual(row.cells.item.button.iconBorderFrame.__backdrop.edgeSize, 1, "drawn on the decorated frame")
end)

test("icon style: the compact card's icon and the toast's icon wear it too", function()
    local NS = shown({ drop() }, true)
    assertTrue(NS.SchemaRuntime.Set("icons.zoom", 0.2))
    local cards = NS.WindowGroup.Drawn().rows
    assertTrue(#cards > 0 and near(crop(cards[1].icon), 0.2), "the compact card")
    assertTrue(NS.SchemaRuntime.Set("toast.enabled", true))
    NS.addon:SendMessage(NS.MSG.DROP_ADDED, 1)
    local f = NS.Toast.Frame()
    assertEqual(NS.Toast.Stats().dropId, 1)
    assertTrue(near(crop(f.icon), 0.2), "the toast, built after the write")
    assertTrue(f.icon.iconHud == true, "the toast's icon is a HUD icon (R5-ICON): its edge stays icon.border")
    assertTrue(cards[1].icon.iconHud ~= true, "the card's is a window icon")
end)

test("icon style: the glow starts over the border, and a profile switch re-reads the look", function()
    local NS = shown({ drop() })
    assertEqual(NS.Glow.FRAME_LEVEL, 2, "the border's child frame is one level over the button, the glow two")
    local b = rowFor(NS, 1).cells.item.button
    NS.addon.db.profile.icons.zoom = 0.15   -- written behind the seam, as a profile copy is
    NS.addon:OnProfileCopied(nil, nil, "Other")
    assertTrue(near(crop(b), 0.15))
end)
