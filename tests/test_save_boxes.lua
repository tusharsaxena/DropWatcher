-- tests/test_save_boxes.lua — the text rows of Messages › Templates as the library's save boxes
-- (LibKa0s v1.151.0, options-ui-§36): text is stored on Enter or the Save button alone, unsaved text
-- outlives a redraw and never a profile, and what this addon draws around the boxes follows them.
-- Built on AceGUI edit boxes with the input frame the client's have, which the save box needs; the
-- other settings suites keep the kit's plain ones.

local T = _G.DW_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local ASK, OFFER = "messages.templates.ask", "messages.templates.offer"

-- An enabled addon and the hands of a player on its Templates tab.
local function typing()
    local NS, _, m = T.enableAddon({ mock = function(mock)
        mock.LibStub("AceGUI-3.0").WidgetRegistry.EditBox = function()
            local w = mock.__makeAceGUIWidget("EditBox")
            w.editbox = mock.CreateFrame("EditBox")
            return w
        end
    end })
    local H, gui = NS.addon.Settings.Helpers, m.__libs["AceGUI-3.0"]
    local X = {}
    --- Open Messages › Templates.
    function X.open()
        local ctx = H.__panelFor("messages")
        ctx.panel:Show()
        ctx.panel:__fire("OnShow")
        H.SelectTab("messages", "Templates")
        assertEqual(ctx.activeTab, "Templates")
        X.ctx = ctx
    end
    --- The newest widget of `wtype` whose label or text starts with `prefix`; a live one for a box.
    function X.find(wtype, prefix)
        for i = #gui.__created, 1, -1 do
            local w = gui.__created[i]
            local s = w.labelText or w.text
            if w.type == wtype and type(s) == "string" and s:sub(1, #prefix) == prefix
                and (wtype ~= "EditBox" or H.SaveBoxState(w)) then return w end
        end
        error("no " .. wtype .. " " .. prefix)
    end
    function X.box(kind) return X.find("EditBox", NS.addon.Settings.Editors.TEMPLATE_LABEL[kind] .. " ") end
    function X.type(w, text)
        w.text = text
        w.editbox:__fire("OnTextChanged", true)
        w:__fire("OnTextChanged", text)
    end
    function X.save(w) rawget(w.editbox, "__lkSaveBox").face.save:__fire("OnClick", "LeftButton") end
    function X.state(w) return H.SaveBoxState(w) end
    X.open()
    return NS, H, X, m
end

test("save boxes: a template is stored on Enter or Save alone; leaving, a refresh and a redraw keep it unsaved", function()
    local NS, H, X = typing()
    local stored = NS.Setting(ASK)
    local w = X.box("ask")
    assertEqual(X.state(w), "saved")
    X.type(w, "Spare {item}?")
    w.editbox:__fire("OnEditFocusLost")
    H.RefreshScalars()
    assertEqual(w:GetText(), "Spare {item}?")
    H.RefreshPanel(X.ctx, true)
    w = X.box("ask")
    -- red under: a settings get that answers a copy of messages.templates (the unsaved text's place)
    assertEqual(w:GetText(), "Spare {item}?")
    assertEqual(X.state(w), "unsaved")
    assertEqual(NS.Setting(ASK), stored, "nothing stored yet")
    X.save(w)
    assertEqual(NS.Setting(ASK), "Spare {item}?")
    assertEqual(X.state(w), "justSaved")
    X.type(w, "Need {item}?")
    w:__fire("OnEnterPressed", "Need {item}?")
    assertEqual(NS.Setting(ASK), "Need {item}?")
end)

test("save boxes: an empty template is refused and stays, not saved, until Escape brings the stored one back", function()
    local NS, _, X = typing()
    local stored = NS.Setting(ASK)
    local w = X.box("ask")
    X.type(w, "")
    X.save(w)
    assertEqual(NS.Setting(ASK), stored)
    assertEqual(X.state(w), "unsaved")
    assertEqual(w:GetText(), "")
    w.editbox:__fire("OnEscapePressed")
    assertEqual(w:GetText(), stored)
    assertEqual(X.state(w), "saved")
end)

test("save boxes: text not saved goes when the profile changes, is copied or is reset", function()
    local NS, _, X = typing()
    local own = NS.db:GetCurrentProfile()
    NS.db:SetProfile("Other")
    NS.db:SetProfile(own)
    for _, act in ipairs({
        { "change", function() NS.db:SetProfile("Other") NS.db:SetProfile(own) end },
        { "copy",   function() NS.db:CopyProfile("Other") end },
        { "reset",  function() NS.db:ResetProfile() end },
    }) do
        -- A stored template beside it: AceDB then keeps the profile's templates table over a switch
        -- away and back, and the unsaved text's place with it.
        NS.SchemaRuntime.Set(OFFER, "Yours?")
        X.open()
        X.type(X.box("ask"), "half a message")
        assertEqual(X.state(X.box("ask")), "unsaved", act[1])
        act[2]()
        X.open()
        -- red under: no DropSaveDrafts in reloadProfile (core/DropWatcher.lua)
        assertEqual(X.box("ask"):GetText(), NS.Setting(ASK), act[1])
        assertTrue(X.state(X.box("ask")) ~= "unsaved", act[1])
    end
end)

test("save boxes: a token chip's text is unsaved until Save, and the counter and the preview follow it", function()
    local NS, _, X = typing()
    local stored = NS.Setting(ASK)
    local w = X.box("ask")
    -- The client's Insert: the text moves, then the script fires.
    w.editbox.Insert = function(self, s)
        w.text = w.text .. s
        self:__fire("OnTextChanged", true)
    end
    X.type(w, "Mine? ")
    X.find("Button", "{mygain}"):__fire("OnClick")
    assertEqual(w:GetText(), "Mine? {mygain}")
    assertEqual(X.state(w), "unsaved")
    assertEqual(NS.Setting(ASK), stored)
    assertTrue(w.labelText:find("14 / 255", 1, true) ~= nil, w.labelText)
    X.save(w)
    assertEqual(NS.Setting(ASK), "Mine? {mygain}")
end)

test("save boxes: Escape puts the counter and the preview back with the text, once the box is redrawn too", function()
    local NS, H, X = typing()
    local count = ("%d / 255"):format(#NS.Setting(ASK))
    for _ = 1, 2 do
        local w = X.box("ask")
        X.type(w, "Hi {who}")
        assertTrue(w.labelText:find("8 / 255", 1, true) ~= nil, w.labelText)
        w.editbox:__fire("OnEscapePressed")
        -- red under: no repaint after the library's revert, which AceGUI reports to nobody
        assertTrue(w.labelText:find(count, 1, true) ~= nil, w.labelText)
        H.RefreshPanel(X.ctx, true)
    end
end)

test("save boxes: Reset templates drops the text not saved with the stored one", function()
    local NS, _, X = typing()
    local shipped = NS.C.PROFILE.messages.templates.ask
    X.type(X.box("ask"), "half a message")
    X.find("Button", "Reset templates"):__fire("OnClick")
    -- red under: a refresh alone, which keeps unsaved text
    assertEqual(X.box("ask"):GetText(), shipped)
    assertEqual(X.state(X.box("ask")), "saved")
end)
