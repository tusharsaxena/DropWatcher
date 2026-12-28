-- tests/test_constants.lua — the data tables of core/Constants.lua (design spec §4, §5.2, §6.1,
-- §6.2, §7.2): well-formed, consistent with each other, and resolved from Enum when the client has it.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local function C() return (T.newAddon()).Constants end
-- The setting defaults (defaults/Profile.lua), where the spec's default values live.
local function D() return (T.newAddon()).C.PROFILE end

local function keysOf(t)
    local out = {}
    for k in pairs(t) do out[#out + 1] = k end
    table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
    return out
end

test("constants: without Enum the item ids fall back to the documented literals", function()
    local c = C()
    assertEqual(c.ITEM_CLASS.WEAPON, 2)
    assertEqual(c.ITEM_CLASS.ARMOR, 4)
    assertEqual(c.ITEM_CLASS.MISCELLANEOUS, 15)
    assertEqual(c.ARMOR_SUBCLASS.GENERIC, 0)
    assertEqual(c.ARMOR_SUBCLASS.CLOTH, 1)
    assertEqual(c.ARMOR_SUBCLASS.LEATHER, 2)
    assertEqual(c.ARMOR_SUBCLASS.MAIL, 3)
    assertEqual(c.ARMOR_SUBCLASS.PLATE, 4)
    assertEqual(c.ARMOR_SUBCLASS.COSMETIC, 5)
    assertEqual(c.ARMOR_SUBCLASS.SHIELD, 6)
    assertEqual(c.WEAPON_SUBCLASS.AXE_1H, 0)
    assertEqual(c.WEAPON_SUBCLASS.WARGLAIVE, 9)
    assertEqual(c.WEAPON_SUBCLASS.STAFF, 10)
    assertEqual(c.WEAPON_SUBCLASS.FIST, 13)
    assertEqual(c.WEAPON_SUBCLASS.DAGGER, 15)
    assertEqual(c.WEAPON_SUBCLASS.CROSSBOW, 18)
    assertEqual(c.WEAPON_SUBCLASS.WAND, 19)
    assertEqual(c.QUALITY.POOR, 0)
    assertEqual(c.QUALITY.UNCOMMON, 2)
    assertEqual(c.QUALITY.RARE, 3)
    assertEqual(c.QUALITY.EPIC, 4)
    assertEqual(c.QUALITY.HEIRLOOM, 7)
end)

test("constants: with Enum present the ids are read from it, not from the literals", function()
    local NS = T.newAddon{ mock = function(m)
        m.Enum = {
            ItemClass = { Weapon = 102, Armor = 104, Miscellaneous = 115 },
            ItemArmorSubclass = { Cloth = 201, Shield = 206 },
            ItemWeaponSubclass = { Warglaive = 309, Wand = 319 },
            ItemQuality = { Rare = 403, Epic = 404 },
        }
    end }
    local c = NS.Constants
    assertEqual(c.ITEM_CLASS.WEAPON, 102)
    assertEqual(c.ITEM_CLASS.MISCELLANEOUS, 115)
    assertEqual(c.ARMOR_SUBCLASS.CLOTH, 201)
    assertEqual(c.ARMOR_SUBCLASS.SHIELD, 206)
    -- a member the client's Enum lacks still falls back to its literal
    assertEqual(c.ARMOR_SUBCLASS.PLATE, 4)
    assertEqual(c.WEAPON_SUBCLASS.WARGLAIVE, 309)
    assertEqual(c.WEAPON_SUBCLASS.WAND, 319)
    assertEqual(c.QUALITY.RARE, 403)
    assertEqual(c.QUALITY.UNCOMMON, 2)
end)

test("constants: the category ids fall back to the 12.x literals and read Enum by name (issue #13)", function()
    local c = C()
    assertEqual(c.ITEM_CLASS.RECIPE, 9)
    assertEqual(c.MISC_SUBCLASS.JUNK, 0); assertEqual(c.MISC_SUBCLASS.REAGENT, 1)
    assertEqual(c.MISC_SUBCLASS.COMPANION_PET, 2); assertEqual(c.MISC_SUBCLASS.MOUNT, 5)
    assertEqual(c.MISC_SUBCLASS.MOUNT_EQUIPMENT, 6)
    assertEqual(c.RECIPE_SUBCLASS.BOOK, 0); assertEqual(c.RECIPE_SUBCLASS.TAILORING, 2)
    assertEqual(c.RECIPE_SUBCLASS.INSCRIPTION, 11)
    local NS = T.newAddon{ mock = function(m)
        m.Enum = { ItemClass = { Recipe = 109 }, ItemMiscellaneousSubclass = { Mount = 205 },
            ItemRecipeSubclass = { Tailoring = 302 } }
    end }
    local e = NS.Constants
    assertEqual(e.ITEM_CLASS.RECIPE, 109); assertEqual(e.MISC_SUBCLASS.MOUNT, 205)
    assertEqual(e.RECIPE_SKILL_LINE[302], 197, "the skill line keys on the resolved subclass")
end)

test("constants: each recipe subclass names its profession's skill line; book and first aid none", function()
    local c = C()
    local RS, want = c.RECIPE_SUBCLASS, { LEATHERWORKING = 165, TAILORING = 197, ENGINEERING = 202,
        BLACKSMITHING = 164, COOKING = 185, ALCHEMY = 171, ENCHANTING = 333, FISHING = 356,
        JEWELCRAFTING = 755, INSCRIPTION = 773 }
    for key, line in pairs(want) do assertEqual(c.RECIPE_SKILL_LINE[RS[key]], line, key) end
    assertEqual(c.RECIPE_SKILL_LINE[RS.BOOK], nil); assertEqual(c.RECIPE_SKILL_LINE[RS.FIRST_AID], nil)
    assertEqual(#keysOf(c.RECIPE_SKILL_LINE), 10)
end)

-- DW-26B (DropWatcher#26): the 32 Darkmoon cards by item ID; the four decks (19228, 19257, 19267,
-- 19277) are not cards, and neither is a gap in the ids.
-- red under: a card left out, or a deck let in
test("constants: the 32 Darkmoon cards, the decks left out", function()
    local cards, n = C().DARKMOON_CARDS, 0
    for id, on in pairs(cards) do
        n = n + 1
        assertTrue(on == true and type(id) == "number")
    end
    assertEqual(n, 32)
    for _, id in ipairs({ 19227, 19230, 19236, 19258, 19265, 19268, 19276, 19278, 19284 }) do assertTrue(cards[id], id) end
    for _, id in ipairs({ 19226, 19228, 19229, 19237, 19257, 19266, 19267, 19277, 19285 }) do assertNil(cards[id], id) end
end)

test("constants: the categories in display order, the tier slots and the empty token table", function()
    local c = C()
    local keys, collectible = {}, {}
    for i, cat in ipairs(c.CATEGORIES) do keys[i] = cat.key; collectible[#collectible + 1] = tostring(cat.collectible) end
    assertEqual(table.concat(keys, ","), "equipment,tierToken,mount,pet,toy,recipe,cosmetic,lockbox,container,reagent,questItem,other")
    assertEqual(table.concat(collectible, ","), "false,false,true,true,true,true,true,false,false,false,false,false")
    -- The tier slots and the token table are the verdict engine's (LibKa0s-Verdict-1.0's C).
    local v = (T.newAddon()).Verdict.C
    assertEqual(table.concat(v.TIER_SLOTS, ","), "INVTYPE_HEAD,INVTYPE_SHOULDER,INVTYPE_CHEST,INVTYPE_HAND,INVTYPE_LEGS")
    for _, loc in ipairs(v.TIER_SLOTS) do assertTrue(c.SLOT_PLAN[loc] ~= nil, loc .. " has a slot plan") end
    assertEqual(next(v.TIER_TOKENS), nil, "seeded only from ids checked in the client (Q4)")
end)

test("constants: the quality defaults are Rare fixed (Uncommon on WoW Forever) and an Uncommon floor (spec §6.2)", function()
    local c, q = C(), D().feed.quality
    assertEqual(q.fixed, T.forever and c.QUALITY.UNCOMMON or c.QUALITY.RARE, "rolls UX ruling 7 (RX-01)")
    assertEqual(q.floor, c.QUALITY.UNCOMMON)
    assertEqual(q.mode, c.QUALITY_MODES[1])
    assertEqual(c.QUALITY_MODES[1], "fixed")
    assertEqual(c.QUALITY_MODES[2], "dynamicSlot")
    assertEqual(c.QUALITY_MODES[3], "dynamicCharacter")
end)

test("constants: the inventory slot ids are the client's, 1 through 19, slot 18 on Forever alone", function()
    local c = C()
    assertEqual(c.SLOT.HEAD, 1)
    assertEqual(c.SLOT.SHIRT, 4)
    assertEqual(c.SLOT.FINGER1, 11)
    assertEqual(c.SLOT.TRINKET2, 14)
    assertEqual(c.SLOT.BACK, 15)
    assertEqual(c.SLOT.MAINHAND, 16)
    assertEqual(c.SLOT.OFFHAND, 17)
    assertEqual(c.SLOT.TABARD, 19)
    -- WoW Forever keeps the ranged slot (research R4 §9); Retail's slot 18 is unused (clients-§6).
    if T.forever then assertEqual(c.SLOT.RANGED, 18) else assertEqual(c.SLOT.RANGED, nil) end
    local seen = {}
    for name, id in pairs(c.SLOT) do
        assertTrue(type(id) == "number" and id >= 1 and id <= 19 and (id ~= 18 or T.forever), name)
        assertTrue(not seen[id], "slot id " .. id .. " is unique")
        seen[id] = true
    end
end)

test("constants: every slot plan has a known kind and real slot ids", function()
    local c = C()
    local slotIds = {}
    for _, id in pairs(c.SLOT) do slotIds[id] = true end
    for _, equipLoc in ipairs(keysOf(c.SLOT_PLAN)) do
        local plan = c.SLOT_PLAN[equipLoc]
        assertTrue(c.SLOT_KIND[plan.kind] == true, equipLoc .. " kind " .. tostring(plan.kind))
        assertTrue(type(plan.slots) == "table" and #plan.slots >= 1, equipLoc .. " slots")
        for _, id in ipairs(plan.slots) do assertTrue(slotIds[id], equipLoc .. " slot " .. id) end
        assertTrue(equipLoc:find("^INVTYPE_") ~= nil, equipLoc)
    end
end)

test("constants: the slot plan maps each equip location to the spec §5.2 kind", function()
    local c = C()
    local S = c.SLOT
    local cases = {
        INVTYPE_HEAD = { "single", { S.HEAD } },
        INVTYPE_NECK = { "single", { S.NECK } },
        INVTYPE_SHOULDER = { "single", { S.SHOULDER } },
        INVTYPE_CHEST = { "single", { S.CHEST } },
        INVTYPE_ROBE = { "single", { S.CHEST } },
        INVTYPE_WAIST = { "single", { S.WAIST } },
        INVTYPE_LEGS = { "single", { S.LEGS } },
        INVTYPE_FEET = { "single", { S.FEET } },
        INVTYPE_WRIST = { "single", { S.WRIST } },
        INVTYPE_HAND = { "single", { S.HANDS } },
        INVTYPE_CLOAK = { "single", { S.BACK } },
        INVTYPE_FINGER = { "pair", { S.FINGER1, S.FINGER2 } },
        INVTYPE_TRINKET = { "pair", { S.TRINKET1, S.TRINKET2 } },
        INVTYPE_WEAPON = { "weapon1H", { S.MAINHAND, S.OFFHAND } },
        INVTYPE_WEAPONMAINHAND = { "single", { S.MAINHAND } },
        INVTYPE_WEAPONOFFHAND = { "offhand", { S.OFFHAND } },
        INVTYPE_2HWEAPON = { "weapon2H", { S.MAINHAND, S.OFFHAND } },
        INVTYPE_SHIELD = { "offhand", { S.OFFHAND } },
        INVTYPE_HOLDABLE = { "offhand", { S.OFFHAND } },
    }
    -- The client's own ranged rows (clients-§5): Retail's bows, guns, crossbows and wands fill both
    -- hands; WoW Forever's, with thrown weapons and relics, go in the ranged slot.
    if T.forever then
        for _, loc in ipairs({ "INVTYPE_RANGED", "INVTYPE_RANGEDRIGHT", "INVTYPE_THROWN", "INVTYPE_RELIC" }) do
            cases[loc] = { "single", { S.RANGED } }
        end
    else
        cases.INVTYPE_RANGED = { "ranged", { S.MAINHAND, S.OFFHAND } }
        cases.INVTYPE_RANGEDRIGHT = { "ranged", { S.MAINHAND, S.OFFHAND } }
        assertTrue(c.SLOT_PLAN.INVTYPE_THROWN == nil and c.SLOT_PLAN.INVTYPE_RELIC == nil, "no Retail plan")
    end
    assertEqual(#keysOf(c.SLOT_PLAN), #keysOf(cases), "no plan beyond the client's own")
    for equipLoc, want in pairs(cases) do
        local plan = c.SLOT_PLAN[equipLoc]
        assertTrue(plan ~= nil, equipLoc .. " has a plan")
        assertEqual(plan.kind, want[1], equipLoc)
        assertEqual(#plan.slots, #want[2], equipLoc)
        for i, id in ipairs(want[2]) do assertEqual(plan.slots[i], id, equipLoc .. " slot " .. i) end
    end
    -- Shirts, tabards and bags are not gear the feed compares.
    assertTrue(c.SLOT_PLAN.INVTYPE_BODY == nil and c.SLOT_PLAN.INVTYPE_TABARD == nil)
    assertTrue(c.SLOT_PLAN.INVTYPE_BAG == nil and c.SLOT_PLAN.INVTYPE_NON_EQUIP_IGNORE == nil)
    -- `unique` is a kind the kernel applies on top of a plan, never a plan of its own.
    assertTrue(c.SLOT_KIND.unique == true)
    for _, plan in pairs(c.SLOT_PLAN) do assertTrue(plan.kind ~= "unique") end
end)

test("constants: universal and armor-typed equip locations partition the armor plans", function()
    local c = C()
    for _, loc in ipairs({ "INVTYPE_NECK", "INVTYPE_FINGER", "INVTYPE_TRINKET", "INVTYPE_CLOAK" }) do
        assertTrue(c.UNIVERSAL_EQUIPLOC[loc] == true, loc)
        assertTrue(not c.ARMOR_TYPED_EQUIPLOC[loc], loc)
    end
    for loc in pairs(c.ARMOR_TYPED_EQUIPLOC) do
        assertTrue(c.SLOT_PLAN[loc] ~= nil and c.SLOT_PLAN[loc].kind == "single", loc)
    end
    assertTrue(c.ARMOR_TYPED_EQUIPLOC.INVTYPE_ROBE and c.ARMOR_TYPED_EQUIPLOC.INVTYPE_HAND)
    assertTrue(c.QUALITY_IGNORED_SLOT[c.SLOT.SHIRT] and c.QUALITY_IGNORED_SLOT[c.SLOT.TABARD])
end)

test("constants: every situation key is listed once, in order, with the spec §6.1 defaults", function()
    local c, d = C(), D().situations
    local want = {
        { "mythicPlus", true, true }, { "dungeon", true, true }, { "followerDungeon", true, true },
        { "raidLFR", true, false }, { "raid", true, true }, { "delve", true, true },
        { "scenario", true, true }, { "pvp", false, false }, { "openWorldGroup", false, false },
        { "solo", true, true },
    }
    if T.forever then   -- WoW Forever's own five (Forever port design §4.4); the open world group
        -- tracked and auto-opening there (rolls UX ruling 7)
        want = { { "dungeon", true, true }, { "raid", true, true }, { "pvp", false, false },
            { "openWorldGroup", true, true }, { "solo", true, true } }
    end
    assertEqual(#c.SITUATIONS, #want)
    assertEqual(#keysOf(d), #want)
    for i, row in ipairs(want) do
        local s = c.SITUATIONS[i]
        assertEqual(s.key, row[1], "position " .. i)
        assertEqual(d[row[1]].track, row[2], row[1] .. " track")
        assertEqual(d[row[1]].autoOpen, row[3], row[1] .. " autoOpen")
        assertEqual(d[row[1]].quality, "global", row[1] .. " quality")
        assertTrue(c.SITUATION[row[1]] == s, row[1] .. " is indexed by key")
    end
end)

test("constants: every difficulty id maps to a situation kind the classifier knows", function()
    local c = C()
    local kinds = { mythicPlus = true, dungeon = true, followerDungeon = true, raidLFR = true,
        raid = true, delve = true, scenario = true }
    -- Each client maps its own ids (Forever port design §4.4): WoW Forever's classic raids are no
    -- Retail difficulty, and Retail's Mythic+, LFR, delves and the rest none of Forever's.
    local FOREVER_IDS = { NORMAL_DUNGEON = true, RAID_40 = true, RAID_CLASSIC_20 = true, RAID_CLASSIC_10 = true }
    local RETAIL_IDS = { RAID_CLASSIC_20 = false, RAID_CLASSIC_10 = false }
    for name, id in pairs(c.DIFFICULTY) do
        assertTrue(type(id) == "number", name)
        local mapped = (T.forever and FOREVER_IDS[name] == true) or (not T.forever and RETAIL_IDS[name] ~= false)
        if mapped then
            assertTrue(kinds[c.DIFFICULTY_KIND[id]] == true, name .. " -> " .. tostring(c.DIFFICULTY_KIND[id]))
            assertTrue(c.SITUATION[c.DIFFICULTY_KIND[id]] ~= nil, name .. " maps to a situation this client has")
        else
            assertNil(c.DIFFICULTY_KIND[id], name .. " is not this client's")
        end
    end
    for id in pairs(c.DIFFICULTY_KIND) do
        local named = false
        for _, v in pairs(c.DIFFICULTY) do if v == id then named = true end end
        assertTrue(named, "difficulty " .. id .. " has a name")
    end
    if T.forever then
        assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.NORMAL_DUNGEON], "dungeon")
        assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.RAID_40], "raid")
        assertEqual(c.DIFFICULTY_KIND[242], "raid"); assertEqual(c.DIFFICULTY_KIND[243], "raid")
        return
    end
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.MYTHIC_KEYSTONE], "mythicPlus")
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.MYTHIC_DUNGEON], "dungeon")
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.TIMEWALKING_DUNGEON], "dungeon")
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.FOLLOWER_DUNGEON], "followerDungeon")
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.LFR], "raidLFR")
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.MYTHIC_RAID], "raid")
    assertEqual(c.DIFFICULTY_KIND[c.DIFFICULTY.DELVE], "delve")
    assertEqual(c.DIFFICULTY.MYTHIC_KEYSTONE, 8)
    assertEqual(c.DIFFICULTY.LFR, 17)
    assertEqual(c.DIFFICULTY.FOLLOWER_DUNGEON, 205)
    assertEqual(c.DIFFICULTY.DELVE, 208)
end)

test("constants: the trade rules are the spec §7.2 table, and every situation has a rule", function()
    local c, rules = C(), D().trade.rules
    assertEqual(c.TRADE_RULES.personal.window, 14400)
    assertEqual(c.TRADE_RULES.personal.ilvlRule, "notUpgradeForLooter")
    assertEqual(c.TRADE_RULES.personal.tradeable, true)
    assertEqual(c.TRADE_RULES.group.window, 14400)
    assertEqual(c.TRADE_RULES.group.ilvlRule, "none")
    assertEqual(c.TRADE_RULES.legacy.tradeable, false)
    assertEqual(c.TRADE_RULES.soulbound.tradeable, false)
    assertEqual(c.TRADE_RULES.soulbound.bopOnly, true)
    for _, s in ipairs(c.SITUATIONS) do
        local rule = rules[s.key]
        assertTrue(c.TRADE_RULES[rule] ~= nil, s.key .. " -> " .. tostring(rule))
    end
    assertEqual(#keysOf(rules), #c.SITUATIONS)
    if T.forever then   -- WoW Forever: every situation's rule is soulbound (Forever port design §4.6)
        for _, s in ipairs(c.SITUATIONS) do assertEqual(rules[s.key], "soulbound", s.key) end
        return
    end
    assertEqual(rules.raid, "personal")
    assertEqual(rules.pvp, "legacy")
    assertEqual(rules.followerDungeon, "personal")
    assertEqual(rules.mythicPlus, "personal")
end)

test("constants: the bind ids are Enum.ItemBind's, and the trade bind sets name BoE and account binds", function()
    local c = C()
    assertEqual(c.BIND.ON_ACQUIRE, 1)
    assertEqual(c.BIND.ON_EQUIP, 2)
    assertEqual(c.BIND.ON_USE, 3)
    assertEqual(c.BIND.TO_WOW_ACCOUNT, 7)
    assertEqual(c.BIND.TO_BNET_ACCOUNT, 8)
    assertEqual(c.BIND.TO_BNET_ACCOUNT_EQUIPPED, 9)
    assertEqual(#keysOf(c.TRADE_BOE_BIND), 2)
    assertTrue(c.TRADE_BOE_BIND[c.BIND.ON_EQUIP] and c.TRADE_BOE_BIND[c.BIND.ON_USE])
    assertEqual(#keysOf(c.TRADE_ACCOUNT_BIND), 3)
    assertTrue(c.TRADE_BOE_BIND[c.BIND.ON_ACQUIRE] == nil and c.TRADE_ACCOUNT_BIND[c.BIND.ON_ACQUIRE] == nil)
    -- The rule names are per client (clients-§5); every one has its data, and the default is first.
    assertEqual(table.concat(c.TRADE_RULE_NAMES, ","), T.forever and "soulbound" or "personal,group,legacy")
    for _, name in ipairs(c.TRADE_RULE_NAMES) do assertTrue(c.TRADE_RULES[name] ~= nil, name) end
    assertEqual(c.TRADE_RULE_DEFAULT, c.TRADE_RULE_NAMES[1])
    if not T.forever then assertEqual(c.TRADE_RULES[c.TRADE_RULE_DEFAULT].ilvlRule, "notUpgradeForLooter") end
end)
