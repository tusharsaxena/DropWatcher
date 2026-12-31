local _, NS = ...
-- modules/WindowLog.lua — why the window is on screen or not, for the debug log (debug-logging-§8,
-- §9). modules/Window.lua makes the decisions and calls in here; nothing here changes one.

NS.WindowLog = NS.WindowLog or {}
local WL = NS.WindowLog

local TAG = "UI"

-- General visibility's words for the state it hides the window in.
local LADDER = { never = "visibility never", outOfCombat = "in combat (visibility outOfCombat)",
    inCombat = "out of combat (visibility inCombat)" }

local function hiddenWhy()
    if NS.IsStoodDown() then return "stood down" end
    if NS.State.windowOpen ~= true then return "closed" end
    return LADDER[NS.Setting("visibility")] or "visibility"
end

--- The show decision's line, one per change: shown, hidden and why, or kept hidden while the player
--- asked for the window (once per reason).
--- @param want boolean what the decision answered
--- @param was boolean whether the window was on screen before it
function WL.Visibility(want, was)
    if not NS.DebugLog:IsEnabled() then return end
    if want then
        NS.DebugLog.DebugForget("window.kept")
        if not was then NS.Debug(TAG, "window shown") end
    elseif was then
        NS.Debug(TAG, "window hidden: %s", hiddenWhy())
    elseif NS.State.windowOpen == true then
        NS.DebugChanged("window.kept", TAG, "window kept hidden: %s", hiddenWhy())
    end
end

--- Escape or the close mark hid the frame itself.
function WL.Closed()
    NS.Debug(TAG, "window hidden: closed")
end

--- A drop or a roll that does not open the window: once per kind of content and reason, not per drop.
--- @param key string the situation
function WL.NoAutoOpen(key)
    NS.DebugChanged("window.noAutoOpen", TAG, "no auto-open in %s: %s", key,
        NS.Setting("autoOpen") == false and "Auto-open is off" or "off for this content")
end

--- One that does.
--- @param what string|nil `roll`, else a drop
--- @param id any
--- @param key string the situation
function WL.AutoOpen(what, id, key)
    NS.DebugLog.DebugForget("window.noAutoOpen")
    NS.Debug(TAG, "auto-open: %s %s in %s", what or "drop", id, key)
end
