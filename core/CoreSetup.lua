local addonName, NS = ...
-- core/CoreSetup.lua — NS.Print from LibKa0s-Core-1.0; every tagged chat line leaves through here.
--
-- A descriptor and a degradation stub, nothing else (library-stack-§7). Early in # Core: every
-- later file captures the printer at load. The prefix is handed over as a FUNCTION the library
-- re-reads on every call, so a later change to NS.PREFIX is never frozen out.

-- The one cause clause every degraded seam appends its own "so <what> is unavailable" to, already
-- localized (locales/enUS.lua loads first). Each seam wraps it in its own whole-sentence key.
NS.LIBKA0S_MISSING = NS.L["The LibKa0s library is missing from this installation of %s (expected in libs/LibKa0s)"]
    :format(NS.BRAND)

NS.Util = NS.Util or {}

-- The HOST owns the rejected-event list (events-frames-taint-§1); the [Init] summary and the
-- diagnostics report surface it.
NS.rejectedEvents = NS.rejectedEvents or {}

-- A string error gains the stack at the raise; anything else (a table, a secret) passes untouched.
local function withStack(err)
    if type(err) ~= "string" or not (NS.IsConcatSafe and NS.IsConcatSafe(err)) then return err end
    local stack = (_G.debugstack and _G.debugstack(2))
        or (debug and debug.traceback and debug.traceback("", 2)) or ""
    return err .. "\n" .. stack
end

--- pcall for a site that cleans up and then re-raises with error(err, 0): the stack is captured
--- before pcall would unwind it, so the re-raised text still names the frame that raised. Answers
--- true, fn's results | false, the error with its stack appended (a string error only).
--- @param fn function
--- @return boolean ok, any ...
function NS.Rethrowable(fn, ...)
    local n, args = select("#", ...), { ... }
    return xpcall(function() return fn(unpack(args, 1, n)) end, withStack)
end

--- The line of an error the addon caught: `<what> <verb>: <error>` under `tag`, once per part and
--- distinct error (debug-logging-§8), so one raised on a frequent event is one line and not one per
--- event. The key is built behind the gate. The error itself is the caller's to raise, every time.
--- @param tag string
--- @param what string the part that raised
--- @param verb string `failed` or `raised`
--- @param err any
function NS.DebugError(tag, what, verb, err)
    if not NS.DebugLog:IsEnabled() then return end
    what, err = NS.SafeToString(what), NS.SafeToString(err)
    NS.DebugOnce(table.concat({ "error", tag, what, err }, "|"), tag, "%s %s: %s", what, verb, err)
end

--- Run every function of `list` with `...`, each under NS.Rethrowable, so one that raises costs only
--- itself (DW-2, DW-3): every later one still runs, each distinct error is one `tag` debug line naming
--- `label`, and the first error is raised once the loop is done (DW:OnSharedFeatureEvent's shape,
--- and the client's own registrant dispatch), never swallowed into a debug line that is off by
--- default. The loot parser's, the roster's and the feed's sink fan-outs and the stand-down and
--- stand-up's NS.STAND_DOWN / NS.STAND_UP steps run through it.
--- @param list table an array of functions
--- @param tag string the debug tag
--- @param label string what the list is, for the debug line
function NS.RunIsolated(list, tag, label, ...)
    local first
    for _, fn in ipairs(list) do
        local ok, err = NS.Rethrowable(fn, ...)
        if not ok then
            NS.DebugError(tag, label, "failed", err)
            if first == nil then first = err end
        end
    end
    if first ~= nil then error(first, 0) end
end

local lib = LibStub and LibStub("LibKa0s-Core-1.0", true)

-- THE ICON CROP (skinning-§11, anti-pattern #140; the owner's R10 and R11 of 2026-12-21): game icon
-- art (a file id, a path under Interface\Icons\) is drawn cropped Core's ICON_CROP, 0.08 a side,
-- through the library's calls, and a player's zoom is floored at it when it draws. Published flat
-- here so a module never writes the number; with no library, or a Core older than v1.138.0
-- (CoreIcon 1) winning LibStub, the same rule from this file's fallbacks.
local hasIcon = lib and type(lib.CropIcon) == "function" and type(lib.SetIcon) == "function"
    and type(lib.IsIconArt) == "function" and type(lib.IconFloor) == "function"
NS.ICON_CROP = hasIcon and lib.ICON_CROP or 0.08
if hasIcon then
    NS.IsIconArt, NS.CropIcon, NS.SetIcon, NS.IconFloor = lib.IsIconArt, lib.CropIcon, lib.SetIcon, lib.IconFloor
else
    NS.IsIconArt = function(v)
        if type(v) == "number" then return v == v end
        return type(v) == "string" and v:lower():find("^interface[\\/]icons[\\/]") ~= nil
    end
    NS.CropIcon = function(tex, z)
        if not (type(tex) == "table" and tex.SetTexCoord) then return false end
        z = type(z) == "number" and z or NS.ICON_CROP
        tex:SetTexCoord(z, 1 - z, z, 1 - z)
        return true
    end
    NS.SetIcon = function(tex, icon, z)
        if not (type(tex) == "table" and tex.SetTexture) then return false end
        tex:SetTexture(icon)
        if NS.IsIconArt(icon) then return NS.CropIcon(tex, z) end
        tex:SetTexCoord(0, 1, 0, 1)
        return false
    end
    NS.IconFloor = function(z) return math.max(tonumber(z) or 0, NS.ICON_CROP) end
end

if not lib then
    -- Degrade, never error. The printer works (a short pre-library fallback) and says "not
    -- installed" ONCE, on the first line printed.
    local function probeConcat(v) return table.concat({ v }) end
    function NS.IsConcatSafe(v) return (pcall(probeConcat, v)) end
    function NS.SafeToString(v)
        if v == nil then return "nil" end
        if type(v) == "boolean" then return tostring(v) end
        if NS.IsConcatSafe(v) then return tostring(v) end
        return "<secret>"
    end

    local announced = false
    function NS.Util.print(...)
        if not announced then
            announced = true
            print(NS.PREFIX, NS.L["%s; running on reduced built-in fallbacks."]:format(NS.LIBKA0S_MISSING))
        end
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = NS.SafeToString((select(i, ...))) end
        print(NS.PREFIX, table.concat(parts, " "))
    end
    NS.Print = NS.Util.print

    -- The chrome degrades to NOTHING rather than to a hand-copied backdrop (standalone-windows):
    -- Core.SKIN's values are the contract, and a host copy is the copy that goes stale.
    NS.SKIN            = {}
    NS.ApplySkin       = function() end
    NS.MakeCloseButton = function() return nil end
    NS.MakeResizable   = function() return nil end

    -- With no resolver every class is unresolvable, so a color is its stored swatch (options-ui-§17:
    -- an unresolvable class falls through to the swatch, never to a substitute hue).
    NS.ResolveColor = function(stored)
        local c = type(stored) == "table" and stored or {}
        return c.r or 1, c.g or 1, c.b or 1, c.a or 1
    end

    -- The SafeRegister* family as ONE-RUNG pcall bodies (events-frames-taint-§1).
    local function reject(rejected, event)
        if type(rejected) ~= "table" then return end
        for i = 1, #rejected do if rejected[i] == event then return end end
        rejected[#rejected + 1] = event
    end
    NS.SafeRegisterEvent = function(target, event, handler, rejected)
        local ok = pcall(target.RegisterEvent, target, event, handler)
        if not ok then reject(rejected, event) end
        return ok
    end
    NS.SafeRegisterUnitEvent = function(frame, event, rejected, unit1, unit2)
        local ok = pcall(frame.RegisterUnitEvent, frame, event, unit1, unit2)
        if not ok then reject(rejected, event) end
        return ok
    end
    NS.SafeRegisterEvents = function(target, events, handler, rejected)
        local n = 0
        for _, event in ipairs(events) do
            if NS.SafeRegisterEvent(target, event, handler, rejected) then n = n + 1 end
        end
        return n
    end
    return
end

NS.IsConcatSafe, NS.SafeToString = lib.IsConcatSafe, lib.SafeToString

NS.SafeRegisterEvent     = lib.SafeRegisterEvent
NS.SafeRegisterUnitEvent = lib.SafeRegisterUnitEvent
NS.SafeRegisterEvents    = lib.SafeRegisterEvents

-- The shared Ka0s window edge and the corner grip, published flat so a module reaches them by name
-- rather than through a private lookalike (standalone-windows).
NS.SKIN          = lib.SKIN
NS.MakeResizable = lib.MakeResizable

-- WRAPPED, TO SAY WHO IS ASKING (skinning-§1: every library factory that takes an owner is given
-- one). With this addon's folder as the owner, Core minor 13 hands the frame to the owner's
-- `S.Shell`, so the window wears the skin core/SkinSetup.lua applies and follows a switch. A caller
-- that passes a skin table of its own gets exactly that table, as before.
NS.ApplySkin = function(frame, skin)
    return lib.ApplySkin(frame, skin, addonName)
end

-- The one class-color resolver (options-ui-§17): a stored swatch through its Use class color
-- companion, the swatch's alpha kept, an unresolvable class falling through to the swatch.
NS.ResolveColor = lib.ResolveColor

-- WRAPPED, TO SAY WHO IS ASKING (standalone-windows, a MUST). Every close control in the addon is
-- built through here, because a two-argument call to the factory silently draws the fallback glyph:
--   grep -rn 'MakeCloseButton(' --include='*.lua' | grep -v '/libs/'
-- returns this definition and calls to NS.MakeCloseButton, and nothing else.
NS.MakeCloseButton = function(parent, onClick)
    return lib.MakeCloseButton(parent, onClick, addonName)
end

-- `sink` is the Lua global print so the headless harness captures every chat line.
local printer = lib:New({
    prefix = function() return NS.PREFIX end,
    sink   = function(line) print(line) end,
})

-- NS.Print and NS.Util.print MUST be the SAME function object: AceAddon:NewAddon(NS, ...,
-- "AceConsole-3.0") stamps AceConsole's :Print over NS.Print, and core/DropWatcher.lua reclaims it
-- by repointing NS.Print at NS.Util.print (architecture-§2, anti-pattern #36).
NS.Print = printer.Print
NS.Util.print = NS.Print
