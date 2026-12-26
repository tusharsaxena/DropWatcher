local _, NS = ...
-- modules/DetailCard.lua — the detail card (design spec §11.3, board 02): the expanded row of the
-- Drops table, with the full reasoning behind the row's verdicts.
--
-- WHAT IT HOLDS, top to bottom: the item header (a real item button, the name in its quality color
-- and the chips: slot, armor type, bind, track and rank, the look, primary stat, socket, tertiary
-- stats); the trade estimate box (the state, the reason in plain words, the rule in force and how
-- fresh the data is; above the comparisons since feedback-22, so whether it can be had at all reads
-- first); the For you and For the looter boxes side by side (what it replaces, the item-level
-- change, the track change, the stat change, and Pawn's score for you or the looter's spec and the
-- inspect's age, each under a verdict chip, the score's and the spec's tooltips naming the scale it
-- used, NS.Scoring.ScoreFor); a group-loot drop resolved from its roll then has its ROLLS box
-- (Forever port design §5.3: NS.WindowPending's box over NS.DetailCells.RollsBox, the card that much
-- taller, while `rolls.show` is on); and the actions: Ask, Edit message, Link in chat, Retry inspect,
-- and Trade (disabled with its reason). Every line and chip has a reason tooltip. On your own drop
-- (feedback-5 spec §2) the looter's box is FOR THE GROUP, its Looter row `Name [YOU]` and its Them
-- row `Upgrade for N` (feedback-7 spec §2) with every member it upgrades in the tooltip, and Offer takes the Ask's place: it opens the Offer panel
-- (NS.WindowOwn: the reveal state, the offer's tone and the click).
--
-- THE SPLIT. What each part says is modules/DetailCells.lua's (pure); this file is the frame edge
-- that paints it. modules/WindowGroup.lua owns the expansion (which row is open, where the card
-- goes) and calls Build once per pane and Paint on every repaint while a row is open.
--
-- STACKED (compact spec §2, DW-C2). The compact layout's card (modules/CompactGroup.lua builds it
-- with `stacked`) is the same card at the compact width: the trade box, For you and For the looter
-- one under another at the card's full width, the header's chips that do not fit left out (they
-- are all in the full view), and the actions flowed into as many lines as the width needs
-- (FlowActions, pure). Its height follows (StackedHeight); the full card keeps CARD_H.
--
-- THE UI LISTENS. The card is repainted with the table, on the bus. It reads the looter's inspect
-- entry (NS.Inspect.Get), the ask's state (NS.Asks.StateOf), the message preview (NS.Asks.Preview),
-- the trade guard (NS.TradeHelper.CanTradeWith) and the client through NS.Compat (the spec's name,
-- Pawn's presence), all read-only. SF-DW-01's Sources chip (where the item comes from, from the
-- optional ForeverDB addon) is retired (schema step 15). Its buttons go through the host handlers in core/DropWatcher.lua
-- (NS.PressAsk, NS.RetryInspect, NS.TradeWithLooter); Link in chat is
-- Compat.InsertChatLink, as an item button's shift-click is.
--
-- THE EDIT MESSAGE BOX. Edit message opens a small skinned box over the window, prefilled with the
-- ask template filled in for this drop, with a byte counter against the chat limit, Send and
-- Cancel (design spec §9.2's edit-before-sending popup). Send asks through NS.PressAsk with the
-- edited text; Escape or Cancel closes it. One box, shared by every card, built on its first use.
-- With `messages.editFirst` on, the host handlers open it for every ask, offer and announce
-- (OpenEditor's `kind`), and its Send goes back through NS.PressAsk, NS.PressOffer or
-- NS.PressAnnounce with the edited text.
--
-- THE GLYPHS (feedback-21 H5). A chip and a box's line each carry a monospace string of their own
-- (C.FONT_MONO, the table cells' face and size) for the verdict glyph ▲ ≈ ▼, which the default face
-- cannot draw: a chip's `glyph` before its words, a line's `arrow` (`▲ 19`) after its text, the number
-- in the default face beside it, as the table draws it. A line's `lead` (the Replaces row's item
-- level) goes before its icon. A dual mark's second part (`more`, feedback-21 H7: `/ 324` and its own
-- `▲ 3`) follows the arrow in a text and a glyph string of its own (`moreText`, `glyph2`, `glyphText2`).

NS.DetailCard = NS.DetailCard or {}
local DCard = NS.DetailCard
local DC    = NS.DetailCells
local K     = NS.Constants.WINDOW
local C     = NS.Constants
local L     = NS.L

local max, floor = math.max, math.floor

local MAX_CHIPS = 10
local MAX_SIDE_ROWS = 5
local ACTION_KEYS = { "ask", "edit", "link", "retry", "trade" }
local ACTION_W = { ask = 92, edit = 100, link = 92, retry = 96, trade = 124 }

local editor   -- the Edit message box, built on its first use

-- Why the box has nothing to send (NS.Asks.Preview's refusal reasons). The offer and master-loot
-- tables below fall back to this one, so `collectible` (F-004) is worded here for all of them.
local EDIT_REFUSAL = {
    notInGroup = L["the looter is not in your group"], offline = L["the looter is offline"],
    self = L["that is your own drop"], noTarget = L["the looter is not known"], disabled = L["%s is disabled"]:format(NS.BRAND),
    collectible = L["collectibles are judged for you alone"],
}

-- A master-loot ask's refusals name the master looter and the item (plan DW-FP19).
local ML_REFUSAL = {
    notInGroup = L["the master looter is not in your group"], offline = L["the master looter is offline"],
    self = L["you are the master looter"], isML = L["you are the master looter"],
    noUpgrade = L["it is not an upgrade for you"], noDrop = L["the item is no longer waiting"],
    noTarget = L["the master looter is not known"],
}

-- An offer's refusals name the member, not the looter.
local OFFER_REFUSAL = {
    notInGroup = L["that member is not in your group"], offline = L["that member is offline"],
    self = L["you cannot offer it to yourself"], noTarget = L["that member is not known"],
}

-- ── small painting helpers ──────────────────────────────────────────────────────────────────

local function setTone(fs, tone)
    local c = C.TONE[tone] or C.TONE.plain
    fs:SetTextColor(c.r, c.g, c.b)
end

local function tipOf(frame) return unpack(frame.tipLines or {}) end

local function attach(frame)
    NS.Window.AttachTooltip(frame, function() return tipOf(frame) end)
end

-- A string's drawn width, with an estimate where the client has not measured it yet (what it draws,
-- NS.TipMarks.Chars: a chip's verdict mark is a texture escape, DW-F5).
local function textWidth(fs, text)
    local w = fs.GetStringWidth and fs:GetStringWidth()
    if type(w) ~= "number" or w <= 0 then w = NS.TipMarks.Chars(text) * 6 end
    return w
end

-- A box is the skin's Card (FS-DW-FIX, cause A1), its fill and edge remapped to the owner tokens
-- `dw.cardBg` / `dw.cardBorder` (Ka0s Default: today's 0.08 fill and the shared window edge's inner
-- line). paintBox is the degraded arm's, where S.Card draws nothing.
-- A FIGURE BOX is the skin's Card with no remap, the look every Ka0s addon's small figure boxes share
-- (the owner's ruling of 2026-12-26; Loot History's Farm Session panel): here the header's chips,
-- where the item level, a pet's count and a token's slot stand. The card, its titled boxes and the
-- verdict badges are not figure boxes, and keep the owner tokens.
local BOX_OPTS = { tokens = { bg = "dw.cardBg", border = "dw.cardBorder" } }

local function paintBox(f)
    f:SetBackdropColor(NS.SkinColor("dw.cardBg"))
    f:SetBackdropBorderColor(NS.SkinColor("dw.cardBorder"))
end

local function paintFigureBox(f)
    f:SetBackdropColor(NS.SkinColor("card.bg"))
    f:SetBackdropBorderColor(NS.SkinColor("card.border"))
end

local function box(parent, figure)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    local S = NS.SKIN
    if f.SetBackdrop and S and S.bgFile then
        f:SetBackdrop({ bgFile = S.bgFile, edgeFile = S.edgeFile, edgeSize = S.edgeSize })
        NS.SkinPaint(f, figure and paintFigureBox or paintBox)
    end
    NS.Skin.Card(f, not figure and BOX_OPTS or nil)
    return f
end

-- A text in the skin's face; its color is the tone set at paint time.
local function faced(parent, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template)
    NS.Skin.Font(fs)
    return fs
end

-- A verdict glyph's string: the monospace face, at the table cells' size (feedback-21 H5).
local GLYPH_SIZE, GLYPH_GAP, CHIP_PAD = 12, 3, 6

local function newGlyph(parent)
    local g = parent:CreateFontString(nil, "OVERLAY")
    NS.SkinMono(g, GLYPH_SIZE)
    g:Hide()
    return g
end

-- A glyph's drawn width, with an estimate before the client measures it.
local function glyphWidth(g)
    local w = g.GetStringWidth and g:GetStringWidth()
    if type(w) ~= "number" or w <= 0 then w = 8 end
    return w
end

-- A chip: a bordered line with a tooltip, and a glyph before it for a verdict. `figure` makes it a
-- figure box (the header's chips); without it, it is a verdict's badge.
local function newChip(parent, figure)
    local c = box(parent, figure)
    c.figure = figure
    c:SetHeight(K.CHIP_H)
    c.text = faced(c, "GameFontHighlightSmall")
    c.text:SetPoint("CENTER", c, "CENTER", 0, 0)
    c.glyph = newGlyph(c)
    c.glyph:SetPoint("LEFT", c, "LEFT", CHIP_PAD, 0)
    attach(c)
    return c
end

-- A chip's words: a labeled one's label (all of `text` but its `value`) in `text.muted`, on
-- whichever side of the value the language puts it.
local function chipWords(chip)
    local muted = NS.SkinEscape("text.muted")
    local from, to
    if chip.value and muted then from, to = chip.text:find(chip.value, 1, true) end
    if not from then return chip.text end
    local function label(s) return s ~= "" and muted .. s .. "|r" or "" end
    return label(chip.text:sub(1, from - 1)) .. chip.value .. label(chip.text:sub(to + 1))
end

-- A figure box's value is `text.body` unless its tone means something (New look, an outcome).
local function toneChip(c, chip)
    if c.figure and (chip.tone or "plain") == "plain" then
        c.text:SetTextColor(NS.SkinColor("text.body"))
    else
        setTone(c.text, chip.tone)
    end
end

local function paintChip(c, chip)
    c.text:SetText(chipWords(chip))
    toneChip(c, chip)
    c.tipLines = chip.tip
    local w = textWidth(c.text, chip.text) + 2 * CHIP_PAD
    c.glyph:SetShown(chip.glyph ~= nil)
    c.text:ClearAllPoints()
    if chip.glyph then
        c.glyph:SetText(chip.glyph)
        setTone(c.glyph, chip.tone)
        c.text:SetPoint("LEFT", c.glyph, "RIGHT", GLYPH_GAP, 0)
        w = w + glyphWidth(c.glyph) + GLYPH_GAP
    else
        c.text:SetPoint("CENTER", c, "CENTER", 0, 0)
    end
    c:SetWidth(floor(w))
end

-- The frame pieces the History tab's card is drawn with too (modules/HistoryCard.lua, feedback-15
-- spec §4): one visual language for both cards.
DCard.Box, DCard.NewChip, DCard.PaintChip = box, newChip, paintChip

-- ── building: the header ────────────────────────────────────────────────────────────────────

local function buildHeader(card)
    local P = K.CARD_PAD
    card.icon = NS.WindowGroup.ItemButton(card, K.CARD_ICON)
    card.icon:SetPoint("TOPLEFT", card, "TOPLEFT", P, -P)
    card.name = faced(card, "GameFontNormal")
    card.name:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", P, 0)
    card.name:SetJustifyH("LEFT")
    card.nameTip = CreateFrame("Frame", nil, card)
    card.nameTip:SetAllPoints(card.name)
    attach(card.nameTip)
    NS.WindowGroup.ItemHover(card.nameTip, card.icon)
    card.chips = {}
    for i = 1, MAX_CHIPS do
        local c = newChip(card, true)
        if i == 1 then
            c:SetPoint("BOTTOMLEFT", card.icon, "BOTTOMRIGHT", P, 0)
        else
            c:SetPoint("LEFT", card.chips[i - 1], "RIGHT", 4, 0)
        end
        card.chips[i] = c
    end
end
DCard.BuildHeader = buildHeader   -- the item button, the name and its chips

-- ── building: a comparison box ──────────────────────────────────────────────────────────────

local function newSideRow(side, i)
    local r = CreateFrame("Frame", nil, side)
    r:SetHeight(K.SIDE_ROW_H)
    r:SetPoint("TOPLEFT", side, "TOPLEFT", 10, -(24 + (i - 1) * K.SIDE_ROW_H))
    r:SetPoint("TOPRIGHT", side, "TOPRIGHT", -10, -(24 + (i - 1) * K.SIDE_ROW_H))
    r.label = faced(r, "GameFontDisableSmall")
    r.label:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.label:SetWidth(K.SIDE_LABEL - 4)   -- a member's name (your own drop's rows) is cut, not drawn over the icon
    r.label:SetJustifyH("LEFT")
    r.label:SetWordWrap(false)
    r.label:SetTextColor(NS.SkinColor("text.disabled"))   -- the template's gray, from the skin
    r.lead = faced(r, "GameFontHighlightSmall")   -- the Replaces row's item level
    r.lead:SetPoint("LEFT", r, "LEFT", K.SIDE_LABEL, 0)
    r.lead:SetWordWrap(false)
    r.item = NS.WindowGroup.ItemButton(r, K.SIDE_ROW_H - 2)
    r.value = faced(r, "GameFontHighlightSmall")
    r.value:SetJustifyH("LEFT")
    r.value:SetWordWrap(false)
    r.mark = NS.WindowRows.NewMark(r, r.value)   -- your own drop's ` [YOU]` (feedback-7 spec §2)
    r.glyph = newGlyph(r)                         -- the verdict glyph after the text (feedback-21 H5)
    r.glyph:SetPoint("LEFT", r.value, "RIGHT", NS.WindowRows.MARK_GAP, 0)
    r.glyphText = faced(r, "GameFontHighlightSmall")
    r.glyphText:SetPoint("LEFT", r.glyph, "RIGHT", GLYPH_GAP, 0)
    r.glyphText:SetWordWrap(false)
    -- A dual mark's second part (feedback-21 H7): `/ 324`, then its own glyph and number.
    r.moreText = faced(r, "GameFontHighlightSmall")
    r.moreText:SetPoint("LEFT", r.glyphText, "RIGHT", NS.WindowRows.MARK_GAP, 0)
    r.moreText:SetWordWrap(false)
    r.moreText:Hide()
    r.glyph2 = newGlyph(r)
    r.glyph2:SetPoint("LEFT", r.moreText, "RIGHT", NS.WindowRows.MARK_GAP, 0)
    r.glyphText2 = faced(r, "GameFontHighlightSmall")
    r.glyphText2:SetPoint("LEFT", r.glyph2, "RIGHT", GLYPH_GAP, 0)
    r.glyphText2:SetWordWrap(false)
    r.glyphText2:Hide()
    attach(r)
    return r
end

local function newSide(card)
    local side = box(card)
    side:SetHeight(K.SIDE_H)
    side.title = side:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    side.title:SetPoint("TOPLEFT", side, "TOPLEFT", 10, -8)
    NS.Skin.Text(side.title, "dw.idle")
    side.verdict = newChip(side)
    side.verdict:SetPoint("TOPRIGHT", side, "TOPRIGHT", -8, -5)
    side.rows = {}
    for i = 1, MAX_SIDE_ROWS do side.rows[i] = newSideRow(side, i) end
    return side
end
DCard.NewSide = newSide   -- a titled box with a verdict chip and its lines

-- ── building: the trade box and the actions ─────────────────────────────────────────────────

local function buildTrade(card)
    local t = box(card)
    t:SetHeight(K.TRADE_BOX_H)
    t.chip = newChip(t)
    t.chip:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -8)
    t.text = faced(t, "GameFontHighlightSmall")
    t.text:SetPoint("TOPLEFT", t.chip, "TOPRIGHT", 10, -2)
    t.text:SetPoint("RIGHT", t, "RIGHT", -10, 0)
    t.text:SetJustifyH("LEFT")
    t.meta = t:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    NS.Skin.Text(t.meta, "disabled")
    t.meta:SetPoint("TOPLEFT", t.text, "BOTTOMLEFT", 0, -3)
    t.meta:SetJustifyH("LEFT")
    attach(t)
    card.trade = t
end
DCard.BuildTrade = buildTrade   -- `card.trade`, the trade estimate box

local ON_CLICK = {
    ask   = function(b) NS.WindowOwn.PressAction(b) end,   -- Offer on your own drop (`b.offer`)
    edit  = function(b) DCard.OpenEditor(b.dropId) end,
    link  = function(b) if b.link then NS.Compat.InsertChatLink(b.link) end end,
    retry = function(b) NS.RetryInspect(b.dropId) end,
    trade = function(b) NS.TradeWithLooter(b.dropId) end,
}

local function buildActions(card)
    card.actions = {}
    local prev
    for _, key in ipairs(ACTION_KEYS) do
        local b = NS.Window.TextButton(card, ACTION_W[key], nil, "", ON_CLICK[key])
        b:SetHeight(K.ACTION_H)
        if prev then
            b:SetPoint("LEFT", prev, "RIGHT", 6, 0)
        else
            b:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", K.CARD_PAD, K.CARD_PAD)
        end
        b.key = key
        attach(b)
        card.actions[key] = b
        prev = b
    end
end

-- The trade box first, under the header at the card's width (feedback-22: whether it can be
-- traded reads before what it would do).
local function placeTrade(card)
    local P = K.CARD_PAD
    card.trade:SetPoint("TOPLEFT", card, "TOPLEFT", P, -(2 * P + K.CARD_ICON))
    card.trade:SetPoint("TOPRIGHT", card, "TOPRIGHT", -P, -(2 * P + K.CARD_ICON))
end

-- Side by side (the full card): the trade box, then For you on the left and For the looter on the
-- right under it.
local function placeSideBySide(card)
    local P = K.CARD_PAD
    placeTrade(card)
    card.me:SetPoint("TOPLEFT", card.trade, "BOTTOMLEFT", 0, -P)
    card.them:SetPoint("TOPRIGHT", card.trade, "BOTTOMRIGHT", 0, -P)
end

-- Stacked (compact): the trade box, then For you, then For the looter, each the card's width.
local function placeStacked(card)
    local P = K.CARD_PAD
    placeTrade(card)
    card.me:SetPoint("TOPLEFT", card.trade, "BOTTOMLEFT", 0, -P)
    card.me:SetPoint("TOPRIGHT", card.trade, "BOTTOMRIGHT", 0, -P)
    card.them:SetPoint("TOPLEFT", card.me, "BOTTOMLEFT", 0, -P)
    card.them:SetPoint("TOPRIGHT", card.me, "BOTTOMRIGHT", 0, -P)
end

--- The card's frame, built once per pane inside `content` (the table's scroll child), hidden.
--- `stacked` builds the compact layout's card: its boxes one under another (compact spec §2).
--- @param content table
--- @param stacked boolean|nil
--- @return table card
function DCard.Build(content, stacked)
    local card = box(content)
    card:SetHeight(K.CARD_H)
    card.stacked = stacked and true or nil
    buildHeader(card)
    card.me, card.them = newSide(card), newSide(card)
    buildTrade(card)
    if card.stacked then placeStacked(card) else placeSideBySide(card) end
    buildActions(card)
    card.rolls = NS.WindowPending.BuildRollsBox(card)   -- under the comparisons, while the drop has a roll
    card:Hide()
    return card
end

-- ── the stacked layout (pure) ───────────────────────────────────────────────────────────────

local ACTION_GAP, ACTION_LINE_GAP = 6, 4

--- The actions flowed into lines `avail` pixels wide, in their order (Ask, Edit message, Link in
--- chat, Retry inspect, Trade; or `keys` at `widths`, the History card's): a button that does not
--- fit after the last one on a line starts the next. Each one's x and line (0 first), and the
--- number of lines.
--- @param avail number
--- @param keys table|nil the buttons' keys, left to right (the Drops card's by default)
--- @param widths table|nil [key] = width
--- @return table { [key] = { x, line } }, number lines
function DCard.FlowActions(avail, keys, widths)
    keys, widths = keys or ACTION_KEYS, widths or ACTION_W
    local out, x, line = {}, 0, 0
    for _, key in ipairs(keys) do
        local w = widths[key]
        if x > 0 and x + w > avail then x, line = 0, line + 1 end
        out[key] = { x = x, line = line }
        x = x + w + ACTION_GAP
    end
    return out, line + 1
end

--- The stacked card's height at `width`: the header, the trade box and the two comparison boxes one
--- under another, then the actions' lines.
--- @param width number
--- @return number
function DCard.StackedHeight(width)
    local P = K.CARD_PAD
    local _, lines = DCard.FlowActions(width - 2 * P)
    local boxes = 2 * K.SIDE_H + K.TRADE_BOX_H + 3 * P
    return P + K.CARD_ICON + P + boxes + lines * K.ACTION_H + (lines - 1) * ACTION_LINE_GAP + P
end

--- How many of `widths` (the chips, left to right, 4 pixels apart) fit `avail` pixels.
--- @param widths table
--- @param avail number
--- @return number
function DCard.ChipsThatFit(widths, avail)
    local x = 0
    for i, w in ipairs(widths) do
        x = x + w + (i > 1 and 4 or 0)
        if x > avail then return i - 1 end
    end
    return #widths
end

-- ── painting ────────────────────────────────────────────────────────────────────────────────

local function qualityTone(fs, drop)
    local q = type(drop.facts) == "table" and drop.facts.quality or nil
    local r, g, b = NS.QualityColor(q)   -- the skin's q.* token, else the client's color (E4)
    if r then fs:SetTextColor(r, g, b) else setTone(fs, "plain") end
end

-- A stacked card's chips: the ones past its width are left out (the name is cut short too).
local function fitChips(card, width)
    local avail = width - 3 * K.CARD_PAD - K.CARD_ICON
    card.name:SetWidth(avail)
    card.name:SetWordWrap(false)
    local widths = {}
    for i, c in ipairs(card.chips) do
        if not c:IsShown() then break end
        widths[i] = c:GetWidth()
    end
    for i = DCard.ChipsThatFit(widths, avail) + 1, #widths do card.chips[i]:Hide() end
end
DCard.FitChips = fitChips

local function paintHeader(card, drop, width)
    local name = NS.WindowCells.ItemName(drop.link) or "?"
    NS.WindowGroup.SetItem(card.icon, drop.link, NS.WindowGroup.Where(drop))
    NS.Glow.Apply(card.icon, drop)   -- the upgrade glow (modules/Glow.lua)
    card.name:SetText(name)
    qualityTone(card.name, drop)
    card.nameTip.showItem = true   -- the real item tooltip (WindowGroup.ItemHover, DW-80)
    local chips = DC.Chips(drop)
    for i, c in ipairs(card.chips) do
        local chip = chips[i]
        c:SetShown(chip ~= nil)
        if chip then paintChip(c, chip) end
    end
    if card.stacked then fitChips(card, width) end
end

-- One glyph and its number in the arrow's tone; answers their width.
local function paintGlyph(g, t, arrow)
    g:SetText(arrow.glyph)
    t:SetText(arrow.text or "")
    setTone(g, arrow.tone)
    setTone(t, arrow.tone)
    local text = arrow.text or ""
    return glyphWidth(g) + (text ~= "" and GLYPH_GAP + textWidth(t, text) or 0)
end

-- A line's glyph and the number after it (`▲ 19`), both in its tone, right after the text (its
-- width then its own, cut only when the room runs out: NS.WindowRows.MarkedWidth, as the [YOU]
-- mark's); hidden with no `arrow`. A dual mark's `more` (`/ 324 ▲ 3`, feedback-21 H7) follows it.
local function paintArrow(r, arrow, room, more)
    local on = type(arrow) == "table" and arrow.glyph ~= nil
    local two = on and type(more) == "table" and type(more.arrow) == "table" and more.arrow.glyph ~= nil
    r.glyph:SetShown(on)
    r.glyphText:SetShown(on)
    r.moreText:SetShown(two); r.glyph2:SetShown(two); r.glyphText2:SetShown(two)
    if not on then return end
    local aw = paintGlyph(r.glyph, r.glyphText, arrow)
    if two then
        r.moreText:SetText(more.text)
        setTone(r.moreText, "plain")
        aw = aw + 2 * NS.WindowRows.MARK_GAP + textWidth(r.moreText, more.text) + paintGlyph(r.glyph2, r.glyphText2, more.arrow)
    end
    local full = r.value.GetUnboundedStringWidth and r.value:GetUnboundedStringWidth() or nil
    r.value:SetWidth(NS.WindowRows.MarkedWidth(room, full, aw))
end

-- The line's lead (`292`) at the label's edge, then the icon, then the text; answers the text's x.
local function placeLead(r, line)
    r.lead:SetText(line.lead or "")
    r.lead:SetShown(line.lead ~= nil)
    local x = K.SIDE_LABEL
    if line.lead then x = x + floor(textWidth(r.lead, line.lead)) + 4 end
    r.item:ClearAllPoints()
    r.item:SetPoint("LEFT", r, "LEFT", x, 0)
    return x + (line.link and K.SIDE_ROW_H + 2 or 0)
end

local function paintSideRow(r, line, width)
    r:SetShown(line ~= nil)
    if not line then return end
    r.label:SetText(line.label)
    if line.labelClassFile then
        NS.WindowGroup.ClassTone(r.label, line.labelClassFile, "plain")   -- a member's name (feedback-20)
    else
        r.label:SetTextColor(NS.SkinColor("text.disabled"))
    end
    r.value:SetText(line.text)
    setTone(r.value, line.tone)
    r.tipLines = line.tip
    r.key = line.key
    NS.WindowGroup.SetItem(r.item, line.link, line.wornSlot and { unit = "player", slot = line.wornSlot } or nil)
    r.value:ClearAllPoints()
    local x = placeLead(r, line)
    r.value:SetPoint("LEFT", r, "LEFT", x, 0)
    NS.WindowGroup.ClassTone(r.value, line.classFile)   -- a name in its class color, over the tone
    local room = max(width - 20 - x, 20)
    NS.WindowRows.PlaceMark(r.value, r.mark, line.you, room)
    paintArrow(r, line.arrow, room, line.more)
end

-- A box with no `verdict` (the History card's When and where) hides its chip.
local function paintSide(side, model, width)
    side:SetWidth(width)
    side.title:SetText(model.title)
    side.verdict:SetShown(model.verdict ~= nil)
    if model.verdict then paintChip(side.verdict, model.verdict) end
    for i, r in ipairs(side.rows) do paintSideRow(r, model.rows[i], width) end
end

local function paintTrade(t, model)
    paintChip(t.chip, { text = model.chip.text, tone = model.chip.tone, tip = model.tip })
    t.text:SetText(model.text)
    t.meta:SetText(model.meta)
    t.tipLines = model.tip
end
DCard.PaintSide, DCard.PaintTrade = paintSide, paintTrade

-- The ask's state; `traded` once the history settled the drop received (modules/History.lua).
local function askState(drop)
    local target = NS.AskTargetOf(drop)
    if not target then return NS.History.AskState(drop, "ready") end
    return NS.History.AskState(drop, NS.TestMode.AskState(drop, NS.Asks.StateOf("ask", target, drop.id)))
end

local function tradeGuard(drop)
    local who = type(drop.looter) == "table" and drop.looter or {}
    local target = who.guid or who.name
    if drop.isMine or not target then return { ok = false, reason = "noTarget" } end
    local TH = NS.TradeHelper
    local ok, reason = TH.CanTradeWith(target)
    return { ok = ok, reason = reason, text = TH.ReasonText(reason) }
end

-- The looter's inspect entry (a test mode placeholder's own).
local function inspectOf(drop)
    return NS.TestMode.InspectOf(drop)
end

-- Whether another player's looter has left your group: the broker has forgotten them, so the card
-- reads the drop's own copy of their read, or says why there is none (feedback-21 H2). A test mode
-- placeholder says so itself (`testLeft`).
local function looterLeft(drop)
    if drop.isMine then return false end
    if drop.test then return drop.testLeft == true end
    local guid = type(drop.looter) == "table" and drop.looter.guid
    return guid ~= nil and NS.Roster.Get(guid) == nil
end

local function paintActions(card, drop, ctx)
    for _, a in ipairs(DC.Actions(drop, ctx)) do
        local b = card.actions[a.key]
        b.dropId, b.link, b.offer = drop.id, drop.link, a.offer == true
        b.label:SetText(a.text)
        b.art:SetTexture(NS.Icon(a.icon))
        b:SetEnabled(a.enabled)
        b:SetAlpha(a.enabled and 1 or 0.5)
        b.tipLines = a.tip
        b.enabled = a.enabled
        -- The Ask (or your own drop's Offer, cyan while your move: feedback-6 spec §2) takes its
        -- state's tone, as the row's does (feedback-4 spec §1); the rest stay white.
        NS.WindowGroup.ToneButton(b, a.key == "ask" and a.state or nil, a.kind)
    end
end

-- A stacked card's actions, flowed into lines from its bottom-left corner up.
local function placeStackedActions(card, width)
    local P = K.CARD_PAD
    local flow, lines = DCard.FlowActions(width - 2 * P)
    for key, at in pairs(flow) do
        local b = card.actions[key]
        b:ClearAllPoints()
        local up = (lines - 1 - at.line) * (K.ACTION_H + ACTION_LINE_GAP)
        b:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", P + at.x, P + up)
    end
end

-- The Rolls box under the comparisons (Forever port design §5.3): a resolved drop with a roll table
-- while `rolls.show` is on (NS.DetailCells.RollsBox). Answers the height it adds to the card.
local function paintRolls(card, drop, width)
    local model = DC.RollsBox(drop, NS.Setting("rolls.show") ~= false)
    card.rolls:SetShown(model ~= nil)
    if not model then return 0 end
    local P = K.CARD_PAD
    local under = card.stacked and card.them or card.me
    card.rolls:ClearAllPoints()
    card.rolls:SetPoint("TOPLEFT", under, "BOTTOMLEFT", 0, -P)
    return NS.WindowPending.PaintRollsBox(card.rolls, model.roll, width - 2 * P, nil, nil, nil, model.verdict) + P
end

-- The scale or weights each score used (NS.Scoring.ScoreFor's `how`, DW-FP07): yours, and the
-- looter's on another player's drop.
local function scoreHows(drop, insp)
    local S, vcfg = NS.Scoring, NS.LootFeed.VerdictConfig()
    local _, mine = S.ScoreFor(drop.link, NS.Gear.Candidate(), vcfg)
    if drop.isMine then return mine, nil end
    local looter = type(drop.looter) == "table" and drop.looter or {}
    local _, theirs = S.ScoreFor(drop.link, { isPlayer = false, classFile = looter.classFile,
        specID = type(insp) == "table" and insp.specID or nil }, vcfg)
    return mine, theirs
end

--- Paint the card for `drop`, `width` pixels wide; answers its height (CARD_H, or the stacked
--- card's, DCard.StackedHeight, and the Rolls box's under them).
--- @param card table DCard.Build's answer
--- @param drop table the feed record
--- @param width number
--- @param now number GetTime()
--- @return number height
function DCard.Paint(card, drop, width, now)
    card.dropId = drop.id
    local height = card.stacked and DCard.StackedHeight(width) or K.CARD_H
    card:SetSize(width, height)
    paintHeader(card, drop, width)
    local insp = inspectOf(drop)
    local specName = insp and NS.Compat.SpecName(insp.specID) or nil
    local sideW = max(floor((width - 3 * K.CARD_PAD) / 2), 120)
    if card.stacked then
        sideW = width - 2 * K.CARD_PAD
        placeStackedActions(card, width)
    end
    local snap = NS.Gear.Snapshot()
    local myHow, theirHow = scoreHows(drop, insp)
    paintSide(card.me, DC.ForYou(drop, NS.Scoring.InUse(NS.LootFeed.VerdictConfig()), snap and snap.classFile,
        NS.TestMode.GearOf(drop, snap and snap.equipped), myHow), sideW)
    local WO = NS.WindowOwn
    paintSide(card.them, DC.ForLooter(drop, insp, specName, now, WO.IsRevealed(drop.id), looterLeft(drop), theirHow), sideW)
    local situation = NS.WindowFooter.SITUATION_LABEL[drop.situation]
    paintTrade(card.trade, DC.TradeBox(drop, situation))
    local state, reason = askState(drop)
    paintActions(card, drop, { askState = state, askReason = reason, inspect = insp, now = now, trade = tradeGuard(drop),
        transmogAsk = NS.Setting("messages.transmogAsk") == true,
        offerTone = drop.isMine and (WO.ToneStates(drop)) or nil, alone = drop.isMine and WO.Alone(drop) })
    local extra = paintRolls(card, drop, width)
    if extra > 0 then
        height = height + extra
        card:SetHeight(height)
    end
    return height
end

-- ── the Edit message box ────────────────────────────────────────────────────────────────────

local function counterText(n)
    return L["%d / %d bytes"]:format(n, C.MESSAGE_MAX_LEN)
end

local function textOf(e) return e.box:GetText() or "" end

local function refreshEditor(e)
    local n = #textOf(e)
    local ok = n > 0 and n <= C.MESSAGE_MAX_LEN
    e.counter:SetText(counterText(n))
    setTone(e.counter, ok and "muted" or "bad")
    e.send:SetEnabled(ok)
    e.send:SetAlpha(ok and 1 or 0.5)
end

-- Send, by the box's kind: back through the host handler with the edited text.
local SENDERS = {
    ask = function(e, opts) NS.PressAsk(e.dropId, opts) end,
    askML = function(e, opts) NS.PressAskML(e.dropId, opts) end,   -- e.dropId: the pending item's
    offer = function(e, opts) NS.PressOffer(e.dropId, e.target, opts) end,
    announce = function(e, opts) NS.PressAnnounce(e.dropId, opts) end,
}

-- The Send button's rows by what the box sends: where the text goes, then its limit.
local SEND_TIP = {
    ask = { { L["Whispers"], L["the looter"] }, { L["Limit"], L["one per item per looter"] } },
    askML = { { L["Whispers"], L["the master looter"] }, { L["Limit"], L["one per item"] } },
    offer = { { L["Whispers"], L["this member"] }, { L["Limit"], L["one per item per member"] } },
    announce = { { L["Posts to"], L["the group's channel"] } },
}

local function sendEditor(e)
    local text = textOf(e)
    if #text == 0 or #text > C.MESSAGE_MAX_LEN then return end
    NS.FadeHide(e)
    SENDERS[e.kind](e, { text = text })
end

local function editorButtons(e)
    e.send = NS.Window.TextButton(e, 80, "chat", L["Send"], function() sendEditor(e) end)
    e.send:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", -10, 10)
    NS.Window.AttachTooltip(e.send, function()
        local out = { L["Send"] }
        for _, r in ipairs(SEND_TIP[e.kind] or {}) do out[#out + 1] = NS.TipMarks.Row(r[1], r[2]) end
        return unpack(out)
    end, "chrome")
    e.cancel = NS.Window.TextButton(e, 80, "cancel", L["Cancel"], function() NS.FadeHide(e) end)
    e.cancel:SetPoint("RIGHT", e.send, "LEFT", -6, 0)
    NS.Window.AttachTooltip(e.cancel, function()
        return L["Cancel"], NS.TipMarks.Row(L["Closes"], L["the box, without sending"])
    end, "chrome")
end

local function editorBox(e)
    local frame = box(e)
    frame:SetPoint("TOPLEFT", e, "TOPLEFT", 10, -K.POPOVER_TOP)
    frame:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", -10, 40)
    e.box = CreateFrame("EditBox", nil, frame)
    e.box:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -6)
    e.box:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 6)
    e.box:SetMultiLine(true)
    e.box:SetAutoFocus(false)
    -- The typed text in the skin's face and its input text color (the owner's U-19 of 2026-11-20,
    -- SD-SK-DW): chat's face only as the stock font Ignore fonts or a face-less skin puts back.
    e.box:SetFontObject("ChatFontNormal")
    NS.Skin.Font(e.box)
    NS.SkinPaint(e.box, function(eb) eb:SetTextColor(NS.SkinColor("input.text")) end)
    e.box:SetScript("OnTextChanged", function() refreshEditor(e) end)
    e.box:SetScript("OnEscapePressed", function() NS.FadeHide(e) end)
    e.box:SetScript("OnEnterPressed", function() sendEditor(e) end)
end

local function buildEditor()
    local win = NS.Window.Frame()
    local e = CreateFrame("Frame", nil, win, "BackdropTemplate")
    e:SetSize(K.EDITOR_W, K.EDITOR_H)
    e:SetPoint("CENTER", win, "CENTER", 0, 0)
    -- The one modal: over every popover it can be opened from (frame-layering-§1, T6).
    e:SetFrameStrata(C.LAYERS.STRATA.MODAL)
    e:SetFrameLevel(win:GetFrameLevel() + C.LAYERS.LEVEL.MODAL)
    e:SetToplevel(true)
    e:EnableMouse(true)
    NS.ApplySkin(e)
    e.title = e:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    e.title:SetPoint("TOPLEFT", e, "TOPLEFT", 10, -9)
    NS.Skin.Text(e.title, "heading")   -- gold, in the skin's title face
    -- Its close through the strip (AD-86-DW, LibKa0s#86). The box is a companion of the feed window
    -- (a modal compose box over it, opened from a drop's row, closed by Send, Cancel or Escape), so it
    -- carries no settings mark and owes no waiver (FB-DW-01; standard v2.119.0, W.HeaderButtons'
    -- companion = true, WidgetsHeader 2).
    local hb = NS.WindowTitleBar.Marks(e, { frame = e, point = "TOPRIGHT", y = -6, close = function() NS.FadeHide(e) end,
        companion = true })
    e.closeButton = hb.close
    -- Its title and close on the band S.Shell draws (R5-WIN), as the Offer panel's.
    NS.Skin.Header(e, { title = e.title, right = hb.right })
    editorBox(e)
    e.counter = faced(e, "GameFontDisableSmall")
    e.counter:SetPoint("BOTTOMLEFT", e, "BOTTOMLEFT", 12, 16)
    editorButtons(e)
    e:Hide()
    return e
end

-- The box's title and its refusal line, by kind.
local function editorTitle(kind, target)
    if kind == "announce" then return L["Edit the announcement"] end
    local who = NS.WindowCells.ShortName(target)
    if kind == "offer" then return L["Edit offer to %s"]:format(who) end
    return L["Edit message to %s"]:format(who)
end

local REFUSAL_LINE = { ask = L["Can't ask: %s."], askML = L["Can't ask: %s."], offer = L["Can't offer: %s."],
    announce = L["Can't announce: %s."] }

-- What the box opens with: the template filled in for `target`, or nil and why it would be refused.
local function previewFor(kind, target, dropID)
    if kind ~= "announce" and not target then return nil, "noTarget" end
    return NS.Asks.Preview(kind, target, dropID)
end

--- Open the Edit message box for drop `dropID`: the `kind` template (`ask` by default, to the
--- drop's looter; `offer` to `target`; `announce` to the group; `askML` to `target`, the master
--- looter, with `dropID` a pending item's id: plan DW-FP19) filled in, ready to change and send.
--- Says in the box why nothing can be sent when the send would be refused.
--- @param dropID number
--- @param kind string|nil "ask" (default), "offer", "announce" or "askML"
--- @param target string|nil the offer's member or the master looter (an ask's is the drop's looter)
--- @return table|nil the box, or nil before the window is built
function DCard.OpenEditor(dropID, kind, target)
    if not NS.Window.Frame() then return nil end
    editor = editor or buildEditor()
    kind = SENDERS[kind] and kind or "ask"
    if kind == "ask" then target = NS.AskTargetOf(NS.LootFeed.Get(dropID)) end
    local preview, why = previewFor(kind, target, dropID)
    editor.dropId, editor.kind, editor.target = dropID, kind, target
    editor.title:SetText(editorTitle(kind, target))
    editor.box:SetText(preview and preview.text or "")
    refreshEditor(editor)
    if not preview then
        local words = (kind == "offer" and OFFER_REFUSAL[why]) or (kind == "askML" and ML_REFUSAL[why])
            or EDIT_REFUSAL[why]
        if not words then   -- an unworded refusal: a localized line, the raw key in the debug log only
            NS.Debug("MSG", "editor refusal without words: %s", tostring(why))
            words = L["it could not be sent"]
        end
        editor.counter:SetText(REFUSAL_LINE[kind]:format(words))
    end
    NS.FadeShow(editor)   -- through the fader (LibKa0s#98)
    return editor
end

--- Close the Edit message box without sending (the window minimizing takes it down).
function DCard.CloseEditor()
    if editor then NS.FadeHide(editor) end
end

--- The Edit message box, or nil before its first use. For the suites.
--- @return table|nil
function DCard.Editor() return editor end
