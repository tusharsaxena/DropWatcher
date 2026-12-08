-- tests/test_auto_ask.lua — modules/AutoAsk.lua, auto-ask (design spec §9.4): the pure timing, then
-- the edge on the bus: off by default, a qualifying drop prompted for `delay` seconds after the later
-- of the drop and ENCOUNTER_END (held while an encounter is in progress) and whispered only on the
-- player's click on the prompt (DW-5), each drop once, only drops from after it was turned on, the
-- cancel rules (a manual ask, the looter leaving, the item received, turned off, the stand-down),
-- the one-time notice, test mode routed to print, and the diagnostics line.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local BRAKK = "Player-1-0000000A"

local function link(id) return ("|cffa335ee|Hitem:%d::|h[Item %d]|h|r"):format(id, id) end

-- ── the pure core ───────────────────────────────────────────────────────────────────────────

test("auto-ask: DueAt is the delay after the later of the drop and the encounter's end", function()
    local AA = T.newAddon().AutoAsk
    assertEqual(AA.DueAt(100, nil, 10), 110, "no encounter: from the drop")
    assertEqual(AA.DueAt(100, 130, 10), 140, "the encounter ended after the drop")
    assertEqual(AA.DueAt(100, 50, 10), 110, "an older encounter's end does not count")
    assertEqual(AA.DueAt(nil, nil, 3), 3)
end)

test("auto-ask: ClampDelay keeps the delay inside 3..30 and defaults to 10", function()
    local AA = T.newAddon().AutoAsk
    assertEqual(AA.ClampDelay(10), 10)
    assertEqual(AA.ClampDelay(1), 3); assertEqual(AA.ClampDelay(99), 30)
    assertEqual(AA.ClampDelay("x"), 10); assertEqual(AA.ClampDelay(0 / 0), 10)
end)

-- ── the edge ────────────────────────────────────────────────────────────────────────────────

local function row(guid, name, classFile)
    return { guid = guid, name = name, class = classFile, classFile = classFile }
end

-- An enabled instance in a party with Brakk, whose feed answers `drops` by id (made by `make`), and
-- auto-ask turned on unless `off`.
local function party(off)
    local NS, _, m = T.enableAddon()
    m.setGroup({ row(BRAKK, "Brakk", "WARRIOR") })
    NS.Roster.Refresh("test")
    local byId = {}
    NS.LootFeed.Get = function(id) return byId[id] end
    if not off then assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", true)) end
    local function make(over)
        local d = {
            id = 1, link = link(500), itemID = 500, isMine = false, at = m.GetTime(),
            looter = { name = "Brakk", guid = BRAKK, classFile = "WARRIOR" },
            facts = { ilvl = 311, equipLoc = "INVTYPE_HEAD", quality = 4 },
            me = { verdict = "upgrade", ilvlDelta = 12 },
            trade = { state = "likely", reasonKey = "notUpgrade", args = {} },
        }
        for k, v in pairs(over or {}) do d[k] = v end
        byId[d.id] = d
        return d
    end
    return NS, m, make, byId
end

local function added(NS, id) NS.addon:SendMessage(NS.MSG.DROP_ADDED, id) end

-- Auto-ask's prompts on screen (DW-5): the drop ids whose toast is its one-click prompt.
local function promptsShown(NS)
    local out = {}
    for _, id in ipairs(NS.Toast.Stats().visible) do
        if NS.Toast.IsPrompt(id) then out[#out + 1] = id end
    end
    return out
end

-- The whispers sent; with `NS`, after the player clicks the Ask of every auto-ask prompt on screen
-- (auto-ask itself never sends: DW-5).
local function whispers(m, NS)
    if NS then
        for _, id in ipairs(promptsShown(NS)) do NS.Toast.Ask(id) end
    end
    local n = 0
    for _, s in ipairs(m.chatSent) do
        if s.chatType == "WHISPER" then n = n + 1 end
    end
    return n
end

local function printed(m, needle)
    local n = 0
    for _, line in ipairs(m.prints) do
        if line:find(needle, 1, true) then n = n + 1 end
    end
    return n
end

test("auto-ask edge: off by default; a qualifying drop is never asked for", function()
    local NS, m, make = party(true)
    assertEqual(NS.Setting("messages.autoAsk.enabled"), false)
    make(); added(NS, 1)
    m.advance(60)
    assertEqual(whispers(m, NS), 0); assertEqual(NS.AutoAsk.Stats().scheduled, 0)
end)

test("auto-ask edge: a qualifying drop is prompted for after the delay; only the click whispers, once (DW-5)", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    assertEqual(NS.AutoAsk.Stats().waiting, 1)
    m.advance(9.9)
    assertEqual(#promptsShown(NS), 0, "not before the delay")
    m.advance(0.2)
    -- red under: AA.Fire calling NS.Asks.Request (a whisper with no click; events-frames-taint-§11)
    assertEqual(#promptsShown(NS), 1, "the drop's toast, as auto-ask's prompt")
    assertEqual(whispers(m), 0, "nothing is sent until the player clicks")
    assertEqual(NS.Toast.Frame(1).title:GetText(), "Auto-ask: click Ask to whisper")
    m.advance(60)
    assertEqual(#promptsShown(NS), 1, "the prompt is sticky: it waits for the click")
    assertEqual(whispers(m), 0)
    NS.Toast.Ask(1)
    assertEqual(whispers(m), 1, "the click whispers")
    assertTrue(m.chatSent[1].text:find("could I have it", 1, true) ~= nil, m.chatSent[1].text)
    assertEqual(NS.Asks.StateOf("ask", "Brakk", 1), "sent")
    assertEqual(#promptsShown(NS), 0, "an answered prompt goes")
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "inspect")
    m.advance(60)
    assertEqual(whispers(m, NS), 1, "each drop once")
    local st = NS.AutoAsk.Stats()
    assertEqual(st.scheduled, 1); assertEqual(st.prompted, 1); assertEqual(st.waiting, 0)
end)

test("auto-ask edge: a prompt shows with the toast turned off, and its close mark declines it (DW-5)", function()
    local NS, m, make = party()
    assertTrue(NS.SchemaRuntime.Set("toast.enabled", false))
    make(); added(NS, 1)
    assertEqual(#NS.Toast.Stats().visible, 0, "no upgrade toast with the toast off")
    m.advance(10.1)
    assertEqual(#promptsShown(NS), 1, "auto-ask's prompt is its own")
    NS.Toast.Dismiss(1)
    m.advance(60)
    assertEqual(#promptsShown(NS), 0); assertEqual(whispers(m), 0, "declined: nothing is sent")
end)

test("auto-ask edge: the delay and the least gain are the settings'", function()
    local NS, m, make = party()
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.delay", 3))
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.minGain", 15))
    make(); added(NS, 1)
    assertEqual(NS.AutoAsk.Stats().waiting, 0, "+12 is under 15")
    make({ id = 2, me = { verdict = "upgrade", ilvlDelta = 15 } }); added(NS, 2)
    m.advance(3)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: an upgrade into an empty slot is asked for, whatever the least gain (DW-62)", function()
    local NS, m, make = party()
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.minGain", 50))
    make({ me = { verdict = "upgrade", reasons = { { key = "emptySlot" } } } }); added(NS, 1)
    assertEqual(NS.AutoAsk.Stats().waiting, 1)
    m.advance(10)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: a sidegrade, your own drop or an unknown trade is not asked for; a later likely is", function()
    local NS, m, make, byId = party()
    make({ id = 1, me = { verdict = "sidegrade", ilvlDelta = 12 } }); added(NS, 1)
    make({ id = 2, isMine = true }); added(NS, 2)
    make({ id = 3, trade = { state = "unknown" } }); added(NS, 3)
    assertEqual(NS.AutoAsk.Stats().waiting, 0)
    byId[3].trade = { state = "yes" }
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 3, "inspect")
    assertEqual(NS.AutoAsk.Stats().waiting, 1)
    m.advance(10)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: held while an encounter is in progress, then due the delay after its end", function()
    local NS, m, make = party()
    m.__fire("ENCOUNTER_START", 2902, "Boss", 16, 20)
    make(); added(NS, 1)
    assertTrue(NS.AutoAsk.Stats().inEncounter)
    m.advance(60)
    assertEqual(whispers(m, NS), 0, "held through the fight")
    m.__fire("ENCOUNTER_END", 2902, "Boss", 16, 20, 1)
    m.advance(9.9)
    assertEqual(whispers(m, NS), 0)
    m.advance(0.2)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: a loading screen out of an encounter lets the held asks go (DW-62)", function()
    local NS, m, make = party()
    local RT, RS = m.Enum.AddOnRestrictionType, m.Enum.AddOnRestrictionState
    m.__fire("ENCOUNTER_START", 2902, "Boss", 16, 20)
    m.restrictionStates[RT.Encounter] = RS.Active
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Active)
    make(); added(NS, 1)
    m.__fire("ZONE_CHANGED_NEW_AREA")
    assertTrue(NS.AutoAsk.Stats().inEncounter, "a zone line crossed inside the fight keeps the hold")
    -- A hearth or a release out of the instance: no ENCOUNTER_END reaches this player.
    m.restrictionStates[RT.Encounter] = nil
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Inactive)
    -- red under: an AutoAsk with no PLAYER_ENTERING_WORLD row (modules/AutoAsk.lua EVENTS)
    m.__fire("PLAYER_ENTERING_WORLD", false, false)
    assertFalse(NS.AutoAsk.Stats().inEncounter, "the encounter is over for us")
    m.advance(9.9)
    assertEqual(whispers(m, NS), 0, "due the delay after the loading screen")
    m.advance(0.2)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: the restriction lifting after the loading screen ends the hold (M6 review)", function()
    local NS, m, make = party()
    local RT, RS = m.Enum.AddOnRestrictionType, m.Enum.AddOnRestrictionState
    m.__fire("ENCOUNTER_START", 2902, "Boss", 16, 20)
    m.restrictionStates[RT.Encounter] = RS.Active
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Active)
    make(); added(NS, 1)
    -- A hearth out mid-fight: the world events come while the hint still says Encounter.
    m.__fire("PLAYER_ENTERING_WORLD", false, false)
    m.__fire("ZONE_CHANGED_NEW_AREA")
    assertTrue(NS.AutoAsk.Stats().inEncounter, "the restriction still holds")
    -- red under: an AutoAsk that never re-checks on RESTRICTION_CHANGED (modules/AutoAsk.lua listen)
    m.restrictionStates[RT.Encounter] = nil
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Inactive)
    assertFalse(NS.AutoAsk.Stats().inEncounter, "the lifting ends the hold")
    m.advance(10.1)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: a restriction change with no world event never ends a held encounter", function()
    local NS, m, make = party()
    local RT, RS = m.Enum.AddOnRestrictionType, m.Enum.AddOnRestrictionState
    m.__fire("ENCOUNTER_START", 2902, "Boss", 16, 20)
    m.restrictionStates[RT.Encounter] = RS.Active
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Active)
    make(); added(NS, 1)
    m.restrictionStates[RT.Encounter] = nil
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", RT.Encounter, RS.Inactive)
    assertTrue(NS.AutoAsk.Stats().inEncounter, "only ENCOUNTER_END or a world event ends it")
    m.advance(60)
    assertEqual(whispers(m, NS), 0)
end)

test("auto-ask edge: a zone change with no encounter restriction ends a held encounter too", function()
    local NS, m, make = party()
    m.__fire("ENCOUNTER_START", 2902, "Boss", 16, 20)
    make(); added(NS, 1)
    m.__fire("ZONE_CHANGED_NEW_AREA")
    assertFalse(NS.AutoAsk.Stats().inEncounter)
    m.advance(10.1)
    assertEqual(whispers(m, NS), 1)
    m.__fire("PLAYER_ENTERING_WORLD", false, true)
    assertFalse(NS.AutoAsk.Stats().inEncounter, "no encounter: nothing to end")
end)

test("auto-ask edge: an encounter that ends after the drop pushes the ask back", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    m.advance(5)
    m.__fire("ENCOUNTER_START", 2902, "Boss", 16, 20)
    m.__fire("ENCOUNTER_END", 2902, "Boss", 16, 20, 1)
    m.advance(9.9)
    assertEqual(whispers(m, NS), 0, "10s from the end, not from the drop")
    m.advance(0.2)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: asking yourself cancels it", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    NS.PressAsk(1)
    assertEqual(whispers(m, NS), 1)
    assertEqual(NS.AutoAsk.Stats().waiting, 0)
    m.advance(60)
    assertEqual(whispers(m, NS), 1, "no second ask")
end)

test("auto-ask edge: the looter leaving the group cancels it", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    m.setGroup({})
    m.__fire("GROUP_ROSTER_UPDATE")
    assertEqual(NS.AutoAsk.Stats().waiting, 0); assertEqual(NS.AutoAsk.Stats().canceled, 1)
    m.advance(60)
    assertEqual(whispers(m, NS), 0)
end)

test("auto-ask edge: receiving the item cancels it", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    NS.History.OutcomeOf = function(id) if id == 1 then return "received" end end
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED)
    assertEqual(NS.AutoAsk.Stats().waiting, 0)
    m.advance(60)
    assertEqual(whispers(m, NS), 0)
end)

test("auto-ask edge: a drop gone from the feed, or no longer qualifying, is dropped when due", function()
    local NS, m, make, byId = party()
    make(); added(NS, 1)
    make({ id = 2 }); added(NS, 2)
    byId[1] = nil
    byId[2].trade = { state = "no" }
    m.advance(10)
    assertEqual(whispers(m, NS), 0); assertEqual(NS.AutoAsk.Stats().canceled, 2)
end)

test("auto-ask edge: turning it off cancels the waiting asks; turned on, older drops do not count", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", false))
    assertEqual(NS.AutoAsk.Stats().waiting, 0)
    make({ id = 2 })
    m.advance(1)
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", true))
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 2, "gear")
    assertEqual(NS.AutoAsk.Stats().waiting, 0, "a drop from before it was turned on")
    make({ id = 3, at = m.GetTime() }); added(NS, 3)
    assertEqual(NS.AutoAsk.Stats().waiting, 1)
    m.advance(60)
    assertEqual(whispers(m, NS), 1)
end)

-- A profile `name` saved with auto-ask `on`, then switched to (no row reaction runs).
-- The profile has seen the skin picker and the account the one-time skin notice: either shows the
-- picker on the switch, and since R6-PV the picker shown with the window hidden turns test mode on,
-- which is not this case's subject.
local function switchProfile(NS, name, on)
    NS.addon.db.global.skinNotice = 1e6
    local sv = NS.addon.db.sv
    sv.profiles = sv.profiles or {}
    sv.profiles[name] = { messages = { autoAsk = { enabled = on } }, skin = { pickerSeen = true } }
    NS.addon.db:SetProfile(name)
end

test("auto-ask edge: a profile switch that turns it on never asks for the drops already there", function()
    local NS, m, make = party(true)
    make(); added(NS, 1)
    m.advance(1)
    switchProfile(NS, "AutoOn", true)
    assertEqual(NS.Setting("messages.autoAsk.enabled"), true)
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "inspect")
    assertEqual(NS.AutoAsk.Stats().waiting, 0, "a drop from before the switch")
    make({ id = 2, at = m.GetTime() }); added(NS, 2)
    assertEqual(NS.AutoAsk.Stats().waiting, 1, "a drop after it counts")
    assertEqual(printed(m, "Auto-ask is on: "), 0, "the notice is the row's alone")
    m.advance(60)
    assertEqual(whispers(m, NS), 1)
end)

test("auto-ask edge: a profile switch that turns it off cancels the waiting asks", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    assertEqual(NS.AutoAsk.Stats().waiting, 1)
    switchProfile(NS, "AutoOff", false)
    assertEqual(NS.AutoAsk.Stats().waiting, 0)
    m.advance(60)
    assertEqual(whispers(m, NS), 0)
end)

test("auto-ask edge: the first time it is turned on, a one-time notice explains it", function()
    local NS, m = party(true)
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", true))
    assertEqual(printed(m, "Auto-ask is on: "), 1)
    assertEqual(printed(m, "5 or more item levels"), 1, "the current least gain")
    assertEqual(printed(m, "10 seconds after the boss kill"), 1, "the current delay")
    assertTrue(NS.addon.db.global.notices.autoAsk)
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", false))
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", true))
    assertEqual(printed(m, "Auto-ask is on: "), 1, "said once")
    assertFalse(NS.AutoAsk.Notice())
end)

test("auto-ask edge: the stand-down cancels every waiting ask", function()
    local NS, m, make = party()
    make(); added(NS, 1)
    assertTrue(NS.SchemaRuntime.Set("enabled", false))
    assertEqual(NS.AutoAsk.Stats().waiting, 0)
    assertTrue(NS.SchemaRuntime.Set("enabled", true))
    m.advance(60)
    assertEqual(whispers(m, NS), 0)
end)

test("auto-ask edge: in test mode a placeholder's prompt prints its ask on the click, never sends", function()
    local NS, m = T.enableAddon()
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", true))
    m.seedGearJournal()
    NS.SetTestMode(true)
    assertTrue(NS.AutoAsk.Stats().waiting >= 1, "the +19 crown qualifies")
    m.advance(10)
    assertTrue(#promptsShown(NS) >= 1, "prompted")
    assertEqual(printed(m, "Test mode, not sent: "), 0, "nothing until the click")
    whispers(m, NS)
    assertEqual(#m.chatSent, 0)
    assertTrue(printed(m, "Test mode, not sent: ") >= 1)
end)

test("auto-ask: the diagnostics' messaging section reports auto-ask", function()
    local NS, _, make = party()
    make(); added(NS, 1)
    NS.DebugLog:Clear()
    NS.addon:OnSlashCommand("diagnostics")
    local text = table.concat(NS.DebugLog.buffer, "\n")
    assertTrue(text:find("auto-ask: enabled=true delay=10 minGain=5 waiting=1 nextDue=10 inEncounter=false", 1, true)
        ~= nil, text)
    assertTrue(text:find("auto-ask: scheduled=1 prompted=0 canceled=0", 1, true) ~= nil)
end)
