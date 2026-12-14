local _, NS = ...
-- modules/LootSpec.lua — the loot-spec reminder (issue #7, DW-7): on entering a dungeon, raid,
-- Mythic+ key or delve, one chat line when the loot specialization is set to a spec other than the
-- one you play. Opt-in (`lootSpecReminder`, off by default) and Retail's alone: WoW Forever has no
-- loot specialization, so its row is not registered there (K.FEATURE_CLIENTS.lootSpec) and the
-- compat reads answer nil.
--
-- THE RULE (owner ruling, 2026-12-13): current spec only. A loot spec of 0 means "the current
-- spec" and never reminds; a loot spec that is neither 0 nor the current spec does. Nothing ever
-- changes the loot spec. Decide(lootSpecID, currentSpecID) is PURE.
--
-- THE EDGE. SITUATION_CHANGED into a run (NS.WindowCompact.IsRun: the compact override's set) from
-- a key that is not one marks the reminder due, so it fires once per instance entry: the repeated
-- PLAYER_ENTERING_WORLD and ZONE_CHANGED_NEW_AREA inside an instance leave the key where it is, and
-- a keystone starting inside its dungeon moves run to run. Leaving the run drops it. A reload
-- inside an instance is an entry again (the situation starts from nil), so it reminds again.
-- In combat it waits: RESTRICTION_CHANGED, sent on both combat edges, reads it again. A running
-- simulation plays it too (docs/test-sim/2026-12-14 TS-3): its joins are entries, and the session's
-- seam answers another spec of your class (modules/SimWorld.lua's LootSpecID), so the line, marked
-- `[sim] `, shows what a real mismatch prints. The real loot specialization is never read for it.

NS.LootSpec = NS.LootSpec or {}
local LS = NS.LootSpec
local L = NS.L
local State = NS.State

local TAG = "SIT"

--- The setting's path (Drops › Situations › Loot specialization).
LS.SETTING = "lootSpecReminder"

-- ── pure ────────────────────────────────────────────────────────────────────────────────────

--- Whether a loot spec and the current spec call for the reminder: both known spec ids (above 0),
--- and different. 0 ("the current spec"), nil or anything else never reminds.
--- @param lootSpecID number|nil GetLootSpecialization's answer
--- @param currentSpecID number|nil the active spec's id
--- @return boolean
function LS.Decide(lootSpecID, currentSpecID)
    if type(lootSpecID) ~= "number" or type(currentSpecID) ~= "number" then return false end
    if lootSpecID <= 0 or currentSpecID <= 0 then return false end
    return lootSpecID ~= currentSpecID
end

--- The chat line: both specs by name, or a plainer line when the client names either one not.
--- @param lootSpecID number
--- @param currentSpecID number
--- @return string
function LS.Message(lootSpecID, currentSpecID)
    local loot, current = NS.Compat.SpecName(lootSpecID), NS.Compat.SpecName(currentSpecID)
    if loot and current then
        return L["Your loot specialization is %s, but you are playing %s."]:format(loot, current)
    end
    return L["Your loot specialization is not the specialization you are playing."]
end

-- ── the edge ────────────────────────────────────────────────────────────────────────────────

local function enabled()
    return NS.Constants.FEATURE.lootSpec and NS.Setting(LS.SETTING) == true
end

--- Remind now if a reminder is due and the player is out of combat. Reads the client.
--- @return boolean printed
function LS.Check()
    if not State.lootSpecDue then return false end
    if NS.Restrictions.InCombat() then
        NS.Debug(TAG, "loot spec reminder waits for combat to end")
        return false
    end
    State.lootSpecDue = nil
    if not enabled() then return false end
    local loot, current = NS.Compat.LootSpecID(), NS.Compat.PlayerSpecID()
    local remind = LS.Decide(loot, current)
    NS.Debug(TAG, "loot spec %s, spec %s: %s", tostring(loot), tostring(current),
        remind and "reminded" or "no reminder")
    if remind then
        local line = LS.Message(loot, current)
        if NS.Sim:IsActive() then line = L["[sim] %s"]:format(line) end
        NS.Print(line)
    end
    return remind
end

--- SITUATION_CHANGED (key, previousKey): entering a run from outside one makes the reminder due.
--- @param key string|nil
--- @param prev string|nil
function LS.OnSituationChanged(key, prev)
    local WC = NS.WindowCompact
    if not WC.IsRun(key) then
        State.lootSpecDue = nil
        return
    end
    if WC.IsRun(prev) or not enabled() then return end
    State.lootSpecDue = true
    LS.Check()
end

-- Tracked, so the stand-down takes it down and the stand-up replays it (Window.lua's pattern).
local target = NS.Bus:NewTarget()

local function listen()
    if not target then return end
    local M = NS.MSG
    target:RegisterMessage(M.SITUATION_CHANGED, function(_, key, prev) LS.OnSituationChanged(key, prev) end)
    target:RegisterMessage(M.RESTRICTION_CHANGED, function() LS.Check() end)
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    State.lootSpecDue = nil
    if target and not NS.Bus.tracked then target:UnregisterAllMessages() end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end
