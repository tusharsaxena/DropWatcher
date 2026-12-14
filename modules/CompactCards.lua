local _, NS = ...
-- modules/CompactCards.lua — what compact mode's cards say (compact spec §2 and §3, DW-C1): each
-- card's four lines of text, their tones and their tooltips, for both tabs, and the group
-- header's short form; the lighter card styles reshape them (CC.Styled, DW-9: see the card styles
-- below). The same data as the full tables: every piece is a full-view composer's
-- cell (modules/WindowCells.lua, modules/SideCells.lua, modules/MineCells.lua,
-- modules/WindowHistory.lua), reshaped, so
-- the words, the tones and the reason tooltips never differ between the two layouts.
--
-- PURE. Every composer takes the drop record and plain inputs (the clock, your gear, the looter's
-- gear, an ask's state, your realm, a date formatter) and answers a plain table; nothing here reads
-- a module's state, the client or a saved variable, so test_compact_cards drives each state case by
-- case. The frame edges that paint the cards are DW-C2's and DW-C3's per-tab bodies.
--
--   cell = { text, glyph, tone = key of C.TONE, tip = { title, lines... } }   (WindowCells' shape)
--
-- THE CARDS. A card is four lines; each line's pieces are named fields, left to right, and the
-- edge draws the ones marked right-aligned against the card's right edge:
--
--   Drops        line 1: ilvl, item (quality color), fresh in brackets right after it, dimmed, or
--                        nothing (CC.FreshMark; feedback-10 spec §2)
--                line 2: looter (class color, ` [YOU]` in gold on your own drop:
--                        feedback-7 spec §2), slot, type; ask (right: Offer on your own drop;
--                        No action with neither, feedback-11 spec §1). No trade window countdown
--                        (feedback-10 spec §2)
--                line 3: trade, the full table's Trade cell, its word and short reason
--                        (`Trade No Bonus roll`, CC.TradeHalf; a line of its own since feedback-22,
--                        beside the action button since feedback-25)
--                line 4: you and them, each a half: the label, then the full table's Me or
--                        Them cell without its icons (`Upgrade for N` on your own drop,
--                        feedback-7 spec §2); the card's full width (feedback-25)
--   History      line 1: ilvl, item; outcome (right, in its tone)
--                line 2: looter, slot, type; time (right, dimmed)
--                line 3: trade
--                line 4: you, them (feedback-25: the Drops card's order)
--
-- YOU AND THEM (feedback-6 spec §1; line 4 since feedback-25) read as the full table's merged Me and Them cells (NS.SideCells), the
-- icons left out: the label, the worn item level (plain; `empty`, `…`, `range` muted), then the glyph
-- and the unsigned difference in the verdict's tone: `You 292 ▲19`, `Them 276 ▲12`, `Them
-- Upgrade for 2` on your own drop. Two worn items both read (rings, trinkets, one-hand weapons) take
-- a mark each in its own tone, `You 321 ▼10 / 324 ▼23` (SideCells' `parts`, feedback-21 H7). A verdict the full view says in a word keeps compact mode's ⊘
-- (`You 321 ⊘ Can't use`). One tooltip over the half: the gear's lines, then the verdict's. Glyphs
-- and ⊘ are drawn in the monospace face (JetBrains Mono carries them).
--
-- THE HEADER'S SHORT FORM. `Instance · Boss · Difficulty · 3m · 2 · Recorder`: no `ago`, no
-- `drops`, `1 of 2` while a filter hides some; each piece longer than its HEADER_MAX characters is
-- cut with `…` (Looking For Raid reads LFR, GroupPlace.ShortNames). Its tooltip is the full view's
-- (feedback-17): the title, the facts as rows in full (WC.HeaderFacts: the place, when, the count,
-- who saw it and the group), the kind, the hidden drops and the click hint.

NS.CompactCards = NS.CompactCards or {}
local CC = NS.CompactCards
local L  = NS.L
local WC = NS.WindowCells
local MC = NS.MineCells
local SC = NS.SideCells
local TM = NS.TipMarks

local floor = math.floor

local DASH = "–"

--- The mark of a verdict the full view says in a word (cannot use, not wanted).
CC.NO_GLYPH = "⊘"   -- drawn in the mono role (NS.SkinMono), like the verdict glyphs  glyph: mono

-- The header's pieces, each cut to its own number of characters (feedback-15), so a line with
-- every piece at its limit fits HEADER_CHARS, about what a default-width pane (COMPACT_WIDTH 400; 440 until feedback-23)
-- holds in the header's font. The situation word stands in for a difficulty, never beside one.
CC.HEADER_CHARS = 72   -- 76 at 440 wide, until feedback-23
CC.HEADER_MAX = { instance = 12, label = 12, difficulty = 11, situation = 16, age = 7, count = 6, who = 9 }

local DAY = 86400

local WORD_VERDICT = { cantUse = true, doesntWant = true }

local function num(v)
    if type(v) == "number" and v == v then return v end
    return nil
end

local function facts(drop) return type(drop.facts) == "table" and drop.facts or {} end

local function copyTip(tip)
    local out = {}
    for i, l in ipairs(type(tip) == "table" and tip or {}) do out[i] = l end
    return out
end

-- ── text helpers ────────────────────────────────────────────────────────────────────────────

-- The byte length of the UTF-8 character starting with byte `c`.
local function charLen(c)
    if c >= 0xF0 then return 4 end
    if c >= 0xE0 then return 3 end
    if c >= 0xC0 then return 2 end
    return 1
end

--- `s` cut to `n` characters (UTF-8 aware), the last one replaced by `…` when it is cut.
--- @param s string|nil
--- @param n number
--- @return string, boolean cut
function CC.Truncate(s, n)
    s = type(s) == "string" and s or ""
    local i, count, cuts = 1, 0, {}
    while i <= #s do
        count = count + 1
        cuts[count] = i
        i = i + charLen(s:byte(i))
    end
    if count <= n or n < 1 then return s, false end
    return (s:sub(1, cuts[n] - 1):gsub("%s+$", "")) .. "…", true
end

--- A short age: `40s`, `3m`, `1h 59m`, then `1d`, `3d`.
--- @param seconds number|nil
--- @return string
function CC.Age(seconds)
    local s = math.max(0, num(seconds) or 0)
    if s < DAY then return WC.Duration(s) end
    return L["%dd"]:format(floor(s / DAY))
end

--- A verdict's compact text: the glyph and the difference (`▼8`), ⊘ and a word (`⊘ Can't use`), the
--- word alone, or "" for an unknown verdict the gear part explains.
--- @param v table CC.Verdict's answer
--- @return string
function CC.VerdictText(v)
    if v.glyph == CC.NO_GLYPH then return v.glyph .. " " .. v.text end
    return (v.glyph or "") .. v.text
end

-- ── the shared pieces ───────────────────────────────────────────────────────────────────────

--- A Me or Them cell (NS.SideCells) as compact mode draws it: the full view's pieces, tones and
--- tooltip, with ⊘ before a verdict the full view says in a word.
--- @param c table a SideCells cell
--- @return table { level, levelTone, glyph, text, tone, tip, verdict, items, upgrades, hidden, parts }
function CC.Verdict(c)
    local glyph = c.glyph
    if not glyph and WORD_VERDICT[c.verdict] then glyph = CC.NO_GLYPH end
    return { level = c.level, levelTone = c.levelTone, glyph = glyph, text = c.text, tone = c.tone,
        tip = copyTip(c.tip), verdict = c.verdict, items = c.items or {}, upgrades = c.upgrades, hidden = c.hidden,
        parts = c.parts }
end

--- One half of You and Them's line: `You 292 ▲19`, `You 321 ▼10 / 308 ▲3`; its label and CC.Verdict's pieces.
--- @param label string `You` or `Them`
--- @param side table a SideCells cell (SC.Me, SC.Them, SC.Merge)
--- @return table { label, level, levelTone, glyph, text, tone, tip, verdict, items, upgrades, hidden }
function CC.Half(label, side)
    local h = CC.Verdict(side)
    h.label = label
    return h
end

--- Trade's line: `Trade Yes Not their upgrade`, the full table's Trade cell (its word, tone, short
--- reason and reason tooltip) under a gold `Trade` label as You and Them have theirs.
--- @param c table WC.Trade's or MineCells.OwnTrade's cell
--- @return table the cell's fields, with `label`
function CC.TradeHalf(c)
    local h = {}
    for k, v in pairs(c) do h[k] = v end
    h.tip, h.label = copyTip(c.tip), L["Trade"]
    return h
end

--- A half's plain text: `You 321 ▼10 / 324 ▼23` (a dual mark, feedback-21 H7), `You 292 ▲19`,
--- `Them range`, `Them Upgrade for 2`, `Trade No Bonus roll`.
--- @param h table CC.Half's answer
--- @return string
function CC.HalfText(h)
    local parts = { h.label }
    if h.parts then
        local a, b = h.parts[1], h.parts[2]
        parts[2] = ("%s %s%s / %s %s%s"):format(a.level, a.glyph, a.text, b.level, b.glyph, b.text)
        return table.concat(parts, " ")
    end
    if h.level then parts[#parts + 1] = h.level end
    if h.reason then
        parts[#parts + 1] = WC.TradePlain(h)
        return table.concat(parts, " ")
    end
    local v = CC.VerdictText(h)
    if v ~= "" then parts[#parts + 1] = v end
    return table.concat(parts, " ")
end

--- The item piece: the link's name in its quality color; hovering shows the game's own tooltip, so
--- `tip` is only the fallback the full view's Item cell carries.
--- @param drop table
--- @return table cell, with `link`, `quality` and `gameTooltip`
function CC.Item(drop)
    local c = WC.Item(drop)
    c.quality = facts(drop).quality
    c.gameTooltip = true
    return c
end

-- The realm of a `Name-Realm`, or nil.
local function realmOf(name)
    if type(name) ~= "string" then return nil end
    return name:match("^[^%-]+%-(.+)$")
end

local function normalized(realm)
    if type(realm) ~= "string" then return nil end
    local out = realm:gsub("[%s%-]", ""):lower()
    return out ~= "" and out or nil
end

--- Whether a looter's `Name-Realm` is on another realm than `ownRealm` (nil when either is unknown).
--- @param name string|nil
--- @param ownRealm string|nil your realm, normalized or not
--- @return boolean, string|nil realm
function CC.CrossRealm(name, ownRealm)
    local realm = realmOf(name)
    local a, b = normalized(realm), normalized(ownRealm)
    if not (a and b) then return false, realm end
    return a ~= b, realm
end

--- The looter piece: the full view's Looter cell (short name, class color, `you` on your own drop),
--- with a tooltip line naming the realm when the looter is from another realm. No mark on the card
--- (the ⊕ that stood there read as noise, feedback-20): the tooltip alone says it.
--- @param drop table
--- @param ownRealm string|nil
--- @return table cell, with `classFile`, `you` and `crossRealm`
function CC.Looter(drop, ownRealm)
    local c = WC.Looter(drop)
    local who = type(drop.looter) == "table" and drop.looter.name or nil
    local cross, realm = CC.CrossRealm(who, ownRealm)
    c.crossRealm = cross
    if cross then c.tip[#c.tip + 1] = TM.Row(L["Realm"], realm) end
    return c
end

-- The freshness word of each inspect state without a good read.
local FRESH_WORD = { pending = "…", combatParked = L["combat"], outOfRange = L["range"], failed = "!",
    unavailable = DASH }

local function freshText(insp, now)
    local status = type(insp) == "table" and insp.status or "pending"
    if status == "cached" then return L["cached"] end
    if status == "fresh" then
        local at = num(insp.at)
        if at and num(now) then return WC.Duration(now - at) end
        return L["fresh"]
    end
    return FRESH_WORD[status] or DASH
end

--- Line 1's inspect freshness (dimmed, in brackets after the name: CC.FreshMark): `2m`, `cached`, `…`, `range`, `combat`, `!`,
--- `–`; the tooltip says how old the read is or why there is none. Your own drop needs no inspect.
--- @param drop table
--- @param now number|nil GetTime()
--- @return table cell
function CC.Freshness(drop, now)
    if drop.isMine then
        return { text = DASH, tone = "muted", tip = { L["Inspect"], TM.Row(L["Your gear"], L["always current"]) } }
    end
    local who = WC.ShortName(type(drop.looter) == "table" and drop.looter.name or nil)
    return { text = freshText(drop.inspect, now), tone = "muted",
        tip = WC.Append({ L["Inspect of %s"]:format(who) }, WC.InspectRows(drop.inspect, now)) }
end

--- Line 1's freshness as the card draws it (feedback-10 spec §2): `(2m)`, `(cached)`, `(range)`, or nil
--- where there is nothing to say (your own drop, no inspect to speak of: the dash) or where Them
--- already says it (a read still pending, `…`: feedback-11 spec §0), so the card draws no placeholder.
--- @param cell table|nil CC.Freshness's answer
--- @return string|nil
function CC.FreshMark(cell)
    local t = type(cell) == "table" and cell.text
    if type(t) ~= "string" or t == "" or t == DASH or t == "…" then return nil end
    return "(" .. t .. ")"
end

-- ── the Drops card (spec §2) ────────────────────────────────────────────────────────────────

-- Line 2's action, the trade and Them: the looter's, or on your own drop its Offer,
-- its trade word and `Upgrade for N` (feedback-5 spec §2: the full table's cells).
local function sides(drop, ctx, now)
    local them = CC.Half(L["Them"], SC.Them(drop, ctx.gear, now, ctx.revealed))
    if drop.isMine then
        return MC.OwnOffer(drop, ctx.offerTone, ctx.alone), MC.OwnTrade(drop, ctx.revealed), them
    end
    return WC.Ask(drop, ctx.askState, ctx.askReason, ctx.transmogAsk), WC.Trade(drop), them
end

--- A Drops card.
--- @param drop table
--- @param ctx table { now, equipped and classFile (your gear snapshot's), gear (the looter's inspect gear),
---   askState, askReason, transmogAsk, ownRealm; on your own drop revealed (its Offer panel was opened this session), offerTone (the offer half of
---   WindowOwn.ToneStates) and alone (WindowOwn.Alone: nobody to offer it to, DW-07) }
--- @return table card
function CC.Group(drop, ctx)
    ctx = ctx or {}
    local now = ctx.now
    local action, trade, them = sides(drop, ctx, now)
    return {
        kind = "group", id = drop.id, link = drop.link,
        -- line 1
        ilvl = WC.Ilvl(drop), item = CC.Item(drop), fresh = CC.Freshness(drop, now),
        -- line 2
        looter = CC.Looter(drop, ctx.ownRealm), slot = WC.Slot(drop), armorType = WC.ArmorType(drop),
        ask = action,
        -- line 3
        trade = CC.TradeHalf(trade),
        -- line 4
        you = CC.Half(L["You"], SC.Me(drop, ctx.equipped, ctx.classFile)), them = them,
    }
end

-- ── the History card (spec §3) ──────────────────────────────────────────────────────────────

local function dayOf(dateFn, at)
    return ("%s %d"):format(dateFn("%b", at), tonumber(dateFn("%d", at)) or 0)
end

--- When a kept drop dropped: `17:02` within a day of `nowEpoch`, else `Oct 9`; the tooltip has the
--- full date and how long ago.
--- @param at number|nil the entry's time()
--- @param nowEpoch number|nil time()
--- @param dateFn function|nil the client's `date` (strftime-like); nil reads `?`
--- @return table cell
function CC.When(at, nowEpoch, dateFn)
    at, nowEpoch = num(at), num(nowEpoch)
    if not (at and type(dateFn) == "function") then
        return { text = "?", tone = "muted", tip = { L["When"], TM.Row(L["Dropped"], L["not kept"]) } }
    end
    local recent = nowEpoch and nowEpoch - at < DAY
    local text = recent and dateFn("%H:%M", at) or dayOf(dateFn, at)
    local tip = { L["When"], TM.Row(L["Dropped"], dateFn("%Y-%m-%d %H:%M", at)) }
    if nowEpoch then tip[3] = TM.Row(L["That is"], NS.WindowHistory.Ago(nowEpoch - at)) end
    return { text = text, tone = "muted", tip = tip }
end

--- A History card.
--- @param drop table a kept entry as NS.WindowHistory.AsDrop shapes it
--- @param ctx table { nowEpoch, dateFn, ownRealm }
--- @return table card
function CC.History(drop, ctx)
    ctx = ctx or {}
    local WH = NS.WindowHistory
    return {
        kind = "history", id = drop.id, link = drop.link,
        -- line 1
        ilvl = WC.Ilvl(drop), item = CC.Item(drop), outcome = WH.Outcome(drop),
        -- line 2
        looter = CC.Looter(drop, ctx.ownRealm), slot = WC.Slot(drop), armorType = WC.ArmorType(drop),
        time = CC.When(drop.at, ctx.nowEpoch, ctx.dateFn),
        -- line 3
        trade = CC.TradeHalf(WC.Trade(drop)),
        -- line 4
        you = CC.Half(L["You"], WH.MeCell(drop)), them = CC.Half(L["Them"], WH.ThemCell(drop)),
    }
end

-- ── the card styles (DW-9, issue #9) ────────────────────────────────────────────────────────
--
-- `window.cardStyle` picks how much a card says, on both tabs (the detail card and the tooltips
-- never change: every number a lighter card leaves out is still in a piece's tooltip):
--
--   detailed  today's four lines, every number (the default)
--   two       A: line 1 as ever; line 2 the looter, your verdict as a glyph and a word (`▲ Upgrade`)
--             and Trade as `↔ Likely`, the action button (History: its outcome) at the right.
--             Slot and type fold into the looter's tooltip, Them into your verdict's, History's
--             time into its outcome's
--   three     B: line 2 the looter and one slot token (`Plate legs`, `Finger`); line 3 your
--             verdict with its difference and Trade's word (`You ▼4  Trade No`). Them folds into
--             your verdict's tooltip
--   four      C: today's shape with no numbers: line 2 the looter and an armor type alone (the slot
--             folds into the looter's tooltip), line 3 Trade's word, line 4 `You ▲ Upgrade  Them
--             ▼ Downgrade`
--
-- CC.Styled reshapes a CC.Group or CC.History card into the pieces the style draws; a piece set to
-- nil is not drawn (slot, armorType, them, time). Detailed answers the card itself, so the default
-- costs nothing. The words are the full view's: the verdict words (WindowCells.VERDICT_WORD) and the
-- trade estimate's own word (WindowCells.TRADE_LABEL), in the cells' own tones.

CC.STYLES = { "detailed", "two", "three", "four" }
CC.STYLE_LINES = { detailed = 4, two = 2, three = 3, four = 4 }
-- Trade's mark on a two-line card: JetBrains Mono has ↔ (U+2194), not the mockup's ⇄ (U+21C4).
CC.TRADE_GLYPH = "↔"   -- drawn in the mono role, as the verdict glyphs  glyph: mono

--- A stored style, or `detailed` for anything else.
--- @param v any
--- @return string
function CC.Style(v)
    return CC.STYLE_LINES[v] and v or "detailed"
end

--- A style's line count (CompactGroup.Metrics').
--- @param style any
--- @return number
function CC.Lines(style)
    return CC.STYLE_LINES[CC.Style(style)]
end

-- The verdict words by glyph (the off-spec cyan ▲ included): the full view's own words.
local GLYPH_WORD = {}
for v, g in pairs(WC.GLYPH) do GLYPH_WORD[g] = WC.VERDICT_WORD[v] end

-- `a`'s lines, then `b`'s (a folded piece's tooltip after its host's).
local function joinTips(a, b)
    local out = copyTip(a)
    for _, l in ipairs(type(b) == "table" and b or {}) do out[#out + 1] = l end
    return out
end

-- A copy of `c` with `rows` appended to its tooltip.
local function withRows(c, rows)
    local out = {}
    for k, v in pairs(c) do out[k] = v end
    out.tip = copyTip(c.tip)
    for _, r in ipairs(rows) do out.tip[#out.tip + 1] = r end
    return out
end

-- A piece's text as a tooltip row, or nil for a dash (nothing known).
local function rowOf(label, c)
    if type(c) ~= "table" or c.text == DASH or c.text == "" then return nil end
    return TM.Row(label, c.text)
end

local function rows(...)
    local out = {}
    for i = 1, select("#", ...) do
        local r = select(i, ...)
        if r then out[#out + 1] = r end
    end
    return out
end

-- What a half says when its verdict part is left out (the gear part explains it): that word.
local function fallback(h)
    if h.text ~= nil and h.text ~= "" then return h.text, h.tone end
    return h.level or "?", h.levelTone or "muted"
end

--- A verdict half as a glyph and a word, no numbers (styles two and four): `▲ Upgrade`, `⊘ Can't
--- use`, your own drop's Them `▲ Upgrade` while it upgrades someone; a verdict with no glyph keeps
--- its word (`?`, `New`, `No upgrades`).
--- @param label string|nil
--- @param h table CC.Half's answer
--- @param tip table|nil the tooltip (else the half's)
--- @return table half { label, glyph, text, tone, tip, verdict, words = true }
function CC.WordHalf(label, h, tip)
    local glyph, tone = h.glyph, h.tone
    local text
    if glyph == CC.NO_GLYPH then
        text = h.text
    elseif glyph and GLYPH_WORD[glyph] then
        text = GLYPH_WORD[glyph]
    elseif (tonumber(h.upgrades) or 0) > 0 then
        glyph, text = WC.GLYPH.upgrade, WC.VERDICT_WORD.upgrade
    else
        glyph = nil
        text, tone = fallback(h)
    end
    return { label = label, glyph = glyph, text = text, tone = tone, tip = tip or h.tip, verdict = h.verdict,
        words = true }
end

--- A verdict half as its glyph and difference, no worn level (style three): `You ▼4`; a worded
--- verdict `You ⊘ Can't use`.
--- @param label string
--- @param h table CC.Half's answer
--- @param tip table|nil
--- @return table half
function CC.DeltaHalf(label, h, tip)
    local text, tone = h.text, h.tone
    if not h.glyph then text, tone = fallback(h) end
    return { label = label, glyph = h.glyph, text = text, tone = tone, tip = tip or h.tip, verdict = h.verdict,
        words = h.glyph == CC.NO_GLYPH or nil }
end

--- Trade as its estimate's word alone (`Likely`, `No`; a Yes you can't use reads `Can't use`), its
--- short reason a Reason row in its tooltip: under a `Trade` label, or with `glyph` and no label
--- (`↔ Likely`, style two).
--- @param t table CC.TradeHalf's answer
--- @param glyph string|nil
--- @return table half
function CC.TradeWord(t, glyph)
    local word = WC.TRADE_LABEL[t.state] or t.text
    local reason = type(t.reason) == "string" and t.reason ~= "" and t.reason or nil
    if t.tone == "redMuted" and reason then word, reason = reason, nil end
    local tip = t.tip
    if reason then
        tip = copyTip(t.tip)
        table.insert(tip, math.min(2, #tip + 1), TM.Row(L["Reason"], reason))
    end
    return { label = not glyph and L["Trade"] or nil, glyph = glyph, text = word, tone = t.tone, tip = tip,
        state = t.state, words = glyph ~= nil or nil }
end

--- Slot and type as one token (style three): an armor piece `Plate legs`, anything else its slot
--- (`Finger`), else its type; the tooltip both pieces'.
--- @param slot table WindowCells.Slot's cell
--- @param kind table WindowCells.ArmorType's cell
--- @return table cell
function CC.SlotType(slot, kind)
    local text, tone = slot.text, slot.tone
    if kind.armor and slot.text ~= DASH then
        text, tone = ("%s %s"):format(kind.text, slot.text:lower()), "plain"
    elseif slot.text == DASH and kind.known then
        text, tone = kind.text, kind.tone
    end
    return { text = text, tone = tone, tip = joinTips(slot.tip, kind.tip) }
end

-- Your verdict's tooltip, then Them's (styles two and three leave Them out).
local function youAndThemTip(card)
    return joinTips(card.you.tip, card.them.tip)
end

local STYLED = {
    two = function(v, card)
        v.looter = withRows(card.looter, rows(rowOf(L["Slot"], card.slot), rowOf(L["Type"], card.armorType)))
        v.slot, v.armorType, v.them = nil, nil, nil
        v.you = CC.WordHalf(nil, card.you, youAndThemTip(card))
        v.trade = CC.TradeWord(card.trade, CC.TRADE_GLYPH)
        if card.kind == "history" then
            v.outcome = withRows(card.outcome, rows(rowOf(L["Dropped"], card.time)))
            v.time = nil
        end
    end,
    three = function(v, card)
        v.slot, v.armorType, v.them = CC.SlotType(card.slot, card.armorType), nil, nil
        v.you = CC.DeltaHalf(L["You"], card.you, youAndThemTip(card))
        v.trade = CC.TradeWord(card.trade)
    end,
    four = function(v, card)
        v.looter = withRows(card.looter, rows(rowOf(L["Slot"], card.slot)))
        v.slot = nil
        v.armorType = card.armorType.armor and card.armorType or nil
        v.you = CC.WordHalf(L["You"], card.you)
        v.them = CC.WordHalf(L["Them"], card.them)
        v.trade = CC.TradeWord(card.trade)
    end,
}

--- A card as `style` draws it: the card itself for `detailed`, else a copy reshaped (STYLED above).
--- @param card table CC.Group's or CC.History's answer
--- @param style any `window.cardStyle`
--- @return table view, with `style`
function CC.Styled(card, style)
    style = CC.Style(style)
    if style == "detailed" then return card end
    local v = {}
    for k, x in pairs(card) do v[k] = x end
    v.style = style
    STYLED[style](v, card)
    return v
end

-- ── the plain text of a card (the tests) ────────────────────────────────────────────────────

local function looterText(c)
    return c.you and (c.text .. " " .. c.you) or c.text
end

local function lineTwo(card, right)
    return ("%s · %s · %s  %s"):format(looterText(card.looter), card.slot.text, card.armorType.text, right.text)
end

local function youThem(card)
    return CC.HalfText(card.you) .. "  " .. CC.HalfText(card.them)
end

-- A reshaped half's text: `▲ Upgrade` (a word after its glyph), `You ▼4`, `Trade Likely`.
local function styledHalf(h)
    local parts = { h.label }
    local mark = h.glyph and (h.words and (h.glyph .. " " .. h.text) or (h.glyph .. h.text)) or h.text
    parts[#parts + 1] = mark
    return table.concat(parts, " ")
end

local function lineOne(card)
    local fresh = card.kind == "group" and CC.FreshMark(card.fresh) or nil
    return ("%s %s"):format(card.ilvl.text, card.item.text) .. (fresh and (" " .. fresh) or "")
end

-- Line 2's looter and the slot and type a style keeps, each after a dot.
local function styledLineTwo(v)
    local out = looterText(v.looter)
    if v.slot then out = out .. " · " .. v.slot.text end
    if v.armorType then out = out .. " · " .. v.armorType.text end
    return out
end

local function rightOf(v, key) return v[key] and ("  " .. v[key].text) or "" end

local STYLED_PLAIN = {
    two = function(v)
        local right = v.kind == "group" and v.ask or v.outcome
        return { lineOne(v), ("%s  %s  %s  %s"):format(looterText(v.looter), styledHalf(v.you), styledHalf(v.trade),
            right.text) }
    end,
    three = function(v)
        local two = styledLineTwo(v) .. (v.kind == "group" and ("  " .. v.ask.text) or rightOf(v, "outcome"))
        return { lineOne(v), two, styledHalf(v.you) .. "  " .. styledHalf(v.trade) .. rightOf(v, "time") }
    end,
    four = function(v)
        local two = styledLineTwo(v) .. (v.kind == "group" and ("  " .. v.ask.text) or rightOf(v, "outcome"))
        return { lineOne(v), two, styledHalf(v.trade) .. rightOf(v, "time"),
            styledHalf(v.you) .. "  " .. styledHalf(v.them) }
    end,
}

local PLAIN = {
    group = function(card)
        local fresh = CC.FreshMark(card.fresh)
        local one = ("%s %s"):format(card.ilvl.text, card.item.text) .. (fresh and (" " .. fresh) or "")
        return { one, lineTwo(card, card.ask), CC.HalfText(card.trade), youThem(card) }
    end,
    history = function(card)
        return { ("%s %s  %s"):format(card.ilvl.text, card.item.text, card.outcome.text), lineTwo(card, card.time),
            CC.HalfText(card.trade), youThem(card) }
    end,
}

--- A card's lines as plain text in a style (`detailed` when nil: four lines), each piece in order
--- (two spaces before a right-aligned one).
--- @param card table CC.Group's or CC.History's answer
--- @param style any `window.cardStyle`
--- @return table { line1, line2, ... } one per CC.Lines(style)
function CC.Plain(card, style)
    style = CC.Style(style)
    if style == "detailed" then return PLAIN[card.kind](card) end
    return STYLED_PLAIN[style](CC.Styled(card, style))
end

-- ── the header's short form ─────────────────────────────────────────────────────────────────

--- A header's short count: the drops the group holds for the tab, `1 of 2` while a filter hides some.
--- @param shown number
--- @param hidden table|nil { { drop, why }, ... }
--- @return string
function CC.Count(shown, hidden)
    shown = tonumber(shown) or 0
    local nHidden = type(hidden) == "table" and #hidden or 0
    if nHidden == 0 then return tostring(shown) end
    return L["%d of %d"]:format(shown, shown + nHidden)
end

local function shortHeader(group, shown, age, situationLabel, hidden, full)
    local M = CC.HEADER_MAX
    local parts, who, roles = WC.Place(group, situationLabel, M.who)
    local cut, any = false, false
    for i, role in ipairs(roles) do
        parts[i], cut = CC.Truncate(parts[i], M[role]); any = any or cut
    end
    local function push(v, max)
        if v then parts[#parts + 1], cut = CC.Truncate(v, max); any = any or cut end
    end
    push(age, M.age)
    push(CC.Count(shown, hidden), M.count)
    parts[#parts + 1] = who
    local key = who and NS.GroupPlace.Recorder(group)
    if key then any = select(2, CC.Truncate(key:match("^([^%-]+)") or key, M.who)) or any end
    return { text = table.concat(parts, " · "), tip = full.tip, cut = any }
end

--- A Drops header's short form (compact spec §2): `Instance · Boss · Difficulty ·
--- 3m · 2 · Recorder`, its tooltip the full view's (WC.Header). The chevron says whether
--- it is collapsed, so the text does not.
--- @param group table a feed group
--- @param shown number
--- @param now number|nil GetTime()
--- @param situationLabel string|nil
--- @param collapsed boolean
--- @param hidden table|nil
--- @param filter table|nil
--- @return table { text, tip, cut }
function CC.Header(group, shown, now, situationLabel, collapsed, hidden, filter)
    local full = WC.Header(group, shown, now, situationLabel, collapsed, hidden, filter)
    local age = (num(group.at) and num(now)) and CC.Age(now - group.at) or nil
    return shortHeader(group, shown, age, situationLabel, hidden, full)
end

--- A History header's short form: as CC.Header, its age in days once a day old (`2d`), its tooltip
--- the full view's (NS.WindowHistory.Header).
--- @param group table a History group
--- @param shown number
--- @param nowEpoch number|nil time()
--- @param situationLabel string|nil
--- @param collapsed boolean
--- @param hidden table|nil
--- @param filter table|nil
--- @return table { text, tip, cut }
function CC.HistoryHeader(group, shown, nowEpoch, situationLabel, collapsed, hidden, filter)
    local full = NS.WindowHistory.Header(group, shown, nowEpoch, situationLabel, collapsed, hidden, filter)
    local age = (num(group.at) and num(nowEpoch)) and CC.Age(nowEpoch - group.at) or nil
    return shortHeader(group, shown, age, situationLabel, hidden, full)
end
