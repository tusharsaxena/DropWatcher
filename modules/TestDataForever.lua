local _, NS = ...
-- modules/TestDataForever.lua — WoW Forever's own lists for test mode's sample data (Forever port
-- design §4.4, §8), pure: the places its sample groups are, this session's groups and the History's.
-- Split out of modules/TestData.lua (DRW-30), which picks them on a Forever client and holds
-- everything the two clients share: the people, the drops, and what each group's rows are.

NS.TestDataForever = NS.TestDataForever or {}
local TDF = NS.TestDataForever
local L   = NS.L

local MIN, HOUR, DAY = 60, 3600, 86400

-- Each content's group, as modules/TestData.lua's CONTENT_LISTS has Retail's. No key run, Heroic,
-- Mythic or Raid Finder: a dungeon (its one difficulty, which the header leaves to the situation's
-- word), a 20-player and a 40-player raid, and a world boss. Its pool is your own gear (no journal
-- places it), so each content names its own place (`place`: an instance and the bosses its groups
-- take in turn).
TDF.CONTENT = {
    dungeon   = { kind = "encounter", situation = "dungeon", place = { instance = L["Shadowfang Keep"],
        bosses = { L["Razorclaw the Butcher"], L["Baron Silverlaine"], L["Commander Springvale"], L["Archmage Arugal"] } } },
    raid20    = { kind = "encounter", situation = "raid", difficulty = L["20 Player"],
        place = { instance = L["Zul'Gurub"], bosses = { L["High Priestess Jeklik"], L["High Priest Venoxis"],
            L["High Priestess Mar'li"], L["Bloodlord Mandokir"], L["High Priest Thekal"], L["Hakkar"] } } },
    raid      = { kind = "encounter", situation = "raid", difficulty = L["40 Player"],
        place = { instance = L["Molten Core"], bosses = { L["Lucifron"], L["Magmadar"], L["Garr"],
            L["Baron Geddon"], L["Golemagg the Incinerator"], L["Ragnaros"] } } },
    worldBoss = { kind = "encounter", situation = "openWorldGroup", place = { bosses = { L["Azuregos"], L["Lord Kazzak"] } } },
}

--- WoW Forever's session, oldest first: two dungeon bosses some four hours ago, then six bosses of a
--- 20-player raid tonight. TestData gives each the rows of Retail's group in its place (the showcase).
--- @param PARTIES table TestData's parties of four
--- @param RAID_20 table TestData's raid of twenty
--- @return table groups
function TDF.Session(PARTIES, RAID_20)
    return {
        { content = "dungeon", n = 1, party = PARTIES[2], ago = 16200 },
        { content = "dungeon", n = 2, party = PARTIES[1], ago = 15000 },
        { content = "raid20", n = 1, party = RAID_20, ago = 14000 },
        { content = "raid20", n = 2, party = RAID_20, ago = 7800 },
        { content = "raid20", n = 3, party = RAID_20, ago = 240 },
        { content = "raid20", n = 4, party = RAID_20, ago = 60 },
        { content = "raid20", n = 5, party = RAID_20, ago = 30 },
        { content = "raid20", n = 6, party = RAID_20, ago = 15 },
    }
end

--- WoW Forever's History groups, in Retail's order: 20-player raid nights, 40-player raid nights,
--- dungeon bosses and world bosses (its own contents, CONTENT). The five lists are TestData's, the
--- drops of the groups that have rows of their own.
--- @return table groups
function TDF.History(COLLECTED, RAID_KINDS, LEGACY_NIGHT, SECOND_TRADE, KIND_WORDS)
    return {
        { content = "raid20", ago = DAY + 2 * HOUR, drops = 5, mine = 2 },
        { content = "raid20", ago = DAY + 2 * HOUR + 25 * MIN, drops = 4 },
        { content = "raid20", ago = DAY + 2 * HOUR + 50 * MIN, drops = 5, mine = 4 },
        { content = "raid20", ago = DAY + 3 * HOUR + 15 * MIN, drops = 4 },
        { content = "dungeon", ago = 2 * DAY + HOUR, drops = 2, mine = 1 },
        { content = "dungeon", ago = 2 * DAY + 2 * HOUR, drops = 2 },
        { content = "raid", ago = 3 * DAY + HOUR, drops = 4, mine = 3 },
        { content = "raid", ago = 3 * DAY + HOUR + 35 * MIN, drops = 4 },
        { content = "raid", ago = 3 * DAY + 2 * HOUR + 10 * MIN, drops = 5 },
        { content = "dungeon", ago = 5 * DAY, drops = 1, rolled = 1 },
        { content = "dungeon", ago = 5 * DAY + 15 * MIN, drops = 2, mine = 2 },
        { content = "dungeon", ago = 5 * DAY + 30 * MIN, drops = 1 },
        { content = "worldBoss", ago = 6 * DAY, drops = 3, mine = 1 },
        { content = "dungeon", ago = 8 * DAY, drops = 2 },
        { content = "raid", ago = 9 * DAY, drops = 4, mine = 1 },
        { content = "raid", ago = 9 * DAY + 20 * MIN, drops = 3 },
        { content = "raid", ago = 9 * DAY + 40 * MIN, drops = 5 },
        { content = "raid20", ago = 10 * DAY, drops = 2, mine = 2, alt = true },
        { content = "dungeon", ago = 12 * DAY, drops = 2, mine = 2 },
        { content = "worldBoss", ago = 15 * DAY, drops = 2 },
        { content = "dungeon", ago = 20 * DAY, drops = 2 },
        { content = "dungeon", ago = 27 * DAY, drops = 2, mine = 1 },
        { content = "worldBoss", ago = 4 * DAY, drops = #COLLECTED, rows = COLLECTED },
        { content = "raid20", ago = 13 * DAY, drops = #RAID_KINDS, rows = RAID_KINDS },
        { content = "raid20", ago = 24 * DAY, drops = #LEGACY_NIGHT, rows = LEGACY_NIGHT },
        { content = "raid20", ago = 17 * DAY, drops = #SECOND_TRADE, rows = SECOND_TRADE },
        { content = "raid20", ago = 22 * DAY + 5 * HOUR, drops = #KIND_WORDS, rows = KIND_WORDS },
        { content = "dungeon", ago = 45 * DAY + 9 * HOUR, drops = 2 },
        { content = "dungeon", ago = 57 * DAY + 14 * HOUR, drops = 2, mine = 1 },
        { content = "raid20", ago = 70 * DAY + 7 * HOUR, drops = 4, mine = 2 },
    }
end
