-- tests/test_run_isolated.lua — NS.RunIsolated (core/CoreSetup.lua; DW-2, DW-3): a list of handlers
-- run each under NS.Rethrowable, so one that raises costs only itself, every later one still runs,
-- and the first error is raised once the loop is done instead of vanishing into a debug line that is
-- off by default. Its users: the roster's change sinks, the feed's removal sinks (the loot parser's
-- sinks are test_loot_parser's), and the stand-down and stand-up's NS.STAND_DOWN / NS.STAND_UP
-- steps, where a raising first step must still leave every later teardown run.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

test("run isolated: every handler runs, each with the arguments, and the first error is raised after", function()
    local NS = T.newAddon()
    local seen = {}
    local list = {
        function(a, b) seen[#seen + 1] = "one:" .. a .. b end,
        function() error("first boom", 0) end,
        function(a) seen[#seen + 1] = "three:" .. a end,
        function() error("second boom", 0) end,
        function() seen[#seen + 1] = "five" end,
    }
    local ok, err = pcall(NS.RunIsolated, list, "Init", "test list", "x", "y")
    assertFalse(ok, "a raise is not swallowed")   -- red under: drop error(first, 0) in NS.RunIsolated
    assertTrue(tostring(err):find("first boom", 1, true) ~= nil, "the first error is the one raised")
    assertEqual(table.concat(seen, ","), "one:xy,three:x,five", "every later handler still ran")
    assertTrue(pcall(NS.RunIsolated, { function() end }, "Init", "quiet"), "no raise, no error")
    assertTrue(pcall(NS.RunIsolated, {}, "Init", "empty"))
end)

test("run isolated: a raising roster change sink is raised after the later sinks ran (DW-2)", function()
    local NS, _, m = T.enableAddon()
    local later = 0
    NS.Roster.AddChangeSink(function() error("a broken change sink", 0) end)
    NS.Roster.AddChangeSink(function() later = later + 1 end)
    m.setGroup({ { guid = "Player-1-00000001", name = "Brakk", class = "WARRIOR", classFile = "WARRIOR" } })
    local ok, err = pcall(NS.addon.OnRosterEvent, NS.addon, "GROUP_ROSTER_UPDATE")
    assertFalse(ok)
    assertTrue(tostring(err):find("a broken change sink", 1, true) ~= nil)
    assertEqual(later, 1, "the later sink ran first")
end)

test("run isolated: a raising removal sink is raised after the later sinks ran (DW-2)", function()
    local NS = T.enableAddon()
    local later = {}
    NS.LootFeed.AddRemovalSink(function() error("a broken removal sink", 0) end)
    NS.LootFeed.AddRemovalSink(function(name) later[#later + 1] = name end)
    local ok, err = pcall(NS.LootFeed.Clear, "live")
    assertFalse(ok)
    assertTrue(tostring(err):find("a broken removal sink", 1, true) ~= nil)
    assertEqual(table.concat(later, ","), "live", "the later sink ran first")
end)

test("stand-down: a raising first NS.STAND_DOWN step leaves every later step run and the addon down (DW-3)", function()
    local NS = T.enableAddon()
    NS.Roster.Refresh("test")
    assertTrue(NS.State.roster ~= nil, "the roster is read while up")
    local tail = false
    table.insert(NS.STAND_DOWN, 1, function() error("a broken teardown", 0) end)
    NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function() tail = true end
    local ok, err = pcall(NS.StandDown)
    assertFalse(ok, "the raise is not swallowed")
    assertTrue(tostring(err):find("a broken teardown", 1, true) ~= nil)
    -- red under: runAll back to a bare loop (the roster step and the tail never run)
    assertEqual(NS.State.roster, nil, "the roster's step still ran")
    assertTrue(tail, "the last step still ran")
    table.remove(NS.STAND_DOWN, 1)
    table.remove(NS.STAND_DOWN)
end)

test("stand-up: a raising first NS.STAND_UP step leaves every later step run (DW-3)", function()
    local NS = T.enableAddon()
    local tail = false
    table.insert(NS.STAND_UP, 1, function() error("a broken stand-up", 0) end)
    NS.STAND_UP[#NS.STAND_UP + 1] = function() tail = true end
    local ok, err = pcall(NS.StandUp)
    assertFalse(ok)
    assertTrue(tostring(err):find("a broken stand-up", 1, true) ~= nil)
    assertTrue(tail, "the last step still ran")
    table.remove(NS.STAND_UP, 1)
    table.remove(NS.STAND_UP)
end)
