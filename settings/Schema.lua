local _, NS = ...
-- settings/Schema.lua — the schema rows and the one write seam every settings path goes through.
--
-- One row per setting drives the panel widget, `/dw list|get|set|reset` and the defaults reset
-- (architecture-§5). The rows are declared by the page files (settings/Panel.lua) and spliced in at
-- load; this file owns the array, the seam, the reactions every surface shares, the defaults tree
-- and the global reset.

local DW = NS.addon
local L  = NS.L
local C  = NS.C

DW.Settings = DW.Settings or {}
local Settings   = DW.Settings
Settings.Schema  = {}
Settings.Helpers = Settings.Helpers or {}
local Schema  = Settings.Schema
local Helpers = Settings.Helpers

local function pout(...) return NS.Print(...) end

local function deepcopy(v)
    if type(v) ~= "table" then return v end
    local c = {}
    for k, val in pairs(v) do c[k] = deepcopy(val) end
    return c
end

-- ── storage that is not a profile path ──────────────────────────────────────────────────────

-- Session-only rows: never SavedVariables. The console's own flag, and test mode's.
local SESSION = {
    ["state.debugConsole"] = {
        get = function()
            local DL = NS.DebugLog
            local spec = DL and DL.ConsoleCheckbox and DL:ConsoleCheckbox()
            return spec and spec.get() or false
        end,
        set = function(v)
            local DL = NS.DebugLog
            local spec = DL and DL.ConsoleCheckbox and DL:ConsoleCheckbox()
            if spec then spec.set(v and true or false) end
        end,
    },
    ["state.testMode"] = {
        get = function() return NS.State.testMode == true end,
        set = function(v) NS.SetTestMode(v and true or false) end,
    },
}

-- The Minimap button row reads and writes LibDBIcon's own `hide` in the GLOBAL store, inverted
-- (launcher-§3). There is no `shown` key anywhere.
local MINIMAP_PATH = "global.minimap.shown"
Settings.MINIMAP_PATH = MINIMAP_PATH
local function minimapStore()
    local db = DW.db
    return db and db.global and db.global.minimap
end
-- How long the History tab keeps its groups (feedback-2 spec §5) is account-wide, beside the data:
-- `global.history.retentionDays` (modules/HistoryRetention.lua). A profile switch, copy or reset
-- never changes it.
local HISTORY_RETENTION_PATH = "global.history.retentionDays"
Settings.HISTORY_RETENTION_PATH = HISTORY_RETENTION_PATH
local function historyStore(create)
    local g = DW.db and DW.db.global
    if not g then return nil end
    if create and type(g.history) ~= "table" then g.history = {} end
    return type(g.history) == "table" and g.history or nil
end

local GLOBAL = {
    [MINIMAP_PATH] = {
        get = function()
            local t = minimapStore()
            return not (t and t.hide)
        end,
        set = function(v)
            v = v and true or false
            local t = minimapStore()
            if t then t.hide = not v end
            if NS.Launcher then NS.Launcher:SetShown(v) end
        end,
        backing = { "minimap", "hide" },
    },
    [HISTORY_RETENTION_PATH] = {
        get = function()
            local h = historyStore(false)
            return h and h.retentionDays
        end,
        set = function(v)
            local h = historyStore(true)
            if h then h.retentionDays = v end
        end,
        backing = { "history", "retentionDays" },
    },
}

-- The per-character rows: AceDB's `db.char`, which no profile switch, copy or reset reaches.
-- Comparison › Scoring › Role (WoW Forever alone, Forever port design §11.4) is LibKa0s-Role's override in
-- `db.char.role`, through NS.Compat.SetRoleOverride. Its values are the CLI's lower-case words;
-- `auto` is no override, so Role.Resolve's ladder answers.
local ROLE_PATH = "char.role"
Settings.ROLE_PATH = ROLE_PATH
local ROLE_OF_CHOICE = { tank = "TANK", healer = "HEALER", damage = "DAMAGER" }
local CHOICE_OF_ROLE = { TANK = "tank", HEALER = "healer", DAMAGER = "damage" }
Settings.ROLE_OF_CHOICE = ROLE_OF_CHOICE

local CHAR = {
    [ROLE_PATH] = {
        get = function()
            local store = NS.Compat.RoleStore()
            return store and CHOICE_OF_ROLE[store.override] or "auto"
        end,
        set = function(v)
            NS.Compat.SetRoleOverride(ROLE_OF_CHOICE[v])
        end,
    },
}

--- Bind get/set closures onto the rows whose storage is not a profile path.
--- @param rows table
function Settings.StampClosureRows(rows)
    for _, row in ipairs(rows or {}) do
        local path = type(row) == "table" and row.path or nil
        local spec = SESSION[path] or GLOBAL[path] or CHAR[path]
        if spec then
            row.get = spec.get
            row.set = spec.set
        end
    end
end

-- ── the reactions every surface shares ──────────────────────────────────────────────────────

local function applyWindow()
    if NS.Window then NS.Window.ApplySettings() end
end

-- What a write to each Master controls path does, whichever surface made it: the panel checkbox,
-- the CLI, the launcher or a host verb. settings/Panel.lua binds these as the composed rows'
-- onChange; on a load where the composers are hollow the same paths are written through
-- (`writeThrough` below) and `announce` runs the same reaction.
Settings.REACTIONS = {
    enabled    = function(v)
        if NS.Lifecycle then NS.Lifecycle:Set(NS.HOLD_DISABLED, v == false) end
    end,
    visibility = applyWindow,
    scale      = applyWindow,
    alpha      = applyWindow,
    locked     = applyWindow,
}

local function announce(row, path, value)
    if row.writeThrough then
        local react = Settings.REACTIONS[path]
        if react then react(value) end
    end
    if Helpers.RefreshAll then Helpers.RefreshAll() end
end

-- ── the write seam ──────────────────────────────────────────────────────────────────────────

-- The panel checkbox, the CLI, the launcher and the resets all land in S.Set.
local S = Settings.SchemaLib:New{
    rows         = Schema,
    resolveRoot  = function() return DW.db and DW.db.profile, 1 end,
    announce     = announce,
    debug        = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,
    debugEnabled = function() return NS.State.debug == true end,
    print        = pout,
    -- options-ui-§1 route (a): the host verbs that write a composed row still land on a load where
    -- the composer is hollow.
    writeThrough = { "enabled", "locked" },
    -- The minimap button is a per-installation display preference: neither reset may touch it. The
    -- two item lists are a hand-built record, not a default to throw away, so the Drops page's
    -- Defaults keeps them (plan #13, Q9); Reset all settings, a profile reset, still empties them,
    -- and `/dw reset feed.whitelist` (a named single-row reset) still works. WoW Forever's Role row is
    -- per character and drawn on Comparison › Scoring: that page's Defaults keeps it, as no reset
    -- reached it while it was General's (settings rework 2026-12-09), and `/dw reset char.role` still works.
    resetExempt  = { [MINIMAP_PATH] = true, ["feed.whitelist"] = true, ["feed.blacklist"] = true,
                     [ROLE_PATH] = true },
}
NS.SchemaRuntime = S

Helpers.Get, Helpers.Set, Helpers.FindSchema, Helpers.ApplyDefault =
    S.Get, S.Set, S.FindRow, S.ApplyDefault
Settings.ConsumeResetCount = S.ConsumeResetCount

--- A setting's value through the seam: the stored one, or the row's default (defaults/Profile.lua)
--- while there is no database yet. The one read every module's settings go through.
--- @param path string
--- @return any
function NS.Setting(path)
    local v = S.Get(path)
    if v == nil then v = S.Default(path) end
    return v
end

--- One settings page's rows, in schema order: those whose `page` is `pageKey`.
--- @param pageKey string
--- @return table
function Settings.RowsForPage(pageKey)
    local out = {}
    for _, row in ipairs(Schema) do
        if row.page == pageKey then out[#out + 1] = row end
    end
    return out
end

local function countKeys(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

--- How `/dw list|get|set|reset` render a value: a `map` row as its entry count (its editor is the
--- panel's), a row with a `zeroText` names what its 0 means (`window.fontSize`'s `0 (Default)`),
--- every other row through the library's own formatter.
--- @param row table
--- @param v any
--- @param format function the library's FormatValue
--- @return string
function Settings.FormatValue(row, v, format)
    if type(row) ~= "table" then return format(row, v) end
    if row.type == "map" and type(v) == "table" then
        return ("{%d}"):format(countKeys(v))
    end
    if row.zeroText and v == 0 then
        return ("%s (%s)"):format(format(row, v), row.zeroText)
    end
    return format(row, v)
end

-- `map` is a whole-value table row (architecture-§5's value route): the per-spec weights and
-- undesired-type sets, validated and written whole through the seam, drawn by their own editors.
-- `color` is the upgrade glows' swatches (feedback-21), drawn by the library's color picker.
local VALID_TYPES = { bool = true, number = true, string = true, map = true, color = true }

-- A row carrying BOTH its own get and set owns its storage, so there is no defaults entry at its
-- path: answering nil makes the library skip the resolution check for it (the session rows, and
-- the Minimap button row, whose backing key is resolved explicitly below). Every other row's path
-- must resolve against the profile defaults tree (architecture-§5).
local function defaultsRootFor(profileDefaults)
    return function(_, row)
        if row and type(row.get) == "function" and type(row.set) == "function" then return nil end
        return profileDefaults, 1
    end
end

-- Each global closure row's backing key must resolve in the GLOBAL defaults: the Minimap button
-- row's is LibDBIcon's `hide` (launcher-§3), Keep history for's its own key.
local function globalBackingMissing(defaults)
    local missing = 0
    for path, spec in pairs(GLOBAL) do
        local node = defaults.global
        for _, seg in ipairs(spec.backing) do
            if type(node) == "table" then node = node[seg] else node = nil end
        end
        if node == nil then
            pout("|cffff0000schema error|r: " .. path .. ": backing key `global."
                .. table.concat(spec.backing, ".") .. "` does not resolve against the defaults")
            missing = missing + 1
        end
    end
    return missing
end

--- Validate every row; returns the error count plus the paths that do not resolve against the
--- defaults. The `schema error` lines are developer diagnostics for a malformed row, not
--- player-facing text, so they stay literal (not through NS.L).
--- @return number
function Helpers.ValidateSchema()
    local defaults = Settings.BuildDefaults()
    local errors, _, missing = S.Validate{
        types        = VALID_TYPES,
        defaultsRoot = defaultsRootFor(defaults.profile),
    }
    errors = errors + (missing or 0) + globalBackingMissing(defaults)
    for i, def in ipairs(Schema) do
        if type(def) == "table" and type(def.label) ~= "string" then
            pout("|cffff0000schema error|r: row #" .. i .. " (" .. tostring(def.path or "<no path>")
                .. "): missing or non-string `label`")
            errors = errors + 1
        end
    end
    return errors
end

-- ── defaults and the global reset ───────────────────────────────────────────────────────────

--- The AceDB defaults tree: defaults/Profile.lua's two scopes, then every stored schema row.
--- @return table
function Settings.BuildDefaults()
    local out = {
        profile = deepcopy(C.PROFILE),
        global  = deepcopy(C.GLOBAL_DEFAULTS),
    }
    for _, def in ipairs(Schema) do
        if def.path and not def.sessionOnly and not GLOBAL[def.path] and not CHAR[def.path] then
            local segs = {}
            for part in string.gmatch(def.path, "[^.]+") do segs[#segs + 1] = part end
            local parent = out.profile
            for i = 1, #segs - 1 do
                parent[segs[i]] = parent[segs[i]] or {}
                parent = parent[segs[i]]
            end
            parent[segs[#segs]] = deepcopy(def.default)
        end
    end
    return out
end

-- A profile reset reaches neither the global rows nor the per-character ones, so neither is counted.
local function notGlobal(row) return not (GLOBAL[row.path] or CHAR[row.path]) end

--- The global reset IS a profile reset (options-ui-§12); the walk keeps only session rows.
--- @param row table
--- @return boolean
function Settings.VetoedFromResetAll(row)
    return row.page == "profiles" or not row.sessionOnly
end

function Helpers.RestoreAllDefaults()
    local db = DW.db
    if db and db.ResetProfile then
        local ok, err = NS.Rethrowable(S.ResetCounted, function() db:ResetProfile() end, notGlobal)
        if not ok then
            NS.Debug("Set", "reset profile '%s' to defaults (stopped by an error)", db:GetCurrentProfile())
            error(err, 0)
        end
    end
    S.BulkRun("reset", "profile", function(info)
        info.profileReset = true
        for _, def in ipairs(Schema) do
            if not Settings.VetoedFromResetAll(def) then S.ApplyDefault(def) end
        end
    end)
end

function Helpers.RefreshAll()
    local H = Settings.Helpers
    if H and H.RefreshScalars then H.RefreshScalars() end
end

Settings.RESET_POPUP = "DROPWATCHER_RESET_ALL"

--- A settings-page confirmation's combat refusal (options-ui-§2, LibKa0s v1.130.0, Options minor 41):
--- the popup sits above the page's combat cover, so its accept can arrive mid-pull past the write
--- seam. Asked on the press before StaticPopup_Show and again at the top of OnAccept; true when
--- refused, and then the library has printed its gray notice (once per combat) and written the one
--- `Cfg` line, so the caller returns having written nothing and says nothing of its own. False
--- without the library (its stub refuses nothing: there is no page to press).
--- @param kind string  the refused act's verb ("reset", "purge", "prune")
--- @param subject string  its object
--- @return boolean refused
function Settings.RefusedInCombat(kind, subject)
    local H = Settings.Helpers
    return type(H) == "table" and type(H.RefuseInCombat) == "function" and H.RefuseInCombat(kind, subject) == true
end

-- The data Reset all settings' popup carries when a settings-page control opened it (the Master
-- controls button, General's header Defaults): its Yes refuses in combat. `/dw resetall` opens the
-- same popup without it, as the slash surface keeps the addon's own rule (options-ui-§2).
Settings.RESET_FROM_PANEL = { panel = true }

function Settings.EnsureResetPopup()
    if Settings._resetPopupRegistered then return end
    Settings._resetPopupRegistered = true
    StaticPopupDialogs[Settings.RESET_POPUP] = {
        text         = L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."],
        button1      = YES or "Yes",
        button2      = NO  or "No",
        timeout      = 0,
        whileDead    = true,
        hideOnEscape = true,
        preferredIndex = 3,   -- clear of the slots Blizzard's own popups take first
        OnAccept     = function(_, data)
            if data == Settings.RESET_FROM_PANEL and Settings.RefusedInCombat("reset", "all settings") then
                return
            end
            Helpers.RestoreAllDefaults()
            pout(L["all settings reset to defaults"])
        end,
    }
end
