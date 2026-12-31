-- tests/test_settings_pages.lua — the settings pages of design spec §12.2 (regrouped by
-- feedback-24): the page list and each page's strip, the rows each page draws, the dimmed rows, the
-- Drops › Situations' table, Drops › Quality's "in force now" readout, the Comparison page's per-spec
-- editors, the Messages page's template editors (live counters, token chips, preview, Reset
-- templates), Drops › Retention's storage readout and Purge history… under Keep history for (options-ui-§21), the
-- Window › Columns note, each page's Defaults button, and
-- the pure halves of the editors (settings/Editors.lua). Built headless under the kit's AceGUI
-- recorder: a page's body is drawn on its first OnShow, and a tab is reached by clicking the
-- strip's button.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

-- The pages after the landing page, and each page's strip, in order. Stated here rather than read
-- from the rows, so a tab that moves is a named failure.
local PAGES = {
    -- "Appearance" is the Skin tab's key (the library labels it "Skin"; tests/test_skin_setup.lua).
    -- The same on both clients since the settings rework of 2026-12-09 moved WoW Forever's Role tab
    -- to Comparison › Scoring (tests/test_role_override.lua pins where it went).
    { key = "general",    title = "General",    strip = { "Master controls", "Simulator", "Window", "Appearance", "Keybindings" } },
    -- item 020 folded the Situations page into Drops as its first tab (DRO-L01).
    { key = "feed",       title = "Drops",      strip = { "Situations", "Quality", "Items", "Item lists", "Retention", "Rolls" } },
    { key = "comparison", title = "Comparison", strip = { "Scoring", "Weights", "Unwanted types" } },
    { key = "messages",   title = "Messages",   strip = { "Sending", "Auto-ask", "Templates" } },
    { key = "window",     title = "Window",     strip = { "Layout", "Columns", "Starting view", "Icons" } },
    { key = "alerts",     title = "Alerts",     strip = { "Toast", "Upgrade glow" } },
}

local function gui(m) return m.__libs["AceGUI-3.0"] end

local function created(m, from)
    local out, list = {}, gui(m).__created
    for i = from + 1, #list do out[#out + 1] = list[i] end
    return out
end

-- Show a page and answer its ctx and the widgets its first render drew.
local function open(NS, m, key)
    local H = NS.addon.Settings.Helpers
    local ctx = H.__panelFor(key)
    assertTrue(ctx ~= nil, "page " .. key .. " was built")
    local before = #gui(m).__created
    ctx.panel:Show()
    ctx.panel:__fire("OnShow")
    return ctx, created(m, before)
end

-- Click a tab and answer the widgets that render drew. BY POSITION, as the strip's buttons come
-- back in tab order, then checked against the tab the library says is active.
local function tab(m, ctx, label)
    local before = #gui(m).__created
    for _, b in ipairs(ctx.__tabLayout.buttons) do
        b:__fire("OnClick")
        if ctx.activeTab == label then return created(m, before) end
        before = #gui(m).__created
    end
    assertTrue(false, "no tab labeled " .. label)
end

local function find(list, wtype, label)
    for _, w in ipairs(list) do
        if w.type == wtype and (w.labelText == label or w.text == label) then return w end
    end
end

local function findPrefix(list, wtype, prefix)
    for _, w in ipairs(list) do
        local l = w.labelText or w.text
        if w.type == wtype and type(l) == "string" and l:sub(1, #prefix) == prefix then return w end
    end
end

-- The strip's tabs in order, read as the active tab each button selects, then back to the first.
local function stripOf(ctx)
    local out, buttons = {}, ctx.__tabLayout.buttons
    out[1] = ctx.activeTab
    for i = 2, #buttons do
        buttons[i]:__fire("OnClick")
        out[i] = ctx.activeTab
    end
    ctx.__tabLayout.buttons[1]:__fire("OnClick")
    return out
end

-- The drawn widgets' heading texts, in draw order, joined by "|".
local function headingsOf(drawn)
    local heads = {}
    for _, w in ipairs(drawn) do if w.type == "Heading" then heads[#heads + 1] = w.labelText or w.text end end
    return table.concat(heads, "|")
end

-- The flow line holding a widget, among the widgets a render drew.
local function lineOf(list, w)
    for _, g in ipairs(list) do
        for _, c in ipairs(g.children or {}) do
            if c == w then return g end
        end
    end
end

-- ── the pages and their strips ──────────────────────────────────────────────────────────────

test("pages: General, Drops, Comparison, Messages, Window and Alerts are built, in that order, on both clients", function()
    local NS = T.enableAddon()
    local built = {}
    for _, p in ipairs(NS.addon.Settings.Helpers.__pages()) do
        if p.key ~= "profiles" then built[#built + 1] = p.key end
    end
    local want = {}
    for i, p in ipairs(PAGES) do want[i] = p.key end
    assertEqual(table.concat(built, ","), table.concat(want, ","))
end)

test("pages: each page's strip is its own tabs, one per group, in declaration order", function()
    local NS, _, m = T.enableAddon()
    for _, p in ipairs(PAGES) do
        local ctx = open(NS, m, p.key)
        -- red under: rowsForPage answering the whole schema, which gave General fifteen tabs
        assertEqual(table.concat(stripOf(ctx), "|"), table.concat(p.strip, "|"), p.key)
    end
end)

test("pages: a page's rows are the rows whose page is its key", function()
    local NS = T.enableAddon()
    local S = NS.addon.Settings
    for _, p in ipairs(PAGES) do
        local rows = S.RowsForPage(p.key)
        assertTrue(#rows > 0, p.key .. " has rows")
        for _, row in ipairs(rows) do assertEqual(row.page, p.key, row.path) end
    end
end)

test("pages: every schema row with a page but the Profiles page's is drawn by one of these pages", function()
    local NS = T.enableAddon()
    local keys = {}
    for _, p in ipairs(PAGES) do keys[p.key] = true end
    for _, row in ipairs(NS.addon.Settings.Schema) do
        assertTrue(keys[row.page] == true, tostring(row.path) .. " is on a registered page")
    end
end)

-- ── Drops › Situations (General › When to show and Trade › Rules until feedback-24; its own page
-- until item 020) ────────────────────────────────────────────────────────────────────────────

-- Drops › Situations drawn with its table's frames recorded: a panel marked as the window's tree
-- has its children decorated by the mock (tests/wow_mock.lua), so the table's text and stripes
-- can be read back. The tab is the page's first, so its first render, and the mark goes on before
-- the show. Answers the ctx, the tab's widgets and the table.
local function whenToShow(NS, m)
    NS.addon.Settings.Helpers.__panelFor("feed").panel.__dwTree = true
    local ctx, drawn = open(NS, m, "feed")
    assertEqual(ctx.activeTab, "Situations", "the Drops page opens on its Situations tab")
    return ctx, drawn, ctx.dwSituations
end

-- The page rendered again, as a profile switch or a sub-strip click does; answers what it drew.
local function rerender(NS, m, ctx)
    local before = #gui(m).__created
    NS.addon.Settings.Helpers.RefreshPanel(ctx, true)
    return created(m, before)
end

test("situations: the global Auto-open row, then one table line per situation and no per-situation rows", function()
    local NS, _, m = T.enableAddon()
    local _, drawn, t = whenToShow(NS, m)
    assertTrue(find(drawn, "CheckBox", "Auto-open the window") ~= nil, "the master auto-open first")
    -- Two subjects, two headings (options-ui-§7, settings rework 2026-12-09 D2), and none per situation;
    -- Retail adds the loot-spec reminder's heading between them (DW-7, Retail only).
    -- red under: the rows still drawn by the flow engine, a heading and three widgets apiece; or the
    -- tab back to no headings at all
    assertEqual(headingsOf(drawn), T.forever and "Opening and closing|Tracking"
        or "Opening and closing|Loot specialization|Tracking", "the tab's headings, in order")
    for _, w in ipairs(drawn) do
        assertFalse(w.labelText == "Track" or w.labelText == "Quality", "no per-situation row")
        assertFalse(w.labelText == "Mythic+", "no loot rule row of its own")
    end
    assertTrue(t ~= nil, "the table is drawn")
    local S = NS.Constants.SITUATIONS
    assertEqual(#t.rows, #S)
    for i, s in ipairs(S) do
        assertEqual(t.rows[i].label:GetText(), NS.WindowFooter.SituationLabel(s.key), s.key)
    end
    -- Per client (Forever port design §4.4): WoW Forever's table has its five situations alone.
    local labels = {}
    for i, r in ipairs(t.rows) do labels[i] = r.label:GetText() end
    if T.forever then
        assertEqual(table.concat(labels, "|"), "Dungeon|Raid|PvP|Open world group|Solo")
    else
        assertEqual(table.concat(labels, "|"),
            "Mythic+|Dungeon|Follower dungeon|Raid Finder|Raid|Delve|Scenario|PvP|Open world group|Solo")
    end
end)

-- Rolls UX design §3.6 (RX-10): Auto-close and its seconds on the line beneath Auto-open the window,
-- dimmed while it is off.
test("situations: Auto-close the window and its seconds sit on the line beneath Auto-open the window", function()
    local NS, _, m = T.enableAddon()
    local _, drawn = whenToShow(NS, m)
    local open_ = find(drawn, "CheckBox", "Auto-open the window")
    local close = find(drawn, "CheckBox", "Auto-close the window")
    local secs = find(drawn, "Slider", "Auto-close delay (seconds)")
    assertTrue(open_ ~= nil and close ~= nil and secs ~= nil, "all three drawn")
    -- red under: the auto-close checkbox paired with Auto-open on its line
    assertTrue(lineOf(drawn, open_) ~= lineOf(drawn, close), "Auto-close starts its own line")
    assertEqual(lineOf(drawn, close), lineOf(drawn, secs), "its seconds beside it")
    assertFalse(close.disabled == true, "live while auto-open is on")
    NS.SchemaRuntime.Set("autoOpen", false)
    local again = rerender(NS, m, NS.addon.Settings.Helpers.__panelFor("feed"))
    assertTrue(find(again, "CheckBox", "Auto-close the window").disabled == true, "auto-open off dims it")
    assertTrue(find(again, "Slider", "Auto-close delay (seconds)").disabled == true, "and its seconds")
end)

test("situations: five gold, left-aligned column headers, and a stripe on every second line", function()
    local NS, _, m = T.enableAddon()
    local _, _, t = whenToShow(NS, m)
    local names = {}
    for i, fs in ipairs(t.headers) do
        names[i] = fs:GetText()
        assertEqual(fs.__template, "GameFontNormalSmall")
        local r, g, b = fs:GetTextColor()
        assertTrue(r > 0.8 and g > 0.7 and b < 0.5, "gold")
    end
    -- The Loot rule column is Retail's alone (Forever port design §4.4): Forever has one rule.
    assertEqual(table.concat(names, "|"), T.forever and "Situation|Track|Auto-open|Quality"
        or "Situation|Track|Auto-open|Quality|Loot rule")
    for i, r in ipairs(t.rows) do
        assertEqual(r.stripe:IsShown() == true, i % 2 == 0, "stripe on line " .. i)
        assertEqual(r.label.__template, "GameFontHighlightSmall")
    end
end)

test("situations: the five columns fit beside the panel's scroll gutter, Loot rule included (DW-02)", function()
    -- image-38: the Loot rule dropdown ran past the panel's scroll gutter (460 + 150 = 610 units,
    -- about 600 usable). Owner ruling D-18: columns {8, 128, 188, 262, 424}, both dropdowns 150,
    -- so the table ends at 574, clear of the gutter whatever the skin's face.
    -- red under: SIT_COL.rule = 460 (the table ends at 610, past SIT_TABLE_W).
    local NS, _, m = T.enableAddon()
    local P = NS.addon.Settings.PageEditors
    local C, W = P.SIT_COL, P.SIT_WIDTHS
    local order = { "situation", "track", "autoOpen", "quality", "rule" }
    local xs = {}
    for i, k in ipairs(order) do xs[i] = C[k] end
    assertEqual(table.concat(xs, ","), "8,128,188,262,424", "D-18's columns")
    assertEqual(W.quality, 150); assertEqual(W.rule, 150)
    for i = 2, #order do assertTrue(xs[i] > xs[i - 1], order[i] .. " sits right of " .. order[i - 1]) end
    assertTrue(C.quality + W.quality < C.rule, "the Quality dropdown ends before Loot rule starts")
    assertTrue(C.rule + W.rule <= P.SIT_TABLE_W, "the Loot rule dropdown ends inside the table")
    assertTrue(P.SIT_TABLE_W <= 600, "the table fits the ~600 units the panel leaves beside its gutter")
    -- Drawn: each header at its column (the cells share SIT_COL), each dropdown at its width. WoW
    -- Forever draws no Loot rule column (Forever port design §4.4).
    local _, _, t = whenToShow(NS, m)
    local drawn = T.forever and { "situation", "track", "autoOpen", "quality" } or order
    assertEqual(#t.headers, #drawn)
    for i, k in ipairs(drawn) do
        local x = t.headers[i].__points[1][4]   -- the mock's regions record their points
        assertEqual(x, C[k], k .. "'s header sits over its cells")
    end
    local row = t.rows[1]
    for _, k in ipairs(T.forever and { "quality" } or { "quality", "rule" }) do
        assertEqual(row[k].width, W[k], k .. " dropdown width")   -- the kit's AceGUI fake records it
    end
    if T.forever then assertNil(row.rule, "no Loot rule cell") end
end)

-- Each situation's table line, per client (Forever port design §4.4: WoW Forever has its five), and
-- the first line's key (Mythic+ on Retail, Dungeon on Forever).
local SIT_KEYS = T.forever and { "dungeon", "raid", "pvp", "openWorldGroup", "solo" }
    or { "mythicPlus", "dungeon", "followerDungeon", "raidLFR", "raid", "delve", "scenario", "pvp", "openWorldGroup", "solo" }
local LINE = {}
for i, key in ipairs(SIT_KEYS) do LINE[key] = i end
local FIRST = SIT_KEYS[1]

test("situations: each cell paints its stored value, and a toggle writes its path", function()
    local NS, _, m = T.enableAddon()
    local _, _, t = whenToShow(NS, m)
    local pvp = t.rows[LINE.pvp]   -- K.SITUATIONS order: PvP is eighth (third on Forever), untracked by default
    assertEqual(pvp.track.value, false)
    assertEqual(t.rows[1].track.value, true, "Mythic+ is tracked by default")
    assertEqual(t.rows[1].quality.value, "global")
    assertEqual(t.rows[1].quality.list.global, "Use global", "the row's own value list")
    pvp.track:__fire("OnValueChanged", true)
    assertEqual(NS.addon.db.profile.situations.pvp.track, true)
    t.rows[1].quality:__fire("OnValueChanged", "dynamicSlot")
    assertEqual(NS.addon.db.profile.situations[FIRST].quality, "dynamicSlot")
    t.rows[1].autoOpen:__fire("OnValueChanged", false)
    assertEqual(NS.addon.db.profile.situations[FIRST].autoOpen, false)
    if T.forever then   -- one rule, so no Loot rule cell (Forever port design §4.4)
        assertNil(t.rows[1].rule)
    else
        assertEqual(t.rows[1].rule.value, "personal", "the loot rule (feedback-24)")
        assertEqual(t.rows[1].rule.list.legacy, "Legacy loot", "its own value list")
        t.rows[1].rule:__fire("OnValueChanged", "group")
        assertEqual(NS.addon.db.profile.trade.rules[FIRST], "group")
    end
    NS.SchemaRuntime.Set("situations.raid.track", false)
    assertEqual(t.rows[LINE.raid].track.value, false, "a write from elsewhere repaints it")
end)

test("situations: an untracked situation's Auto-open, Quality and Loot rule are dimmed, and so is every Auto-open with the master off", function()
    local NS, _, m = T.enableAddon()
    local Set = NS.SchemaRuntime.Set
    local _, _, t = whenToShow(NS, m)
    local mp, pvp = t.rows[1], t.rows[LINE.pvp]
    assertFalse(mp.autoOpen.disabled == true, "mythicPlus auto-open live")
    assertFalse(mp.quality.disabled == true)
    assertFalse(pvp.track.disabled == true, "Track is always live")
    assertTrue(pvp.autoOpen.disabled == true, "pvp (untracked) auto-open dimmed")
    assertTrue(pvp.quality.disabled == true, "and its quality")
    assertTrue(T.forever or pvp.rule.disabled == true, "and its loot rule")
    assertTrue(T.forever or mp.rule.disabled ~= true, "a tracked one's is live")
    assertEqual(select(1, pvp.label:GetTextColor()), 0.5, "its label dims")
    Set("situations.pvp.track", true)
    assertFalse(pvp.autoOpen.disabled == true, "tracking it lights it")
    assertFalse(pvp.quality.disabled == true)
    assertTrue(T.forever or pvp.rule.disabled ~= true)
    assertEqual(select(1, pvp.label:GetTextColor()), 0.86)
    Set("autoOpen", false)
    -- red under: a disabled rule that reads the situation's track alone
    assertTrue(mp.autoOpen.disabled == true, "the master off dims every situation's")
    assertFalse(mp.quality.disabled == true, "but not its quality")
end)

test("situations: Defaults repaints the table", function()
    local NS, _, m = T.enableAddon()
    local Set = NS.SchemaRuntime.Set
    local _, _, t = whenToShow(NS, m)
    Set("situations.pvp.track", true)   -- PvP (row 8) is untracked by default
    Set("situations." .. FIRST .. ".quality", "fixed")
    assertEqual(t.rows[LINE.pvp].track.value, true)
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(t.rows[LINE.pvp].track.value, false)
    assertEqual(t.rows[1].quality.value, "global")
    assertTrue(t.rows[LINE.pvp].autoOpen.disabled == true)
end)

test("situations: a profile switch repaints the table and re-hosts it", function()
    local NS, _, m = T.enableAddon()
    local ctx, _, t = whenToShow(NS, m)
    NS.SchemaRuntime.Set("situations.pvp.track", true)   -- PvP (row 8) is untracked by default
    assertEqual(t.rows[LINE.pvp].track.value, true)
    NS.addon.db:SetProfile("Other")
    -- red under: a full re-render that builds a second table, or re-hosts nothing after the park
    assertTrue(ctx.dwSituations == t, "the same table")
    assertEqual(t.rows[LINE.pvp].track.value, false, "the fresh profile's PvP is untracked")
    assertTrue(t.rows[LINE.pvp].autoOpen.disabled == true, "and its auto-open dims again")
    assertTrue(t.host:IsShown() == true, "still on the page")
    assertTrue(t.host:GetParent() ~= ctx.panel, "re-hosted off the park")
end)

test("situations: the table is built once, parked before each render, and re-hosted on the new placeholder", function()
    local NS, _, m = T.enableAddon()
    local ctx, _, t = whenToShow(NS, m)
    local slot = t.rows[1]
    local first = t.host:GetParent()
    assertTrue(t.host:IsShown() == true)
    local parks, park = 0, NS.addon.Settings.PageEditors.ParkSituationTable
    NS.addon.Settings.PageEditors.ParkSituationTable = function(c) parks = parks + 1; return park(c) end
    local drawn = rerender(NS, m, ctx)
    NS.addon.Settings.PageEditors.ParkSituationTable = park
    -- red under: a render that does not park first, leaving the host on the released placeholder
    assertTrue(parks >= 1, "the render parks first")
    assertTrue(t.host:GetParent() ~= first, "off the placeholder the render handed back")
    assertTrue(ctx.dwSituations == t and t.rows[1] == slot, "the same slots")
    -- the render drew no second set of cells
    local checks = 0
    for _, w in ipairs(drawn) do if w.type == "CheckBox" and w.labelText == "" then checks = checks + 1 end end
    assertEqual(checks, 0)
    assertTrue(t.host:IsShown() == true)
    NS.SchemaRuntime.Set("situations.solo.track", false)   -- Solo is tracked by default (DW-06)
    assertEqual(t.rows[LINE.solo].track.value, false, "repainted after the re-host")
end)

test("situations: releasing the placeholder outside the renderer parks the table (its OnRelease, options-ui-§19)", function()
    local NS, _, m = T.enableAddon()
    local ctx, drawn, t = whenToShow(NS, m)
    local holder
    for _, w in ipairs(drawn) do
        if w.type == "SimpleGroup" and w.frame == t.host:GetParent() then holder = w end
    end
    assertTrue(holder ~= nil, "the table sits on a SimpleGroup placeholder")
    gui(m):Release(holder)
    -- red under: an undo only the Situations page's renderer runs, so a release from any other path
    -- leaves the table riding the pooled frame
    assertEqual(t.host:GetParent(), ctx.panel, "parked on the panel")
    assertFalse(t.host:IsShown() == true, "and hidden")
    local again = rerender(NS, m, ctx)
    local fresh
    for _, w in ipairs(again) do
        if w.type == "SimpleGroup" and w.frame == t.host:GetParent() then fresh = w end
    end
    assertTrue(fresh ~= nil and fresh ~= holder, "re-hosted on the new placeholder")
    assertTrue(t.host:IsShown() == true, "and shown")
end)

test("situations: the per-situation rows are still schema rows, skipRender, under Tracking", function()
    local NS = T.enableAddon()
    for _, s in ipairs(NS.Constants.SITUATIONS) do
        -- The loot rule's row is Retail's alone (Forever port design §4.4).
        local paths = {}
        if not T.forever then paths[1] = "trade.rules." .. s.key end
        if T.forever then assertNil(NS.SchemaRuntime.FindRow("trade.rules." .. s.key), s.key .. "'s loot rule") end
        for _, f in ipairs({ "track", "autoOpen", "quality" }) do paths[#paths + 1] = "situations." .. s.key .. "." .. f end
        for _, path in ipairs(paths) do
            local row = NS.SchemaRuntime.FindRow(path)
            assertTrue(row ~= nil, path)
            assertTrue(row.skipRender == true, path .. " is the table's")
            -- One heading for the whole table (settings rework 2026-12-09 D2), not one per row.
            -- red under: the table's rows with no subgroup, so they run on under Opening and closing
            assertEqual(row.subgroup, "Tracking", path .. ": under the table's one heading")
            -- red under: the rows still stamped to the retired Situations page (DRO-L01)
            assertEqual(row.page, "feed", path)
            assertEqual(row.group, "Situations", path)
        end
    end
    assertFalse(NS.SchemaRuntime.FindRow("autoOpen").skipRender == true, "the global row is drawn")
    for _, path in ipairs({ "autoOpen", "window.autoClose.enabled", "window.autoClose.seconds" }) do
        assertEqual(NS.SchemaRuntime.FindRow(path).subgroup, "Opening and closing", path)
    end
end)

test("situations: the pure rows carry each situation's label, values and live cells", function()
    local NS = T.enableAddon()
    local E = NS.addon.Settings.Editors
    local Set = NS.SchemaRuntime.Set
    local function rows() return E.SituationRows(NS.SchemaRuntime.FindRow, NS.Setting, NS.WindowFooter.SituationLabel) end
    local list = rows()
    assertEqual(#list, #NS.Constants.SITUATIONS)
    assertEqual(list[1].key, FIRST)
    assertEqual(list[1].label, NS.WindowFooter.SituationLabel(FIRST))
    assertEqual(list[1].track.path, "situations." .. FIRST .. ".track")
    assertEqual(list[1].quality.value, "global")
    if T.forever then   -- no Loot rule column (Forever port design §4.4)
        assertNil(list[1].rule)
    else
        assertEqual(list[1].rule.path, "trade.rules." .. FIRST)
        assertEqual(list[1].rule.value, "personal")
        assertTrue(list[1].rule.enabled)
    end
    assertTrue(list[1].active and list[1].autoOpen.enabled and list[1].quality.enabled)
    -- track x global auto-open: Auto-open is live only with both on; Quality with the track on.
    local cases = { { true, true, true, true }, { true, false, false, true },
                    { false, true, false, false }, { false, false, false, false } }
    for _, c in ipairs(cases) do
        Set("situations.dungeon.track", c[1])
        Set("autoOpen", c[2])
        local d = rows()[LINE.dungeon]
        local tag = tostring(c[1]) .. "/" .. tostring(c[2])
        assertEqual(d.active, c[1], tag)
        assertTrue(d.track.enabled, tag .. " track always live")
        assertEqual(d.autoOpen.enabled, c[3], tag .. " auto-open")
        assertEqual(d.quality.enabled, c[4], tag .. " quality")
        if not T.forever then assertEqual(d.rule.enabled, c[4], tag .. " loot rule") end
    end
end)

-- ── Drops › Quality ─────────────────────────────────────────────────────────────────────────

test("feed: the Quality tab closes with the threshold in force now, repainted on a write", function()
    local NS, _, m = T.enableAddon()
    local drawn = tab(m, open(NS, m, "feed"), "Quality")
    local readout = findPrefix(drawn, "Label", "In force now")
    assertTrue(readout ~= nil, "the readout is drawn")
    -- WoW Forever's default is Uncommon (rolls UX ruling 7, RX-01)
    assertEqual(readout.text, T.forever and "In force now: Quality: Uncommon+" or "In force now: Quality: Rare+")
    NS.SchemaRuntime.Set("feed.quality.fixed", NS.Constants.QUALITY.EPIC)
    assertEqual(readout.text, "In force now: Quality: Epic+")
    NS.SchemaRuntime.Set("feed.quality.mode", "dynamicSlot")
    assertEqual(readout.text, "In force now: Quality: Match slot")
    -- red under: the pointer still sending the player to a Situations page (DRO-L02)
    assertTrue(find(drawn, "Label", "A situation can set a quality of its own: the Quality column on the Situations tab.") ~= nil,
        "the pointer to the Situations tab's Quality column (feedback-24, item 020)")
end)

-- Write a selector, let the library's next-frame re-render run (the selector's watcher), and answer
-- what the tab draws now: no tab click, so a page that did not re-render itself fails here.
local function reselect(NS, m, path, value)
    assertTrue(NS.SchemaRuntime.Set(path, value))
    local before = #gui(m).__created
    m.__fireTimers()
    local drawn = created(m, before)
    assertTrue(#drawn > 0, path .. ": the tab re-rendered itself on the next frame")
    return drawn
end

-- feedback-24: the mode and Always show upgrades share line one; line two is the mode's own value
-- (LibKa0s#67, options-ui-§22).
test("feed: the Quality tab pairs the mode with Always show upgrades, then the mode's own value", function()
    local NS, _, m = T.enableAddon()
    local drawn = tab(m, open(NS, m, "feed"), "Quality")
    local mode, always = find(drawn, "Dropdown", "Minimum quality"), find(drawn, "CheckBox", "Always show upgrades for me")
    local fixed = find(drawn, "Dropdown", "Fixed minimum")
    assertTrue(lineOf(drawn, mode) ~= nil and lineOf(drawn, mode) == lineOf(drawn, always), "line one")
    assertTrue(fixed ~= nil and lineOf(drawn, fixed) ~= lineOf(drawn, mode), "line two")
end)

-- feedback-24: Items' Minimum item level alone on its line.
test("feed: Items draws Minimum item level alone, over the item kinds", function()
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "feed")
    local drawn = tab(m, ctx, "Items")
    local mode = find(drawn, "Dropdown", "Minimum item level")
    assertTrue(mode ~= nil, "the mode is drawn")
    assertEqual(#lineOf(drawn, mode).children, 1, "the mode alone")
    -- red under: Item kinds, a subsection restating its tab's stem (settings rework 2026-12-09 D3);
    -- Item level stays, the game's own term.
    assertEqual(headingsOf(drawn), "Kinds|Item level", "Items' headings")
    -- DW-CAT2 (issue #13): the item kinds, two to a line in C.CATEGORIES' order; RX-04 adds the
    -- rolled-on catch-all and RX-15 splits Lockboxes from Containers: Lockboxes beside Cosmetics,
    -- Containers beside the catch-all; DW-RG1 adds Crafting reagents beside Containers, and DW-26A
    -- Tradeable quest items beside the catch-all, which fills the last line.
    -- red under: Gear only and Include tier tokens still drawn, or a kind left out.
    assertTrue(find(drawn, "CheckBox", "Gear only") == nil and find(drawn, "CheckBox", "Include tier tokens") == nil)
    local labels = { "Equipment", "Tier tokens", "Mounts", "Battle pets", "Toys", "Recipes and patterns", "Cosmetics",
        "Lockboxes", "Containers", "Crafting reagents", "Tradeable quest items", "Everything else that is rolled on" }
    local boxes = {}
    for i, label in ipairs(labels) do
        boxes[i] = find(drawn, "CheckBox", label)
        assertTrue(boxes[i] ~= nil, label .. " is drawn")
    end
    for i = 1, #labels - 1, 2 do
        assertTrue(lineOf(drawn, boxes[i]) == lineOf(drawn, boxes[i + 1]), labels[i] .. " | " .. labels[i + 1])
    end
    assertTrue(lineOf(drawn, boxes[7]) ~= lineOf(drawn, boxes[6]), "Cosmetics starts a line")
    assertTrue(lineOf(drawn, boxes[9]) ~= lineOf(drawn, boxes[8]), "Containers starts a line")
    assertTrue(lineOf(drawn, boxes[11]) ~= lineOf(drawn, boxes[10]), "Tradeable quest items starts a line")
    assertTrue(find(drawn, "CheckBox", "Lockboxes and containers") == nil, "the merged row is gone")
end)

-- LibKa0s#67, options-ui-§22: a mode's own value is drawn while the mode picks it, not dimmed.
test("feed: the fixed minimum is drawn in the fixed mode only, and the floor in the matching modes only", function()
    -- red under: the two rows on disabledIf (both drawn, one dimmed).
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "feed")
    local drawn = tab(m, ctx, "Quality")
    local fixed = find(drawn, "Dropdown", "Fixed minimum")
    assertTrue(fixed ~= nil and fixed.disabled ~= true, "fixed: Fixed minimum is drawn, live")
    assertTrue(find(drawn, "Dropdown", "Quality floor") == nil, "fixed: the floor is dropped")
    drawn = reselect(NS, m, "feed.quality.mode", "dynamicCharacter")
    assertEqual(ctx.activeTab, "Quality")
    assertTrue(find(drawn, "Dropdown", "Fixed minimum") == nil, "matching: Fixed minimum is dropped")
    local floor = find(drawn, "Dropdown", "Quality floor")
    assertTrue(floor ~= nil and floor.disabled ~= true, "matching: the floor is drawn, live")
    drawn = reselect(NS, m, "feed.quality.mode", "dynamicSlot")
    assertTrue(find(drawn, "Dropdown", "Quality floor") ~= nil, "the other matching mode keeps the floor")
    drawn = reselect(NS, m, "feed.quality.mode", "fixed")
    assertTrue(find(drawn, "Dropdown", "Fixed minimum") ~= nil, "fixed again: it returns")
    assertTrue(find(drawn, "Dropdown", "Quality floor") == nil)
end)

-- options-ui-§22: a situation's own Quality selector picks these values too, so a value in force in any
-- situation stays drawn whatever the feed's mode is. The Situations table is another tab of this page,
-- so coming back here renders the tab afresh (the library only watches a drawn selector row).
test("feed: a situation's own quality draws the value it picks beside the feed mode's", function()
    -- red under: the two rows switched on feed.quality.mode alone, the value in force dropped
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "feed")
    tab(m, ctx, "Items")
    assertTrue(NS.SchemaRuntime.Set("situations.dungeon.quality", "dynamicSlot"))
    local drawn = tab(m, ctx, "Quality")
    assertTrue(find(drawn, "Dropdown", "Fixed minimum") ~= nil, "the feed's fixed mode keeps its value")
    local floor = find(drawn, "Dropdown", "Quality floor")
    assertTrue(floor ~= nil and floor.disabled ~= true, "a matching situation draws the floor, live")
    tab(m, ctx, "Items")
    assertTrue(NS.SchemaRuntime.Set("situations.dungeon.quality", "global"))
    drawn = tab(m, ctx, "Quality")
    assertTrue(find(drawn, "Dropdown", "Quality floor") == nil, "no situation picks it: dropped")
end)

test("feed: a situation on the fixed mode draws Fixed minimum under a matching feed mode", function()
    -- red under: the two rows switched on feed.quality.mode alone, the value in force dropped
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "feed")
    tab(m, ctx, "Items")
    assertTrue(NS.SchemaRuntime.Set("feed.quality.mode", "dynamicCharacter"))
    assertTrue(NS.SchemaRuntime.Set("situations.raid.quality", "fixed"))
    local drawn = tab(m, ctx, "Quality")
    local fixed = find(drawn, "Dropdown", "Fixed minimum")
    assertTrue(fixed ~= nil and fixed.disabled ~= true, "the raid's fixed mode draws its value, live")
    assertTrue(find(drawn, "Dropdown", "Quality floor") ~= nil, "the feed's matching mode keeps the floor")
end)

test("feed: every situation's quality selector is watched by both value rows", function()
    -- red under: a clause list that misses a situation added to K.SITUATIONS
    local NS = T.enableAddon()
    local function selectors(path)
        for _, row in ipairs(NS.addon.Settings.Schema) do
            if row.path == path then
                local set = {}
                for _, clause in ipairs(row.shownWhen.any) do set[clause.path] = clause.equals end
                return set
            end
        end
    end
    for _, path in ipairs({ "feed.quality.fixed", "feed.quality.floor" }) do
        local set = selectors(path)
        assertTrue(set ~= nil and set["feed.quality.mode"] ~= nil, path .. ": the feed's mode")
        for _, s in ipairs(NS.Constants.SITUATIONS) do
            assertTrue(set["situations." .. s.key .. ".quality"] ~= nil, path .. ": " .. s.key)
        end
    end
end)

test("feed: an item level mode draws its own value only, and Off draws neither", function()
    -- red under: the two sliders on disabledIf (both drawn, dimmed in the other mode).
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "feed")
    local drawn = tab(m, ctx, "Items")
    assertTrue(find(drawn, "Slider", "Absolute minimum") == nil, "off: no absolute minimum")
    assertTrue(find(drawn, "Slider", "Levels under my average") == nil, "off: no relative level")
    -- A hidden row stays a schema row: /dw set and Defaults still reach it.
    assertTrue(NS.SchemaRuntime.Set("feed.minIlvl", 500))
    assertEqual(NS.Setting("feed.minIlvl"), 500)
    drawn = reselect(NS, m, "feed.minIlvlMode", "absolute")
    assertEqual(ctx.activeTab, "Items")
    local abs = find(drawn, "Slider", "Absolute minimum")
    assertTrue(abs ~= nil and abs.disabled ~= true, "absolute: its value is drawn, live")
    assertTrue(find(drawn, "Slider", "Levels under my average") == nil)
    drawn = reselect(NS, m, "feed.minIlvlMode", "relative")
    assertTrue(find(drawn, "Slider", "Absolute minimum") == nil)
    local rel = find(drawn, "Slider", "Levels under my average")
    assertTrue(rel ~= nil and rel.disabled ~= true, "relative: its value is drawn, live")
    drawn = reselect(NS, m, "feed.minIlvlMode", "off")
    assertTrue(find(drawn, "Slider", "Levels under my average") == nil, "off again: dropped")
end)

test("feed: the readout names the situation whose own quality setting is in force", function()
    local NS = T.enableAddon()
    local E = NS.addon.Settings.Editors
    assertEqual(E.ReadoutText("Quality: Rare+", nil), "In force now: Quality: Rare+")
    assertEqual(E.ReadoutText("Quality: Match slot", "Dungeon"),
        "In force now: Quality: Match slot (Dungeon's own setting)")
end)

-- ── Comparison › Weights and Preferences ────────────────────────────────────────────────────

test("comparison: Weights draws your class's specs as a sub-strip and one slider per stat", function()
    local NS, _, m = T.enableAddon()
    T.retailList(NS)   -- Retail's spec strip (Forever's talent trees have their own case)
    local ctx = open(NS, m, "comparison")
    local drawn = tab(m, ctx, "Weights")
    -- The mock player is a mage: Arcane, Fire and Frost, the first shown (250 is not a mage's).
    assertEqual(#ctx.__subTabKids, 3)
    assertEqual(ctx.activeSubTab["Weights"], 62)
    assertTrue(find(drawn, "Slider", "Intellect") ~= nil, "the spec's primary stat")
    assertTrue(find(drawn, "Slider", "Strength") == nil, "and not another's")
    assertTrue(find(drawn, "Slider", "Haste") ~= nil)
end)

test("comparison: a weight slider writes the whole map through the seam, for the spec on screen", function()
    local NS, _, m = T.enableAddon()
    T.retailList(NS)   -- Retail's spec strip (Forever's talent trees have their own case)
    local ctx = open(NS, m, "comparison")
    local drawn = tab(m, ctx, "Weights")
    find(drawn, "Slider", "Haste"):__fire("OnMouseUp", 1.5)
    local w = NS.Setting("comparison.weights")
    assertEqual(w[62].ITEM_MOD_HASTE_RATING_SHORT, 1.5)
    -- Another spec, by its sub-tab: its own weights, the first spec's kept.
    local before = #gui(m).__created
    ctx.__subTabKids[2]:__fire("OnClick")
    assertEqual(ctx.activeSubTab["Weights"], 63)
    find(created(m, before), "Slider", "Haste"):__fire("OnMouseUp", 0.75)
    w = NS.Setting("comparison.weights")
    assertEqual(w[63].ITEM_MOD_HASTE_RATING_SHORT, 0.75)
    assertEqual(w[62].ITEM_MOD_HASTE_RATING_SHORT, 1.5)
end)

test("comparison: the Weights strip shows your specs on Retail and your class's talent trees on Forever", function()
    local NS, _, m = T.enableAddon()
    local forever = NS.Compat.ClientKey() == "forever"
    if forever then
        m.seedTalents(1487, { { name = "Arcane", spent = 0 }, { name = "Fire", spent = 31 }, { name = "Frost", spent = 5 } })
    end
    local ctx = open(NS, m, "comparison")
    local drawn = tab(m, ctx, "Weights")
    assertEqual(#ctx.__subTabKids, 3)
    -- red under: a Forever strip keyed by the class-wide spec, or one that opens on the first tree
    local own = forever and "MAGE:2" or 62
    assertEqual(ctx.activeSubTab["Weights"], own, "your own tree on Forever; the first mage spec on Retail")
    find(drawn, "Slider", "Haste"):__fire("OnMouseUp", 1.5)
    assertEqual(NS.Setting("comparison.weights")[own].ITEM_MOD_HASTE_RATING_SHORT, 1.5)
end)

test("comparison: the Pawn import box replaces the spec on screen's weights and says what came in", function()
    local NS, _, m = T.enableAddon()
    T.retailList(NS)   -- Retail's spec strip (Forever's talent trees have their own case)
    local ctx = open(NS, m, "comparison")
    local drawn = tab(m, ctx, "Weights")
    local box = find(drawn, "EditBox", "Import a Pawn scale")
    assertTrue(box ~= nil, "the import box")
    NS.SchemaRuntime.Set("comparison.weights", { [63] = { ITEM_MOD_HASTE_RATING_SHORT = 2 } })
    local printed = #m.prints
    box:__fire("OnEnterPressed", '( Pawn: v1: "Mine": Intellect=1.2, HasteRating=0.7, Dps=4 )')
    local w = NS.Setting("comparison.weights")
    assertEqual(w[62].ITEM_MOD_INTELLECT_SHORT, 1.2)
    assertEqual(w[62].ITEM_MOD_HASTE_RATING_SHORT, 0.7)
    assertEqual(w[63].ITEM_MOD_HASTE_RATING_SHORT, 2, "another spec's weights are kept")
    local line = m.prints[printed + 1]
    assertTrue(line and line:find("Imported Mine into", 1, true) ~= nil and line:find("2 weights", 1, true) ~= nil, tostring(line))
    assertTrue(line:find("Not scored: Dps.", 1, true) ~= nil, line)
    -- A string that is not Pawn's writes nothing and says why.
    box:__fire("OnEnterPressed", "Intellect=9")
    assertEqual(NS.Setting("comparison.weights")[62].ITEM_MOD_INTELLECT_SHORT, 1.2)
    assertTrue(m.prints[#m.prints]:find("not a Pawn scale string", 1, true) ~= nil, m.prints[#m.prints])
end)

test("comparison: Unwanted types lists the class's weapon types and marks one unwanted per spec", function()
    local NS, _, m = T.enableAddon()
    T.retailList(NS)   -- Retail's spec strip (Forever's talent trees have their own case)
    local ctx = open(NS, m, "comparison")
    local drawn = tab(m, ctx, "Unwanted types")
    local daggers = find(drawn, "CheckBox", "Daggers")
    assertTrue(daggers ~= nil, "a mage's daggers")
    assertTrue(find(drawn, "CheckBox", "Shields") == nil, "a mage carries no shield")
    daggers:__fire("OnValueChanged", true)
    local key = NS.Evaluate.SubClassKey(NS.Constants.ITEM_CLASS.WEAPON, NS.Constants.WEAPON_SUBCLASS.DAGGER)
    assertTrue(NS.Setting("comparison.undesired")[62][key] == true, "written for Arcane")
    -- red under: an edit made in place on the stored table, which skips the seam's check
    daggers:__fire("OnValueChanged", false)
    assertTrue(NS.Setting("comparison.undesired")[62] == nil, "the spec's last type cleared leaves no entry")
end)

-- ── Messages › Templates ────────────────────────────────────────────────────────────────────

local function templates(NS, m)
    local ctx = open(NS, m, "messages")
    local drawn = tab(m, ctx, "Templates")   -- the last tab since feedback-24
    local boxes = {}
    for _, kind in ipairs({ "ask", "offer", "announce" }) do
        local label = NS.addon.Settings.Editors.TEMPLATE_LABEL[kind]
        boxes[kind] = findPrefix(drawn, "EditBox", label)
        assertTrue(boxes[kind] ~= nil, kind .. " editor")
    end
    return ctx, drawn, boxes
end

test("messages: three editors whose labels count the template's bytes against 255", function()
    local NS, _, m = T.enableAddon()
    local _, _, boxes = templates(NS, m)
    local ask = NS.Setting("messages.templates.ask")
    assertEqual(boxes.ask.text, ask)
    assertTrue(boxes.ask.labelText:find(("%d / 255"):format(#ask), 1, true) ~= nil, boxes.ask.labelText)
    assertEqual(boxes.ask.maxLetters, 255)
end)

test("messages: typing repaints the counter and the preview live, and stores nothing until Enter", function()
    local NS, _, m = T.enableAddon()
    local _, drawn, boxes = templates(NS, m)
    local body = findPrefix(drawn, "Label", "To ")
    assertTrue(body ~= nil, "the preview's text line")
    local stored = NS.Setting("messages.templates.offer")
    boxes.offer.text = "Want {item}?"
    boxes.offer:__fire("OnTextChanged", "Want {item}?")
    assertTrue(boxes.offer.labelText:find("12 / 255", 1, true) ~= nil, boxes.offer.labelText)
    assertTrue(findPrefix(drawn, "Label", "Preview: Offer") ~= nil, "the preview follows the box being edited")
    assertTrue(body.text:find("Want ", 1, true) ~= nil and body.text:find("{item}", 1, true) == nil, body.text)
    assertEqual(NS.Setting("messages.templates.offer"), stored)
    boxes.offer:__fire("OnEnterPressed", "Want {item}?")
    assertEqual(NS.Setting("messages.templates.offer"), "Want {item}?")
end)

-- Your worn helm, so a preview with no drop in the feed has a real item to name (test mode's
-- samples over your own gear, NS.TestMode.PreviewSpecs).
local function wearHelm(NS, m)
    local helm = m.addItem("|cnIQ4:|Hitem:6101::::::::90:::::|h[Worn Helm]|h|r",
        { name = "Worn Helm", quality = 4, ilvl = 300, equipLoc = "INVTYPE_HEAD", classID = 4, subClassID = 4, stats = {} })
    m.inventory.player[1] = helm
    NS.Gear.Refresh("test")
end

test("messages: the preview flags an unknown token and a text past the chat limit", function()
    local NS, _, m = T.enableAddon()
    wearHelm(NS, m)
    local _, drawn, boxes = templates(NS, m)
    local status
    for _, w in ipairs(drawn) do
        if w.type == "Label" and type(w.text) == "string" and w.text:find("^%d+ / 255") then status = w end
    end
    assertTrue(status ~= nil, "the status line")
    boxes.ask.text = "Hi {who}"
    boxes.ask:__fire("OnTextChanged", "Hi {who}")
    assertTrue(status.text:find("{who}", 1, true) ~= nil, status.text)
    local long = string.rep("x", 250) .. " {item}"
    boxes.ask.text = long
    boxes.ask:__fire("OnTextChanged", long)
    assertTrue(status.text:find("too long to send", 1, true) ~= nil, status.text)
end)

test("messages: an empty template is refused by the seam and the box shows the stored one again", function()
    local NS, _, m = T.enableAddon()
    local _, _, boxes = templates(NS, m)
    local ask = NS.Setting("messages.templates.ask")
    boxes.ask.text = ""
    boxes.ask:__fire("OnEnterPressed", "")
    assertEqual(NS.Setting("messages.templates.ask"), ask)
    assertEqual(boxes.ask.text, ask)
end)

test("messages: a token chip goes into the template last edited and is stored on Enter", function()
    local NS, _, m = T.enableAddon()
    local _, drawn, boxes = templates(NS, m)
    local chip = find(drawn, "Button", "{mygain}")
    assertTrue(chip ~= nil, "the chips are drawn")
    local ask = NS.Setting("messages.templates.ask")
    chip:__fire("OnClick")
    assertEqual(boxes.ask.text, ask .. "{mygain}", "Ask until another is edited")
    -- red under: a chip that writes the setting, unsaved text and all (options-ui-§36)
    assertEqual(NS.Setting("messages.templates.ask"), ask, "a chip stores nothing")
    boxes.announce:__fire("OnTextChanged", boxes.announce.text)
    find(drawn, "Button", "{item}"):__fire("OnClick")
    local announce = NS.C.PROFILE.messages.templates.announce .. "{item}"
    assertEqual(boxes.announce.text, announce)
    boxes.announce:__fire("OnEnterPressed", announce)
    assertEqual(NS.Setting("messages.templates.announce"), announce)
end)

test("messages: Reset templates puts the three back and repaints the boxes", function()
    local NS, _, m = T.enableAddon()
    local _, drawn, boxes = templates(NS, m)
    NS.SchemaRuntime.Set("messages.templates.ask", "Mine?")
    NS.SchemaRuntime.Set("messages.templates.offer", "Yours?")
    assertEqual(boxes.ask.text, "Mine?")
    find(drawn, "Button", "Reset templates"):__fire("OnClick")
    local D = NS.C.PROFILE.messages.templates
    assertEqual(NS.Setting("messages.templates.ask"), D.ask)
    assertEqual(NS.Setting("messages.templates.offer"), D.offer)
    assertEqual(boxes.ask.text, D.ask)
end)

-- ── Drops › Rolls: the lines (RX-30) ─────────────────────────────────────────────────────────

-- red under: Show the Rolls panel beside the window paired with Side, its own knob, on one line (a
-- switch with dependent knobs sits alone on its line, `solo`, feedback-24)
test("rx30: Drops › Rolls lays Show rolls | Keep rolls, Mark the roll popup; the panel switch alone, its knobs paired", function()
    local NS, _, m = T.enableAddon()
    NS.addon.Settings.Helpers.__panelFor("feed").panel.__dwTree = true
    local drawn = tab(m, open(NS, m, "feed"), "Rolls")
    local function w(wtype, label)
        local f = find(drawn, wtype, label) or findPrefix(drawn, wtype, label)
        assertTrue(f ~= nil, label .. " drawn")
        return f
    end
    local show, keep = w("CheckBox", "Show rolls"), w("CheckBox", "Keep rolls in history")
    local mark, panel = w("CheckBox", "Mark the roll popup"), w("CheckBox", "Show the Rolls panel beside the window")
    local side, linger = w("Dropdown", "Side"), w("Slider", "Panel close delay")
    local fold = w("CheckBox", "Fold Pass and Waiting in a raid")
    assertEqual(lineOf(drawn, show), lineOf(drawn, keep), "Show rolls | Keep rolls in history")
    assertTrue(lineOf(drawn, mark) ~= lineOf(drawn, keep), "Mark the roll popup on the next line")
    assertTrue(lineOf(drawn, panel) ~= lineOf(drawn, side), "the panel switch alone on its line")
    assertEqual(lineOf(drawn, side), lineOf(drawn, linger), "Side | Panel close delay")
    assertTrue(lineOf(drawn, fold) ~= lineOf(drawn, linger), "Fold on the line under them")
end)

-- ── Drops › Retention: Purge history… (feedback-15 spec §3, DW-Q3; Window › Layout's until feedback-24;
-- Clear history until the settings rework of 2026-12-09) ──────────────────────────────────────────

-- The position of a widget among the widgets a render drew.
local function posOf(list, w)
    for i, x in ipairs(list) do if x == w then return i end end
end

test("feed: Retention's History reads Keep history for, the storage readout, then Purge history…; it asks first and clears only on Yes", function()
    local NS, _, m = T.enableAddon()
    local ctx = open(NS, m, "feed")
    local drawn = tab(m, ctx, "Retention")
    local keep = find(drawn, "Dropdown", "Keep history for")
    -- red under: Clear history, a button that opens a confirmation with no ellipsis (options-ui-§21)
    local clear = find(drawn, "Button", "Purge history…")
    -- red under: no readout between them (GAPS G-24, options-ui-§21's data-lifetime order)
    local readout = findPrefix(drawn, "Label", "0 groups, 0 drops")
    assertTrue(keep ~= nil and clear ~= nil and readout ~= nil, "all three are drawn")
    assertTrue(posOf(drawn, keep) < posOf(drawn, readout) and posOf(drawn, readout) < posOf(drawn, clear),
        "Keep history for, then the readout, then Purge history…")
    assertTrue(lineOf(drawn, keep) ~= lineOf(drawn, clear), "Purge history… on a line of its own")
    -- red under: the tail hooked after Session, or Session's heading drawn first
    local session = find(drawn, "Heading", "Session")
    assertTrue(session ~= nil and posOf(drawn, clear) < posOf(drawn, session), "History closes before Session")
    -- red under: the pre-020 label, which did not say it clears the session's list (DRO-L11)
    assertTrue(find(drawn, "CheckBox", "Clear this session's drops on boss kill") ~= nil, "and the session's clear under them")
    local H = NS.History
    local hist = H.Store()
    hist.groups = { { key = "enc:1@1", label = "Boss A", kind = "encounter", at = 1, drops = {} } }
    clear:__fire("OnClick")
    assertEqual(m.popupsShown[#m.popupsShown][1], H.CLEAR_POPUP)
    -- One act, one verb: the confirmation says Purge too.
    assertEqual(m.StaticPopupDialogs[H.CLEAR_POPUP].text, "Purge the drop history on every character? This cannot be undone.")
    assertEqual(#H.Store().groups, 1, "nothing cleared before the answer")
    m.StaticPopupDialogs[H.CLEAR_POPUP].OnAccept()
    assertEqual(#H.Store().groups, 0)
end)

test("feed: the storage readout reads the History footer's line and follows the log", function()
    local NS, _, m = T.enableAddon()
    local H = NS.History
    H.Store().groups = { { key = "enc:1@1", label = "Boss A", kind = "encounter", at = 1,
        drops = { { itemLink = "x", at = 1 }, { itemLink = "y", at = 1 } } } }
    local ctx = open(NS, m, "feed")
    local readout = findPrefix(tab(m, ctx, "Retention"), "Label", "1 groups, 2 drops")
    assertTrue(readout ~= nil, "the readout counts the kept groups and drops")
    assertEqual(readout.text or readout.labelText, NS.addon.Settings.PageEditors.StorageText(),
        "one line with the History tab's footer")
    -- red under: no HistoryChanged listener (a purge leaves the old count on the open page)
    find(tab(m, ctx, "Retention"), "Button", "Purge history…"):__fire("OnClick")
    m.StaticPopupDialogs[H.CLEAR_POPUP].OnAccept()
    local now = nil
    for _, w in ipairs(gui(m).__created) do
        if w.type == "Label" and type(w.text) == "string" and w.text:find("groups, ") then now = w end
    end
    assertTrue(now ~= nil and now.text:sub(1, 17) == "0 groups, 0 drops", "the open page reads the purge")
end)

test("feed: with test mode on, Purge history… clears the samples and leaves the account's log", function()
    local NS, _, m = T.enableAddon()
    m.seedGearJournal()   -- the samples are drawn from the journal's gear (tests/test_test_mode.lua)
    local H = NS.History
    H.Store().groups = { { key = "enc:1@1", label = "Boss A", kind = "encounter", at = 1, drops = {} } }
    NS.SetTestMode(true)
    assertTrue(#H.Groups() > 0, "the samples are shown")
    local ctx = open(NS, m, "feed")
    find(tab(m, ctx, "Retention"), "Button", "Purge history…"):__fire("OnClick")
    m.StaticPopupDialogs[H.CLEAR_POPUP].OnAccept()
    assertEqual(#H.Groups(), 0, "the samples cleared")
    NS.SetTestMode(false)
    assertEqual(#H.Store().groups, 1, "the account's log untouched")
end)

-- ── feedback-24: the switches alone, their knobs paired; the moved rows and their labels ────

test("pages: a switch is alone on its line and its knobs pair under it (Toast, Auto-ask)", function()
    local NS, _, m = T.enableAddon()
    local actx, drawn = open(NS, m, "alerts")
    assertEqual(actx.activeTab, "Toast")
    local show = find(drawn, "CheckBox", "Show a toast")
    assertEqual(#lineOf(drawn, show).children, 1, "Show a toast alone")
    local gain, dur = find(drawn, "Slider", "Gain threshold (item levels)"), find(drawn, "Slider", "Toast duration (seconds)")
    assertTrue(lineOf(drawn, gain) == lineOf(drawn, dur), "Gain threshold beside Toast duration")
    assertTrue(lineOf(drawn, find(drawn, "CheckBox", "Show in combat")) == lineOf(drawn, find(drawn, "CheckBox", "Play a sound")),
        "Show in combat beside Play a sound")
    local mctx = open(NS, m, "messages")
    drawn = tab(m, mctx, "Auto-ask")
    assertEqual(#lineOf(drawn, find(drawn, "CheckBox", "Ask automatically")).children, 1, "Ask automatically alone")
    assertTrue(lineOf(drawn, find(drawn, "Slider", "Prompt delay (seconds)")) == lineOf(drawn, find(drawn, "Slider", "Gain threshold (item levels)")))
end)

test("pages: Messages opens on Sending, its per-send switches on one line, the transmog switch named apart from its template", function()
    local NS, _, m = T.enableAddon()
    local ctx, drawn = open(NS, m, "messages")
    assertEqual(ctx.activeTab, "Sending")
    -- red under: the pre-020 order, Offer transmog asks | Ask once, then Edit before sending | Announce
    -- channel (DRO-L08: the two per-send switches share a line)
    local once, edit = find(drawn, "CheckBox", "Ask once"), find(drawn, "CheckBox", "Edit before sending")
    local channel, transmog = find(drawn, "Dropdown", "Announce channel"), find(drawn, "CheckBox", "Offer transmog asks")
    assertTrue(once ~= nil and edit ~= nil and lineOf(drawn, once) == lineOf(drawn, edit), "Ask once | Edit before sending")
    local order = {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage("messages")) do
        if row.group == "Sending" then order[#order + 1] = row.path end
    end
    if T.forever then
        -- WoW Forever has no transmog (Forever port design §4.4): no switch for it, and the channel alone.
        assertTrue(channel ~= nil and transmog == nil, "Announce channel, no transmog switch")
        assertEqual(table.concat(order, ","), "messages.oneAsk,messages.editFirst,messages.announceChannel")
        return
    end
    assertTrue(channel ~= nil and transmog ~= nil and lineOf(drawn, channel) == lineOf(drawn, transmog),
        "Announce channel | Offer transmog asks")
    assertEqual(table.concat(order, ","), "messages.oneAsk,messages.editFirst,messages.announceChannel,messages.transmogAsk")
    assertTrue(find(drawn, "CheckBox", "Ask for transmog") == nil, "no checkbox shares the template's label")
end)

-- The last drawn widget labeled Font that is not a heading: the composed font block's face picker.
local function fontFace(drawn)
    local face
    for _, w in ipairs(drawn) do
        if (w.labelText or w.text) == "Font" and w.type ~= "Heading" then face = w end
    end
    return face
end

test("pages: Window's Columns note shows on Columns only; its Trade window mark and Starting view moved in", function()
    local NS, _, m = T.enableAddon()
    local ctx, drawn = open(NS, m, "window")
    assertEqual(ctx.activeTab, "Layout")
    assertTrue(find(drawn, "Dropdown", "Window layout") ~= nil, "the layout row, named apart from its tab")
    -- red under: the pre-020 Layout tab, one block with no subsections and the old run label
    -- (DRO-L06, DRO-L07): Mode holds the layout and its run override, Tables the two table knobs.
    local mode, inRuns = find(drawn, "Dropdown", "Window layout"), find(drawn, "CheckBox", "Compact view when it auto-opens in a run")
    local rowH, font = find(drawn, "Slider", "Row height (px)"), find(drawn, "Slider", "Font size")
    assertTrue(inRuns ~= nil and lineOf(drawn, mode) == lineOf(drawn, inRuns), "Window layout | Compact view when it auto-opens in a run")
    -- DW-01 (the lead's ruling on D-07): Font size is the composed font block's, beside Font, on the
    -- line after Row height.
    local face = fontFace(drawn)
    assertTrue(rowH ~= nil and font ~= nil and lineOf(drawn, rowH) ~= lineOf(drawn, font), "Row height, then the font block")
    assertTrue(face ~= nil and lineOf(drawn, face) == lineOf(drawn, font), "Font | Font size")
    assertEqual(NS.SchemaRuntime.FindRow("window.mode").subgroup, "Mode")
    assertEqual(NS.SchemaRuntime.FindRow("window.compactInRuns").subgroup, "Mode")
    assertEqual(NS.SchemaRuntime.FindRow("window.rowHeight").subgroup, "Tables")
    assertEqual(NS.SchemaRuntime.FindRow("window.fontSize").subgroup, "Tables")
    -- SF-DW-01's Detail card heading (WoW Forever) is gone with its row (IS-DW-07).
    -- DW-9: Cards (the Card style and its live preview) between Mode and Tables.
    assertEqual(headingsOf(drawn), "Mode|Cards|Tables", "the headings, in row order")
    -- It acts only after an auto-open, a row on the Drops page: its tooltip names where (options-ui-§21,
    -- settings rework 2026-12-09 D5). red under: the tooltip with no location tail
    local runTail = " Needs Auto-open the window (Drops > Situations)."
    local runTip = NS.SchemaRuntime.FindRow("window.compactInRuns").tooltip
    assertEqual(runTip:sub(-#runTail), runTail, "the compact-run row names its parent's location")
    assertTrue(findPrefix(drawn, "Label", "The full layout's Drops table") == nil, "no note on Layout")
    drawn = tab(m, ctx, "Columns")
    assertTrue(findPrefix(drawn, "Label", "The full layout's Drops table") ~= nil, "the note on Columns")
    -- red under: Shown columns, a subsection restating its tab (options-ui-§7, settings rework 2026-12-09 D3)
    assertEqual(headingsOf(drawn), T.forever and "Drops table" or "Drops table|Trade window", "Columns' headings")
    -- The ending-soon mark is Retail's alone: WoW Forever has no countdown (Forever port design §4.4).
    assertEqual(find(drawn, "Slider", "Ending soon threshold (seconds, 0 = off)") ~= nil, not T.forever,
        "Trade › Timers' slider")
    drawn = tab(m, ctx, "Starting view")
    -- red under: View, a subsection restating its tab's stem (settings rework 2026-12-09 D3)
    assertEqual(headingsOf(drawn), "Show only|Content and sort", "Starting view's headings")
    for _, label in ipairs({ "Interesting", "Likely tradeable", "Usable by me", "Upgrade for me" }) do
        assertTrue(find(drawn, "CheckBox", label) ~= nil, label)
    end
    -- red under: the pre-020 View tooltips, which never said what none ticked does (DRO-L15)
    for _, key in ipairs({ "interesting", "likely", "usable", "upgrade" }) do
        local tip = NS.SchemaRuntime.FindRow("feed.view." .. key).tooltip
        local tail = " With none ticked, a fresh tab lists every drop."
        assertEqual(tip:sub(-#tail), tail, key)
    end
    assertTrue(find(drawn, "Dropdown", "Content") ~= nil and find(drawn, "Dropdown", "Sort") ~= nil)
    if not T.forever then
        assertEqual(NS.SchemaRuntime.FindRow("trade.warnAt").page, "window", "the path kept, the page moved")
    end
    assertEqual(NS.SchemaRuntime.FindRow("feed.view.likely").page, "window")
end)

-- ── Defaults, page by page ──────────────────────────────────────────────────────────────────

test("pages: a page's Defaults resets that page's rows and no other page's", function()
    local NS, _, m = T.enableAddon()
    local Set = NS.SchemaRuntime.Set
    -- A Window page row, and the loot rules: the warning and the rules are Retail's alone (Forever
    -- port design §4.4), so Forever takes Row height and has no rule to reset.
    local winPath, winValue = "trade.warnAt", 120
    if T.forever then winPath, winValue = "window.rowHeight", 30 end
    Set("feed.categories.mount", false)
    assertTrue(Set(winPath, winValue))
    Set("situations.pvp.track", true)   -- off its default (PvP is untracked by default)
    if not T.forever then Set("trade.rules.raid", "group") end
    Set("autoOpen", false)
    Set("comparison.weights", { [62] = { ITEM_MOD_HASTE_RATING_SHORT = 2 } })
    local ctx = open(NS, m, "feed")
    ctx.panel.defaultsOnClick()
    assertEqual(NS.Setting("feed.categories.mount"), NS.C.PROFILE.feed.categories.mount)
    -- red under: the Situations rows left on a page of their own (item 020: Drops' Defaults owns them)
    assertEqual(NS.Setting("situations.pvp.track"), NS.C.PROFILE.situations.pvp.track, "the situations table reset")
    assertEqual(NS.Setting("trade.rules.raid"), NS.C.PROFILE.trade.rules.raid, "and its loot rules")
    assertEqual(NS.Setting("autoOpen"), NS.C.PROFILE.autoOpen, "and the global auto-open")
    assertEqual(NS.Setting(winPath), winValue, "Window's row untouched")
    local cctx = open(NS, m, "comparison")
    cctx.panel.defaultsOnClick()
    -- It asks first (settings review 2026-12-30, D-4): tests/test_confirm_combat.lua has the question.
    m.StaticPopupDialogs.DROPWATCHER_RESET_COMPARISON.OnAccept()
    assertTrue(next(NS.Setting("comparison.weights")) == nil, "the weights map reset whole")
end)

-- LibKa0s#168 (v1.148.0): a composed row's tooltip says its default, worked out at the hover. The
-- library adds nothing to words that already hold "Default: ", so this addon's own must not.
test("pages: a composed row's tooltip says its default once", function()
    -- red under: "All the way left (0) is Default: the game's own ..." in Font size's words
    local NS, _, m = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local ctx = H.__panelFor("general")
    local function hover(path)
        local w = H.RenderField(ctx, NS.SchemaRuntime.FindRow(path), H.EnsureScroll(ctx))
        local tip, body = m.GameTooltip, nil
        local saved = rawget(tip, "AddLine")
        tip.AddLine = function(_, text) body = text end
        w:__fire("OnEnter")
        tip.AddLine = saved
        return body
    end
    for path, want in pairs({
        ["scale"] = "Default: 1.", ["window.fontSize"] = "Default: 0.",
        ["general.fadeIn"] = "Default: 0.2 seconds.", ["general.toolScale"] = "Default: 1.",
    }) do
        local body = hover(path)
        local _, n = body:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. body)
        assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
    end
end)

test("pages: the Drops page's Defaults tooltip names the situations it now resets (DRO-L03)", function()
    local NS = T.enableAddon()
    local tip = NS.addon.Settings.Helpers.__panelFor("feed").panel.defaultsTooltip
    -- red under: the pre-020 tooltip, which left the situations out
    assertEqual(tip, "Restore every Drops setting on this profile to its default: situations, quality, item kinds and item level, how long drops are kept, and rolls. The item lists are kept.")
    assertTrue(NS.addon.Settings.Helpers.__panelFor("situations") == nil, "no Situations page")
end)

-- ── the editors' pure halves ────────────────────────────────────────────────────────────────

test("editors: the counter label counts bytes and turns red past the limit", function()
    local E = T.newAddon().addon.Settings.Editors
    local label, over = E.CounterLabel("ask", "abc")
    assertTrue(label:find("3 / 255", 1, true) ~= nil and not over)
    label, over = E.CounterLabel("ask", string.rep("x", 256))
    assertTrue(over and label:find("|cffff4040256 / 255|r", 1, true) ~= nil, label)
end)

test("editors: the preview's drop is the newest that fits its template, an upgrade for you first", function()
    local E = T.newAddon().addon.Settings.Editors
    local me = { name = "Me", isSelf = true }
    local drops = {
        { looter = { name = "Old" }, me = { ilvlDelta = 9 } },
        { looter = { name = "New" }, me = { ilvlDelta = -3 } },
        { looter = me, candidates = {
            g1 = { name = "Bee", eval = { ilvlDelta = 4 } }, g2 = { name = "Ace", eval = { ilvlDelta = 4 } },
            g3 = { name = "Cee", eval = { ilvlDelta = -1 } } } },
    }
    local rec, who = E.PreviewSample("ask", drops)
    assertEqual(who.name, "Old", "an upgrade for you over a newer downgrade")
    assertTrue(rec == drops[1])
    local offerRec, offerTo = E.PreviewSample("offer", drops)
    assertTrue(offerRec == drops[3])
    assertEqual(offerTo.name, "Ace", "the candidate who gains most, ties by name")
    rec = E.PreviewSample("announce", drops)
    assertTrue(rec == drops[3])
    assertEqual(E.PreviewSample("ask", { drops[3] }), nil, "your own drop is no ask")
    local _, anyTo = E.PreviewSample("ask", { drops[2] })
    assertEqual(anyTo.name, "New", "with no upgrade, any drop of another's")
end)

test("editors: the preview's lines name who it goes to, the length and what is wrong", function()
    local E = T.newAddon().addon.Settings.Editors
    local lines = E.PreviewLines("ask", "Hi {player}, {item}? {bogus}", { player = "Seta", item = "[Crown]" }, "Seta")
    assertEqual(lines.header, "Preview: Ask, to Seta")
    assertEqual(lines.body, "To Seta: Hi Seta, [Crown]? {bogus}")
    assertTrue(lines.status:find("{bogus}", 1, true) ~= nil, lines.status)
    assertFalse(lines.tooLong)
    lines = E.PreviewLines("announce", string.rep("y", 300), {}, nil)
    assertEqual(lines.header, "Preview: Announce, to the group")
    assertTrue(lines.tooLong and lines.status:find("too long to send", 1, true) ~= nil)
end)

test("asks: TokenContext fills the tokens from a drop for who it goes to", function()
    local NS = T.newAddon()
    local rec = { link = "[Crown]", facts = { ilvl = 311, track = { name = "Hero" } },
        me = { ilvlDelta = 19 }, them = { ilvlDelta = -13 } }
    local ctx = NS.Asks.TokenContext("ask", rec, { name = "Seta" })
    assertEqual(ctx.player, "Seta")
    assertEqual(ctx.item, "[Crown]")
    assertEqual(ctx.ilvl, 311)
    assertEqual(ctx.track, "Hero")
    assertEqual(ctx.mygain, 19)
    assertEqual(ctx.gain, -13)
    assertEqual(NS.Asks.TokenContext("announce", nil, nil).player, nil, "no drop, no recipient")
end)

-- ── Alerts › Upgrade glow: the style sections (DW-04) ───────────────────────────────────────

-- The Upgrade glow tab drawn, with its headings in order. Answers the ctx, the drawn widgets and the
-- headings joined with "|".
local function glowTab(NS, m)
    local ctx = open(NS, m, "alerts")
    local drawn = tab(m, ctx, "Upgrade glow")
    local heads = {}
    for _, w in ipairs(drawn) do if w.type == "Heading" then heads[#heads + 1] = w.labelText or w.text end end
    return ctx, drawn, table.concat(heads, "|")
end

-- Write a style, let the library's next-frame re-render run (the selector's watcher), and answer
-- what the tab draws now: no tab click, so a page that did not re-render itself fails here.
local function restyle(NS, m, ctx, path, style)
    assertTrue(NS.SchemaRuntime.Set(path, style))
    local before = #gui(m).__created
    m.__fireTimers()
    local drawn = created(m, before)
    assertTrue(#drawn > 0, path .. ": the tab re-rendered itself on the next frame")
    assertEqual(ctx.activeTab, "Upgrade glow")
    local heads = {}
    for _, w in ipairs(drawn) do if w.type == "Heading" then heads[#heads + 1] = w.labelText or w.text end end
    return drawn, table.concat(heads, "|")
end

test("glow sections: only the styles a style dropdown selects are drawn, Proc alone by default (DW-04)", function()
    -- image-40/41, owner ruling D-17: a style's section shows while EITHER glow's style selects it
    -- (shownWhen = { any = ... }, LibKa0s OptionsSwitch minor 1); the Offset rows serve three styles
    -- and stay, dimmed as before when neither glow uses them.
    -- red under: the knob rows with no shownWhen (all four sections drawn, dimmed).
    local NS, _, m = T.enableAddon()
    local _, drawn, heads = glowTab(NS, m)
    assertEqual(heads, "Effect|Offset|Proc (flipbook)", "both glows on Proc, the default (DW-03)")
    assertTrue(find(drawn, "Slider", "Main spec duration (seconds)") ~= nil)
    assertTrue(find(drawn, "Slider", "Main spec lines") == nil, "the Pixel border section is not drawn")
end)

test("glow sections: two styles chosen draw both sections; a re-pick re-renders the tab (DW-04)", function()
    local NS, _, m = T.enableAddon()
    local ctx = glowTab(NS, m)
    local drawn, heads = restyle(NS, m, ctx, "glow.offSpec.type", "pixel")
    assertEqual(heads, "Effect|Offset|Pixel border|Proc (flipbook)", "Proc for main, Pixel border for off-spec")
    -- Within a shown section the other glow's column stays dimmed (knobOff, unchanged).
    local mainLines, offLines = find(drawn, "Slider", "Main spec lines"), find(drawn, "Slider", "Off-spec lines")
    assertTrue(mainLines ~= nil and offLines ~= nil, "both columns of the pair are drawn")
    assertTrue(mainLines.disabled == true, "main is on Proc: its Pixel border column is dimmed")
    assertFalse(offLines.disabled == true, "the off-spec column is live")
    _, heads = restyle(NS, m, ctx, "glow.main.type", "button")
    assertEqual(heads, "Effect|Offset|Pixel border|Button (rotating rays)")
    _, heads = restyle(NS, m, ctx, "glow.offSpec.type", "button")
    assertEqual(heads, "Effect|Offset|Button (rotating rays)", "both on Button")
    drawn, heads = restyle(NS, m, ctx, "glow.main.type", "autocast")
    assertEqual(heads, "Effect|Offset|Auto cast sparkles|Button (rotating rays)")
    assertTrue(find(drawn, "Slider", "Main spec particles") ~= nil)
end, T.RETAIL_ONLY)

test("glow sections: a glow turned off still opens its style's section, dimmed (DW-04)", function()
    -- D-17: hiding follows the style alone, never the on/off check box.
    -- WoW Forever has the main glow alone (Forever port design §4.4): it is the one turned off there.
    local NS, _, m = T.enableAddon()
    local key = T.forever and "main" or "offSpec"
    assertTrue(NS.SchemaRuntime.Set("glow." .. key .. ".type", "pixel"))
    assertTrue(NS.SchemaRuntime.Set("glow." .. key .. ".enabled", false))
    local _, drawn, heads = glowTab(NS, m)
    assertEqual(heads, T.forever and "Effect|Offset|Pixel border" or "Effect|Offset|Pixel border|Proc (flipbook)")
    local off = find(drawn, "Slider", T.forever and "Main spec lines" or "Off-spec lines")
    assertTrue(off ~= nil and off.disabled == true, "the off glow's section shows, dimmed")
    -- The hidden rows stay in the schema: /dw set and Defaults still reach them.
    assertTrue(NS.SchemaRuntime.Set("glow.main.buttonFrequency", 0.5))
    assertEqual(NS.Setting("glow.main.buttonFrequency"), 0.5)
end)

-- ── the flow engine's stray-row report (LibKa0s v1.130.0, OptionsFlow minor 4) ──────────────

-- Open every page and every tab of its strip with a collecting error handler on the mock table the
-- library reads, and answer what it collected.
local function flowReports(NS, m)
    local reports = {}
    m.geterrorhandler = function() return function(msg) reports[#reports + 1] = msg end end
    local ok, err = pcall(function()
        for _, p in ipairs(PAGES) do
            local ctx = open(NS, m, p.key)
            for _, label in ipairs(stripOf(ctx)) do tab(m, ctx, label) end
        end
    end)
    m.geterrorhandler = nil
    assert(ok, err)
    return reports
end

-- options-ui-§7: once a group draws a subsection, every later row of that group carries one; from
-- OptionsFlow minor 4 a row that does not is raised through geterrorhandler when its page opens.
-- red under: a row with no `subgroup` appended after a subsection (the planted case below)
test("flow: no page or tab draws an unheaded row after a subsection (OptionsFlow minor 4)", function()
    local NS, _, m = T.enableAddon()
    local reports = flowReports(NS, m)
    assertEqual(#reports, 0, reports[1])
end)

test("flow: the walk is falsifiable, a planted row after Window > Layout's Tables is reported", function()
    local NS, _, m = T.enableAddon()
    NS.SchemaRuntime.AddRows({ { path = "window.flowProbe", type = "bool", page = "window",
        group = NS.L["Layout"], label = "Probe", default = false } })
    local reports = flowReports(NS, m)
    assertTrue(#reports >= 1, "the stray row is reported")
    assertTrue(tostring(reports[1]):find("window.flowProbe", 1, true) ~= nil, tostring(reports[1]))
    assertTrue(tostring(reports[1]):find("Tables", 1, true) ~= nil, "naming the subsection it follows")
end)
