-- tests/test_flush_notes.lua — no note on a settings page sits flush on the control below it, and
-- every note's gap is the library's row gap (LibKa0s#127, OptionsWidgets minor 47; the sweep's
-- ISS-LK127 sites for Drop Watcher).
--
-- A schema row gets ROW_VSPACER after its line from the flow engine; a note the host draws with
-- TextRow gets nothing unless it asks for `gapBelow`. Kit.flushNotes (kit 72) reports a text child
-- whose next sibling is neither text, a heading nor a library spacer; the gap cases hold each
-- spacer under a note to O.ROW_VSPACER, where a copied 4 or 6 stood.

local T = _G.DW_TEST
local test, assertTrue, assertEqual = T.test, T.assertTrue, T.assertEqual

local function gui(m) return m.__libs["AceGUI-3.0"] end

-- Show page `key`, click tab `label`, and answer the page's ctx.
local function page(NS, key, label)
    local H = NS.addon.Settings.Helpers
    local ctx = H.__panelFor(key)
    assertTrue(ctx ~= nil, "page " .. key .. " was built")
    ctx.panel:Show()
    ctx.panel:__fire("OnShow")
    for _, b in ipairs(ctx.__tabLayout.buttons) do
        b:__fire("OnClick")
        if ctx.activeTab == label then return ctx end
    end
    assertTrue(false, "no tab labeled " .. label)
end

local function scrollOf(NS, ctx)
    return NS.addon.Settings.Helpers.EnsureScroll(ctx)
end

-- The child after the first text child of `scroll` whose text starts with `prefix`.
local function after(scroll, prefix)
    local kids = scroll.children or {}
    for i, w in ipairs(kids) do
        if type(w.text) == "string" and w.text:sub(1, #prefix) == prefix then return kids[i + 1], w end
    end
    return nil, nil
end

local function isSpacer(NS, w)
    local O = NS.addon.Settings.Helpers
    return w ~= nil and O.__isSpacer ~= nil and O.__isSpacer(w) == true
end

-- Kit.flushNotes over `scroll`, asking THIS build's library which children are its spacers (each
-- T.enableAddon loads a fresh LibKa0s, so the kit's default LibStub would know none of them).
local function flush(NS, scroll)
    return T.flushNotes(scroll, nil, function(w) return isSpacer(NS, w) end)
end

local function flushText(list)
    local out = {}
    for _, e in ipairs(list) do out[#out + 1] = tostring(e.text) .. " -> " .. tostring(e.next) end
    return table.concat(out, " | ")
end

test("flush notes: Messages > Templates has no note flush on a control", function()
    local NS, _, m = T.enableAddon()
    assertTrue(gui(m) ~= nil)
    local ctx = page(NS, "messages", "Templates")
    -- red under: drop `gapBelow = true` from the token note (h.RenderGrid chips under it) or from the
    -- preview's status line (the Reset templates button pair under it), settings/PageEditors.lua
    local found = flush(NS, scrollOf(NS, ctx))
    assertEqual(#found, 0, flushText(found))
end)

test("flush notes: Window > Columns' note takes the row gap, not a copied 6", function()
    local NS = T.enableAddon()
    local ctx = page(NS, "window", "Columns")
    local scroll = scrollOf(NS, ctx)
    assertEqual(#flush(NS, scroll), 0, flushText(flush(NS, scroll)))
    -- red under: the hand-written AddSpacer(scroll, 6) after the note in P.ColumnsNote
    local gap, note = after(scroll, "The full layout's Drops table")
    assertTrue(note ~= nil, "the Columns note")
    assertTrue(isSpacer(NS, gap), "a library spacer under the note")
    assertEqual(gap.height, NS.addon.Settings.Helpers.ROW_VSPACER)
end)

test("flush notes: Drops > Item lists' description takes the row gap above its id list", function()
    local NS = T.enableAddon()
    local ctx = page(NS, "feed", "Item lists")
    local scroll = scrollOf(NS, ctx)
    assertEqual(#flush(NS, scroll), 0, flushText(flush(NS, scroll)))
    -- red under: the raw Label plus AddSpacer(scroll, 6) in settings/ListEditors.lua's drawList
    local tabDesc = NS.addon.Settings.ListEditors.SUBTABS[1].desc
    local gap, note = after(scroll, tabDesc)
    assertTrue(note ~= nil, "the list's description")
    assertTrue(isSpacer(NS, gap), "a library spacer under the description")
    assertEqual(gap.height, NS.addon.Settings.Helpers.ROW_VSPACER)
end)

test("flush notes: Drops > Situations' table sits the row gap under the rows above it", function()
    local NS = T.enableAddon()
    local ctx = page(NS, "feed", "Situations")
    local scroll = scrollOf(NS, ctx)
    local t = ctx.dwSituations
    assertTrue(t ~= nil and t.host ~= nil, "the situation table was built")
    local holder = t.host:GetParent()
    local kids, gap = scroll.children or {}, nil
    for i, w in ipairs(kids) do if w.frame == holder or w == holder then gap = kids[i - 1] end end
    -- red under: the hand-written AddSpacer(scroll, 4) in P.SituationTable
    assertTrue(isSpacer(NS, gap), "a library spacer above the table's holder")
    assertEqual(gap.height, NS.addon.Settings.Helpers.ROW_VSPACER)
end)
