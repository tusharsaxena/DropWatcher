-- tests/test_sim_scenario.lua — the simulator's scenarios, timeline and controls (simulator spec
-- §4, §6, §7): the pure verb parser and timeline; `/dw sim` through the real dispatcher (status,
-- usage, the refusals, refused while disabled); the SIM text, the footer and the diagnostics
-- section; the end-to-end scenarios: a `key` and a `raid` run headless through the mock,
-- asserting only what the real engine produced (modules/SimScenario.lua, settings/SimVerbs.lua);
-- and the window a scenario's join opens, under the live fade (TS2-3).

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
-- dropping two rings at every raid difficulty.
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
    for _, d in ipairs({ 17, 14, 15, 16 }) do j.loot[201][d] = { add(201, d, 1), add(201, d, 2) } end
end

-- An enabled instance, solo; the player (a mage) wears two 590 rings and the journal is seeded.
local function addon()
    local NS, _, m = T.enableAddon()
    m.addItem(link(100, 590), ring(590))
    m.addItem(link(101, 590), ring(590))
    m.inventory.player[11], m.inventory.player[12] = link(100, 590), link(101, 590)
    m.INVTYPE_FINGER = "Finger"
    seedJournal(m)
    m.journalToBags()   -- WoW Forever's pool is your own gear (modules/SimPool.lua)
    return NS, m
end

local function slash(NS, line)
    NS.addon:OnSlashCommand(line)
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

local function savedHistory(NS)
    return #(NS.addon.db.global.history.groups or {})
end

-- Advance the clock until the timeline's next step is `kind` (a playing timeline).
local function playUntil(NS, m, kind)
    for _ = 1, 40 do
        local st = NS.SimScenario.Status()
        if st.next == kind then return end
        m.advance(1)
    end
    error("the timeline never reached " .. kind)
end

-- ---------------------------------------------------------------------------------------------
-- Pure: the verb parser and the timeline
-- ---------------------------------------------------------------------------------------------

test("sim verbs: DropWatcher's nine host verbs on the descriptor, each parsing its arguments", function()
    local V = T.newAddon().SimVerbs
    local names = {}
    for verb in pairs(V.VERBS) do names[#names + 1] = verb end
    table.sort(names)
    -- red under: a generic verb (start, run, step, ...) kept in SimVerbs (the library owns them, C.7)
    assertEqual(table.concat(names, ","), "drop,kill,lockdown,loot,ml,pull,raid,roll,trade")
    local function P(line)
        local w = {}
        for x in line:gmatch("%S+") do w[#w + 1] = x end
        return V.VERBS[w[1]].parse(w)
    end
    assertTrue(P("pull") ~= nil); assertTrue(P("kill") ~= nil); assertTrue(P("roll") ~= nil)
    assertTrue(P("raid") ~= nil)
    local c = P("loot")
    assertNil(c.n); assertNil(c.who)
    c = P("loot 3 me")
    assertEqual(c.n, 3); assertEqual(c.who, "me")
    c = P("loot Brakk-Stormhold")
    assertNil(c.n); assertEqual(c.who, "Brakk-Stormhold")
    assertNil(P("loot 0")); assertNil(P("loot 1.5"))
    assertEqual(P("lockdown on").on, true); assertEqual(P("lockdown OFF").on, false)
    assertNil(P("lockdown maybe"))
    assertEqual(P("trade 12").id, 12); assertNil(P("trade x"))
    c = P("drop token me")
    assertEqual(c.kind, "tierToken"); assertEqual(c.who, "me")
    c = P("drop Mount Brakk-Stormhold")
    assertEqual(c.kind, "mount"); assertEqual(c.who, "Brakk-Stormhold")
    assertNil(P("drop pet").who)
    assertEqual(P("drop questitem me").kind, "questItem", "TS-4 of docs/test-sim/2026-12-30/")
    for word in pairs(V.DROP_KIND) do assertTrue(P("drop " .. word) ~= nil, word) end
    assertNil(P("drop")); assertNil(P("drop reagent"), "not a kind the feed watches")
    for _, spec in pairs(V.VERBS) do assertNil(spec.free, "every host verb needs the session") end
end)

test("sim timeline: a boss is pull, lockdown, kill, loot, lockdown lifted; a key ends with its completion", function()
    local SC = T.newAddon().SimScenario
    local function kinds(def)
        local out = {}
        for i, step in ipairs(SC.Timeline(def)) do out[i] = step.kind end
        return table.concat(out, ",")
    end
    assertEqual(kinds({ bosses = 1 }), "pull,lockdownOn,kill,loot,lockdownOff")
    assertEqual(kinds({ bosses = 2, keystone = true }),
        "runStart,pull,kill,pull,kill,lockdownOn,runEnd,loot,lockdownOff")
    assertEqual(SC.Timeline({ bosses = 1, burst = 4 })[4].n, 4, "the burst size rides on the loot step")
    assertEqual(kinds({ bosses = 1, rolls = true }), "pull,lockdownOn,kill,loot,roll,lockdownOff",
        "a scenario with rolls drops a group-loot roll after each boss's loot (DW-FP17)")
    -- WoW Forever's own scenarios roll (group loot is its parties' and raids' way); Retail's never do.
    for _, name in ipairs(SC.NAMES) do
        assertEqual(SC.SCENARIOS[name].rolls == true, T.forever == true, name .. " rolls on WoW Forever alone")
    end
    assertEqual(#SC.Timeline(nil), 0)
    for _, name in ipairs(SC.NAMES) do
        local def = SC.SCENARIOS[name]
        assertTrue(def ~= nil and #SC.Timeline(def) > 0, name)
    end
end)

test("sim scenario: Forever lists no key, lfr or delve", function()
    local NS = T.newAddon()
    local SC = NS.SimScenario
    local names = table.concat(SC.NAMES, ",")
    if NS.Compat.ClientKey() == "forever" then
        assertEqual(names, "dungeon,raid,world")
        for _, name in ipairs({ "key", "lfr", "delve" }) do assertNil(SC.SCENARIOS[name], name) end
    else
        assertEqual(names, "key,dungeon,raid,lfr,delve,world")
    end
    for _, name in ipairs(SC.NAMES) do
        local def = SC.SCENARIOS[name]
        assertTrue(NS.Constants.SITUATION[def.situation] ~= nil, name .. " simulates a situation this client has")
        assertTrue(def.keystone == nil or not T.forever, name .. ": no keystone run on Forever")
    end
    assertEqual(table.concat(NS.SimScenarioDefs.names, ","), names, "the library's list is the client's")
end)

-- ---------------------------------------------------------------------------------------------
-- `/dw sim` through the dispatcher
-- ---------------------------------------------------------------------------------------------

test("sim verbs: `/dw sim` through RunVerb prints the status and the usage and opens the panel", function()
    local NS, m = addon()
    slash(NS, "sim")
    -- The library's status and usage (LibKa0s-Sim-1.0 RunVerb), then DropWatcher's six verbs.
    -- Each client's own scenarios (Forever port design §4.4).
    assertEqual(printed(m, "Simulation: idle. Scenarios: " .. table.concat(NS.SimScenario.NAMES, ", ") .. "."), 1)
    assertEqual(printed(m, "/dw sim start <scenario> [size]: start a simulation."), 1)
    for _, line in ipairs({ "/dw sim pull: ", "/dw sim kill: ", "/dw sim loot [n] [player|me]: ",
        "/dw sim drop equipment|token|mount|pet|toy|recipe|cosmetic|questitem [player|me]: ", "/dw sim lockdown on|off: ", "/dw sim trade <drop id>: ",
        "/dw sim roll: ", "/dw sim raid: " }) do
        assertEqual(printed(m, line), 1, line)
    end
    assertTrue(NS.Sim:IsPanelShown(), "the bare form opens the step panel")
    NS.Sim:HidePanel()
end)

test("sim verbs: every verb but the free ones needs a running simulation; an unknown word prints the usage", function()
    local NS, m = addon()
    for _, v in ipairs({ "run", "step", "pull", "kill", "loot", "lockdown on", "trade 1", "stop", "pause",
        "resume", "restart" }) do
        slash(NS, "sim " .. v)
    end
    -- DropWatcher's words for the library's notRunning (d.L NOT_RUNNING), host verbs included.
    assertEqual(printed(m, "No simulation is running: start one with /dw sim start <scenario>."), 11)
    local before = #m.prints
    slash(NS, "sim bogus")
    assertEqual(printed(m, "/dw sim start <scenario> [size]: start a simulation."), 1, "the usage")
    assertEqual(printed(m, "/dw sim trade <drop id>: "), 1, "with the host verbs")
    assertTrue(#m.prints - before >= 15)
    slash(NS, "sim start nowhere")
    -- The library's line since DW-02 (OWNER_SCOPE C.7; smoke SM-DW-5): it names the scenarios.
    assertEqual(printed(m, "Unknown scenario 'nowhere'. Scenarios: " .. table.concat(NS.SimScenario.NAMES, ", ") .. "."), 1)
    assertFalse(NS.Sim:IsActive())
end)

test("sim verbs: each host verb runs through RunVerb with its line, and says why it did nothing", function()
    local NS, m = addon()
    slash(NS, "sim start dungeon")
    assertTrue(NS.Sim:Status().ready)
    slash(NS, "sim kill")
    assertEqual(printed(m, "No simulated boss is engaged: /dw sim pull first."), 1)
    slash(NS, "sim pull")
    assertEqual(printed(m, "Simulated pull: Warden Ashvane."), 1)
    slash(NS, "sim pull")
    assertEqual(printed(m, "A simulated boss is already engaged: /dw sim kill first."), 1)
    slash(NS, "sim kill")
    assertEqual(printed(m, "Simulated kill: Warden Ashvane."), 1)
    slash(NS, "sim loot 1 Nobody-Elsewhere")
    assertEqual(printed(m, "No one by that name is in the simulated group."), 1)
    slash(NS, "sim loot 2")
    assertEqual(printed(m, "Simulated loot: 2 drops"), 1)
    slash(NS, "sim loot 0")
    assertEqual(printed(m, "/dw sim loot [n] [player|me]: "), 1, "a bad count prints the usage")
    slash(NS, "sim lockdown on")
    assertEqual(printed(m, "Simulated chat lockdown on."), 1)
    assertTrue(NS.Restrictions.ActiveSet().chatLockdown)
    slash(NS, "sim lockdown off")
    assertEqual(printed(m, "Simulated chat lockdown off."), 1)
    slash(NS, "sim trade 99999")
    assertEqual(printed(m, "No drop has that id."), 1)
    slash(NS, "sim drop equipment me")
    assertEqual(printed(m, "Simulated drop: 1 drop"), 1)
    slash(NS, "sim drop toy")
    assertEqual(printed(m, "The simulation has no item of that kind to drop."), 1)
    local usage = "/dw sim drop equipment|token|mount|pet|toy|recipe|cosmetic|questitem [player|me]: "
    local shown = printed(m, usage)
    slash(NS, "sim drop reagent")
    assertEqual(printed(m, usage), shown + 1, "an unknown kind prints the usage")
end)

test("sim verbs: a refused start prints its one line and nothing more", function()
    local NS, m = addon()
    m.inCombat = true
    local before = #m.prints
    slash(NS, "sim start dungeon")
    -- red under: a WHY line for `refused` (the library keeps it silent)
    assertEqual(#m.prints - before, 1)
    assertEqual(printed(m, "A simulation cannot start in combat."), 1)
end)

test("sim verbs: `/dw sim run` while disabled prints the one refusal line", function()
    local NS, m = addon()
    NS.addon:OnSlashCommand("disable")
    local before = #m.prints
    slash(NS, "sim run")
    assertEqual(#m.prints - before, 1)
    assertTrue(m.prints[#m.prints]:find(NS.SlashCommands:DisabledLine(), 1, true) ~= nil)
end)

test("sim verbs: refused while the addon is disabled, like every feature verb", function()
    local NS, m = addon()
    NS.SchemaRuntime.Set("enabled", false)
    slash(NS, "sim start dungeon")
    assertFalse(NS.Sim:IsActive())
    assertTrue(printed(m, "is disabled") >= 1)
end)

test("sim start: refused in combat and with test mode on, each with its line", function()
    local NS, m = addon()
    m.inCombat = true
    slash(NS, "sim start dungeon")
    assertFalse(NS.Sim:IsActive())
    assertEqual(printed(m, "A simulation cannot start in combat."), 1)
    m.inCombat = false
    NS.SetTestMode(true)
    slash(NS, "sim start dungeon")
    assertFalse(NS.Sim:IsActive())
    assertEqual(printed(m, "Turn test mode off before starting a simulation."), 1)
end)

test("sim start: the scenario's pool, group and situation, and the window open", function()
    local NS, m = addon()
    slash(NS, "sim start dungeon")
    assertTrue(NS.Sim:IsActive())
    local st = NS.SimScenario.Status()
    -- WoW Forever's bosses each drop a group-loot roll too (the `roll` step, DW-FP17)
    assertTrue(st.ready); assertEqual(st.pos, 0); assertEqual(st.steps, T.forever and 18 or 15)
    assertEqual(NS.Roster.Count(), 5)
    assertEqual(NS.Situations.Current(), "dungeon")
    assertTrue(NS.Window.IsShown(), "the window opened")
    assertEqual(printed(m, "Simulation ready: 4 members"), 1)
    slash(NS, "sim start raid")
    assertEqual(printed(m, "A simulation is already running."), 1)
    slash(NS, "sim status")
    assertTrue(printed(m, "Simulation: dungeon, seed ") == 1 and printed(m, (", step 0 of %d, playing."):format(T.forever and 18 or 15)) == 1,
        "the library's status line")
    assertEqual(printed(m, "Simulated Dungeon: 4 members, 0 sends printed."), 1, "then DropWatcher's")
end)

test("sim start: a raid takes its size; a party is always four", function()
    local NS = addon()
    slash(NS, "sim start raid 15")
    assertEqual(#NS.SimRoster.Get(), 15)
    assertEqual(NS.Situations.Current(), "raid")
    slash(NS, "sim stop")
    -- A party each client has (WoW Forever has no delve, Forever port design §4.4).
    local party, situation = T.forever and "world" or "delve", T.forever and "openWorldGroup" or "delve"
    slash(NS, "sim start " .. party .. " 12")
    assertEqual(#NS.SimRoster.Get(), 4)
    assertEqual(NS.Situations.Current(), situation)
end)

test("sim step: the timeline waits for the pool, then plays one step at a time", function()
    local NS, m = addon()
    local shown = true   -- the journal's frame is open: the pool waits
    m.EncounterJournal = { IsShown = function() return shown end }
    slash(NS, "sim start dungeon")
    -- A typed start plays on its own (LibKa0s v1.76.0); paused, so this case steps by hand.
    slash(NS, "sim pause")
    slash(NS, "sim step")
    assertEqual(printed(m, "still setting up its items"), 1)
    shown = false
    m.advance(1)
    assertTrue(NS.SimScenario.Status().ready)
    slash(NS, "sim step")
    assertEqual(printed(m, "Simulation step 1 of 15: Pull: Warden Ashvane."), 1)
    assertTrue(NS.SimEvents.Status().encounter ~= nil)
    slash(NS, "sim step")
    assertTrue(NS.Restrictions.ActiveSet().chatLockdown, "the lockdown step")
    slash(NS, "sim pull")
    assertEqual(printed(m, "A simulated boss is already engaged"), 1)
    m.advance(10)
    assertEqual(NS.SimScenario.Status().pos, 2, "paused before the pool was ready: nothing played on its own")
end, T.RETAIL_ONLY)

test("sim restart: a stale pool callback from the first session never readies the restarted one (C.1)", function()
    local NS, m = addon()
    local shown = true   -- the journal's frame is open: the restarted session's pool waits
    m.EncounterJournal = { IsShown = function() return shown end }
    local build, first = NS.SimPool.Build, nil
    NS.SimPool.Build = function(opts, done)
        if not first then first = done; return true end   -- the first session's pool: held back
        return build(opts, done)
    end
    assertTrue(NS.SimScenario.Start("dungeon", nil, { seed = 1 }))
    assertTrue(NS.Sim:Restart())
    NS.SimPool.Build = build
    first()   -- the first session's pool, arriving after the restart
    -- red under: poolReady without its session check (modules/SimScenario.lua)
    assertFalse(NS.Sim:Status().ready, "the restarted timeline is not ready early")
    assertEqual(#NS.SimRoster.Get(), 0, "no group drawn from the stale callback")
    assertEqual(printed(m, "Simulation ready:"), 0)
    shown = false
    m.advance(1)
    assertTrue(NS.Sim:Status().ready, "its own pool readies it")
    assertEqual(printed(m, "Simulation ready:"), 1)
end, T.RETAIL_ONLY)

test("sim run: Run while the panel's click-ahead plays answers playing (C.2)", function()
    local NS, m = addon()
    -- The library's panel: its click on a row ahead is the click-ahead, which holds Run's slot.
    -- The kit's CreateFrame sets no global, so the panel's frame is caught as it is built, which
    -- since LibKa0s v1.113.0 (Sim 5, every start shows the panel) is at the start itself.
    local create, panel = m.CreateFrame, nil
    m.CreateFrame = function(kind, name, ...)
        local f = create(kind, name, ...)
        if name == "DropWatcherSimPanel" then panel = f end
        return f
    end
    assertTrue(NS.SimScenario.Start("world", nil, { seed = 1 }))
    m.CreateFrame = create
    m.advance(1)
    assertTrue(NS.Sim:Status().ready)
    local answers, play = {}, NS.SimScenario.Play
    NS.SimScenario.Play = function(step, s)
        local _, code = NS.Sim:Run()
        answers[#answers + 1] = tostring(code)
        return play(step, s)
    end
    assertTrue(NS.Sim:ShowPanel())
    panel.__rowButtons[4]:__fire("OnClick")   -- timeline step 3
    NS.SimScenario.Play = play
    assertEqual(NS.Sim:Status().pos, 3, "the click-ahead played up to the row")
    assertEqual(table.concat(answers, ","), "playing,playing,playing")
    assertFalse(NS.Sim:Status().playing, "the slot is free again")
    NS.Sim:HidePanel()
end)

-- ── auto-play (LibKa0s v1.76.0, DW-01; OWNER_SCOPE A.1, C.1) ────────────────────────────────

test("sim run: a typed start plays on its own", function()
    local NS, m = addon()
    slash(NS, "sim start world")
    local st = NS.SimScenario.Status()
    -- red under: LibKa0s v1.75.2, where a typed start waited for `/dw sim run` or Run all
    assertTrue(st.playing, "playing from the start"); assertEqual(st.pos, 0)
    assertEqual(printed(m, ". It plays now: /dw sim pause holds it, /dw sim step plays one event at a time."), 1,
        "the ready line says it plays")
    m.advance(0)
    local n = T.forever and 6 or 5   -- WoW Forever's boss drops a group-loot roll too (DW-FP17)
    assertEqual(NS.SimScenario.Status().pos, 1, "the first step on the next frame")
    assertEqual(printed(m, ("Simulation step 1 of %d: Pull: Warden Ashvane."):format(n)), 1)
    local delay = NS.SimScenario.StepDelay()
    for pos = 2, n do
        m.advance(delay)
        assertEqual(NS.SimScenario.Status().pos, pos, "one step per step delay")
    end
    m.advance(delay * n)
    st = NS.SimScenario.Status()
    assertEqual(st.pos, st.steps); assertFalse(st.playing)
    assertEqual(printed(m, "The simulation's timeline has finished."), 1)
end)

test("sim run: a typed start waits for the pool, then plays", function()
    local NS, m = addon()
    local shown = true   -- the journal's frame is open: the pool waits
    m.EncounterJournal = { IsShown = function() return shown end }
    slash(NS, "sim start dungeon")
    m.advance(1)
    assertFalse(NS.SimScenario.Status().ready)
    assertEqual(NS.SimScenario.Status().pos, 0, "nothing plays while the pool builds")
    assertEqual(printed(m, "Simulation step "), 0)
    shown = false
    m.advance(1)
    assertTrue(NS.SimScenario.Status().ready)
    -- red under: LibKa0s v1.75.2, where the ready pool waited for a verb
    assertTrue(NS.SimScenario.Status().pos >= 1, "the ready pool plays with no further verb")
    assertEqual(printed(m, "Simulation step 1 of 15: Pull: Warden Ashvane."), 1)
end, T.RETAIL_ONLY)

test("sim step: a typed step while it plays pauses it and plays one step", function()
    local NS, m = addon()
    slash(NS, "sim start world")
    m.advance(0)
    assertEqual(NS.SimScenario.Status().pos, 1)
    slash(NS, "sim step")
    local st = NS.SimScenario.Status()
    assertEqual(st.pos, 2, "the next step at once")
    -- red under: LibKa0s v1.75.2, where a step beside a playing run left it playing
    assertFalse(st.playing); assertTrue(st.paused, "held")
    m.advance(10)
    assertEqual(NS.SimScenario.Status().pos, 2, "nothing more plays while held")
    slash(NS, "sim resume")
    m.advance(NS.SimScenario.StepDelay() * 5)
    st = NS.SimScenario.Status()
    assertEqual(st.pos, st.steps, "resume plays the rest")
    assertEqual(printed(m, "The simulation's timeline has finished."), 1)
end)

test("sim pause before the pool is ready: the ready pool plays nothing", function()
    local NS, m = addon()
    local shown = true
    m.EncounterJournal = { IsShown = function() return shown end }
    slash(NS, "sim start dungeon")
    slash(NS, "sim pause")
    shown = false
    m.advance(1)
    assertTrue(NS.SimScenario.Status().ready)
    m.advance(10)
    local st = NS.SimScenario.Status()
    assertEqual(st.pos, 0, "held before the pool readied: nothing played")
    assertFalse(st.playing)
    assertEqual(printed(m, "Simulation step "), 0)
end)

test("sim run: plays every step a few seconds apart, each with its line, then says it has finished", function()
    local NS, m = addon()
    slash(NS, "sim start world")
    -- The typed start already plays (LibKa0s v1.76.0): run, the resume synonym, has nothing to do.
    slash(NS, "sim run")
    assertEqual(printed(m, "The timeline is already playing."), 1)
    m.advance(NS.SimScenario.STEP_DELAY * 6)
    local st = NS.SimScenario.Status()
    assertEqual(st.pos, st.steps); assertFalse(st.playing)
    assertEqual(printed(m, "The simulation's timeline has finished."), 1)
    -- red under: the M7 run, which printed no step it played itself (sim feedback §0)
    -- Since DW-04 each line names the step as the panel does (its stepLabel). WoW Forever's boss
    -- drops a group-loot roll after its loot (DW-FP17).
    local lines = { "2 of 5: Combat and chat lockdown.", "3 of 5: Kill: Warden Ashvane.", "4 of 5: Loot: 3 drops",
        "5 of 5: Lockdown lifts." }
    if T.forever then
        lines = { "2 of 6: Combat and chat lockdown.", "3 of 6: Kill: Warden Ashvane.", "4 of 6: Loot: 3 drops",
            "5 of 6: Roll: ", "6 of 6: Lockdown lifts." }
    end
    for _, line in ipairs(lines) do
        assertEqual(printed(m, "Simulation step " .. line), 1, line)
    end
    assertEqual(NS.SimEvents.Status().kills, 1)
    slash(NS, "sim step")
    assertEqual(printed(m, "The simulation's timeline has finished."), 2)
end)

-- ── the step delay (feedback-2 spec §8, FB2-8) ──────────────────────────────────────────────

-- The owner's simulator feedback (2026-10-23) moved the default from two seconds to one.
test("sim step delay: one second by default, read from `sim.stepDelay`; a bad value falls back", function()
    local NS = addon()
    local SC = NS.SimScenario
    -- red under: defaults/Profile.lua's `sim.stepDelay = 2`, the default before the 2026-10-23 feedback
    assertEqual(SC.STEP_DELAY, 1)
    assertEqual(NS.C.PROFILE.sim.stepDelay, SC.STEP_DELAY, "the default is the profile's")
    assertEqual(SC.StepDelay(), 1)
    NS.addon.db.profile.sim.stepDelay = 4.5
    assertEqual(SC.StepDelay(), 4.5)
    NS.addon.db.profile.sim.stepDelay = 0.2
    assertEqual(SC.StepDelay(), 1, "out of range: the default")
    NS.addon.db.profile.sim.stepDelay = "fast"
    assertEqual(SC.StepDelay(), 1, "not a number: the default")
end)

test("sim step delay: an untouched setting runs the steps one second apart", function()
    local NS, m = addon()
    slash(NS, "sim start world")
    m.advance(0)
    assertEqual(NS.SimScenario.Status().pos, 1, "the typed start plays its first step on the next frame")
    m.advance(0.5)
    assertEqual(NS.SimScenario.Status().pos, 1, "half a second: not yet")
    -- red under: the two-second default, which leaves the run on step 1 here
    m.advance(0.5)
    assertEqual(NS.SimScenario.Status().pos, 2, "one second: the next step")
end)

test("sim step delay: ValidStepDelay takes 0.5 to 10 in steps of 0.5", function()
    local SC = T.newAddon().SimScenario
    for _, v in ipairs({ 0.5, 1, 2, 7.5, 10 }) do assertTrue(SC.ValidStepDelay(v), tostring(v)) end
    for _, v in ipairs({ 0, 0.4, 1.3, 10.5, 0 / 0, "2" }) do assertFalse(SC.ValidStepDelay(v), tostring(v)) end
end)

test("sim step delay: `/dw set sim.stepDelay` takes a half step, clamps to the range, refuses a quarter step", function()
    local NS = addon()
    slash(NS, "set sim.stepDelay 11")
    assertEqual(NS.addon.db.profile.sim.stepDelay, 10, "the slash parser clamps to the row's range")
    slash(NS, "set sim.stepDelay 1.5")
    assertEqual(NS.addon.db.profile.sim.stepDelay, 1.5)
    slash(NS, "set sim.stepDelay 1.2")
    assertEqual(NS.addon.db.profile.sim.stepDelay, 1.5, "not a half step")
    local row = NS.SchemaRuntime.FindRow("sim.stepDelay")
    -- red under: the pre-020 label and tooltip (DRO-L05: the unit in the label; DRO-L-new1: the verb)
    assertEqual(row.label, "Simulation step delay (seconds)")
    assertEqual(row.tooltip, "Paces /dw sim: how many seconds the simulator waits between steps as it "
        .. "plays. A change takes effect from the next step.", "no Run all in the tooltip")
    assertEqual(row.page, "general"); assertEqual(row.group, "Simulator")
    assertEqual(row.min, 0.5); assertEqual(row.max, 10); assertEqual(row.step, 0.5)
end)

test("sim step delay: a run waits the set delay, and a change takes effect from the next step", function()
    local NS, m = addon()
    slash(NS, "set sim.stepDelay 5")
    slash(NS, "sim start world")
    m.advance(0)
    assertEqual(NS.SimScenario.Status().pos, 1)
    m.advance(4.5)
    assertEqual(NS.SimScenario.Status().pos, 1, "five seconds, not the default one")
    slash(NS, "set sim.stepDelay 1")
    m.advance(0.5)
    assertEqual(NS.SimScenario.Status().pos, 2, "the step already set keeps its five seconds")
    m.advance(1)
    assertEqual(NS.SimScenario.Status().pos, 3, "the next step waits the new one second")
end)

test("sim stop: ends a playing timeline and its timers", function()
    local NS, m = addon()
    slash(NS, "sim start dungeon")   -- it plays on its own (LibKa0s v1.76.0)
    m.advance(0)
    slash(NS, "sim stop")
    assertFalse(NS.Sim:IsActive())
    assertNil(NS.SimScenario.Status())
    m.advance(60)
    assertEqual(NS.SimEvents.Status(), nil, "nothing played after the stop")
    assertEqual(#drops(NS), 0)
    assertNil(NS.Restrictions.ActiveSet().encounter)
end)

test("sim stand-down: disabling mid-run stops the timeline; nothing fires afterward", function()
    local NS, m = addon()
    slash(NS, "sim start dungeon")   -- it plays on its own (LibKa0s v1.76.0)
    m.advance(0)
    NS.SchemaRuntime.Set("enabled", false)
    assertFalse(NS.Sim:IsActive())
    assertEqual(printed(m, "Simulation stopped: the addon was disabled."), 1)
    local hits = NS.LootParser.Stats().hits
    m.advance(60)
    assertEqual(NS.LootParser.Stats().hits, hits, "no loot line after the stand-down")
end)

-- ---------------------------------------------------------------------------------------------
-- The chip, the footer and the diagnostics section
-- ---------------------------------------------------------------------------------------------

test("sim window: the sim strip (not the SIM text) with the scenario tooltip, and the footer says Simulating", function()
    local NS = addon()
    NS.ShowWindow()
    local f = NS.Window.Frame()
    assertFalse(f.fold:MarkerShown())
    assertFalse(f.simBanner:IsShown())
    slash(NS, "sim start raid 10")
    NS.Window.Refresh()
    assertTrue(f.simBanner:IsShown(), "the cyan strip under the filter bar (DW-10)")
    assertFalse(f.fold:MarkerShown(), "expanded: the strip is the marker")
    assertEqual(NS.Window.TooltipOf(f.simBanner)[1], "SIM")
    assertEqual(NS.WindowTitleBar.FoldWord("sim"), "SIM", "the word the fold says while minimized")
    local title, scenario = NS.WindowTitleBar.SimTip()
    assertEqual(title, "SIM"); assertEqual(T.tipPlain(scenario), "• Scenario: raid (Raid)")
    local seg = NS.WindowFooter.Compose(NS.WindowFooter.Read()).situation
    assertEqual(seg.text, "Simulating: Raid · 10 members")
    slash(NS, "sim stop")
    assertFalse(f.fold:MarkerShown(), "gone with the simulation")
    assertFalse(f.simBanner:IsShown(), "the strip too")
    seg = NS.WindowFooter.Compose(NS.WindowFooter.Read()).situation
    assertTrue(seg.text:find("Simulating", 1, true) == nil, "the real situation again")
end)

local function diagnostics(NS)
    local lines = {}
    local out = {
        add = function(_, _, fmt, ...)
            local args = { ... }
            for i = 1, select("#", ...) do args[i] = tostring(args[i]) end
            lines[#lines + 1] = fmt:format(unpack(args))
        end,
    }
    for _, sec in ipairs(NS.Diagnostics.Sections()) do
        if sec[1] == "sim" then sec[2](out) end
    end
    return table.concat(lines, "\n")
end

test("sim diagnostics: the section reads the session, the pool, the timeline and the sends", function()
    local NS = addon()
    assertTrue(diagnostics(NS):find("sim: active=false sendsPrinted=0", 1, true) ~= nil)
    -- A key on Retail, a dungeon on WoW Forever, which has no key (Forever port design §4.4).
    local name = T.forever and "dungeon" or "key"
    slash(NS, "sim start " .. name)
    slash(NS, "sim step")   -- a typed step holds the run that the typed start armed
    local text = diagnostics(NS)
    local want = T.forever and "scenario=dungeon situation=dungeon" or "scenario=key situation=mythicPlus"
    assertTrue(text:find("sim: active=true " .. want .. " members=4", 1, true) ~= nil, text)
    -- WoW Forever's pool is your own gear (modules/SimPool.lua, Forever port design §4.4).
    local source = T.forever and "source=fallback" or "source=journal"
    assertTrue(text:find("sim: pool size=", 1, true) ~= nil and text:find(source, 1, true) ~= nil)
    local timeline = T.forever and "step=1/18 next=lockdownOn" or "step=1/11 next=pull"
    assertTrue(text:find("sim: timeline " .. timeline .. " ready=true playing=false", 1, true) ~= nil, text)
    assertTrue(text:find("sim: sendsPrinted=0", 1, true) ~= nil)
end)

test("sim debug: the SIM tag logs every injected event and every step", function()
    local NS = addon()
    NS.State.debug = true
    slash(NS, "sim start dungeon")
    slash(NS, "sim step")
    local log = table.concat(NS.DebugLog.buffer, "\n")
    assertTrue(log:find("[SIM] event ENCOUNTER_START", 1, true) ~= nil, "the injected event")
    local steps = T.forever and 18 or 15   -- WoW Forever's bosses each drop a roll too (DW-FP17)
    assertTrue(log:find(("[SIM] timeline step 1/%d: pull"):format(steps), 1, true) ~= nil, "the step")
end)

-- ---------------------------------------------------------------------------------------------
-- End to end (spec §7): a key and a raid, through the real engine
-- ---------------------------------------------------------------------------------------------

local function firstWhere(list, fn)
    for _, rec in ipairs(list) do
        if fn(rec) then return rec end
    end
    return nil
end

local function lastWhere(list, fn)
    for i = #list, 1, -1 do
        if fn(list[i]) then return list[i] end
    end
    return nil
end

test("sim e2e key: parsed drops, both verdicts, the ask held in the lockdown and flushed, countdowns, a trade", function()
    local NS, m = addon()
    local hits = NS.LootParser.Stats().hits
    -- The run's pace is pinned, not the default: the loot lines and the ask below take a second
    -- between the loot step and the lockdown lifting, which a one-second default (2026-10-23) would
    -- leave no room for.
    slash(NS, "set sim.stepDelay 2")
    slash(NS, "sim start key")
    assertEqual(NS.Situations.Current(), "mythicPlus")
    m.advance(0)   -- the typed start plays on its own (LibKa0s v1.76.0): its first step, the key's start
    assertTrue(NS.Compat.ChallengeModeActive(), "the run started")
    playUntil(NS, m, "lockdownOff")
    -- The completion's loot burst has landed, the chat lockdown still holds.
    assertTrue(NS.LootParser.Stats().hits > hits, "the written lines went through the parser")
    local member = NS.SimRoster.Get()[1]
    slash(NS, "sim loot 1 " .. member.name)
    slash(NS, "sim loot 1 me")
    m.advance(0.5)
    local theirs = firstWhere(drops(NS), function(r) return not r.isMine end)
    -- The newest of your drops: a trade settles the newest open drop of its item, and the burst may
    -- hold two of one item, depending on the session's seed (the client clock at the start).
    local mine = lastWhere(drops(NS), function(r) return r.isMine end)
    assertTrue(theirs ~= nil and mine ~= nil)
    for _, rec in ipairs(drops(NS)) do assertTrue(rec.sim, "every drop is the simulation's") end
    assertEqual(NS.Asks.Request("ask", theirs.looter.fullName or member.fullName, theirs.id), "queued",
        "held in the lockdown")
    m.advance(0.5)
    assertTrue(NS.Restrictions.ActiveSet().chatLockdown)
    playUntil(NS, m, nil)
    m.advance(5)
    -- The kernel's verdicts: yours on every drop, the looter's after the simulated inspect.
    theirs = NS.LootFeed.Get(theirs.id)
    assertTrue(theirs.me ~= nil, "your verdict")
    assertTrue(theirs.them ~= nil, "the looter's verdict, after the simulated inspect")
    assertTrue(printed(m, "[sim] WHISPER to ") >= 1, "the queued ask flushed once the lockdown lifted")
    -- Your own drop's countdown, read by the trade timer from the simulated bag.
    local timer = NS.TradeTimer.ForDrop(mine.id)
    assertTrue(timer ~= nil and not timer.expired, "your drop counts down")
    -- A simulated trade lands in the session's log, never in saved history.
    slash(NS, "sim trade " .. mine.id)
    assertEqual(NS.History.OutcomeOf(mine.id), "tradedAway")
    assertTrue(#NS.SimHost.HistoryLog().groups > 0)
    assertEqual(savedHistory(NS), 0, "DB.global.history untouched")
    assertEqual(#m.chatSent, 0, "the real chat sender was never called")
    assertEqual(#m.inspect.notified, 0, "no real inspect")
    assertEqual(#m.tradeCalls, 0, "no real trade")
    slash(NS, "sim stop")
    assertEqual(#drops(NS), 0)
    assertEqual(savedHistory(NS), 0)
end, T.RETAIL_ONLY)

-- A saved table as one string, keys sorted, so two reads compare byte for byte. Functions and
-- userdata are named by type (a SavedVariables file holds neither).
local function serialize(v, seen)
    local t = type(v)
    if t == "string" then return ("%q"):format(v) end
    if t ~= "table" then return t == "function" and "<function>" or tostring(v) end
    seen = seen or {}
    if seen[v] then return "<cycle>" end
    seen[v] = true
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
        local ta, tb = type(a), type(b)
        if ta ~= tb then return ta < tb end
        if ta == "number" or ta == "string" then return a < b end
        return tostring(a) < tostring(b)
    end)
    local out = {}
    for _, k in ipairs(keys) do out[#out + 1] = "[" .. serialize(k, seen) .. "]=" .. serialize(v[k], seen) end
    seen[v] = nil
    return "{" .. table.concat(out, ",") .. "}"
end

-- red under: any write a simulated event reaches in the addon's SavedVariables (preview-mode, *The
-- in-game simulator*: a simulation writes nothing to SavedVariables; the Sim host contract's H4;
-- modules/History.lua writing H.Store() in place of the session log is the known one; TS-4 of
-- docs/test-sim/2026-12-09/)
test("sim e2e: a whole session leaves DropWatcherDB and DropWatcherPerfDB byte-identical", function()
    local NS, m = addon()
    slash(NS, "set sim.stepDelay 2")
    -- The session's own login-time work settles first, as it has in game long before a simulation:
    -- the login's PLAYER_ENTERING_WORLD arms the deferred login prune, which normalizes the account's
    -- history log (modules/HistoryRetention.lua). Without it the simulated join's PLAYER_ENTERING_WORLD
    -- would be the first the headless session hears, and the prune would run mid-simulation.
    m.__fire("PLAYER_ENTERING_WORLD", true, false)
    m.advance(NS.HistoryRetention.CLEANUP_DELAY + 1)
    local before = serialize(_G.DropWatcherDB) .. "\n" .. serialize(_G.DropWatcherPerfDB)
    assertTrue(_G.DropWatcherDB ~= nil, "the saved table is live")
    slash(NS, T.forever and "sim start dungeon" or "sim start key")
    assertTrue(NS.Sim:IsActive(), "the session started")
    m.advance(0)
    playUntil(NS, m, nil)
    m.advance(5)
    local member = NS.SimRoster.Get()[1]
    slash(NS, "sim loot 1 " .. member.name)
    slash(NS, "sim loot 1 me")
    m.advance(1)
    local mine = lastWhere(drops(NS), function(r) return r.isMine end)
    assertTrue(mine ~= nil, "a drop of yours to trade")
    slash(NS, "sim trade " .. mine.id)
    slash(NS, "sim roll")
    m.advance(30)
    assertTrue(#NS.SimHost.HistoryLog().groups > 0, "the session's own log was written")
    slash(NS, "sim stop")
    assertFalse(NS.Sim:IsActive())
    local after = serialize(_G.DropWatcherDB) .. "\n" .. serialize(_G.DropWatcherPerfDB)
    assertEqual(after, before, "nothing the simulation did reached SavedVariables")
end)

test("sim e2e raid: a large roster, auto-ask after its delay, a trade received, nothing sent or saved", function()
    local NS, m = addon()
    assertTrue(NS.SchemaRuntime.Set("messages.autoAsk.enabled", true))
    -- The members wear better rings than the heroic drops, so a drop is an upgrade for you and
    -- likely tradeable from them: the auto-ask's case.
    NS.SimScenario.Start("raid", 18, { band = { low = 25, high = 35 } })
    assertEqual(NS.Roster.Count(), 19, "you and eighteen members")
    assertEqual(NS.Asks.AnnounceChannel(), "RAID")
    NS.Sim:Run()
    playUntil(NS, m, "lockdownOff")
    assertTrue(#drops(NS) >= 5, "the first boss's burst")
    assertEqual(printed(m, "[sim] WHISPER"), 0, "nothing goes out in the lockdown")
    -- The second boss is pulled before the delay runs out: auto-ask holds through the encounter
    -- and asks once it is over.
    playUntil(NS, m, nil)
    m.advance(NS.AutoAsk.Config().delay + 2)
    local aa = NS.AutoAsk.Stats()
    if T.forever then   -- the boss drops bind on pickup: soulbound, so nothing to ask for (design §4.6)
        assertEqual(aa.scheduled, 0, "no auto-ask for a soulbound drop")
        assertEqual(printed(m, "[sim] WHISPER to "), 0)
    else
        assertTrue(aa.scheduled >= 1, "auto-ask scheduled")
        assertTrue(aa.prompted >= 1, "auto-ask prompted after its delay")
        assertEqual(printed(m, "[sim] WHISPER to "), 0, "nothing whispered without a click (DW-5)")
        for _, id in ipairs(NS.Toast.Stats().visible) do
            if NS.Toast.IsPrompt(id) then NS.Toast.Ask(id) end
        end
        assertTrue(printed(m, "[sim] WHISPER to ") >= 1, "the click: printed, not sent")
    end
    -- The newest such drop: a trade settles the newest open drop of its item from its partner.
    local rec = lastWhere(drops(NS), function(r) return not r.isMine and r.them ~= nil end)
    assertTrue(rec ~= nil, "a member's drop with the looter's verdict")
    slash(NS, "sim trade " .. rec.id)
    assertEqual(NS.History.OutcomeOf(rec.id), "received")
    assertEqual(NS.SimEvents.Status().kills, 2)
    assertEqual(savedHistory(NS), 0, "DB.global.history untouched")
    assertEqual(#m.chatSent, 0, "the real chat sender was never called")
    assertEqual(#m.tradeCalls, 0)
    slash(NS, "sim stop")
    assertEqual(NS.Roster.Count(), 1)
    assertEqual(NS.Situations.Current(), "solo")
end)

-- ── the loot-spec reminder at a scenario's join (docs/test-sim/2026-12-14 TS-3) ─────────────

-- The player plays Shadow (the client's third Priest spec) with loot spec "current" (0): no real
-- mismatch, so a line can only come from the session's answer.
local function playingShadow(m)
    local _, file = m.UnitClass("player")
    m.C_SpecializationInfo = nil
    m.GetSpecialization = function() return 3 end
    m.GetSpecializationInfo = function(i) return ({ 256, 257, 258 })[i], "Spec" end
    m.GetLootSpecialization = function() return 0 end
    m.C_CreatureInfo = { GetClassInfo = function(i) if i == 1 then return { classFile = file, classID = 5 } end end }
    m.GetNumClasses = function() return 1 end
    m.GetNumSpecializationsForClassID = function(id) if id == 5 then return 3 end end
    m.GetSpecializationInfoForClassID = function(id, i) if id == 5 then return ({ 256, 257, 258 })[i], "Spec" end end
end

test("sim e2e: each Retail run scenario's join reminds once, marked [sim]; key's start and world say nothing", function()
    -- red under: no LootSpecID provider on the seam (the live answer, 0, never reminds), or
    -- LootSpec's NS.Sim:IsActive() bail (modules/LootSpec.lua before TS-3)
    local want = T.forever and { { "dungeon", 0 }, { "raid", 0 }, { "world", 0 } }
        or { { "dungeon", 1 }, { "key", 1 }, { "raid", 1 }, { "lfr", 1 }, { "delve", 1 }, { "world", 0 } }
    for _, case in ipairs(want) do
        local name, n = case[1], case[2]
        local NS, m = addon()
        playingShadow(m)
        NS.db.profile.lootSpecReminder = true   -- on WoW Forever the row does not exist: still silent
        m.prints = {}
        slash(NS, "sim start " .. name)
        m.advance(NS.SimScenario.STEP_DELAY * (NS.SimScenario.Status().steps + 2) + 30)
        assertEqual(printed(m, "[sim] Your loot specialization is Discipline, but you are playing Shadow."), n,
            name .. ": the join's line")
        assertEqual(printed(m, "loot specialization"), n, name .. ": nothing more, a key's start included")
        slash(NS, "sim stop")
        assertEqual(NS.Compat.LootSpecID(), not T.forever and 0 or nil, name .. ": the real answer again")
        assertEqual(#NS.SimSeam:Unwrapped(), 0, "nothing escapes the seam")
    end
end)

-- ── the fade (TS2-3 of docs/test-sim/2026-12-16; LibKa0s#98, FF-2) ───────────────────────────

test("sim start: a scenario's join opens the window with a fade-in, under the sim strip", function()
    -- red under: the join's NS.ShowWindow reaching the window's bare Show (at full alpha at once)
    local NS, m = addon()
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    assertFalse(NS.Window.IsShown(), "closed to start")
    slash(NS, "sim start dungeon")
    assertTrue(NS.SimScenario.Status().ready, "the pool is ready and the group joined")
    local f = NS.Window.Frame()
    assertTrue(f:IsShown(), "the join opened it")
    assertTrue(NS.Window.IsShown(), "logically shown at once")
    assertEqual(f:GetAlpha(), 0, "the fade-in starts at 0")
    W.FadeStep(0.3)
    assertEqual(f:GetAlpha(), 1, "at rest at the Master opacity")
    assertTrue(f.simBanner ~= nil and f.simBanner:IsShown(), "the sim strip")
    NS.Sim:Stop("stop")
    W.FadeFinish()
    W.FadeMode(nil)
end)
