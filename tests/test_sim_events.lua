-- tests/test_sim_events.lua — the simulator's event drivers and the world it answers (simulator
-- spec §2): loot lines written from the client's LOOT_ITEM* GlobalStrings and read by the real
-- parser and feed; the invented group answered through NS.Compat (the roster, the situation, the
-- announce channel); inspect replies through the broker's real queue after a seeded random delay;
-- boss pulls and kills with their combat edge and restriction, the ask queued meanwhile and
-- flushed after; a keystone run; your own drops' trade windows read by the trade timer; a
-- simulated completed trade settled by the history's own reader; the item kinds (issue #13): one
-- burst line in eight from the pool's extras and `drop <kind>`; the stop that ends what the
-- drivers raised (modules/SimWorld.lua, modules/SimEvents.lua, core/CompatWorld.lua); and a
-- simulated roll's stand-in and side card under the live fade (TS2-3).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function link(id, ilvl)
    return ("|cnIQ4:|Hitem:%d::::::::90:::::%d|h[Item %d]|h|r"):format(id, ilvl or 0, id)
end

local function ring(ilvl)
    return { name = "Ring", quality = 4, ilvl = ilvl, equipLoc = "INVTYPE_FINGER", classID = 4,
        subClassID = 0, bindType = 1, stats = {} }
end

-- Item levels per difficulty in the journal the cases seed.
local LEVEL = { [1] = 580, [2] = 590, [23] = 600, [8] = 610, [17] = 590, [14] = 600, [15] = 610, [16] = 620 }

-- Two dungeons of the newest tier, each dropping two rings at every dungeon difficulty, and a raid
-- dropping a ring at every raid difficulty.
local function seedJournal(m)
    local j = m.journal
    j.tiers = { { dungeons = { { id = 101, name = "Ashen Vault" }, { id = 102, name = "Tidewell" } },
        raids = { { id = 201, name = "The Spire" } } } }
    local function add(inst, d, n)
        local id = inst * 1000 + d * 10 + n
        local l = link(id, LEVEL[d])
        m.addItem(l, ring(LEVEL[d]))
        return { itemID = id, link = l, encounterID = 2000 + n }
    end
    for _, inst in ipairs({ 101, 102 }) do
        j.loot[inst] = {}
        for _, d in ipairs({ 1, 2, 23, 8 }) do j.loot[inst][d] = { add(inst, d, 1), add(inst, d, 2) } end
    end
    j.loot[201] = {}
    for _, d in ipairs({ 17, 14, 15, 16 }) do j.loot[201][d] = { add(201, d, 1) } end
end

-- An enabled instance, solo; the player (a mage) wears two 590 rings. `opts` = { situation, kind,
-- size, seed }. A simulation runs with its pool, its group and the group joined.
local function sim(opts)
    opts = opts or {}
    local NS, _, m = T.enableAddon(opts.mock and { mock = opts.mock } or nil)
    m.addItem(link(100, 590), ring(590))
    m.addItem(link(101, 590), ring(590))
    m.inventory.player[11], m.inventory.player[12] = link(100, 590), link(101, 590)
    m.INVTYPE_FINGER = "Finger"
    seedJournal(m)
    if opts.before then opts.before(NS, m) end
    m.journalToBags()   -- WoW Forever's pool is your own gear (modules/SimPool.lua)
    local situation = opts.situation or "dungeon"
    assertTrue(T.simBare(NS):Start({ scenario = "test", situation = situation, seed = opts.seed or 11 }))
    NS.SimPool.Build({ situation = situation })
    local members = NS.SimRoster.Create({ kind = opts.kind or "party", size = opts.size, seed = opts.seed or 5 })
    NS.SimEvents.Join()
    m.advance(0)
    return NS, m, members
end

local function printed(m, needle)
    local n = 0
    for _, line in ipairs(m.prints) do
        if line:find(needle, 1, true) then n = n + 1 end
    end
    return n
end

local function drops(NS)
    return NS.LootFeed.Drops("live")
end

local function lastDrop(NS)
    local list = drops(NS)
    return list[#list]
end

-- On Forever no member has a realm (forever-quirks-§4): any member stands for "another realm", and
-- the last for "your realm", each named by its whole name.
local function otherRealm(members)
    if T.forever then return members[1] end
    for _, mem in ipairs(members) do
        if mem.realm ~= "Testrealm" then return mem end
    end
    return nil
end

local function sameRealm(members)
    if T.forever then return members[#members] end
    for _, mem in ipairs(members) do
        if mem.realm == "Testrealm" then return mem end
    end
    return nil
end

-- ---------------------------------------------------------------------------------------------
-- The loot lines (pure)
-- ---------------------------------------------------------------------------------------------

test("sim lines: every LOOT_ITEM* shape is written from its GlobalString and read back by the parser", function()
    local NS, _, m = T.newAddon()
    local E, LP = NS.SimEvents, NS.LootParser
    local l = link(4242, 600)
    for _, kind in ipairs({ "loot", "bonus", "pushed" }) do
        for _, qty in ipairs({ 1, 3 }) do
            local mine = E.WriteLine(m, kind, true, nil, l, qty)
            assertTrue(mine ~= nil, kind .. " self line")
            local loot = LP.Parse(mine)
            assertTrue(loot ~= nil and loot.isSelf, kind .. " self parsed: " .. mine)
            assertEqual(loot.kind, kind); assertEqual(loot.qty, qty); assertEqual(loot.link, l)
            local theirs = E.WriteLine(m, kind, false, "Brakk-Stormhold", l, qty)
            loot = LP.Parse(theirs)
            assertTrue(loot ~= nil and not loot.isSelf, kind .. " other parsed: " .. theirs)
            assertEqual(loot.looterName, "Brakk-Stormhold"); assertEqual(loot.kind, kind); assertEqual(loot.qty, qty)
        end
    end
    assertEqual(E.GlobalFor("bonus", true, true), "LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE")
    assertEqual(E.GlobalFor("loot", false, false), "LOOT_ITEM")
end)

test("sim lines: a locale that reorders its arguments is written in its own order", function()
    local NS, _, m = T.newAddon()
    local E = NS.SimEvents
    assertEqual(E.Render("%2$s gets %1$s, 100%%", { "the ring", "Seta" }), "Seta gets the ring, 100%")
    m.LOOT_ITEM = "%2$s : butin pour %1$s."
    local text = E.WriteLine(m, "loot", false, "Seta", link(7, 600), 1)
    assertEqual(text, link(7, 600) .. " : butin pour Seta.")
    local loot = NS.LootParser.Parse(text)
    assertEqual(loot.looterName, "Seta", "the parser reads the locale's order back")
    m.LOOT_ITEM = nil
    assertNil(E.WriteLine(m, "loot", false, "Seta", link(7, 600), 1), "no GlobalString: no line")
end)

test("sim lines: a burst has one to three lines, your own when asked, and a looter from another realm", function()
    local NS = T.newAddon()
    local E, R = NS.SimEvents, NS.SimRoster
    local members = R.Members({ kind = "raid", size = 12, ownRealm = "Testrealm" }, R.Random(3))
    local pool = { { link = "a" }, { link = "b" } }
    for seed = 1, 30 do
        local plan = E.Plan(nil, members, pool, R.Random(seed), nil, "Testrealm")
        assertTrue(#plan >= 1 and #plan <= 3, "1 to 3 lines")
        local cross = false
        for _, line in ipairs(plan) do
            assertTrue(line.qty == 1 or line.qty == 2)
            assertTrue(line.kind == "loot" or line.kind == "bonus")
            if line.looter and line.looter.realm ~= "Testrealm" then cross = true end
        end
        if #plan >= 2 then assertTrue(cross, "a burst of two or more has a looter from another realm") end
    end
    for _, line in ipairs(E.Plan(4, members, pool, R.Random(2), "me", "Testrealm")) do
        assertNil(line.looter, "every line is yours")
    end
    assertEqual(#E.Plan(2, members, {}, R.Random(2)), 0, "an empty pool drops nothing")
    local brakk = members[1]
    assertEqual(E.ChatName(brakk, brakk.realm), brakk.name, "your realm: bare")
    assertEqual(E.ChatName(brakk, "Elsewhere"), brakk.fullName, "another realm: Name-Realm")
end)

-- Bonus rolls are Retail's alone (Forever port design §4.4, clients-§6): a seeded burst plays the
-- same lines on both clients, and on WoW Forever none of them is a bonus roll.
test("sim lines: no bonus roll on Forever", function()
    local NS = T.newAddon()
    local E, R = NS.SimEvents, NS.SimRoster
    local members = R.Members({ kind = "raid", size = 12, ownRealm = "Testrealm" }, R.Random(3))
    local bonus = 0
    for seed = 1, 60 do
        for _, line in ipairs(E.Plan(3, members, { { link = "a" } }, R.Random(seed), nil, "Testrealm")) do
            if line.kind == "bonus" then bonus = bonus + 1 end
        end
    end
    assertEqual(bonus > 0, NS.Compat.ClientKey() == "retail", "bonus rolls: " .. bonus)
end)

-- ---------------------------------------------------------------------------------------------
-- The group and the world, through NS.Compat
-- ---------------------------------------------------------------------------------------------

test("sim world: the roster, the situation and the announce channel read the invented party", function()
    local NS, m, members = sim()
    assertEqual(NS.Roster.Count(), 5, "you and four members")
    for _, mem in ipairs(members) do
        local r = NS.Roster.Get(mem.guid)
        assertTrue(r ~= nil, "member in the roster")
        assertEqual(r.fullName, mem.fullName); assertEqual(r.classFile, mem.classFile); assertEqual(r.unit, mem.unit)
    end
    assertEqual(NS.Situations.Current(), "dungeon")
    assertEqual(NS.Asks.AnnounceChannel(), "PARTY")
    local name = NS.Compat.InstanceInfo()
    -- WoW Forever's pool is your own gear, from no instance (modules/SimPool.lua).
    assertEqual(name, T.forever and "Simulated instance" or "Ashen Vault", "the instance the pool came from")
    local real = NS.SimSeam:Live(NS.Situations.ReadInputs)
    assertFalse(real.inGroup, "a live read sees the real world"); assertFalse(real.inInstance)
    assertEqual(#m.inspect.notified, 0)
end)

test("sim world: in a raid you are raid1 and the members raid2 onward; the channel is RAID", function()
    local NS, _, members = sim({ situation = "raid", kind = "raid", size = 12 })
    assertEqual(NS.Roster.Count(), 13)
    assertEqual(NS.Roster.Player().unit, "raid1")
    assertEqual(members[1].unit, "raid2")
    assertEqual(NS.Situations.Current(), "raid")
    assertEqual(NS.Asks.AnnounceChannel(), "RAID")
end)

test("sim world: the stop puts the real world back", function()
    local NS = sim()
    NS.Sim:Stop()
    assertEqual(NS.Roster.Count(), 1, "solo again")
    assertEqual(NS.Situations.Current(), "solo")
    assertNil(NS.Asks.AnnounceChannel())
end)

-- ---------------------------------------------------------------------------------------------
-- Loot through the real handler
-- ---------------------------------------------------------------------------------------------

test("sim loot: a member's line goes through the parser into the feed, under their GUID", function()
    local NS, m, members = sim({ kind = "raid", size = 12, situation = "raid" })
    local hits = NS.LootParser.Stats().hits
    local away = otherRealm(members)
    local home = sameRealm(members)
    assertEqual(NS.SimEvents.Loot(1, away.fullName), 1)
    m.advance(0)
    assertEqual(NS.LootParser.Stats().hits, hits + 1, "the parser read the line")
    local rec = lastDrop(NS)
    assertTrue(rec.sim, "a simulated drop")
    assertEqual(rec.looter.guid, away.guid, "a looter from another realm resolves")
    assertEqual(rec.situation, "raid")
    assertEqual(NS.SimEvents.Loot(1, home.name), 1)
    m.advance(0)
    assertEqual(lastDrop(NS).looter.guid, home.guid, "a bare name on your realm resolves")
    assertEqual(NS.SimEvents.Loot(1, "Nobody"), 0, "not in the group")
    assertEqual(#(NS.addon.db.global.history.groups or {}), 0, "saved history is never written")
end)

test("sim loot: n random lines, and nothing without a running simulation or a pool", function()
    local NS, m = sim()
    local before = #drops(NS)
    local sent = NS.SimEvents.Loot(3)
    assertEqual(sent, 3)
    m.advance(0)
    assertTrue(#drops(NS) >= before + 1, "the lines became drops (a multiple of one item merges no line)")
    NS.Sim:Stop()
    local n, why = NS.SimEvents.Loot(1)
    assertEqual(n, 0); assertEqual(why, "notRunning")
end)

test("sim lines: about one line in eight is one of the pool's extras, and without them nothing moves (issue #13)", function()
    local NS = T.newAddon()
    local E, R = NS.SimEvents, NS.SimRoster
    local members = R.Members({ kind = "raid", size = 12, ownRealm = "Testrealm" }, R.Random(3))
    local gear, extras = { { link = "a" }, { link = "b" } }, { { link = "reins" } }
    local fromExtras, total = 0, 0
    for seed = 1, 200 do
        local plain = E.Plan(3, members, gear, R.Random(seed), nil, "Testrealm")
        local none = E.Plan(3, members, gear, R.Random(seed), nil, "Testrealm", {})
        for i, line in ipairs(plain) do
            assertTrue(line.entry == none[i].entry and line.looter == none[i].looter, "no extras: the same seeded burst")
        end
        for _, line in ipairs(E.Plan(3, members, gear, R.Random(seed), nil, "Testrealm", extras)) do
            total = total + 1
            if line.entry == extras[1] then fromExtras = fromExtras + 1 end
        end
    end
    local share = fromExtras / total
    assertTrue(share > 0.07 and share < 0.19, "about one in eight: " .. share)
end)

-- A mount in the Mythic dungeon's loot, not yet collected.
local function withMount(NS, m)
    local l = link(7001, 0)
    m.addItem(l, { name = "Reins", quality = 4, ilvl = 1, equipLoc = "", classID = 15, subClassID = 5, bindType = 1,
        stats = {} })
    m.mounts.byItem[7001], m.mounts.collected[77] = 77, false
    local loot = m.journal.loot[101][NS.Constants.DIFFICULTY.MYTHIC_DUNGEON]
    loot[#loot + 1] = { itemID = 7001, link = l, encounterID = 2009 }
end

-- TS-4 of docs/test-sim/2026-12-30/. red under: no curated quest item on WoW Forever, one on Retail (where
-- a Darkmoon card is a reagent), or a load asked for only when the verb is typed (its first press misses)
test("sim drop: a tradeable quest item is WoW Forever's curated Darkmoon card, asked for when the pool is built", function()
    local l = "|cnIQ4:|Hitem:19276::::::::60:::::|h[Ace of Portals]|h|r"
    local NS, m = sim({ before = function(NS0, m0)
        local byLink = m0.C_Item.GetItemInfo
        m0.C_Item.GetItemInfo = function(x)
            if x == 19276 then return byLink(l) end
            return byLink(x)
        end
        NS0.SchemaRuntime.Set("feed.quality.fixed", 2)
    end })
    local asked = 0
    for _, id in ipairs(m.loadRequests) do if id == 19276 then asked = asked + 1 end end
    assertEqual(asked > 0, T.forever, "asked for by the build, on WoW Forever alone")
    m.addItem(l, { name = "Ace of Portals", quality = 4, ilvl = 60, equipLoc = "", classID = 12, subClassID = 0,
        bindType = 0, stats = {} })
    if not T.forever then
        assertEqual(select(2, NS.SimEvents.Drop("questItem", "me")), "noSample")
        return
    end
    assertEqual(NS.SimEvents.Drop("questItem", "me"), 1)
    m.advance(0)
    local rec = lastDrop(NS)
    assertEqual(rec.itemID, 19276); assertTrue(rec.isMine and rec.sim)
    assertEqual(rec.me.verdict, "questItem"); assertEqual(NS.CollectCells.Text(rec.me), "Darkmoon card")
end)

test("sim drop: one drop of a named kind goes through the parser into the feed, judged for your collection", function()
    -- red under: no `drop` entry point, so a mount could only come by chance in a burst
    local NS, m, members = sim({ before = withMount })
    local E = NS.SimEvents
    if T.forever then
        -- The mount is the Encounter Journal pool's (Retail's alone, Forever port design §4.4); WoW
        -- Forever's pool is your own gear, so it has none. The kind, the looter and the stop are shared.
        assertEqual(select(2, E.Drop("mount", "me")), "noSample", "no mount in your own gear")
        assertEqual(E.Drop("equipment", "me"), 1)
        m.advance(0)
        assertEqual(lastDrop(NS).facts.category, "equipment"); assertTrue(lastDrop(NS).isMine and lastDrop(NS).sim)
        assertEqual(E.Drop("equipment", members[1].name), 1)
        m.advance(0)
        assertEqual(lastDrop(NS).looter.guid, members[1].guid)
        assertEqual(select(2, E.Drop("toy")), "noSample")
        assertEqual(select(2, E.Drop("equipment", "Nobody")), "noLooter")
        NS.Sim:Stop()
        assertEqual(select(2, E.Drop("equipment")), "notRunning")
        return
    end
    assertEqual(E.Drop("mount", "me"), 1)
    m.advance(0)
    local rec = lastDrop(NS)
    assertEqual(rec.itemID, 7001); assertTrue(rec.isMine and rec.sim)
    assertEqual(rec.facts.category, "mount")
    assertEqual(rec.me.verdict, "newCollect", "judged for your collection")
    assertEqual(E.Drop("mount", members[1].name), 1)
    m.advance(0)
    assertEqual(lastDrop(NS).looter.guid, members[1].guid)
    assertEqual(E.Drop("equipment", "me"), 1)
    m.advance(0)
    assertEqual(lastDrop(NS).facts.category, "equipment")
    local n, why = E.Drop("toy")
    assertEqual(n, 0); assertEqual(why, "noSample")
    n, why = E.Drop("mount", "Nobody")
    assertEqual(n, 0); assertEqual(why, "noLooter")
    NS.Sim:Stop()
    n, why = E.Drop("mount")
    assertEqual(n, 0); assertEqual(why, "notRunning")
end)

-- ---------------------------------------------------------------------------------------------
-- Inspect replies through the broker
-- ---------------------------------------------------------------------------------------------

test("sim inspect: a looter is read through the broker's queue after the reply, never the fast path", function()
    local NS, m, members = sim()
    local brakk = members[1]
    NS.SimEvents.Loot(1, brakk.name)
    m.advance(0)
    local rec = lastDrop(NS)
    m.advance(0.1)
    local e = NS.Inspect.Get(brakk.guid)
    assertTrue(e ~= nil and e.status == "pending", "queued and in flight, not cached")
    assertEqual(#m.inspect.notified, 0, "no real inspect")
    m.advance(3)
    e = NS.Inspect.Get(brakk.guid)
    assertEqual(e.status, "fresh", "the reply was read")
    local worn = 0
    for slot, l in pairs(brakk.gear) do
        worn = worn + 1
        assertEqual(e.gear[slot].link, l)
    end
    assertTrue(worn > 0)
    m.advance(1)
    assertTrue(NS.LootFeed.Get(rec.id).them ~= nil, "the looter's verdict, from the kernel")
    assertTrue(NS.SimWorld.PROVIDERS ~= nil)
end)

test("sim inspect: a failing member times out; a member out of range waits and gives up", function()
    local NS, m, members = sim()
    local fail, far = members[1], members[2]
    NS.SimWorld.SetMember(fail.guid, { failing = true })
    NS.SimWorld.SetMember(far.guid, { far = true })
    NS.Inspect.Request(fail.guid, NS.Inspect.PRIORITY.looter)
    NS.Inspect.Request(far.guid, NS.Inspect.PRIORITY.looter)
    m.advance(40)
    assertEqual(NS.Inspect.Get(fail.guid).status, "failed")
    assertEqual(NS.Inspect.Get(far.guid).status, "outOfRange")
    assertFalse(NS.SimWorld.SetMember("Player-0-0", { far = true }), "not a member")
end)

test("sim inspect: the reply delay is the session's seeded random source", function()
    local function firstReply(seed)
        local NS, m, members = sim({ seed = seed })
        NS.Inspect.Request(members[1].guid, NS.Inspect.PRIORITY.looter)
        local t0 = m.GetTime()
        for _ = 1, 40 do
            m.advance(0.05)
            local e = NS.Inspect.Get(members[1].guid)
            if e and e.status == "fresh" then return m.GetTime() - t0 end
        end
        return nil
    end
    local a, b = firstReply(21), firstReply(21)
    assertTrue(a ~= nil, "answered")
    assertEqual(a, b, "the same seed replays the same delay")
end)

-- ---------------------------------------------------------------------------------------------
-- Encounters, combat and restrictions
-- ---------------------------------------------------------------------------------------------

test("sim encounter: a pull raises combat and the lockdown; the ask waits and goes out after the kill", function()
    local NS, m, members = sim()
    local E, brakk = NS.SimEvents, members[1]
    NS.SimEvents.Loot(1, brakk.name)
    m.advance(5)
    local rec = lastDrop(NS)
    local enc = E.Pull()
    assertEqual(enc.id, E.ENCOUNTER_BASE + 1); assertEqual(enc.name, E.BOSSES[1])
    assertEqual(select(2, E.Pull()), "engaged")
    assertTrue(E.Status().combat)
    assertTrue(NS.Restrictions.ActiveSet().encounter, "the Encounter restriction")
    assertTrue(NS.Restrictions.ActiveSet().combat, "the combat edge")
    local state = NS.Asks.Request("ask", brakk.name, rec.id)
    assertEqual(state, "queued", "held during the lockdown")
    assertEqual(printed(m, "[sim] WHISPER"), 0)
    E.Kill()
    m.advance(5)
    assertFalse(E.Status().combat)
    assertNil(NS.Restrictions.ActiveSet().encounter, "lifted")
    assertEqual(printed(m, "[sim] WHISPER to " .. brakk.fullName), 1, "flushed after the kill, printed")
    assertEqual(#m.chatSent, 0, "nothing reached the client")
    assertEqual(select(2, E.Kill()), "notEngaged")
end)

test("sim encounter: loot after a kill joins the boss's group, named by the pull", function()
    local NS, m, members = sim()
    local E = NS.SimEvents
    E.Pull({ name = "Warden Test" })
    E.Kill()
    E.Loot(1, members[2].name)
    m.advance(0)
    local rec = lastDrop(NS)
    assertEqual(rec.group.label, "Warden Test")
    assertEqual(E.Status().kills, 1)
    E.Pull(); E.Kill(false)
    assertEqual(E.Status().kills, 1, "a wipe is not a kill")
end)

test("sim encounter: a keystone run groups its loot and holds the ChallengeMode restriction", function()
    local NS, m, members = sim({ situation = "mythicPlus" })
    local E = NS.SimEvents
    assertEqual(NS.Situations.Current(), "mythicPlus")
    local run = E.RunStart()
    assertTrue(NS.Compat.ChallengeModeActive())
    assertTrue(NS.Restrictions.ActiveSet().challengeMode)
    assertEqual(select(2, E.RunStart()), "inRun")
    E.Loot(1, members[1].name)
    m.advance(0)
    assertEqual(lastDrop(NS).group.label, run.name, "the run's group, named for its dungeon")
    E.RunEnd()
    assertFalse(NS.Compat.ChallengeModeActive())
    assertNil(NS.Restrictions.ActiveSet().challengeMode)
    assertEqual(select(2, E.RunEnd()), "noRun")
end, T.RETAIL_ONLY)

test("sim combat: the stop ends a combat edge it raised", function()
    local NS = sim()
    NS.SimEvents.Pull()
    assertTrue(NS.Restrictions.InCombat())
    NS.Sim:Stop()
    assertFalse(NS.Restrictions.InCombat(), "the edge ended with the simulation")
    assertNil(NS.Restrictions.ActiveSet().encounter)
end)

-- ---------------------------------------------------------------------------------------------
-- Your own drops: bags and trade windows
-- ---------------------------------------------------------------------------------------------

test("sim own drops: they land in your bags with a trade window the trade timer counts down", function()
    local NS, m = sim()
    local E, W = NS.SimEvents, NS.SimWorld
    assertEqual(E.Loot(2, "me"), 2)
    m.advance(3)
    local own = {}
    for _, rec in ipairs(drops(NS)) do
        if rec.isMine then own[#own + 1] = rec end
    end
    assertEqual(#own, 2, "both are yours")
    assertEqual(#W.BagItems(), 2)
    local soon = NS.TradeTimer.ForDrop(own[1].id)
    local later = NS.TradeTimer.ForDrop(own[2].id)
    assertTrue(soon ~= nil and later ~= nil, "the timer found both in the bags")
    local t = m.GetTime()
    assertTrue(math.abs(soon.expiresAt - t - (E.ENDING_SOON - 3)) < 1, "the first is ending soon")
    assertTrue(math.abs(later.expiresAt - t - (E.TRADE_WINDOW - 3)) < 1, "the next has the full window")
    m.advance(E.ENDING_SOON + 5)
    NS.TradeTimer.Scan("test")
    assertTrue(NS.TradeTimer.ForDrop(own[1].id).expired, "the window closed")
    assertFalse(NS.TradeTimer.ForDrop(own[2].id).expired)
    assertEqual(#m.chatSent, 0)
end, T.RETAIL_ONLY)

test("sim own drops: read at their bag slot from their link, and their tooltip is their link's (DW-80)", function()
    local NS, m = sim()
    NS.SimEvents.Loot(1, "me")
    m.advance(3)
    local rec = lastDrop(NS)
    local e = NS.TradeTimer.ForDrop(rec.id)
    assertTrue(e ~= nil, "matched to its simulated bag item")
    assertEqual(rec.facts.ilvlSource, "current"); assertEqual(rec.facts.qualitySource, "location")
    assertEqual(rec.facts.ilvl, NS.ItemFacts.Get(rec.link).ilvl)
    local b = { link = rec.link, ownDropId = rec.id }
    assertEqual(NS.WindowGroup.SetItemTooltip(m.GameTooltip, b), "bag")
    assertEqual(m.tooltipSets[#m.tooltipSets], "link:" .. rec.link, "a simulated slot shows its link")
end)

test("sim own drops: the scenario sets the window and the ending-soon count", function()
    local NS, m = sim()
    local E = NS.SimEvents
    assertTrue(E.Configure({ window = 600, endingSoonCount = 0 }))
    E.Loot(1, "me")
    m.advance(3)
    local e = NS.TradeTimer.ForDrop(lastDrop(NS).id)
    assertTrue(math.abs(e.expiresAt - m.GetTime() - 597) < 1)
    NS.Sim:Stop()
    assertFalse(E.Configure({}), "no simulation")
    assertEqual(#NS.SimWorld.BagItems(), 0)
end, T.RETAIL_ONLY)

-- ---------------------------------------------------------------------------------------------
-- A simulated completed trade
-- ---------------------------------------------------------------------------------------------

local function outcomeOf(NS, rec)
    return NS.History.OutcomeOf(rec.id)
end

test("sim trade: your drop traded away and another's received land in the session's history log", function()
    local NS, m, members = sim()
    local E = NS.SimEvents
    E.Configure({ endingSoonCount = 0 })
    E.Loot(1, "me")
    E.Loot(1, members[2].name)
    m.advance(3)
    local list = drops(NS)
    local mine, theirs
    for _, rec in ipairs(list) do
        if rec.isMine then mine = rec else theirs = rec end
    end
    assertTrue(E.Trade(mine.id))
    assertEqual(outcomeOf(NS, mine), "tradedAway")
    assertEqual(#NS.SimWorld.BagItems(), 0, "the item left your bags")
    assertTrue(E.Trade(theirs.id))
    assertEqual(outcomeOf(NS, theirs), "received")
    assertEqual(E.Status().trades, 2)
    assertEqual(#(NS.addon.db.global.history.groups or {}), 0, "saved history untouched")
    assertTrue(#NS.SimHost.HistoryLog().groups > 0, "the session's log holds them")
    assertEqual(#m.tradeCalls, 0, "no real trade")
end)

test("sim trade: a sent ask and offer, then the trades, stamp the session's entries and fill Insights' cards", function()
    -- issue #12 (Insights design spec §4.3): the simulation exercises the stamps, settledAt and got end to end
    local NS, m, members = sim()
    local E, H = NS.SimEvents, NS.History
    E.Configure({ endingSoonCount = 0 })
    E.Loot(1, "me")
    E.Loot(1, members[2].name)
    m.advance(3)
    local mine, theirs
    for _, rec in ipairs(drops(NS)) do
        if rec.isMine then mine = rec else theirs = rec end
    end
    NS.addon:SendMessage(NS.MSG.ASK_STATE_CHANGED, theirs.id, "sent", "ask")
    NS.addon:SendMessage(NS.MSG.ASK_STATE_CHANGED, mine.id, "sent", "offer")
    local asked, offered = H.EntryOf(theirs.id), H.EntryOf(mine.id)
    assertTrue(asked.askedAt ~= nil and offered.offeredAt ~= nil, "both sends stamped")
    assertTrue(E.Trade(theirs.id)); assertTrue(E.Trade(mine.id))
    assertTrue(asked.settledAt ~= nil and asked.got ~= nil, "received: settled, its verdict frozen")
    assertTrue(offered.settledAt ~= nil and offered.got == nil, "traded away: settled, nothing frozen")
    local IF, IS = NS.InsightsFilters, NS.InsightsStats
    local rows = IF.Rows(NS.SimHost.HistoryLog().groups)
    local t = IS.Compute(rows, IF.Period(rows, 30, "all", m.time())).totals
    assertEqual(t.asks, 1); assertEqual(t.received, 1); assertEqual(t.askHits, 1); assertEqual(t.success, 1)
    assertEqual(t.offers, 1); assertEqual(t.tradedAway, 1)
    assertEqual(t.asksLegacy, 0); assertEqual(t.offersLegacy, 0, "nothing inferred: every entry is stamped")
    assertEqual(#(NS.addon.db.global.history.groups or {}), 0, "saved history untouched")
end)

test("sim trade: refused for an unknown drop, a real one and an expired own drop", function()
    local realID
    local NS, m = sim({ before = function(NS0, m0)
        m0.addItem(link(555, 600), ring(600))
        realID = NS0.LootFeed.Add(link(555, 600), "Brakk")
        m0.advance(0)
    end })
    local E = NS.SimEvents
    assertEqual(select(2, E.Trade(999)), "noDrop")
    assertEqual(select(2, E.Trade(realID)), "notSim", "a drop the simulation did not make")
    E.Loot(1, "me")
    m.advance(3)
    local mine = lastDrop(NS)
    m.advance(E.ENDING_SOON + 1)
    assertEqual(select(2, E.Trade(mine.id)), "expired")
    assertEqual(outcomeOf(NS, mine) == "tradedAway", false)
end)

test("sim stop: your simulated bag items leave the gear snapshot and the trade timer", function()
    local NS, m = sim()
    NS.SimEvents.Loot(1, "me")
    m.advance(3)
    local id = lastDrop(NS).id
    -- WoW Forever matches the bag item with no countdown (Forever port design §4.4).
    assertEqual(NS.TradeTimer.LiveCount(), T.forever and 0 or 1)
    assertTrue(NS.TradeTimer.ForDrop(id) ~= nil, "matched to its simulated bag item")
    NS.Sim:Stop()
    m.advance(3)
    assertEqual(NS.TradeTimer.LiveCount(), 0)
    assertTrue(NS.TradeTimer.ForDrop(id) == nil, "its entry left with the bag item")
    assertEqual(#NS.SimWorld.BagItems(), 0)
end)

-- ---------------------------------------------------------------------------------------------
-- Group-loot rolls (Forever port design §8, plan DW-FP17): a both-clients feature
-- ---------------------------------------------------------------------------------------------

-- One roll plan's rows: each chosen before the close, Need, Greed or Pass, and a pass carries no
-- number while every other row carries a distinct one from 1 to 100.
local function assertRollRows(plan)
    local numbers = {}
    for _, r in ipairs(plan.rows) do
        assertTrue(r.at > 0 and r.at < plan.close, "chosen before the close")
        assertTrue(r.state == 0 or r.state == 3 or r.state == 5, "Need, Greed or Pass")
        if r.state == 5 then
            assertNil(r.roll, "a pass has no number")
        else
            assertTrue(r.roll >= 1 and r.roll <= 100)
            assertNil(numbers[r.roll], "no tie")
            numbers[r.roll] = true
        end
    end
end

test("sim roll plan: choices over a few seconds, numbers at the close, a winner or everyone passing", function()
    local NS = T.newAddon()
    local E = NS.SimEvents
    local members = { { guid = "g1" }, { guid = "g2" }, { guid = "g3" }, { guid = "g4" } }
    local won, passed = 0, 0
    for seed = 1, 60 do
        local plan = E.RollPlan(nil, members, NS.SimRoster.Random(seed))
        assertEqual(#plan.rows, 5, "you and every member roll")
        assertNil(plan.rows[1].member, "you first")
        assertEqual(plan.close, E.ROLL_CLOSE)
        assertRollRows(plan)
        if plan.allPassed then
            passed = passed + 1
            assertNil(plan.winner)
            for _, r in ipairs(plan.rows) do assertEqual(r.state, 5) end
        else
            won = won + 1
            local w = plan.rows[plan.winner]
            for _, r in ipairs(plan.rows) do
                if r ~= w and r.state ~= 5 then
                    assertTrue(r.state > w.state or (r.state == w.state and r.roll < w.roll),
                        "Need beats Greed, then the higher number wins")
                end
            end
        end
    end
    assertTrue(won > 0 and passed > 0, ("sometimes everyone passes (%d won, %d passed)"):format(won, passed))
    assertEqual(#E.RollPlan(2, members, NS.SimRoster.Random(3)).rows, 3, "n members take part, and you")
end)

-- Every PendingChanged's cause, in order.
local function pendingCauses(NS)
    local seen = {}
    NS.Bus:NewTarget():RegisterMessage(NS.MSG.PENDING_CHANGED, function(_, _, cause) seen[#seen + 1] = cause end)
    return seen
end

local function count(list, want)
    local n = 0
    for _, v in ipairs(list) do if v == want then n = n + 1 end end
    return n
end

test("sim: /dw sim roll opens a pending roll, updates it and resolves it into a drop with rec.roll", function()
    local NS, m, members = sim()
    local E, P = NS.SimEvents, NS.Pending
    local causes = pendingCauses(NS)
    local before = #drops(NS)
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    assertEqual(printed(m, "Simulated roll opened: "), 1)
    local items = P.All()
    assertEqual(#items, 1, "one open roll")
    local item = items[1]
    assertEqual(item.state, "open"); assertEqual(count(causes, "open"), 1)
    assertEqual(#item.roll.rolls, #members + 1, "you and every member")
    for _, r in ipairs(item.roll.rolls) do assertEqual(r.state, 4, "waiting at the open") end
    assertTrue(item.rollID ~= nil, "your own popup claimed the item")
    assertEqual(#drops(NS), before, "nothing in the feed while it rolls")
    -- The choices land over the next seconds, each one update.
    m.advance(E.ROLL_CLOSE - 0.25)
    assertTrue(count(causes, "rolls") >= 2, "the table changed as they chose")
    assertEqual(P.All()[1].state, "open")
    -- The close: the numbers, the winner, the drop.
    m.advance(1)
    assertEqual(#P.All(), 0, "the roll resolved")
    assertEqual(count(causes, "closed"), 1)
    assertEqual(#drops(NS), before + 1, "exactly one drop (the winner's loot line merged into it)")
    local rec = lastDrop(NS)
    assertTrue(rec.sim, "a simulated drop")
    assertEqual(type(rec.roll), "table"); assertTrue(rec.roll.winner ~= nil, "won (this seed's plan has a winner)")
    local winner = rec.roll.winner
    if winner.isSelf then
        assertTrue(rec.isMine)
    else
        assertEqual(rec.looter.guid, winner.guid, "the winner is the looter")
    end
    assertEqual(E.Status().rolls.won, 1)
    -- An open roll leaves with the stop, and its popup with it.
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    assertEqual(#P.All(), 1)
    NS.Sim:Stop()
    m.advance(0)
    assertEqual(#P.All(), 0, "the stop took the open roll away")
    assertEqual(next(NS.State.pending and NS.State.pending.mine or {}), nil, "and your simulated popup")
    assertEqual(#NS.Compat.ActiveLootRolls(), 0)
end)

-- The roll side card (rolls UX design §3.3, RX-07): a simulation invents no Blizzard popup, so each
-- simulated roll gets an owned stand-in with its side card; running it twice stacks two, to show
-- the placement.
test("sim: /dw sim roll twice stacks two stand-in popups, each with its side card", function()
    local NS, m = sim({ mock = function(mock) mock.__decorateUIParent = true end })
    local RP = NS.RollPopup
    NS.addon:OnSlashCommand("sim roll")
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    local s1, s2 = RP.StandIn(1), RP.StandIn(2)
    assertTrue(s1 ~= nil and s1:IsShown(), "the first roll's stand-in")
    assertTrue(s2 ~= nil and s2:IsShown() and s2 ~= s1, "the second roll's, a second frame")
    local _, _, _, _, y1 = s1:GetPoint()
    local _, _, _, _, y2 = s2:GetPoint()
    assertTrue(y2 > y1, "stacked above the first")
    for n = 1, 2 do
        local card = RP.Overlay(RP.StandInKey(n))
        assertTrue(card:IsShown(), "stand-in " .. n .. "'s side card")
        local _, rel = card:GetPoint()
        assertTrue(rel == RP.StandIn(n))
    end
    NS.Sim:Stop()
    m.advance(0)
    assertFalse(s1:IsShown()); assertFalse(s2:IsShown())
end)

-- Master loot (Forever port design §8, plan DW-FP19): a both-clients feature.
test("sim: /dw sim ml shows a pending item, Ask sends a [sim] whisper, assignment resolves it", function()
    -- Two 500 rings worn, so whichever ring the pool offers (WoW Forever's is your own gear) is worth asking for.
    local NS, m = sim({ before = function(_, mock)
        mock.addItem(link(102, 500), ring(500))
        mock.inventory.player[11], mock.inventory.player[12] = link(102, 500), link(102, 500)
        mock.lootThreshold = 5   -- the client's own, which the simulated group answers over (RX-03)
    end })
    local E, P = NS.SimEvents, NS.Pending
    local before = #drops(NS)
    NS.addon:OnSlashCommand("sim ml")
    assertEqual(NS.Compat.LootThreshold(), NS.SimWorld.LOOT_THRESHOLD, "the simulated group's loot threshold")
    assertEqual(NS.SimWorld.LOOT_THRESHOLD, 2, "Uncommon, the client's default")
    m.advance(0)
    assertEqual(printed(m, "Simulated master loot: "), 1)
    local items = P.All()
    assertEqual(#items, 1, "one item awaiting the master looter")
    local item = items[1]
    assertEqual(item.kind, "ml"); assertEqual(item.state, "awaiting")
    local ml = NS.SimWorld.Member(item.ml.guid)
    assertTrue(ml ~= nil, "a simulated member is the master looter")
    assertEqual(item.ml.name, ml.name, "named whole, as the client names them")
    assertEqual(#drops(NS), before, "nothing in the feed while it waits")
    -- Ask: the guarded sender prints the whisper to the master looter's whole name.
    local v = item.me.verdict
    assertTrue(v == "upgrade" or v == "sidegrade", "the pool's ring is worth asking for over the worn 500s: " .. tostring(v))
    assertEqual(NS.PressAskML(item.id), "sent")
    assertEqual(printed(m, "[sim] WHISPER to " .. ml.fullName .. ": Hi "), 1, "the [sim] whisper")
    assertEqual(#m.chatSent, 0, "nothing reached the real chat")
    -- About 20 s later the master looter hands it out: the item resolves into one drop.
    m.advance(E.ML_ASSIGN - 1)
    assertEqual(#P.All(), 1, "still waiting")
    m.advance(1)
    assertEqual(#P.All(), 0, "assigned")
    assertEqual(#drops(NS), before + 1)
    local rec = lastDrop(NS)
    assertTrue(rec.sim); assertTrue(rec.askedML, "the drop carries the ask"); assertEqual(rec.pendingKey, item.id)
    -- A held item leaves with the stop.
    NS.addon:OnSlashCommand("sim ml")
    m.advance(0)
    assertEqual(#P.All(), 1, "a second one held")
    NS.Sim:Stop()
    m.advance(0)
    assertEqual(#P.All(), 0, "the stop took the held item away")
    assertEqual(NS.Compat.LootMethod(), nil, "the client's own loot method again (none in the mock)")
    assertEqual(NS.Compat.LootThreshold(), 5, "the client's own loot threshold again")
end)

test("sim ml: refused without a running simulation", function()
    local NS = T.newAddon()
    local loot, why = NS.SimEvents.MasterLoot()
    assertNil(loot); assertEqual(why, "notRunning")
end)

test("sim roll: refused without a running simulation", function()
    local NS = T.newAddon()
    local roll, why = NS.SimEvents.Roll()
    assertNil(roll); assertEqual(why, "notRunning")
end)

-- The Rolls panel's two layouts from the simulator (rolls panel design §3.6, plan RX-19): `/dw sim
-- raid` is a 40-player roll on several items, past the simulated group, which shows raid mode.
-- red under: no `raid` host verb (E.Raid)
test("sim: /dw sim raid opens several 40-player rolls, the group and the raiders named apart, all resolving", function()
    local NS, m, members = sim()
    local E, P = NS.SimEvents, NS.Pending
    NS.addon:OnSlashCommand("sim raid")
    m.advance(0)
    assertEqual(printed(m, ("Simulated raid roll opened: %d items, %d players."):format(E.RAID_ITEMS, E.RAID_PLAYERS)), 1)
    local items = P.All()
    assertEqual(#items, E.RAID_ITEMS, "one pending roll per item")
    assertTrue(E.RAID_ITEMS > 1 and E.RAID_PLAYERS == 40)
    local group = {}
    for _, mem in ipairs(members) do group[mem.guid] = true end
    for _, item in ipairs(items) do
        local rolls, names, inGroup = item.roll.rolls, {}, 0
        assertEqual(#rolls, E.RAID_PLAYERS, "you, the group and the raiders")
        for _, r in ipairs(rolls) do
            assertNil(names[r.name], "every name apart: " .. tostring(r.name)); names[r.name] = true
            if group[r.guid] then inGroup = inGroup + 1 end
            if not r.isSelf then assertTrue(NS.SimHost.IsSimGUID(r.guid), "a simulated GUID") end
        end
        assertEqual(inGroup, #members, "the group rolls too")
    end
    assertEqual(E.Status().rolls.started, E.RAID_ITEMS)
    -- The closes come one after another; by the last every roll is over.
    m.advance(E.ROLL_CLOSE + (E.RAID_ITEMS - 1) * E.RAID_STAGGER + 1)
    for _, item in ipairs(P.All()) do assertTrue(item.state ~= "open", "every roll over") end
    local st = E.Status().rolls
    assertEqual(st.won + st.allPassed, E.RAID_ITEMS)
    local raider = items[1].roll.rolls[#items[1].roll.rolls]
    NS.Sim:Stop()
    m.advance(0)
    assertFalse(NS.SimHost.IsSimGUID(raider.guid), "the stop forgets the raiders")
end)

test("sim raid: refused without a running simulation", function()
    local NS = T.newAddon()
    local rolls, why = NS.SimEvents.Raid()
    assertNil(rolls); assertEqual(why, "notRunning")
end)

-- red under: the panel's raid mode read from the group's size alone (a simulated party of five)
test("sim: /dw sim raid shows the Rolls panel's raid mode; /dw sim roll in a party its dungeon layout", function()
    local NS, m = sim()
    NS.ShowWindow()
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    local d = NS.RollsPanel.Drawn()
    assertTrue(NS.RollsPanel.IsShown(), "the roll shows the panel")
    assertFalse(d.raid, "a party's roll: the dungeon layout")
    assertEqual(d.panel.title:GetText(), "Rolls")
    m.advance(NS.SimEvents.ROLL_CLOSE + NS.Setting("rolls.panel.linger") + 1)
    assertFalse(NS.RollsPanel.HasBlocks(), "the roll left after its linger")
    NS.addon:OnSlashCommand("sim raid")
    m.advance(0)
    d = NS.RollsPanel.Drawn()
    assertTrue(d.raid, "40 rollers: raid mode")
    assertEqual(d.panel.title:GetText(), "Rolls", "no count in the title (RX-21)")
    local open = 0
    for _, h in ipairs(d.headers) do if h.open then open = open + 1 end end
    assertEqual(open, #d.blocks, "every block open (RX-21: the one-open rule is gone)")
    assertTrue(d.panel.simStrip:IsShown(), "the sim strip under the title bar (RX-21)")
    NS.Sim:Stop()
    m.advance(0)
end)

-- red under: no countdown bar on a simulated roll (the owner's smoke of ROLLS-22, 2026-11-24)
test("sim: /dw sim roll's open roll shows its countdown bar under the item header", function()
    local NS, m = sim()
    NS.ShowWindow()
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    local h = NS.RollsPanel.Drawn().headers[1]
    assertTrue(h ~= nil and h.open, "an open header")
    assertTrue(h.frac ~= nil and h.frac > 0 and h.frac <= 1, "a fraction of the roll left: " .. tostring(h.frac))
    assertTrue(h.bar:IsShown(), "the countdown bar")
    local f0 = h.frac
    m.advance(2)
    h = NS.RollsPanel.Drawn().headers[1]
    assertTrue(h.frac < f0, "it shrinks as the roll runs")
    NS.Sim:Stop()
    m.advance(0)
end)

-- red under: the simulation's rolls lingering in the panel after the stop with no strip (preview-mode:
-- every display of placeholder data says so; RX-21 review)
test("sim: the stop takes an open simulated roll out of the Rolls panel at once", function()
    local NS, m = sim()
    NS.ShowWindow()
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    assertTrue(NS.RollsPanel.IsShown(), "an open simulated roll")
    NS.Sim:Stop()
    m.advance(0)
    assertFalse(NS.RollsPanel.HasBlocks(), "an open roll leaves with the stop, no linger")
    assertFalse(NS.RollsPanel.IsShown())
end)

test("sim: the stop takes a finished simulated roll out of the Rolls panel, though none is open", function()
    local NS, m = sim()
    NS.ShowWindow()
    NS.addon:OnSlashCommand("sim roll")
    m.advance(NS.SimEvents.ROLL_CLOSE + 1)
    assertTrue(NS.RollsPanel.HasBlocks(), "a finished simulated roll lingers while the simulation runs")
    assertTrue(NS.RollsPanel.Drawn().panel.simStrip:IsShown(), "marked by the sim strip")
    NS.Sim:Stop()
    m.advance(0)
    assertFalse(NS.RollsPanel.HasBlocks(), "and leaves with the stop")
    assertFalse(NS.RollsPanel.IsShown())
end)

-- ── the fade (TS2-3 of docs/test-sim/2026-12-16; LibKa0s#98, FF-2) ───────────────────────────

-- A simulated roll's stand-in popup and its side card show and hide through the fader, as test
-- mode's do (tests/test_roll_popup.lua), and carry the cyan sim strip, never the test strip.
test("sim: a simulated roll's stand-in and side card fade in with the SIM strip, and fade out on its cancel and at the stop", function()
    -- red under: the stand-in's bare Show in modules/RollPopup.lua's refresh (at full alpha at once)
    local NS, m = sim({ mock = function(mock) mock.__decorateUIParent = true end })
    local RP = NS.RollPopup
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    local s, card = RP.StandIn(1), RP.Overlay(RP.StandInKey(1))
    assertTrue(s ~= nil and s:IsShown(), "the stand-in is up")
    assertEqual(s:GetAlpha(), 0, "the stand-in fades in")
    assertTrue(card:IsShown(), "its side card")
    assertEqual(card:GetAlpha(), 0, "the card fades in")
    assertTrue(s.simStrip ~= nil and s.simStrip:IsShown(), "the stand-in's SIM strip")
    assertFalse(s.testStrip ~= nil and s.testStrip:IsShown(), "never the test strip")
    assertTrue(card.simStrip ~= nil and card.simStrip:IsShown(), "the card's SIM strip")
    W.FadeStep(0.3)
    assertEqual(s:GetAlpha(), 1); assertEqual(card:GetAlpha(), 1)
    -- The roll's cancel fades both out.
    local rolls = NS.Compat.ActiveLootRolls()
    assertEqual(#rolls, 1)
    m.__fire("CANCEL_LOOT_ROLL", rolls[1])
    assertTrue(s:IsShown(), "the stand-in fades out after the cancel")
    assertEqual(W.FadeIsFading(s), "out")
    W.FadeStep(0.3)
    assertFalse(s:IsShown()); assertFalse(card:IsShown())
    assertEqual(s:GetAlpha(), 1, "the resting alpha is back")
    -- A second roll, then the stop: what remains fades out, and nothing is left shown.
    NS.addon:OnSlashCommand("sim roll")
    m.advance(0)
    W.FadeFinish()
    s = RP.StandIn(1)
    assertTrue(s:IsShown()); assertEqual(s:GetAlpha(), 1)
    NS.Sim:Stop("stop")
    m.advance(0)
    assertEqual(W.FadeIsFading(s), "out", "the stop fades the stand-in out")
    W.FadeStep(0.3)
    for n = 1, RP.STAND_INS do
        local each = RP.StandIn(n)
        assertFalse(each ~= nil and each:IsShown(), "stand-in " .. n .. " gone")
        assertFalse(RP.Overlay(RP.StandInKey(n)) ~= nil and RP.Overlay(RP.StandInKey(n)):IsShown(), "card " .. n .. " gone")
    end
    W.FadeMode(nil)
end)
