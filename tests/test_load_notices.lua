-- tests/test_load_notices.lua — the load-time indexing notice (LN-AD-DropWatcher, the owner's request
-- of 2026-12-23): Drop Watcher hosts LibKa0s-Stepper-1.0's announcer at OnEnable (no shared library
-- job: it runs no ForeverDB load and no recipe index), its `enabled()` is the "Announce load-time
-- indexing in chat" setting and not stood down, not perf-held and not in test mode, and the reload's
-- feed restore stepper announces itself as the "drop feed" job, one end line in chat (LibKa0s v1.140.1
-- prints no start line).

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local HOST, JOB = "DropWatcher", "feedRestore"
local BRAKK = "Player-1-0000000A"
local T0 = 1800000000

local function link(id) return ("|cnIQ4:|Hitem:%d::::::::90:::::|h[Item %d]|h|r"):format(id, id) end
local function ring(ilvl)
    return { name = "Item", quality = 4, ilvl = ilvl, equipLoc = "INVTYPE_FINGER", classID = 4,
        subClassID = 0, bindType = 1, stats = {} }
end

local function announceState(m)
    local S = m.LibStub("LibKa0s-Stepper-1.0", true)
    return S, S and S.__announce
end

-- An enabled instance in a Heroic dungeon with Brakk in the party (tests/test_feed_restore.lua's
-- world): `char` carries a session over a reload, as SavedVariables would.
local function world(char, epoch)
    local NS, _, m = T.enableAddon({ mock = function(m)
        m.__context.inInstance, m.__context.instanceType = true, "party"
        m.instance = { name = "The Rookery", difficultyID = 2, instanceID = 1234 }
    end })
    m.__epoch = epoch or T0
    m.time = function() return m.__epoch end
    NS.addon.db.char = char or {}
    m.addItem(link(100), ring(600))
    m.addItem(link(101), ring(600))
    m.inventory.player[11], m.inventory.player[12] = link(100), link(101)
    m.setGroup({ { guid = BRAKK, name = "Brakk", class = "WARRIOR", classFile = "WARRIOR" } })
    NS.Roster.Refresh("test")
    for id = 300, 310 do m.addItem(link(id), ring(620)) end
    return NS, m
end

-- Ten of Brakk's drops this session, then a reload: the second load, before its event.
local function reloadWithDrops()
    local NS, m = world()
    m.__fire("PLAYER_ENTERING_WORLD", true, false)
    for id = 300, 309 do
        m.__fire("CHAT_MSG_LOOT", "Brakk receives loot: " .. link(id) .. ".", "", "", "", "", "", 0, 0, "", 0, 1, nil)
    end
    local NS2, m2 = world(NS.addon.db.char, T0 + 60)
    NS2.addon.db.global.history = NS.addon.db.global.history
    local t = 0
    m2.debugprofilestop = function() t = t + 2; return t end   -- each drop restored costs 2 ms of clock
    return NS2, m2
end

local function indexingLines(m)
    local out = {}
    for _, line in ipairs(m.prints or {}) do
        if tostring(line):find("Indexing", 1, true) then out[#out + 1] = tostring(line) end
    end
    return out
end

test("load notices: OnEnable hosts Drop Watcher on the announcer, with no shared job and its own label", function()
    local NS, _, m = T.enableAddon()
    local S, A = announceState(m)
    assertTrue(type(S.Announce) == "table", "the vendored Stepper carries the announcer")
    -- red under: no Announce:Host call at OnEnable
    local h = A and A.hosts[HOST]
    assertTrue(h ~= nil, "registered under the addon's folder name")
    assertTrue(S.Announce:Active(), "the announcer is active once a host registers")
    assertEqual(next(h.shared), nil, "no shared list: Drop Watcher runs no ForeverDB load and no recipe index")
    assertEqual(type(h.print), "function")
    assertTrue(rawequal(h.L, NS.L), "the addon's locale table")
    assertEqual(h.label(JOB), "drop feed", "the feed restore's job name")
    m.prints = {}
    h.print("hello")
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find(NS.PREFIX, 1, true) == 1, "the addon's chat prefix: " .. m.prints[1])
end)

test("load notices: enabled() is on by default, off with the setting off, stood down, perf-held or in test mode", function()
    local NS, _, m = T.enableAddon()
    local _, A = announceState(m)
    local enabled = A.hosts[HOST].enabled
    assertTrue(enabled() == true, "on by default")
    NS.addon.db.profile.announce.indexing = false
    assertFalse(enabled(), "the setting off")
    NS.addon.db.profile.announce.indexing = true
    NS.Lifecycle:Hold(NS.HOLD_DISABLED)
    assertFalse(enabled(), "stood down (disabled)")
    NS.Lifecycle:Release(NS.HOLD_DISABLED)
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    assertFalse(enabled(), "perf-held")
    NS.Lifecycle:Release(NS.HOLD_PERF)
    NS.State.testMode = true
    assertFalse(enabled(), "test mode")
    NS.State.testMode = false
    assertTrue(enabled() == true, "back on")
end)

test("load notices: the setting announce.indexing is on by default, a bool closing General › Master controls", function()
    local NS = T.enableAddon()
    assertTrue(NS.C.PROFILE.announce.indexing == true, "defaults/Profile.lua")
    assertTrue(NS.addon.db.profile.announce.indexing == true, "a new profile reads on")
    local row = NS.SchemaRuntime.FindRow("announce.indexing")
    assertTrue(row ~= nil, "a schema row")
    assertEqual(row.type, "bool")
    assertTrue(row.default == true)
    assertEqual(row.page, "general")
    -- red under: the row left on a Chat tab of its own (the settings review of 2026-12-30, D-1)
    assertEqual(row.group, "Master controls")
    local last
    for _, r in ipairs(NS.addon.Settings.RowsForPage("general")) do
        if r.group == "Master controls" then last = r.path end
    end
    assertEqual(last, "announce.indexing", "after the canonical rows, through the composer's extra slot")
    assertTrue(row.startsLine == true, "on a line of its own")
    assertTrue(row.validate(false) == true and row.validate(1) == false, "a bool alone")
    assertEqual(row.label, "Announce load-time indexing in chat")
    assertTrue(row.tooltip:find("announced once", 1, true) ~= nil, "the tooltip says shared work is announced once")
end)

test("load notices: the feed restore's stepper descriptor carries announce = feedRestore and host = DropWatcher", function()
    local NS, m = reloadWithDrops()
    local S = m.LibStub("LibKa0s-Stepper-1.0", true)
    local seen
    local new = S.New
    S.New = function(lib, d)
        if d.name == "DropWatcher feed restore" then seen = d end
        return new(lib, d)
    end
    m.__fire("PLAYER_ENTERING_WORLD", false, true)
    S.New = new
    assertTrue(seen ~= nil, "the restore built its stepper")
    -- red under: the descriptor without the announce and host fields
    assertEqual(seen.announce, JOB)
    assertEqual(seen.host, HOST)
    assertTrue(NS.FeedRestore.Stepper() ~= nil)
end)

test("load notices: a reload restore prints one Indexing done line with its time, under the prefix, and no start line; the setting off prints none", function()
    local NS, m = reloadWithDrops()
    m.prints = {}
    m.__fire("PLAYER_ENTERING_WORLD", false, true)
    for _ = 1, 30 do m.__fireTimers() end
    assertEqual(#NS.LootFeed.Drops(), 10, "every drop back")
    local lines = indexingLines(m)
    -- red under: no host, or a descriptor without `announce`
    assertEqual(#lines, 1, table.concat(lines, " | "))
    assertTrue(lines[1]:find(NS.PREFIX, 1, true) == 1, lines[1])
    assertTrue(lines[1]:find("Indexing done: drop feed %d+%.%d%d s") ~= nil, lines[1])

    local NS2, m2 = reloadWithDrops()
    NS2.addon.db.profile.announce.indexing = false
    m2.prints = {}
    m2.__fire("PLAYER_ENTERING_WORLD", false, true)
    for _ = 1, 30 do m2.__fireTimers() end
    assertEqual(#NS2.LootFeed.Drops(), 10, "the restore still runs")
    assertEqual(#indexingLines(m2), 0, "the setting off: no line")
end)
