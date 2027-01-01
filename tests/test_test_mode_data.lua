-- tests/test_test_mode_data.lua — test mode's sample data (design spec §11.6, boards 03, 04 and 06;
-- modules/TestData.lua and NS.TestMode.Placeholders, pure): every verdict, trade, inspect and ask
-- state over real pool items that keep their slot, the sample characters (LibKa0s-Sim-1.0's, per
-- client), each group's size and place, the off-spec samples, the item kinds (issue #13): a mount,
-- pet, toy, recipe, cosmetic and tier token among the samples, a collectible group in the History
-- sample, the Insights tab's History stamps, and each member's class, spec and GUID. Test mode's
-- lifecycle and what the window draws of it are tests/test_test_mode.lua's.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertFalse,
    T.assertNil

local function hasAll(seen, want, what)
    for _, k in ipairs(want) do assertTrue(seen[k] == true, what .. ": " .. tostring(k)) end
end

local YOU = { name = "Tester", guid = "Player-1-00000001", classFile = "MAGE", isSelf = true,
    seenBy = "Tester-Testrealm" }

local SLOTS = { "INVTYPE_HEAD", "INVTYPE_NECK", "INVTYPE_SHOULDER", "INVTYPE_CLOAK", "INVTYPE_CHEST",
    "INVTYPE_WRIST", "INVTYPE_HAND", "INVTYPE_WAIST", "INVTYPE_LEGS", "INVTYPE_FEET", "INVTYPE_FINGER",
    "INVTYPE_TRINKET", "INVTYPE_WEAPON" }

local function poolLink(id, ilvl)
    return ("|cnIQ4:|Hitem:%d::::::::90:::::%d|h[Real %d]|h|r"):format(id, ilvl, id)
end

-- A pool of real-looking items: two drops per slot at 300, and worn items at 290 and 320.
local function fakePool(slots)
    local drops, gear, ids = {}, {}, {}
    for i, loc in ipairs(slots or SLOTS) do
        for copy = 1, 2 do
            local id = 8000 + i * 10 + copy
            local e = { link = poolLink(id, 300), itemID = id, equipLoc = loc, ilvl = 300 }
            drops[#drops + 1], gear[#gear + 1], ids[id] = e, e, true
        end
        for k, lvl in ipairs({ 290, 320 }) do
            local id = 9000 + i * 10 + k
            gear[#gear + 1], ids[id] = { link = poolLink(id, lvl), itemID = id, equipLoc = loc, ilvl = lvl }, true
        end
    end
    return drops, gear, ids
end

local function source(NS, slots)
    local drops, gear, ids = fakePool(slots)
    local function factsOf(e) return { ilvl = e.ilvl, equipLoc = e.equipLoc, quality = 4 } end
    return NS.TestData.Source(drops, gear, factsOf), ids, gear
end

local function placeholders()
    local NS = T.newAddon()
    local src, ids, gear = source(NS)
    return NS, NS.TestMode.Placeholders(1000, YOU, src), ids, gear
end

local function others(specs)
    local out = {}
    for _, s in ipairs(specs) do if not s.looter.isSelf then out[#out + 1] = s end end
    return out
end

local function yours(specs)
    local out = {}
    for _, s in ipairs(specs) do if s.looter.isSelf then out[#out + 1] = s end end
    return out
end

local function idOf(link) return tonumber(link:match("item:(%d+)")) end

-- ── the data (pure) ─────────────────────────────────────────────────────────────────────────

-- WoW Forever's nine classes (CLASS_SORT_ORDER there).
local FOREVER_CLASSES = { WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true,
    SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true }

-- One sample spec's Forever checks: its looter and roster draw on the nine classes, and no key run.
local function assertForeverSpec(s)
    assertTrue(FOREVER_CLASSES[s.looter.classFile], s.group.key .. ": " .. tostring(s.looter.classFile))
    assertTrue(s.group.kind ~= "run", "no key run on Forever")
    for _, e in ipairs(s.group.roster) do
        assertTrue(e.me or FOREVER_CLASSES[e.class], s.group.key .. ": " .. tostring(e.class))
    end
end

test("test mode: Forever samples use only the nine classes", function()
    local NS, specs = placeholders()
    local TD, CD, C = NS.TestData, NS.ClassData, NS.Constants
    local forever = NS.Compat.ClientKey() == "forever"
    local classes = {}
    for key, m in pairs(TD.MEMBERS) do
        classes[m.classFile] = true
        local row = CD.SPECS[m.specID]
        assertTrue(row ~= nil and row.class == m.classFile, key .. ": a spec of this client's list")
        if forever then assertTrue(FOREVER_CLASSES[m.classFile], key .. " is " .. m.classFile) end
    end
    if forever then
        for class in pairs(FOREVER_CLASSES) do assertTrue(classes[class], class .. " is among the samples") end
        assertTrue(FOREVER_CLASSES[TD.ALT.classFile], "the alt is " .. TD.ALT.classFile)
    else
        assertTrue(classes.EVOKER and classes.DEMONHUNTER and classes.MONK and classes.DEATHKNIGHT,
            "Retail's samples keep its thirteen classes")
    end
    assertTrue(#specs > 0)
    for _, s in ipairs(specs) do
        assertTrue(C.SITUATION[s.group.situation] ~= nil, s.group.key .. ": " .. s.group.situation)
        if forever then assertForeverSpec(s) end
    end
    for _, g in ipairs(TD.History(5000000, YOU, (source(NS))).groups) do
        assertTrue(C.SITUATION[g.situation] ~= nil, g.key .. ": " .. g.situation)
        for _, d in ipairs(g.drops) do
            if forever then assertTrue(FOREVER_CLASSES[d.class], g.key .. ": " .. tostring(d.class)) end
        end
    end
end)

-- ── the sample characters (preview-mode "Sample characters", LibKa0s#87, AD-87-DW) ────────────────

-- A name the convention allows: one capitalized word of 2 to 12 letters starting Sample or Mock.
local function conventional(word)
    return type(word) == "string" and #word >= 2 and #word <= 12 and word:match("^%u%l+$") ~= nil
        and (word:find("^Sample") ~= nil or word:find("^Mock") ~= nil)
end

-- A member's name in the client's identity shape: Retail one word (your realm, so no realm); WoW
-- Forever "First Surname", each word conventional.
local function assertSampleName(name, what)
    if T.forever then
        local first, surname = tostring(name):match("^(%S+) (%S+)$")
        assertTrue(conventional(first) and conventional(surname), what .. ": First Surname, got " .. tostring(name))
    else
        assertTrue(conventional(name), what .. ": one Sample or Mock word, got " .. tostring(name))
    end
end

-- The shared rows as a member reads them: the client's name shape and spec form.
local function sharedMember(row)
    if T.forever then return row.fullName, row.classFile .. ":" .. row.tree end
    return row.name, row.specID
end

test("test mode data: the five protagonists are LibKa0s-Sim-1.0's sample characters, per client", function()
    local NS, _, m = T.newAddon()
    local TD = NS.TestData
    local rows = m.LibStub("LibKa0s-Sim-1.0").Sample(T.forever and "forever" or "retail")
    assertEqual(#TD.SAMPLE_KEYS, 5)
    for i, key in ipairs(TD.SAMPLE_KEYS) do
        local who, name, specID = TD.MEMBERS[key], sharedMember(rows[i])
        -- red under: the addon's own invented protagonists (Seta, Kaelith, Ashveil, ...)
        assertEqual(who.name, name, key)
        assertEqual(who.classFile, rows[i].classFile, key)
        assertEqual(who.specID, specID, key)
    end
end)

test("test mode data: every sample name follows the convention, the alt's too", function()
    local NS = T.newAddon()
    local TD = NS.TestData
    local seen = {}
    for key, m in pairs(TD.MEMBERS) do
        assertSampleName(m.name, key)
        assertFalse(seen[m.name], "named apart: " .. m.name); seen[m.name] = true
        assertTrue(m.name:find("-", 1, true) == nil, key .. ": never a Name-Realm pair")
    end
    -- The alt is one of your own characters, keyed Name-Realm on your realm as you are, on both clients.
    assertTrue(conventional(TD.ALT.name), "the alt: " .. tostring(TD.ALT.name))
end)

-- red under: TestData's own nineteen names and its Samplealt (LibKa0s#104, FB2-DW-01)
test("test mode data: the others and the alt are the library's seeded crowd, the same on every load", function()
    local NS, _, m = T.newAddon()
    local TD = NS.TestData
    local Sim = m.LibStub("LibKa0s-Sim-1.0")
    local client = T.forever and "forever" or "retail"
    local crowd = {}
    for _, row in ipairs(Sim.SampleCrowd(client, Sim.CROWD_MAX, TD.CROWD_SEED)) do
        crowd[T.forever and row.fullName or row.name] = row
    end
    local protagonist = {}
    for _, key in ipairs(TD.SAMPLE_KEYS) do protagonist[key] = true end
    local n = 0
    for key, who in pairs(TD.MEMBERS) do
        if not protagonist[key] then
            local row = crowd[who.name]
            assertTrue(row ~= nil, key .. ": a crowd person, got " .. tostring(who.name))
            assertEqual(who.classFile, row.classFile, key .. ": the slot's class is the person's")
            assertEqual(who.guid, "Player-0-0000T0" .. key:sub(2), key .. ": keyed by its GUID's number")
            n = n + 1
        end
    end
    assertEqual(n, 19)
    local alt = nil
    for _, row in pairs(crowd) do if row.name == TD.ALT.name then alt = row end end
    assertTrue(alt ~= nil and alt.classFile == "WARLOCK", "the alt is the crowd's Warlock: " .. tostring(TD.ALT.name))
    -- Determinism: a second load names the same people.
    local again = T.newAddon().TestData
    for key, who in pairs(TD.MEMBERS) do assertEqual(again.MEMBERS[key].name, who.name, key) end
    assertEqual(again.ALT.name, TD.ALT.name)
end)

test("test mode data: without LibKa0s nobody is named: numbered placeholders, no Sample or Mock name", function()
    local NS = T.enableAddon{ skip = T.loadAddon.libFiles }
    local TD = NS.TestData
    for key, who in pairs(TD.MEMBERS) do
        assertEqual(who.name, "Member" .. key:sub(2), key)
        -- The class lists are LibKa0s-Verdict-1.0's, absent here: the member keeps its class token.
        assertTrue(type(who.classFile) == "string" and who.classFile:match("^%u+$") ~= nil, key .. ": still a class")
    end
    assertEqual(TD.ALT.name, "Member00")
end)

test("test mode: Forever samples name Forever places, whatever pool they draw on", function()
    local NS, specs = placeholders()
    local TD = NS.TestData
    local session, history = {}, {}
    for _, s in ipairs(specs) do session[s.group.key] = s.group end
    for _, g in ipairs(TD.History(5000000, YOU, (source(NS))).groups) do history[g.key] = g end
    if not T.forever then
        for _, g in pairs(session) do assertTrue(g.label ~= "Molten Core" and g.instance ~= "Zul'Gurub", g.key) end
        return
    end
    -- The fake pool names no place (as your own gear does): every group takes its content's own.
    local places = { ["Shadowfang Keep"] = "dungeon", ["Zul'Gurub"] = "raid", ["Molten Core"] = "raid" }
    for key, g in pairs(session) do
        assertEqual(places[g.instance], g.situation, key .. ": " .. tostring(g.instance))
        assertTrue(g.label ~= "Placeholder boss", key .. ": a real boss, " .. tostring(g.label))
    end
    assertEqual(session["test:session:1"].instance, "Shadowfang Keep")
    assertEqual(session["test:session:3"].label, "High Priestess Jeklik")
    assertEqual(session["test:session:3"].difficulty, "20 Player")
    local seen = {}
    for key, g in pairs(history) do
        seen[g.situation] = true
        if g.situation == "openWorldGroup" then
            assertTrue(g.instance == nil and g.difficulty == nil, key .. ": a world boss names no instance")
            assertTrue(g.label == "Azuregos" or g.label == "Lord Kazzak", key .. ": " .. tostring(g.label))
        else
            assertEqual(places[g.instance], g.situation, key .. ": " .. tostring(g.instance))
        end
    end
    hasAll(seen, { "dungeon", "raid", "openWorldGroup" }, "situation")
end)

-- The group size each content brings (feedback-17): a party, a raid of twenty, Raid Finder's 25.
-- WoW Forever's own contents (Forever port design §4.4): a dungeon, a 20- and a 40-player raid (the
-- samples name 25 for the 40) and a world boss.
local SIZE = { key = 5, heroicDungeon = 5, worldBoss = 5, raidHeroic = 20, raidMythic = 20, raidLFR = 25,
    dungeon = 5, raid20 = 20, raid = 25 }

test("test mode data: each sample group names who was in it, you first, as many as its content brings (fb17)", function()
    local NS, specs = placeholders()
    local sizes = {}
    for _, s in ipairs(specs) do
        local r = s.group.roster
        assertTrue(r ~= nil and r[1].me == true and r[1].name == "Tester", s.group.key .. ": you first")
        sizes[s.group.kind] = #r
        for _, e in ipairs(r) do
            if s.looter.name == e.name then sizes.looterIn = (sizes.looterIn or 0) + 1 end
        end
    end
    if not T.forever then assertEqual(sizes.run, 5, "the key run: a party of five") end
    assertEqual(sizes.encounter, 20, "a Heroic raid boss: twenty")
    assertEqual(sizes.looterIn, #specs, "every looter is in their group")
    local src = source(NS)
    local TD = NS.TestData
    for i, g in ipairs(TD.History(1000, YOU, src).groups) do
        assertTrue(g.roster ~= nil and g.roster[1].me == true, g.key .. ": the sample history keeps a roster")
        local plan = TD.HISTORY[tonumber(g.key:match("(%d+)$"))]
        assertEqual(#g.roster, SIZE[plan.content], g.key .. " (" .. plan.content .. ")")
        assertTrue(i > 0)
    end
end)

test("test mode data: the session drops what such groups see; History holds far more, every content (fb17)", function()
    local NS = T.newAddon()
    local TD = NS.TestData
    local per, sessionDrops = {}, 0
    for _, s in ipairs(TD.SESSION) do
        local n = #s.yours + #s.theirs
        sessionDrops = sessionDrops + n
        if s.content == "key" or s.content == "dungeon" then assertEqual(n, 2, "a key run's chest, a dungeon boss: two items")
        elseif s.n == 6 then assertEqual(n, 11, "the boss with the item kinds: its gear and ten of them (TS-3, DW-26B)")
        else assertTrue(n >= 4 and n <= 5, "a raid boss of twenty: four or five, not " .. n) end
    end
    assertEqual(#TD.SESSION, 8); assertEqual(sessionDrops, 40)
    local total = 0
    for _, g in ipairs(TD.HISTORY) do
        per[g.content] = true
        total = total + g.drops
        local most = ({ key = 2, heroicDungeon = 2, worldBoss = 3, raidHeroic = 5, raidMythic = 5, raidLFR = 5,
            dungeon = 2, raid20 = 5, raid = 5 })[g.content]
        assertTrue(g.drops >= 1 and g.drops <= most, g.content .. ": " .. g.drops)
    end
    assertTrue(#TD.HISTORY >= 20 and total >= 60, #TD.HISTORY .. " groups, " .. total .. " drops")
    hasAll(per, T.forever and { "dungeon", "raid20", "raid", "worldBoss" }
        or { "key", "heroicDungeon", "raidHeroic", "raidMythic", "raidLFR", "worldBoss" }, "content")
    for _, g in ipairs(TD.HISTORY) do assertTrue(g.ago < 90 * 86400, "inside the default 90 days") end
end)

-- TS-1 of docs/test-sim/2026-12-30/: with the default at 90 days (DW-01) a long-kept History draws the
-- Insights strips by week (NS.InsightsStats.WEEK_AFTER), which four weeks of samples never did.
-- red under: no sample group older than WEEK_AFTER days, or old groups shown under a shorter window
test("test mode data: History reaches past the weekly strips' limit, and no further back than a shorter Keep history for", function()
    local NS = T.newAddon()
    local TD, IS, IF, now = NS.TestData, NS.InsightsStats, NS.InsightsFilters, 50000000
    local function groups(keep) return TD.History(now, YOU, (source(NS)), keep).groups end
    local function stats(keep)
        local rows = IF.Rows(groups(keep))
        return IS.Compute(rows, IF.Period(rows, keep, "all", now)), rows
    end
    local s, rows = stats(90)
    assertTrue(s.weekly, "by week over the default 90 days")
    local weeks = 0
    for _, b in ipairs(s.perDay) do if b.drops > 0 then weeks = weeks + 1 end end
    assertTrue(weeks >= 6, weeks .. " weeks with a drop")
    local f = { date = "30" }
    local recent = IF.Filter(rows, f, now)
    assertFalse(IS.Compute(recent, IF.Period(recent, 90, "30", now)).weekly, "by day once Last 30 days is picked")
    assertFalse((stats(30)).weekly, "a player who keeps 30 days sees days, live and in test mode")
    assertEqual(#groups(90), #TD.HISTORY); assertEqual(#groups(0), #TD.HISTORY, "Never delete")
    assertEqual(#groups(nil), #TD.HISTORY, "no window given")
    assertEqual(#groups(60), #TD.HISTORY - 1); assertEqual(#groups(30), #TD.HISTORY - 3)
    assertEqual(#groups(7), #TD.HISTORY - 3, "a week still has the last four, so shortening the window has groups to delete")
    -- The heatmap has a shape: several hours lit, a quiet one and a busy one (DW-169).
    local hours, low = {}, s.heat.max
    for day = 1, 7 do
        for h = 0, 23 do
            local n = s.heat.cells[day][h]
            if n > 0 then hours[h] = true; low = math.min(low, n) end
        end
    end
    local lit = 0
    for _ in pairs(hours) do lit = lit + 1 end
    assertTrue(lit >= 6, lit .. " hours lit"); assertTrue(low < s.heat.max, "a quiet hour and a busy one")
end)

-- A journal-shaped pool: two dungeons (Mythic Keystone 300, Heroic 280), a raid (Raid Finder 270,
-- Heroic 295, Mythic 305) and a world boss (285), four bosses each with an item for every slot.
local function journalPool()
    local drops, id = {}, 20000
    local function add(instance, difficulty, ilvl, worldBoss)
        for boss = 1, 4 do
            for _, loc in ipairs(SLOTS) do
                id = id + 1
                drops[#drops + 1] = { link = poolLink(id, ilvl), itemID = id, equipLoc = loc, ilvl = ilvl,
                    instance = instance, difficulty = difficulty, worldBoss = worldBoss,
                    encounterID = #instance * 10 + boss, encounter = instance .. " boss " .. boss }
            end
        end
    end
    add("Ashen Vault", 8, 300); add("Ashen Vault", 2, 280); add("Mire Hold", 8, 300); add("Mire Hold", 2, 280)
    add("The Spire", 17, 270); add("The Spire", 15, 295); add("The Spire", 16, 305); add("Wilds", 14, 285, true)
    return drops
end

-- One feed placeholder against the journal entry it came from (fb17): its group is that entry's
-- place, at this session's difficulty (raid bosses Heroic, the key a +10).
local function assertPlaceholderPlace(s, e)
    local g = s.group
    assertEqual(e.ilvl, g.kind == "run" and 300 or 295, "this session's raid bosses are Heroic, its key a +10: " .. g.key)
    if g.kind == "run" then
        assertEqual(g.label, e.instance, "a key run is its dungeon"); assertEqual(g.difficulty, "Mythic+ 10")
        return
    end
    -- An item kind's stand-in (feed-only, issue #13, TS-3) is any unused item once its boss has none
    -- left (this fixture's bosses drop thirteen each), drawn from the same content: same difficulty.
    if not (type(s.me) == "table" and s.me.collect) then
        assertEqual(g.label, e.encounter, "a boss's drop is that boss's"); assertEqual(g.instance, e.instance)
    end
    assertEqual(g.difficulty, "Heroic")
end

-- One history group's drops against their journal entries (fb17): each at the group's difficulty,
-- a boss group's loot that boss's own, and a world boss naming no instance or difficulty.
local HISTORY_LEVEL = { mythicPlus = 300, dungeon = 280, raid = 295, raidLFR = 270, openWorldGroup = 285 }
local function assertHistoryGroupPlace(g, byLink)
    for _, d in ipairs(g.drops) do
        local e = byLink[d.itemLink]
        if g.situation == "raid" then
            assertTrue(e.ilvl == (g.difficulty == "Mythic" and 305 or 295), g.key .. ": " .. g.difficulty)
        else
            assertEqual(e.ilvl, HISTORY_LEVEL[g.situation], g.key)
        end
        if g.kind == "encounter" then assertEqual(e.encounter, g.label, g.key .. ": the boss's own loot") end
    end
    if g.situation == "openWorldGroup" then
        assertTrue(g.instance == nil and g.difficulty == nil, "a world boss names no instance or difficulty")
    end
end

test("test mode data: each group is one real place, its loot that place's at the group's difficulty (fb17)", function()
    local NS = T.newAddon()
    local TD = NS.TestData
    local drops = journalPool()
    local byLink = {}
    for _, e in ipairs(drops) do byLink[e.link] = e end
    local function factsOf(e) return { ilvl = e.ilvl, equipLoc = e.equipLoc, quality = 4 } end
    for _, s in ipairs(TD.Placeholders(1000, YOU, TD.Source(drops, drops, factsOf))) do
        assertPlaceholderPlace(s, byLink[s.link])
    end
    local log = TD.History(5000000, YOU, TD.Source(drops, drops, factsOf))
    local seen = {}
    for _, g in ipairs(log.groups) do
        seen[g.situation] = true
        assertHistoryGroupPlace(g, byLink)
    end
    hasAll(seen, { "mythicPlus", "dungeon", "raid", "raidLFR", "openWorldGroup" }, "situation")
end, T.RETAIL_ONLY)

test("test mode data: the other members' drops cover every Me and Them verdict (board 03)", function()
    local _, specs = placeholders()
    local me, them = {}, {}
    for _, s in ipairs(others(specs)) do
        me[s.me.verdict] = true
        them[s.them and s.them.verdict or "none"] = true
    end
    hasAll(me, { "upgrade", "sidegrade", "downgrade", "cantUse", "doesntWant", "unknown" }, "Me")
    hasAll(them, { "upgrade", "sidegrade", "downgrade", "cantUse", "none" }, "Them")
end)

test("test mode data: every trade estimate, inspect state and ask state is there", function()
    local _, specs = placeholders()
    local trade, insp, ask = {}, {}, {}
    for _, s in ipairs(others(specs)) do
        trade[s.trade.state] = true
        if s.me.collect then
            assertTrue(s.testInspect == nil and s.inspect == nil, "a collectible asks for no inspect")
        else
            insp[s.testInspect.status] = true
            assertEqual(s.inspect.status, s.testInspect.status, "the drop's inspect matches its entry")
        end
        ask[s.testAsk and s.testAsk.state or "ready"] = true
    end
    hasAll(trade, { "yes", "likely", "unknown", "no" }, "trade")
    hasAll(insp, { "fresh", "cached", "pending", "outOfRange", "combatParked", "failed", "unavailable" }, "inspect")
    hasAll(ask, { "ready", "queued", "sent", "failed", "traded" }, "ask")
end)

test("test mode data: your own drops cover every countdown and every candidate status (board 04)", function()
    local NS, specs = placeholders()
    local MC = NS.MineCells
    local pills, kinds = {}, {}
    for _, s in ipairs(yours(specs)) do
        local drop = { at = 1000 - s.ago, trade = s.trade, candidates = s.candidates, facts = s.facts, me = s.me }
        local cd = MC.Countdown(drop, 1000)
        if s.trade.state == "no" then kinds.expired = true
        elseif s.trade.reasonKey == "boe" then kinds.boe = true
        elseif cd.exact and cd.left <= 600 then kinds.soon = true
        elseif cd.exact then kinds.exact = true
        else kinds.estimated = true end
        for _, c in ipairs(MC.Candidates(drop)) do pills[c.status] = true end
    end
    hasAll(kinds, { "exact", "soon", "estimated", "boe", "expired" }, "countdown")
    -- Off-spec is Retail's alone (Forever port design §4.4): no candidate of WoW Forever's is one.
    local statuses = { "upgrade", "sidegrade", "downgrade", "cantUse", "checking", "unavailable" }
    if T.forever then assertNil(pills.offSpecUpgrade, "no off-spec candidate") else statuses[#statuses + 1] = "offSpecUpgrade" end
    hasAll(pills, statuses, "status")
end)

-- ── off-spec (feedback-19 spec §4) ──────────────────────────────────────────────────────────

test("test mode data: off-spec samples show every off-spec verdict, an empty slot, a bag item and a worn one", function()
    local NS, specs = placeholders()
    local OS, M = NS.OffSpec, NS.Messaging
    local verdicts, kinds, armorRefusal = {}, {}, false
    for _, s in ipairs(others(specs)) do
        local off = OS.Of(s.me)
        if off then
            verdicts[off.verdict] = true
            assertEqual(off.specID, 65); assertEqual(off.mainSpecID, 66)
            assertEqual(s.me.reasons[1].key, "primaryStat", "the main spec's reason is spec-dependent")
            local base = off.baseline
            if not base then
                kinds.empty = true; assertEqual(off.ilvlDelta, nil, "an empty slot has no difference")
                -- red under: the sample's off-spec reasons were empty, not the kernel's emptySlot, so
                -- it failed the gain test and its whisper read +?
                assertEqual(off.reasons[1] and off.reasons[1].key, "emptySlot", "as the kernel says it")
                local ok, _, how = NS.Toast.Qualifies(s, 5)
                assertTrue(ok, "an empty-slot off-spec upgrade passes any least gain"); assertEqual(how, "offSpec")
                assertEqual(NS.Asks.TokenContext("ask", s).mygain, NS.L["an empty-slot upgrade"])
            elseif base.slot then kinds.worn = true else kinds.bag = true end
            if base then assertTrue(base.link ~= s.link, "a pool item, not the drop itself") end
            -- the gear its Me cell reads is the off-spec baseline's, never the main spec's
            local rec = { test = true, testGear = s.testGear, testOffGear = s.testOffGear }
            local gear = NS.TestMode.GearOf(rec, { [1] = "real" })
            assertTrue(gear == s.testOffGear and gear ~= nil, "TM.GearOf answers testOffGear")
            local first = gear[NS.WindowCells.EqSlots(s.facts.equipLoc)[1]]
            if base then assertEqual(first.link, base.link) else assertEqual(first, false) end
            local askable = off.verdict == "upgrade" or off.verdict == "sidegrade"
            assertEqual(M.AskTemplate(s), askable and "askOffSpec" or nil, off.verdict)
            -- the Ask cell shows the off-spec rule, not a trade refusal hiding it
            assertTrue(s.trade.state ~= "no", "a tradeable sample: " .. off.verdict)
            local ask = NS.WindowCells.Ask(s, nil, nil, false)
            if askable then assertEqual(ask.template, "askOffSpec", off.verdict)
            else assertEqual(T.tipPlain(ask.tip[2]), "• Why: not an upgrade for you", off.verdict) end
        elseif s.me.verdict == "cantUse" then
            assertTrue(s.me.offSpec == nil, "no off-spec rescue")
            if s.me.reasons[1].key == "armorType" then armorRefusal = true end
        end
    end
    hasAll(verdicts, { "upgrade", "sidegrade", "downgrade" }, "off-spec verdict")
    hasAll(kinds, { "empty", "worn", "bag" }, "off-spec baseline")
    assertTrue(armorRefusal, "a class-wide refusal stays Can't use")
end, T.RETAIL_ONLY)

test("test mode data: an Offer candidate's off-spec upgrade ranks below main-spec upgrades, above a downgrade", function()
    local NS, specs = placeholders()
    local MC = NS.MineCells
    local shown = 0
    for _, s in ipairs(yours(specs)) do
        local drop = { at = 1000 - s.ago, trade = s.trade, candidates = s.candidates, facts = s.facts, me = s.me }
        local list = MC.Candidates(drop)
        for i, c in ipairs(list) do
            if c.status == "offSpecUpgrade" then
                shown = shown + 1
                assertTrue(c.offerable, "offerable")
                local e = drop.candidates[c.guid]
                assertEqual(e.eval.reasons[1].key, "specList")
                for j, o in ipairs(list) do
                    if o.status == "upgrade" then assertTrue(j < i, "below a main-spec upgrade") end
                    if o.status == "downgrade" then assertTrue(j > i, "above a downgrade") end
                end
            end
        end
    end
    assertEqual(shown, 2, "the trinket's candidate and the off-spec showcase's")
end, T.RETAIL_ONLY)

-- Per client (Forever port design §4.4, clients-§4, §6): off-spec is Retail's alone, so on WoW
-- Forever no History sample carries an off-spec part (the History card's Spec row, the Me cell's
-- Cyan verdict); on Retail one you asked for and one you received do.
test("test mode data: History holds an off-spec entry you asked for and one you received", function()
    local NS = T.newAddon()
    local retail = NS.Compat.ClientKey() == "retail"
    local log = NS.TestData.History(5000000, YOU, (source(NS)))
    local outcomes, n = {}, 0
    for _, g in ipairs(log.groups) do
        for _, e in ipairs(g.drops) do
            local off = NS.OffSpec.Of(e.me)
            if off then n = n + 1 end
            if off and retail then
                outcomes[e.outcome] = true
                assertEqual(g.seenBy, YOU.seenBy, "only your own: the Warlock alt has no Holy spec")
                assertEqual(off.specID, 65); assertEqual(off.mainSpecID, 66)
                assertTrue(off.baseline == nil and off.reasons == nil, "a snapshot keeps no baseline or reasons")
            end
        end
    end
    if not retail then return assertEqual(n, 0, "no off-spec History sample on Forever") end
    hasAll(outcomes, { "asked", "received" }, "off-spec outcome")
end)

-- ── the item kinds (issue #13, categories design spec §8) ───────────────────────────────────

-- The samples of each item kind, by kind.
local function byKind(specs)
    local out = {}
    for _, s in ipairs(specs) do
        if s.facts.category then out[s.facts.category] = s end
    end
    return out
end

test("test mode data: the sixth boss drops every item kind, each with its collection verdict (issue #13)", function()
    -- red under: TestData with no item-kind rows, so test mode never showed a collectible
    local _, specs = placeholders()
    local k = byKind(specs)
    local mount, pet, toy, recipe, look, token = k.mount, k.pet, k.toy, k.recipe, k.cosmetic, k.tierToken
    assertEqual(mount.me.verdict, "newCollect"); assertFalse(mount.looter.isSelf, "someone else's mount")
    assertEqual(mount.trade.reasonKey, "collectible"); assertFalse(mount.facts.collect.known)
    assertEqual(pet.me.verdict, "collected"); assertEqual(pet.me.count, 1); assertEqual(pet.me.limit, 3)
    assertEqual(pet.me.reasons[2].key, "petPartial"); assertEqual(pet.me.reasons[2].detail, "1/3")
    assertEqual(toy.me.verdict, "collectUnknown"); assertNil(toy.facts.collect.known, "no answer")
    assertEqual(recipe.me.verdict, "cantUse"); assertEqual(recipe.me.reasons[1].key, "notYourProfession")
    assertTrue(recipe.looter.isSelf, "your own recipe"); assertFalse(recipe.facts.collect.hasProfession)
    assertEqual(next(recipe.candidates), nil, "a collectible has no candidates")
    assertEqual(look.me.verdict, "newCollect"); assertFalse(look.facts.transmogKnown, "a New look")
    assertTrue(look.facts.equipLoc ~= "", "a cosmetic keeps its slot")
    for _, s in ipairs({ mount, pet, toy, recipe, look }) do
        assertTrue(s.me.collect and s.me.equip == "collect", s.facts.category .. ": a collection verdict")
        assertEqual(s.me.category, s.facts.category)
        assertNil(s.testInspect, s.facts.category .. ": no inspect"); assertNil(s.them)
        assertEqual(next(s.testGear), nil, s.facts.category .. ": no worn gear beside it")
    end
    for _, s in ipairs({ mount, pet, toy, recipe }) do assertEqual(s.facts.equipLoc, "", s.facts.category .. ": no slot") end
    assertTrue(token.facts.isTierToken); assertEqual(token.facts.tokenSlot, "INVTYPE_HEAD")
    assertEqual(token.facts.equipLoc, "INVTYPE_HEAD", "judged as the piece it makes")
    assertEqual(token.me.verdict, "upgrade"); assertEqual(token.me.ilvlDelta, 7)
    assertNil(token.me.collect, "a token is judged as gear"); assertEqual(token.testInspect.status, "fresh")
    assertEqual(token.group.key, mount.group.key, "one boss drops them all")
end)

-- red under: no lockbox, container, reagent, quest item or catch-all row on the sixth boss
-- (modules/TestData.lua), so neither test mode nor a scenario drew those kinds (TS-3 of
-- docs/test-sim/2026-12-09/, DW-26B)
-- TS-2 of docs/test-sim/2026-12-30/: Retail files the Darkmoon cards as Trade Goods, so no drop there
-- ever reads Darkmoon card; its tradeable quest item reads Quest item (red under: one word on both).
test("test mode data: the sixth boss drops a lockbox, a container, a reagent, a tradeable quest item and a catch-all item, each feed-only with its kind word", function()
    local NS, specs = placeholders()
    local byVerdict, sixth = {}, nil
    for _, s in ipairs(specs) do
        if s.facts.category == "mount" then sixth = s.group.key end
        local v = type(s.me) == "table" and s.me.verdict
        if v == "lockbox" or v == "container" or v == "reagent" or v == "questItem" or v == "item" then byVerdict[v] = s end
    end
    for _, want in ipairs({ { "lockbox", "lockbox" }, { "container", "container" }, { "reagent", "reagent" },
            { "questItem", "questItem" }, { "item", "other" } }) do
        local v, category = want[1], want[2]
        local s = byVerdict[v]
        assertTrue(s ~= nil, "a " .. v .. " sample")
        assertEqual(s.group.key, sixth, v .. ": on the boss that drops the item kinds")
        assertFalse(s.looter.isSelf == true, v .. ": someone else's")
        -- The verdict NS.Collectibles.Verdict answers for such an item: its kind word, no gain.
        assertTrue(s.me.collect == true and s.me.equip == "collect", v .. ": feed-only")
        assertEqual(s.me.category, category, v .. ": its category")
        assertEqual(s.me.reasons[1].key, "notGear", v .. ": never judged against gear")
        assertTrue(NS.Collectibles.IsFeedOnly(s), v .. ": no Ask, no Offer")
        -- An item of no kind carries no category on its facts, as a live read leaves it.
        if v == "item" then assertNil(s.facts.category) else assertEqual(s.facts.category, category) end
        assertEqual(s.facts.equipLoc, "", v .. ": no slot")
        assertNil(s.testInspect, v .. ": no inspect"); assertNil(s.them)
        assertEqual(next(s.testGear), nil, v .. ": no worn gear beside it")
        assertEqual(s.trade.state, "unknown"); assertEqual(s.trade.reasonKey, "collectible")
        -- The cell's word is the kind (NS.CollectCells.Text), not a verdict.
        assertEqual(NS.CollectCells.Text(s.me), ({ lockbox = "Lockbox", container = "Container",
            reagent = "Reagent", questItem = T.forever and "Darkmoon card" or "Quest item", item = "Item" })[v])
        assertFalse(NS.Toast.Qualifies(s, 0), v .. ": never toasts")
    end
end)

test("test mode data: an item kind draws on the pool's items of that kind before any stand-in", function()
    local NS = T.newAddon()
    local drops, gear = fakePool()
    local reins = { link = poolLink(7001, 1), itemID = 7001, equipLoc = "", ilvl = 1 }
    local function factsOf(e) return { ilvl = e.ilvl, equipLoc = e.equipLoc, quality = 4, name = "f" .. e.itemID } end
    local src = NS.TestData.Source(drops, gear, factsOf, { mount = { reins } })
    local mount = byKind(NS.TestData.Placeholders(1000, YOU, src)).mount
    assertEqual(mount.link, reins.link, "the pool's own mount")
    assertEqual(mount.facts.name, "f7001", "its own facts, copied")
    assertEqual(mount.facts.category, "mount")
end)

test("test mode data: History holds a world boss's mount new to you and a pet of yours you have (issue #13)", function()
    local NS = T.newAddon()
    local src = source(NS)
    local entries = {}
    for _, g in ipairs(NS.TestData.History(5000000, YOU, src).groups) do
        for _, e in ipairs(g.drops) do
            if e.me and e.me.collect then entries[e.category] = { e = e, g = g } end
        end
    end
    local mount, pet = entries.mount, entries.pet
    assertEqual(mount.e.me.verdict, "newCollect"); assertNil(mount.e.isMine)
    assertEqual(pet.e.me.verdict, "collected"); assertTrue(pet.e.isMine)
    assertEqual(pet.e.me.count, 2); assertEqual(pet.e.me.limit, 3); assertEqual(pet.e.me.category, "pet")
    assertEqual(mount.g.key, pet.g.key, "one group")
    assertEqual(mount.g.situation, "openWorldGroup", "a world boss")
end)

-- ── the Insights tab's data (issue #12, Insights design spec §8 DW-N4.1) ────────────────────

-- Every History sample entry, with its group.
local function sampleEntries(NS)
    local out = {}
    for _, g in ipairs(NS.TestData.History(5000000, YOU, (source(NS))).groups) do
        for _, e in ipairs(g.drops) do out[#out + 1] = { e = e, g = g } end
    end
    return out
end

test("test mode data: History's sent and settled entries carry the stamps a live one does", function()
    -- red under: samples with no askedAt / offeredAt / settledAt / got, so Insights read them all as legacy
    local NS = T.newAddon()
    local H, TD = NS.History, NS.TestData
    local seen = {}
    for _, r in ipairs(sampleEntries(NS)) do
        local e = r.e
        if e.settledAt then
            seen[e.outcome] = true
            assertEqual(e.settledAt, e.at + TD.SETTLED_AFTER)
            if e.outcome == "received" then
                assertEqual(e.askedAt, e.at + TD.SENT_AFTER); assertTrue(H.WasAsked(e))
                assertTrue(e.got ~= nil and e.got.verdict == e.me.verdict, "the verdict frozen at the trade")
                assertEqual(e.got.at, e.settledAt)
            else
                assertEqual(e.offeredAt, e.at + TD.SENT_AFTER); assertTrue(H.WasOffered(e)); assertNil(e.got)
            end
        elseif e.outcome == "asked" then
            assertEqual(e.askedAt, e.at + TD.SENT_AFTER)
        elseif e.outcome == "offered" then
            assertEqual(e.offeredAt, e.at + TD.SENT_AFTER)
        end
        if e.beforeExpired == "asked" then seen.expiredAsk = true; assertEqual(e.askedAt, e.at + TD.SENT_AFTER) end
        if e.outcome == "seen" or e.outcome == "declined" then assertNil(e.askedAt); assertNil(e.offeredAt) end
    end
    hasAll(seen, { "received", "tradedAway", "expiredAsk" }, "stamped")
end)

test("test mode data: one received sample is legacy, and one member traded you twice", function()
    local NS = T.newAddon()
    local legacy, givers = {}, {}
    for _, r in ipairs(sampleEntries(NS)) do
        local e = r.e
        if e.outcome == "received" then
            givers[e.looter] = (givers[e.looter] or 0) + 1
            if e.settledAt == nil then legacy[#legacy + 1] = e end
        end
    end
    assertEqual(#legacy, 1)
    local e = legacy[1]
    assertNil(e.askedAt); assertNil(e.got)
    assertTrue(NS.History.WasAsked(e), "its ask inferred from the item received")
    local _, isLegacy = NS.InsightsStats.Gain(e)
    assertTrue(isLegacy, "its gain as last judged")
    local giver = NS.TestData.MEMBERS.m12.name   -- Kragmar until AD-87-DW, the crowd's since FB2-DW-01
    assertTrue((givers[giver] or 0) >= 2, giver .. " traded you twice")
end)

test("test mode data: History holds every item kind, and a boss kill with an upgrade for you", function()
    -- red under: History's world boss with only a mount and a pet (Drops by category: three rows)
    local NS = T.newAddon()
    local kinds, bossUpgrade = {}, false
    for _, r in ipairs(sampleEntries(NS)) do
        kinds[NS.InsightsFilters.CategoryOf(r.e)] = true
        if r.g.kind == "encounter" and NS.InsightsStats.UpgradeForMe(r.e) then bossUpgrade = true end
    end
    hasAll(kinds, { "equipment", "tierToken", "mount", "pet", "toy", "recipe", "cosmetic" }, "category")
    assertTrue(bossUpgrade, "Upgrades for me by boss has a row")
end)

-- TS-3 of docs/test-sim/2026-12-30/. red under: no History sample of the kinds that are neither gear nor
-- collected, one with no category (it reads as Equipment), or a snapshot that drops the word
test("test mode data: History holds the five kind words, as NS.History keeps them", function()
    local NS = T.newAddon()
    local byVerdict = {}
    for _, r in ipairs(sampleEntries(NS)) do
        if r.e.me.collect then byVerdict[r.e.me.verdict] = r.e end
    end
    local quest = T.forever and "Darkmoon card" or "Quest item"
    for v, want in pairs({ lockbox = { "lockbox", "Lockbox" }, container = { "container", "Container" },
            reagent = { "reagent", "Reagent" }, questItem = { "questItem", quest }, item = { "other", "Item" } }) do
        local e = byVerdict[v]
        assertTrue(e ~= nil, "a " .. v .. " entry")
        assertEqual(e.category, want[1]); assertEqual(NS.InsightsFilters.CategoryOf(e), want[1])
        assertEqual(NS.CollectCells.Text(e.me), want[2])
        assertEqual(e.equipLoc, "", v .. ": no slot"); assertEqual(e.outcome, "seen"); assertNil(e.them)
        assertNil(e.me.reasonKey)
    end
end)

test("test mode data: a key run and four bosses, every item a pool item that keeps its slot", function()
    local NS, specs, ids = placeholders()
    local groups, slots = {}, {}
    for _, s in ipairs(specs) do
        groups[s.group.kind] = true
        assertTrue(ids[idOf(s.link)] == true, "a pool item, never an invented one: " .. s.link)
        assertEqual(s.facts.ilvl, 300, "the item level is the real link's")
        slots[s.facts.equipLoc] = true
        assertTrue(s.situation ~= nil)
    end
    hasAll(groups, T.forever and { "encounter" } or { "encounter", "run" }, "group")
    hasAll(slots, { "INVTYPE_HEAD", "INVTYPE_FINGER", "INVTYPE_TRINKET", "INVTYPE_CLOAK", "INVTYPE_WEAPON" }, "slot")
    assertEqual(#specs, 40)
    -- Re-pinned at AD-87-DW: Seta is Samplemender, the library's sample priest.
    assertTrue(NS.TestData.MEMBERS.m01.name:find("^Samplemender") ~= nil, "the names are invented")
end)

test("test mode data: worn items are other pool items of the slot, nearest the level the change implies", function()
    local NS, specs, ids = placeholders()
    local C = NS.Constants
    local checked = 0
    for _, s in ipairs(specs) do
        for _, eval in ipairs({ s.me, s.them or false }) do
            local base = eval and eval.baseline
            if base then
                checked = checked + 1
                assertTrue(ids[idOf(base.link)] == true, "a pool item")
                assertTrue(base.link ~= s.link, "not the drop itself")
                local want = s.facts.ilvl - eval.ilvlDelta
                for _, lvl in ipairs({ 290, 300, 320 }) do
                    assertTrue(math.abs(base.ilvl - want) <= math.abs(lvl - want), "the nearest level")
                end
                -- The lower of two (a ring, a trinket, a one-hander) is the kernel's `either` (R5).
                local kind = C.SLOT_PLAN[s.facts.equipLoc].kind
                assertEqual(eval.either, (kind == "pair" or kind == "weapon1H") or nil, s.facts.equipLoc)
            end
        end
        if s.testInspect then
            for _, worn in pairs(s.testInspect.gear) do assertTrue(ids[idOf(worn.link)] == true) end
        end
    end
    assertTrue(checked >= 15, tostring(checked))
end)

test("test mode data: the trade reason's two levels are the drop's and the looter's worn item's", function()
    local _, specs = placeholders()
    local n = 0
    for _, s in ipairs(others(specs)) do
        if s.trade.reasonKey == "notUpgrade" and s.them and s.them.baseline then
            assertEqual(s.trade.args[1], s.facts.ilvl)
            assertEqual(s.trade.args[2], s.them.baseline.ilvl)
            n = n + 1
        end
    end
    assertTrue(n >= 2)
end)

test("test mode data: an empty pool gives no sample, and a pool short of a slot borrows a real item", function()
    local NS = T.newAddon()
    local TD = NS.TestData
    assertEqual(#TD.Placeholders(1000, YOU, TD.Source({}, {}, nil)), 0)
    assertEqual(#TD.History(1000, YOU, TD.Source({}, {}, nil)).groups, 0)
    local src, ids = source(NS, { "INVTYPE_FINGER" })
    local specs = TD.Placeholders(1000, YOU, src)
    assertEqual(#specs, 40, "every state still shows")
    for _, s in ipairs(specs) do assertTrue(ids[idOf(s.link)] == true) end
end)

-- Which sample each drop of the History takes and who looted it, pinned group by group as they were
-- before TD.History was split into helpers (CCN 18): the others' rows and yours each in their own
-- turn across the groups, a group's own list by its place, and the looters the group's members in turn.
test("test mode data: each History drop takes its sample row and its looter in turn", function()
    local NS = T.newAddon()
    local TD = NS.TestData
    local keyOf, byKey = {}, {}
    for key, m in pairs(TD.MEMBERS) do keyOf[m.name] = key end
    for _, g in ipairs(TD.History(5000000, YOU, (source(NS))).groups) do byKey[g.key] = g end
    local function told(i)
        local out = {}
        for _, e in ipairs(byKey["test:history:" .. i].drops) do
            out[#out + 1] = ("%s %s %s%s"):format(e.isMine and "you" or keyOf[e.looter] or "?", e.outcome,
                e.me.verdict, e.me.ilvlDelta or "")
        end
        return table.concat(out, ", ")
    end
    local want = {
        [1] = "m02 seen downgrade-6, you offered downgrade-8, m04 asked upgrade7, m05 seen sidegrade1, m06 seen cantUse",
        [2] = "m03 received upgrade12, m04 seen downgrade-15, m05 declined upgrade3, m06 seen downgrade-3",
        [3] = "m04 asked cantUse, m05 received cantUse, m06 seen upgrade5, you seen upgrade9, m08 asked upgrade8",
        [4] = "m05 seen sidegrade2, m06 expired upgrade4, m07 seen downgrade-5, m08 seen upgrade6",
        [5] = "you tradedAway downgrade-12, m02 seen downgrade-6",
        [6] = "m15 asked upgrade7, m13 seen sidegrade1",
        [7] = T.forever and "m03 seen cantUse, m04 received upgrade12, you expired downgrade-20, m06 seen downgrade-15"
            or "m08 seen cantUse, m09 received upgrade12, you expired downgrade-20, m11 seen downgrade-15",
        [8] = T.forever and "m04 declined upgrade3, m05 seen downgrade-3, m06 asked cantUse, m07 received cantUse"
            or "m09 declined upgrade3, m10 seen downgrade-3, m11 asked cantUse, m12 received cantUse",
        [9] = T.forever and "m05 seen upgrade5, m06 asked upgrade8, m07 seen sidegrade2, m08 expired upgrade4, m09 seen downgrade-5"
            or "m10 seen upgrade5, m11 asked upgrade8, m12 seen sidegrade2, m13 expired upgrade4, m14 seen downgrade-5",
        [10] = "m15 seen upgrade6",
        [11] = "m23 seen downgrade-6, you seen upgrade23",
        [12] = "m14 asked upgrade7",
        [13] = "you offered downgrade-8, m02 seen sidegrade1, m01 seen cantUse",
        [14] = "m15 received upgrade12, m13 seen downgrade-15",
        [15] = "you seen upgrade9, m12 declined upgrade3, m13 seen downgrade-3, m14 asked cantUse",
        [16] = "m12 received cantUse, m13 seen upgrade5, m14 asked upgrade8",
        [17] = "m13 seen sidegrade2, m14 expired upgrade4, m15 seen downgrade-5, m16 seen upgrade6, m17 seen downgrade-6",
        [18] = "m19 asked upgrade7, you tradedAway downgrade-12",
        [19] = "m23 seen sidegrade1, you expired downgrade-20",
        [20] = "m14 seen cantUse, m18 received upgrade12",
        [21] = "m05 seen downgrade-15, m02 declined upgrade3",
        [22] = "you seen upgrade23, m13 seen downgrade-3",
        [23] = "m23 seen newCollect, you seen collected, m06 seen collectUnknown",
        [24] = "m06 seen newCollect, you seen cantUse, m08 asked upgrade7",
        [25] = "m12 received upgrade6, m08 seen downgrade-4",
        [26] = "m12 received upgrade10",
        [27] = "m09 seen lockbox, m10 seen container, m11 seen reagent, m12 seen questItem, m13 seen item",
        [28] = "m14 asked cantUse, m18 received cantUse",
        [29] = "you offered downgrade-8, m02 seen upgrade5",
        [30] = "m12 asked upgrade8, you seen upgrade9, m14 seen sidegrade2, m15 expired upgrade4",
    }
    assertEqual(#want, #TD.HISTORY)
    for i = 1, #want do assertEqual(told(i), want[i], "group " .. i) end
end)

test("test mode data: the History sample has your groups, every outcome, and an alt's, oldest first", function()
    local NS = T.newAddon()
    local src, ids = source(NS)
    local log = NS.TestData.History(5000000, YOU, src)
    assertEqual(#log.groups, #NS.TestData.HISTORY)
    for i = 2, #log.groups do assertTrue(log.groups[i - 1].at < log.groups[i].at, "oldest first") end
    -- The Character dropdown (feedback-2 spec §4): one group is the alt's, on the sample "you"'s
    -- realm, never your real one (LibKa0s#138; red under: the alt keyed on your recorder key's realm).
    local sampleRealm = T.LibStub("LibKa0s-Sim-1.0").SampleYou().realm
    local alts, ALT_KEY = {}, NS.TestData.ALT.name .. "-" .. sampleRealm
    for _, g in ipairs(log.groups) do
        if g.seenBy == ALT_KEY then alts[#alts + 1] = g
        else
            for _, e in ipairs(g.drops) do assertEqual(e.seenBy, "Tester-Testrealm") end
        end
    end
    assertEqual(#alts, 1)
    local alt = alts[1]
    assertEqual(5000000 - alt.at, 10 * 86400, "ten days old")
    assertEqual(alt.drops[1].seenBy, ALT_KEY); assertEqual(alt.drops[1].seenByClass, "WARLOCK")
    assertEqual(alt.roster[1].name, NS.TestData.ALT.name, "the alt's roster names the alt first")
    assertEqual(alt.drops[2].looter, NS.TestData.ALT.name, "the alt's own drop")
    local outcomes, mine = {}, 0
    for _, g in ipairs(log.groups) do
        for _, e in ipairs(g.drops) do
            outcomes[e.outcome] = true
            assertTrue(ids[e.itemID] == true, "a pool item")
            assertTrue(e.test == true)
            if e.isMine then mine = mine + 1 end
        end
    end
    hasAll(outcomes, NS.History.OUTCOMES, "outcome")
    assertTrue(mine >= 3, "your own drops show offered, traded away and expired")
end)


-- DW#20 characterization: buildMembers' every member, pinned before it was split into named helpers
-- (behavior-neutral, CCN <= 15). Each slot's class, spec (Retail's specID, Forever's `CLASS:tree`)
-- and GUID, with LibKa0s and without it (the protagonists' fallback classes and specs).
local MEMBER_SLOTS = {
    -- key, Retail class, specID, Forever class, tree
    m22 = { "HUNTER", 253, "HUNTER", 1 }, m05 = { "PALADIN", 70, "PALADIN", 3 }, m09 = { "MAGE", 63, "MAGE", 2 },
    m01 = { "PRIEST", 257, "PRIEST", 2 }, m19 = { "WARRIOR", 73, "WARRIOR", 3 },
    m02 = { "DRUID", 105, "DRUID", 2 }, m03 = { "ROGUE", 260, "ROGUE", 2 }, m04 = { "WARRIOR", 71, "WARRIOR", 2 },
    m06 = { "MONK", 270, "HUNTER", 1 }, m07 = { "EVOKER", 1468, "MAGE", 2 }, m08 = { "MONK", 268, "WARRIOR", 3 },
    m10 = { "DEATHKNIGHT", 250, "WARLOCK", 1 }, m11 = { "PRIEST", 256, "PRIEST", 2 },
    m12 = { "SHAMAN", 263, "SHAMAN", 1 }, m13 = { "DEMONHUNTER", 577, "ROGUE", 1 },
    m14 = { "PALADIN", 65, "PALADIN", 1 }, m15 = { "HUNTER", 254, "HUNTER", 2 },
    m16 = { "WARLOCK", 265, "WARLOCK", 2 }, m17 = { "DRUID", 104, "DRUID", 3 },
    m18 = { "EVOKER", 1467, "SHAMAN", 3 }, m20 = { "SHAMAN", 264, "SHAMAN", 2 }, m21 = { "MAGE", 64, "MAGE", 1 },
    m23 = { "ROGUE", 261, "ROGUE", 3 }, m24 = { "DEATHKNIGHT", 251, "WARLOCK", 3 },
}

local function assertMemberSlots(TD, what, protagonistsToo)
    local protagonist = {}
    for _, key in ipairs(TD.SAMPLE_KEYS) do protagonist[key] = true end
    local n = 0
    for key, s in pairs(MEMBER_SLOTS) do
        local who = TD.MEMBERS[key]
        assertTrue(who ~= nil, what .. ": " .. key)
        assertEqual(who.guid, "Player-0-0000T0" .. key:sub(2), what .. ": " .. key .. "'s GUID")
        if protagonistsToo or not protagonist[key] then
            local class = T.forever and s[3] or s[1]
            assertEqual(who.classFile, class, what .. ": " .. key .. "'s class")
            assertEqual(who.specID, T.forever and (class .. ":" .. s[4]) or s[2], what .. ": " .. key .. "'s spec")
        end
        n = n + 1
    end
    local all = 0
    for _ in pairs(TD.MEMBERS) do all = all + 1 end
    assertEqual(all, n, what .. ": twenty-four members, no more")
end

test("test mode data: each member's class, spec and GUID (DW#20 characterization)", function()
    assertMemberSlots(T.newAddon().TestData, "with LibKa0s", false)
    assertMemberSlots(T.enableAddon{ skip = T.loadAddon.libFiles }.TestData, "without LibKa0s", true)
end)
