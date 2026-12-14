-- tests/test_loot_spec.lua — the loot-spec reminder (issue #7, DW-7; modules/LootSpec.lua): the
-- pure decision (current spec only: 0 never reminds, owner ruling 2026-12-13), the compat reads
-- (core/CompatClient.lua's PlayerSpecID and LootSpecID, nil on WoW Forever), and the edge: once per
-- run entry, opt-in, held through combat, a simulated entry reminding through the seam, marked
-- `[sim]` (docs/test-sim/2026-12-14 TS-3), and no row on Forever.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local SHADOW, DISC = 258, 256

-- ── pure ────────────────────────────────────────────────────────────────────────────────────

test("loot spec: Decide reminds only for a known loot spec other than the current one", function()
    local LS = T.newAddon().LootSpec
    assertTrue(LS.Decide(DISC, SHADOW), "another spec")
    assertFalse(LS.Decide(SHADOW, SHADOW), "the same spec")
    assertFalse(LS.Decide(0, SHADOW), "0 is the current spec")
    assertFalse(LS.Decide(nil, SHADOW)); assertFalse(LS.Decide(DISC, nil)); assertFalse(LS.Decide(DISC, 0))
    assertFalse(LS.Decide("256", SHADOW), "junk never reminds")
    assertFalse(LS.Decide(-1, SHADOW))
end)

test("loot spec: Message names both specs, or says it plainly when a name is missing", function()
    local LS = T.newAddon().LootSpec
    assertEqual(LS.Message(DISC, SHADOW), "Your loot specialization is Discipline, but you are playing Shadow.")
    assertEqual(LS.Message(999, SHADOW), "Your loot specialization is not the specialization you are playing.")
end)

-- ── the compat reads ────────────────────────────────────────────────────────────────────────

-- The mocked client's spec ladder: the globals, the namespaced rung when `namespaced`.
local function specs(m, current, loot, namespaced)
    m.GetSpecialization = function() return current and 1 or 0 end
    m.GetSpecializationInfo = function(i) if i == 1 then return current, "Spec" end end
    m.GetLootSpecialization = function() return loot end
    if namespaced then
        m.C_SpecializationInfo = m.C_SpecializationInfo or {}
        m.C_SpecializationInfo.GetSpecialization = function() return 1 end
        m.C_SpecializationInfo.GetSpecializationInfo = function(i) if i == 1 then return namespaced end end
    end
end

test("loot spec: PlayerSpecID and LootSpecID read the client on Retail, nil on Forever", function()
    local NS, _, m = T.newAddon()
    local Compat = NS.Compat
    specs(m, SHADOW, 0)
    if T.forever then
        assertNil(Compat.PlayerSpecID(), "one class-named pseudo spec: no reminder there")
        assertNil(Compat.LootSpecID(), "no loot specialization")
        return
    end
    assertEqual(Compat.PlayerSpecID(), SHADOW)
    assertEqual(Compat.LootSpecID(), 0, "0 is kept: the current spec")
    specs(m, SHADOW, DISC, 257)
    assertEqual(Compat.PlayerSpecID(), 257, "C_SpecializationInfo first")
    assertEqual(Compat.LootSpecID(), DISC)
    m.C_SpecializationInfo.GetSpecialization = function() error("boom") end
    assertNil(Compat.PlayerSpecID(), "a raise answers nil")
    m.C_SpecializationInfo.GetSpecialization, m.C_SpecializationInfo.GetSpecializationInfo = nil, nil
    specs(m, nil, DISC)
    assertNil(Compat.PlayerSpecID(), "no spec chosen")
    m.GetLootSpecialization = nil
    assertNil(Compat.LootSpecID(), "no API")
end)

-- ── the edge ────────────────────────────────────────────────────────────────────────────────

local HEROIC = { inInstance = true, instanceType = "party", difficultyID = 2, inGroup = true }
local KEYSTONE = { inInstance = true, instanceType = "party", difficultyID = 8, cm = true, inGroup = true }

local function place(m, p)
    m.__context.inInstance = p.inInstance or false
    m.__context.instanceType = p.instanceType or "none"
    m.__context.inGroup = p.inGroup or false
    m.__context.inRaid = p.inRaid or false
    m.instance.difficultyID = p.difficultyID or 0
    m.challengeModeActive = p.cm or false
end

local function reminders(m)
    local n = 0
    for _, line in ipairs(m.prints) do
        if line:find("loot specialization", 1, true) then n = n + 1 end
    end
    return n
end

-- An enabled instance in the open world, the reminder on, Shadow played with Discipline loot.
local function live(on)
    local NS, _, m = T.enableAddon()
    specs(m, SHADOW, DISC)
    place(m, {})
    m.__fire("PLAYER_ENTERING_WORLD")
    if on ~= false and NS.Constants.FEATURE.lootSpec then NS.db.profile.lootSpecReminder = true end
    m.prints = {}
    return NS, m
end

test("loot spec: the row is Retail's alone and off by default", function()
    local NS = T.enableAddon()
    local row
    for _, r in ipairs(NS.addon.Settings.Rows) do
        if r.path == "lootSpecReminder" then row = r end
    end
    if T.forever then
        assertNil(row, "no row on Forever")
        assertNil(NS.C.PROFILE.lootSpecReminder, "no default on Forever")
        return
    end
    assertTrue(row ~= nil, "a Retail row")
    assertEqual(row.default, false)
    assertEqual(row.page, "feed")
    assertFalse(NS.Setting("lootSpecReminder"))
end)

test("loot spec: entering a run reminds once, and only when it is on", function()
    local _, m = live(false)
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 0, "off by default")
    if T.forever then return end
    _, m = live()
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 1, "the entry reminds")
    assertEqual(m.prints[#m.prints]:match("Discipline, but you are playing Shadow") ~= nil, true)
    m.__fire("PLAYER_ENTERING_WORLD"); m.__fire("ZONE_CHANGED_NEW_AREA")
    place(m, KEYSTONE); m.__fire("CHALLENGE_MODE_START")
    assertEqual(reminders(m), 1, "latched for the instance: repeats and the key starting say nothing")
    place(m, { inGroup = true }); m.__fire("ZONE_CHANGED_NEW_AREA")
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 2, "leaving and coming back is a new entry")
end)

test("loot spec: loot spec 0 or the current spec says nothing", function()
    if T.forever then return end
    local _, m = live()
    specs(m, SHADOW, 0)
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 0, "0 is the current spec")
    place(m, {}); m.__fire("ZONE_CHANGED_NEW_AREA")
    specs(m, SHADOW, SHADOW)
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 0, "the same spec")
end)

test("loot spec: in combat the reminder waits for combat to end", function()
    if T.forever then return end
    local NS, m = live()
    m.__fire("PLAYER_REGEN_DISABLED")
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 0, "nothing in combat")
    assertTrue(NS.State.lootSpecDue, "held")
    m.__fire("PLAYER_REGEN_ENABLED")
    assertEqual(reminders(m), 1, "said once combat ends")
    m.__fire("PLAYER_REGEN_DISABLED"); m.__fire("PLAYER_REGEN_ENABLED")
    assertEqual(reminders(m), 1, "once")
end)

test("loot spec: leaving the run in combat drops a held reminder", function()
    if T.forever then return end
    local NS, m = live()
    m.__fire("PLAYER_REGEN_DISABLED")
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    place(m, {}); m.__fire("ZONE_CHANGED_NEW_AREA")
    assertNil(NS.State.lootSpecDue)
    m.__fire("PLAYER_REGEN_ENABLED")
    assertEqual(reminders(m), 0)
end)

-- Your class's specs as the client lists them (LibKa0s Role.SpecsForClass's reads): `ids` in order,
-- under the class the mock's player is.
local function classSpecs(m, ids)
    local _, file = m.UnitClass("player")
    m.C_CreatureInfo = { GetClassInfo = function(i) if i == 1 then return { classFile = file, classID = 5 } end end }
    m.GetNumClasses = function() return 1 end
    m.GetNumSpecializationsForClassID = function(id) if id == 5 then return #ids end end
    m.GetSpecializationInfoForClassID = function(id, i) if id == 5 then return ids[i], "Spec" .. i end end
end

test("loot spec: a simulated entry reminds once through the seam, marked [sim]", function()
    -- red under: LS.OnSituationChanged's NS.Sim:IsActive() bail (modules/LootSpec.lua before TS-3 of
    -- docs/test-sim/2026-12-14), and no LootSpecID provider on the seam (modules/SimWorld.lua)
    if T.forever then return end
    local NS, m = live()
    specs(m, SHADOW, 0)   -- the live client: loot spec "current", no mismatch
    classSpecs(m, { DISC, 257, SHADOW })
    local Sim = T.simBare(NS)
    assertTrue(Sim:Start({ scenario = "test", seed = 1 }))
    assertEqual(NS.Compat.LootSpecID(), DISC, "the session answers the first other spec of your class")
    NS.LootSpec.OnSituationChanged("dungeon", "solo")
    assertEqual(reminders(m), 1, "one line at the simulated entry")
    local line = m.prints[#m.prints]
    assertTrue(line:find("[sim] Your loot specialization is Discipline, but you are playing Shadow.", 1, true) ~= nil,
        "marked [sim], naming both specs: " .. line)
    NS.LootSpec.OnSituationChanged("key", "dungeon")
    assertEqual(reminders(m), 1, "run to run says nothing more")
    Sim:Stop()
    Sim:HidePanel()
    assertEqual(NS.Compat.LootSpecID(), 0, "your real loot specialization answers again, untouched")
    NS.LootSpec.OnSituationChanged("solo", "key"); NS.LootSpec.OnSituationChanged("dungeon", "solo")
    assertEqual(reminders(m), 1, "outside the simulation the live answer rules: no mismatch, no line")
end)

test("loot spec: a simulated entry with the row off, or no other spec to name, says nothing", function()
    if T.forever then return end
    local NS, m = live(false)
    specs(m, SHADOW, 0)
    classSpecs(m, { DISC, 257, SHADOW })
    local Sim = T.simBare(NS)
    assertTrue(Sim:Start({ scenario = "test", seed = 1 }))
    NS.LootSpec.OnSituationChanged("dungeon", "solo")
    assertEqual(reminders(m), 0, "the row off")
    NS.db.profile.lootSpecReminder = true
    classSpecs(m, { SHADOW })
    NS.LootSpec.OnSituationChanged("solo", "dungeon"); NS.LootSpec.OnSituationChanged("dungeon", "solo")
    assertEqual(NS.Compat.LootSpecID(), 0, "no other spec: the live answer")
    assertEqual(reminders(m), 0, "nothing to remind")
    Sim:Stop()
    Sim:HidePanel()
end)

-- ── secret answers (docs/test-sim/2026-12-14 TS-9; client-quirks, secret values) ────────────

test("loot spec: a secret spec or loot-spec answer reads nil and never reminds", function()
    -- red under: safeNumber handing back the raw value (no plainNumber): the spec read then compares
    -- a secret (`index <= 0`), which the kit's simulator traps
    if T.forever then return end
    local NS, m = live()
    m.issecretvalue = T.isSecret
    local Compat = NS.Compat
    m.C_SpecializationInfo = nil
    m.GetSpecialization = function() return T.secret(3) end
    m.GetSpecializationInfo = function() return T.secret(SHADOW), "Shadow" end
    m.GetLootSpecialization = function() return T.secret(DISC) end
    assertNil(Compat.PlayerSpecID(), "a secret spec index reads nil")
    assertNil(Compat.LootSpecID(), "a secret loot spec reads nil")
    m.GetSpecialization = function() return 3 end
    assertNil(Compat.PlayerSpecID(), "a secret spec id reads nil")
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 0, "no line from a secret answer")
    m.GetLootSpecialization = function() return DISC end
    m.GetSpecializationInfo = function() return SHADOW, "Shadow" end
    place(m, {}); m.__fire("ZONE_CHANGED_NEW_AREA")
    place(m, HEROIC); m.__fire("PLAYER_ENTERING_WORLD")
    assertEqual(reminders(m), 1, "plain answers remind again: the case can fail")
end)
