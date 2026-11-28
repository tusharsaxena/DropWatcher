-- tests/test_verdict_golden.lua — the golden verdict suite (Item Search split plan, task A1), Drop
-- Watcher's read half alone (audit-review fixes plan, task B5, review F-002): "my verdict on this
-- item" pinned end to end through this addon's own seams, over the plain-data table in
-- tests/fixtures/verdict_golden.lua (its header holds the shape).
--
-- Each case seeds the mock's client, reads the link through NS.ItemFacts.Get and judges it through
-- NS.LootFeed.JudgeMe, your gear from NS.Gear.Snapshot, the scorer from NS.Scoring.Scorer; it runs
-- on its own client's profile and is a declared skip on the other. The kernel's verdicts on plain
-- facts are LibKa0s-Verdict-1.0's, pinned by the library's own golden suite (testing-§8); what this
-- addon's views add over the kernel is pinned in tests/test_verdict_setup.lua.

local T = _G.DW_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local GOLDEN = dofile("tests/fixtures/verdict_golden.lua")
local PROFILE = T.forever and "forever" or "retail"

local function skipFor(client)
    if client == PROFILE then return nil end
    return ("pinned on the %s profile, where its client-gated module initializes (clients-§6)"):format(client)
end

-- ── the comparison ──────────────────────────────────────────────────────────────────────────

local function reasonKeys(res)
    local out = {}
    for i, r in ipairs(res.reasons or {}) do out[i] = r.key end
    return out
end

local function expectFields(got, want, label)
    for k, v in pairs(want or {}) do assertEqual(got[k], v, label .. "." .. k) end
end

local function check(res, expect, label)
    assertTrue(type(res) == "table", label .. ": a verdict")
    assertEqual(res.verdict, expect.verdict, label .. ": verdict")
    assertEqual(table.concat(reasonKeys(res), ","), table.concat(expect.reasonKeys or {}, ","), label .. ": reasons")
    expectFields(res, expect.fields, label)
    if expect.offSpec then
        assertTrue(type(res.offSpec) == "table", label .. ": an off-spec part")
        expectFields(res.offSpec, expect.offSpec, label .. ".offSpec")
    end
end

-- ── the cases ───────────────────────────────────────────────────────────────────────────────

-- A Pawn fake (test_scoring's shape): ready, an item's data for any link, the drop's upgrade list
-- `upgrades[link]` (nil: not read yet) and an item's value `values[scale][link]`.
local function installPawn(m, pawn)
    m.loadedAddons.Pawn = true
    m.PawnIsReady = function() return true end
    m.PawnGetItemData = function(l) return { link = l } end
    m.PawnIsItemAnUpgrade = function(data) return pawn.upgrades[data.link] end
    m.PawnFindScaleForSpec = function(classID, index) return "S" .. classID .. ":" .. index end
    m.PawnGetSingleValueFromItem = function(data, scale) return pawn.values[scale] and pawn.values[scale][data.link] end
end

-- The seed is split in three (who you are, what you carry, what the client knows) so no one
-- function carries every optional field's guard (the library's copy split the same way).
local function seedPlayer(m, s)
    m.__context.class, m.__context.classToken, m.__context.level = s.class, s.classFile, s.level
    if s.talents then m.seedTalents(s.specID, s.talents) else m.specID = s.specID end
end

local function seedItems(m, s)
    for l, d in pairs(s.items or {}) do
        local copy = {}
        for k, v in pairs(d) do copy[k] = v end
        m.addItem(l, copy)
    end
    for slot, l in pairs(s.worn or {}) do m.inventory.player[slot] = l end
    for bag, slots in pairs(s.bags or {}) do
        m.bags[bag] = { size = 16 }
        for slot, l in pairs(slots) do m.bags[bag][slot] = l end
    end
end

local function seedClient(m, s)
    for l, data in pairs(s.tooltips or {}) do m.tooltips.hyperlink[l] = data end
    if s.mounts then
        for id, mount in pairs(s.mounts.byItem or {}) do m.mounts.byItem[id] = mount end
        for mount, known in pairs(s.mounts.collected or {}) do m.mounts.collected[mount] = known end
    end
    if s.pawn then installPawn(m, s.pawn) end
end

local function seed(m, s)
    seedPlayer(m, s)
    seedItems(m, s)
    seedClient(m, s)
end

for _, case in ipairs(GOLDEN.me) do
    test("golden me: " .. case.name, function()
        local NS = T.enableAddon({ mock = function(m) seed(m, case.setup) end })
        for path, value in pairs(case.setup.settings or {}) do
            assertTrue(NS.SchemaRuntime.Set(path, value), case.name .. ": set " .. path)
        end
        NS.Gear.Refresh("test")
        local snap = NS.Gear.Snapshot()
        assertEqual(snap.classFile, case.setup.classFile, case.name .. ": the snapshot's class")
        local facts = NS.ItemFacts.Get(case.link)
        assertTrue(facts ~= nil, case.name .. ": the drop's facts read")
        check(NS.LootFeed.JudgeMe(facts, case.setup.forced), case.expect, case.name)
    end, skipFor(case.client))
end
