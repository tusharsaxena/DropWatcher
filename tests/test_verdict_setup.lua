-- tests/test_verdict_setup.lua — core/VerdictSetup.lua and core/VerdictViews.lua (Item Search split
-- plan, task C1): this addon on LibKa0s-Verdict-1.0. What is pinned is the host, not the engine
-- (the library's own suites pin the verdicts, the golden suite this addon's read of them): the one instance and its
-- client and the vendored minors it is built on; PlayerRole the one host read, every other the
-- library's at call time (tests/test_sim_e2e.lua pins the seam's cover of them); the instance's
-- events as NS.FEATURE_EVENTS rows read from the library's EventsFor that the simulator's replay
-- reaches; the gear change as GearChanged and the collection change as the feed's pass; the lazy
-- stand-up and the quiet first read; the stand-down; the client named on every kernel view (a
-- client the caller names kept) and the off-spec gate, C.FEATURE.offSpec, that alone decides whether
-- a candidate's offSpecGear reaches the kernel (audit-review fixes plan, task B5); the scorer from the
-- settings; the Comparison rows; and the library-absent stand-in's surface.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local INT, CRIT, HASTE = "ITEM_MOD_INTELLECT_SHORT", "ITEM_MOD_CRIT_RATING_SHORT", "ITEM_MOD_HASTE_RATING_SHORT"

local function link(id) return ("|cnIQ4:|Hitem:%d::::::::90:::::|h[Item %d]|h|r"):format(id, id) end

local function ring(ilvl, stats)
    return { name = "Ring", quality = 4, ilvl = ilvl, equipLoc = "INVTYPE_FINGER", classID = 4, subClassID = 0,
        bindType = 1, stats = stats or {} }
end

-- Counts GearChanged on a receiver of its own.
local function listen(NS)
    local seen = { n = 0 }
    NS.Bus:NewTarget():RegisterMessage(NS.MSG.GEAR_CHANGED, function() seen.n = seen.n + 1 end)
    return seen
end

-- ── the instance and its host ────────────────────────────────────────────────────────────────

test("verdict setup: one instance of the library's major, on this client", function()
    local NS, m = T.newAddon()
    -- red under: a host that names no client, or the stand-in on a live load
    assertTrue(NS.Verdict == m.LibStub("LibKa0s-Verdict-1.0"), "NS.Verdict is the major")
    assertEqual(NS.VerdictEngine:Client(), NS.Compat.ClientKey())
    assertEqual(NS.ClassData.ClientKey(), NS.Compat.ClientKey(), "the class list in force is the client's")
    assertTrue(NS.ClassData.SPECS == NS.Verdict.ClassData.ForClient(NS.Compat.ClientKey()).SPECS)
end)

test("verdict setup: the vendored minors this host is built on: Verdict 6, Sim 9", function()
    local _, m = T.newAddon()
    -- Verdict 3: v.R's forwarders and the lazy stand-up; Sim 6: Sim:Cover (LibKa0s v1.120.0). Verdict 4
    -- and Sim 7 (LibKa0s v1.129.0) keep both: Verdict 4 renames unread receivers only (LKA-7), and
    -- Sim 7 adds the opt-in panel.onShown and panel.close fields. Sim 8 (LibKa0s v1.130.0, LG-02)
    -- adds `panel.close = "session"` beside the booleans and moves no member. Sim 9 (LibKa0s v1.132.0,
    -- LibKa0s#138) adds the lib-level sample "you" (SampleYou, SampleYouAs) and moves no member.
    -- Verdict 5 (LibKa0s v1.148.0, LK-26) adds the opt-in questItem kind; without `questItems` in the
    -- host table every answer is Verdict 4's. Verdict 6 (LibKa0s v1.149.0, LK-175) asks the host's
    -- `debugEnabled` before it builds a debug line; VerdictFacts 3 (LK-27) no longer takes a tradeable
    -- quest item for a tier token on its class line alone.
    -- red under: a re-vendor that moves either without this host's follow-through
    assertEqual(m.LibStub("LibKa0s-Verdict-1.0").MODULES.Verdict, 6)
    assertEqual(m.LibStub("LibKa0s-Verdict-1.0").MODULES.VerdictFacts, 3)
    assertEqual(m.LibStub("LibKa0s-Sim-1.0").MODULES.Sim, 9)
end)

test("verdict setup: the host names PlayerRole alone; every other read is the library's, at the call", function()
    local NS = T.newAddon()
    local R, reads = NS.VerdictEngine.R, NS.VerdictEngine.host.reads
    local names = {}
    for name in pairs(reads) do names[#names + 1] = name end
    -- red under: a host handing every NS.Compat member over (a same-named copy shadowing the library)
    assertEqual(table.concat(names, ","), "PlayerRole", "the one read the host answers itself")
    assertTrue(reads.PlayerRole == NS.Compat.PlayerRole, "NS.Compat's, the seam-wrapped member")
    -- Answers, not identities: from Verdict minor 3 a member of v.R is a forwarder, never rawequal
    -- to the host's or the library's function (LibKa0s v1.120.0, docs/releasing.md step 8).
    assertEqual(R.PlayerRole(), NS.Compat.PlayerRole(), "this addon's own role read (its role override)")
    local lib, mark = NS.Verdict.Reads, {}
    local was = lib.InventoryItemLink
    lib.InventoryItemLink = function() return mark end
    local ok, got = pcall(R.InventoryItemLink, "player", 11)
    lib.InventoryItemLink = was
    assertTrue(ok and got == mark, "the library's read, looked up at each call")
end)

-- LK-175 (LibKa0s#175): the engine asks host.debugEnabled before it formats a line.
test("verdict setup: no verdict debug line is built while logging is off", function()
    local NS, _, m = T.enableAddon()
    NS.ArmSkinPicker(false)
    local v, built, said = NS.VerdictEngine, 0, 0
    -- What Debug formats: `fmt:format(...)`, so a table with the method counts every line built.
    local fmt = { format = function() built = built + 1; return "a line" end }
    local sink = v.host.debug
    v.host.debug = function(...) said = said + 1; return sink(...) end
    local function changeRing(id, ilvl)
        m.addItem(link(id), ring(ilvl)); m.inventory.player[11] = link(id)
        m.__fire("PLAYER_EQUIPMENT_CHANGED", 11, false)
        m.advance(NS.Gear.THROTTLE)
    end
    -- red under: a host without debugEnabled (the line is built, then dropped by NS.Debug's own gate)
    NS.State.debug = false
    v:Debug("GEAR", fmt, 1); v:DebugOnce("k", "GEAR", fmt, 1); changeRing(100, 600)
    assertEqual(built, 0, "nothing formatted"); assertEqual(said, 0, "and nothing handed over, a gear change's line included")
    NS.State.debug = true
    v:Debug("GEAR", fmt, 1); assertEqual(built, 1, "logging on: built")
    v:DebugOnce("k", "GEAR", fmt, 1); assertEqual(built, 2, "the once line was not counted as said while off")
    local before = said
    changeRing(101, 620)
    assertTrue(said > before, "a gear change's own line is handed over")
    NS.State.debug = false
end)

test("verdict setup: the instance's events are NS.FEATURE_EVENTS rows, the replay reaches them", function()
    local NS = T.enableAddon()
    local rows = {}
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        if row[2] == "OnVerdictEvent" then rows[row[1]] = row end
    end
    for _, event in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "SPELL_TEXT_UPDATE",
        "NEW_MOUNT_ADDED", "SKILL_LINES_CHANGED" }) do
        assertTrue(rows[event] ~= nil, event .. " is a row")
    end
    local names = {}
    for _, name in ipairs(NS.FeatureEventNames()) do names[name] = true end
    assertEqual(names.PLAYER_SPECIALIZATION_CHANGED == true, not T.forever, "Retail's spec event alone")
    assertEqual(names.CHARACTER_POINTS_CHANGED == true, T.forever == true, "Forever's talent event alone")
    -- red under: an instance registering its events past NS.FEATURE_EVENTS (the replay misses them)
    assertFalse(NS.Gear.IsScheduled())
    assertTrue(NS.DeliverEvent("PLAYER_EQUIPMENT_CHANGED", 1, false) >= 1)
    assertTrue(NS.Gear.IsScheduled(), "the replayed event armed the engine's rebuild")
end)

test("verdict setup: every event the instance registers has its row on this client, and no row is dead", function()
    local NS = T.enableAddon()
    local client = NS.Compat.ClientKey()
    local rows = {}
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        local serves = row.clients == nil
        for _, c in ipairs(row.clients or {}) do serves = serves or c == client end
        if row[2] == "OnVerdictEvent" and serves then rows[row[1]] = true end
    end
    local registered = NS.VerdictEngine.__registered
    assertTrue(type(registered) == "table" and #registered > 0, "the instance stood up and registered")
    local seen = {}
    for _, event in ipairs(registered) do
        seen[event] = true
        -- red under: a library minor adding an event (lib.__events) the hand-kept list lacks
        assertTrue(rows[event], event .. " is registered by the instance but has no row on " .. client)
    end
    for event in pairs(rows) do
        assertTrue(seen[event], event .. " has a row on " .. client .. " but the instance does not listen to it")
    end
end)

-- The rows' clients tag, as a set key: "both" for a row with none.
local function tagOf(row)
    if row.clients == nil then return "both" end
    local tags = {}
    for _, c in ipairs(row.clients) do tags[#tags + 1] = c end
    table.sort(tags)
    return table.concat(tags, ",")
end

test("verdict setup: the rows are the library's EventsFor of both clients, tagged by the set they are in", function()
    local NS = T.newAddon()
    local want = {}
    for _, client in ipairs({ "retail", "forever" }) do
        for _, event in ipairs(NS.Verdict.EventsFor(client)) do
            want[event] = want[event] and "both" or client
        end
    end
    local got, n = {}, 0
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        if row[2] == "OnVerdictEvent" then
            assertNil(got[row[1]], row[1] .. " has one row")
            got[row[1]], n = tagOf(row), n + 1
        end
    end
    -- red under: a hand-kept list (an event a later library minor adds has no row)
    for event, tag in pairs(want) do
        assertEqual(got[event], tag, event .. "'s row")
    end
    for event in pairs(got) do assertTrue(want[event] ~= nil, event .. " is no client's event") end
    assertTrue(n > 0, "the instance's events have rows")
end)

test("verdict setup: without the library the stand-in's EventsFor answers nothing, so no row is dead", function()
    local NS = T.newAddon{ skip = T.loadAddon.libFiles }
    -- red under: rows built from a list the stand-in's instance never registers
    assertEqual(type(NS.Verdict.EventsFor), "function", "the stand-in carries EventsFor")
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        assertTrue(row[2] ~= "OnVerdictEvent", row[1] .. " is a row no instance listens to")
    end
end)

test("verdict setup: the first read is lazy and quiet, a later change sends GearChanged", function()
    local NS, _, m = T.enableAddon()
    NS.ArmSkinPicker(false)
    local seen = listen(NS)
    assertNil(NS.State.gear, "nothing seen before something asks")
    m.addItem(link(100), ring(600)); m.inventory.player[11] = link(100)
    -- red under: the stand-up's read at OnEnable kept as the snapshot (the ring worn after it unseen)
    assertEqual(NS.Gear.Snapshot().equipped[11].link, link(100), "the first ask reads the client now")
    assertEqual(seen.n, 0, "the first read announces nothing")
    assertTrue(NS.State.gear ~= nil, "the mirror holds what was seen")
    m.addItem(link(101), ring(620)); m.inventory.player[11] = link(101)
    m.__fire("PLAYER_EQUIPMENT_CHANGED", 11, false)
    m.advance(NS.Gear.THROTTLE)
    assertEqual(seen.n, 1, "the engine's gear change is GearChanged")
    assertEqual(NS.State.gear.equipped[11].link, link(101))
end)

test("verdict setup: OnEnable stands the instance up lazily; the latch's stand-up reads at once", function()
    local NS = T.bootAddon()
    local got = {}
    local standUp = NS.VerdictEngine.StandUp
    NS.VerdictEngine.StandUp = function(self, opts)
        got[#got + 1] = opts == nil and "plain" or (type(opts) == "table" and opts.lazy == true and "lazy") or "other"
        return standUp(self, opts)
    end
    NS.addon:OnEnable()
    -- red under: a host standing up with a plain StandUp() and a provisional re-read of its own
    assertEqual(got[1], "lazy", "OnEnable's stand-up is the library's lazy one")
    NS.VerdictStandUp()
    assertEqual(got[#got], "plain", "the latch's stand-up reads and announces")
    assertNil(NS.VerdictFresh, "no provisional re-read is left on the host")
end)

test("verdict setup: a gear event before the first ask reads the client and announces", function()
    local NS, _, m = T.enableAddon()
    NS.ArmSkinPicker(false)
    local seen = listen(NS)
    m.addItem(link(100), ring(600)); m.inventory.player[11] = link(100)
    m.__fire("PLAYER_EQUIPMENT_CHANGED", 11, false)
    m.advance(NS.Gear.THROTTLE)
    assertEqual(seen.n, 1, "the rebuild before any ask is GearChanged")
    assertEqual(NS.State.gear.equipped[11].link, link(100))
    assertEqual(NS.Gear.Snapshot().equipped[11].link, link(100), "the ask keeps that snapshot")
    assertEqual(seen.n, 1, "and announces nothing more")
end)

test("verdict setup: a stand-up that throws at OnEnable keeps the settings category and its message", function()
    local NS, _, m = T.bootAddon()
    local registered = false
    local register = NS.addon.Settings.Register
    NS.addon.Settings.Register = function(...) registered = true; return register(...) end
    NS.VerdictEngine.StandUp = function() error("verdict boom") end
    local ok, err = pcall(NS.addon.OnEnable, NS.addon)
    -- red under: the engine stood up ahead of the category (a throw there costs the settings panel)
    assertFalse(ok, "the stand-up's error still reaches the client")
    assertTrue(registered, "the settings category registered before the engine stood up")
    assertTrue(tostring(err):find("verdict boom", 1, true) ~= nil, "the message is kept")
    NS.VerdictEngine.StandUp = nil
    local seen = listen(NS)
    m.addItem(link(100), ring(600)); m.inventory.player[11] = link(100)
    NS.VerdictStandUp()
    -- red under: a stand-up that stays quiet after a throw (no gear change is ever announced again)
    assertEqual(seen.n, 1, "a later stand-up announces its read")
end)

test("verdict setup: the stand-down stands the instance down and drops the mirror; the stand-up returns", function()
    local NS = T.enableAddon()
    NS.ArmSkinPicker(false)
    NS.Gear.Snapshot()
    NS.addon:OnSlashCommand("disable")
    assertTrue(NS.VerdictEngine:IsStoodDown())
    assertNil(NS.State.gear)
    NS.addon:OnSlashCommand("enable")
    assertFalse(NS.VerdictEngine:IsStoodDown())
end)

test("verdict setup: the gear rebuild is timed while a capture is on, through the harness itself", function()
    local NS = T.enableAddon()
    local noted = {}
    NS.Perf.Note = function(key) noted[#noted + 1] = key end
    NS.Perf.on = false
    NS.Gear.Refresh("test")
    assertEqual(#noted, 0, "no note while the capture is off")
    NS.Perf.on = true
    NS.Gear.Refresh("test")
    NS.Perf.on = false
    assertEqual(noted[1], "gear.rebuild", "the rebuild noted while it is on")
    -- red under: a proxy whose `on` is a metatable lookup (a function call on every dormant bracket)
    assertTrue(NS.VerdictEngine.host.perf == NS.Perf, "the host's perf is NS.Perf, `on` a plain field")
end)

test("verdict setup: the engine's collection change runs the feed's pass", function()
    local NS = T.newAddon()
    local ran = 0
    NS.CollectFeed.OnCollectionsChanged = function() ran = ran + 1 end
    NS.VerdictEngine.host.onChange("collection")
    assertEqual(ran, 1)
end)

-- ── the views name the client ───────────────────────────────────────────────────────────────

test("verdict views: every kernel call names the client in force, and the caller's opts stay unwritten", function()
    local NS = T.newAddon()
    local V, got = NS.Verdict, {}
    local evaluate, equip = V.Evaluate, V.Equippability
    V.Evaluate = function(f, c, o) got.eval = o.client; return evaluate(f, c, o) end
    V.Equippability = function(f, c, client) got.equip = client; return equip(f, c, client) end
    local opts = { sidegradeBand = 1 }
    NS.Evaluate.Evaluate({}, {}, opts)
    NS.Evaluate.Equippability({}, {})
    -- red under: a view that leaves the client out (the library reads none as Retail's, no off-spec)
    assertEqual(got.eval, NS.Compat.ClientKey()); assertEqual(got.equip, NS.Compat.ClientKey())
    assertNil(opts.client, "a fresh table is handed on")
    NS.ClassData.Install(NS.ClassData.LISTS.forever)
    NS.Evaluate.Evaluate({}, {}, {})
    assertEqual(got.eval, "forever", "the installed list's client")
end)

-- Runs `fn` with each of `stubs` ({ table, key, function }) standing in, every one put back after.
local function withStubs(stubs, fn)
    local was = {}
    for i, s in ipairs(stubs) do was[i] = s[1][s[2]]; s[1][s[2]] = s[3] end
    local ok, err = pcall(fn)
    for i, s in ipairs(stubs) do s[1][s[2]] = was[i] end
    if not ok then error(err, 0) end
end

test("verdict views: a client the caller names is kept; the off-spec and tier-token views name the one in force", function()
    local NS = T.newAddon()
    local V, got = NS.Verdict, {}
    local here = NS.Compat.ClientKey()
    local other = here == "forever" and "retail" or "forever"
    withStubs({
        { V, "Evaluate", function(_, _, o) got.eval = o.client end },
        { V.OffSpec, "Who", function(_, _, client) got.who = client end },
        { V.OffSpec, "WornGear", function(_, _, client) got.worn = client end },
        { V.TierTokens, "Fold", function(_, _, o) got.fold = o.client end },
    }, function()
        NS.Evaluate.Evaluate({}, {}, { client = other })
        NS.OffSpec.Who("WARRIOR", 71)
        NS.OffSpec.WornGear({}, {})
        NS.TierTokens.Fold({}, {}, nil, function() end)
    end)
    -- red under: withClient overwriting a named client, or an off-spec / tier-token view that names none
    assertEqual(got.eval, other, "the caller's client is kept")
    assertEqual(got.who, here, "OffSpec.Who names the client in force")
    assertEqual(got.worn, here, "OffSpec.WornGear names the client in force")
    assertEqual(got.fold, here, "TierTokens.Fold names the client in force, from no opts")
end)

test("verdict views: the off-spec gate is C.FEATURE.offSpec; offSpecGear reaches the kernel on Retail alone", function()
    local NS = T.newAddon()
    local open = NS.Constants.FEATURE.offSpec == true
    assertEqual(open, NS.Compat.ClientKey() == "retail", "the feature is Retail's (clients-§4)")
    local gear = function() return nil end
    local cand = { classFile = "PALADIN", specID = 66, gear = {}, offSpecGear = gear }
    local seen = {}
    withStubs({ { NS.Verdict, "Evaluate", function(_, c) seen[#seen + 1] = c end } }, function()
        for _, key in ipairs({ "retail", "forever" }) do
            NS.ClassData.Install(NS.ClassData.LISTS[key])
            NS.Evaluate.Evaluate({}, cand, {})
        end
    end)
    -- red under: a gate read from the class list in force (Retail's spec model on the forever
    -- profile would judge off-spec), a gate that strips on Retail, or one that writes the caller's
    -- candidate
    for i, key in ipairs({ "retail", "forever" }) do
        local label = "with " .. key .. "'s list in force"
        if open then
            assertTrue(seen[i] == cand, label .. ": the candidate handed on as given")
        else
            assertTrue(seen[i] ~= cand, label .. ": a copy handed on")
            assertNil(seen[i].offSpecGear, label .. ": no off-spec gear reaches the kernel")
            assertEqual(seen[i].specID, 66, label .. ": every other field kept")
        end
    end
    assertTrue(cand.offSpecGear == gear, "the caller's candidate is unwritten")
end)

test("verdict views: the gate hands on a candidate with no offSpecGear, or none at all, as given", function()
    local NS = T.newAddon()
    local cand, seen = { classFile = "WARRIOR", specID = 71, gear = {} }, {}
    withStubs({ { NS.Verdict, "Evaluate", function(_, c) seen[#seen + 1] = { c } end } }, function()
        NS.Evaluate.Evaluate({}, cand, {})
        NS.Evaluate.Evaluate({}, nil, {})
    end)
    -- red under: a gate that copies every candidate, or indexes a missing one
    assertTrue(seen[1][1] == cand, "no off-spec gear: the same table")
    assertNil(seen[2][1], "no candidate: none")
end)

-- ── the scorer from the settings (moved from test_scoring) ──────────────────────────────────

test("verdict setup: InUse and Scorer follow the settings and whether Pawn is initialized", function()
    local NS, _, m = T.enableAddon()
    T.retailList(NS)   -- weights keyed by Retail's specID
    local S, Set = NS.Scoring, NS.SchemaRuntime.Set
    assertEqual(S.InUse(NS.LootFeed.VerdictConfig()), "none")
    assertNil(S.Scorer(NS.LootFeed.VerdictConfig()), "no Pawn and no weights: item level alone")
    Set("comparison.weights", { [250] = { [INT] = 1 } })
    assertEqual(S.InUse(NS.LootFeed.VerdictConfig()), "weights")
    m.loadedAddons.Pawn = true
    -- red under: an InUse that counts a loaded Pawn
    assertEqual(S.InUse(NS.LootFeed.VerdictConfig()), "weights", "loaded but not initialized: your weights")
    Set("comparison.scorer", "pawn")
    assertEqual(S.InUse(NS.LootFeed.VerdictConfig()), "none", "pawn asked for, not initialized: item level alone")
    m.PawnIsReady = function() return true end
    assertEqual(S.InUse(NS.LootFeed.VerdictConfig()), "pawn")
    Set("comparison.scorer", "none")
    assertNil(S.Scorer(NS.LootFeed.VerdictConfig()))
    m.loadedAddons.Pawn, m.PawnIsReady = nil, nil
end)

test("verdict setup: the feed judges your drop with your weights once they are set", function()
    local NS, _, m = T.enableAddon({ mock = function(m)
        m.__context.inInstance, m.__context.instanceType = true, "party"
        m.instance = { name = "The Rookery", difficultyID = 2 }
    end })
    m.addItem(link(100), ring(600, { [CRIT] = 100 }))
    m.addItem(link(101), ring(600, { [CRIT] = 100 }))
    m.inventory.player[11], m.inventory.player[12] = link(100), link(101)
    if T.forever then m.seedTalents(1487, { { name = "Arcane", spent = 31 } }) end
    local key = T.forever and "MAGE:1" or 250
    NS.Gear.Refresh("test")
    NS.SchemaRuntime.Set("comparison.weights", { [key] = { [CRIT] = 1, [HASTE] = 0.5 } })
    m.addItem(link(300), ring(610, { [HASTE] = 100 }))
    NS.LootFeed.Add(link(300))
    local rec = NS.LootFeed.Drops()[1]
    assertEqual(rec.me.scoreDelta, -50)
    -- Retail: item level up, score down, a sidegrade; Forever: score first, a downgrade.
    assertEqual(rec.me.verdict, T.forever and "downgrade" or "sidegrade")
end)

-- ── the Comparison rows ─────────────────────────────────────────────────────────────────────

test("verdict setup: the Comparison rows are the library's six, their defaults the profile's", function()
    local NS = T.newAddon()
    local P = NS.C.PROFILE.comparison
    for _, key in ipairs(NS.Verdict.Settings.KEYS) do
        local row = NS.SchemaRuntime.FindRow("comparison." .. key)
        assertTrue(row ~= nil, key .. " is a row")
        assertTrue(row.default == P[key], key .. ": the default is defaults/Profile.lua's")
    end
    local d = NS.Verdict.Settings.DEFAULTS
    assertEqual(P.scorer, d.scorer); assertEqual(P.sidegradeBand, d.sidegradeBand)
    assertEqual(P.compareOwned, d.compareOwned); assertEqual(P.heirloomProtect, d.heirloomProtect)
end)

-- ── the library-absent stand-in ─────────────────────────────────────────────────────────────

-- The instance's hooks for the library's own secondary files: this addon calls none of them
-- (`grep -rn "VerdictEngine:\(Changed\|Debug\|__debugSink\|PerfStart\|PerfNote\|Config\|ClassData\)" core modules
-- settings` finds no call site).
local HOOKS = { Changed = true, Debug = true, DebugOnce = true, __debugSink = true, PerfStart = true, PerfNote = true,
    Config = true, ClassData = true }

test("verdict setup: without the library the stand-in carries the instance's surface and judges unknown", function()
    local live = T.newAddon()
    local NS = T.newAddon{ skip = T.loadAddon.libFiles }
    assertTrue(NS.Verdict.MISSING == true, "the stand-in")
    for name in pairs(getmetatable(live.VerdictEngine).__index) do
        if not HOOKS[name] then
            assertEqual(type(NS.VerdictEngine[name]), "function", name .. " is on the stand-in")
        end
    end
    assertEqual(NS.Evaluate.Evaluate({}, {}, {}).verdict, "unknown")
    assertNil(NS.ItemFacts.Get(link(1)))
    assertEqual(type(NS.Gear.Snapshot().equipped), "table")
end)
