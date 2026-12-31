# Ka0s Drop Watcher: debug coverage, coverage and counts (2027-01-01)

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Migrate]`, `[Init]`, `[FEED]` | identity, feed | |
| F2 situation | `[SIT]` | situation | |
| F3 group and gear | `[ROSTER]`, `[INSPECT]` | roster, inspect | |
| F4 loot to a drop | `[PARSE]`, `[FEED]`, `[QUAL]` | feed, drops | |
| F5 verdicts | `[FEED]`, `[EVAL]`, `[SCORE]` | drops, scoring, gear | |
| F6 rolls and master loot | `[PENDING]` | pending | |
| F7 the window | `[UI]`, `[TIMING]` | window | |
| F8 Rolls panel | `[UI]` | pending, for the rolls it lists | |
| F9 toasts | `[UI]` | window | |
| F10 asks and offers | `[MSG]` | messaging | |
| F11 Auto-ask | `[MSG]` | messaging | |
| F12 trade time | `[TRADE]` | trade | |
| F13 history | `[FEED]`, `[TRADE]` | feed | |
| F14 blocked by the game | `[RES]` | restrictions | |
| F15 settings | `[Set]` | settings | |
| F16 profiles | `[Profile]`, `[Set]` | identity | |
| F17 off and on | `[Lifecycle]` | identity | |
| F18 test and simulation | `[State]`, `[SIM]` | sim | |
| F19 skin picker | `[Skin]` | none | |
| F20 a part that raises | the caller's tag | none | |

## Bug reports tried

| Report | From the log and the report |
|---|---|
| "A drop is missing from the list" (#26) | Yes. `hidden ... category=...` or `refused ...` names the gate, and `list full (200)` says when the oldest starts to go. |
| "The verdict or the trade estimate is wrong" (#27) | Yes. The drop's lines give the levels, both verdicts and the reason. When the estimate raised an error, `trade estimate raised: ...` gives the message. |
| "The window did not open", or "it vanished" | Yes. `no auto-open in dungeon: Auto-open is off`, `window hidden: in combat (visibility outOfCombat)`. |
| "The roll disappeared and nobody got the item" | Yes. `item 2: everyone passed` or `item 3: time ran out`, and the report lists what is still open. |
| "My history is empty" | Yes. `history: purged 2 groups (7 drops)`, or the age prune's own line. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game.

| | Retail, last bundle | Retail now | WoW Forever, last bundle | WoW Forever now |
|---|---|---|---|---|
| A normal session (steps 1 to 3) | 162 | 162 | 140 | 140 |
| Steady state (step 4) | 415 | 415 | 415 | 415 |
| The report, lines of 1200 | 116 | 116 | 117 | 117 |
| The report while disabled | 92 | 92 | 92 | 92 |
| Lines written with logging off | 0 | 0 | 0 | 0 |
| Texts built at the addon's debug calls with logging off | 0 | 0 | 0 | 0 |

All 58 steps write the same number of lines as in the last bundle, on both clients. The line for an error in the trade
estimate is not in the session, because no step raises one; its case in `tests/test_debug_rows.lua` covers it.

| Step | Retail | WoW Forever |
|---|---|---|
| 1a debug on, in a city, alone | 5 | 5 |
| 1b a dungeon entered with two others | 4 | 4 |
| 1c both members inspected | 2 | 2 |
| 2a a boss pulled | 3 | 3 |
| 2b the boss killed | 3 | 3 |
| 2c a drop for Brakk: an upgrade, the window opens | 12 | 10 |
| 2d the player closes the window | 1 | 1 |
| 2e another drop: the window opens again | 7 | 7 |
| 2f a drop below the minimum quality | 3 | 3 |
| 2g a drop whose item never loads | 7 | 5 |
| 2h a loot line that is not a receipt | 0 | 0 |
| 2i a secret loot line | 1 | 1 |
| 2j a drop of your own | 10 | 10 |
| 2k0 Auto-open off (setting) | 1 | 1 |
| 2k a drop with Auto-open off: the window stays closed | 5 | 3 |
| 2l a group roll opens | 1 | 1 |
| 2l2 your own roll popup for it | 6 | 6 |
| 2l3 a popup the client says nothing about, and one with no open drop | 2 | 2 |
| 2m a member passes | 0 | 0 |
| 2n Brakk wins it | 10 | 8 |
| 2o a roll everyone passes | 5 | 5 |
| 2p a roll whose time runs out | 3 | 3 |
| 2q Ask pressed | 2 | 2 |
| 2r Ask pressed again (refused) | 1 | 1 |
| 2s Ask pressed while messages are restricted | 1 | 1 |
| 2t the restriction lifts | 4 | 2 |
| 2u Offer pressed on a drop that is not yours | 1 | 1 |
| 2v a drop with Auto-ask on | 15 | 9 |
| 2w a keystone run started and completed | 2 | 0 |
| 3a /dw scan | 3 | 3 |
| 3b /dw hide | 0 | 0 |
| 3c /dw show | 2 | 2 |
| 3d the History tab | 1 | 1 |
| 3e the Insights tab | 2 | 2 |
| 3f /dw full | 4 | 4 |
| 3g /dw compact | 4 | 4 |
| 3h /dw rolls | 1 | 1 |
| 3i a setting changed | 1 | 1 |
| 3j combat: the window hides (shown: false) | 4 | 3 |
| 3k test mode in combat (refused) | 1 | 1 |
| 3l combat over | 5 | 3 |
| 3m /dw clear | 2 | 1 |
| 3n Purge history | 1 | 1 |
| 3o a profile switched to | 2 | 2 |
| 3p a profile deleted | 0 | 0 |
| 3q stand-down | 5 | 5 |
| 3r /dw show while disabled | 1 | 1 |
| 3s stand-up | 6 | 6 |
| 4a 100 bag updates, nothing changed | 0 | 0 |
| 4b 100 roster updates, nobody joined or left | 0 | 0 |
| 4c 100 pulls | 415 | 415 |
| 4d 100 repaints | 0 | 0 |
| 4e 100 zone changes in the same place | 0 | 0 |
| 4f 100 roll updates, nothing changed | 0 | 0 |
| 4g 100 changes to one open roll | 0 | 0 |
| 4h 100 loot lines that are not receipts | 0 | 0 |
| 4i five minutes with the window open | 0 | 0 |
| 5a test mode on and off (apart) | 55 | 51 |

**Steady state.** Only the pulls (4c) write: two lines for combat and two for what the game then allows, plus one for a
waiting inspect at each edge. Each is a real change. The hundred changes to one open roll (4g) write nothing; the line that
ends the roll counts them.

**Logging off.** The same session writes no line on either client and builds no text at any of the addon's debug calls. The
only text built for logging in the whole session is the library's, in the vendored `libs/LibKa0s/DebugLogTiming.lua` (see `03_FIX_LIST.md`).

**A profile deleted (3p)** writes nothing here because the suite's fake database never fires that callback. The handler and
its registration are tested apart, in `tests/test_debug_rows.lua`, and DIAG-6 checks it in the game.

**Secret values.** A secret loot line writes `loot line skipped: secret` and no text from it. Whisper text is not logged, only
its length. Values reach the console as they are, and the library makes them safe to print.

**Not measured:** a simulation (`/dw sim`), master loot, a Yes on Keep history's question, the trade window, and a restored
session after a reload. They were read in the code, and `tests/test_debug_rows.lua` plays an empty corpse under master loot.

## The measuring script

Run it from the addon's root, once with `on` (add `verbose` to see the lines) and once with `off`, for each client.

```lua
-- measure.lua: one normal session of Drop Watcher with debug logging on, then off (fakes throughout).
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> on|off [verbose]
local MODE, VERBOSE = arg[1] or "on", arg[2] == "verbose"
local out = print
arg = {}
local f = assert(io.open("tests/run.lua")); local src = f:read("*a"); f:close()
src = src:gsub("^#[^\n]*", ""):gsub("Kit%.run%s*[{(].*$", "")   -- the runner's set-up without its last call
assert(loadstring(src, "@tests/run.lua"))()
local T = _G.DW_TEST
local BRAKK, LYRA = "Player-1-0000000A", "Player-2-0000000B"
local function link(id) return ("|cnIQ4:|Hitem:%d::::::::90:::::|h[Item %d]|h|r"):format(id, id) end
local function ring(ilvl, q)
    return { name = "Ring", quality = q or 4, ilvl = ilvl, equipLoc = "INVTYPE_FINGER", classID = 4,
        subClassID = 0, bindType = 1, stats = {} }
end
local function row(guid, name, realm, class) return { guid = guid, name = name, realm = realm, class = class, classFile = class } end
local NS, _, m = T.enableAddon({ mock = function(m)
    m.instance = { name = "Silvermoon City", difficultyID = 0 }
    m.challengeMaps[505] = "The Rookery+"
end })
local D = NS.DebugLog
for id = 100, 101 do m.addItem(link(id), ring(600)); m.inventory.player[id - 89] = link(id) end
for id = 300, 330 do m.addItem(link(id), ring(620)) end
m.addItem(link(340), ring(500, 1))                     -- below the minimum quality
m.addItem(link(341), ring(590)); m.addItem(link(342), ring(630))
m.bags[0] = { size = 4 }

-- text built by the addon's own files, by line
local real = { format = string.format, concat = table.concat, tostring = tostring }
local built
local function wrap(name)
    return function(...)
        if built then
            for level = 2, 3 do
                local i = debug.getinfo(level, "Sl")
                local s = i and i.source or ""
                if (s:find("core/", 1, true) or s:find("modules/", 1, true) or s:find("settings/", 1, true)
                    or s:find("DebugLogTiming", 1, true)) and not s:find("tests/", 1, true) then
                    local k = s:gsub("^@", "") .. ":" .. i.currentline
                    built[k] = (built[k] or 0) + 1
                    break
                end
            end
        end
        return real[name](...)
    end
end
string.format, table.concat = wrap("format"), wrap("concat")
_G.tostring = wrap("tostring"); rawset(m, "tostring", _G.tostring)

local seq, last, steps, lines = 0, 0, {}, {}   -- counted at the sink, so a folded repeat cannot hide a line
local add = D.Add
function D.Add(self, tag, msg, ...)
    seq = seq + 1; lines[seq] = "[" .. real.tostring(tag) .. "] " .. real.tostring(msg)
    return add(self, tag, msg, ...)
end
local chatAt = #m.prints
local function step(name)
    local chat = {}
    for i = chatAt + 1, #m.prints do chat[#chat + 1] = m.prints[i] end
    chatAt = #m.prints
    steps[#steps + 1] = { name = name, n = seq - last, from = last + 1, to = seq, chat = chat }; last = seq
end
local function skip() last, chatAt = seq, #m.prints end
local function slash(s) NS.addon:OnSlashCommand(s) end
local function set(p, v) return NS.SchemaRuntime.Set(p, v) end
local function loot(who, id)
    m.__fire("CHAT_MSG_LOOT", (who == "You" and "You receive loot: " or who .. " receives loot: ") .. link(id) .. ".",
        "", "", "", "", "", 0, 0, "", 0, 1, nil)
    m.advance(1)
end
local function drops() return NS.LootFeed.Drops() end
local function newest() local d = drops(); return d[#d] end
local function openDrop(id, name, guid)
    return { itemHyperlink = link(id), playerRollState = 4, isTied = false, allPassed = false,
        startTime = m.lootHistoryTime or 100, duration = 60,
        currentLeader = { playerName = "Brakk", playerGUID = BRAKK, playerClass = "WARRIOR", roll = 87 },
        rollInfos = {
            { playerName = "Brakk", playerGUID = BRAKK, playerClass = "WARRIOR", isSelf = false, state = 0, roll = 87, isWinner = false },
            { playerName = "Lyra", playerGUID = LYRA, playerClass = "PRIEST", isSelf = false, state = 4, isWinner = false } } }
end
local function roll(key, d) m.lootHistory["2902:" .. key] = d; m.__fire("LOOT_HISTORY_UPDATE_DROP", 2902, key); m.advance(1) end
local function combat(on) m.inCombat = on; m.__fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED") end
local function try(name, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then out("  !! " .. name .. ": " .. real.tostring(err):sub(1, 200)) end
end

D:Clear(); seq, last = 0, 0
if MODE == "on" then slash("debug on") else built = {} end
step("1a debug on, in a city, alone")
m.__context.inInstance, m.__context.instanceType = true, "party"
m.instance = { name = "The Rookery", difficultyID = 2 }
m.setGroup({ row(BRAKK, "Brakk", nil, "WARRIOR"), row(LYRA, "Lyra", "Mock 52", "PRIEST") })
m.inspect.specs.party1, m.inspect.specs.party2 = 71, 256
m.inventory.party1, m.inventory.party2 = { [11] = link(342), [12] = link(342) }, {}
m.__fire("GROUP_ROSTER_UPDATE"); m.__fire("PLAYER_ENTERING_WORLD"); m.advance(5)
step("1b a dungeon entered with two others")
for _, g in ipairs({ BRAKK, LYRA }) do m.__fire("INSPECT_READY", g); m.advance(3) end
m.advance(30); step("1c both members inspected")
m.__fire("ENCOUNTER_START", 2902, "Kyrioss", 2, 5); combat(true); step("2a a boss pulled")
m.__fire("ENCOUNTER_END", 2902, "Kyrioss", 2, 5, 1); combat(false); step("2b the boss killed")
loot("Brakk", 300); step("2c a drop for Brakk: an upgrade, the window opens"); local first = newest()
NS.Window.Close(); step("2d the player closes the window")
loot("Lyra-Mock52", 301); step("2e another drop: the window opens again")
loot("Brakk", 340); step("2f a drop below the minimum quality")
loot("Brakk", 999); m.advance(20); step("2g a drop whose item never loads")
m.__fire("CHAT_MSG_LOOT", "Brakk creates something.", "", "", "", "", "", 0, 0, "", 0, 1, nil); m.advance(1); step("2h a loot line that is not a receipt")
m.issecretvalue = T.isSecret; m.__fire("CHAT_MSG_LOOT", T.secret("Brakk receives loot: " .. link(302)), "", "", "", "", "", 0, 0, "", 0, 1, nil); m.advance(1); m.issecretvalue = nil; step("2i a secret loot line")
m.bags[0][1] = link(302); m.__fire("BAG_UPDATE_DELAYED"); loot("You", 302); step("2j a drop of your own")
NS.Window.Close(); skip(); set("autoOpen", false); step("2k0 Auto-open off (setting)")
loot("Brakk", 303); step("2k a drop with Auto-open off: the window stays closed"); set("autoOpen", true); skip()
roll(1, openDrop(304)); step("2l a group roll opens")
m.lootRolls[11] = { link = link(304), quality = 4 }; m.__fire("START_LOOT_ROLL", 11, 60000); m.advance(1); step("2l2 your own roll popup for it")
m.__fire("START_LOOT_ROLL", 77, 60000); m.lootRolls[78] = { link = link(320), quality = 4 }; m.__fire("START_LOOT_ROLL", 78, 60000); m.advance(1); step("2l3 a popup the client says nothing about, and one with no open drop"); NS.Window.Close(); skip()
do local d = openDrop(304); d.rollInfos[2].state = 5; roll(1, d) end; step("2m a member passes")
do local d = openDrop(304); d.winner = { playerName = "Brakk", playerGUID = BRAKK, playerClass = "WARRIOR", isSelf = false, roll = 87 }
    d.rollInfos[1].isWinner = true; roll(1, d) end; step("2n Brakk wins it")
roll(2, openDrop(305)); skip(); do local d = openDrop(305); d.allPassed = true; roll(2, d) end; m.advance(30); step("2o a roll everyone passes")
roll(3, openDrop(306)); skip(); m.lootHistoryTime = (m.lootHistoryTime or 100) + 500; m.advance(60); step("2p a roll whose time runs out")
try("PressAsk", function() NS.PressAsk(first.id) end); m.advance(2); step("2q Ask pressed")
try("PressAsk2", function() NS.PressAsk(first.id) end); m.advance(2); step("2r Ask pressed again (refused)")
m.chatLockdown = true; local d3 = drops()[2]
try("PressAsk3", function() NS.PressAsk(d3.id) end); m.advance(2); step("2s Ask pressed while messages are restricted")
m.chatLockdown = false; m.advance(5); local RT, RS = m.Enum.AddOnRestrictionType, m.Enum.AddOnRestrictionState
m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Active); m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Inactive); m.advance(5); step("2t the restriction lifts")
try("PressOffer", function() NS.PressOffer(first.id) end); step("2u Offer pressed on a drop that is not yours")
set("messages.autoAsk.enabled", true); skip(); loot("Brakk", 307); m.advance(20); step("2v a drop with Auto-ask on")
set("messages.autoAsk.enabled", false); skip()
m.__fire("CHALLENGE_MODE_START", 505); m.__fire("CHALLENGE_MODE_COMPLETED"); m.advance(2); step("2w a keystone run started and completed")
slash("scan"); m.advance(20); step("3a /dw scan")
slash("hide"); step("3b /dw hide"); slash("show"); step("3c /dw show")
NS.Window.SelectTab("history"); step("3d the History tab")
NS.Window.SelectTab("insights"); step("3e the Insights tab"); NS.Window.SelectTab("group"); skip()
slash("full"); step("3f /dw full"); slash("compact"); step("3g /dw compact"); slash("rolls"); step("3h /dw rolls")
set("visibility", "outOfCombat"); step("3i a setting changed")
combat(true); m.advance(1); step("3j combat: the window hides (shown: " .. real.tostring(NS.Window.IsShown()) .. ")"); slash("test"); step("3k test mode in combat (refused)")
combat(false); m.advance(1); step("3l combat over"); set("visibility", "always"); skip()
slash("clear"); step("3m /dw clear"); NS.History.Clear(); step("3n Purge history")
NS.addon.db:SetProfile("Alt"); step("3o a profile switched to"); NS.addon.db:SetProfile("Default"); skip(); try("del", function() NS.addon.db:DeleteProfile("Alt") end); step("3p a profile deleted")
slash("disable"); m.advance(2); step("3q stand-down"); slash("show"); step("3r /dw show while disabled"); slash("enable"); m.advance(5); step("3s stand-up")
local normal = 0; for _, s in ipairs(steps) do normal = normal + s.n end
loot("Brakk", 308); loot("You", 309); NS.Window.Open(); m.advance(10); skip()
for _ = 1, 100 do m.__fire("BAG_UPDATE_DELAYED"); m.advance(1) end; step("4a 100 bag updates, nothing changed")
for _ = 1, 100 do m.__fire("GROUP_ROSTER_UPDATE"); m.advance(1) end; step("4b 100 roster updates, nobody joined or left")
for _ = 1, 100 do m.__fire("PLAYER_REGEN_DISABLED"); m.__fire("PLAYER_REGEN_ENABLED"); m.advance(1) end; step("4c 100 pulls")
for _ = 1, 100 do NS.Window.Refresh() end; step("4d 100 repaints")
for _ = 1, 100 do m.__fire("ZONE_CHANGED_NEW_AREA"); m.advance(1) end; step("4e 100 zone changes in the same place")
m.lootHistoryTime = 100; roll(5, openDrop(310)); skip()
for _ = 1, 100 do m.__fire("LOOT_HISTORY_UPDATE_DROP", 2902, 5) end; step("4f 100 roll updates, nothing changed")
for i = 1, 100 do local d = openDrop(310); d.rollInfos[2].roll = i; m.lootHistory["2902:5"] = d; m.__fire("LOOT_HISTORY_UPDATE_DROP", 2902, 5) end
step("4g 100 changes to one open roll")
for _ = 1, 100 do m.__fire("CHAT_MSG_LOOT", "Brakk creates something.", "", "", "", "", "", 0, 0, "", 0, 1, nil) end; step("4h 100 loot lines that are not receipts")
m.advance(300); step("4i five minutes with the window open")
slash("test"); m.advance(3); slash("test"); m.advance(3); step("5a test mode on and off (apart)")

local eager = built; built = nil
out("== client " .. (T.forever and "forever" or "retail") .. ", logging " .. MODE)
local steady = 0
for _, s in ipairs(steps) do
    if s.name:sub(1, 1) == "4" then steady = steady + s.n end
    if MODE == "on" then
        out(real.format("%5d  %s", s.n, s.name))
        if VERBOSE then
            for i = s.from, math.min(s.to, s.from + 24) do out("         " .. lines[i]) end
            for i = 1, math.min(#s.chat, 3) do out("         chat: " .. s.chat[i]) end
        end
    end
end
out("normal session " .. normal .. ", steady state " .. steady .. ", buffer " .. #D.buffer)
if MODE == "on" then
    for _, down in ipairs({ false, true }) do
        if down then slash("disable"); m.advance(2) end
        local r = D:BuildDiagnostics()
        out("report" .. (down and " stood down" or "") .. ": " .. #r.lines .. " lines of "
            .. real.tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
        if VERBOSE then for _, l in ipairs(r.lines) do out("    " .. real.tostring(l[2])) end end
    end
else
    local keys = {}
    for k in pairs(eager) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do out(real.format("%6d  %s", eager[k], k)) end
end
```
