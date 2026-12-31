local addonName, NS = ...
-- core/DropWatcher.lua — AceAddon registration and lifecycle; the one place NS is promoted to an addon.
--
-- Every game event the addon reacts to is declared in NS.FEATURE_EVENTS, so OnEnable and the
-- stand-up register exactly the same list and the stand-down unregisters exactly that list
-- (slash-commands-§7). Feature modules append their rows, and their teardown and rebuild steps
-- (NS.STAND_DOWN / NS.STAND_UP), at file load. The host handlers the launcher, the Master controls
-- rows and the slash verbs share (test mode, lock, the window) live here, so each surface calls the
-- same function.

local DW = LibStub("AceAddon-3.0"):NewAddon(NS, addonName, "AceConsole-3.0", "AceEvent-3.0", "AceTimer-3.0")
NS.addon = DW

-- Reclaim NS.Print from AceConsole's embed: core/CoreSetup.lua published the library printer on
-- NS.Util.print, and the two names must be the same function object (architecture-§2).
NS.Print = NS.Util.print

-- Every game event this addon owns, as { event, handlerMethodName } pairs. Two rows may name the
-- same event; registerFeatureEvents (below) fans it out to both handlers. A row that serves one
-- client carries `clients = { "retail" }` (clients-§4): it is registered, unregistered and replayed
-- only where NS.Compat.ForClient(row.clients) is true, so on the other client it is absent.
NS.FEATURE_EVENTS = NS.FEATURE_EVENTS or {}
NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { "PLAYER_REGEN_DISABLED", "OnCombatStart" }
NS.FEATURE_EVENTS[#NS.FEATURE_EVENTS + 1] = { "PLAYER_REGEN_ENABLED",  "OnCombatEnd" }

-- Teardown and rebuild steps feature modules contribute, run by the latch's two callbacks.
NS.STAND_DOWN = NS.STAND_DOWN or {}
NS.STAND_UP   = NS.STAND_UP or {}

-- Whether a NS.FEATURE_EVENTS row serves this client (no `clients`: both).
local function serves(row)
    return NS.Compat.ForClient(row.clients)
end

--- The declared feature events this client serves, each once, in the order of their first row.
--- @return table names
function NS.FeatureEventNames()
    local names, seen = {}, {}
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        if serves(row) and not seen[row[1]] then
            seen[row[1]] = true
            names[#names + 1] = row[1]
        end
    end
    return names
end

-- The handler method names declared for each event, in row order.
local function handlersByEvent()
    local by = {}
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        if serves(row) then
            by[row[1]] = by[row[1]] or {}
            local list = by[row[1]]
            list[#list + 1] = row[2]
        end
    end
    return by
end

-- AceEvent keeps one handler per event per object, so an event two modules declare
-- (GROUP_ROSTER_UPDATE: the situation edge and the roster) is registered once, on this dispatcher,
-- which calls every declared handler in row order. Built at each registration. Each handler is
-- isolated under NS.Rethrowable (pcall that keeps the raise's stack), so one that raises costs only itself: the rest still run, its error is a
-- debug line (once per handler and error, NS.DebugError), and the first error is raised once the loop is done (the shape of the client's own
-- registrant dispatch and of AceAddon's errorCollector).
local sharedHandlers = {}

function DW:OnSharedFeatureEvent(event, ...)
    local first
    for _, method in ipairs(sharedHandlers[event] or {}) do
        local ok, err = NS.Rethrowable(self[method], self, event, ...)
        if not ok then
            NS.DebugError("Init", method, "raised", err)
            if first == nil then first = err end
        end
    end
    if first ~= nil then error(first, 0) end
end

local function isRejected(event)
    for _, name in ipairs(NS.rejectedEvents) do
        if name == event then return true end
    end
    return false
end

--- The simulator's replay of the registration (modules/Sim.lua's Fire and DeliverForCleanup):
--- every handler NS.FEATURE_EVENTS declares for `event`, in row order, with payload `...`, as the
--- client would call them. An event the client rejected at registration (NS.rejectedEvents) is
--- never delivered, as the client never delivers it, and nor is a row for the other client. Each handler is isolated under pcall, and
--- here a raise is a SIM debug line and is NEVER rethrown (the deliberate difference from
--- DW:OnSharedFeatureEvent above, which rethrows the first error): a simulated event's driver, its
--- sequence and the timeline go on. Answers how many handlers were called.
--- @param event string
--- @return number
function NS.DeliverEvent(event, ...)
    if isRejected(event) then return 0 end
    local n = 0
    for _, row in ipairs(NS.FEATURE_EVENTS) do
        if row[1] == event and serves(row) then
            local ok, err = pcall(DW[row[2]], DW, event, ...)
            if not ok then
                NS.Debug("SIM", "handler %s for %s failed: %s", row[2], event, err)
            end
            n = n + 1
        end
    end
    return n
end

local function registerFeatureEvents(self)
    local by = handlersByEvent()
    sharedHandlers = {}
    for _, event in ipairs(NS.FeatureEventNames()) do
        local list = by[event]
        local method = list[1]
        if #list > 1 then
            sharedHandlers[event] = list
            method = "OnSharedFeatureEvent"
        end
        NS.SafeRegisterEvent(self, event, method, NS.rejectedEvents)
    end
end

-- The stand-down's or stand-up's steps, each isolated (NS.RunIsolated, DW-3): a raising step costs
-- only itself, every later teardown still runs, and the first error is answered for the caller to
-- raise once the rest of its own work is done. Answers nil when every step ran clean.
local function runAll(list, label)
    local ok, err = NS.Rethrowable(NS.RunIsolated, list, "Init", label)
    if not ok then return err end
    return nil
end

local function storedEnabled(self)
    local p = self.db and self.db.profile
    return not (p and p.enabled == false)
end

-- ── stand-down and stand-up (slash-commands-§7) ─────────────────────────────────────────────

--- The latch's standDown: every feature event and every tracked bus registration actually
--- unregistered, test mode ended, and every module's teardown run. The chat command, the
--- dispatcher, the settings category, the launcher and AceDB's callbacks are setup and stay up.
function NS.StandDown()
    for _, event in ipairs(NS.FeatureEventNames()) do DW:UnregisterEvent(event) end
    NS.Bus:StandDown()
    local wasTest = NS.State.testMode == true
    NS.State.testMode = false
    local failed = runAll(NS.STAND_DOWN, "stand-down step")
    -- The first-run skin picker is a frame this addon shows (core/SkinSetup.lua): it goes down
    -- unmarked, a start held for combat with it, and the login fuse is put out, so it comes back
    -- on the stand-up or the next login.
    if NS.HideSkinPicker then NS.HideSkinPicker() end
    if NS.ArmSkinPicker then NS.ArmSkinPicker(false) end
    -- Test mode's end through the window's own hook, so a window test mode opened (the picker's
    -- preview, R6-PV) is not left marked open for the stand-up to show; it runs the show decision.
    if NS.Window then
        if wasTest then NS.Window.OnTestModeChanged(false) else NS.Window.UpdateVisibility() end
    end
    if failed ~= nil then error(failed, 0) end
end

--- The latch's standUp: rebuilt from CURRENT state, because settings may change while off.
function NS.StandUp()
    registerFeatureEvents(DW)
    NS.Bus:StandUp()
    local failed = runAll(NS.STAND_UP, "stand-up step")
    if NS.Window then NS.Window.ApplySettings() end
    -- A session whose login fuse never burned (it started stood down, or stood down before the
    -- fuse) lights it now.
    if NS.ArmSkinPicker then NS.ArmSkinPicker(true) end
    if failed ~= nil then error(failed, 0) end
end

-- ── the shared host handlers ────────────────────────────────────────────────────────────────

-- Repaint any open settings page, so a checkbox follows a change another surface made.
local function refreshPanels()
    local H = DW.Settings and DW.Settings.Helpers
    if H and H.RefreshAll then H.RefreshAll() end
end

-- Why test mode may not turn on now, as the line to print and the log's word, or nil when it may.
local function testModeRefusal()
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then return stoodDown, NS.StoodDownReason() end
    if NS.Compat.InCombatLockdown() then return NS.L["Test mode is not available in combat."], "combat" end
    -- The simulator and test mode are exclusive (simulator spec §1): placeholders are not the engine.
    if NS.Sim:IsActive() then return NS.L["Test mode is not available while a simulation runs."], "simulation" end
    return nil
end

--- Turn test mode on or off (preview-mode). One handler for the Master controls checkbox, the
--- launcher entry and `/dw test`. Refused while stood down, in combat (which also ends it) and
--- while a simulation runs (modules/Sim.lua).
--- @param on boolean
--- @return boolean changed
function NS.SetTestMode(on)
    on = on and true or false
    if on == NS.State.testMode then return false end
    local refusal, why
    if on then refusal, why = testModeRefusal() end
    if refusal then
        NS.Debug("State", "test mode refused: %s", why)
        NS.Print(refusal)
        return false
    end
    NS.State.testMode = on
    NS.Debug("State", "test mode %s", on and "on" or "off")
    -- The placeholder drops (modules/TestMode.lua): filled before the window shows them.
    if NS.TestMode then
        if on then NS.TestMode.Populate() else NS.TestMode.Clear() end
    end
    if NS.Window then NS.Window.OnTestModeChanged(on) end
    -- The toast is placed in test mode; turned off, a test drop's toast goes (modules/Toast.lua).
    if NS.Toast then NS.Toast.OnTestModeChanged(on) end
    refreshPanels()
    return true
end

function NS.ToggleTestMode()
    return NS.SetTestMode(not NS.State.testMode)
end

--- Whether the simulation is on, and the act of `/dw sim`: the one pair the launcher's Sim mode entry
--- (core/LauncherSetup.lua) and Master controls' Sim mode box (settings/Panel.lua, LibKa0s
--- OptionsCompose minor 19) both take, so the three are one act. "On" is the owner's round 7 rule
--- (R7-SIM, LibKa0s releasing.md's R7-L1 list): the Simulation panel is shown OR a sim runs, so the
--- box and the entry read ticked with the panel open and idle, and with a run whose panel was closed.
--- modules/Sim.lua refreshes an open page on the panel's show and hide. NS.Sim is read at call time
--- (modules/Sim.lua builds it later in the load).
--- @return boolean
function NS.IsSimMode()
    local s = NS.Sim
    if type(s) ~= "table" then return false end
    local running = type(s.IsActive) == "function" and s:IsActive() == true
    local shown = type(s.IsPanelShown) == "function" and s:IsPanelShown() == true
    return running or shown
end

--- The bare verb's toggle, on IsSimMode's meaning: from off it runs the bare verb (the status, the
--- usage and the Simulation panel opened), so a tick stays ticked; from on it stops a running sim
--- and closes the panel, so one untick, or one click on the launcher's entry, leaves it unticked.
--- Starting stays the panel's (or `/dw sim start`), so the start's refusals (test mode, combat, an
--- instance, a real group) are untouched.
function NS.ToggleSim()
    local s = NS.Sim
    if type(s) ~= "table" or type(s.RunVerb) ~= "function" then return end
    if not NS.IsSimMode() then return s:RunVerb("") end
    if s:IsActive() then s:RunVerb("stop") end
    s:HidePanel()
end

--- Lock or unlock the window through the write seam, the same write the Lock frame checkbox makes.
--- @param locked boolean
function NS.SetLocked(locked)
    local S = NS.SchemaRuntime
    if not S then return end
    local ok, err = S.Set("locked", locked and true or false)
    if ok == false then return NS.Print(tostring(err)) end
    NS.Print(locked and NS.L["window locked"] or NS.L["window unlocked"])
end

function NS.ToggleLock()
    local S = NS.SchemaRuntime
    NS.SetLocked(not (S and S.Get("locked") == true))
end

--- Show, hide or toggle the main window: the player's own choice for this session.
function NS.ShowWindow()
    if not NS.Window then return end
    if NS.Window.IsShown() then return NS.Window.Open() end
    NS.Timed("window open", "open", NS.Window.Open)   -- the open's TIMING line (PL-R-DropWatcher MEASURE)
end
function NS.HideWindow() if NS.Window then NS.Window.Close() end end
function NS.ToggleWindow() if NS.Window then NS.Window.Toggle() end end
function NS.IsWindowShown() return NS.Window ~= nil and NS.Window.IsShown() end

--- Inspect every other group member, one at a time (design spec §8): the window's Scan group
--- button, and `/dw scan` once it lands (DW-42). Refused while stood down.
--- @return number queued how many members were queued
function NS.ScanGroup()
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        NS.Print(stoodDown)
        return 0
    end
    local n = NS.Inspect.Scan("scan")
    if n > 0 then
        NS.Print(NS.L["Inspecting %d group members, one at a time."]:format(n))
    else
        NS.Print(NS.L["Nothing to inspect: every member's gear is already read, or you are not in a group."])
    end
    return n
end

local function isQualityMode(mode)
    for _, m in ipairs(NS.Constants.QUALITY_MODES) do
        if m == mode then return true end
    end
    return false
end

--- Set the feed's minimum-quality mode (design spec §6.2): the filter bar's Quality control, and
--- the Feed page's row that shares the path, through the write seam. A new mode applies to the drops
--- that arrive after it; the row's reaction repaints the open window.
--- @param mode string one of NS.Constants.QUALITY_MODES
--- @return boolean changed
function NS.SetQualityMode(mode)
    if not isQualityMode(mode) then return false end
    local ok, err = NS.SchemaRuntime.Set("feed.quality.mode", mode)
    if ok == false then NS.Print(tostring(err)) end
    return ok ~= false
end

-- Why an ask was not sent, in words (modules/Asks.lua's refusal reasons, and the core's).
local ASK_REFUSAL = {
    notInGroup = NS.L["%s is not in your group."], self = NS.L["That is your own drop."],
    offline = NS.L["%s is offline."], noTarget = NS.L["The looter is not known."],
    alreadyAsked = NS.L["You already asked %s for it."],
    tooLong = NS.L["The message is longer than chat allows; shorten the ask template."],
    noDrop = NS.L["That drop is gone."],
    collectible = NS.L["Collectibles are judged for you alone."],
    badRequest = NS.L["That request could not be made."],
    secret = NS.L["The message carries a value the game keeps secret."],   -- events-frames-taint-§11 (DW-8)
}

-- A refusal with no words in the tables (F-004): one localized line in chat, the raw key in the
-- debug log only, so chat never prints an internal token.
local function unworded(reason)
    NS.Debug("MSG", "refusal without words: %s", reason)
    return NS.L["It could not be sent."]
end

-- A press refused here, before it reaches the messaging edge (which logs its own refusals): one line
-- with the press, its drop or pending item and the reason, then the state and reason to answer.
local function refusedHere(what, id, reason)
    NS.Debug("MSG", "refused %s, drop %s: %s", what, id, reason)
    return "refused", reason
end

-- A press whose send failed (NS.Asks.Request's `failed`): one chat line in words (DW-1), through
-- NS.Asks.FailureText, so a raw reason key or Lua error never reaches chat.
local function sayFailed(reason)
    NS.Print(NS.L["Not sent: %s"]:format(NS.Asks.FailureText(reason)))
end

--- The name an ask for `drop` is filed under (NS.Asks.Request's and StateOf's `target`): the
--- looter's name, else their GUID; nil for your own drop or a looter with neither.
--- @param drop table a feed record
--- @return string|nil
function NS.AskTargetOf(drop)
    local who = type(drop) == "table" and not drop.isMine and drop.looter
    if type(who) ~= "table" then return nil end
    return who.name or who.guid
end

-- Edit before sending (`messages.editFirst`, design spec §9.2): a fresh press opens the detail
-- card's Edit message box (modules/DetailCard.lua, read at call time) prefilled for this send, in
-- place of sending; the box's Send comes back here with `opts.text`, so it is not opened twice. A
-- press on a queued send still cancels it, and with the window closed (the box lives in it) the send
-- goes as it stands. True when the box opened.
local function editFirst(kind, target, dropID, opts)
    if opts ~= nil or NS.Setting("messages.editFirst") ~= true or not NS.IsWindowShown() then return false end
    if NS.Asks.StateOf(kind, target, dropID) == "queued" then return false end
    return NS.DetailCard.OpenEditor(dropID, kind, target) ~= nil
end

--- Ask a drop's looter for it (design spec §9.2): the Drops row's Ask button and the detail
--- card's, through the messaging edge's Press, so a queued ask is canceled by a second click. A
--- refusal is said in chat; a send confirms itself (modules/Asks.lua). Refused while stood down.
--- With `messages.editFirst` on, a press without `opts` opens the Edit message box instead
--- (state `editing`).
--- @param dropID number
--- @param opts table|nil { text = the edited message } (the detail card's Edit message box)
--- @return string state, string|nil reason (as NS.Asks.Press, or `editing`)
function NS.PressAsk(dropID, opts)
    local L = NS.L
    local rec = NS.LootFeed.Get(dropID)
    local target = NS.AskTargetOf(rec)
    local state, reason
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        state, reason = refusedHere("ask", dropID, NS.StoodDownReason())
    elseif not target then
        state, reason = refusedHere("ask", dropID, rec and "self" or "noDrop")
    elseif editFirst("ask", target, dropID, opts) then
        state = "editing"
    else
        state, reason = NS.Asks.Press("ask", target, dropID, opts)
    end
    if stoodDown then
        NS.Print(stoodDown)
    elseif state == "refused" then
        local why = ASK_REFUSAL[reason]
        why = why and why:format(target or "?") or unworded(reason)
        NS.Print(L["Not asked: %s"]:format(why))
    elseif state == "failed" then
        sayFailed(reason)
    end
    return state, reason
end

-- Why a master-loot ask was not sent, in words (modules/Asks.lua's askML refusals, then the ask's).
local ASK_ML_REFUSAL = {
    isML = NS.L["You are the master looter."], noUpgrade = NS.L["It is not an upgrade for you."],
    noDrop = NS.L["That item is no longer waiting for the master looter."],
    noTarget = NS.L["The master looter is not known."], self = NS.L["You are the master looter."],
    alreadyAsked = NS.L["You already asked %s for it."],
}

--- Who a master-loot ask for pending item `item` is filed under and whispered (NS.Asks.Request's
--- and StateOf's `target`): the roster's whole name for the master looter (`Name-Realm`, or a
--- Forever "First Surname", never split: forever-quirks-§4), else what the item read
--- (NS.Pending.MLTargetOf); a master looter the roster no longer knows is named as the item read
--- them (`Name-Realm`, or the whole Forever name), never by GUID; nil when it read no name
--- (the refusal then reads that the master looter is not known).
--- @param item table|nil a NS.Pending item of kind `ml`
--- @return string|nil
function NS.AskMLTargetOf(item)
    local target = NS.Pending.MLTargetOf(item)
    local m = target and NS.Roster.Resolve(target)
    if m then return m.fullName end
    local ml = target and item.ml
    if not (ml and ml.name) then return nil end
    return ml.realm and (ml.name .. "-" .. ml.realm) or ml.name
end

--- Ask the master looter for an item awaiting them (Forever port design §6, plan DW-FP19): the
--- Rolling now row's and card's Ask, through the messaging edge's Press (kind `askML`, filed
--- against the pending item), so a queued ask is canceled by a second click. A refusal is said in
--- chat (`isML`, `noUpgrade`, `offline`, `alreadyAsked`, `noDrop`, ...); a send confirms itself.
--- Refused while stood down. With `messages.editFirst` on, a press without `opts` opens the Edit
--- message box instead (state `editing`). Auto-ask never calls it.
--- @param pendingID any NS.Pending's item id
--- @param opts table|nil { text = the edited message } (the Edit message box's Send)
--- @return string state, string|nil reason (as NS.Asks.Press, or `editing`)
function NS.PressAskML(pendingID, opts)
    local item = NS.Pending.Get(pendingID)
    local target = NS.AskMLTargetOf(item)
    local state, reason
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        state, reason = refusedHere("master-loot ask", pendingID, NS.StoodDownReason())
    elseif not (item and item.kind == "ml") then
        state, reason = refusedHere("master-loot ask", pendingID, "noDrop")
    elseif not target then
        state, reason = refusedHere("master-loot ask", pendingID, "noTarget")
    elseif editFirst("askML", target, pendingID, opts) then
        state = "editing"
    else
        state, reason = NS.Asks.Press("askML", target, pendingID, opts)
    end
    if stoodDown then
        NS.Print(stoodDown)
    elseif state == "refused" then
        local why = ASK_ML_REFUSAL[reason] or ASK_REFUSAL[reason]
        why = why and why:format(target or "?") or unworded(reason)
        NS.Print(NS.L["Not asked: %s"]:format(why))
    elseif state == "failed" then
        sayFailed(reason)
    end
    return state, reason
end

-- The looter record of a drop that is not yours, or nil.
local function looterOf(dropID)
    local rec = NS.LootFeed.Get(dropID)
    local who = rec and not rec.isMine and rec.looter
    return type(who) == "table" and who or nil
end

--- Inspect a drop's looter again, ahead of the warm-up queue (design spec §8, §11.3): the detail
--- card's Retry inspect. Refused while stood down, and on a collectible (judged for you alone);
--- says in chat when there is nobody to inspect.
--- @param dropID number
--- @return string|nil status NS.Inspect.Request's answer
function NS.RetryInspect(dropID)
    local L = NS.L
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        refusedHere("retry inspect", dropID, NS.StoodDownReason())
        NS.Print(stoodDown)
        return nil
    end
    if NS.Collectibles.IsFeedOnly(NS.LootFeed.Get(dropID)) then   -- judged for you alone: no inspect
        refusedHere("retry inspect", dropID, "collectible")
        NS.Print(L["Collectibles are judged for you alone."])
        return nil
    end
    local who = looterOf(dropID)
    local status = who and who.guid and NS.Inspect.Request(who.guid, NS.Inspect.PRIORITY.looter)
    if not status then
        refusedHere("retry inspect", dropID, "noTarget")
        NS.Print(L["Nobody to inspect for that drop."])
        return nil
    end
    NS.Debug("UI", "retry inspect: drop %s -> %s", dropID, status)
    return status
end

--- Open a trade with a drop's looter (design spec §11.3): the detail card's Trade button, through
--- the trade helper's Open and its guards. A refusal is said in chat.
--- @param dropID number
--- @return boolean ok, string|nil reason (as NS.TradeHelper.Open)
function NS.TradeWithLooter(dropID)
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        refusedHere("trade", dropID, NS.StoodDownReason())
        NS.Print(stoodDown)
        return false, "stoodDown"
    end
    local who = looterOf(dropID)
    local target = who and (who.guid or who.name)
    local ok, reason
    if not target then
        ok, reason = false, "noTarget"
        refusedHere("trade", dropID, reason)
    else
        ok, reason = NS.TradeHelper.Open(target)
    end
    if not ok then
        NS.Print(NS.L["No trade: %s"]:format(NS.TradeHelper.ReasonText(reason) or tostring(reason)))
    end
    return ok, reason
end

-- Why an offer or an announce was refused, in words (modules/Asks.lua's refusal reasons; a failed
-- send is NS.Asks.FailureText's, DW-1).
-- `alone` is this file's own (DW-07): no other player is in your group to take the drop.
local ALONE = NS.L["There is no other player in your group."]
local SEND_REFUSAL = {
    offer = { alreadyAsked = NS.L["You already offered it to %s."], self = NS.L["You cannot offer it to yourself."],
        noTarget = NS.L["That member is not known."], alone = ALONE },
    announce = { alreadyAsked = NS.L["You already announced it."], noDrop = NS.L["That drop is gone."], alone = ALONE },
}

local function sendRefusal(kind, reason, who)
    local why = SEND_REFUSAL[kind][reason] or ASK_REFUSAL[reason]
    return why and why:format(who or "?") or unworded(reason)
end

-- One of your drops by id, or nil.
local function mineOf(dropID)
    local rec = dropID ~= nil and NS.LootFeed.Get(dropID) or nil
    return rec and rec.isMine and rec or nil
end

--- Offer one of your drops to a member (design spec §9.2, §11.4): the Offer panel's Offer button,
--- through the messaging edge's Press, so a queued offer is canceled by a second click. A refusal is
--- said in chat. Refused while stood down, and while no other player is in your group (`alone`,
--- DW-07: NS.WindowOwn.Alone). With `messages.editFirst` on, a press without `opts`
--- opens the Edit message box instead (state `editing`).
--- @param dropID number
--- @param target string the member's "Name-Realm", name or GUID
--- @param opts table|nil { text = the edited message } (the Edit message box's Send)
--- @return string state, string|nil reason (as NS.Asks.Press, or `editing`)
function NS.PressOffer(dropID, target, opts)
    local state, reason
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        state, reason = refusedHere("offer", dropID, NS.StoodDownReason())
    elseif not mineOf(dropID) then
        state, reason = refusedHere("offer", dropID, "noDrop")
    elseif NS.WindowOwn.Alone(mineOf(dropID)) then
        state, reason = refusedHere("offer", dropID, "alone")
    elseif editFirst("offer", target, dropID, opts) then
        state = "editing"
    else
        state, reason = NS.Asks.Press("offer", target, dropID, opts)
    end
    if stoodDown then
        NS.Print(stoodDown)
    elseif state == "refused" then
        NS.Print(NS.L["Not offered: %s"]:format(sendRefusal("offer", reason, target)))
    elseif state == "failed" then
        sayFailed(reason)
    end
    return state, reason
end

--- Announce one of your drops to the group (design spec §9.2, §11.4): the Offer panel's Announce to
--- group, through the messaging edge's Press. A refusal is said in
--- chat. Refused while stood down, and while no other player is in your group (`alone`, DW-07). With
--- `messages.editFirst` on, a press without `opts` opens the Edit message box instead (state
--- `editing`). Post my tradeables never does: its lines are cut to
--- fit the chat limit, so they are sent as they stand.
--- @param dropID number
--- @param opts table|nil { text = the edited message } (the Edit message box's Send)
--- @return string state, string|nil reason (as NS.Asks.Press, or `editing`)
function NS.PressAnnounce(dropID, opts)
    local state, reason
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        state, reason = refusedHere("announce", dropID, NS.StoodDownReason())
    elseif not mineOf(dropID) then
        state, reason = refusedHere("announce", dropID, "noDrop")
    elseif NS.WindowOwn.Alone(mineOf(dropID)) then
        state, reason = refusedHere("announce", dropID, "alone")
    elseif editFirst("announce", nil, dropID, opts) then
        state = "editing"
    else
        state, reason = NS.Asks.Press("announce", nil, dropID, opts)
    end
    if stoodDown then
        NS.Print(stoodDown)
    elseif state == "refused" then
        NS.Print(NS.L["Not announced: %s"]:format(sendRefusal("announce", reason)))
    elseif state == "failed" then
        sayFailed(reason)
    end
    return state, reason
end

local postSeq = 0   -- each Post my tradeables files its lines under a key of its own

-- Send one post's lines as announces under this post's key: the first line now, the rest paced one
-- C.MESSAGE_FLUSH_INTERVAL apart through the queue (DW-6). Stops at the first failure, which stands
-- for the post: the rest would meet it too. Returns the lines sent or queued, and the failure's text.
local function sendPostLines(lines)
    local posted = 0
    for i, text in ipairs(lines) do
        local state, reason = NS.Asks.Request("announce", nil, ("post:%d:%d"):format(postSeq, i),
            { text = text, pace = i > 1 })
        if state ~= "sent" and state ~= "queued" then
            return posted, state == "failed" and NS.Asks.FailureText(reason) or sendRefusal("announce", reason)
        end
        posted = posted + 1
    end
    return posted, nil
end

-- One line for a failed post, never one per line (DW-6): Not announced when nothing went, else
-- how many of the post's lines did.
local function reportPostFailure(posted, total, why)
    local L = NS.L
    if posted == 0 then
        NS.Print(L["Not announced: %s"]:format(why))
    else
        NS.Print(L["Posted %d of %d lines; the rest were not: %s"]:format(posted, total, why))
    end
end

--- Post my tradeables (design spec §11.4): one announce listing every drop of yours you can still
--- trade (in the feed on show), cut at the chat limit into several lines, each sent as an announce
--- through the messaging edge (queued under a restriction, printed in test mode). Refused while no
--- other player is in your group (DW-07), outside test mode.
--- @return number lines posted (sent or queued)
function NS.PostTradeables()
    local L = NS.L
    local stoodDown = NS.StoodDownRefusal()
    if stoodDown then
        NS.Debug("MSG", "refused post my tradeables: %s", NS.StoodDownReason())
        NS.Print(stoodDown)
        return 0
    end
    local testMode = NS.State.testMode == true
    if not testMode and NS.WindowOwn.Alone() then
        NS.Debug("MSG", "refused post my tradeables: alone")
        NS.Print(L["Not announced: %s"]:format(ALONE))
        return 0
    end
    local links = {}
    local feed = testMode and "test" or "live"
    for _, d in ipairs(NS.LootFeed.Drops(feed)) do
        if NS.WindowFilterBar.IsTradeableMine(d) then links[#links + 1] = d.link end
    end
    local lines = NS.MineCells.PostLines(links)
    if #lines == 0 then
        NS.Debug("MSG", "refused post my tradeables: nothing to post")
        NS.Print(L["Nothing to post: none of your drops can be traded now."])
        return 0
    end
    postSeq = postSeq + 1
    local posted, why = sendPostLines(lines)
    if why then reportPostFailure(posted, #lines, why) end
    NS.Debug("UI", "post my tradeables: %d of %d lines", posted, #lines)
    return posted
end

--- Show the window in one layout, `full` or `compact` (compact spec §1): `window.mode` through the
--- write seam. The row's reaction (NS.WindowCompact.OnModeChanged) lets a run's compact override go,
--- since the player chose, and lays the window out. The title-bar toggle, the Window page's Layout
--- row, `/dw compact` and `/dw full` share it.
--- @param mode string
function NS.SetWindowMode(mode)
    NS.Timed("layout " .. tostring(mode), "transition", NS.SchemaRuntime.Set, "window.mode", mode)
end

--- Switch to the other layout from the one in force (the title-bar toggle, `/dw compact`).
function NS.ToggleWindowMode()
    NS.SetWindowMode(NS.WindowCompact.Mode() == "compact" and "full" or "compact")
end

-- Combat ends test mode (preview-mode), both combat edges re-run the window's show decision
-- (General visibility can depend on combat) and both hand the edge to the restriction tracker
-- (modules/Restrictions.lua, design spec §4), which loads below and is read at call time. Feature
-- events, so both are down while stood down.
function DW.OnCombatStart()
    NS.Debug("State", "combat started")
    if NS.Restrictions then NS.Restrictions.OnCombatEdge(true) end
    if NS.State.testMode then
        NS.SetTestMode(false)
        NS.Print(NS.L["Test mode ended: you entered combat."])
    end
    -- The edge itself decides (events-frames-taint-§2): the player's flag can lag it.
    if NS.Window then NS.Window.UpdateVisibility(true) end
end

function DW.OnCombatEnd()
    NS.Debug("State", "combat ended")
    if NS.Restrictions then NS.Restrictions.OnCombatEdge(false) end
    if NS.Window then NS.Window.UpdateVisibility(false) end
    -- A first-run skin picker started in combat shows now (core/SkinSetup.lua).
    if NS.SkinPickerCombatEnd then NS.SkinPickerCombatEnd() end
end

-- ── profiles ────────────────────────────────────────────────────────────────────────────────

-- The three profile events share one reaction: migrations, the incoming profile's skin, panel
-- refresh, the latch re-read (an incoming profile carries its own answer to `enabled`), auto-ask's
-- and the toast's `enabled` re-read (no row reaction runs on a switch) and the window's settings.
local function reloadProfile(self)
    -- The first-run skin picker down first (core/SkinSetup.lua), unmarked: its put-back of a
    -- pending preview must land BEFORE the new profile's skin is applied, never over it.
    if NS.HideSkinPicker then NS.HideSkinPicker() end
    self:RunMigrations()
    -- The new profile's skin, scope and overrides (core/SkinSetup.lua; skinning-§2: a switch, copy
    -- or reset re-applies the choice), after its migrations and before anything rebuilds against
    -- it. Skin:SetChoice repaints every recorded frame and fires OnLooksChanged whether or not the
    -- window was ever built, and it is idempotent, so a profile that names the skin already worn
    -- repaints nothing.
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end
    local S = self.Settings
    local H = S and S.Helpers
    -- Text typed for the old profile and not saved goes, never into the new one (options-ui-§36);
    -- before the refresh, which keeps unsaved text.
    if H and H.DropSaveDrafts then H.DropSaveDrafts() end
    if H and H.RefreshAll then H.RefreshAll() end
    if S and S.RefreshProfilesPage then S.RefreshProfilesPage() end
    if NS.Lifecycle then
        NS.Lifecycle:Set(NS.HOLD_DISABLED, not storedEnabled(self))
        NS.Lifecycle:Reevaluate()
    end
    -- The first-run skin picker: a new or reset profile starts from the defaults, `skin.pickerSeen`
    -- false, so it shows over the new profile's skin; one that has seen it stays down. After the
    -- latch, so a profile with the addon switched off shows nothing.
    if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end
    if NS.AutoAsk then NS.AutoAsk.OnProfileReloaded() end
    if NS.Toast then NS.Toast.OnProfileReloaded() end
    if NS.Glow then NS.Glow.Refresh() end   -- the incoming profile's glow settings
    if NS.IconStyle then NS.IconStyle.Refresh() end   -- and its Window › Icons look
    if NS.Window then NS.Window.ApplySettings() end
end

-- Logged here, once (debug-logging-§10): a profile switch rewrites no row through the write seam.
function DW:OnProfileChanged(_, _, key)
    NS.Debug("Profile", "switched to '%s'", key or self.db:GetCurrentProfile())
    reloadProfile(self)
end

function DW:OnProfileCopied(_, _, source)
    NS.Debug("Set", "copied profile '%s' \226\134\146 '%s'", source, self.db:GetCurrentProfile())
    reloadProfile(self)
end

function DW:OnProfileReset()
    local S = self.Settings
    local n = S and S.ConsumeResetCount and S.ConsumeResetCount()
    if n then
        NS.Debug("Set", "reset profile '%s' to defaults (%d rows)", self.db:GetCurrentProfile(), n)
    else
        NS.Debug("Set", "reset profile '%s' to defaults", self.db:GetCurrentProfile())
    end
    reloadProfile(self)
end

-- Deleting a profile touches the active one's settings in no way: the line is all there is to do.
function DW.OnProfileDeleted(_, _, _, key)
    NS.Debug("Profile", "deleted '%s'", key)
end

-- ── AceAddon lifecycle ──────────────────────────────────────────────────────────────────────

function DW:OnInitialize()
    -- settings/Schema.lua has loaded by ADDON_LOADED, so BuildDefaults exists.
    local S = self.Settings
    local defaults = S and S.BuildDefaults and S.BuildDefaults() or { profile = {} }
    self.db = LibStub("AceDB-3.0"):New(addonName .. "DB", defaults, true)
    NS.db = self.db

    -- Before anything reads the profile (savedvariables-§1).
    self:RunMigrations()
    -- The skin the active profile names (core/SkinSetup.lua), right after the store exists and its
    -- migrations ran: the owner registered at file load, before AceDB, and has worn Ka0s Default
    -- since. Before the launcher, the window or any settings page is built, so the first paint is
    -- already the profile's skin (skinning-§2).
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end
    -- The "Keep history for" confirmation's baseline: the stored window is the confirmed one.
    if NS.HistoryRetention then NS.HistoryRetention.Sync() end

    if self.db.RegisterCallback then
        self.db.RegisterCallback(self, "OnProfileChanged", function(...) self:OnProfileChanged(...) end)
        self.db.RegisterCallback(self, "OnProfileCopied",  function(...) self:OnProfileCopied(...) end)
        self.db.RegisterCallback(self, "OnProfileReset",   function(...) self:OnProfileReset(...) end)
        self.db.RegisterCallback(self, "OnProfileDeleted", function(...) self:OnProfileDeleted(...) end)
    end

    self:RegisterChatCommand(NS.SLASH:sub(2), "OnSlashCommand")
    self:RegisterChatCommand(NS.SLASH_ALIAS:sub(2), "OnSlashCommand")
end

-- The optional integrations, said once when logging is turned on (debug-logging-§8).
local function logDependencies()
    local function state(name) return NS.Compat.IsAddOnLoaded(name) and "loaded" or "absent" end
    -- CanIMogIt serves transmog, Retail's alone (Forever port design §4.4).
    if not NS.Constants.FEATURE.transmog then return NS.DebugAtEnable("Init", "optional: Pawn %s", state("Pawn")) end
    NS.DebugAtEnable("Init", "optional: Pawn %s, CanIMogIt %s", state("Pawn"), state("CanIMogIt"))
end

function DW:OnEnable()
    registerFeatureEvents(self)

    -- Eager category registration (options-ui-§1); bodies stay lazy. First, so a throw below
    -- never costs the panel the player would turn the addon off from.
    if self.Settings and self.Settings.Register then self.Settings.Register() end

    -- The verdict engine's instance (core/VerdictSetup.lua): its event handlers kept and your gear
    -- read, before anything below can judge an item.
    if NS.VerdictEnable then NS.VerdictEnable() end

    -- The launcher needs db.global.minimap, which exists from OnInitialize.
    if NS.Launcher then NS.Launcher:Register() end

    logDependencies()

    -- The roll popup mark's overlays and its one-way hooks on Blizzard's popups (modules/RollPopup.lua,
    -- Forever port design §7): installed once, whatever the latch says; the hooks gate on it.
    if NS.RollPopup then NS.RollPopup.Install() end

    -- The first-run skin picker's login fuse (core/SkinSetup.lua), before the latch: a profile
    -- stored disabled stands down below, which puts it out again.
    if NS.ArmSkinPicker then NS.ArmSkinPicker(true) end

    -- The load-time notice's host (modules/FeedRestore.lua, LN-AD-DropWatcher): before the reload's
    -- PLAYER_ENTERING_WORLD starts the restore, which announces itself.
    if NS.FeedRestore and NS.FeedRestore.HostAnnounce then NS.FeedRestore.HostAnnounce() end

    -- THE LATCH, taken from the stored path. Last, so everything above is up before it can be
    -- taken back down.
    if NS.Lifecycle then NS.Lifecycle:Set(NS.HOLD_DISABLED, not storedEnabled(self)) end
end

--- The [Init] session summary (debug-logging-§5): name, version, schema, profile, then state.
--- @return string
function DW:InitSummary()
    local db = self.db
    local schema  = db and db.global and db.global.schemaVersion
    local profile = (db and db.GetCurrentProfile and db:GetCurrentProfile()) or "?"
    local line = ("%s v%s, schema v%s, profile '%s' (enabled=%s)"):format(
        addonName, tostring(NS.Version()), tostring(schema), tostring(profile),
        tostring(storedEnabled(self)))
    if #NS.rejectedEvents > 0 then
        line = line .. ", rejected events: " .. table.concat(NS.rejectedEvents, ", ")
    end
    return line
end
