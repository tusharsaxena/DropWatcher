-- tests/test_detail_card.lua — the detail card (design spec §11.3, board 02): the item header's
-- chips, the For you and For the looter comparisons, the trade estimate box and the actions
-- (modules/DetailCells.lua, pure) state by state, then the card built headless under the mock: a
-- row click expands it inline under its row and moves the rows below, one row at a time; every
-- line has a reason tooltip; each action goes through its host handler; the Edit message box.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local LINK = "|cffa335ee|Hitem:212::|h[Crown of Roaring Storms]|h|r"
local RING = "|cffa335ee|Hitem:213::|h[Band of Embers]|h|r"
local OLD = "|cffa335ee|Hitem:300::|h[Old Helm]|h|r"
local THEIRS = "|cffa335ee|Hitem:301::|h[Their Helm]|h|r"

local NONE = {}

local SETA = "Player-1-0000000A"

-- A judged drop as the feed records it (board 02): a cloth Hero helm, an upgrade for you over a
-- Champion helm, a downgrade for Seta against her Myth helm, likely tradeable in a key.
local function drop(over)
    local d = {
        id = 1, at = 100, link = LINK, isMine = false, sources = { chat = 1 }, situation = "mythicPlus",
        looter = { name = "Seta-Realm", guid = SETA, classFile = "PRIEST" },
        facts = { ilvl = 311, equipLoc = "INVTYPE_HEAD", quality = 4, classID = 4, subClassID = 1, bindType = 1,
            track = { name = "Hero", rank = 2, max = 6 },
            stats = { ITEM_MOD_INTELLECT_SHORT = 900, ITEM_MOD_HASTE_RATING_SHORT = 330,
                ITEM_MOD_MASTERY_RATING_SHORT = 120, EMPTY_SOCKET_PRISMATIC = 1, ITEM_MOD_CR_LIFESTEAL_SHORT = 50 } },
        me = { verdict = "upgrade", ilvlDelta = 19, scoreDelta = 2.4, reasons = {}, trackDelta = { tier = 1, rank = -4, sign = 1 },
            baseline = { link = OLD, ilvl = 292, track = { name = "Champion", rank = 6, max = 6 },
                stats = { ITEM_MOD_HASTE_RATING_SHORT = 200, ITEM_MOD_MASTERY_RATING_SHORT = 239 } } },
        them = { verdict = "downgrade", ilvlDelta = -13, reasons = {}, trackDelta = { tier = -1, rank = 1, sign = -1 },
            baseline = { link = THEIRS, ilvl = 324, track = { name = "Myth", rank = 1, max = 6 },
                stats = { ITEM_MOD_CRIT_RATING_SHORT = 80, ITEM_MOD_HASTE_RATING_SHORT = 235, ITEM_MOD_MASTERY_RATING_SHORT = 120 } } },
        trade = { state = "likely", reasonKey = "notUpgrade", args = { 311, 324 }, basis = "inspect", age = 40, rule = "personal" },
        inspect = { status = "fresh", at = 60 },
    }
    for k, v in pairs(over or {}) do
        if v == NONE then d[k] = nil else d[k] = v end
    end
    return d
end

local P = T.tipPlain   -- a tooltip row as read (feedback-21)

local function DC() return T.newAddon().DetailCells end

local function texts(list)
    local out = {}
    for _, c in ipairs(list) do out[#out + 1] = T.cardText(c) end
    return table.concat(out, ",")
end

local function byKey(list, key)
    for _, x in ipairs(list) do if x.key == key then return x end end
end

-- The Spec row's place on For the looter: after the Track row, which WoW Forever has not.
local SPEC_ROW = T.forever and 4 or 5

-- A side's or a chip strip's texts as a `,`-joined list, with WoW Forever's drop (clients-§6):
-- no upgrade track there (Forever port design §4.4), so no Track row and no track in a chip. The
-- `track` part of `want` (one item) is left out on Forever, `bare` its chip's Forever text.
local function perClient(want, track, bare)
    if not T.forever then return want end
    local out = {}
    for part in want:gmatch("[^,]+") do
        if part == track then
            if bare then out[#out + 1] = bare end
        else
            out[#out + 1] = part
        end
    end
    return table.concat(out, ",")
end

-- ── the header's chips ──────────────────────────────────────────────────────────────────────

test("cells: the header's chips name slot, armor, bind, track and rank, primary stat, socket and tertiary", function()
    local D = DC()
    local chips = D.Chips(drop())
    assertEqual(texts(chips), perClient("Head,Cloth,BoP,Hero 2/6 · 311,Int,Socket,Leech", "Hero 2/6 · 311", "311"))
    for _, c in ipairs(chips) do assertTrue(#c.tip >= 2, c.text .. " explains itself") end
    local warbound = D.Chips(drop({ facts = { ilvl = 311, equipLoc = "INVTYPE_FINGER", warbound = true } }))
    assertEqual(texts(warbound), "Finger,Jewelry,Warbound,311", "a ring's type is Jewelry (feedback-4 §3)")
    local bare = D.Chips(drop({ facts = NONE }))
    assertEqual(texts(bare), "–", "the slot always shows, even unread")
    assertTrue(bare[1].tip[2]:find("not loaded") ~= nil)
end)

-- Upgrade tracks are Retail's alone (Forever port design §4.4, clients-§4, §6): on WoW Forever
-- there is no Track row, no track in the item level chip or the Ilvl cell's tooltip, and no
-- {track} token; on Retail each is there. A drop that somehow carries a track is drawn without it.
test("tracks: no Track row or {track} token on Forever", function()
    local NS = T.newAddon()
    local retail = NS.Compat.ClientKey() == "retail"
    local D, WC = NS.DetailCells, NS.WindowCells
    assertEqual(byKey(D.ForYou(drop(), true).rows, "track") ~= nil, retail, "For you's Track row")
    assertEqual(byKey(D.ForLooter(drop(), { status = "fresh", at = 60 }, "Discipline", 100).rows, "track") ~= nil, retail,
        "For the looter's Track row")
    local chips = texts(D.Chips(drop()))
    assertEqual(chips:find("Hero 2/6", 1, true) ~= nil, retail, "the track in the item level chip: " .. chips)
    if not retail then
        assertEqual(chips, "Head,Cloth,BoP,311,Int,Socket,Leech")
        for _, c in ipairs(D.Chips(drop())) do assertTrue(#c.tip >= 2, c.text .. " explains itself") end
    end
    assertEqual(T.tipPlainJoined(WC.Ilvl(drop()).tip):find("track", 1, true) ~= nil, retail, "the Ilvl cell's tooltip")
    local tokens = {}
    for _, name in ipairs(NS.Constants.MESSAGE_TOKENS) do tokens[name] = true end
    assertEqual(tokens.track == true, retail, "the {track} token")
    local text = NS.Messaging.Expand("{item} {track}", { item = "[Crown]", track = "Hero" })
    assertEqual(text, retail and "[Crown] Hero" or "[Crown] {track}", "an unknown token on Forever is left as it is")
end)

-- ── the comparisons ─────────────────────────────────────────────────────────────────────────

test("cells: StatChange lists the secondary stats gained and lost, the largest first", function()
    local D = DC()
    local d = drop()
    assertEqual(D.StatChange(d.facts.stats, d.me.baseline.stats), "+130 Haste -119 Mastery")
    assertEqual(D.StatChange(d.facts.stats, d.them.baseline.stats), "+95 Haste -80 Crit")
    assertNil(D.StatChange({ ITEM_MOD_STAMINA_SHORT = 5 }, {}), "no secondary stat")
end)

test("cells: For you shows what it replaces, the ilvl, track and stat change, and Pawn's score", function()
    local D = DC()
    local side = D.ForYou(drop(), true)
    assertEqual(P(side.title), "FOR YOU")
    assertEqual(T.cardText(side.verdict), "▲ UPGRADE"); assertEqual(side.verdict.tone, "good")
    assertEqual(texts(side.rows), perClient("292 Old Helm,292 [arrow-right] 311 ▲ 19,Champion 6/6 [arrow-right] Hero 2/6 ▲,+130 Haste -119 Mastery,+2.4",
        "Champion 6/6 [arrow-right] Hero 2/6 ▲"))
    assertEqual(byKey(side.rows, "replaces").link, OLD)
    assertEqual(byKey(side.rows, "ilvl").tone, "good")
    for _, r in ipairs(side.rows) do assertTrue(#r.tip >= 2 and r.text ~= "", r.key) end
end)

test("cells: For you without a score says why: no scorer, Pawn or your weights not scored yet", function()
    local D = DC()
    local d = drop({ me = { verdict = "upgrade", ilvlDelta = 19, reasons = {}, baseline = { link = OLD, ilvl = 292 } } })
    local off = byKey(D.ForYou(d, "none").rows, "score")
    assertEqual(off.text, "–"); assertEqual(P(off.tip[2]), "• Score: no scorer in use (item level alone)")
    assertEqual(P(byKey(D.ForYou(d, false).rows, "score").tip[2]), "• Score: no scorer in use (item level alone)")
    assertEqual(P(byKey(D.ForYou(d, true).rows, "score").tip[2]), "• Score: not scored by Pawn yet")
    local w = byKey(D.ForYou(d, "weights").rows, "score")
    assertEqual(w.label, "Weights"); assertEqual(P(w.tip[2]), "• Score: your weights score nothing for this spec")
    assertEqual(P(w.tip[3]), "Set them in Settings, Comparison.", "where to set them, the closing hint")
    assertEqual(byKey(D.ForYou(d, "pawn").rows, "score").label, "Pawn")
    local track = byKey(D.ForYou(d, true).rows, "track")
    if T.forever then return assertNil(track, "no Track row on WoW Forever") end
    assertEqual(track.text, "Hero 2/6"); assertEqual(T.tipPlainJoined(track.tip), "Track | • This item: Hero 2/6 | • Worn: not read")
end)

test("cells: an empty slot and an unread baseline each say so, never blank", function()
    local D = DC()
    local empty = D.ForYou(drop({ me = { verdict = "upgrade", reasons = { { key = "emptySlot" } } } }), true)
    assertEqual(byKey(empty.rows, "replaces").text, "Empty slot")
    local unread = D.ForYou(drop({ me = { verdict = "unknown", reasons = { { key = "noBaseline" } } } }), true)
    assertEqual(texts(unread.rows), perClient("–,311,Hero 2/6,–,–", "Hero 2/6"))
    assertEqual(unread.verdict.text, "UNKNOWN")
    for _, r in ipairs(unread.rows) do assertTrue(#r.tip >= 2, r.key) end
end)

test("cells: For the looter compares their inspected gear and names their spec and the read's age", function()
    local D = DC()
    local side = D.ForLooter(drop(), { status = "fresh", at = 60 }, "Discipline", 100)
    assertEqual(P(side.title), "FOR LOOTER (SETA)")
    assertEqual(T.cardText(side.verdict), "▼ DOWNGRADE"); assertEqual(side.verdict.tone, "red", "one tone per verdict")
    assertEqual(texts(side.rows), perClient("324 Their Helm,324 [arrow-right] 311 ▼ 13,Myth 1/6 [arrow-right] Hero 2/6 ▼,+95 Haste -80 Crit,Discipline · inspected 40s ago",
        "Myth 1/6 [arrow-right] Hero 2/6 ▼"))
    local unread = D.ForLooter(drop({ them = NONE, inspect = { status = "pending" } }), nil, nil, 100)
    assertEqual(unread.verdict.text, "UNKNOWN")
    assertEqual(byKey(unread.rows, "spec").text, "spec unknown")
    assertEqual(P(byKey(unread.rows, "spec").tip[2]), "• Inspected: not yet")
    assertEqual(T.tipPlainJoined(byKey(side.rows, "spec").tip), "Spec | • Seta's spec: Discipline | • Inspected: 40s ago")
end)

-- feedback-21 H2: a looter who left the group is not `spec unknown`: the read the drop kept names
-- the spec, and the row says they are gone; with no read, the row says why there is none.
test("cells: a looter who left the group: the kept read's spec, else `not in your group`, never spec unknown", function()
    local D = DC()
    local kept = D.ForLooter(drop(), { status = "fresh", at = 60, specID = 256 }, "Discipline", 100, nil, true)
    local spec = byKey(kept.rows, "spec")
    assertEqual(spec.text, "Discipline · inspected 40s ago")
    assertEqual(T.tipPlainJoined(spec.tip), "Spec | • Seta's spec: Discipline | • Inspected: 40s ago | • Looter: not in your group")
    local none = byKey(D.ForLooter(drop({ them = NONE }), nil, nil, 100, nil, true).rows, "spec")
    assertEqual(none.text, "not in your group")
    assertEqual(T.tipPlainJoined(none.tip), "Spec | • Inspected: not yet | • Looter: not in your group")
end)

test("cells: on your own drop the looter's side is FOR THE GROUP, no Looter row, Upgrade for N then a row per member", function()
    local NS = T.newAddon()
    local D = NS.DetailCells
    local function cand(name, gain, base)
        return { guid = "G-" .. name, name = name .. "-Realm", status = "ready",
            eval = { verdict = "upgrade", ilvlDelta = gain, baseline = base, reasons = {} } }
    end
    local list = { a = cand("Butterz", 11, { ilvl = 300, name = "Bloodthorn Treads" }), b = cand("Seta", 4, { ilvl = 307 }) }
    local down = { verdict = "downgrade", ilvlDelta = -5, reasons = {} }
    local mine = D.ForLooter(drop({ isMine = true, them = NONE, me = down, candidates = list }), nil, nil, 100)
    assertEqual(mine.title, "FOR THE GROUP")
    assertEqual(mine.verdict.text, "Upgrade for 2"); assertEqual(mine.verdict.tone, "good")
    -- red under: a Looter row naming you in a box about everyone else
    assertNil(byKey(mine.rows, "mine"))
    local them = byKey(mine.rows, "them")
    assertEqual(them.text, "Upgrade for 2"); assertEqual(them.label, "Them"); assertEqual(mine.rows[1], them)
    -- Then each member it upgrades, best first (feedback-20): the name, the worn item, `from → to ▲ gain`.
    assertEqual(#mine.rows, 3)
    local b, s = mine.rows[2], mine.rows[3]
    assertEqual(b.key, "member"); assertEqual(b.label, "Butterz"); assertEqual(b.tone, "good")
    assertEqual(T.cardText(b), "300 [arrow-right] 311 ▲ 11"); assertEqual(b.arrow.tone, "good")
    assertEqual(s.label, "Seta"); assertEqual(T.cardText(s), "307 [arrow-right] 311 ▲ 4")
    -- One grid row per upgrade (feedback-7 spec §3); no class read, so the names are plain.
    assertEqual(T.tipText(them.tip[2]), "Butterz  300  Bloodthorn Treads  ▲11\nSeta  307  ▲4", "ranked by gain")
    -- The keep? rule: an upgrade for you reads Hidden until revealed.
    local kept = D.ForLooter(drop({ isMine = true, them = NONE, candidates = list }), nil, nil, 100)
    assertEqual(byKey(kept.rows, "them").text, "Hidden"); assertEqual(#kept.rows, 1, "no names while hidden")
    local revealed = D.ForLooter(drop({ isMine = true, them = NONE, candidates = list }), nil, nil, 100, true)
    assertEqual(byKey(revealed.rows, "them").text, "Upgrade for 2")
    local nobody = D.ForLooter(drop({ isMine = true, them = NONE, me = down, candidates = {} }), nil, nil, 100)
    assertEqual(nobody.verdict.text, "No upgrades"); assertEqual(nobody.verdict.tone, "muted")
    assertEqual(#nobody.rows, 1)
    -- Five upgrades: three names, then how many more, so the box's five lines hold them.
    local many = {}
    for i, n in ipairs({ "Aa", "Bb", "Cc", "Dd", "Ee" }) do many[n] = cand(n, 10 - i, { ilvl = 300 + i }) end
    local five = D.ForLooter(drop({ isMine = true, them = NONE, me = down, candidates = many }), nil, nil, 100)
    assertEqual(#five.rows, 5)
    assertEqual(five.rows[4].label, "Cc"); assertEqual(five.rows[5].key, "more")
    assertEqual(five.rows[5].text, "and 2 more: Offer shows all")
    -- Not tradeable: nobody can be offered it, so no names.
    local dead = D.ForLooter(drop({ isMine = true, them = NONE, me = down, candidates = list,
        trade = { state = "no", reasonKey = "warbound", basis = "bind" } }), nil, nil, 100)
    assertEqual(#dead.rows, 1)
end)

-- ── the trade box ───────────────────────────────────────────────────────────────────────────

test("cells: the trade box says the state, the reason, the rule in force and how fresh the data is", function()
    local D = DC()
    local b = D.TradeBox(drop(), "Mythic+")
    assertEqual(b.chip.text, "LIKELY TRADEABLE"); assertEqual(b.chip.tone, "good")
    assertEqual(b.text, "Personal loot: 311 is not an upgrade over the 324 Seta wears, so they may trade it.")
    assertEqual(b.meta, "Rule: personal loot, Mythic+ · Basis: inspect 40s ago")
    assertTrue(#b.tip >= 2)
    local boe = D.TradeBox(drop({ trade = { state = "yes", reasonKey = "boe", basis = "bind" } }), nil)
    assertEqual(boe.chip.text, "TRADEABLE"); assertEqual(boe.meta, "Basis: the item's bind")
    local none = D.TradeBox(drop({ trade = NONE }), nil)
    assertEqual(none.chip.text, "TRADE UNKNOWN"); assertEqual(none.text, "Not estimated yet.")
    local no = D.TradeBox(drop({ trade = { state = "no", reasonKey = "legacy", basis = "rule", rule = "legacy" } }), "PvP")
    assertEqual(no.chip.tone, "red", "No in the palette's red (feedback-7 spec §2)"); assertEqual(no.meta, "Rule: legacy loot, PvP · Basis: the content's rule")
end)

-- WoW Forever's one rule, `soulbound`, names a bind (Forever port design §4.6): a BoP drop's card
-- says it, but a BoE drop under it never reads "Rule: bind on pickup" (its own bind says BoE).
test("cells: the trade box names bind on pickup only on a soulbound drop, never on a BoE under the soulbound rule", function()
    local D = DC()
    local bop = D.TradeBox(drop({ trade = { state = "no", reasonKey = "soulbound", basis = "bind", rule = "soulbound" } }), "Raid")
    assertEqual(bop.meta, "Rule: bind on pickup, Raid · Basis: the item's bind")
    assertEqual(bop.text, "Bind on Pickup items can't change hands once looted.")
    local boe = D.TradeBox(drop({ trade = { state = "yes", reasonKey = "boe", basis = "bind", rule = "soulbound" } }), "Raid")
    assertEqual(boe.meta, "Basis: the item's bind")
end)

test("cells: the trade box reads Can't use in dim red, as the row does, on a drop none of your specs can use", function()
    local D = DC()
    local b = D.TradeBox(drop({ me = { verdict = "cantUse", reasons = { { key = "armorType" } } } }), "Mythic+")
    assertEqual(b.chip.text, "CAN'T USE"); assertEqual(b.chip.tone, "redMuted")
    assertEqual(b.tip[1], "Trade: Can't use", "the chip and its own tooltip agree")
    assertEqual(b.text, "Personal loot: 311 is not an upgrade over the 324 Seta wears, so they may trade it.", "the reason kept")
    local off = D.TradeBox(drop({ me = { verdict = "cantUse", reasons = {},
        offSpec = { specID = 65, mainSpecID = 66, verdict = "upgrade", ilvlDelta = 20 } } }), nil)
    assertEqual(off.chip.text, "LIKELY TRADEABLE", "an off-spec part is a use"); assertEqual(off.chip.tone, "good")
end)

-- ── the actions ─────────────────────────────────────────────────────────────────────────────

local OK_TRADE = { ok = true }
local FAR = { ok = false, reason = "range", text = "That player is out of trade range." }

test("cells: the actions, ready: Ask, Edit message, Link in chat, Trade; Retry waits on a fresh read", function()
    local D = DC()
    local acts = D.Actions(drop(), { askState = "ready", inspect = { status = "fresh", at = 60 }, now = 100, trade = OK_TRADE })
    -- the bare "Ask": the looter's name overflowed the button (the owner's feedback, 2026-11-24)
    assertEqual(texts(acts), "Ask,Edit message,Link in chat,Retry inspect,Trade")
    local on = {}
    for _, a in ipairs(acts) do on[#on + 1] = a.key .. "=" .. tostring(a.enabled) end
    assertEqual(table.concat(on, ","), "ask=true,edit=true,link=true,retry=false,trade=true")
    assertEqual(T.tipPlainJoined(byKey(acts, "retry").tip),
        "Retry inspect | • Inspected: 40s ago | • Read again: when it changes or grows old")
    for _, a in ipairs(acts) do assertTrue(#a.tip >= 2, a.key .. " says why") end
end)

test("cells: a collectible's Retry inspect is disabled: it is judged for you alone, so no inspect is asked for", function()
    local D = DC()
    local pet = drop({ me = { verdict = "newCollect", collect = true, category = "pet", reasons = {} },
        them = NONE, inspect = NONE })
    local retry = byKey(D.Actions(pet, { askState = "ready", now = 100, trade = OK_TRADE }), "retry")
    -- red under: drop the IsFeedOnly guard from DetailCells' noRetryReason
    assertFalse(retry.enabled)
    assertEqual(T.tipPlainJoined(retry.tip), "Retry inspect | • Why: collectibles are judged for you alone, not inspected")
end)

test("cells: a disabled action says why: Trade out of range, Retry already queued, Edit once asked", function()
    local D = DC()
    local acts = D.Actions(drop(), { askState = "sent", inspect = { status = "pending" }, now = 100, trade = FAR })
    local trade = byKey(acts, "trade")
    assertEqual(trade.text, "Trade · out of range"); assertFalse(trade.enabled)
    assertEqual(P(trade.tip[2]), "• Why: out of range")
    assertFalse(byKey(acts, "retry").enabled); assertEqual(P(byKey(acts, "retry").tip[2]), "• Inspect: already queued")
    assertEqual(byKey(acts, "ask").text, "Asked"); assertFalse(byKey(acts, "ask").enabled)
    assertFalse(byKey(acts, "edit").enabled); assertEqual(P(byKey(acts, "edit").tip[2]), "• Ask: already asked")
    local failed = D.Actions(drop(), { askState = "failed", inspect = { status = "failed", reason = "timeout" }, now = 100, trade = FAR })
    assertTrue(byKey(failed, "retry").enabled, "a failed inspect may be retried")
    assertTrue(byKey(failed, "edit").enabled, "a failed ask may be edited and sent again")
    assertEqual(byKey(failed, "ask").text, "Retry")
end)

test("cells: on your own drop Offer takes the Ask's place; Edit, Retry and Trade are off, each with its reason", function()
    local D = DC()
    local acts = D.Actions(drop({ isMine = true, them = NONE }), { askState = "ready", now = 100, trade = OK_TRADE })
    local offer = byKey(acts, "ask")
    assertTrue(offer.offer and offer.enabled, "Offer opens the Offer panel (feedback-5 spec §2)")
    assertEqual(offer.text, "Offer"); assertEqual(offer.state, "ready")
    assertEqual(offer.kind, "offer", "toned as an Offer: cyan while your move (feedback-6 spec §2)")
    assertTrue(byKey(D.Actions(drop(), { askState = "ready", now = 100 }), "ask").kind == nil, "an Ask is no Offer")
    for _, key in ipairs({ "edit", "retry", "trade" }) do
        local a = byKey(acts, key)
        assertFalse(a.enabled, key); assertTrue(#a.tip >= 2 and a.tip[2] ~= "", key)
        assertTrue(a.tip[2]:find("My drops", 1, true) == nil, key .. ": no word of My drops")
    end
    assertEqual(P(byKey(acts, "edit").tip[2]), "• Why: your own drop")
    assertEqual(T.tipPlainJoined(byKey(acts, "trade").tip), "Trade | • Why: your own drop | Offer shows who it would help, with an Offer for each.",
        "no word of the Offer panel's Trade button, which went with feedback-7 spec §0")
    local sent = D.Actions(drop({ isMine = true, them = NONE }), { now = 100, offerTone = "sent" })
    assertEqual(byKey(sent, "ask").text, "Offered"); assertEqual(byKey(sent, "ask").state, "sent")
    local dead = D.Actions(drop({ isMine = true, them = NONE, trade = { state = "no", reasonKey = "bonusRoll" } }), { now = 100 })
    assertFalse(byKey(dead, "ask").enabled, "a drop of yours that cannot be traded")
    -- No action in the first slot, gray, its reason in the tooltip (feedback-11 spec §1); an Ask too.
    local none = byKey(dead, "ask")
    assertEqual(none.text, "No action"); assertEqual(none.icon, "ban"); assertEqual(none.state, "none")
    assertEqual(T.tipPlainJoined(none.tip), "No action | • Why: not tradeable | • Rule: bonus roll loot | • Tradeable: no")
    local noAsk = byKey(D.Actions(drop({ me = { verdict = "downgrade", ilvlDelta = -5, reasons = {} } }),
        { askState = "ready", now = 100, trade = OK_TRADE }), "ask")
    assertEqual(noAsk.text, "No action"); assertEqual(noAsk.icon, "ban"); assertFalse(noAsk.enabled)
    assertEqual(noAsk.state, "none"); assertEqual(P(noAsk.tip[2]), "• Why: not an upgrade for you")
    assertTrue(byKey(acts, "hide") == nil, "no Hide this item (feedback-4 spec §2)")
    local legacy = D.Actions(drop({ trade = { state = "no", reasonKey = "legacy" } }), { askState = "ready", now = 100, trade = OK_TRADE })
    assertFalse(byKey(legacy, "trade").enabled, "an item its looter can't trade")
end)

-- ── the card, headless ──────────────────────────────────────────────────────────────────────

local function seed(NS, groups, drops)
    local byId = {}
    for _, d in ipairs(drops) do byId[d.id] = d end
    NS.LootFeed.Groups = function() return groups end
    NS.LootFeed.Get = function(id) return byId[id] end
    NS.LootFeed.Drops = function() return drops end
end

local GROUP = { key = "run:1", label = "Ara-Kara", kind = "run", situation = "mythicPlus", at = 90, drops = { 1, 2 } }

local function shownTable()
    local NS, _, m = T.enableAddon()
    m.__now = 100
    local d2 = drop({ id = 2, link = RING, looter = { name = "Littlewolf-Realm", guid = "Player-1-0000000B", classFile = "ROGUE" },
        facts = { ilvl = 298, equipLoc = "INVTYPE_FINGER", quality = 4 },
        me = { verdict = "sidegrade", ilvlDelta = 4, reasons = {} }, them = NONE, inspect = { status = "outOfRange" },
        trade = { state = "unknown", reasonKey = "noInspect", args = { "outOfRange" } } })
    seed(NS, { GROUP }, { drop(), d2 })
    NS.Inspect.Get = function(guid)
        if guid == SETA then return { status = "fresh", at = 60, specID = 256, gear = {} } end
    end
    NS.TradeHelper.CanTradeWith = function() return false, "range" end
    NS.WindowFilterBar.Set("group", "view", "all")
    NS.ShowWindow()
    return NS, NS.WindowGroup.Drawn(), m
end

local function rowFor(drawn, id)
    for _, r in ipairs(drawn.rows) do if r.dropId == id then return r end end
end

local function yOf(frame) return select(5, frame:GetPoint(1)) end

local function textOf(region) return region and region:GetText() end

test("card: a row click expands it inline; the rows below move down by the card's height", function()
    local NS, drawn = shownTable()
    local K = NS.Constants.WINDOW
    assertFalse(drawn.card:IsShown(), "nothing expanded at first")
    -- The lower row on screen (the more negative offset) is the one the card pushes down.
    local below = yOf(rowFor(drawn, 1)) < yOf(rowFor(drawn, 2)) and 1 or 2
    local before = yOf(rowFor(drawn, below))
    local top = below == 2 and 1 or 2
    rowFor(drawn, top):__fire("OnClick", "LeftButton")
    drawn = NS.WindowGroup.Drawn()
    assertTrue(drawn.card:IsShown()); assertEqual(drawn.cardDropId, top)
    assertEqual(NS.WindowGroup.Expanded(), top)
    -- a row is the bar's room taller while Trade window shows (feedback-5 spec §1); WoW Forever has
    -- no such column (Forever port design §4.4), so its row is the row height
    local WR = NS.WindowRows
    local rowH = T.forever and WR.ROW_H or WR.CountdownRowHeight(WR.ROW_H)
    assertEqual(yOf(drawn.card), yOf(rowFor(drawn, top)) - rowH, "right under its row")
    assertEqual(yOf(rowFor(drawn, below)), before - K.CARD_H, "the next row moves down")
    assertEqual(rowFor(drawn, top).chevron:GetTexture(), NS.Icon("chevron-up"), "the open row's chevron points up")
    assertEqual(rowFor(drawn, below).chevron:GetTexture(), NS.Icon("chevron-down"), "a closed row's points down")
    rowFor(drawn, top):__fire("OnClick", "LeftButton")
    drawn = NS.WindowGroup.Drawn()
    assertFalse(drawn.card:IsShown()); assertNil(NS.WindowGroup.Expanded())
    assertEqual(yOf(rowFor(drawn, below)), before)
end)

test("card: one row at a time; a click on a cell or the item button opens it too", function()
    local NS, drawn = shownTable()
    rowFor(drawn, 1).cells.slot:__fire("OnMouseUp", "LeftButton")
    assertEqual(NS.WindowGroup.Drawn().cardDropId, 1, "a cell click is a row click")
    rowFor(NS.WindowGroup.Drawn(), 2).cells.item.button:__fire("OnClick", "LeftButton")
    drawn = NS.WindowGroup.Drawn()
    assertEqual(drawn.cardDropId, 2, "the card moves: one row at a time")
    assertEqual(rowFor(drawn, 1).chevron:GetTexture(), NS.Icon("chevron-down"), "the row it left points down again")
end)

test("card: a header chip reads as a figure box: a muted label, the value in the body color or its own tone", function()
    local NS = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    local card = NS.WindowGroup.Drawn().card
    local function near(fs, r, g, b, why)
        local x, y, z = fs:GetTextColor()
        assertTrue(math.abs(x - r) + math.abs(y - g) + math.abs(z - b) < 1e-6, why)
    end
    local r, g, b = NS.SkinColor("text.body")
    -- red under: the value in the tables' plain tone
    near(card.chips[1].text, r, g, b, "the slot"); near(card.chips[4].text, r, g, b, "the item level")
    local paint, muted, good = NS.DetailCard.PaintChip, NS.SkinEscape("text.muted"), NS.Constants.TONE.good
    -- red under: a label in its value's color, or a value whose tone means something repainted
    paint(card.chips[1], { text = "Collected 0/3", value = "0/3", tone = "good" })
    assertEqual(textOf(card.chips[1].text), muted .. "Collected |r0/3")
    near(card.chips[1].text, good.r, good.g, good.b, "a state's own tone")
    -- a translation that puts the label after its value
    paint(card.chips[1], { text = "620 ilvl", value = "620", tone = "plain" })
    assertEqual(textOf(card.chips[1].text), "620" .. muted .. " ilvl|r")
    near(card.chips[1].text, r, g, b, "plain is the body color")
    -- the verdict badges keep their tones, and have no label
    near(card.me.verdict.text, good.r, good.g, good.b, "the verdict's tone")
end)

test("card: the header, both comparisons and the trade box are painted, each with a reason", function()
    local NS = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    local card = NS.WindowGroup.Drawn().card
    local W = NS.Window
    assertEqual(textOf(card.name), "Crown of Roaring Storms"); assertEqual(card.icon.link, LINK)
    assertEqual(textOf(card.chips[1].text), "Head"); assertEqual(textOf(card.chips[4].text), T.forever and "311" or "Hero 2/6 · 311")
    assertTrue(card.chips[7]:IsShown()); assertFalse(card.chips[8]:IsShown())
    assertEqual(P(textOf(card.me.title)), "FOR YOU"); assertEqual(textOf(card.me.verdict.text), "UPGRADE")
    assertEqual(T.marks(textOf(card.me.rows[2].value)), "292 [arrow-right] 311")
    assertEqual(card.me.rows[1].item.link, OLD); assertTrue(card.me.rows[1].item:IsShown())
    assertEqual(P(textOf(card.them.title)), "FOR LOOTER (SETA)")
    assertEqual(textOf(card.them.rows[SPEC_ROW].value), "Discipline · inspected 40s ago")
    assertEqual(textOf(card.trade.chip.text), "LIKELY TRADEABLE")
    assertEqual(textOf(card.trade.meta), "Rule: personal loot, Mythic+ · Basis: inspect 40s ago")
    for _, c in ipairs(card.chips) do
        if c:IsShown() then assertTrue(#W.TooltipOf(c) >= 2) end
    end
    for _, side in ipairs({ card.me, card.them }) do
        assertTrue(#W.TooltipOf(side.verdict) >= 2)
        for _, r in ipairs(side.rows) do
            if r:IsShown() then
                assertTrue(#W.TooltipOf(r) >= 2, r.key .. " explains itself")
                assertTrue((textOf(r.value) or "") ~= "", r.key .. " is not blank")
            end
        end
    end
    assertTrue(#W.TooltipOf(card.trade) >= 3)
    assertTrue(card.nameTip.showItem and card.nameTip.itemButton.link ~= nil, "the name shows the real item tooltip")
end)

-- feedback-21 H5: the card's marks are the table's glyphs, its titles name their subject in the
-- muted gold, the Stats row colors each value by sign and each stat by name, and Replaces reads the
-- item level first, the name in its quality color.
local function code(NS, tone)
    local t = NS.Constants.TONE[tone]
    local function hex(v) return ("%02x"):format(math.floor(v * 255 + 0.5)) end
    return "|cff" .. hex(t.r) .. hex(t.g) .. hex(t.b)
end

test("cells: the titles name YOU and LOOTER in the muted gold, the looter's name in its class color", function()
    local NS = T.newAddon()
    local D = NS.DetailCells
    local gold = code(NS, "mutedGold")
    assertEqual(D.ForYou(drop(), true).title, "FOR " .. gold .. "YOU|r")
    local title = D.ForLooter(drop(), nil, nil, 100).title
    assertEqual(title, "FOR " .. gold .. "LOOTER|r (" .. NS.TipMarks.ClassName("SETA", "PRIEST") .. ")")
    local plain = D.ForLooter(drop({ looter = { name = "Seta-Realm", guid = SETA } }), nil, nil, 100).title
    assertEqual(plain, "FOR " .. gold .. "LOOTER|r (SETA)", "no class known: the name plain")
end)

test("cells: the Stats row colors each value by its sign and each stat's name in its own color", function()
    local NS = T.newAddon()
    local D, C = NS.DetailCells, NS.Constants
    local stats = byKey(D.ForYou(drop(), true).rows, "stats")
    assertEqual(stats.text, code(NS, "greenMuted") .. "+130|r " .. code(NS, "statHaste") .. "Haste|r "
        .. code(NS, "redMuted") .. "-119|r " .. code(NS, "statMastery") .. "Mastery|r")
    assertEqual(P(stats.tip[2]), "• Secondary stats: +130 Haste -119 Mastery", "the tooltip's value stays plain")
    -- One fixed color per secondary stat, each its own and none the values' green or red.
    local seen = {}
    for _, key in ipairs({ "ITEM_MOD_CRIT_RATING_SHORT", "ITEM_MOD_HASTE_RATING_SHORT", "ITEM_MOD_MASTERY_RATING_SHORT",
        "ITEM_MOD_VERSATILITY" }) do
        local tone = C.STAT_TONE[key]
        assertTrue(C.TONE[tone] ~= nil, key .. " has a color")
        local hex = code(NS, tone)
        assertNil(seen[hex], key .. "'s color is its own"); seen[hex] = true
    end
    assertNil(seen[code(NS, "greenMuted")]); assertNil(seen[code(NS, "redMuted")])
end)

test("cells: Replaces reads the item level, then the icon, then the name in its quality color", function()
    local NS, _, m = T.newAddon()
    local D = NS.DetailCells
    local rep = byKey(D.ForYou(drop(), true).rows, "replaces")
    assertEqual(rep.lead, "292"); assertEqual(rep.link, OLD)
    assertEqual(rep.text, "|cffa335eeOld Helm|r", "the link's own quality color")
    m.ITEM_QUALITY_COLORS = { [3] = { r = 0, g = 0x70 / 255, b = 0xdd / 255 } }
    local q = byKey(D.ForYou(drop({ me = { verdict = "upgrade", ilvlDelta = 19, reasons = {},
        baseline = { link = "|Hitem:300::|h[Old Helm]|h", ilvl = 292, quality = 3 } } }), true).rows, "replaces")
    m.ITEM_QUALITY_COLORS = nil
    assertEqual(q.text, "|cff0070ddOld Helm|r", "the baseline's quality color")
end)

test("card: the glyphs are drawn in the monospace face; Replaces puts its item level before the icon", function()
    local NS = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    local card = NS.WindowGroup.Drawn().card
    local C = NS.Constants
    local chip = card.me.verdict
    assertTrue(chip.glyph:IsShown()); assertEqual(textOf(chip.glyph), "▲"); assertEqual(chip.glyph:GetFont(), C.FONT_MONO)
    assertEqual(card.me.rows[2].glyph:GetFont(), C.FONT_MONO)
    assertEqual(textOf(card.me.rows[2].glyph), "▲"); assertEqual(textOf(card.me.rows[2].glyphText), "19")
    local r, g, b = card.me.rows[2].glyph:GetTextColor()
    assertEqual(("%.2f %.2f %.2f"):format(r, g, b), ("%.2f %.2f %.2f"):format(C.TONE.good.r, C.TONE.good.g, C.TONE.good.b))
    assertEqual(textOf(card.them.verdict.glyph), "▼")
    if not T.forever then assertEqual(textOf(card.them.rows[3].glyph), "▼", "the Track row's") end
    assertFalse(card.me.rows[SPEC_ROW - 1].glyph:IsShown(), "Stats has no glyph")
    assertFalse(card.trade.chip.glyph:IsShown(), "the trade chip has none")
    local rep = card.me.rows[1]
    assertTrue(rep.lead:IsShown()); assertEqual(textOf(rep.lead), "292")
    assertTrue(rep.item.__points[1][4] > NS.Constants.WINDOW.SIDE_LABEL, "the icon after the item level")
    -- No verdict texture is left on the card.
    for _, side in ipairs({ card.me, card.them }) do
        assertNil(textOf(side.verdict.text):find("arrow%-"), "the chip")
        for _, row in ipairs(side.rows) do
            if row:IsShown() then
                local t = textOf(row.value) or ""
                assertNil(t:find("arrow%-up") or t:find("arrow%-down"), row.key)
            end
        end
    end
end)

-- A trinket on both sides (feedback-21 H7): you wear 321/300, Seta 324/296; the drop is 311.
local TRINKET_FACTS = { ilvl = 311, equipLoc = "INVTYPE_TRINKET", quality = 4 }
local MY_TRINKETS = { [13] = { link = OLD, ilvl = 321 }, [14] = { link = RING, ilvl = 300 } }
local HER_TRINKETS = { [13] = { link = THEIRS, ilvl = 324 }, [14] = { link = RING, ilvl = 296 } }

local function trinketDrop()
    return drop({ facts = TRINKET_FACTS, me = { verdict = "upgrade", ilvlDelta = 11, either = true, reasons = {}, baseline = { link = RING, ilvl = 300 } },
        them = { verdict = "upgrade", ilvlDelta = 15, either = true, reasons = {}, baseline = { link = RING, ilvl = 296 } } })
end

test("cells: on a two-item slot read in full, Item level is each worn item's level and mark; Replaces the one taken off (H7)", function()
    local D = DC()
    local il = byKey(D.ForYou(trinketDrop(), true, nil, MY_TRINKETS).rows, "ilvl")
    assertEqual(il.text, "321"); assertEqual(il.tone, "plain")
    assertEqual(il.arrow.glyph .. il.arrow.text, "▼10"); assertEqual(il.arrow.tone, "red")
    assertEqual(P(il.more.text), "/ 300"); assertEqual(il.more.arrow.glyph .. il.more.arrow.text, "▲11")
    assertEqual(il.more.arrow.tone, "good", "each part in its own tone")
    assertEqual(P(il.tip[3]), "• Worn: 321 / 300"); assertEqual(P(il.tip[4]), "• Change: -10 / +11")
    local rep = byKey(D.ForYou(trinketDrop(), true, nil, MY_TRINKETS).rows, "replaces")
    assertEqual(rep.lead, "300", "Replaces still names the one the drop takes off"); assertNil(rep.arrow)
    local them = byKey(D.ForLooter(trinketDrop(), { status = "fresh", at = 60, gear = HER_TRINKETS }, "Shadow", 100).rows, "ilvl")
    assertEqual(them.text, "324"); assertEqual(them.arrow.glyph .. them.arrow.text, "▼13")
    assertEqual(them.more.arrow.glyph .. them.more.arrow.text, "▲15")
    -- One mark: no gear given, one slot read, a single slot.
    assertNil(byKey(D.ForYou(trinketDrop(), true).rows, "ilvl").more)
    assertNil(byKey(D.ForYou(trinketDrop(), true, nil, { [13] = MY_TRINKETS[13] }).rows, "ilvl").more)
    local helm = byKey(D.ForYou(drop(), true, nil, MY_TRINKETS).rows, "ilvl")
    assertNil(helm.more); assertEqual(helm.arrow.glyph .. helm.arrow.text, "▲19")
end)

test("card: a dual Item level paints its second part after the first mark, in the monospace face (H7)", function()
    local NS = shownTable()
    local C = NS.Constants
    NS.Gear.Snapshot = function() return { equipped = MY_TRINKETS } end
    local d = trinketDrop()
    NS.LootFeed.Get = function(id) return id == 1 and d or nil end
    NS.LootFeed.Drops = function() return { d } end
    NS.WindowGroup.ToggleExpand(1)
    local r = NS.WindowGroup.Drawn().card.me.rows[2]
    assertEqual(textOf(r.value), "321"); assertEqual(textOf(r.glyph), "▼"); assertEqual(textOf(r.glyphText), "10")
    assertTrue(r.moreText:IsShown()); assertEqual(T.tipPlain(textOf(r.moreText)), "/ 300")
    assertTrue(r.glyph2:IsShown()); assertEqual(r.glyph2:GetFont(), C.FONT_MONO)
    assertEqual(textOf(r.glyph2), "▲"); assertEqual(textOf(r.glyphText2), "11")
    assertEqual(select(2, r.glyphText2:GetTextColor()), C.TONE.good.g)
    assertEqual(r.moreText.__points[1][2], r.glyphText, "after the first mark")
    assertFalse(NS.WindowGroup.Drawn().card.me.rows[3].moreText:IsShown(), "Track keeps one mark")
end)

-- feedback-21 H2, painted: the broker forgot the looter (they left, the roster event pruned them);
-- the card reads the drop's own copy of the read, its spec named, and says the looter is gone.
test("card: a looter who left the group: the Spec row reads the drop's kept read, not spec unknown", function()
    local NS = shownTable()
    NS.Inspect.Get = function() return nil end
    NS.LootFeed.Get(1).inspect = { status = "fresh", at = 60, specID = 256, gear = {} }
    NS.WindowGroup.ToggleExpand(1)
    local spec = NS.WindowGroup.Drawn().card.them.rows[SPEC_ROW]
    assertEqual(textOf(spec.value), "Discipline · inspected 40s ago")
    assertEqual(T.tipPlainJoined(NS.Window.TooltipOf(spec)),
        "Spec | • Seta's spec: Discipline | • Inspected: 40s ago | • Looter: not in your group")
end)

test("card: the actions go through their host handlers; Trade is off with its reason", function()
    local NS, _, m = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    local a = NS.WindowGroup.Drawn().card.actions
    local asked, inspected, opened = {}, {}, 0
    NS.Asks.Press = function(kind, target, id, opts) asked[#asked + 1] = { kind, target, id, opts }; return "sent" end
    NS.Inspect.Request = function(guid, priority) inspected[#inspected + 1] = { guid, priority }; return "pending" end
    NS.TradeHelper.Open = function() opened = opened + 1; return true end
    assertEqual(textOf(a.ask.label), "Ask")
    a.ask:__fire("OnClick")
    assertEqual(table.concat({ asked[1][1], asked[1][2], asked[1][3] }, ","), "ask,Seta-Realm,1")
    a.link:__fire("OnClick")
    assertEqual(m.chatLinks[#m.chatLinks], LINK)
    assertFalse(a.retry:IsEnabled(), "a fresh read is not retried")
    NS.RetryInspect(1)
    assertEqual(inspected[1][1], SETA); assertEqual(inspected[1][2], NS.Inspect.PRIORITY.looter)
    assertFalse(a.trade:IsEnabled()); assertEqual(textOf(a.trade.label), "Trade · out of range")
    assertEqual(P(NS.Window.TooltipOf(a.trade)[2]), "• Why: out of range")
    NS.TradeHelper.CanTradeWith = function() return true end
    NS.Window.Refresh()
    a = NS.WindowGroup.Drawn().card.actions
    assertTrue(a.trade:IsEnabled())
    a.trade:__fire("OnClick")
    assertEqual(opened, 1)
    for _, b in pairs(a) do assertTrue(#NS.Window.TooltipOf(b) >= 2, b.key .. " has a tooltip") end
end)

test("card: the card has no Hide this item; its row stays", function()
    local NS = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    local drawn = NS.WindowGroup.Drawn()
    assertTrue(drawn.card.actions.hide == nil)
    assertTrue(drawn.card:IsShown()); assertTrue(rowFor(drawn, 1) ~= nil)
end)

test("card: a filtered-out or collapsed row hides its card; it comes back with the row", function()
    local NS = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    NS.WindowFilterBar.Set("group", "search", "littlewolf")
    assertFalse(NS.WindowGroup.Drawn().card:IsShown())
    NS.WindowFilterBar.Set("group", "search", "")
    assertTrue(NS.WindowGroup.Drawn().card:IsShown(), "the row is back, and still expanded")
    NS.WindowGroup.Drawn().headers[1]:__fire("OnClick")
    assertFalse(NS.WindowGroup.Drawn().card:IsShown())
end)

test("card: Edit message opens the box with the ask filled in; Send asks with the edited text", function()
    local NS = shownTable()
    NS.WindowGroup.ToggleExpand(1)
    local asked
    NS.Asks.Preview = function(kind, target, id)
        assertEqual(kind .. "," .. target .. "," .. id, "ask,Seta-Realm,1")
        return { text = "Hi Seta, could I have it?", length = 25 }
    end
    NS.Asks.Press = function(_, _, _, opts) asked = opts; return "sent" end
    NS.WindowGroup.Drawn().card.actions.edit:__fire("OnClick")
    local e = NS.DetailCard.Editor()
    assertTrue(e:IsShown())
    assertEqual(textOf(e.title), "Edit message to Seta")
    assertEqual(e.box:GetText(), "Hi Seta, could I have it?")
    assertEqual(textOf(e.counter), "25 / 255 bytes"); assertTrue(e.send:IsEnabled())
    e.box:SetText(string.rep("x", 256))
    e.box:__fire("OnTextChanged")
    assertFalse(e.send:IsEnabled(), "over the chat limit")
    e.box:SetText("Could I have it?")
    e.box:__fire("OnTextChanged")
    e.send:__fire("OnClick")
    assertEqual(asked.text, "Could I have it?")
    assertFalse(e:IsShown())
    assertTrue(#NS.Window.TooltipOf(e.send) >= 2 and #NS.Window.TooltipOf(e.cancel) >= 2)
end)

test("card: with Edit before sending on, the row's Ask opens the box; its Send asks; a queued ask still cancels", function()
    local NS = shownTable()
    local pressed = {}
    NS.Asks.Preview = function() return { text = "Hi Seta, could I have it?", length = 25 } end
    NS.Asks.Press = function(kind, _, _, opts) pressed[#pressed + 1] = { kind = kind, opts = opts }; return "sent" end
    assertEqual(NS.PressAsk(1), "sent", "off by default: the press sends")
    NS.SchemaRuntime.Set("messages.editFirst", true)
    assertEqual(NS.PressAsk(1), "editing")
    assertEqual(#pressed, 1, "nothing sent yet")
    local e = NS.DetailCard.Editor()
    assertTrue(e:IsShown()); assertEqual(textOf(e.title), "Edit message to Seta")
    e.send:__fire("OnClick")
    assertEqual(#pressed, 2); assertEqual(pressed[2].opts.text, "Hi Seta, could I have it?")
    assertFalse(e:IsShown(), "the box's own send does not open it again")
    NS.Asks.StateOf = function() return "queued" end
    NS.PressAsk(1)
    assertEqual(#pressed, 3, "a queued ask is pressed through, to cancel it")
    assertTrue(pressed[3].opts == nil)
end)

-- SD-SK-DW (the owner's U-19 of 2026-11-20): the Edit message box's typed text is skinned, the skin's
-- body face and its `input.text`, repainted on a switch; Ignore fonts gives chat's face back. red
-- under: the box left on ChatFontNormal with no skin call (the rollout's D6).
test("card: the Edit message box's text takes the skin's face and input text color, and follows a switch", function()
    local NS, _, m = T.enableAddon()
    m.__now = 100
    seed(NS, { GROUP }, { drop() })
    NS.WindowFilterBar.Set("group", "view", "all")
    NS.ShowWindow()
    NS.Asks.Preview = function() return { text = "Hi", length = 2 } end
    local e = NS.DetailCard.OpenEditor(1, "ask")
    local Skin = m.LibStub("LibKa0s-Skin-1.0")
    local rec = Skin.painted[e.box]
    assertTrue(rec ~= nil and rec.calls.Font ~= nil, "the box's face through the skin's S.Font")
    local seen
    e.box.SetTextColor = function(_, r, g, b) seen = { r, g, b } end
    NS.SkinRepaint()
    local r, g, b = NS.Skin.Color("input.text")
    assertTrue(seen ~= nil and seen[1] == r and seen[2] == g and seen[3] == b, "the skin's input text color")
    Skin:SetChoice("DropWatcher", "ka0s", "obsidian")
    r, g, b = NS.Skin.Color("input.text")
    assertTrue(seen[1] == r and seen[2] == g and seen[3] == b, "and the next skin's after a switch")
end)

test("card: the Edit message box says why when the ask would be refused, and Cancel closes it", function()
    local NS = shownTable()
    NS.Asks.Preview = function() return nil, "offline" end
    local e = NS.DetailCard.OpenEditor(1)
    assertEqual(textOf(e.counter), "Can't ask: the looter is offline.")
    assertFalse(e.send:IsEnabled())
    e.cancel:__fire("OnClick")
    assertFalse(e:IsShown())
end)

test("card: with Edit before sending on, a direct Ask on a feed-only collectible opens the box with a worded refusal", function()
    local NS = shownTable()
    NS.Collectibles.IsFeedOnly = function() return true end
    NS.SchemaRuntime.Set("messages.editFirst", true)
    -- red under: drop `collectible` from DetailCard's EDIT_REFUSAL (the box reads the raw key)
    assertEqual(NS.PressAsk(1), "editing")
    local e = NS.DetailCard.Editor()
    assertTrue(e:IsShown())
    assertEqual(textOf(e.counter), "Can't ask: collectibles are judged for you alone.")
    assertFalse(e.send:IsEnabled())
end)

test("card: the Edit message box words a refusal it has no line for, the raw key in the debug log only", function()
    local NS = shownTable()
    NS.Asks.Preview = function() return nil, "someNewReason" end
    local logged = {}
    NS.Debug = function(_, fmt, ...) logged[#logged + 1] = fmt:format(...) end
    local e = NS.DetailCard.OpenEditor(1)
    -- red under: put `tostring(why)` back as DetailCard.OpenEditor's last fallback
    assertEqual(textOf(e.counter), "Can't ask: it could not be sent.")
    assertTrue(logged[#logged]:find("someNewReason", 1, true) ~= nil, "the raw key is in the debug log")
end)

-- ── the host handlers ───────────────────────────────────────────────────────────────────────

test("card: RetryInspect and TradeWithLooter say why they did nothing", function()
    local NS, _, m = T.enableAddon()
    seed(NS, { GROUP }, { drop({ isMine = true }) })
    assertNil(NS.RetryInspect(1))
    assertTrue(m.prints[#m.prints]:find("Nobody to inspect") ~= nil)
    local ok, reason = NS.TradeWithLooter(1)
    assertFalse(ok); assertEqual(reason, "noTarget")
    assertTrue(m.prints[#m.prints]:find("No trade: That player is not in your group.", 1, true) ~= nil)
    seed(NS, { GROUP }, { drop() })
    NS.TradeHelper.Open = function() return false, "combat" end
    NS.TradeWithLooter(1)
    assertTrue(m.prints[#m.prints]:find("You cannot trade in combat.", 1, true) ~= nil)
    NS.SchemaRuntime.Set("enabled", false)
    assertNil(NS.RetryInspect(1))
end)

test("card: RetryInspect refuses a collectible: it is judged for you alone, so the looter is not inspected", function()
    local NS, _, m = T.enableAddon()
    seed(NS, { GROUP }, { drop({ me = { verdict = "newCollect", collect = true, category = "pet", reasons = {} },
        them = NONE, inspect = NONE }) })
    local asked = 0
    NS.Inspect.Request = function() asked = asked + 1; return "pending" end
    -- red under: drop the IsFeedOnly guard from NS.RetryInspect
    assertNil(NS.RetryInspect(1))
    assertEqual(asked, 0, "no inspect is queued")
    assertTrue(m.prints[#m.prints]:find("Collectibles are judged for you alone.", 1, true) ~= nil)
end)
