local _, NS = ...
-- core/SimSetup.lua — the simulator's answer seam, on LibKa0s-Sim-1.0 (library-stack-§7; simulator
-- spec §2, §5): while a simulation runs, every client answer core/Compat.lua gives is asked of the
-- simulator first.
--
-- THE SEAM. At load, straight after core/Compat.lua, core/CompatClient.lua, core/CompatLoot.lua, core/CompatWorld.lua, core/CompatItem.lua, core/CompatJournal.lua
-- and core/CompatCollect.lua, and before anything reads a member, Sim:NewSeam wraps every NS.Compat function but the pure ones
-- (PURE) in place, once. While a session runs (modules/Sim.lua's NS.Sim) the call goes to the
-- member's provider; otherwise straight to the member, so a session with no simulation costs one
-- field test per call. This file names no client API: the compat family (core/Compat*.lua) stays the
-- only caller (compat). A member added to NS.Compat after this file loads escapes the wrap; the seam's
-- Unwrapped() lists it, and tests/test_sim_e2e.lua asserts that list is empty (the load-order guard).
--
-- THE VERDICT ENGINE'S READS. core/VerdictSetup.lua covers the verdict instance's read table
-- (NS.VerdictEngine.R, LibKa0s-Verdict-1.0's own reads) with this seam (Sim:Cover, LibKa0s#111),
-- before modules/Sim*.lua register: the same active flag, Live bypass, providers and guards hold on
-- it by name, PURE's keys stay pure there too, and Unwrapped() takes it in. This addon keeps no
-- copy of those reads; a provider keyed by one (modules/SimWorld.lua's BagItemLevelQuality)
-- answers the instance's read.
--
-- PROVIDERS. The simulator registers `fn(fallback, ...)` per member name (NS.SimSeam:SetProvider)
-- and answers what it invents, handing anything else to `fallback`. For an ordinary member the
-- fallback is the live member, so the client still answers what the simulator does not invent
-- (your own gear, the item cache, the journal). For a GUARDED member the fallback is this file's
-- safe answer, and the live member is never reached while a simulation runs, whatever a provider
-- or a caller does (simulator spec §5):
--   ChatSender            a sender that prints `[sim] <channel> <target>: <text>` and counts it:
--                         nothing is ever whispered or posted
--   NotifyInspect, ClearInspectPlayer   no client call: a real player is never inspected
--   InitiateTrade         no client call: no real trade opens; the hand-over is printed instead
--
-- LIVE READS. NS.SimSeam:Live(fn, ...) runs `fn` with the ordinary members answering for the client
-- again (the guarded ones stay guarded): the simulator's own safety checks read the real world
-- through it.
--
-- LIBRARY ABSENT. NS.SimSeam is an inert stub (Live calls fn, SetProvider does nothing, Keys and
-- Unwrapped answer {}), nothing is wrapped and no simulation can start (modules/Sim.lua's stub).
--
-- The guarded answers count into NS.SimHost.counts (modules/Sim.lua publishes it), read at call time.

local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
local L = NS.L

-- The members that answer for nobody: the secret guards and the pure text helpers. Never wrapped.
local PURE = {
    IsSecret = true, CanAccess = true, IsSafeKey = true, FormatToPattern = true, DecodeDuration = true,
    ParseTradeTimeRemaining = true, ReadTooltipLine = true, IsRestrictionStateActive = true,
}

-- ── the guarded answers ─────────────────────────────────────────────────────────────────────

-- One printed line for a send that a simulation kept local.
local function printSend(text, chatType, _, target)
    local c = NS.SimHost.counts
    c.sends = c.sends + 1
    local channel = tostring(chatType or "?")
    if target ~= nil then
        NS.Print(L["[sim] %s to %s: %s"]:format(channel, tostring(target), tostring(text)))
    else
        NS.Print(L["[sim] %s: %s"]:format(channel, tostring(text)))
    end
end

local function handOver(line, unit)
    local c = NS.SimHost.counts
    c.handOvers = c.handOvers + 1
    NS.Print(L[line]:format(tostring(unit)))
    return true
end

local function yes() return true end

-- Keyed by the NS.Compat member names, written as fields so test_compat's seam-only scan (which
-- skips a name read off a table) never mistakes a key for a client call.
local GUARDED = {}
GUARDED.ChatSender = function() return printSend end
GUARDED.NotifyInspect = yes
GUARDED.ClearInspectPlayer = yes
GUARDED.InitiateTrade = function(unit) return handOver("[sim] Would open a trade with %s.", unit) end

-- ── the seam ────────────────────────────────────────────────────────────────────────────────

-- The reference seam stub (LibKa0s tests/test_sim_stub.lua): the live seam's four members, inert.
local function newSeamStub()
    local seam = {}
    function seam.SetProvider() end
    function seam.Live(_, fn, ...) return fn(...) end
    function seam.Keys() return {} end
    function seam.Unwrapped() return {} end
    return seam
end

if Sim then
    NS.SimSeam = Sim:NewSeam(NS.Compat, { name = "DropWatcher", pure = PURE, guarded = GUARDED })
else
    NS.SimSeam = newSeamStub()
end

-- ── the sample "you" (LibKa0s#138) ─────────────────────────────────────────────────────────

-- Wherever test mode or the simulator would draw the player's name, it draws LibKa0s-Sim-1.0's
-- sample "you" instead (Sim minor 9, SampleYouAs), so no capture shows the real character's name or
-- realm. The owner's ruling (2026-12-13, Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH): the
-- class and spec stay the player's, read live at the call (Retail's specID, WoW Forever's talent
-- tree). Swapped at the display edge only: every "is this me" key (a looter's GUID, isSelf / isMine,
-- the recorder key seenBy, the roster's isPlayer) stays the real one, so `[YOU]` still lands on your
-- rows. With the library absent there is no sample, and the callers draw the plain "You" label.

--- The player's display identity in test mode and the simulator: a copy of the library's sample
--- "you" with your real classFile and spec, or nil with the library absent (or older than minor 9).
--- @return table|nil row { name, surname?, realm, fullName, classFile?, specID? | tree? }
function NS.SampleYou()
    if not (Sim and Sim.SampleYouAs) then return nil end
    local Compat = NS.Compat
    local _, classFile = Compat.UnitClass("player")
    if type(classFile) ~= "string" or Compat.IsSecret(classFile) then classFile = nil end
    local R, spec = NS.VerdictEngine and NS.VerdictEngine.R, nil
    if R then
        if Compat.ClientKey() == "forever" then
            local tree = R.PlayerTalentTree and R.PlayerTalentTree()
            spec = type(tree) == "table" and tree.index or nil
        else
            spec = R.PlayerSpecID and R.PlayerSpecID() or nil
        end
    end
    if type(spec) ~= "number" then spec = nil end
    return Sim.SampleYouAs(nil, classFile, spec)
end

--- The sample "you" as a unit name reads the player (Compat.UnitCharacterName's shape): the whole
--- "First Surname" on WoW Forever, the one name on Retail (your own realm is never named). Nil with
--- the library absent.
--- @return string|nil
function NS.SampleYouName()
    local row = NS.SampleYou()
    if not row then return nil end
    if row.surname and NS.Compat.RegionalNames() then return row.name .. " " .. row.surname end
    return row.name
end
