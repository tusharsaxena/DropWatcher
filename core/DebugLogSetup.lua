local addonName, NS = ...
-- core/DebugLogSetup.lua — NS.DebugLog from a descriptor; publishes the bare NS.Debug seam.
--
-- The console window, the copy window, the formatters, the buffer, the gates and the diagnostics
-- report's frame are LibKa0s-DebugLog-1.0's (debug-logging). This file supplies the frame-name
-- prefix, the title, the monospace font (core/Constants.lua, which loads first), the addon FOLDER
-- name, where the session-only flag lives (core/State.lua), what the [Init] line says and where the
-- report's sections come from — plus the degradation stub.

local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

--- Run `fn(...)` under one open timer (LibKa0s-DebugLog-1.0's OpenTimer, PL-R-DropWatcher MEASURE):
--- a TIMING line in the console for the window's opens and its heavy transitions, checked against
--- the owner's open (50 ms) or transition (16 ms) budget, and kept for the diagnostics' timing
--- section whether logging is on or not. The library-absent stand-in times nothing.
--- @param label string
--- @param kind string "open" | "transition"
--- @param fn function
--- @return any fn's first two answers
function NS.Timed(label, kind, fn, ...)
    local D = NS.DebugLog
    local t = D and D.OpenTimer and D:OpenTimer(label, kind)
    local a, b = fn(...)
    if t then t:Done() end
    return a, b
end

if not lib then
    -- Degrade, never error. The stub answers every member the addon calls; SetEnabled still flips
    -- the addon's own flag and still acknowledges. What is lost is the window, said once.
    local missing = NS.L["%s, so the debug console window is unavailable."]:format(NS.LIBKA0S_MISSING)
    local said = false
    local function sayOnce()
        if said then return end
        said = true
        if NS.Print then NS.Print(missing) end
    end

    NS.DebugLog = {
        buffer          = {},
        Add             = function() end,
        Debug           = function() end,
        DebugOnce       = function() end,
        DebugChanged    = function() end,
        DebugForget     = function() end,
        DebugAtEnable   = function() end,
        Clear           = function() end,
        Show            = function() sayOnce() end,
        Hide            = function() end,
        Toggle          = function() sayOnce() end,
        IsShown         = function() return false end,
        IsEnabled       = function() return (NS.State and NS.State.debug) and true or false end,
        RefreshHeader   = function() end,
        ShowCopy        = function() sayOnce() end,
        UpdateScrollBar = function() end,
        UpdateStatus    = function() end,
        BufferSize      = function() return 0 end,
        LastLine        = function() return nil end,
        FindLine        = function() return nil end,
        CopyText        = function() return "" end,
        MakeCloseButton = function() return nil end,
        Text            = function(_, key) return key end,
        BuildDiagnostics = function()
            return { lines = {}, dropped = 0, capped = false, capsHit = false }
        end,
        SetEnabled      = function(_, on)
            on = not not on
            if NS.State then NS.State.debug = on end
            if NS.Print then
                NS.Print(on and NS.L["debug logging |cff40ff40ON|r"] or NS.L["debug logging |cffff4040OFF|r"])
            end
            if on then sayOnce() end
        end,
        ConsoleCheckbox = function()
            return {
                label   = NS.L["Debug console"],
                tooltip = missing,
                get     = function() return false end,
                set     = function() sayOnce() end,
            }
        end,
        RunDiagnostics  = function()
            if NS.Print and NS.L then
                NS.Print(NS.L["%s is unavailable: the LibKa0s library did not load."]
                    :format(NS.SLASH .. " diagnostics"))
            end
            return 0
        end,
        DebugVerb       = function() return false end,
        -- The report seam and its serializer (DebugLog minor 23, DebugLogDiagnostics minor 11, LibKa0s
        -- v1.105.0, LibKa0s#79). Both are methods. With no console the report streams to chat with no
        -- pointer line, the library-absent arm of the 2026-11-08 ruling, and answers the line count; a
        -- serialize answers one line. Shape from the DebugLog version-23.11.1.5 API document's "What a
        -- host owes at its re-vendor".
        Report          = function(_, _, _, fn)
            local n = 0
            if type(fn) == "function" then
                fn(function(line)
                    n = n + 1
                    if NS.Print then NS.Print(NS.SafeToString(line)) end
                end)
            end
            return n
        end,
        Serialize       = function(_, v)
            return { NS.SafeToString(type(v) == "table" and "<table>" or v) }
        end,
        -- LibKa0s v1.137.0 (DebugLog minor 26, DebugLogTiming minor 1): the stepped report's cancel
        -- answers 0 (the library-absent report goes to chat in one go), and the open timer, its notes
        -- and the long-frame watch time nothing. Shapes from the DebugLog version-26.18.2.6.1 API
        -- document.
        CancelReport    = function() return 0 end,
        OpenTimer       = function() return { Done = function() end } end,
        TimingNote      = function() end,
        Timings         = function() return {} end,
        TimingSection   = function() end,
        WatchLongFrames = function() end,
    }
    NS.Debug         = NS.DebugLog.Debug
    NS.DebugOnce     = NS.DebugLog.DebugOnce
    NS.DebugChanged  = NS.DebugLog.DebugChanged
    NS.DebugAtEnable = NS.DebugLog.DebugAtEnable
    return
end

NS.DebugLog = lib:New({
    name      = addonName,          -- seeds the frame globals
    addonName = addonName,          -- the folder the shared marks' texture paths are built from
    title     = NS.BRAND_SHORT,  -- the plain name: a title bar reads no "Ka0s" (WT-DW)
    font      = NS.Constants.FONT_MONO,
    slash     = NS.SLASH,

    -- The flag stays the ADDON's, session-only and never in SavedVariables (debug-logging-§5).
    isEnabled  = function() return (NS.State and NS.State.debug) and true or false end,
    setEnabled = function(on) if NS.State then NS.State.debug = on end end,

    -- Call-time forwarders, never captured references.
    print        = function(line) NS.Print(line) end,
    safeToString = function(v) return NS.SafeToString(v) end,

    initSummary = function()
        local addon = NS.addon
        if addon and addon.InitSummary then return addon:InitSummary() end
    end,

    onVisibilityChanged = function()
        local H = NS.addon and NS.addon.Settings and NS.addon.Settings.Helpers
        if H and H.RefreshAll then H.RefreshAll() end
    end,

    -- The diagnostics dump (debug-logging-§14). Read at RUN time: modules/Diagnostics.lua loads
    -- later. diagnosticsEnablesLogging is left out, so a run turns logging on for the session.
    brandName   = NS.BRAND,
    diagnostics = function() return NS.Diagnostics and NS.Diagnostics.Sections() or {} end,

    L = {
        DIAG_WRITTEN = NS.L["Diagnostic report written to the debug console: %d lines. Use Copy to share it."],
    },
})

-- The gated sink and the console's gates, published bare (DebugLog minor 18).
NS.Debug         = NS.DebugLog.Debug
NS.DebugOnce     = NS.DebugLog.DebugOnce
NS.DebugChanged  = NS.DebugLog.DebugChanged
NS.DebugAtEnable = NS.DebugLog.DebugAtEnable

