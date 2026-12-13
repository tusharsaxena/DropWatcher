-- tests/test_real_name.lua — test mode and the simulator never draw the player's real name or realm
-- (LibKa0s#138, RV-DW of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH; the owner's ruling of
-- 2026-12-13: the sample "you" keeps the player's real class and spec, only the name and realm are
-- the sample's). Wherever a test or sim fixture would name the player, it draws LibKa0s-Sim-1.0's
-- SampleYouAs(nil, <real classFile>, <real spec>) instead (NS.SampleYou, core/SimSetup.lua). The
-- "is this me" keys stay real: a drop's isMine and looter GUID, the recorder key (seenBy), the
-- roster's isPlayer, so `[YOU]` still lands on your own rows.
--
-- Each case installs the kit's real-name guard (test kit revision 75, Kit.guardRealName) on the fresh
-- mock BEFORE any source loads (tests/loader.lua's opts.mock), so every reader answers the sentinel
-- identity and every frame the addon builds is recorded; the case then fails on any recorded text
-- carrying the sentinel's name, surname or realm.

local T = _G.DW_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- An enabled addon whose mock carries the guard from the first file on. Answers NS, m, guard, snap.
-- tests/wow_mock.lua gives a decorated frame's regions their own SetText (decorateText), which takes
-- the place of the guard's recorder on them; so every object the mock builds is also kept here, and
-- `snap()` hands the guard each one's current text (`__text`), after every draw that matters.
local function guarded()
    local guard
    local made = {}
    local NS, _, m = T.enableAddon({ mock = function(mock)
        guard = T.guardRealName(mock)
        local stub = mock.__stubFrame
        mock.__stubFrame = function(...)
            local f = stub(...)
            made[#made + 1] = f
            return f
        end
    end })
    local function snap(where)
        for _, f in ipairs(made) do
            local t = rawget(f, "__text")
            if type(t) == "string" and t ~= "" then guard:note(where, t) end
        end
    end
    return NS, m, guard, snap
end

local function assertClean(guard, what)
    local leaks = guard:leaks()
    local lines = {}
    local seen = {}
    for _, l in ipairs(leaks) do
        local line = ("%s: %q (%s)"):format(tostring(l.where), tostring(l.text), tostring(l.found))
        if not seen[line] and #lines < 12 then seen[line], lines[#lines + 1] = true, line end
    end
    guard:restore()
    assertEqual(#leaks, 0, what .. " drew the player's real name or realm:\n  " .. table.concat(lines, "\n  "))
end

-- Every tab of the window in both layouts, its groups expanded.
local function drawEveryTab(NS, snap)
    for _, mode in ipairs({ "full", "compact" }) do
        NS.SetWindowMode(mode)
        for _, tab in ipairs({ "group", "history", "insights" }) do
            NS.Window.SelectTab(tab)
            for _, g in ipairs(NS.LootFeed.Groups("test")) do NS.State.windowGroup.collapsed[g.key] = false end
            NS.Window.Refresh()
            snap(mode .. " " .. tab)
        end
    end
end

test("real name: NS.SampleYou is the library's sample you with your real class, never your name", function()
    local NS, _, m = T.enableAddon()
    local want = m.LibStub("LibKa0s-Sim-1.0").SampleYou()
    local you = NS.SampleYou()
    assertEqual(you.name, want.name); assertEqual(you.realm, want.realm)
    local _, classFile = NS.Compat.UnitClass("player")
    assertEqual(you.classFile, classFile, "the real class (the owner's ruling)")
    local name = NS.SampleYouName()
    assertTrue(name ~= NS.Compat.UnitCharacterName("player"), "never the player's own name")
    if T.forever then
        assertEqual(name, want.name .. " " .. want.surname, "the whole name on WoW Forever")
    else
        assertEqual(name, want.name, "one name on Retail, your realm never named")
    end
end)

test("real name: without LibKa0s there is no sample you, so the callers fall back to the plain You label", function()
    local NS = T.enableAddon{ skip = T.loadAddon.libFiles }
    assertTrue(NS.SampleYou() == nil); assertTrue(NS.SampleYouName() == nil)
end)

test("real name: test mode's Drops, History and Insights tabs, full and compact, never draw the player's name", function()
    local NS, m, guard, snap = guarded()
    m.seedGearJournal()
    NS.SetTestMode(true)
    local mine = 0
    for _, d in ipairs(NS.LootFeed.Drops("test")) do
        if d.isMine then mine = mine + 1 end
    end
    assertTrue(mine > 0, "the samples still hold drops of yours (isMine is a key, kept)")
    drawEveryTab(NS, snap)
    NS.SetTestMode(false)
    assertClean(guard, "test mode")
end)

test("real name: test mode's message preview never names the player", function()
    local NS, m, guard = guarded()
    m.seedGearJournal()
    NS.SetTestMode(true)
    for _, spec in ipairs(NS.TestMode.PreviewSpecs()) do
        guard:note("preview looter", tostring(spec.looter and spec.looter.name))
    end
    NS.SetTestMode(false)
    for _, spec in ipairs(NS.TestMode.PreviewSpecs()) do
        guard:note("preview looter (worn gear)", tostring(spec.looter and spec.looter.name))
    end
    assertClean(guard, "the message preview")
end)

-- ── the simulator ───────────────────────────────────────────────────────────────────────────

local function link(id, ilvl)
    return ("|cnIQ4:|Hitem:%d::::::::90:::::%d|h[Item %d]|h|r"):format(id, ilvl or 0, id)
end

local function ring(ilvl)
    return { name = "Ring", quality = 4, ilvl = ilvl, equipLoc = "INVTYPE_FINGER", classID = 4,
        subClassID = 0, bindType = 1, stats = {} }
end

-- tests/test_sim_e2e.lua's journal: two dungeons and a raid, two rings per difficulty.
local function seedJournal(m)
    local j = m.journal
    j.tiers = { { dungeons = { { id = 101, name = "Ashen Vault" }, { id = 102, name = "Tidewell" } },
        raids = { { id = 201, name = "The Spire" } } } }
    local function add(inst, d, n)
        local id = inst * 1000 + d * 10 + n
        local l = link(id, 600)
        m.addItem(l, ring(600))
        return { itemID = id, link = l, encounterID = 2000 + n }
    end
    for _, inst in ipairs({ 101, 102 }) do
        j.loot[inst] = {}
        for _, d in ipairs({ 1, 2, 23, 8 }) do j.loot[inst][d] = { add(inst, d, 1), add(inst, d, 2) } end
    end
    j.loot[201] = {}
    for _, d in ipairs({ 17, 14, 15, 16 }) do j.loot[201][d] = { add(201, d, 1), add(201, d, 2) } end
end

local function simTabs(NS, snap, label)
    for _, mode in ipairs({ "full", "compact" }) do
        NS.SetWindowMode(mode)
        for _, tab in ipairs({ "group", "history", "insights" }) do
            NS.Window.SelectTab(tab)
            for _, g in ipairs(NS.LootFeed.Groups("live")) do NS.State.windowGroup.collapsed[g.key] = false end
            NS.Window.Refresh()
            snap(label .. " " .. mode .. " " .. tab)
        end
    end
end

for _, sc in ipairs({ { name = "dungeon" }, { name = "raid", size = 12 } }) do
    test(("real name: a simulated %s's Drops, History and Insights tabs never draw the player's name")
        :format(sc.name), function()
        local NS, m, guard, snap = guarded()
        m.addItem(link(100, 600), ring(600)); m.addItem(link(101, 600), ring(600))
        m.inventory.player[11], m.inventory.player[12] = link(100, 600), link(101, 600)
        m.INVTYPE_FINGER = "Finger"
        seedJournal(m)
        assertTrue(NS.SimScenario.Start(sc.name, sc.size, { seed = 1 }), sc.name)
        assertTrue(NS.Sim:Run(), sc.name)
        local st = NS.SimScenario.Status()
        m.advance(NS.SimScenario.STEP_DELAY * st.steps + 30)
        local mine = 0
        for _, d in ipairs(NS.LootFeed.Drops("live")) do
            if d.isMine then
                mine = mine + 1
                assertEqual(d.looter.guid, NS.Compat.UnitGUID("player"), "your drop keeps your GUID (a key)")
            end
        end
        assertTrue(mine > 0, sc.name .. ": the run holds drops of yours, isMine kept")
        simTabs(NS, snap, sc.name)
        NS.Sim:Stop("stop")
        assertClean(guard, "a simulated " .. sc.name)
    end)
end
