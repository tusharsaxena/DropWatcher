-- tests/test_window_band.lua — visible rows first through the library's virtual band (W.VirtualBand,
-- LibKa0s#162, adopted IR-R-DropWatcher; it was modules/WindowSpan.lua, PL-R-DropWatcher VIRT,
-- Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS, the audit's ranks 1, 4, 6, 9 and 11):
-- every view is the library's band, the degraded band draws everything, then the Drops table at its
-- 200-drop cap, History's Expand all over a long log and the compact cards, each drawing pooled
-- frames for the viewport alone and drawing the band again on a scroll that leaves it. A frame the
-- client has not laid out (and the harness's, which answer only a height a case set) has no height:
-- every entry draws, as before.

local T = _G.DW_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local LINK = "|cffa335ee|Hitem:212::|h[Crown of Roaring Storms]|h|r"
local VIEW = 300   -- the viewport a case gives its scroll frame, px

local function drop(id)
    return {
        id = id, at = 100, link = LINK, isMine = false, sources = { chat = 1 },
        looter = { name = "Seta-Realm", guid = "Player-1-0000000A", classFile = "PRIEST" },
        facts = { ilvl = 311, equipLoc = "INVTYPE_HEAD", quality = 4 },
        me = { verdict = "upgrade", ilvlDelta = 19, reasons = {} },
        them = { verdict = "downgrade", ilvlDelta = -13, reasons = {} },
        trade = { state = "likely", reasonKey = "notUpgrade", args = { 311, 324 } },
        inspect = { status = "fresh", at = 60 },
    }
end

-- The feed seeded with `n` drops in one open group (as tests/test_compact_group.lua seeds it).
local function seedFeed(NS, n)
    local drops, byId, ids = {}, {}, {}
    for i = 1, n do
        local d = drop(i)
        drops[i], byId[i], ids[i] = d, d, i
    end
    local group = { key = "enc:1", label = "Boss", kind = "encounter", situation = "dungeon", at = 90, drops = ids }
    NS.LootFeed.Groups = function() return { group } end
    NS.LootFeed.Get = function(id) return byId[id] end
    NS.LootFeed.Drops = function() return drops end
    return drops
end

-- The scroll frame laid out as the client lays it out: a height, and an offset a case moves.
local function layOut(scroll, h)
    scroll:SetHeight(h)
    local offset = 0
    rawset(scroll, "GetVerticalScroll", function() return offset end)
    rawset(scroll, "SetVerticalScroll", function(self, v)
        offset = v
        self:__fire("OnVerticalScroll", v)
    end)
end

local function poolSize(pool) return #pool.active + #pool.free end

local function bound(h) return math.ceil((h + 2 * 120) / 18) + 1 end   -- 18 px: the least row height

local function yOf(frame) return -select(5, frame:GetPoint(1)) end

-- Where each drop sits in the drawn entries (1 is the group's header).
local function places(d)
    local at = {}
    for i, e in ipairs(d.entries) do if e.drop then at[e.drop.id] = i end end
    return at
end

-- ── the band ────────────────────────────────────────────────────────────────────────────────

-- red under: a view still on a band of its own (no W.VirtualBand behind NS.VirtualBand)
test("band: the Drops and History tables and both compact views draw through the library's VirtualBand", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    local W = m.LibStub("LibKa0s-Widgets-1.0", true)
    assertTrue(W and W.VirtualBand ~= nil, "the vendored Widgets carries the band")
    local made = {}
    local real = W.VirtualBand
    W.VirtualBand = function(scroll, opts) local vb = real(scroll, opts); made[#made + 1] = vb; return vb end
    NS.ShowWindow()
    NS.Window.SelectTab("history")
    NS.SetWindowMode("compact")
    NS.Window.Refresh()
    NS.Window.SelectTab("group")
    NS.Window.Refresh()
    W.VirtualBand = real
    local panes = NS.Window.Frame().panes
    local seen = {}
    for _, vb in ipairs(made) do seen[vb] = true end
    assertTrue(seen[panes.group.band] and seen[panes.history.band], "both tables")
    assertTrue(seen[panes.group.compactView.band] and seen[panes.history.compactView.band], "both compact views")
    assertTrue(panes.group.rowPool == panes.group.band:Pool("drop"), "the pane's pool is the band's")
    assertEqual(NS.WindowSpan, nil, "the host's own band is gone")
end)

test("band: without the library's band every entry is drawn in order, the open card under its row", function()
    local NS, m = T.newAddon()
    local made, painted = 0, {}
    local content = { SetHeight = function(s, h) s.h = h end }
    local function frame() made = made + 1; return { Show = function() end, Hide = function() end, GetHeight = function() return 30 end } end
    local function kind(h, measured)
        return { height = h, measured = measured, make = frame, place = function(f, _, y) f.y = y end,
            bind = function(f, e) painted[#painted + 1] = e.kind .. "@" .. f.y; if measured then return 40 end end }
    end
    local W = m.LibStub("LibKa0s-Widgets-1.0", true)
    local real = W.VirtualBand
    W.VirtualBand = nil
    local vb = NS.VirtualBand({ GetScrollChild = function() return content end },
        { kinds = { header = kind(20), drop = kind(18), card = kind(nil, true) } })
    W.VirtualBand = real
    local card = { kind = "card" }
    local d1, d2 = { id = 1 }, { id = 2 }
    local items, at = NS.BandItems({}, { { kind = "header" }, { kind = "drop", drop = d1 }, { kind = "drop", drop = d2 } },
        function(d) return d.id == 1 end, card)
    assertEqual(at, 3, "the card follows the open row")
    assertEqual(NS.BandEntryIndex(4, at), 3, "the row under the card keeps its stripe")
    assertEqual(vb:SetItems(items, 10), 10 + 20 + 18 + 40 + 18)
    assertEqual(table.concat(painted, ","), "header@10,drop@30,card@48,drop@88")
    assertEqual(content.h, 106)
    assertEqual(vb:Redraw(), nil, "no band to leave")
    vb:SetItems(items, 10)
    assertEqual(made, 4, "the pools reused on the next draw")
end)

-- ── Drops ───────────────────────────────────────────────────────────────────────────────────

local function shownDrops(n, h)
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.__now = 100
    NS.WindowFilterBar.Set("group", "view", "all")
    NS.ShowWindow()   -- empty: the scroll frame is laid out before the first rows draw, as in the client
    local pane = NS.Window.Frame().panes.group
    if h then layOut(pane.scroll, h) end
    seedFeed(NS, n)
    NS.Window.Refresh()
    return NS, pane, m
end

test("band: with no height every Drops row draws, as before the band", function()
    local NS = shownDrops(40)
    assertEqual(#NS.WindowGroup.Drawn().rows, 40)
end)

test("band: Drops at its 200-drop cap draws the viewport's rows alone, the table as tall as all of them", function()
    local NS, pane = shownDrops(200, VIEW)
    local d = NS.WindowGroup.Drawn()
    assertTrue(#d.rows >= 10 and #d.rows <= bound(VIEW), "rows drawn: " .. #d.rows)
    assertEqual(d.rows[1].drop.id, d.entries[2].drop.id, "the first row is the first drop")
    assertTrue(poolSize(pane.rowPool) <= bound(VIEW), "the pool never grew past the viewport")
    local pitch = yOf(d.rows[2]) - yOf(d.rows[1])
    assertTrue(pane.content:GetHeight() >= 200 * pitch, "the scroll child holds every row")
    assertEqual(#d.entries, 201, "every drop is still an entry: the filter and the footer read them all")
end)

test("band: a Drops scroll past the band draws the rows there, from the same pool", function()
    local NS, pane = shownDrops(200, VIEW)
    local d = NS.WindowGroup.Drawn()
    local at = places(d)
    local y0, pitch = yOf(d.rows[1]), yOf(d.rows[2]) - yOf(d.rows[1])
    pane.scroll:SetVerticalScroll(50 * pitch)   -- the band's overscan above the viewport now holds rows too
    local built = poolSize(pane.rowPool)
    assertTrue(built <= bound(VIEW))
    pane.scroll:SetVerticalScroll(100 * pitch)
    d = NS.WindowGroup.Drawn()
    local first, last = at[d.rows[1].drop.id], at[d.rows[#d.rows].drop.id]
    assertTrue(first > 2 and first <= 101 and last >= 101 + math.floor(VIEW / pitch), ("entries %d..%d"):format(first, last))
    assertEqual(poolSize(pane.rowPool), built, "no frame made")
    for _, row in ipairs(d.rows) do assertEqual(yOf(row), y0 + (at[row.drop.id] - 2) * pitch, "each row at its own place") end
end)

test("band: a Drops scroll inside the band draws nothing again", function()
    local NS, pane = shownDrops(200, VIEW)
    local lo = pane.band:Band()
    local first = NS.WindowGroup.Drawn().rows[1]
    pane.scroll:SetVerticalScroll(60)
    assertEqual((pane.band:Band()), lo, "the band drawn is the same")
    assertTrue(NS.WindowGroup.Drawn().rows[1] == first)
end)

test("band: the open detail card keeps its place under its row wherever the band is", function()
    local NS, pane = shownDrops(200, VIEW)
    local d = NS.WindowGroup.Drawn()
    local at = places(d)
    local id = d.entries[151].drop.id   -- the 150th row, past the band
    NS.WindowGroup.ToggleExpand(id)
    local card = NS.WindowGroup.Drawn().card
    -- The band measures it where it sits (the rows under it need its height) and lets it go.
    assertTrue(not card:IsShown(), "measured past the band, then back in its pool")
    assertEqual(NS.WindowGroup.Drawn().cardDropId, id, "measured for its row")
    local pitch = yOf(d.rows[2]) - yOf(d.rows[1])
    pane.scroll:SetVerticalScroll((at[id] - 2) * pitch - 40)
    d = NS.WindowGroup.Drawn()
    local row
    for _, r in ipairs(d.rows) do if r.drop.id == id then row = r end end
    assertTrue(row ~= nil, "its row is drawn")
    assertEqual(yOf(card), yOf(row) + pitch, "the card sits under its row")
    assertEqual(d.cardDropId, id)
end)

-- ── History ─────────────────────────────────────────────────────────────────────────────────

local function seedHistory(NS, groups, per)
    local out = {}
    for gi = 1, groups do
        local g = { key = "g" .. gi, label = "Boss " .. gi, kind = "encounter", situation = "dungeon", at = 1000 + gi * 100,
            seenBy = "Testchar-Testrealm", drops = {} }
        for di = 1, per do
            g.drops[di] = { itemLink = LINK, itemID = 212, looter = "M" .. di .. "-Realm", class = "WARRIOR", outcome = "seen",
                at = g.at + di, quality = 4, equipLoc = "INVTYPE_HEAD", ilvl = 311, me = { verdict = "upgrade", ilvlDelta = 3 } }
        end
        out[gi] = g
    end
    NS.addon.db.global.history = { groups = out }
end

test("band: History's Expand all over 1,000 kept drops draws frames for the viewport alone", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.__nowEpoch = 1000 + 21 * 100
    NS.ShowWindow()
    NS.Window.SelectTab("history")
    local pane = NS.Window.Frame().panes.history
    layOut(pane.scroll, VIEW)
    seedHistory(NS, 20, 50)
    NS.Window.Refresh()
    NS.WindowHistory.FoldAll(NS.WindowHistory.Drawn().entries, false)
    m.advance(0)
    local d = NS.WindowHistory.Drawn()
    assertEqual(#d.entries, 1020, "every group open, every drop an entry")
    assertTrue(#d.rows + #d.headers <= bound(VIEW), "frames drawn: " .. (#d.rows + #d.headers))
    assertTrue(poolSize(pane.rowPool) + poolSize(pane.headPool) <= bound(VIEW) + 1, "the pools stay at the viewport")
    pane.scroll:SetVerticalScroll(8000)
    d = NS.WindowHistory.Drawn()
    assertTrue(#d.rows > 0 and d.rows[1].entry ~= nil, "the rows at the new offset are drawn")
    assertTrue(poolSize(pane.rowPool) + poolSize(pane.headPool) <= bound(VIEW) + 2)
end)

-- ── the compact cards ───────────────────────────────────────────────────────────────────────

test("band: the compact cards at the 200-drop cap draw the viewport's cards alone, and the band on a scroll", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.__now = 100
    NS.WindowFilterBar.Set("group", "view", "all")
    NS.LootFeed.Groups = function() return {} end
    NS.SetWindowMode("compact")
    NS.ShowWindow()
    local cv = NS.Window.Frame().panes.group.compactView
    layOut(cv.scroll, VIEW)
    seedFeed(NS, 200)
    NS.Window.Refresh()
    local d = NS.WindowGroup.Drawn()
    assertTrue(d.compact and #d.rows >= 2 and #d.rows <= 12, "cards drawn: " .. #d.rows)
    cv.scroll:SetVerticalScroll(2000)   -- the band's overscan above the viewport now holds cards too
    local built = poolSize(cv.cardPool)
    cv.scroll:SetVerticalScroll(5000)
    d = NS.WindowGroup.Drawn()
    local at = places(d)
    assertTrue(#d.rows >= 2 and at[d.rows[1].dropId] > 50, "the cards at the new offset: from entry " .. tostring(at[d.rows[1].dropId]))
    assertEqual(poolSize(cv.cardPool), built, "the pool stays at the viewport")
    assertTrue(built <= 12)
end)

-- The owner's Lua error (FU-DW-BAND, Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS/, 2026-12-22,
-- looting a skinned item with the window open): `WidgetsVirtualBand.lua:272: attempt to perform
-- arithmetic on field '?' (a nil value)`. CG.Draw's SetItems read the scroll frame's height, the
-- client resolved its size in that read and fired OnSizeChanged there and then, and NS.WatchBand's
-- hook ran CG.RedrawBand inside the band's own pass, before the new drop had a top. The scroll below
-- does what the client did: once armed, its next GetHeight fires OnSizeChanged. The fix is the
-- library's (FU-LK-VB, WidgetsVirtualBand minor 2); this is the host's regression guard.
test("band: a compact size change fired inside the band's own pass raises nothing and draws every card", function()
    -- red under WidgetsVirtualBand minor 1: the owner's error, out of CG.RedrawBand's vb:Redraw
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    m.__now = 100
    NS.WindowFilterBar.Set("group", "view", "all")
    NS.LootFeed.Groups = function() return {} end
    NS.SetWindowMode("compact")
    NS.ShowWindow()
    local cv = NS.Window.Frame().panes.group.compactView
    layOut(cv.scroll, VIEW)
    seedFeed(NS, 2)
    NS.Window.Refresh()
    assertEqual(#NS.WindowGroup.Drawn().rows, 2, "the cards before the loot")
    local armed, fired = false, 0
    local getHeight = cv.scroll.GetHeight
    rawset(cv.scroll, "GetHeight", function(self)
        if armed then
            armed = false
            fired = fired + 1
            self:__fire("OnSizeChanged", 300, VIEW)
        end
        return getHeight(self)
    end)
    seedFeed(NS, 3)   -- the loot: one drop more
    armed = true
    local ok, err = pcall(NS.Window.Refresh)
    assertTrue(ok, "no error: " .. tostring(err))
    assertEqual(fired, 1, "the size hook ran inside the redraw")
    local d = NS.WindowGroup.Drawn()
    assertEqual(#d.rows, 3, "every card drawn, the new one too")
    local seen = {}
    for _, row in ipairs(d.rows) do seen[row.dropId] = true end
    assertTrue(seen[1] and seen[2] and seen[3], "each drop has its card")
    assertTrue(yOf(d.rows[2]) > yOf(d.rows[1]) and yOf(d.rows[3]) > yOf(d.rows[2]), "each card under the one before")
end)
