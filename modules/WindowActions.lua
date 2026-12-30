local _, NS = ...
-- modules/WindowActions.lua — the Drops table's action buttons (design spec §11.1), peeled out of
-- modules/WindowGroup.lua (DRW-30) and published on NS.WindowGroup beside the rest of the table: the
-- tone an Ask, Offer or Announce button wears (WG.ToneButton, every such button in both layouts), what
-- a drop's button says (WG.Action, WG.AskState) and the Actions cell, built and painted
-- (WG.ActionsCell, WG.PaintActions; WindowGroup's rows call both when they are made and repainted).
-- The press itself is NS.WindowOwn.PressAction's.

NS.WindowGroup = NS.WindowGroup or {}
local WG = NS.WindowGroup
local K  = NS.Constants.WINDOW
local C  = NS.Constants
local L  = NS.L
local WC = NS.WindowCells

local function tipOf(frame)
    return unpack(frame.tipLines or {})
end

--- Color an action button's label and mark by whose move it is (feedback-4 spec §1): red your
--- move (cyan for an Offer, feedback-6 spec §2), yellow waiting on someone else, green done
--- (WindowCells.ActionTone); white for a state that is none of them. Every Ask, Offer and Announce
--- button goes through here, in both layouts.
--- @param b table a Window.TextButton (`b.label`, `b.art`)
--- @param state string|nil the button's state (WindowCells.ActionTone's key)
--- @param kind string|nil `offer` for a button that reads Offer
function WG.ToneButton(b, state, kind)
    local tone = NS.WindowCells.ActionTone(state, kind)
    local c = tone and C.TONE[tone]
    b.tone = c and tone or nil
    if not c then
        -- Untoned: the skin's button look. A bare `{ label }` (a suite's) has no window button.
        if b.art then return NS.WindowTitleBar.PaintButtonLook(b) end
        return b.label:SetTextColor(NS.SkinColor("btn.text"))
    end
    b.label:SetTextColor(c.r, c.g, c.b)
    if b.art then b.art:SetVertexColor(c.r, c.g, c.b) end
end

--- The ask's state and reason; `traded` once the history settled the drop received (History.lua).
function WG.AskState(drop)
    local target = NS.AskTargetOf(drop)
    if not target then return NS.History.AskState(drop, "ready") end
    return NS.History.AskState(drop, NS.TestMode.AskState(drop, NS.Asks.StateOf("ask", target, drop.id)))
end

--- A row's action (both layouts): your own drop's Offer (NS.WindowOwn.Offer), else the Ask
--- (WindowCells.Ask's look in the ask's state).
--- @param drop table
--- @return table WindowCells.Ask's shape (`offer` true for an Offer)
function WG.Action(drop)
    if drop.isMine then return NS.WindowOwn.Offer(drop) end
    local state, reason = WG.AskState(drop)
    return WC.Ask(drop, state, reason, NS.Setting("messages.transmogAsk") == true)
end

--- Paint a row's Actions cell for `drop`: its button's words, mark, state, tone and tooltip.
--- @param f table WG.ActionsCell's
--- @param drop table
function WG.PaintActions(f, drop)
    local a = WG.Action(drop)
    f.ask.dropId, f.ask.offer = drop.id, a.offer == true
    NS.Window.SetButtonMark(f.ask, a.text, a.icon)   -- No action where there is none (feedback-11 spec §1)
    f.ask:SetEnabled(a.enabled)
    f.ask:SetAlpha(a.enabled and 1 or 0.6)
    f.ask.tipLines = a.tip
    f.ask.state = a.state
    WG.ToneButton(f.ask, a.state, a.kind)
end

--- A row's Actions cell: its one button, which acts through NS.WindowOwn.PressAction.
--- @param row table
--- @return table the cell (`ask` the button)
function WG.ActionsCell(row)
    local f = CreateFrame("Frame", nil, row)
    f.key = "actions"
    f.ask = NS.Window.TextButton(f, K.ASK_W, "chat", L["Ask"], function(b) NS.WindowOwn.PressAction(b) end)
    f.ask:SetPoint("LEFT", f, "LEFT", 0, 0)
    NS.WindowRows.RaiseAction(f.ask, row)   -- over the row's text cells (rolls UX spec §3.1)
    NS.Window.AttachTooltip(f.ask, function() return tipOf(f.ask) end)
    return f
end
