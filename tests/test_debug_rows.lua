-- tests/test_debug_rows.lua — the debug lines of docs/debug-coverage/2026-12-30 and 2026-12-31 (debug-logging-§4,
-- §8, §9, §14): nothing written out while logging is off; why the window and the Rolls panel show,
-- hide or stay shut; how a roll ended and with how many changes; a press refused before the
-- messaging edge; the purge, the deleted profile and every other ending that left no line; the
-- quiet paths; and the report's `pending` section.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local BRAKK, LYRA = "Player-1-0000000A", "Player-2-0000000B"

local function link(id) return ("|cnIQ4:|Hitem:%d::::::::90:::::|h[Item %d]|h|r"):format(id, id) end

local function ring(ilvl)
    return { name = "Ring", quality = 4, ilvl = ilvl, equipLoc = "INVTYPE_FINGER", classID = 4, subClassID = 0,
        bindType = 1, stats = {} }
end

local function row(guid, name, realm, class)
    return { guid = guid, name = name, realm = realm, class = class, classFile = class }
end

-- An enabled instance in a dungeon with Brakk and Lyra, logging on unless `quiet`.
local function dungeon(quiet)
    local NS, _, m = T.enableAddon({ mock = function(m)
        m.__context.inInstance, m.__context.instanceType = true, "party"
        m.instance = { name = "The Rookery", difficultyID = 2 }
    end })
    m.addItem(link(100), ring(600)); m.addItem(link(101), ring(600))
    m.inventory.player[11], m.inventory.player[12] = link(100), link(101)
    for id = 300, 310 do m.addItem(link(id), ring(620)) end
    m.setGroup({ row(BRAKK, "Brakk", nil, "WARRIOR"), row(LYRA, "Lyra", "Mock 52", "PRIEST") })
    m.__fire("GROUP_ROSTER_UPDATE"); m.__fire("PLAYER_ENTERING_WORLD"); m.advance(1)
    NS.State.debug = not quiet
    NS.DebugLog:Clear()
    return NS, m
end

-- The console's lines holding `needle` (plain), and how many.
local function lines(NS, needle)
    local out = {}
    for _, l in ipairs(NS.DebugLog.buffer) do
        if l:find(needle, 1, true) then out[#out + 1] = l end
    end
    return #out, table.concat(NS.DebugLog.buffer, "\n")
end

local function once(NS, needle)
    local n, all = lines(NS, needle)
    assertEqual(n, 1, needle .. " in:\n" .. all)
end

local function never(NS, needle)
    local n, all = lines(NS, needle)
    assertEqual(n, 0, needle .. " in:\n" .. all)
end

local function loot(m, id)
    m.__fire("CHAT_MSG_LOOT", "Brakk receives loot: " .. link(id) .. ".", "", "", "", "", "", 0, 0, "", 0, 1, nil)
    m.advance(1)
end

local function openDrop(id)
    return { itemHyperlink = link(id), playerRollState = 4, isTied = false, allPassed = false, startTime = 100,
        duration = 60,
        currentLeader = { playerName = "Brakk", playerGUID = BRAKK, playerClass = "WARRIOR", roll = 87 },
        rollInfos = {
            { playerName = "Brakk", playerGUID = BRAKK, playerClass = "WARRIOR", isSelf = false, state = 0, roll = 87,
                isWinner = false },
            { playerName = "Lyra", playerGUID = LYRA, playerClass = "PRIEST", isSelf = false, state = 4, isWinner = false },
        } }
end

local function roll(m, key, d)
    m.lootHistory["2902:" .. key] = d
    m.__fire("LOOT_HISTORY_UPDATE_DROP", 2902, key)
end

local function changeRoll(m, key, id, times)
    for i = 1, times do
        local d = openDrop(id)
        d.rollInfos[2].roll = i
        roll(m, key, d)
    end
end

-- ── nothing is built while logging is off (DC-1) ────────────────────────────────────────────

local BUILDERS = { "tostring(", "SafeToString", "..", ":format", "concat", "VerdictOf", "Label(" }

local function buildsText(args)
    local code = args:gsub('\\"', ""):gsub('"[^"]*"', '""'):gsub("%.%.%.", "")
    for _, word in ipairs(BUILDERS) do
        if code:find(word, 1, true) then return true end
    end
    return false
end

-- Whether the function a call sits in tests the gate above it.
local function gatedAbove(before)
    local head = 1
    for _, opener in ipairs({ ".*()\n%s*local function ", ".*()\nfunction ", ".*()\n[%w_%.]+ = function" }) do
        head = math.max(head, before:match(opener) or 1)
    end
    return before:sub(head):find("DebugLog:IsEnabled()", 1, true) ~= nil
end

local function read(path)
    local f = assert(io.open(path)); local src = f:read("*a"):gsub("\r", ""); f:close()
    return src
end

-- The TOC's own Lua files.
local function ownFiles()
    local paths = {}
    for name in read("DropWatcher.toc"):gmatch("\n([%w_]+\\[%w_\\]+%.lua)") do
        local path = name:gsub("\\", "/")
        if path:find("^core/") or path:find("^modules/") or path:find("^settings/") then paths[#paths + 1] = path end
    end
    return paths
end

-- Every debug call's arguments in the addon's own files, checked for text built before the gate. A
-- call below an `IsEnabled()` test in the same function may build.
test("debug: no call writes its values out before the gate", function()
    local paths, bad, calls = ownFiles(), {}, 0
    assertTrue(#paths > 100, "the TOC's files are read")
    for _, path in ipairs(paths) do
        local src = read(path)
        for at, args in src:gmatch("()NS%.Debug%a*(%b())") do
            calls = calls + 1
            if buildsText(args) and not gatedAbove(src:sub(1, at - 1)) then
                bad[#bad + 1] = path .. ": " .. args:gsub("%s+", " "):sub(1, 100)
            end
        end
    end
    assertTrue(calls > 90, "the calls are seen: " .. calls)
    -- red under: a tostring(...) put back around any debug argument
    assertEqual(table.concat(bad, "\n"), "")
end)

test("debug: with logging off a drop added writes out neither verdict nor estimate", function()
    local NS, m = dungeon(true)
    local FJ, n = NS.FeedJudge, 0
    for _, name in ipairs({ "IlvlOf", "VerdictOf", "TradeOf" }) do
        local real = FJ[name]
        FJ[name] = function(...) n = n + 1; return real(...) end
    end
    loot(m, 300)
    assertEqual(#NS.LootFeed.Drops(), 1)
    assertEqual(n, 0, "nothing written out")   -- red under: logAdded without its gate
    assertEqual(#NS.DebugLog.buffer, 0)
    NS.State.debug = true
    loot(m, 301)
    assertEqual(n, 4, "the level, both verdicts and the estimate, once each")
end)

-- ── the window and the Rolls panel (DC-2, DC-3) ─────────────────────────────────────────────

test("debug: the window says when it is shown and why it is hidden, once per change", function()
    local NS, m = dungeon()
    NS.ShowWindow()
    once(NS, "window shown")
    for _ = 1, 100 do NS.Window.UpdateVisibility(); NS.Window.Refresh() end
    once(NS, "window shown")   -- red under: a line per decision
    NS.HideWindow()
    once(NS, "window hidden: closed")
    NS.ShowWindow()
    NS.DebugLog:Clear()
    local f = NS.Window.Frame()
    f:Hide(); f:__fire("OnHide")   -- Escape, the close mark; the client runs OnHide itself
    once(NS, "window hidden: closed")
    NS.ShowWindow()
    NS.SchemaRuntime.Set("visibility", "outOfCombat")
    NS.DebugLog:Clear()
    m.inCombat = true; m.__fire("PLAYER_REGEN_DISABLED"); m.advance(1)
    once(NS, "window hidden: in combat (visibility outOfCombat)")
    never(NS, "window hidden: closed")
    m.inCombat = false; m.__fire("PLAYER_REGEN_ENABLED"); m.advance(1)
    once(NS, "window shown")
    NS.SchemaRuntime.Set("visibility", "inCombat"); m.advance(1)
    once(NS, "window hidden: out of combat (visibility inCombat)")
    NS.HideWindow()
    NS.SchemaRuntime.Set("visibility", "never")
    NS.DebugLog:Clear()
    for _ = 1, 100 do NS.Window.Open() end
    once(NS, "window kept hidden: visibility never")
    NS.SchemaRuntime.Set("visibility", "always")
    NS.DebugLog:Clear()
    NS.addon:OnSlashCommand("disable"); m.advance(1)
    once(NS, "window hidden: stood down")
end)

test("debug: a drop that does not open the window says why, once per kind of content and reason", function()
    local NS, m = dungeon()
    NS.SchemaRuntime.Set("autoOpen", false)
    loot(m, 300)
    once(NS, "no auto-open in dungeon: Auto-open is off")
    for _ = 1, 100 do NS.addon:SendMessage(NS.MSG.DROP_ADDED, NS.LootFeed.Drops()[1].id) end
    once(NS, "no auto-open in dungeon")   -- red under: Debug in place of DebugChanged
    NS.SchemaRuntime.Set("autoOpen", true)
    NS.db.profile.situations.dungeon.autoOpen = false
    loot(m, 301)
    once(NS, "no auto-open in dungeon: off for this content")
    never(NS, "auto-open: drop")
end)

test("debug: the Rolls panel says when it is shown, why it is hidden and why a press is refused", function()
    local NS, m = dungeon()
    NS.RollsPanel.Toggle()
    once(NS, "rolls panel refused: the window is closed or minimized")
    NS.ShowWindow()
    NS.RollsPanel.Toggle()
    once(NS, "rolls panel shown")
    for _ = 1, 100 do NS.RollsPanel.Refresh() end
    once(NS, "rolls panel shown")
    NS.RollsPanel.Toggle()
    once(NS, "rolls panel hidden: dismissed")
    NS.RollsPanel.Toggle()
    NS.HideWindow(); NS.Window.Frame():__fire("OnHide"); m.advance(1)
    once(NS, "rolls panel hidden: the window is hidden")
    NS.ShowWindow()
    NS.SchemaRuntime.Set("rolls.panel.enabled", false); m.advance(1)
    NS.RollsPanel.Toggle()
    once(NS, "rolls panel refused: off in settings")
end)

-- ── rolls (DC-4, DC-7, DC-9, DC-15) ─────────────────────────────────────────────────────────

test("debug: a roll names its item, and its last line says who won it after how many changes", function()
    local NS, m = dungeon()
    roll(m, 1, openDrop(300))
    local id = NS.Pending.All()[1].id
    once(NS, "[Item 300]: open")
    changeRoll(m, 1, 300, 100)
    never(NS, ": rolls")   -- red under: a line per change
    local d = openDrop(300)
    d.winner = { playerName = "Brakk", playerGUID = BRAKK, playerClass = "WARRIOR", isSelf = false, roll = 87 }
    roll(m, 1, d)
    once(NS, ("item %d: closed (won by Brakk, 100 changes)"):format(id))
end)

test("debug: a roll nobody took says whether everyone passed or its time ran out", function()
    local NS, m = dungeon()
    roll(m, 1, openDrop(300)); roll(m, 2, openDrop(301))
    changeRoll(m, 1, 300, 1)
    local a, b = NS.Pending.All()[1].id, NS.Pending.All()[2].id
    local d = openDrop(300); d.allPassed = true
    roll(m, 1, d)
    once(NS, ("item %d: everyone passed (1 change)"):format(a))
    m.lootHistoryTime = 100 + 500; m.advance(2)
    once(NS, ("item %d: time ran out"):format(b))
    m.advance(NS.Pending.LINGER + 1)
    once(NS, ("item %d: closed"):format(a)); once(NS, ("item %d: closed"):format(b))
end)

test("debug: a roll popup not taken in, a roll with no link and an empty corpse each say so", function()
    local NS, m = dungeon()
    m.__fire("START_LOOT_ROLL", 77, 60000)
    once(NS, "popup 77: no details from the game")
    m.lootRolls[78] = { link = link(305), quality = 4 }
    m.__fire("START_LOOT_ROLL", 78, 60000)
    once(NS, "[Item 305]: no open roll for it yet")
    roll(m, 5, openDrop(305))
    m.lootRolls[79] = { link = link(306), quality = 4 }
    roll(m, 6, openDrop(306)); m.__fire("START_LOOT_ROLL", 79, 60000)
    once(NS, "no open roll for it yet")   -- the matched popup writes its own `popup` line only
    local bare = openDrop(307); bare.itemHyperlink = nil
    for _ = 1, 3 do roll(m, 4, bare) end
    once(NS, "roll 2902:4: no item link")
    m.lootMethod, m.lootThreshold = { 2, nil, 3 }, 4
    m.lootSlots = { { link = link(300), quality = 3, source = "Creature-0-1" }, { link = link(301), quality = 3, source = "Creature-0-1" } }
    m.setGroup({ row(BRAKK, "Brakk", nil, "WARRIOR"), row(LYRA, "Lyra", "Mock 52", "PRIEST") }, true)
    m.__fire("LOOT_READY"); m.__fire("LOOT_OPENED")
    once(NS, "master loot: 0 of 2 items at the threshold")
end)

test("diagnostics: the pending section lists each open roll, its leader and whether your popup is up", function()
    local NS, m = dungeon()
    local function report()
        local out = {}
        for i, l in ipairs(NS.DebugLog:BuildDiagnostics().lines) do out[i] = tostring(l[2]) end
        return table.concat(out, "\n")
    end
    assertTrue(report():find("pending: nothing seen yet", 1, true) ~= nil)
    roll(m, 1, openDrop(300))
    m.lootRolls[11] = { link = link(300), quality = 4 }
    m.__fire("START_LOOT_ROLL", 11, 60000)
    local text = report()
    assertTrue(text:find("pending: open=1 popups=1 ticker=on", 1, true) ~= nil, text)
    assertTrue(text:find("[Item 300] state=open leader=Brakk roll=87 popup=yes changes=0 age=", 1, true) ~= nil, text)
    NS.Pending.Hold({ kind = "ml", key = "x", link = link(301), itemID = 301, at = m.GetTime(), state = "awaiting" })
    text = report()
    assertTrue(text:find(" ml ", 1, true) ~= nil, text)
    assertTrue(text:find("[Item 301] state=awaiting leader=none roll=none popup=no", 1, true) ~= nil, text)
end)

-- ── refusals, deletions and the rest (DC-5, DC-6, DC-8, DC-10 to DC-14) ─────────────────────

test("debug: a press refused before the messaging edge names the press, the drop and the reason", function()
    local NS, m = dungeon()
    NS.PressAsk(999)
    once(NS, "refused ask, drop 999: noDrop")
    NS.PressAskML(998)
    once(NS, "refused master-loot ask, drop 998: noDrop")
    NS.PressOffer(997, "Brakk")
    once(NS, "refused offer, drop 997: noDrop")
    NS.PressAnnounce(996)
    once(NS, "refused announce, drop 996: noDrop")
    NS.RetryInspect(995)
    once(NS, "refused retry inspect, drop 995: noTarget")
    NS.TradeWithLooter(994)
    once(NS, "refused trade, drop 994: noTarget")
    NS.PostTradeables()
    once(NS, "refused post my tradeables: nothing to post")
    m.addItem(link(302), ring(590))
    local mine = NS.LootFeed.Add(link(302))
    NS.PressAsk(mine)
    once(NS, ("refused ask, drop %s: self"):format(mine))
    m.setGroup({}); m.__fire("GROUP_ROSTER_UPDATE"); m.advance(1)
    NS.PressOffer(mine, "Brakk")
    once(NS, ("refused offer, drop %s: alone"):format(mine))
    NS.PostTradeables()
    once(NS, "refused post my tradeables: alone")
    m.inCombat = true
    NS.SetTestMode(true)
    once(NS, "test mode refused: combat")
    m.inCombat = false
    NS.addon:OnSlashCommand("disable")
    NS.PressAsk(999)
    once(NS, "refused ask, drop 999: disabled")
end)

test("debug: purging the history and deleting a profile each write one line", function()
    local NS = dungeon()
    NS.History.Store().groups = { { key = "a", at = 1, drops = { {}, {} } }, { key = "b", at = 2, drops = { {} } } }
    NS.History.Clear()
    once(NS, "history: purged 2 groups (3 drops)")
    -- The kit's AceDB never fires OnProfileDeleted, so the callback is called as AceDB calls it.
    NS.addon:OnProfileDeleted("OnProfileDeleted", NS.db, "Alt")
    once(NS, "deleted 'Alt'")
    local heard = read("core/DropWatcher.lua"):find('RegisterCallback(self, "OnProfileDeleted"', 1, true) ~= nil
    assertTrue(heard, "registered with AceDB")
end)

test("debug: a drop good enough for Auto-ask and left out says why, once", function()
    local NS = dungeon()
    local drop = { id = 8, link = link(300), itemID = 300, isMine = false, at = GetTime and GetTime() or 1e9,
        looter = { name = "Brakk", guid = BRAKK, classFile = "WARRIOR" }, facts = { ilvl = 311, quality = 4 },
        me = { verdict = "upgrade", ilvlDelta = 12 }, trade = { state = "likely", reasonKey = "notUpgrade", args = {} } }
    NS.LootFeed.Get = function(id) return id == 8 and drop or nil end
    NS.Asks.StateOf = function() return "sent" end
    assertFalse(NS.AutoAsk.Consider(8))
    never(NS, "auto-ask")   -- off: nothing to say
    NS.SchemaRuntime.Set("messages.autoAsk.enabled", true)
    for _ = 1, 5 do NS.AutoAsk.Consider(8) end
    once(NS, "auto-ask skipped: drop 8 (asked)")
    NS.Asks.StateOf = function() return "ready" end
    drop.looter = {}
    NS.AutoAsk.Consider(8)
    once(NS, "auto-ask skipped: drop 8 (noTarget)")
    drop.looter = { name = "Brakk", guid = BRAKK }
    NS.History.OutcomeOf = function() return "received" end
    NS.AutoAsk.Consider(8)
    once(NS, "auto-ask skipped: drop 8 (received)")
    NS.History.OutcomeOf = function() return nil end
    drop.at = -1
    NS.AutoAsk.Consider(8)
    once(NS, "auto-ask skipped: drop 8 (older)")
    drop.me = { verdict = "downgrade", ilvlDelta = -5 }
    NS.LootFeed.Get = function(id) drop.id = id; return drop end
    NS.AutoAsk.Consider(9)
    never(NS, "drop 9")   -- not good enough: the drop's own line says so
end)

test("debug: the trade time running out writes one line per drop", function()
    local NS, m = dungeon()
    m.addItem(link(302), ring(590))
    m.bags[0] = { size = 4, [1] = link(302) }
    m.bagGUIDs["0:1"] = "Item-1-0001"
    m.tooltips.bag["0:1"] = { lines = { { type = 1, leftText = "Item 302" }, { type = 36,
        leftText = "You may trade this item with players that were also eligible to loot this item for the next 2 min." } } }
    local id = NS.LootFeed.Add(link(302))
    m.advance(1)
    m.advance(300)
    once(NS, ("trade time over: drop %s"):format(id))
end, T.RETAIL_ONLY)

test("debug: a full list says once that its oldest drop leaves with each new one", function()
    local NS = dungeon()
    local max = NS.LootFeed.MAX_DROPS
    NS.LootFeed.MAX_DROPS = 3
    for id = 300, 302 do NS.LootFeed.Add(link(id)) end
    never(NS, "list full")
    for id = 303, 310 do NS.LootFeed.Add(link(id)) end
    NS.LootFeed.MAX_DROPS = max
    once(NS, "list full (3): the oldest drop leaves with each new one")
end)

test("debug: the login prune and the first-run skin picker say when combat holds them", function()
    local NS, m = dungeon()
    m.inCombat = true
    for _ = 1, 3 do NS.HistoryRetention.LoginPrune() end
    once(NS, "history: login prune held: in combat")
    NS.ArmSkinPicker(false); NS.HideSkinPicker()
    NS.DebugLog:Clear()
    NS.addon.db.profile.skin.pickerSeen = false
    NS.addon.db.global.skinNotice = nil
    m.LibStub("LibKa0s-Options-1.0").__noticeClaimed = nil
    for _ = 1, 3 do NS.MaybeShowSkinPicker() end
    once(NS, "[Skin] picker held: in combat")
    once(NS, "[Skin] notice held: in combat")
end)

test("debug: the same caught error is one line however often it is raised, and is raised every time", function()
    local NS, m = dungeon()
    local real, words, raised = NS.addon.OnSituationEvent, "boom", 0
    NS.addon.OnSituationEvent = function() error(words, 0) end
    for i = 1, 101 do
        if i == 101 then words = "bang" end
        if not pcall(m.__fire, "GROUP_ROSTER_UPDATE") then raised = raised + 1 end
    end
    NS.addon.OnSituationEvent = real
    assertEqual(raised, 101, "the game's handler still gets each one")
    once(NS, "OnSituationEvent raised: boom")   -- red under: NS.Debug in place of NS.DebugError
    once(NS, "OnSituationEvent raised: bang")
    for _ = 1, 100 do pcall(NS.RunIsolated, { function() error("sunk", 0) end }, "Init", "test sink") end
    once(NS, "test sink failed: sunk")
end)

test("debug: an error in the trade estimate leaves its message, once per error, and nothing with logging off", function()
    local words = "boom"
    local bad = setmetatable({}, { __index = function() error(words, 0) end })
    local NS = dungeon()
    for i = 1, 101 do
        if i == 101 then words = "bang" end
        local out = NS.TradeRules.Estimate(bad, nil, {})
        assertEqual(out.state .. "/" .. out.reasonKey, "unknown/error", "the drop still reads unknown")
    end
    once(NS, "[TRADE] trade estimate raised: boom")   -- red under: the pcall's error dropped, as before DC-17
    once(NS, "[TRADE] trade estimate raised: bang")

    local quiet = dungeon(true)
    local real, built = quiet.SafeToString, 0
    quiet.SafeToString = function(v) built = built + 1; return real(v) end
    quiet.TradeRules.Estimate(bad, nil, {})
    quiet.SafeToString = real
    assertEqual(#quiet.DebugLog.buffer, 0, "nothing written with logging off")
    assertEqual(built, 0, "nothing built with logging off")
end)
