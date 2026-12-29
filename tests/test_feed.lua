-- tests/test_feed.lua — modules/LootFeed.lua (design spec §3, §5.3, §6): the three sources
-- (CHAT_MSG_LOOT, ENCOUNTER_LOOT_RECEIVED, C_LootHistory) and their dedupe, the encounter and
-- keystone-run grouping, the gate order (situation, filters, the verdict for you, the quality gate,
-- then the inspect request, the looter's verdict and the trade estimate), your own drops and their
-- candidates, the item load, DropAdded and DropUpdated (inspect, gear, source, score), Add, the
-- test feed, the cap, secrets and the stand-down.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local BRAKK, LYRA = "Player-1-0000000A", "Player-2-0000000B"
local ME = "Player-1-00000001"

local function link(id) return ("|cnIQ4:|Hitem:%d::::::::90:::::|h[Item %d]|h|r"):format(id, id) end

local function def(equipLoc, ilvl, extra)
    local d = { name = "Item", quality = 4, ilvl = ilvl, equipLoc = equipLoc, classID = 4, subClassID = 0,
        bindType = 1, stats = {} }
    for k, v in pairs(extra or {}) do d[k] = v end
    return d
end

local function ring(ilvl, extra) return def("INVTYPE_FINGER", ilvl, extra) end

local function row(guid, name, realm, classFile)
    return { guid = guid, name = name, realm = realm, class = classFile, classFile = classFile }
end

-- Inside a Heroic dungeon (a tracked situation), unless the seed says otherwise.
local function dungeon(m)
    m.__context.inInstance, m.__context.instanceType = true, "party"
    m.instance = { name = "The Rookery", difficultyID = 2 }
end

-- An enabled instance in a party in a dungeon: the player wears two 600 rings; Brakk (party1, a
-- warrior on the player's realm) and Lyra (party2, a priest from Mock 52) are in the group.
local function party(seed)
    local NS, _, m = T.enableAddon({ mock = function(m)
        dungeon(m)
        if seed then seed(m) end
    end })
    m.addItem(link(100), ring(600))
    m.addItem(link(101), ring(600))
    m.inventory.player[11], m.inventory.player[12] = link(100), link(101)
    m.setGroup({ row(BRAKK, "Brakk", nil, "WARRIOR"), row(LYRA, "Lyra", "Mock 52", "PRIEST") })
    NS.Roster.Refresh("test")    -- read directly, so no inspect warm-up is armed
    return NS, m, NS.LootFeed
end

-- What Brakk wears, as the client holds it once inspected (the fast path reads it at once: the
-- neck, both rings and both trinkets are held, which only inspect data shows).
local function brakkWears(m, ilvl)
    m.addItem(link(200), ring(ilvl))
    m.addItem(link(201), ring(ilvl))
    m.addItem(link(202), def("INVTYPE_NECK", ilvl))
    m.addItem(link(203), def("INVTYPE_TRINKET", ilvl))
    m.addItem(link(204), def("INVTYPE_TRINKET", ilvl))
    m.inventory.party1 = { [2] = link(202), [11] = link(200), [12] = link(201), [13] = link(203),
        [14] = link(204) }
end

-- Every DropAdded and DropUpdated, in order, on a receiver of its own.
local function listen(NS)
    local seen = { added = {}, updated = {} }
    local target = NS.Bus:NewTarget()
    target:RegisterMessage(NS.MSG.DROP_ADDED, function(_, id) seen.added[#seen.added + 1] = id end)
    target:RegisterMessage(NS.MSG.DROP_UPDATED, function(_, id, cause)
        seen.updated[#seen.updated + 1] = id .. ":" .. tostring(cause)
    end)
    return seen
end

local function chat(m, text)
    return m.__fire("CHAT_MSG_LOOT", text, "", "", "", "", "", 0, 0, "", 0, 1, nil)
end

local function brakkLoots(m, id) chat(m, "Brakk receives loot: " .. link(id) .. ".") end

local function encounterLoot(m, encounterID, id, name, classFile)
    m.__fire("ENCOUNTER_LOOT_RECEIVED", encounterID, id, link(id), 1, name, classFile)
end

local function only(LF)
    local drops = LF.Drops()
    assertEqual(#drops, 1, "one drop")
    return drops[1]
end

local function sources(rec)
    local out = {}
    for k in pairs(rec.sources) do out[#out + 1] = k end
    table.sort(out)
    return table.concat(out, ",")
end

local function installSecrets(m)
    m.issecretvalue = T.isSecret
    m.canaccessvalue = function(v) return not T.isSecret(v) end
end

-- ---------------------------------------------------------------------------------------------
-- One group drop, end to end
-- ---------------------------------------------------------------------------------------------

test("feed: a member's loot is added once, judged for you, and asks for the looter's inspect", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    local rec = only(LF)
    assertEqual(table.concat(seen.added, ","), tostring(rec.id))
    assertEqual(rec.looter.guid, BRAKK); assertEqual(rec.looter.name, T.rosterName("Brakk"))
    assertFalse(rec.isMine); assertEqual(rec.source, "chat"); assertEqual(rec.situation, "dungeon")
    assertEqual(rec.me.verdict, "upgrade", "620 against your 600 ring")
    assertEqual(rec.quality.reason, "atThreshold")
    assertNil(rec.them, "no inspect read yet")
    assertEqual(rec.inspect.status, "pending")
    if T.forever then   -- a BoP drop is soulbound there, whatever the looter wears (design §4.6)
        assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "soulbound")
    else
        assertEqual(rec.trade.state, "unknown"); assertEqual(rec.trade.reasonKey, "noInspect")
    end
    assertEqual(NS.Inspect.QueueState().queued, 1, "the looter queued at looter priority")
end)

test("feed: the looter's inspect re-judges the drop: their verdict and the trade estimate", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    brakkWears(m, 630)
    m.advance(0)    -- the fast path: every link readable without an inspect
    local rec = only(LF)
    assertEqual(NS.Inspect.Get(BRAKK).status, "cached")
    assertEqual(rec.them.verdict, "downgrade", "620 against Brakk's 630")
    assertEqual(rec.inspect.status, "cached")
    if T.forever then
        assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "soulbound")
    else
        assertEqual(rec.trade.state, "likely"); assertEqual(rec.trade.reasonKey, "notUpgrade")
    end
    assertEqual(table.concat(seen.updated, ","), rec.id .. ":inspect")
end)

-- feedback-21 H2: the owner's Senathein. The read judged the drop, then the group broke up; the
-- roster event drops the broker's entry, and the card read Spec `spec unknown` and the Them cell
-- `Slot: nothing read yet` beside a verdict judged from that read.
test("feed: a looter who leaves the group keeps the read the drop was judged with: spec and worn gear", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    m.inspect.specs.party1 = 71
    brakkWears(m, 630)
    m.advance(0)
    local rec = only(LF)
    assertEqual(rec.them.verdict, "downgrade")
    m.setGroup({ row(LYRA, "Lyra", "Mock 52", "PRIEST") })
    m.__fire("GROUP_ROSTER_UPDATE")
    assertNil(NS.Inspect.Get(BRAKK), "the broker forgets a member who left")
    local insp, kept = NS.TestMode.InspectOf(rec)
    assertTrue(kept, "the drop's own copy of the read")
    assertEqual(insp.specID, 71); assertEqual(insp.status, "cached")
    assertEqual(insp.gear[11].link, link(200), "the worn ring the verdict was judged against")
end)

-- feedback-21 R4: a re-judge after the looter left (a score retry, a later source's relink, an
-- inspect job that ends after the roster prune) kept the read only until it ran.
test("feed: a re-judge after the looter left keeps the read and the verdict the drop was judged with", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    m.inspect.specs.party1 = 71
    brakkWears(m, 630)
    m.advance(0)
    local rec = only(LF)
    m.setGroup({ row(LYRA, "Lyra", "Mock 52", "PRIEST") })
    m.__fire("GROUP_ROSTER_UPDATE")
    -- red under: a judgeLooter that replaces the read with the gear-less notInGroup state
    LF.Refresh(rec, "source")
    LF.OnInspectDone(BRAKK)
    assertEqual(rec.them and rec.them.verdict, "downgrade", "the verdict judged from the kept read")
    local insp, kept = NS.TestMode.InspectOf(rec)
    assertTrue(kept, "the drop's own copy of the read")
    assertEqual(insp.specID, 71)
    assertEqual(insp.gear[11].link, link(200))
end)

test("feed: a looter who leaves before any read reads not in your group", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    local rec = only(LF)
    m.setGroup({ row(LYRA, "Lyra", "Mock 52", "PRIEST") })
    m.__fire("GROUP_ROSTER_UPDATE")
    LF.Refresh(rec, "source")
    assertEqual(rec.inspect.status, "unavailable"); assertEqual(rec.inspect.reason, "notInGroup")
    assertNil(rec.them)
end)

test("feed: an upgrade for the looter cannot be traded under the personal rule", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkWears(m, 590)
    brakkLoots(m, 300)
    m.advance(0)
    local rec = only(LF)
    assertEqual(rec.them.verdict, "upgrade")
    assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "upgradeForLooter")
end, T.RETAIL_ONLY)

test("feed: a bonus roll is never tradeable", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    chat(m, "Brakk receives bonus loot: " .. link(300) .. ".")
    local rec = only(LF)
    assertTrue(rec.bonusRoll); assertEqual(rec.kind, "bonus")
    assertEqual(rec.trade.reasonKey, "bonusRoll")
end)

-- Forever port design §4.6 (O5): on WoW Forever a looted BoP item is soulbound, so the effects of
-- `trade.state == "no"` follow for every BoP drop, a member's upgrade for you and your own spare
-- alike. Retail's personal loot keeps both tradeable (clients-§6).
test("feed: on Forever a BoP drop shows no Ask, no Offer, no toast, no glow, not in tradeables", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkWears(m, 630)
    brakkLoots(m, 300)
    m.addItem(link(301), ring(590))
    chat(m, "You receive loot: " .. link(301) .. ".")
    m.advance(0)
    local theirs, mine
    for _, rec in ipairs(LF.Drops()) do
        if rec.isMine then mine = rec else theirs = rec end
    end
    assertEqual(theirs.me.verdict, "upgrade", "620 against your 600 ring")
    local ask = NS.WindowGroup.Action(theirs)
    local offer = NS.WindowOwn.Offer(mine)
    if not T.forever then
        assertEqual(theirs.trade.state, "likely"); assertEqual(theirs.trade.reasonKey, "notUpgrade")
        assertTrue(ask.offered, "Ask"); assertTrue(NS.Toast.Qualifies(theirs, 0), "toast")
        assertEqual(NS.Glow.KindOf(theirs), "main")
        assertEqual(mine.trade.state, "likely")
        assertTrue(offer.enabled, "Offer"); assertTrue(NS.WindowFilterBar.IsTradeableMine(mine), "tradeables")
        return
    end
    for _, rec in ipairs({ theirs, mine }) do
        assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "soulbound")
        assertEqual(rec.trade.basis, "bind"); assertEqual(rec.trade.rule, "soulbound")
    end
    assertFalse(ask.offered, "no Ask"); assertEqual(ask.state, "none")
    assertEqual(select(2, NS.Toast.Qualifies(theirs, 0)), "trade", "no toast, so no auto-ask")
    assertNil(NS.Glow.KindOf(theirs), "no glow")
    assertFalse(offer.enabled, "no Offer"); assertEqual(offer.state, "none")
    assertFalse(NS.WindowFilterBar.IsTradeableMine(mine), "not in tradeables")
    assertEqual(NS.WindowCells.TradePlain(NS.WindowCells.Trade(theirs)), "No Soulbound")
end)

-- ---------------------------------------------------------------------------------------------
-- Dedupe across the three sources
-- ---------------------------------------------------------------------------------------------

test("dedupe: chat, the encounter loot event and the loot history report one drop", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620))
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 2, 5)
    brakkLoots(m, 300)
    encounterLoot(m, 2900, 300, "Brakk", "WARRIOR")
    m.lootHistory["2900:1"] = { itemHyperlink = link(300), winner = { playerName = "Brakk",
        playerGUID = BRAKK, playerClass = "WARRIOR", isSelf = false } }
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 1)
    local rec = only(LF)
    assertEqual(sources(rec), "chat,encounter,history")
    assertEqual(#seen.added, 1, "DropAdded once")
    assertEqual(table.concat(seen.updated, ","), rec.id .. ":source," .. rec.id .. ":source")
    assertEqual(LF.Stats().merged, 2)
end)

test("dedupe: the encounter event first, chat second, merges the same way", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    encounterLoot(m, 2900, 300, "Brakk", "WARRIOR")
    brakkLoots(m, 300)
    local rec = only(LF)
    assertEqual(rec.source, "encounter"); assertEqual(sources(rec), "chat,encounter")
    assertEqual(rec.encounterID, 2900)
end)

test("dedupe: a looter the roster cannot place is matched by name without the realm", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    chat(m, "Stranger-Otherrealm receives loot: " .. link(300) .. ".")
    encounterLoot(m, 2900, 300, "stranger", "MAGE")
    local rec = only(LF)
    assertEqual(sources(rec), "chat,encounter")
    assertEqual(rec.inspect.status, "unavailable"); assertEqual(rec.inspect.reason, "notInGroup")
end)

test("dedupe: a GUID learned from a second source asks for the looter's inspect", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620))
    m.lootHistory["2900:4"] = { itemHyperlink = link(300), winner = { playerName = "Stranger",
        playerGUID = "Player-9-00000009", playerClass = "MAGE" } }
    chat(m, "Stranger receives loot: " .. link(300) .. ".")
    local rec = only(LF)
    assertNil(rec.looter.guid)
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 4)
    assertEqual(rec.looter.guid, "Player-9-00000009")
    assertEqual(rec.inspect.reason, "notInGroup", "still not in the group: nothing to inspect")
    assertEqual(table.concat(seen.updated, ","), rec.id .. ":source")
    assertEqual(NS.Inspect.QueueState().queued, 0)
end)

test("dedupe: two copies from one source are two drops; another looter's copy is its own", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    brakkLoots(m, 300)
    chat(m, "Lyra-Mock52 receives loot: " .. link(300) .. ".")
    assertEqual(#LF.Drops(), 3)
end)

test("dedupe: a report after the window is a new drop", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    m.advance(LF.DEDUPE_WINDOW + 1)
    encounterLoot(m, 2900, 300, "Brakk", "WARRIOR")
    assertEqual(#LF.Drops(), 2)
end)

-- ---------------------------------------------------------------------------------------------
-- The loot history source
-- ---------------------------------------------------------------------------------------------

test("history: a drop is taken once it has a winner, and only once", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 7)
    assertEqual(#LF.Drops(), 0, "no answer: nothing")
    m.lootHistory["2900:7"] = { itemHyperlink = link(300), winner = {} }
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 7)
    assertEqual(#LF.Drops(), 0, "rolls still open: no winner named")
    m.lootHistory["2900:7"].winner = { playerName = "Lyra-Mock52", playerGUID = LYRA, playerClass = "PRIEST" }
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 7)
    m.advance(LF.DEDUPE_WINDOW + 1)
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 7)
    local rec = only(LF)
    assertEqual(rec.looter.guid, LYRA); assertEqual(rec.source, "history"); assertEqual(rec.encounterID, 2900)
end)

test("history: your own won drop is yours", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    m.lootHistory["2900:2"] = { itemHyperlink = link(300), winner = { playerName = "Testchar",
        playerGUID = ME, isSelf = true } }
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 2)
    assertTrue(only(LF).isMine)
end)

-- A trash roll's loot history entry names encounter 0 (owner's Forever smoke, 2026-11-29): no
-- encounter, so it joins the area's group, never an "Encounter 0" one made by the run's first roll.
test("history: a trash roll (encounter 0) joins the area's group", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    m.lootHistory["0:4"] = { itemHyperlink = link(300), winner = { playerName = "Lyra-Mock52",
        playerGUID = LYRA, playerClass = "PRIEST" } }
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 0, 4)
    local rec = only(LF)
    assertNil(rec.encounterID)
    assertEqual(LF.Groups()[1].kind .. ":" .. LF.Groups()[1].label, "area:The Rookery")
end)

-- ---------------------------------------------------------------------------------------------
-- Grouping by encounter and run
-- ---------------------------------------------------------------------------------------------

local function labels(LF)
    local out = {}
    for _, g in ipairs(LF.Groups()) do out[#out + 1] = g.kind .. ":" .. g.label .. "=" .. #g.drops end
    return table.concat(out, ",")
end

test("groups: trash, a boss kill's loot window, then trash again", function()
    local _, m, LF = party()
    for id = 300, 305 do m.addItem(link(id), ring(620)) end
    brakkLoots(m, 300)
    brakkLoots(m, 301)
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 2, 5)
    brakkLoots(m, 302)
    m.__fire("ENCOUNTER_END", 2900, "Speaker Brokk", 2, 5, 1)
    m.advance(LF.LOOT_GRACE - 1)
    brakkLoots(m, 303)
    m.advance(2)
    brakkLoots(m, 304)
    assertEqual(labels(LF), "area:The Rookery=2,encounter:Speaker Brokk=2,area:The Rookery=1")
    assertEqual(LF.Groups()[2].encounterID, 2900)
    assertEqual(LF.Get(LF.Drops()[3].id).groupKey, LF.Groups()[2].key)
end)

test("groups: a wipe opens no loot window", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 2, 5)
    m.__fire("ENCOUNTER_END", 2900, "Speaker Brokk", 2, 5, 0)
    brakkLoots(m, 300)
    assertEqual(labels(LF), "area:The Rookery=1")
end)

test("groups: clear on boss kill empties the live feed at a kill, not at a wipe", function()
    local NS, m, LF = party()
    for id = 300, 303 do m.addItem(link(id), ring(620)) end
    brakkLoots(m, 300)
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 2, 5)
    m.__fire("ENCOUNTER_END", 2900, "Speaker Brokk", 2, 5, 1)
    assertEqual(#LF.Drops(), 1, "off by default: the kill keeps the drops")
    NS.addon.db.profile.feed = { clearOnBossKill = true }
    m.__fire("ENCOUNTER_START", 2901, "Ikyra", 2, 5)
    m.__fire("ENCOUNTER_END", 2901, "Ikyra", 2, 5, 0)
    assertEqual(#LF.Drops(), 1, "a wipe clears nothing")
    m.__fire("ENCOUNTER_START", 2901, "Ikyra", 2, 5)
    m.__fire("ENCOUNTER_END", 2901, "Ikyra", 2, 5, 1)
    assertEqual(#LF.Drops(), 0, "the kill cleared the session's drops")
    brakkLoots(m, 301)
    assertEqual(labels(LF), "encounter:Ikyra=1", "the boss's own loot lands in its group after the clear")
end)

test("groups: loot naming an earlier encounter joins that encounter's group", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620)); m.addItem(link(301), ring(620))
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 2, 5)
    m.__fire("ENCOUNTER_END", 2900, "Speaker Brokk", 2, 5, 1)
    m.advance(LF.LOOT_GRACE + 1)
    encounterLoot(m, 2900, 300, "Brakk", "WARRIOR")
    encounterLoot(m, 3100, 301, "Lyra", "PRIEST")
    assertEqual(labels(LF), "encounter:Speaker Brokk=1,encounter:Encounter 3100=1")
end)

test("groups: a keystone run gathers every drop, the chest after completion included", function()
    local _, m, LF = party(function(m) m.challengeMaps[505] = "The Rookery+" end)
    for id = 300, 303 do m.addItem(link(id), ring(620)) end
    m.__fire("CHALLENGE_MODE_START", 505)
    brakkLoots(m, 300)
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 8, 5)
    m.__fire("ENCOUNTER_END", 2900, "Speaker Brokk", 8, 5, 1)
    brakkLoots(m, 301)
    m.__fire("CHALLENGE_MODE_COMPLETED")
    m.advance(10)
    encounterLoot(m, 0, 302, "Lyra", "PRIEST")    -- the chest (FEED-6 asks what id it carries)
    m.advance(LF.LOOT_GRACE)
    brakkLoots(m, 303)
    assertEqual(labels(LF), "run:The Rookery+=4", "past the grace, still in the instance: the run's")
    assertEqual(LF.Groups()[1].mapID, 505)
end, T.RETAIL_ONLY)

test("groups: a bonus roll minutes after the key, still in the dungeon, joins the run; once you leave it does not", function()
    local _, m, LF = party(function(m) m.challengeMaps[505] = "The Rookery+" end)
    for id = 300, 302 do m.addItem(link(id), ring(620)) end
    m.__fire("CHALLENGE_MODE_START", 505)
    brakkLoots(m, 300)
    m.__fire("CHALLENGE_MODE_COMPLETED")
    m.advance(LF.LOOT_GRACE + 180)    -- away for three minutes, then the bonus roll
    chat(m, "You receive bonus loot: " .. link(301) .. ".")
    -- red under: a second `The Rookery` header for the same dungeon, the run's grace having run out
    assertEqual(labels(LF), "run:The Rookery+=2")
    m.__context.inInstance, m.__context.instanceType = false, "none"
    m.instance = { name = "Khaz Algar", difficultyID = 0 }
    m.__fire("PLAYER_ENTERING_WORLD")
    LF.Add(link(302), "Brakk")
    assertEqual(labels(LF), "run:The Rookery+=2,area:Open world=1", "left the instance: a place of its own")
end, T.RETAIL_ONLY)

test("groups: outside an instance the area is the open world", function()
    local _, m, LF = party(function(m)
        m.__context.inInstance, m.__context.instanceType = false, "none"
        m.instance = { name = "Khaz Algar", difficultyID = 0 }
    end)
    m.addItem(link(300), ring(620))
    LF.Add(link(300), "Brakk")
    assertEqual(labels(LF), "area:Open world=1")
end)

-- ---------------------------------------------------------------------------------------------
-- The gates, in order
-- ---------------------------------------------------------------------------------------------

test("gates: an untracked situation hides the drop before its item is even loaded", function()
    local NS, m, LF = party(function(m)
        m.__context.inInstance, m.__context.instanceType = false, "none"
    end)
    -- untracked: Retail's default, and WoW Forever's off its own (rolls UX ruling 7, RX-01)
    NS.addon.db.profile.situations.openWorldGroup.track = false
    m.addItem(link(300), ring(620, { loadsNeeded = 1 }))
    brakkLoots(m, 300)
    assertEqual(#LF.Drops(), 0)
    assertEqual(#m.loadRequests, 0, "no item load for a drop the situation hides")
    assertEqual(LF.Stats().hidden.notTracking, 1)
    assertEqual(NS.Inspect.QueueState().queued, 0)
end)

-- Retail's default Fixed Rare, pinned so these gates read the same on WoW Forever, whose default is
-- Uncommon (rolls UX ruling 7, RX-01).
local function fixedRare(NS) NS.addon.db.profile.feed.quality.fixed = 3 end

test("gates: below the quality threshold a downgrade for you is hidden, and costs no inspect", function()
    local NS, m, LF = party()
    fixedRare(NS)
    m.addItem(link(300), ring(590, { quality = 2 }))
    brakkLoots(m, 300)
    m.advance(1)
    assertEqual(#LF.Drops(), 0)
    assertEqual(LF.Stats().hidden.quality, 1)
    assertNil(NS.Inspect.Get(BRAKK), "the quality gate runs before the inspect request")
    assertEqual(#m.inspect.notified, 0)
end)

test("gates: the upgrade override shows an upgrade for you below the threshold", function()
    local NS, m, LF = party()
    fixedRare(NS)
    m.addItem(link(300), ring(620, { quality = 2 }))
    brakkLoots(m, 300)
    local rec = only(LF)
    assertEqual(rec.quality.reason, "upgradeOverride"); assertEqual(rec.quality.threshold, 3)
end)

test("gates: the stored quality settings and the situation's override are read", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620, { quality = 2 }))
    NS.addon.db.profile.feed = { quality = { fixed = 3, upgradeOverride = false } }   -- Rare on both clients
    brakkLoots(m, 300)
    assertEqual(#LF.Drops(), 0, "the override off")
    NS.addon.db.profile.feed = { quality = { fixed = 2 } }
    m.advance(LF.DEDUPE_WINDOW + 1)
    brakkLoots(m, 300)
    assertEqual(#LF.Drops(), 1, "Uncommon+ passes")
    NS.addon.db.profile.situations = { dungeon = { quality = "dynamicCharacter" } }
    m.addItem(link(301), ring(590, { quality = 3 }))
    brakkLoots(m, 301)
    assertEqual(#LF.Drops(), 1, "your gear is Epic: a Rare downgrade is hidden")
    assertEqual(LF.Stats().hidden.quality, 2)
end)

test("comparison: heirloom protection (on by default) calls your upgrade over an heirloom a sidegrade", function()
    local NS, m, LF = party()
    m.addItem(link(100), ring(600, { quality = 7 }))
    NS.addon.db.profile.feed = { quality = { mode = "fixed", fixed = 2 } }
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    local rec = only(LF)
    assertEqual(rec.me.verdict, "sidegrade", "your ring slot holds an heirloom")
    NS.addon.db.profile.comparison = { heirloomProtect = false }
    LF.OnGearChanged()
    assertEqual(rec.me.verdict, "upgrade", "protection off")
end)

test("comparison: heirloom protection is yours alone; the looter's verdict is plain", function()
    local NS, m, LF = party()
    NS.addon.db.profile.feed = { quality = { mode = "fixed", fixed = 2 } }
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    brakkWears(m, 600)
    m.addItem(link(200), ring(600, { quality = 7 }))
    m.addItem(link(201), ring(600, { quality = 7 }))
    m.advance(0)    -- the fast path: every link readable without an inspect
    local rec = only(LF)
    assertEqual(rec.them.verdict, "upgrade", "Brakk's heirloom rings are not protected")
    assertFalse(rec.them.reasons[1] ~= nil and rec.them.reasons[1].key == "heirloomProtected")
end)

test("gates: the filters run after the situation and before the verdict", function()
    local _, m, LF = party()
    m.addItem(link(300), def("", 620, { classID = 0, subClassID = 0 }))    -- a potion
    m.addItem(link(301), ring(620, { quality = 7 }))
    brakkLoots(m, 300)
    brakkLoots(m, 301)
    assertEqual(#LF.Drops(), 0)
    assertEqual(LF.Stats().hidden.notWatched, 1); assertEqual(LF.Stats().hidden.heirloom, 1)
end)

-- DW-CAT2 (issue #13, categories design spec §4.1, §4.4): the feed reads every item kind through the
-- seam, and a kind turned off hides its drops as `category`, logged under FEED with its key.
-- red under: Config still reading gearOnly, or the FEED line naming no kind.
test("gates: an item kind turned off hides its drops as category, and Config reads every kind", function()
    local NS, m, LF = party()
    local cfg = LF.Config()
    for _, cat in ipairs(NS.Constants.CATEGORIES) do
        assertEqual(cfg.categories[cat.key], NS.Setting("feed.categories." .. cat.key), cat.key)
    end
    assertEqual(cfg.categories.equipment, true); assertEqual(cfg.categories.cosmetic, false)
    assertNil(cfg.gearOnly); assertNil(cfg.includeTokens)
    assertTrue(NS.SchemaRuntime.Set("feed.categories.equipment", false))
    local lines = {}
    local debug = NS.Debug
    NS.Debug = function(tag, fmt, ...)
        if tag == "FEED" then lines[#lines + 1] = fmt:format(...) end
        return debug(tag, fmt, ...)
    end
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    NS.Debug = debug
    assertEqual(#LF.Drops(), 0)
    assertEqual(LF.Stats().hidden.category, 1)
    local named = false
    for _, l in ipairs(lines) do named = named or l:find("category=equipment", 1, true) ~= nil end
    assertTrue(named, table.concat(lines, "\n"))
end)

test("filter: every rule of spec §6.3 and the item kinds (pure)", function()
    local NS = T.newAddon()
    local F = NS.FeedFilter.Filter
    local C = NS.Constants
    local gear = { classID = C.ITEM_CLASS.ARMOR, subClassID = 0, quality = 4, ilvl = 600, category = "equipment" }
    local NONE = {}   -- a field taken out of the gear facts
    local function with(over)
        local out = {}
        for k, v in pairs(gear) do out[k] = v end
        for k, v in pairs(over) do
            if v == NONE then out[k] = nil else out[k] = v end
        end
        return out
    end
    local function check(facts, cfg, ctx, pass, why)
        local ok, reason = F(facts, cfg, ctx)
        assertEqual(ok, pass); assertEqual(reason, why)
    end
    check(gear, {}, {}, true, nil)
    check(nil, {}, {}, true, nil)
    check(with({ classID = C.ITEM_CLASS.WEAPON }), {}, {}, true, nil)
    check(with({ quality = C.QUALITY.HEIRLOOM }), {}, {}, false, "heirloom")
    -- red under: the item kinds not read (a kind turned off still shows; an unwatched item passes)
    check(with({ classID = 15, category = NONE }), {}, {}, false, "notWatched")
    check(with({ classID = 15, category = "mount" }), {}, {}, true, nil)
    check(with({ classID = 15, category = "mount" }), { categories = { mount = false } }, {}, false, "category")
    check(gear, { categories = { equipment = false, mount = true } }, {}, false, "category")
    check(gear, { categories = { mount = false } }, {}, true, nil)
    check(with({ subClassID = C.ARMOR_SUBCLASS.COSMETIC, category = "cosmetic" }), { categories = { cosmetic = false } },
        {}, false, "category")
    check(with({ classID = 15, isTierToken = true, category = "tierToken" }), {}, {}, true, nil)
    check(with({ classID = 15, isTierToken = true, category = "tierToken" }), { categories = { tierToken = false } },
        {}, false, "category")
    check(with({ quality = C.QUALITY.HEIRLOOM, category = NONE }), {}, {}, false, "heirloom")
    -- The minimum item level is equipment's and a tier token's (categories design spec Q3): a
    -- collectible skips it, its level meaningless.
    -- red under: FeedFilter returning before ilvlCheck for a tier token
    check(with({ category = "tierToken", isTierToken = true }), { minIlvlMode = "absolute", minIlvl = 601 }, {}, false,
        "minIlvl")
    check(with({ category = "tierToken", isTierToken = true }), { minIlvlMode = "absolute", minIlvl = 600 }, {}, true, nil)
    check(with({ category = "toy" }), { minIlvlMode = "absolute", minIlvl = 601 }, {}, true, nil)
    check(gear, { minIlvlMode = "absolute", minIlvl = 601 }, {}, false, "minIlvl")
    check(gear, { minIlvlMode = "absolute", minIlvl = 600 }, {}, true, nil)
    check(gear, { minIlvlMode = "relative", relativeIlvl = 10 }, { myIlvl = 611 }, false, "minIlvl")
    check(gear, { minIlvlMode = "relative", relativeIlvl = 10 }, { myIlvl = 610 }, true, nil)
    check(gear, { minIlvlMode = "relative", relativeIlvl = 10 }, {}, true, nil)
    check(with({ ilvl = "x" }), { minIlvlMode = "absolute", minIlvl = 601 }, {}, true, nil)
    check(gear, "junk", "junk", true, nil)
end)

-- DW-CAT5 (categories design spec §4.1, §4.2): Never watch first, gear and Always watch included;
-- Always watch next, past the kinds, the heirloom rule and the minimum item level, answering forced.
-- red under: the lists read after the kinds, or the whitelist checked before the blacklist
test("filter: Never watch beats everything, Always watch beats the kinds, heirlooms and min ilvl (pure)", function()
    local NS = T.newAddon()
    local F = NS.FeedFilter.Filter
    local gear = { itemID = 500, quality = 4, ilvl = 600, category = "equipment" }
    local function check(facts, cfg, pass, why, forced)
        local ok, reason, f = F(facts, cfg, {})
        assertEqual(ok, pass); assertEqual(reason, why); assertEqual(f, forced)
    end
    local white, black = { whitelist = { [500] = true } }, { blacklist = { [500] = true } }
    check(gear, black, false, "blacklist", nil)
    check(gear, { whitelist = { [500] = true }, blacklist = { [500] = true } }, false, "blacklist", nil)
    check(gear, white, true, nil, true)
    check({ itemID = 500, quality = 4, category = nil }, white, true, nil, true)
    check({ itemID = 500, quality = NS.Constants.QUALITY.HEIRLOOM, category = "equipment" }, white, true, nil, true)
    check(gear, { whitelist = { [500] = true }, categories = { equipment = false } }, true, nil, true)
    check(gear, { whitelist = { [500] = true }, minIlvlMode = "absolute", minIlvl = 700 }, true, nil, true)
    check(gear, { whitelist = { [501] = true }, blacklist = { [501] = true } }, true, nil, nil)
    check({ quality = 4, category = "equipment" }, white, true, nil, nil)
    check(gear, { whitelist = "junk", blacklist = "junk" }, true, nil, nil)
end)

test("gates: the relative minimum item level reads your average equipped level", function()
    local NS, m, LF = party()
    NS.addon.db.profile.feed = { minIlvlMode = "relative", relativeIlvl = 10 }
    m.addItem(link(300), ring(589))
    m.addItem(link(301), ring(590))
    brakkLoots(m, 300)
    brakkLoots(m, 301)
    assertEqual(#LF.Drops(), 1)
    assertEqual(LF.Stats().hidden.minIlvl, 1)
end)

-- ---------------------------------------------------------------------------------------------
-- The item load
-- ---------------------------------------------------------------------------------------------

test("load: an uncached item waits for its facts; a second source merges meanwhile", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620, { loadsNeeded = 1 }))
    local id, status = LF.OnChatLoot({ looterName = "Brakk", looterGUID = BRAKK, link = link(300), qty = 1,
        kind = "loot" })
    assertEqual(status, "loading")
    assertEqual(#LF.Drops(), 0); assertEqual(LF.Stats().loading, 1)
    encounterLoot(m, 2900, 300, "Brakk", "WARRIOR")
    m.advance(0.5)    -- the load answers, and LoadItem calls back 0.4s after asking
    local rec = only(LF)
    assertEqual(rec.id, id); assertEqual(sources(rec), "chat,encounter")
    assertEqual(table.concat(seen.added, ","), tostring(id)); assertEqual(#seen.updated, 0)
    assertEqual(rec.me.verdict, "upgrade")
end)

test("load: an item that never loads is shown, judged unknown", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620, { loadsNeeded = 99 }))
    brakkLoots(m, 300)
    for _ = 1, 10 do m.advance(0.5) end
    local rec = only(LF)
    assertNil(rec.facts); assertEqual(rec.me.verdict, "unknown")
    assertEqual(rec.quality.reason, "qualityUnknown"); assertEqual(rec.trade.reasonKey, "badFacts")
end)

-- ---------------------------------------------------------------------------------------------
-- Your own drops
-- ---------------------------------------------------------------------------------------------

-- On WoW Forever only a BoE drop of yours can change hands (Forever port design §4.6), so the drop
-- there binds on equip and its trade is the bind's answer.
test("own: your drop is judged for you, its trade by your verdict, and every member a candidate", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(590, T.forever and { bindType = 2 } or nil))
    brakkWears(m, 580)
    chat(m, "You receive loot: " .. link(300) .. ".")
    local rec = only(LF)
    assertTrue(rec.isMine); assertEqual(rec.looter.guid, ME)
    assertNil(rec.them); assertNil(rec.inspect)
    assertEqual(rec.me.verdict, "downgrade")
    if T.forever then
        assertEqual(rec.trade.state, "yes"); assertEqual(rec.trade.reasonKey, "boe")
    else
        assertEqual(rec.trade.state, "likely"); assertEqual(rec.trade.reasonKey, "notUpgrade")
    end
    assertEqual(rec.candidates[BRAKK].status, "checking")
    assertEqual(rec.candidates[LYRA].status, "checking")
    m.advance(0)    -- Brakk on the fast path; Lyra wears nothing readable and waits
    assertEqual(rec.candidates[BRAKK].status, "ready")
    assertEqual(rec.candidates[BRAKK].eval.verdict, "upgrade")
    assertEqual(rec.candidates[BRAKK].name, T.rosterName("Brakk"))
    assertEqual(NS.Inspect.Get(LYRA).status, "pending")
end)

test("own: an upgrade for you cannot trade, so no candidate is inspected for it", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620))
    chat(m, "You receive loot: " .. link(300) .. ".")
    local rec = only(LF)
    assertEqual(rec.trade.state, "no")
    assertEqual(rec.candidates[BRAKK].status, "unavailable")
    assertEqual(NS.Inspect.QueueState().queued, 0)
end)

test("own: an item pushed to you (a quest reward, a purchase) is not a drop", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(620))
    chat(m, "You receive item: " .. link(300) .. ".")
    assertEqual(#LF.Drops(), 0)
    chat(m, "Brakk receives item: " .. link(300) .. ".")
    assertEqual(#LF.Drops(), 1, "a member's pushed item still counts")
end)

-- ---------------------------------------------------------------------------------------------
-- Updates: your gear, the score retry
-- ---------------------------------------------------------------------------------------------

test("update: GearChanged re-judges you on every drop", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    local rec = only(LF)
    assertEqual(rec.me.verdict, "upgrade")
    m.addItem(link(102), ring(640)); m.addItem(link(103), ring(640))
    m.inventory.player[11], m.inventory.player[12] = link(102), link(103)
    m.__fire("PLAYER_EQUIPMENT_CHANGED")
    m.advance(1)
    assertEqual(rec.me.verdict, "downgrade")
    assertEqual(table.concat(seen.updated, ","), rec.id .. ":gear")
end)

test("judge: WarmScorer values each worn item once with the kept scorer, a budget at a time (PL-R-DropWatcher STEP)", function()
    local NS, m = party()
    local valued, calls = {}, 0
    NS.Scoring = { InUse = function() return "pawn" end, Scorer = function()
        return function(f) calls = calls + 1; valued[f] = (valued[f] or 0) + 1; return 10 end end }
    local worn = 0
    for _, f in pairs(NS.Gear.Candidate().gear or {}) do if type(f) == "table" then worn = worn + 1 end end
    assertTrue(worn > 1, "the party's player wears gear")
    local t = 0
    m.debugprofilestop = function() t = t + 6; return t end   -- each valuation costs 6 ms of clock
    local FJ = NS.FeedJudge
    assertFalse(FJ.WarmScorer(m.debugprofilestop(), 5), "a step values about its budget")
    assertEqual(calls, 1, "one valuation is over the budget: the step ends after it")
    local guard = 0
    while not FJ.WarmScorer(m.debugprofilestop(), 5) do guard = guard + 1; assert(guard < 50) end
    assertEqual(calls, worn, "every worn item once")
    for _, n in pairs(valued) do assertEqual(n, 1) end
    assertTrue(FJ.WarmScorer(m.debugprofilestop(), 5), "done: nothing more")
    assertEqual(calls, worn)
    NS.Scoring = nil
end)

test("update: a gear change re-judges a step at a time (5 ms of clock each, newest first), waits out combat, and a new change starts it over (PL-R-DropWatcher STEP)", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    for i = 0, 9 do m.addItem(link(300 + i), ring(620)); brakkLoots(m, 300 + i) end
    local drops = LF.Drops()
    assertEqual(#drops, 10)
    seen.updated = {}
    local t = 0
    m.debugprofilestop = function() t = t + 2; return t end   -- every drop judged costs 2 ms of clock
    LF.OnGearChanged()
    local first = #seen.updated
    assertTrue(first >= 1 and first < 10, "the first step judges some, within its budget: " .. first)
    assertEqual(seen.updated[1], drops[10].id .. ":gear", "the newest first")
    assertTrue(LF.GearRejudge():IsRunning(), "the rest a step a frame")
    m.inCombat = true
    m.__fireTimers()
    assertEqual(#seen.updated, first, "no step in combat")
    m.inCombat = false
    m.__fire("PLAYER_REGEN_ENABLED")
    for _ = 1, 10 do m.__fireTimers() end
    assertEqual(#seen.updated, 10, "every drop once")
    assertTrue(not LF.GearRejudge():IsRunning())
    -- A second change while one runs starts over: every drop once more, none twice in between.
    seen.updated = {}
    LF.OnGearChanged()
    LF.OnGearChanged()
    for _ = 1, 10 do m.__fireTimers() end
    local n = {}
    for _, u in ipairs(seen.updated) do n[u] = (n[u] or 0) + 1 end
    for _, d in ipairs(drops) do assertTrue((n[d.id .. ":gear"] or 0) >= 1, "judged on the newest gear") end
    -- The stand-down cancels it.
    LF.OnGearChanged()
    NS.Lifecycle:Hold(NS.HOLD_DISABLED)
    assertTrue(not LF.GearRejudge():IsRunning(), "the stand-down cancels it")
    NS.Lifecycle:Release(NS.HOLD_DISABLED)
end)

test("update: a feed cleared while the gear re-judge runs ends it; a removed drop is never judged again (PL-R-DropWatcher review)", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    for i = 0, 9 do m.addItem(link(300 + i), ring(620)); brakkLoots(m, 300 + i) end
    local t = 0
    m.debugprofilestop = function() t = t + 2; return t end   -- every drop judged costs 2 ms of clock
    LF.OnGearChanged()
    assertTrue(LF.GearRejudge():IsRunning(), "under way")
    LF.Clear("live")
    seen.updated = {}
    for _ = 1, 10 do m.__fireTimers() end
    -- red under: GearStep checking only LF.Generation(), which a clear never moves
    assertEqual(#seen.updated, 0, "no DropUpdated for a drop the feed no longer holds")
    assertTrue(not LF.GearRejudge():IsRunning())
end)

test("update: a pending score is retried on one shared timer, five times at most", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    local answer = "pending"
    NS.Scoring = { Scorer = function() return function() return answer end end }
    m.addItem(link(300), ring(620)); m.addItem(link(301), ring(620))
    brakkLoots(m, 300)
    chat(m, "Lyra-Mock52 receives loot: " .. link(301) .. ".")
    local a, b = LF.Drops()[1], LF.Drops()[2]
    assertEqual(a.scoreTries, 0)
    local r = LF.ScoreRetries()
    assertEqual(r.pending, 2); assertEqual(r.spent, 0); assertTrue(r.armed, "the shared timer is armed")
    m.advance(1)
    assertEqual(a.scoreTries, 1); assertEqual(b.scoreTries, 1)
    m.advance(LF.SCORE_RETRY * 10)
    assertEqual(a.scoreTries, LF.SCORE_TRIES, "given up after five")
    r = LF.ScoreRetries()
    assertEqual(r.pending, 0); assertEqual(r.spent, 2); assertFalse(r.armed, "the timer is spent")
    local n = #seen.updated
    m.advance(5)
    assertEqual(#seen.updated, n, "no more retries")
    answer = 12
    m.addItem(link(302), ring(620))
    brakkLoots(m, 302)
    assertNil(LF.Drops()[3].scoreTries, "a ready score needs no retry")
    NS.Scoring = nil
end)

-- ---------------------------------------------------------------------------------------------
-- The trade over time: the window sweep and your own drops' timer
-- ---------------------------------------------------------------------------------------------

-- Your own item `id` in bag 0, slot 1, with `duration` left on its trade-time line (nil: none).
local function carry(m, id, duration)
    m.bags[0] = { size = 1, link(id) }
    m.bagGUIDs["0:1"] = "Item-1-0001"
    local lineType = m.Enum.TooltipDataLineType.TradeTimeRemaining
    m.tooltips.bag["0:1"] = { lines = duration
        and { { type = lineType, leftText = m.BIND_TRADE_TIME_REMAINING:format(duration) } } or {} }
end

local function has(list, value)
    for _, v in ipairs(list) do
        if v == value then return true end
    end
    return false
end

test("trade: a group drop past its rule's window turns no expired on the sweep", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    brakkWears(m, 630)
    m.advance(0)
    local rec = only(LF)
    assertEqual(rec.trade.state, "likely")
    m.advance(14400 - LF.TRADE_SWEEP)
    assertEqual(rec.trade.state, "likely", "inside the window")
    assertFalse(has(seen.updated, rec.id .. ":trade"), "an unchanged estimate sends nothing")
    m.advance(LF.TRADE_SWEEP * 2)
    -- red under: an estimate made once, at the drop, and never again
    assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "expired")
    assertEqual(seen.updated[#seen.updated], rec.id .. ":trade")
    local n = #seen.updated
    m.advance(LF.TRADE_SWEEP * 4)
    assertEqual(#seen.updated, n, "nothing left to sweep")
end, T.RETAIL_ONLY)

test("trade: your own drop takes the timer's exact read: yes with expiresAt, then no expired", function()
    local NS, m, LF = party()
    local seen = listen(NS)
    m.addItem(link(300), ring(590))
    carry(m, 300, "1 hour")
    chat(m, "You receive loot: " .. link(300) .. ".")
    local rec = only(LF)
    assertEqual(rec.trade.basis, "inspect", "the rule's estimate until the timer has read the item")
    m.advance(0)    -- the trade timer's scan, then its tick
    -- red under: an own drop that never folds in the trade timer
    assertEqual(rec.trade.state, "yes"); assertEqual(rec.trade.basis, "timer")
    assertEqual(rec.trade.reasonKey, "timer")
    assertEqual(rec.trade.expiresAt, NS.TradeTimer.ForDrop(rec.id).expiresAt)
    assertTrue(has(seen.updated, rec.id .. ":trade"))
    m.advance(3600 + 60)
    assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "expired")
    assertEqual(rec.trade.basis, "timer")
    -- red under: the fold carrying no window, so the reason read "The trade window (0s) has passed."
    assertEqual(rec.trade.args[2], NS.Constants.TRADE_WINDOW)
end, T.RETAIL_ONLY)

test("trade: your own fresh drop with no trade-time line is your upgrade, not a window passed", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620))
    carry(m, 300, nil)
    chat(m, "You receive loot: " .. link(300) .. ".")
    m.advance(0)
    local rec = only(LF)
    -- red under: a bag item that never showed a window read as `the trade window (4h) has passed`
    assertEqual(rec.trade.state, "no"); assertEqual(rec.trade.reasonKey, "upgradeForYou")
    assertEqual(rec.trade.basis, "timer")
    assertEqual(NS.WindowCells.TradeReason(rec.trade, "you"),
        "620 is an upgrade over the 600 you wear, so the game won't let you trade it.")
    assertEqual(NS.MineCells.TradeWindow(rec, m.GetTime()).text, "Your upgrade")
end, T.RETAIL_ONLY)

test("trade: your own drop the rule had as tradeable but with no trade-time line says the game gave no window", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(590))
    carry(m, 300, nil)
    chat(m, "You receive loot: " .. link(300) .. ".")
    m.advance(0)
    local rec = only(LF)
    assertEqual(rec.trade.reasonKey, "upgradeForYou")
    assertEqual(NS.WindowCells.TradeReason(rec.trade, "you"),
        "The game gave it no trade window: it counts as an upgrade for you, so you can't trade it.")
end, T.RETAIL_ONLY)

test("trade: your own drop the rule called no, with a live timer, asks for its candidates then", function()
    local NS, m, LF = party()
    m.addItem(link(300), ring(620))
    carry(m, 300, "2 hrs")
    chat(m, "You receive loot: " .. link(300) .. ".")
    local rec = only(LF)
    assertEqual(rec.trade.state, "no")
    assertNil(NS.Inspect.Get(BRAKK), "no candidate inspect while it cannot trade")
    m.advance(0)
    assertEqual(rec.trade.state, "yes")
    -- red under: the candidates' inspects gated on the rule's first estimate only
    assertTrue(NS.Inspect.Get(BRAKK) ~= nil, "Brakk's inspect asked for")
    assertEqual(rec.candidates[BRAKK].status, "checking")
end, T.RETAIL_ONLY)

test("trade: a BoE own drop keeps the bind's answer; the timer folds nothing in", function()
    local _, m, LF = party()
    m.addItem(link(300), ring(590, { bindType = 2 }))
    carry(m, 300, nil)
    chat(m, "You receive loot: " .. link(300) .. ".")
    m.advance(0)
    local rec = only(LF)
    assertEqual(rec.trade.state, "yes"); assertEqual(rec.trade.reasonKey, "boe")
    assertEqual(rec.trade.basis, "bind")
end)

-- ---------------------------------------------------------------------------------------------
-- Add, the test feed, Clear and the cap
-- ---------------------------------------------------------------------------------------------

test("add: injects a drop past the situation gate; a stranger is judged without an inspect", function()
    local NS, m, LF = party(function(m) m.__context.inInstance, m.__context.instanceType = false, "none" end)
    m.addItem(link(300), ring(620))
    local id, status = LF.Add(link(300), "Nobody")
    assertEqual(status, "added")
    local rec = LF.Get(id)
    assertEqual(rec.source, "manual"); assertEqual(rec.looter.name, "Nobody")
    assertEqual(rec.inspect.reason, "notInGroup"); assertEqual(NS.Inspect.QueueState().queued, 0)
    local mine = LF.Get((LF.Add(link(300))))
    assertTrue(mine.isMine)
    assertEqual(#LF.Drops(), 2, "manual drops never merge")
    assertNil(LF.Add("not a link"))
end)

test("add: the test feed skips every gate and every inspect, and stays apart", function()
    local NS, m, LF = party(function(m) m.__context.inInstance, m.__context.instanceType = false, "none" end)
    local seen = listen(NS)
    m.addItem(link(300), ring(560, { quality = 2 }))
    local id = LF.Add(link(300), "Brakk", { test = true })
    assertEqual(#LF.Drops(), 0); assertEqual(#LF.Drops("test"), 1)
    assertEqual(LF.Get(id).feed, "test")
    assertEqual(NS.Inspect.QueueState().queued, 0)
    assertEqual(table.concat(seen.added, ","), tostring(id))
    m.__fire("PLAYER_EQUIPMENT_CHANGED")
    m.advance(1)
    assertEqual(#seen.updated, 0, "test drops are never updated")
    LF.Clear("test")
    assertEqual(#LF.Drops("test"), 0)
end)

test("cap: the oldest drop goes first, and an emptied group with it", function()
    local _, m, LF = party()
    LF.MAX_DROPS = 2
    for id = 300, 302 do m.addItem(link(id), ring(620)) end
    m.__fire("ENCOUNTER_START", 2900, "Speaker Brokk", 2, 5)
    brakkLoots(m, 300)
    m.__fire("ENCOUNTER_END", 2900, "Speaker Brokk", 2, 5, 0)
    brakkLoots(m, 301)
    brakkLoots(m, 302)
    LF.MAX_DROPS = 200
    assertEqual(#LF.Drops(), 2)
    assertEqual(labels(LF), "area:The Rookery=2")
end)

test("removal: the sinks hear every clear and every trim, with the feed's name (DW-62)", function()
    local _, m, LF = party()
    local heard = {}
    LF.AddRemovalSink(function() error("a broken sink") end)
    LF.AddRemovalSink(function(name) heard[#heard + 1] = name end)
    LF.MAX_DROPS = 1
    for id = 300, 302 do m.addItem(link(id), ring(620)) end
    brakkLoots(m, 300)
    assertEqual(table.concat(heard, ","), "", "nothing removed yet")
    -- red under: a trim that tells no sink (modules/LootFeed.lua add)
    local ok = pcall(brakkLoots, m, 301)
    assertFalse(ok, "the broken sink's raise surfaces once every sink ran (DW-2)")
    LF.MAX_DROPS = 200
    assertEqual(table.concat(heard, ","), "live", "the cap's trim, past a broken sink")
    assertEqual(#LF.Drops(), 1, "the drop was added whole before the sinks were told")
    assertFalse((pcall(LF.Clear, "live")))
    assertFalse((pcall(LF.Clear, "test")))
    assertEqual(table.concat(heard, ","), "live,live,test")
end)

-- ---------------------------------------------------------------------------------------------
-- Secrets and the stand-down
-- ---------------------------------------------------------------------------------------------

test("secrets: a secret link, name or encounter id is never used", function()
    local _, m, LF = party()
    installSecrets(m)
    m.addItem(link(300), ring(620))
    m.__fire("ENCOUNTER_LOOT_RECEIVED", 2900, 300, T.secret(link(300)), 1, "Brakk", "WARRIOR")
    m.__fire("ENCOUNTER_LOOT_RECEIVED", 2900, 300, link(300), 1, T.secret("Brakk"), "WARRIOR")
    assertEqual(#LF.Drops(), 0)
    m.__fire("ENCOUNTER_START", T.secret(2900), T.secret("Speaker Brokk"), 2, 5)
    m.__fire("ENCOUNTER_LOOT_RECEIVED", T.secret(2900), 300, link(300), 1, "Brakk", T.secret("WARRIOR"))
    local rec = only(LF)
    assertNil(rec.encounterID)
    assertEqual(labels(LF), "encounter:Encounter=1")
    m.lootHistory["2900:9"] = T.secret({})
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2900, 9)
    assertEqual(#LF.Drops(), 1)
end)

test("stand-down: timers and pending loads are dropped, the drops kept", function()
    local NS, m, LF = party()
    NS.Scoring = { Scorer = function() return function() return "pending" end end }
    m.addItem(link(300), ring(620))
    m.addItem(link(301), ring(620, { loadsNeeded = 1 }))
    brakkLoots(m, 300)
    brakkLoots(m, 301)
    NS.addon:OnSlashCommand("disable")
    m.advance(5)
    assertEqual(#LF.Drops(), 1, "the drop recorded before is kept; the load answering late is ignored")
    assertEqual(LF.Drops()[1].scoreTries, 0, "no retry ran while stood down")
    assertNil(LF.Receive({ link = link(300), source = "chat", looter = { name = "Brakk" } }))
    NS.Scoring = nil
    NS.addon:OnSlashCommand("enable")
    m.advance(1)
    assertEqual(LF.Stats().loading, 0)
end)

test("candidate: your unwanted types are read by your spec key, on Forever your talent tree's", function()
    local NS, _, m = T.enableAddon({ mock = function(mm)
        mm.__context.inInstance, mm.__context.instanceType = true, "party"
        mm.instance = { name = "The Rookery", difficultyID = 2 }
    end })
    local forever = NS.Compat.ClientKey() == "forever"
    -- WoW Forever keys the per-spec maps by "<classFile>:<tree>" (design §4.3); Retail by specID.
    if forever then m.seedTalents(1487, { { name = "Arcane", spent = 0 }, { name = "Fire", spent = 31 } }) end
    NS.Gear.Refresh("test")
    local key = forever and "MAGE:2" or NS.Gear.Candidate().specID
    -- red under: a feed that reads cfg.undesired[specID], the class-wide spec on Forever
    assertTrue(NS.SchemaRuntime.Set("comparison.undesired", { [key] = { ["2:15"] = true } }))
    m.addItem(link(400), def("INVTYPE_WEAPON", 650, { classID = 2, subClassID = 15 }))
    NS.LootFeed.Add(link(400))
    local rec = NS.LootFeed.Drops()[1]
    assertEqual(rec.me.verdict, "doesntWant", "a dagger is unwanted for the spec on screen")
end)

-- RX-04, RX-15 (rolls UX design §3.5, ruling 3; plan M6): Lockboxes and Containers are on by
-- default, each switched off on its own; Everything else that is rolled on is off, and takes an
-- item of no kind only when it is rolled on.
-- red under: the lockbox or container kind missing from the defaults, one switch turning both off,
-- or the catch-all taking an item no one rolled
test("filter: a lockbox passes by default; an item of no kind only rolled on, with the catch-all on", function()
    local NS = T.newAddon()
    local F = NS.FeedFilter.Filter
    assertEqual(NS.Setting("feed.categories.lockbox"), true); assertEqual(NS.Setting("feed.categories.container"), true)
    assertEqual(NS.Setting("feed.categories.other"), false)
    local lockbox = { itemID = 4632, classID = 15, subClassID = 0, quality = 2, category = "lockbox" }
    local bag = { itemID = 4496, classID = 1, subClassID = 0, quality = 1, category = "container" }
    local quiver = { itemID = 2101, classID = 11, subClassID = 2, quality = 1, category = "container" }
    local kindless = { itemID = 2589, classID = 12, subClassID = 0, quality = 2 }   -- a quest item
    local defaults = { categories = { lockbox = true, container = true, other = false } }
    local function check(facts, cfg, ctx, pass, why)
        local ok, reason = F(facts, cfg, ctx)
        assertEqual(ok, pass); assertEqual(reason, why)
    end
    check(lockbox, defaults, {}, true, nil)
    check(bag, defaults, {}, true, nil); check(quiver, defaults, { rolled = true }, true, nil)
    -- A quiver no one rolled on is a container too, not the catch-all's (RX-30; red under: the Quiver
    -- class left to Everything else, which takes only a rolled item)
    check(quiver, defaults, {}, true, nil)
    check(lockbox, { categories = { lockbox = false } }, {}, false, "category")
    check(bag, { categories = { lockbox = false } }, {}, true, nil)
    check(lockbox, { categories = { container = false } }, {}, true, nil)
    check(bag, { categories = { container = false } }, {}, false, "category")
    check(quiver, { categories = { container = false } }, {}, false, "category")
    check(lockbox, { minIlvlMode = "absolute", minIlvl = 600 }, {}, true, nil)
    check(kindless, defaults, { rolled = true }, false, "notWatched")
    check(kindless, { categories = { other = true } }, { rolled = true }, true, nil)
    check(kindless, { categories = { other = true } }, {}, false, "notWatched")
end)

-- DW-RG1 (owner report: Jade, an Uncommon crafting reagent, never reached the feed): a crafting
-- reagent (the Trade Goods class) is its own kind, on by default, rolled on or not; its switch hides
-- it as `category`; the quality gate still applies, so a Common reagent under the threshold stays
-- out while an Uncommon one at an Uncommon threshold shows.
-- red under: the reagent rung missing (Jade hidden as notWatched), the kind off by default, or the
-- kind skipping the quality gate
test("filter: a crafting reagent passes by default, rolled on or not; its switch and the quality gate still hold", function()
    local NS = T.newAddon()
    assertEqual(NS.Setting("feed.categories.reagent"), true)
    local jade = { itemID = 1529, classID = 7, subClassID = 11, quality = 2, equipLoc = "" }
    jade.category = NS.Collectibles.CategoryOf(jade)
    assertEqual(jade.category, "reagent")
    local F = NS.FeedFilter.Filter
    local on = { categories = { reagent = true, other = false } }
    local ok, why = F(jade, on, {}); assertTrue(ok); assertNil(why)
    ok, why = F(jade, on, { rolled = true }); assertTrue(ok); assertNil(why)
    ok, why = F(jade, { categories = { reagent = false } }, {}); assertFalse(ok); assertEqual(why, "category")
    local me = NS.Collectibles.Verdict(jade)
    assertEqual(me.verdict, "reagent")
    local function gate(facts, fixed)
        return NS.FeedFilter.PassesForMe(facts, { cfg = { categories = on.categories, fixed = fixed }, mode = "fixed",
            judge = function() return NS.Collectibles.Verdict(facts) end })
    end
    local pass, reason = gate(jade, 2)
    assertTrue(pass, "Uncommon Jade at an Uncommon threshold shows"); assertNil(reason)
    pass, reason = gate(jade, 3)
    assertFalse(pass); assertEqual(reason, "quality", "under a Rare threshold the gate holds")
    local cloth = { itemID = 2589, classID = 7, subClassID = 5, quality = 1, equipLoc = "", category = "reagent" }
    pass, reason = gate(cloth, 2)
    assertFalse(pass); assertEqual(reason, "quality", "a Common reagent stays out")
end)

-- DW-26A (DropWatcher#26): an item of the Quest class that does not bind is `questItem`, on by
-- default, rolled on or not; a soulbound one is of no kind as before. Read through the views the feed
-- uses, both clients.
-- red under: NS.Collectibles.Read without its questItems option, or the kind off by default
test("filter: a tradeable quest item passes by default, rolled on or not; a soulbound one has no kind", function()
    local NS = T.newAddon()
    local CO, F = NS.Collectibles, NS.FeedFilter.Filter
    local coin = { itemID = 19698, link = link(19698), classID = 12, subClassID = 0, quality = 2, equipLoc = "", bindType = 0 }
    CO.Read(coin)
    assertEqual(coin.category, "questItem"); assertEqual(CO.Verdict(coin).verdict, "questItem")
    local bound = { itemID = 19700, link = link(19700), classID = 12, subClassID = 0, quality = 2, equipLoc = "", bindType = 1 }
    CO.Read(bound)
    assertNil(bound.category); assertEqual(CO.Verdict(bound).verdict, "item")
    assertEqual(NS.Setting("feed.categories.questItem"), true)
    local defaults = { categories = NS.C.PROFILE.feed.categories }
    local ok, why = F(coin, defaults, {}); assertTrue(ok); assertNil(why)
    ok, why = F(bound, defaults, { rolled = true }); assertFalse(ok); assertEqual(why, "notWatched")
    ok, why = F(coin, { categories = { questItem = false, other = true } }, { rolled = true })
    assertFalse(ok); assertEqual(why, "category")
end)

-- LK-27 (DropWatcher#27): WoW Forever has Quest-class items that can be traded and are locked to a few
-- classes (idols, class books). Their class line made them tier tokens, judged against what you wear;
-- from LibKa0s v1.149.0 they are tradeable quest items. End to end: chat line, facts, filter, verdict.
-- red under: VerdictFacts minor 2 (a tier token in any slot, with a gain)
test("feed: a tradeable class-locked quest item is a tradeable quest item and no tier token, its kind on or off", function()
    local NS, m, LF = party()
    assertTrue(NS.SchemaRuntime.Set("feed.quality.fixed", 2))
    local function idol(id, bind, classes)
        m.addItem(link(id), { name = "Invented Idol", quality = 4, ilvl = 700, equipLoc = "", classID = 12,
            subClassID = 0, bindType = bind, stats = {} })
        m.tooltips.hyperlink[link(id)] = { lines = { { type = 21, leftText = "Classes: " .. (classes or "Mage, Priest, Warrior") } } }
    end
    idol(300, 0); idol(301, 0); idol(302, 1); idol(303, 0, "Hunter, Rogue")
    brakkLoots(m, 300)
    local rec = only(LF)
    local facts = NS.ItemFacts.Get(link(300))
    assertTrue(facts.classes ~= nil and facts.classes.MAGE, "its class line is read")
    assertFalse(facts.isTierToken); assertNil(facts.tokenSlot)
    assertEqual(rec.me.category, "questItem"); assertEqual(rec.me.verdict, "questItem")
    assertNil(rec.me.ilvlDelta, "no gain")
    -- One locked to other classes reads the same: a quest item is no gain for anyone.
    brakkLoots(m, 303)
    local theirs
    for _, d in ipairs(LF.Drops()) do if d.link == link(303) then theirs = d end end
    assertTrue(theirs ~= nil, "in the feed too"); assertEqual(theirs.me.verdict, "questItem")
    -- The kind off: out of the feed, still no token.
    assertTrue(NS.SchemaRuntime.Set("feed.categories.questItem", false))
    brakkLoots(m, 301)
    for _, d in ipairs(LF.Drops()) do assertTrue(d.link ~= link(301), "the kind off: the next one is not in the feed") end
    facts = NS.ItemFacts.Get(link(301))
    assertFalse(facts.isTierToken); assertEqual(facts.category, "questItem")
    -- One that binds on pickup is judged as before.
    assertTrue(NS.ItemFacts.Get(link(302)).isTierToken, "a soulbound one is still a tier token")
end)

test("judge: your verdict keeps one scorer and candidate per gear snapshot; a new snapshot or scorer starts afresh (LibKa0s#152)", function()
    local NS, m, LF = party()
    local made = 0
    NS.Scoring = { Scorer = function() made = made + 1; return function() return 12 end end,
        InUse = function() return "weights" end }
    local cands, real = 0, NS.Gear.Candidate
    NS.Gear.Candidate = function() cands = cands + 1; return real() end
    m.addItem(link(300), ring(620)); m.addItem(link(301), ring(620)); m.addItem(link(302), ring(620))
    brakkLoots(m, 300)
    brakkLoots(m, 301)
    assertEqual(made, 1, "two drops on one snapshot: one scorer")
    assertEqual(cands, 1, "and one candidate")
    LF.OnGearChanged()
    m.advance(0)
    assertEqual(made, 1, "a re-judge on the same snapshot reuses it")
    -- A rebuilt snapshot (any gear read that moved it) is a new table.
    local realSnap = NS.Gear.Snapshot
    local snap = realSnap()
    local rebuilt = setmetatable({}, { __index = snap })
    NS.Gear.Snapshot = function() return rebuilt end
    brakkLoots(m, 302)
    assertEqual(made, 2, "a new snapshot: a new scorer")
    assertEqual(cands, 2, "and a new candidate")
    NS.Gear.Snapshot = realSnap
    NS.Scoring = { Scorer = function() made = made + 1; return function() return 9 end end }
    LF.OnGearChanged()
    m.advance(0)
    assertEqual(made, 3, "another scorer table (a setting moved): a new scorer")
    NS.Gear.Candidate = real
    NS.Scoring = nil
end)

-- ---------------------------------------------------------------------------------------------
-- The verdict's opts for the looter and the candidates (Item Search split plan, A2 review)
-- ---------------------------------------------------------------------------------------------

-- Every opts the kernel is handed for someone other than you, and each scorer the verdict engine
-- made from a config naming the `weights` setting, on a party whose scorer setting is `weights`.
local function spyOpts(NS)
    assertTrue(NS.SchemaRuntime.Set("comparison.scorer", "weights"))
    assertTrue(NS.SchemaRuntime.Set("comparison.weights", { [62] = { INTELLECT = 1 } }))
    local made, seen = {}, {}
    local V, E = NS.VerdictEngine, NS.Evaluate
    local scorer, evaluate = V.Scorer, E.Evaluate
    V.Scorer = function(self, cfg)
        local fn = scorer(self, cfg)
        if fn and type(cfg) == "table" and cfg.scorer == "weights" and self:ScorerInUse(cfg) == "weights" then
            made[fn] = true
        end
        return fn
    end
    E.Evaluate = function(facts, cand, opts)
        -- your own verdict alone carries heirloomProtect (judgeMe)
        if type(opts) == "table" and opts.heirloomProtect == nil then seen[#seen + 1] = opts end
        return evaluate(facts, cand, opts)
    end
    return made, seen
end

local function assertOpts(LF, made, seen, who)
    assertTrue(#seen > 0, who .. " judged")
    for _, opts in ipairs(seen) do
        assertEqual(opts.verdictMode, LF.VERDICT_MODE, who .. ": the client's verdict mode")
        assertTrue(opts.scorer ~= nil and made[opts.scorer] == true, who .. ": the weights scorer the setting names")
    end
end

-- red under: judgeLooter handing evalOpts the feed's whole config, which has no verdictMode,
-- scorer or weights at its top level (WoW Forever's scoreFirst lost, the scorer setting ignored)
test("feed: the looter's verdict takes the client's verdict mode and the scorer setting", function()
    local NS, m, LF = party()
    local made, seen = spyOpts(NS)
    m.addItem(link(300), ring(620))
    brakkLoots(m, 300)
    brakkWears(m, 630)
    m.advance(0)
    assertTrue(only(LF).them ~= nil, "Brakk judged")
    assertOpts(LF, made, seen, "the looter")
end)

-- red under: candidateEntry handing evalOpts the feed's whole config
test("own: each candidate's verdict takes the client's verdict mode and the scorer setting", function()
    local NS, m, LF = party()
    local made, seen = spyOpts(NS)
    m.addItem(link(300), ring(590, T.forever and { bindType = 2 } or nil))
    brakkWears(m, 580)
    chat(m, "You receive loot: " .. link(300) .. ".")
    m.advance(0)
    assertEqual(only(LF).candidates[BRAKK].status, "ready")
    assertOpts(LF, made, seen, "a candidate")
end)

-- DRW-19: the judge is modules/FeedJudge.lua's and the re-judge path modules/FeedRejudge.lua's, so
-- the feed orchestrator (modules/LootFeed.lua) stays under the 1100-line split point its
-- complexity-watch entry set. FeedJudge loads before the feed (the feed and the re-judge path take
-- it at load), and FeedRejudge directly after it (it extends NS.LootFeed at load, and its stand-down
-- step runs right after the feed's).
-- red under: the judge or the re-judge path folded back into modules/LootFeed.lua (the file past
-- 1100 lines, or NS.FeedJudge or the re-judge surface gone), LF.FoldTimer kept beside
-- FeedJudge.FoldTimer, or either peeled module moved in the TOC
test("feed: the judge and the re-judge path are their own modules, and the feed stays under its split point", function()
    local NS, _, LF = party()
    local FJ = NS.FeedJudge
    assertTrue(type(FJ) == "table", "NS.FeedJudge")
    for _, k in ipairs({ "JudgeMe", "GateCtx", "FoldTimer", "Estimate", "JudgeCandidates", "JudgeLooter",
        "VerdictOf", "IlvlOf", "TradeOf" }) do
        assertTrue(type(FJ[k]) == "function", "FeedJudge." .. k)
    end
    assertEqual(FJ.VerdictOf(nil), "-")
    assertEqual(FJ.VerdictOf({ verdict = "upgrade" }), "upgrade")
    assertNil(LF.FoldTimer, "FoldTimer is the judge's alone")
    for _, k in ipairs({ "NotePending", "ScoreRetries", "SweepTrade", "ArmTradeSweep", "OnInspectDone",
        "Refresh", "ApplyBagItem", "ReadBagItems", "OnGearChanged" }) do
        assertTrue(type(LF[k]) == "function", "the re-judge path's LootFeed." .. k)
    end
    local Loader = dofile("tests/_kit/loader.lua")
    local at = {}
    for i, rel in ipairs(Loader.tocFiles("DropWatcher.toc")) do at[rel] = i end
    local judge, feed, rejudge = at["modules/FeedJudge.lua"], at["modules/LootFeed.lua"], at["modules/FeedRejudge.lua"]
    assertTrue(judge ~= nil and feed ~= nil and rejudge ~= nil, "all three in the TOC")
    assertTrue(judge < feed, "FeedJudge loads before the feed")
    assertEqual(rejudge, feed + 1, "FeedRejudge loads directly after the feed")
    for _, path in ipairs({ "modules/LootFeed.lua", "modules/FeedJudge.lua", "modules/FeedRejudge.lua" }) do
        local lines = 0
        for _ in io.lines(path) do lines = lines + 1 end
        assertTrue(lines < 1100, path .. " is " .. lines .. " lines")
    end
end)
