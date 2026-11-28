-- tests/fixtures/verdict_golden.lua — the golden verdict table (Item Search split plan, task A1):
-- Drop Watcher's read half alone (audit-review fixes plan, task B5, review F-002).
--
-- "My verdict on this item" read end to end through Drop Watcher's own seams: a link seeded into
-- the mock, read by NS.ItemFacts.Get and judged by NS.LootFeed.JudgeMe against your gear and your
-- scorer. Characterization: every expected value is what the engine answers, not what it ought to
-- answer; a surprise is recorded here, never fixed in this table.
--
-- The kernel half (`cases`, plain facts judged for a plain candidate) was a byte copy of
-- LibKa0s-Verdict-1.0's own fixture and is gone: the library's golden suite owns those verdicts
-- (testing-§8). What Drop Watcher's views add over the kernel (the client named, the off-spec gate)
-- is pinned in tests/test_verdict_setup.lua.
--
-- PURE DATA. No addon namespace, no client call, no function a reader must call: the suite turns
-- the declarative fields below into its own calls. Item classes, subclasses, qualities and slot ids
-- are the client's own numbers (Enum.ItemClass, Enum.ItemArmorSubclass, INVSLOT_*), the same on
-- Retail and WoW Forever for every slot used here.
--
-- me: a link judged end to end as "my verdict".
--   { name, client = "retail" | "forever" (the kit profile it runs on), link,
--     setup = { class, classFile, specID, level, talents = { { name, spent } } (forever),
--               items = { [link] = def }, worn = { [slot] = link }, bags = { [bag] = { [slot] = link } },
--               settings = { [path] = value }, tooltips = { [link] = data }, mounts = { byItem, collected },
--               pawn = { values = { [scale] = { [link] = n } }, upgrades = { [link] = list } }, forced },
--     expect = { verdict, reasonKeys, fields, offSpec } }
--   An item `def` is the mock item cache's shape (name, quality, ilvl, equipLoc, classID,
--   subClassID, bindType, stats, specs).

-- The client's numbers.
local ARMOR, WEAPON, MISC = 4, 2, 15
local LEATHER, PLATE, SHIELD = 2, 4, 6
local SWORD_1H = 7
local JUNK, MOUNT = 0, 5
local HEIRLOOM = 7
local HEAD, MAINHAND, OFFHAND = 1, 16, 17
local STR, AGI = "ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_AGILITY_SHORT"

local function link(id) return ("|cnIQ4:|Hitem:%d::::::::90:::::|h[Item %d]|h|r"):format(id, id) end

-- A mock item-cache definition; `over` replaces or adds fields.
local function def(equipLoc, ilvl, classID, subClassID, over)
    local d = { name = "Item", quality = 4, ilvl = ilvl, equipLoc = equipLoc, classID = classID,
        subClassID = subClassID, bindType = 1, stats = {} }
    for k, v in pairs(over or {}) do d[k] = v end
    return d
end

local function leather(ilvl, over) return def("INVTYPE_HEAD", ilvl, ARMOR, LEATHER, over) end
local function plateDef(ilvl, over) return def("INVTYPE_HEAD", ilvl, ARMOR, PLATE, over) end

-- A Retail Outlaw rogue (260) wearing a leather helm at 600 (item 3000), the drop `drop` (item
-- 3001) in the cache; `extra` adds setup fields.
local function rogue(drop, extra)
    local s = { class = "Rogue", classFile = "ROGUE", specID = 260, level = 80,
        items = { [link(3000)] = leather(600, { stats = { [AGI] = 80 } }), [link(3001)] = drop },
        worn = { [HEAD] = link(3000) }, settings = { ["comparison.scorer"] = "none" } }
    for k, v in pairs(extra or {}) do
        if k == "items" or k == "settings" then
            for kk, vv in pairs(v) do s[k][kk] = vv end
        else
            s[k] = v
        end
    end
    return s
end

-- A WoW Forever warrior at level `level` (60) in the Arms tree, wearing a plate helm at 60 (item
-- 3100), the drop (item 3101) in the cache.
local function warrior(drop, extra, level)
    local s = { class = "Warrior", classFile = "WARRIOR", specID = 1491, level = level or 60,
        talents = { { name = "Arms", spent = 31 }, { name = "Fury", spent = 5 }, { name = "Protection", spent = 0 } },
        items = { [link(3100)] = plateDef(60, { stats = { [STR] = 20 } }), [link(3101)] = drop },
        worn = { [HEAD] = link(3100) }, settings = { ["comparison.scorer"] = "none" } }
    for k, v in pairs(extra or {}) do
        if k == "items" or k == "settings" then
            for kk, vv in pairs(v) do s[k][kk] = vv end
        else
            s[k] = v
        end
    end
    return s
end

local me = {
    -- ── Retail ────────────────────────────────────────────────────────────────────────────────
    { name = "retail: a leather helm over the worn one is an upgrade", client = "retail", link = link(3001),
      setup = rogue(leather(610)),
      expect = { verdict = "upgrade", reasonKeys = {}, fields = { ilvlDelta = 10, baselineSlot = HEAD } } },
    { name = "retail: a plate helm is cantUse for a rogue", client = "retail", link = link(3001),
      setup = rogue(plateDef(610)),
      expect = { verdict = "cantUse", reasonKeys = { "armorType" } } },
    { name = "retail: the weights scorer disagrees, a sidegrade", client = "retail", link = link(3001),
      setup = rogue(leather(610, { stats = { [AGI] = 50 } }), { settings = { ["comparison.scorer"] = "weights",
          ["comparison.weights"] = { [260] = { [AGI] = 1 } } } }),
      expect = { verdict = "sidegrade", reasonKeys = { "scoreDisagrees" }, fields = { scoreDelta = -30 } } },
    { name = "retail: compareOwned reads the better helm in the bags", client = "retail", link = link(3001),
      setup = rogue(leather(610), { items = { [link(3002)] = leather(620) }, bags = { [0] = { [1] = link(3002) } },
          settings = { ["comparison.compareOwned"] = true } }),
      expect = { verdict = "downgrade", reasonKeys = {}, fields = { ilvlDelta = -10 } } },
    { name = "retail: leather on the spec's undesired list is doesntWant", client = "retail", link = link(3001),
      setup = rogue(leather(610), { settings = { ["comparison.undesired"] = { [260] = { ["4:2"] = true } } } }),
      expect = { verdict = "doesntWant", reasonKeys = { "undesired" } } },
    { name = "retail: an upgrade over a worn heirloom is a sidegrade (the default protects)", client = "retail",
      link = link(3001),
      setup = rogue(leather(610), { items = { [link(3000)] = leather(600, { quality = HEIRLOOM }) } }),
      expect = { verdict = "sidegrade", reasonKeys = { "heirloomProtected" } } },
    { name = "retail: Pawn ready but the drop unread, scorePending", client = "retail", link = link(3001),
      setup = rogue(leather(610), { settings = { ["comparison.scorer"] = "pawn" }, pawn = { values = {}, upgrades = {} } }),
      expect = { verdict = "upgrade", reasonKeys = { "scorePending" } } },
    { name = "retail: Pawn values the drop and the helm on the drop's best scale", client = "retail", link = link(3001),
      setup = rogue(leather(610), { settings = { ["comparison.scorer"] = "pawn" },
          pawn = { values = { Dps = { [link(3001)] = 90, [link(3000)] = 100 } },
              upgrades = { [link(3001)] = { { ScaleName = "Dps", PercentUpgrade = 0.1 } } } } }),
      expect = { verdict = "sidegrade", reasonKeys = { "scoreDisagrees" }, fields = { scoreDelta = -10 } } },
    { name = "retail: a mount not yet learned is newCollect", client = "retail", link = link(3003),
      setup = rogue(leather(610), { items = { [link(3003)] = def("", 1, MISC, MOUNT, { quality = 3 }) },
          mounts = { byItem = { [3003] = 77 }, collected = { [77] = false } } }),
      expect = { verdict = "newCollect", reasonKeys = { "collectNew" }, fields = { category = "mount" } } },
    { name = "retail: a box that reads Locked is a lockbox", client = "retail", link = link(3004),
      setup = rogue(leather(610), { items = { [link(3004)] = def("", 1, MISC, JUNK, { quality = 1 }) },
          tooltips = { [link(3004)] = { lines = { { type = 0, leftText = "Locked" } } } } }),
      expect = { verdict = "lockbox", reasonKeys = { "notGear" } } },
    { name = "retail: off-spec, a shield Fury cannot use is an upgrade for Protection", client = "retail",
      link = link(3201),
      setup = { class = "Warrior", classFile = "WARRIOR", specID = 72, level = 80,
          items = { [link(3200)] = def("INVTYPE_WEAPON", 600, WEAPON, SWORD_1H, { stats = { [STR] = 10 } }),
              [link(3202)] = def("INVTYPE_WEAPON", 600, WEAPON, SWORD_1H, { stats = { [STR] = 10 } }),
              [link(3201)] = def("INVTYPE_SHIELD", 610, ARMOR, SHIELD) },
          worn = { [MAINHAND] = link(3200), [OFFHAND] = link(3202) }, settings = { ["comparison.scorer"] = "none" } },
      expect = { verdict = "cantUse", reasonKeys = { "shield" }, offSpec = { specID = 73, verdict = "upgrade" } } },

    -- ── WoW Forever ───────────────────────────────────────────────────────────────────────────
    { name = "forever: a plate helm over the worn one, no score: item level, noScore", client = "forever",
      link = link(3101), setup = warrior(plateDef(65)),
      expect = { verdict = "upgrade", reasonKeys = { "noScore" }, fields = { led = "ilvl", ilvlDelta = 5 } } },
    { name = "forever: the weights scorer decides over a lower item level", client = "forever", link = link(3101),
      setup = warrior(plateDef(55, { stats = { [STR] = 30 } }), { settings = { ["comparison.scorer"] = "weights",
          ["comparison.weights"] = { ["WARRIOR:1"] = { [STR] = 1 } } } }),
      expect = { verdict = "upgrade", reasonKeys = {}, fields = { led = "score", scoreDelta = 10, ilvlDelta = -5 } } },
    { name = "forever: Pawn ready but the drop unread, scorePending", client = "forever", link = link(3101),
      setup = warrior(plateDef(65), { settings = { ["comparison.scorer"] = "pawn" }, pawn = { values = {}, upgrades = {} } }),
      expect = { verdict = "upgrade", reasonKeys = { "scorePending", "noScore" }, fields = { led = "ilvl" } } },
    -- A refusal carries no noScore.
    { name = "forever: plate at level 30 is cantUse (armorLevel)", client = "forever", link = link(3101),
      setup = warrior(plateDef(65), nil, 30),
      expect = { verdict = "cantUse", reasonKeys = { "armorLevel" } } },
    { name = "forever: a box that reads Locked is a lockbox", client = "forever", link = link(3104),
      setup = warrior(plateDef(65), { items = { [link(3104)] = def("", 1, MISC, JUNK, { quality = 1 }) },
          tooltips = { [link(3104)] = { lines = { { type = 0, leftText = "Locked" } } } } }),
      expect = { verdict = "lockbox", reasonKeys = { "notGear" } } },
}

return { me = me }
