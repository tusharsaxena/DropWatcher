-- tests/test_history.lua — the history (design spec §10): the pure core (the shape, the snapshot,
-- the caps, the outcomes moving forward only, declined by hand, the trade-completion match), the
-- edge on the bus (DropAdded records a live drop, DropUpdated refreshes it, AskStateChanged moves
-- its outcome), the trade window's events (a completed trade marks a drop received or traded away;
-- an unfinished one marks nothing), Purge history… behind its confirmation, and the
-- History tab built headless: kept groups under their headers, the outcome column, the row menu,
-- the filter and the empty line.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function link(id) return ("|cffa335ee|Hitem:%d::|h[Item %d]|h|r"):format(id, id) end

local function H() return T.newAddon().History end

local function rec(over)
    local r = {
        id = 1, link = link(500), itemID = 500, at = 10, isMine = false, situation = "dungeon",
        looter = { name = "Brakk-Testrealm", guid = "Player-1-0000000A", classFile = "WARRIOR" },
        facts = { ilvl = 610, equipLoc = "INVTYPE_FINGER", quality = 4 },
        me = { verdict = "upgrade", ilvlDelta = 10, baseline = { link = link(9) }, reasons = { { key = "x" } } },
        them = { verdict = "downgrade", ilvlDelta = -6, reasons = {} },
        trade = { state = "likely", reasonKey = "notUpgrade", basis = "rule", args = { 610, 616 } },
        groupKey = "enc:2900:5", group = { key = "enc:2900:5", label = "Boss A", kind = "encounter" },
    }
    for k, v in pairs(over or {}) do r[k] = v end
    return r
end

local function entry(over)
    -- Seen by you (the mock's player), so the Character dropdown's Current shows it (feedback-2 §4).
    local e = { itemLink = link(500), itemID = 500, looter = "Brakk-Testrealm", outcome = "seen", at = 1,
        seenBy = "Testchar-Testrealm" }
    for k, v in pairs(over or {}) do e[k] = v end
    return e
end

-- ── the pure core ───────────────────────────────────────────────────────────────────────────

test("history: Normalize gives the shape in place and keeps the retention row", function()
    local Hi = H()
    local hist = { retentionDays = 14 }
    assertTrue(Hi.Normalize(hist) == hist)
    assertEqual(hist.v, 1); assertEqual(#hist.groups, 0); assertEqual(hist.retentionDays, 14)
    hist.groups = "broken"
    Hi.Normalize(hist)
    assertEqual(type(hist.groups), "table", "a broken list is replaced, not the table")
end)

test("history: Snapshot keeps the drop small: link, looter, verdicts, trade, `seen`", function()
    local Hi = H()
    local e = Hi.Snapshot(rec({ trade = { state = "no", reasonKey = "x", args = { 1, {}, 3 } } }), 1234)
    assertEqual(e.itemLink, link(500)); assertEqual(e.itemID, 500)
    assertEqual(e.looter, "Brakk-Testrealm"); assertEqual(e.class, "WARRIOR")
    assertEqual(e.ilvl, 610); assertEqual(e.equipLoc, "INVTYPE_FINGER"); assertEqual(e.quality, 4)
    assertEqual(e.me.verdict, "upgrade"); assertEqual(e.me.ilvlDelta, 10)
    assertNil(e.me.reasons, "no reasons or baseline tables kept"); assertNil(e.me.baseline)
    assertEqual(e.them.verdict, "downgrade")
    assertEqual(#e.trade.args, 1, "the args stop at the first table")
    assertEqual(e.outcome, "seen"); assertEqual(e.at, 1234); assertNil(e.isMine)
    local mine = Hi.Snapshot(rec({ isMine = true, them = false, itemID = false }), 1)
    assertTrue(mine.isMine); assertNil(mine.them); assertEqual(mine.itemID, 500, "read from the link")
end)

test("history: Record groups by key, newest last; no group cap, 50 drops a group", function()
    local Hi = H()
    local hist = Hi.Normalize({})
    Hi.Record(hist, { key = "a", label = "A" }, entry())
    Hi.Record(hist, { key = "a", label = "A" }, entry())
    Hi.Record(hist, { key = "b", label = "B" }, entry())
    assertEqual(#hist.groups, 2); assertEqual(#hist.groups[1].drops, 2)
    -- red under: the retired 20-group cap (FB2-7): a 25th group drops nothing
    for i = 1, 23 do Hi.Record(hist, { key = "g" .. i }, entry()) end
    assertEqual(#hist.groups, 25, "every group is kept; age, not count, retires them")
    local first = hist.groups[25].drops
    for _ = 1, Hi.MAX_DROPS + 3 do Hi.Record(hist, { key = "g23" }, entry()) end
    assertEqual(#first, Hi.MAX_DROPS, "50 drops per group")
    assertEqual(Hi.CEILING, 5000)
end)

test("history: the safety ceiling drops the oldest drops first, and an emptied group goes", function()
    local Hi = H()
    local hist = Hi.Normalize({})
    local a1 = Hi.Record(hist, { key = "a" }, entry({ at = 1 }), 3)
    local a2 = Hi.Record(hist, { key = "a" }, entry({ at = 2 }), 3)
    Hi.Record(hist, { key = "b" }, entry({ at = 3 }), 3)
    assertEqual(#hist.groups, 2)
    -- red under: no ceiling (a 4th drop over a ceiling of 3 stays)
    Hi.Record(hist, { key = "b" }, entry({ at = 4 }), 3)
    assertTrue(a1.gone and not a2.gone, "the oldest drop went first")
    assertEqual(#hist.groups[1].drops, 1)
    Hi.Record(hist, { key = "c" }, entry({ at = 5 }), 3)
    assertTrue(a2.gone)
    assertEqual(#hist.groups, 2, "the emptied group went too")
    assertEqual(hist.groups[1].key, "b"); assertEqual(hist.groups[2].key, "c")
    assertEqual(Hi.Trim(hist, 1), 2, "two more drops over a ceiling of 1")
    assertEqual(#hist.groups, 1); assertEqual(hist.groups[1].key, "c")
end)

test("history: an automatic outcome only moves forward", function()
    local Hi = H()
    local e = entry()
    assertTrue(Hi.Advance(e, "asked")); assertEqual(e.outcome, "asked")
    assertFalse(Hi.Advance(e, "offered"), "the same rank")
    assertTrue(Hi.Advance(e, "expired"))
    assertFalse(Hi.Advance(e, "asked"), "asked never undoes expired")
    assertFalse(Hi.Advance(e, "nonsense"))
    assertTrue(Hi.Advance(e, "received"))
    assertFalse(Hi.Advance(e, "expired"))
end)

test("history: Refresh takes the latest verdicts, and an expired trade makes it `expired`", function()
    local Hi = H()
    local e = Hi.Snapshot(rec(), 1)
    assertFalse(Hi.Refresh(e, rec({ me = { verdict = "sidegrade", ilvlDelta = 2 } })))
    assertEqual(e.me.verdict, "sidegrade")
    assertTrue(Hi.Refresh(e, rec({ trade = { state = "no", reasonKey = "expired", args = { 7300, 7200 } } })))
    assertEqual(e.outcome, "expired")
end)

test("history: Refresh's second answer says whether anything it stores changed", function()
    local Hi = H()
    local e = Hi.Snapshot(rec(), 1)
    local _, moved = Hi.Refresh(e, rec())
    assertFalse(moved, "the same verdicts and trade")
    _, moved = Hi.Refresh(e, rec({ them = { verdict = "upgrade", ilvlDelta = 4 } }))
    assertTrue(moved, "their verdict moved")
    _, moved = Hi.Refresh(e, rec({ them = { verdict = "upgrade", ilvlDelta = 4 },
        trade = { state = "likely", reasonKey = "notUpgrade", basis = "rule", args = { 610, 617 } } }))
    assertTrue(moved, "a trade arg moved")
    _, moved = Hi.Refresh(e, rec({ them = { verdict = "upgrade", ilvlDelta = 4 },
        trade = { state = "likely", reasonKey = "notUpgrade", basis = "rule", args = { 610, 617 } } }))
    assertFalse(moved)
end)

test("history: declined is set by hand, and clearing it puts back what it replaced", function()
    local Hi = H()
    local e = entry({ outcome = "asked" })
    assertTrue(Hi.SetDeclined(e, true)); assertEqual(e.outcome, "declined")
    assertFalse(Hi.SetDeclined(e, true), "already declined")
    assertFalse(Hi.Advance(e, "expired"), "an automatic move never undoes the player's")
    assertTrue(Hi.SetDeclined(e, false)); assertEqual(e.outcome, "asked")
    assertFalse(Hi.SetDeclined(e, false))
    local got = entry({ outcome = "received" })
    assertFalse(Hi.SetDeclined(got, true), "a received drop keeps that")
end)

test("history: a completed trade matches the partner's drop first, then any, one entry per item", function()
    local Hi = H()
    local hist = Hi.Normalize({})
    local lyra = Hi.Record(hist, { key = "a" }, entry({ looter = "Lyra-Mock52" }), 20)
    local brakk = Hi.Record(hist, { key = "a" }, entry({ looter = "Brakk" }), 20)
    local other = Hi.Record(hist, { key = "b" }, entry({ looter = "Seta", itemID = 501, itemLink = link(501) }), 20)
    local m = Hi.MatchTrade(hist, { partner = "Lyra-Mock52", received = { link(500) }, given = {} })
    assertEqual(#m, 1); assertTrue(m[1].entry == lyra, "the partner's own drop, though older")
    assertEqual(m[1].outcome, "received")
    m = Hi.MatchTrade(hist, { partner = "Stranger", received = { link(500), link(500), link(500) } })
    assertEqual(#m, 2, "two drops of that item, so two matches")
    assertTrue(m[1].entry == brakk, "the newest first")
    m = Hi.MatchTrade(hist, { partner = "Seta", received = { link(999) } })
    assertEqual(#m, 0, "no drop of that item")
    other.outcome = "received"
    assertEqual(#Hi.MatchTrade(hist, { received = { link(501) } }), 0, "already received")
end)

test("history: an item you gave marks your own drop traded away, never someone else's", function()
    local Hi = H()
    local hist = Hi.Normalize({})
    Hi.Record(hist, { key = "a" }, entry({ itemID = 600, itemLink = link(600) }), 20)
    assertEqual(#Hi.MatchTrade(hist, { given = { link(600) } }), 0)
    local mine = Hi.Record(hist, { key = "a" }, entry({ itemID = 600, itemLink = link(600), isMine = true }), 20)
    local m = Hi.MatchTrade(hist, { given = { link(600) }, received = { link(600) } })
    assertEqual(#m, 2)
    assertTrue(m[2].entry == mine); assertEqual(m[2].outcome, "tradedAway")
    assertFalse(m[1].entry == mine, "your own drop is never one you received")
end)

-- ── the edge ────────────────────────────────────────────────────────────────────────────────

-- An enabled instance whose feed answers `drops` by id.
local function enabled(drops)
    local NS, _, m = T.enableAddon()
    local byId = {}
    for _, d in ipairs(drops or {}) do byId[d.id] = d end
    NS.LootFeed.Get = function(id) return byId[id] end
    local seen = { changed = 0 }
    NS.Bus:NewTarget():RegisterMessage(NS.MSG.HISTORY_CHANGED, function() seen.changed = seen.changed + 1 end)
    return NS, m, seen, byId
end

local function added(NS, id) NS.addon:SendMessage(NS.MSG.DROP_ADDED, id) end

test("history edge: DropAdded records a live drop in DB.global, never a test drop, and keeps the retention row", function()
    local NS, _, seen = enabled({ rec(), rec({ id = 2, test = true }) })
    assertTrue(NS.SchemaRuntime.Set("global.history.retentionDays", 90))
    added(NS, 1); added(NS, 2); added(NS, 1)
    local g = NS.addon.db.global.history
    assertEqual(g.retentionDays, 90, "the retention row's value is still in the table")
    assertEqual(g.v, 1); assertEqual(#g.groups, 1); assertEqual(#g.groups[1].drops, 1)
    assertEqual(g.groups[1].label, "Boss A"); assertEqual(g.groups[1].situation, "dungeon")
    assertTrue(g.groups[1].key:find("^enc:2900:5@") ~= nil, "keyed by the feed group and the session")
    assertEqual(seen.changed, 1)
    assertEqual(NS.History.OutcomeOf(1), "seen"); assertNil(NS.History.OutcomeOf(2))
end)

test("history edge: DropUpdated refreshes the entry; an expired trade makes it `expired`", function()
    local NS, _, _, byId = enabled({ rec() })
    added(NS, 1)
    byId[1] = rec({ trade = { state = "no", reasonKey = "expired", args = { 7300, 7200 } } })
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "trade")
    assertEqual(NS.History.OutcomeOf(1), "expired")
    assertEqual(NS.History.EntryOf(1).trade.state, "no")
end)

test("history edge: a DropUpdated that changes nothing kept sends no HistoryChanged", function()
    local NS, _, seen, byId = enabled({ rec() })
    added(NS, 1)
    assertEqual(seen.changed, 1)
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "score")
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "inspect")
    assertEqual(seen.changed, 1, "nothing the history keeps moved")
    byId[1] = rec({ them = { verdict = "upgrade", ilvlDelta = 3 } })
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "inspect")
    assertEqual(seen.changed, 2)
end)

test("history edge: a sent ask is `asked`, a sent offer or announce `offered`; other states nothing", function()
    local NS = enabled({ rec(), rec({ id = 2, isMine = true }) })
    added(NS, 1); added(NS, 2)
    local M = NS.MSG.ASK_STATE_CHANGED
    NS.addon:SendMessage(M, 1, "queued", "ask", "Brakk-Testrealm")
    assertEqual(NS.History.OutcomeOf(1), "seen")
    NS.addon:SendMessage(M, 1, "sent", "ask", "Brakk-Testrealm")
    assertEqual(NS.History.OutcomeOf(1), "asked")
    NS.addon:SendMessage(M, 2, "sent", "announce", "group")
    assertEqual(NS.History.OutcomeOf(2), "offered")
    NS.addon:SendMessage(M, "post:1:1", "sent", "announce", "group")
end)

local function complete(m)
    m.__fire("UI_INFO_MESSAGE", m.LE_GAME_ERR_TRADE_COMPLETE, m.ERR_TRADE_COMPLETE)
end

-- A trade with Brakk (party1's name) in which you get `got` and give `gave`. Brakk accepts, then
-- your accept completes it with no both-accepted update; the window empties and closes (twice),
-- then "Trade complete." arrives, unless `finish` is false (a cancel) or "before" (it comes first).
local function trade(m, got, gave, finish)
    m.units.NPC = { name = "Brakk" }
    m.__fire("TRADE_SHOW")
    m.tradeItems.target = got or {}
    m.tradeItems.player = gave or {}
    m.__fire("TRADE_TARGET_ITEM_CHANGED", 1)
    m.__fire("TRADE_ACCEPT_UPDATE", 0, 1)
    if finish == "before" then complete(m) end
    m.tradeItems.target, m.tradeItems.player = {}, {}
    m.__fire("TRADE_TARGET_ITEM_CHANGED", 1)
    m.__fire("TRADE_CLOSED")
    m.__fire("TRADE_CLOSED")
    if finish == nil then complete(m) end
end

test("history trade: a completed trade marks the drop you got `received`, and the Ask button `Traded`", function()
    local NS, m, seen = enabled({ rec() })
    added(NS, 1)
    local before = seen.changed
    trade(m, { link(500) })
    assertEqual(NS.History.OutcomeOf(1), "received")
    assertEqual(seen.changed, before + 1)
    local drop = rec()
    assertEqual(NS.History.AskState(drop, "sent"), "traded")
    local a = NS.WindowCells.Ask(drop, "traded")
    assertEqual(a.text, "Traded"); assertFalse(a.enabled); assertEqual(a.icon, "confirm")
    assertNil(NS.History.OpenTrade(), "nothing is left open")
end)

test("history trade: \"Trade complete.\" before the close completes it too", function()
    local NS, m = enabled({ rec() })
    added(NS, 1)
    trade(m, { link(500) }, nil, "before")
    assertEqual(NS.History.OutcomeOf(1), "received")
end)

test("history trade: a close after both accepted with no \"Trade complete.\" completes nothing", function()
    local NS, m = enabled({ rec() })
    added(NS, 1)
    m.units.NPC = { name = "Brakk" }
    m.__fire("TRADE_SHOW")
    m.tradeItems.target = { link(500) }
    m.__fire("TRADE_ACCEPT_UPDATE", 1, 1)
    m.__fire("TRADE_CLOSED")
    m.__fire("UI_INFO_MESSAGE", 1, "Some other message.")
    assertEqual(NS.History.OutcomeOf(1), "seen", "a failed trade (a full bag, out of range)")
    m.advance(NS.History.CLOSED_GRACE + 1)
    complete(m)
    assertEqual(NS.History.OutcomeOf(1), "seen", "a late message belongs to no trade")
end)

test("history trade: an item you gave marks your drop `tradedAway`", function()
    local NS, m = enabled({ rec({ isMine = true }) })
    added(NS, 1)
    trade(m, {}, { link(500) })
    assertEqual(NS.History.OutcomeOf(1), "tradedAway")
end)

test("history trade: a canceled trade completes nothing; the offer is the last one accepted", function()
    local NS, m = enabled({ rec(), rec({ id = 2, itemID = 501, link = link(501) }) })
    added(NS, 1); added(NS, 2)
    trade(m, { link(500) }, nil, false)
    assertEqual(NS.History.OutcomeOf(1), "seen", "canceled: no \"Trade complete.\"")
    m.units.NPC = { name = "Brakk" }
    m.__fire("TRADE_SHOW")
    m.tradeItems.target = { link(500) }
    m.__fire("TRADE_ACCEPT_UPDATE", 1, 0)
    m.tradeItems.target = { link(501) }
    m.__fire("TRADE_TARGET_ITEM_CHANGED", 1)
    m.__fire("TRADE_ACCEPT_UPDATE", 0, 0)
    m.__fire("TRADE_ACCEPT_UPDATE", 0, 1)
    m.tradeItems.target = {}
    m.__fire("TRADE_CLOSED")
    complete(m)
    assertEqual(NS.History.OutcomeOf(1), "seen", "swapped out before the final accept")
    assertEqual(NS.History.OutcomeOf(2), "received")
end)

test("history: Purge history… asks first, and empties the log only on Yes; the retention row stays", function()
    local NS, m = enabled({ rec() })
    added(NS, 1)
    -- red under: the popup is the History tab's (WindowHistory.AskClear), not the History module's
    -- (feedback-15 spec §3: the settings row reaches it without a UI dependency)
    assertTrue(NS.WindowHistory.AskClear == nil, "the tab no longer owns it")
    NS.History.AskClear()
    assertEqual(m.popupsShown[#m.popupsShown][1], NS.History.CLEAR_POPUP)
    assertEqual(#NS.History.Groups(), 1, "nothing cleared before the answer")
    local popup = m.StaticPopupDialogs[NS.History.CLEAR_POPUP]
    assertEqual(popup.text, "Purge the drop history on every character? This cannot be undone.")
    -- red under: a popup without preferredIndex (DW-62 review F-006): slot 3, clear of Blizzard's own
    assertEqual(popup.preferredIndex, 3)
    popup.OnAccept()
    assertEqual(#NS.History.Groups(), 0)
    assertTrue(NS.SchemaRuntime.Set("global.history.retentionDays", 60))
    NS.History.Clear()
    assertEqual(NS.addon.db.global.history.retentionDays, 60)
    assertNil(NS.History.OutcomeOf(1))
end)

test("history: the diagnostics' feed section reports the history and the trade", function()
    local NS = enabled({ rec() })
    added(NS, 1)
    NS.DebugLog:Clear()
    NS.addon:OnSlashCommand("diagnostics")
    local text = table.concat(NS.DebugLog.buffer, "\n")
    assertTrue(text:find("feed: history groups=1 drops=1/5000 keep=90d session=1 trade=none", 1, true) ~= nil, text)
end)

-- ── the History tab ─────────────────────────────────────────────────────────────────────────

local DAY = 86400

-- Two groups kept from earlier sessions, then the tab shown.
local function shownTab(mutate, opts)
    -- Ka0s Default by name (DW-FP03): these cases pin the look before skins on both clients.
    local o = { skin = "ka0s" }
    for k, v in pairs(opts or {}) do o[k] = v end
    local NS, _, m = T.enableAddon(o)
    local now = m.time()
    local hist = NS.History.Store()
    hist.groups = {
        { key = "old", label = "Boss Old", kind = "encounter", situation = "raid", at = now - 3 * DAY, drops = {
            entry({ at = now - 3 * DAY, outcome = "received", class = "WARRIOR", ilvl = 600, equipLoc = "INVTYPE_FINGER",
                me = { verdict = "upgrade", ilvlDelta = 8 }, trade = { state = "likely", reasonKey = "notUpgrade", args = {} } }),
        } },
        { key = "new", label = "Boss New", kind = "encounter", situation = "dungeon", at = now - 120, drops = {
            entry({ at = now - 120, itemLink = link(501), outcome = "asked", ilvl = 610 }),
            entry({ at = now - 100, itemLink = link(502), outcome = "expired", isMine = true, ilvl = 612 }),
        } },
    }
    if mutate then mutate(NS, hist) end
    NS.ShowWindow()
    NS.Window.SelectTab("history")
    return NS, NS.WindowHistory.Drawn(), m
end

local function textOf(region) return region and region:GetText() end

test("history tab: kept groups newest first, the first open, each row's outcome painted", function()
    local NS, drawn = shownTab()
    assertEqual(#drawn.headers, 2); assertEqual(#drawn.rows, 2, "the older group is collapsed")
    assertEqual(drawn.entries[1].group.key, "new")
    assertTrue(textOf(drawn.headers[1].text):find("^Boss New · Dungeon · 2m ago · 2 drops") ~= nil, textOf(drawn.headers[1].text))
    assertTrue(textOf(drawn.headers[2].text):find("3 days ago", 1, true) ~= nil)
    local outcomes = {}
    for _, r in ipairs(drawn.rows) do outcomes[#outcomes + 1] = textOf(r.cells.outcome.text) end
    table.sort(outcomes)
    assertEqual(table.concat(outcomes, ","), "Asked,Expired")
    -- The action buttons' tones (feedback-12 spec §0): Asked yellow (waiting), Expired red (fell through).
    local want = { Asked = NS.Constants.TONE.yellow, Expired = NS.Constants.TONE.red }
    for _, r in ipairs(drawn.rows) do
        local t = r.cells.outcome.text
        local r1, g1, b1 = t:GetTextColor()
        local c = want[textOf(t)]
        assertEqual(table.concat({ r1, g1, b1 }, ","), table.concat({ c.r, c.g, c.b }, ","), textOf(t))
    end
    assertEqual(NS.WindowFilterBar.State("history").content, "all", "the tab opens on Content: All")
    assertEqual(next(NS.WindowFilterBar.State("history").view), nil, "and View: All")
    assertEqual(drawn.foot.info, "2 groups, 3 drops · kept for 90 days")
    for _, r in ipairs(drawn.rows) do
        for key, c in pairs(r.cells) do
            local itemTip = c.showItem and c.itemButton.link ~= nil   -- the real item tooltip (DW-80)
            if c:IsShown() then assertTrue(itemTip or #NS.Window.TooltipOf(c) >= 2, key .. " has a reason") end
        end
    end
end)

-- Feedback-2 spec §8 (FB2-9): History's rows follow the same Layout rows as Drops.
test("history tab: rows take the Window page's row height and font size", function()
    local NS, drawn = shownTab()
    local r = drawn.rows[1]
    assertEqual(r:GetHeight(), 18); assertEqual(r.cells.outcome:GetHeight(), 18)
    assertEqual(r.cells.item.button:GetWidth(), 16)
    local _, size = r.cells.outcome.text:GetFont()
    assertEqual(size, 10, "the template's own size by default")
    NS.SchemaRuntime.Set("window.rowHeight", 30)
    NS.SchemaRuntime.Set("window.fontSize", 13)
    drawn = NS.WindowHistory.Drawn()
    r = drawn.rows[1]
    assertEqual(r:GetHeight(), 30)
    _, size = r.cells.outcome.text:GetFont()
    assertEqual(size, 13)
    local _, _, _, _, y1 = drawn.rows[1]:GetPoint(1)
    local _, _, _, _, y2 = drawn.rows[2]:GetPoint(1)
    assertEqual(math.abs(y2 - y1), 30, "the next row starts one row height down")
end)

test("history tab: a header click opens a collapsed group; the filter's Content cuts earlier sessions", function()
    local NS = shownTab()
    NS.WindowHistory.ToggleGroup("old", true)
    local drawn = NS.WindowHistory.Drawn()
    assertEqual(#drawn.rows, 3)
    NS.WindowFilterBar.Set("history", "content", "session")
    drawn = NS.WindowHistory.Drawn()
    assertEqual(#drawn.entries, 0, "every kept drop is from before this session")
    assertEqual(textOf(drawn.pane.placeholder), "No kept drop matches the filters. View: All, Character: All and Content: All show everything.")
end)

-- THE ROW MENU is LibKa0s-Widgets' shared menu (V89A-DWH): W.ContextMenu through NS.ContextMenu, at
-- the pointer, in this addon's skin. The rows the seam hands the library are captured (and passed on,
-- so the library's own menu opens). Without the library the client's MenuUtil menu is the fallback,
-- and without either the row acts at once.

local function captureMenu(NS)
    local seen, open = {}, NS.ContextMenu
    NS.ContextMenu = function(anchor, rows, opts)
        local menu = open(anchor, rows, opts)
        seen[#seen + 1] = { anchor = anchor, rows = rows, opts = opts, menu = menu }
        return menu
    end
    return seen
end

local function recordingMenuUtil(m)
    local made = {}
    m.MenuUtil = { CreateContextMenu = function(o, gen)
        gen(o, { CreateButton = function(_, text, fn) made[#made + 1] = { owner = o, text = text, fn = fn } end })
    end }
    return made
end

test("history tab: a right-click opens the library's skinned menu at the pointer, one flat row that marks the row declined", function()
    local NS, drawn, m = shownTab()
    local made = recordingMenuUtil(m)
    local seen = captureMenu(NS)
    local reads, cursor = 0, m.GetCursorPosition
    m.GetCursorPosition = function() reads = reads + 1; return cursor() end
    local row = drawn.rows[1]
    local e = row.entry
    row:GetScript("OnMouseUp")(row, "RightButton")
    assertEqual(#seen, 1, "one W.ContextMenu call")
    local call = seen[1]
    assertTrue(call.anchor == row, "anchored on the row")
    assertTrue(call.opts and call.opts.cursor == true, "opened at the pointer, as the client's menu was")
    assertTrue(call.menu ~= nil and call.menu:IsShown(), "the library's shared menu is open")
    assertEqual(reads, 1, "the library placed it at the pointer, not under the row")
    assertEqual(#call.rows, 1, "one entry")
    local r = call.rows[1]
    assertEqual(r.label, "Mark as declined")
    assertTrue(r.submenu == nil and r.radio == nil and r.selected == nil and r.keepOpen == nil,
        "a flat plain row: no submenu, no tick, closes on the pick")
    assertEqual(#made, 0, "the client's menu is not opened beside it")
    assertTrue(e.outcome ~= "declined", "nothing changes until the pick")
    r.onClick(r.value, r)
    assertEqual(e.outcome, "declined")
    row.cells.slot:GetScript("OnMouseUp")(row.cells.slot, "RightButton")
    assertEqual(#seen, 2, "a cell's right-click is its row's")
    assertEqual(seen[2].rows[1].label, "Clear declined")
    seen[2].rows[1].onClick(seen[2].rows[1].value, seen[2].rows[1])
    assertTrue(e.outcome ~= "declined")
end)

test("history tab: without LibKa0s-Widgets the row menu is the client's, and without that it acts at once", function()
    local NS, drawn, m = shownTab(nil, { skip = { "libs/LibKa0s/Widgets.lua" } })
    assertTrue(NS.ContextMenu(drawn.rows[1], { { label = "x" } }) == nil, "the seam answers nil")
    local row = drawn.rows[1]
    local e = row.entry
    row:GetScript("OnMouseUp")(row, "RightButton")
    assertEqual(e.outcome, "declined", "no MenuUtil: it acts at once")
    local made = recordingMenuUtil(m)
    row.cells.slot:GetScript("OnMouseUp")(row.cells.slot, "RightButton")
    assertEqual(#made, 1, "one button")
    assertEqual(made[1].text, "Clear declined")
    assertTrue(made[1].owner == row, "the client's menu on the row")
    made[1].fn()
    assertTrue(e.outcome ~= "declined")
end)

test("history tab: with nothing kept it says what it will hold, and the footer has no Purge history…", function()
    local NS, drawn = shownTab(function(_, hist) hist.groups = {} end)
    assertEqual(#drawn.entries, 0)
    assertTrue(drawn.pane.placeholder:IsShown())
    assertEqual(textOf(drawn.pane.placeholder), "Drops from earlier encounters appear here.")
    -- red under: Purge history… (Clear history then) still on the strip (feedback-15 spec §3 moves it to Settings)
    assertEqual(table.concat(NS.FooterRow.Shown(), ","), "fold", "the toggle alone (RX-24)")
end)

test("history tab: HistoryChanged repaints the shown window on the next frame", function()
    local NS, _, m = shownTab()
    local hist = NS.History.Store()
    hist.groups[2].drops[3] = entry({ at = m.time(), itemLink = link(503) })
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED)
    assertEqual(#NS.WindowHistory.Drawn().rows, 2, "not yet")
    m.advance(0)
    assertEqual(#NS.WindowHistory.Drawn().rows, 3)
end)

test("history tab: a DropUpdated that changes the history still repaints the window once", function()
    local NS, _, m = shownTab()
    local byId = { [1] = rec() }
    NS.LootFeed.Get = function(id) return byId[id] end
    NS.addon:SendMessage(NS.MSG.DROP_ADDED, 1)
    m.advance(0)
    local passes, real = 0, NS.Window.Refresh
    NS.Window.Refresh = function(...) passes = passes + 1; return real(...) end
    byId[1] = rec({ them = { verdict = "upgrade", ilvlDelta = 3 } })
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "inspect")
    m.advance(0)
    NS.Window.Refresh = real
    assertEqual(passes, 1, "DropUpdated and HistoryChanged share one pass")
end)

-- ── the entries cache (PL-R-DropWatcher CACHE, the audit's rank 4) ──────────────────────────

local function cacheOf(NS) return NS.WindowHistory.EntriesCacheState() end

-- The entries as text: each header's count and each drop's link and outcome, in order.
local function entriesText(entries)
    local out = {}
    for _, e in ipairs(entries) do
        local whys = {}
        for _, h in ipairs(e.hidden or {}) do whys[#whys + 1] = tostring(h.why) end
        out[#out + 1] = e.kind == "header" and (e.group.key .. ":" .. e.count .. "/" .. e.total .. "[" .. table.concat(whys, ",") .. "]")
            or (tostring(e.drop.link):match("item:(%d+)") .. "=" .. tostring(e.drop.outcome))
    end
    return table.concat(out, " ")
end

test("history tab: a repaint with nothing kept changed builds no group again, and reads as an uncached build", function()
    local NS = shownTab()
    local c = NS.WindowHistory.EntriesCacheState   -- red under: no cache, every repaint walked every entry
    assertTrue(c ~= nil, "the tab keeps its entries")
    local built = cacheOf(NS).built
    local before = entriesText(NS.WindowHistory.Drawn().entries)
    NS.Window.Refresh()
    assertEqual(cacheOf(NS).built, built, "no group built again")
    assertEqual(entriesText(NS.WindowHistory.Drawn().entries), before)
end)

test("history tab: HistoryChanged naming an entry builds its group alone again, and the repaint shows the change", function()
    local NS, _, m = shownTab()
    local e = NS.History.Store().groups[2].drops[1]
    local built = cacheOf(NS).built
    e.outcome = "received"
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED, e)
    m.advance(0)
    assertEqual(cacheOf(NS).built, built + 1, "the one group")
    assertTrue(entriesText(NS.WindowHistory.Drawn().entries):find("501=received", 1, true) ~= nil)
end)

test("history tab: HistoryChanged with no entry, a new drop, a filter or another log builds what moved", function()
    local NS, _, m = shownTab()
    local hist = NS.History.Store()
    local built = cacheOf(NS).built
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED)
    m.advance(0)
    assertEqual(cacheOf(NS).built, built + 2, "no entry named: both groups")
    built = cacheOf(NS).built
    hist.groups[2].drops[3] = entry({ at = m.time(), itemLink = link(503) })
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED, hist.groups[2].drops[3])   -- never drawn: its group's count moved
    m.advance(0)
    assertEqual(cacheOf(NS).built, built + 1, "the group that grew")
    assertEqual(#NS.WindowHistory.Drawn().rows, 3)
    built = cacheOf(NS).built
    NS.WindowFilterBar.Set("history", "view", { upgrade = true })
    NS.WindowFilterBar.Set("history", "search", "503")
    assertEqual(cacheOf(NS).built, built + 4, "a moved filter: every group, each time")
    -- Search is read apart from the other filters, which the entry's kept reading answers: a drop the
    -- View hides still says View, one only Search hides says Search, in the log's order. The cached
    -- build reads as the pure, uncached one under both.
    local WH = NS.WindowHistory
    local function same(what)
        local tc = NS.Window.TabContext("history")
        local pure = WH.Entries(NS.History.Groups(), WH.Context(tc, m.time(), m.GetTime(), NS.History.SessionStart()),
            { collapsed = {} })
        assertEqual(entriesText(WH.Drawn().entries), entriesText(pure), what)
    end
    same("View and Search")
    assertTrue(entriesText(WH.Drawn().entries):find("upgrade", 1, true) ~= nil, "a View reason kept")
    NS.WindowFilterBar.Set("history", "view", {})
    same("Search alone")
end)

test("history tab: an entry's record is kept and written again in place, so a rebuild allocates none", function()
    local NS, _, m = shownTab()
    local e = NS.History.Store().groups[2].drops[1]
    local first
    for _, x in ipairs(NS.WindowHistory.Drawn().entries) do if x.drop and x.drop.entry == e then first = x.drop end end
    assertTrue(first ~= nil)
    e.ilvl = 640
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED, e)
    m.advance(0)
    local again
    for _, x in ipairs(NS.WindowHistory.Drawn().entries) do if x.drop and x.drop.entry == e then again = x.drop end end
    assertTrue(again == first, "the same record")
    assertEqual(again.facts.ilvl, 640, "written again")
end)

-- Every entry the cache keeps a record for that is not in `groups` (after a full collection: WoW's
-- Lua 5.1 has no ephemerons, so a weak-keyed table whose record names its entry never lets it go).
local function strays(NS, groups)
    collectgarbage("collect"); collectgarbage("collect")
    local live, n = {}, 0
    for _, g in ipairs(groups) do for _, e in ipairs(g.drops or {}) do live[e] = true end end
    for e in pairs(cacheOf(NS).records) do if not live[e] then n = n + 1 end end
    return n
end

test("history tab: the cache lets go of another log's entries and of a pruned group's (PL-R-DropWatcher review)", function()
    local NS, _, m = shownTab()
    local hist = NS.History.Store()
    m.seedGearJournal()
    NS.SetTestMode(true)   -- the sample log, drawn
    m.advance(0)
    NS.Window.SelectTab("history")
    assertTrue(#NS.History.Log().groups > 0, "the samples drawn")
    NS.SetTestMode(false)
    m.advance(0)
    NS.Window.Refresh()
    -- red under: the records keyed weakly by entry, each naming its entry
    assertEqual(strays(NS, hist.groups), 0, "no sample entry kept")
    table.remove(hist.groups, 1)   -- a prune
    NS.addon:SendMessage(NS.MSG.HISTORY_CHANGED)
    m.advance(0)
    assertEqual(strays(NS, hist.groups), 0, "no pruned entry kept")
    assertEqual(#NS.WindowHistory.Drawn().rows, 2, "the log still drawn")
end)

-- Twelve groups of four kept, then the window shown on Drops.
local function warmLog(NS, m)
    local now, groups = m.time(), {}
    for gi = 1, 12 do
        local g = { key = "w" .. gi, label = "Boss " .. gi, kind = "encounter", situation = "dungeon", at = now - (13 - gi) * 600,
            drops = {} }
        for di = 1, 4 do g.drops[di] = entry({ at = g.at + di, itemLink = link(600 + gi * 10 + di) }) end
        groups[gi] = g
    end
    NS.History.Store().groups = groups
end

test("history tab: the window shown on Drops warms the History entries a step at a time, so its first show builds none", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    warmLog(NS, m)
    local t = 0
    m.debugprofilestop = function() t = t + 3; return t end   -- every group read costs 3 ms of clock
    NS.ShowWindow()
    NS.Window.Frame():__fire("OnShow")   -- the client fires it on Show; the mock frame does not
    local W = NS.WindowHistory.Warmer()
    assertTrue(W ~= nil and W:State() == "armed", "red under: no warm; armed, never in the show's own frame")
    assertEqual(NS.WindowHistory.EntriesCacheState().built, 0, "nothing built in the show's frame")
    m.__fireTimers()
    local first = NS.WindowHistory.EntriesCacheState().built
    assertTrue(first >= 1 and first < 12, "one step builds what fits in its 5 ms: " .. first)
    for _ = 1, 20 do m.__fireTimers() end
    assertEqual(W:State(), "done")
    local built = NS.WindowHistory.EntriesCacheState().built
    assertEqual(built, 12, "every group, once")
    NS.Window.SelectTab("history")
    assertEqual(NS.WindowHistory.EntriesCacheState().built, built, "the first show builds none")
    assertEqual(#NS.WindowHistory.Drawn().rows, 4, "the newest group open")
end)

test("history tab: the warm stops at the hide and the stand-down, and pauses in combat", function()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    warmLog(NS, m)
    NS.ShowWindow()
    local f = NS.Window.Frame()
    f:__fire("OnShow")
    local W = NS.WindowHistory.Warmer()
    NS.HideWindow()
    f:__fire("OnHide")
    assertTrue(W:State() ~= "armed", "the hide cancels it")
    NS.ShowWindow()
    f:__fire("OnShow")
    m.inCombat = true
    m.__fireTimers()
    assertEqual(W:State(), "combat")
    assertEqual(NS.WindowHistory.EntriesCacheState().built, 0, "no step in combat")
    m.inCombat = false
    NS.Lifecycle:Hold(NS.HOLD_DISABLED)
    assertTrue(not W:IsRunning(), "the stand-down cancels it")
    NS.Lifecycle:Release(NS.HOLD_DISABLED)
end)

test("history tab: the pure Ago reads seconds, hours, then days", function()
    local WH = T.newAddon().WindowHistory
    assertEqual(WH.Ago(40), "40s ago")
    assertEqual(WH.Ago(7140), "1h 59m ago")
    assertEqual(WH.Ago(86400), "1 day ago")
    assertEqual(WH.Ago(3 * 86400 + 5), "3 days ago")
end)

-- feedback-15 spec §4 (DW-Q4): rows expand a detail card now, so they draw the Drops rows' chevron and indent.
test("history tab: rows draw the Drops rows' chevron and indent; the headers' chevrons are gold", function()
    local NS, drawn = shownTab()
    local G = { r = 1, g = 0.82, b = 0 }
    for _, r in ipairs(drawn.rows) do
        assertTrue(r.chevron ~= nil, "a chevron")
        assertEqual(select(4, r:GetPoint(1)), NS.Constants.WINDOW.ROW_INDENT, "indented under the header")
    end
    assertEqual(select(2, drawn.headers[1].chevron:GetVertexColor()), G.g)
end)

-- issue #13, categories design spec §3.3: the category, the token slot and a collection verdict.
test("history: Snapshot keeps the category, the token slot and a collectible's verdict", function()
    local Hi = H()
    local pet = rec({ facts = { ilvl = 1, equipLoc = "", quality = 3, category = "pet", tokenSlot = nil },
        me = { verdict = "collected", equip = "collect", collect = true, category = "pet", count = 1, limit = 3,
            reasons = { { key = "collectKnown" }, { key = "petPartial", detail = "1/3" } } }, them = false })
    local e = Hi.Snapshot(pet, 1)
    assertEqual(e.category, "pet")
    -- red under: verdictSnap keeping only the verdict and its deltas
    assertTrue(e.me.collect); assertEqual(e.me.category, "pet")
    assertEqual(e.me.count, 1); assertEqual(e.me.limit, 3); assertNil(e.me.reasonKey)
    assertNil(e.me.reasons, "no reasons table kept")
    local recipe = rec({ facts = { category = "recipe" }, me = { verdict = "cantUse", collect = true, category = "recipe",
        reasons = { { key = "notYourProfession" } } } })
    assertEqual(Hi.Snapshot(recipe, 1).me.reasonKey, "notYourProfession")
    local token = Hi.Snapshot(rec({ facts = { ilvl = 620, equipLoc = "INVTYPE_HEAD", category = "tierToken",
        tokenSlot = "INVTYPE_HEAD" } }), 1)
    assertEqual(token.category, "tierToken"); assertEqual(token.tokenSlot, "INVTYPE_HEAD")
    local gear = Hi.Snapshot(rec(), 1)
    assertNil(gear.category, "facts without a category"); assertNil(gear.me.collect)
end)

-- DW-26B (DropWatcher#26): a Darkmoon card's word is kept with its verdict, so History reads as the
-- drop did; an entry kept before the word reads Quest item.
-- red under: collectSnap dropping `word`, or keeping one that is no string
test("history: Snapshot keeps a Darkmoon card's word; a quest item without one reads Quest item", function()
    local NS = T.newAddon()
    local Hi, WC = NS.History, NS.WindowCells
    local facts = { category = "questItem", itemID = 19276, classID = 12, equipLoc = "" }
    local e = Hi.Snapshot(rec({ facts = facts, me = NS.Collectibles.Verdict(facts), them = false }), 1)
    assertEqual(e.category, "questItem"); assertEqual(e.me.verdict, "questItem"); assertEqual(e.me.word, "darkmoonCard")
    assertEqual(WC.Verdict(e.me, "me", "x").text, "Darkmoon card")
    e.me.word = nil
    assertEqual(WC.Verdict(e.me, "me", "x").text, "Quest item")
    local odd = Hi.Snapshot(rec({ facts = facts, me = { verdict = "questItem", collect = true, category = "questItem",
        word = 7 }, them = false }), 1)
    assertNil(odd.me.word)
end)

-- DW-N1 (review 2026-11-05): an Always watch item that fits no kind is kept as `watched`, so
-- Insights never files a drop recorded today as one from before #13 (equipment or a tier token).
test("history: Snapshot records an Always watch item of no kind as Watched item", function()
    local NS = T.newAddon()
    local Hi = NS.History
    local forced = rec({ forced = true, facts = { equipLoc = "INVTYPE_NON_EQUIP_IGNORE", quality = 1 },
        me = { verdict = "unknown", equip = "collect", collect = true, reasons = { { key = "whitelisted" } } } })
    local e = Hi.Snapshot(forced, 1)
    assertEqual(e.category, "watched"); assertEqual(e.category, NS.Constants.CATEGORY_WATCHED)
    assertTrue(e.me.collect); assertNil(e.me.category, "the verdict names no kind")
    local byVerdict = rec({ facts = { quality = 1 }, me = { verdict = "unknown", collect = true } })
    assertEqual(Hi.Snapshot(byVerdict, 1).category, "watched", "a restored drop: its collection verdict")
    local listedGear = rec({ forced = true, facts = { ilvl = 610, equipLoc = "INVTYPE_FINGER", category = "equipment" } })
    assertEqual(Hi.Snapshot(listedGear, 1).category, "equipment", "a kind of its own is kept")
    assertNil(Hi.Snapshot(rec(), 1).category, "unforced facts with none")
end)

test("history: a collection verdict that moves refreshes the entry; one that does not changes nothing", function()
    local Hi = H()
    local r = rec({ facts = { category = "mount" }, me = { verdict = "newCollect", collect = true, category = "mount" } })
    local e = Hi.Snapshot(r, 1)
    r.me = { verdict = "newCollect", collect = true, category = "mount" }
    assertFalse(select(2, Hi.Refresh(e, r)), "the same verdict")
    r.me = { verdict = "collected", collect = true, category = "mount" }
    assertTrue(select(2, Hi.Refresh(e, r)))
    assertEqual(e.me.verdict, "collected")
end)

-- ── the Insights stamps (issue #12, Insights design spec §1.2) ──────────────────────────────

test("history: Stamp sets askedAt and offeredAt once, and Advance, Settle and declined keep them", function()
    local Hi = H()
    local e = entry()
    assertTrue(Hi.Stamp(e, "ask", 100)); assertEqual(e.askedAt, 100)
    assertFalse(Hi.Stamp(e, "ask", 200), "a later send never moves it"); assertEqual(e.askedAt, 100)
    assertFalse(Hi.Stamp(e, "whisper", 200)); assertNil(e.offeredAt)
    assertTrue(Hi.Stamp(e, "announce", 300)); assertEqual(e.offeredAt, 300)
    assertFalse(Hi.Stamp(e, "offer", 400)); assertEqual(e.offeredAt, 300)
    Hi.Advance(e, "asked"); Hi.Advance(e, "expired"); Hi.SetDeclined(e, true)
    Hi.Settle(e, "received", 500)
    assertEqual(e.askedAt, 100); assertEqual(e.offeredAt, 300)
end)

test("history: Settle writes settledAt on both outcomes and freezes `got` on a received entry only", function()
    local Hi = H()
    local got = Hi.Snapshot(rec({ me = { verdict = "cantUse", ilvlDelta = nil,
        offSpec = { specID = 2, mainSpecID = 1, verdict = "upgrade", ilvlDelta = 7 } } }), 1)
    got.outcome, got.before = "declined", "asked"
    Hi.Settle(got, "received", 50)
    assertEqual(got.outcome, "received"); assertNil(got.before); assertEqual(got.settledAt, 50)
    assertEqual(got.askedAt, got.at, "the ask held only in `before` is stamped at the drop's time")
    assertEqual(got.got.verdict, "cantUse"); assertEqual(got.got.at, 50)
    assertEqual(got.got.offSpec.ilvlDelta, 7)
    assertFalse(got.got.offSpec == got.me.offSpec, "a copy, not the live snapshot's table")
    Hi.Settle(got, "received", 90)
    assertEqual(got.got.at, 50, "nothing writes it again")
    local bare = entry({ me = nil })
    Hi.Settle(bare, "received", 60)
    assertEqual(bare.got.at, 60); assertNil(bare.got.verdict, "`got` and `settledAt` arrive together")
    local mine = entry({ isMine = true, me = { verdict = "upgrade" } })
    Hi.Settle(mine, "tradedAway", 70)
    assertEqual(mine.settledAt, 70); assertNil(mine.got, "your own drop traded away has no `got`")
end)

test("history: an ask or offer held from before the stamps survives Settle, stamped once", function()
    local Hi = H()
    local asked = entry({ outcome = "asked", at = 7 })
    Hi.Settle(asked, "received", 50)
    assertEqual(asked.askedAt, 7, "back-filled at the drop's time"); assertTrue(Hi.WasAsked(asked))
    local declined = entry({ outcome = "declined", before = "asked" })
    Hi.Settle(declined, "received", 50); assertTrue(Hi.WasAsked(declined))
    local expired = entry({ outcome = "expired", beforeExpired = "asked", at = false })
    Hi.Settle(expired, "received", 50)
    assertEqual(expired.askedAt, 50, "no drop time: the settling time"); assertTrue(Hi.WasAsked(expired))
    local stamped = entry({ outcome = "asked", askedAt = 3 })
    Hi.Settle(stamped, "received", 50); assertEqual(stamped.askedAt, 3, "a stamp never moves")
    local never = entry({ outcome = "seen" })
    Hi.Settle(never, "received", 50)
    assertNil(never.askedAt); assertFalse(Hi.WasAsked(never), "a received item never asked for")
    local offered = entry({ isMine = true, outcome = "offered", at = 4 })
    Hi.Settle(offered, "tradedAway", 50)
    assertEqual(offered.offeredAt, 4); assertTrue(Hi.WasOffered(offered)); assertNil(offered.askedAt)
    local kept = entry({ isMine = true })
    Hi.Settle(kept, "tradedAway", 50); assertNil(kept.offeredAt); assertFalse(Hi.WasOffered(kept))
end)

test("history: WasAsked and WasOffered read the stamps, the held outcomes and the legacy trades", function()
    local Hi = H()
    assertFalse(Hi.WasAsked(entry())); assertFalse(Hi.WasAsked(nil))
    assertTrue(Hi.WasAsked(entry({ askedAt = 5, outcome = "expired" })))
    assertTrue(Hi.WasAsked(entry({ outcome = "asked" })))
    assertTrue(Hi.WasAsked(entry({ outcome = "declined", before = "asked" })))
    assertTrue(Hi.WasAsked(entry({ outcome = "expired", beforeExpired = "asked" })))
    assertTrue(Hi.WasAsked(entry({ outcome = "received" })), "legacy: received with no settledAt")
    assertFalse(Hi.WasAsked(entry({ outcome = "received", settledAt = 9 })), "received with no ask")
    assertFalse(Hi.WasAsked(entry({ outcome = "received", isMine = true })))
    assertFalse(Hi.WasOffered(entry({ isMine = true })))
    assertTrue(Hi.WasOffered(entry({ isMine = true, offeredAt = 3 })))
    assertTrue(Hi.WasOffered(entry({ isMine = true, outcome = "expired", beforeExpired = "offered" })))
    assertTrue(Hi.WasOffered(entry({ isMine = true, outcome = "tradedAway" })), "legacy: traded away")
    assertFalse(Hi.WasOffered(entry({ isMine = true, outcome = "tradedAway", settledAt = 9 })))
    assertFalse(Hi.WasOffered(entry({ outcome = "tradedAway" })), "never someone else's drop")
end)

test("history edge: a sent ask stamps askedAt, and a stamp with no advance still sends HistoryChanged", function()
    local NS, m, seen = enabled({ rec(), rec({ id = 2, isMine = true }) })
    added(NS, 1); added(NS, 2)
    local M = NS.MSG.ASK_STATE_CHANGED
    local e = NS.History.EntryOf(1)
    NS.History.Advance(e, "expired")
    local before = seen.changed
    NS.addon:SendMessage(M, 1, "sent", "ask", "Brakk-Testrealm")
    assertEqual(e.outcome, "expired", "an ask after the expiry does not move the outcome")
    assertEqual(e.askedAt, m.time())
    assertEqual(seen.changed, before + 1, "the stamp alone is a change")
    NS.addon:SendMessage(M, 1, "sent", "ask", "Brakk-Testrealm")
    assertEqual(seen.changed, before + 1, "nothing moved the second time")
    NS.addon:SendMessage(M, 2, "sent", "offer", "Brakk-Testrealm")
    assertEqual(NS.History.EntryOf(2).offeredAt, m.time())
    assertEqual(NS.History.OutcomeOf(2), "offered")
    -- the Ask button reads the same rule: a stamped entry is `sent` once the book forgets it
    assertEqual(NS.History.AskState(rec(), "ready"), "sent")
    assertEqual(NS.History.AskState(rec({ id = 3 }), "ready"), "ready")
end)

test("history trade: a completed trade stamps settledAt, and `got` keeps the pre-equip gain", function()
    local NS, m, _, byId = enabled({ rec(), rec({ id = 2, isMine = true, itemID = 501, link = link(501) }) })
    added(NS, 1); added(NS, 2)
    trade(m, { link(500) }, { link(501) })
    local e, mine = NS.History.EntryOf(1), NS.History.EntryOf(2)
    assertEqual(e.outcome, "received"); assertEqual(e.settledAt, m.time())
    assertEqual(e.got.verdict, "upgrade"); assertEqual(e.got.ilvlDelta, 10)
    assertEqual(mine.outcome, "tradedAway"); assertEqual(mine.settledAt, m.time()); assertNil(mine.got)
    -- red under: equipping the item re-judges `me` against itself (sidegrade 0); `got` stands
    byId[1] = rec({ me = { verdict = "sidegrade", ilvlDelta = 0 } })
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "gear")
    assertEqual(e.me.verdict, "sidegrade")
    assertEqual(e.got.verdict, "upgrade"); assertEqual(e.got.ilvlDelta, 10)
    assertFalse(NS.History.WasAsked(e), "received with no ask sent")
end)

-- ── rolls kept (Forever port design §5.4, DW-FP16) ──────────────────────────────────────────

-- A won roll table as NS.Compat.LootHistoryRolls answers it: Brakk won with Need 87, Doom Dock
-- (a Forever two-word name) rolled Greed 50, Ann passed.
local function wonRoll()
    return { link = link(500), key = 7, startTime = 100, duration = 60, allPassed = false, isTied = false,
        winner = { name = "Brakk", guid = "Player-1-0000000A", classFile = "WARRIOR", roll = 87 },
        rolls = {
            { name = "Ann", guid = "Player-1-0000000C", classFile = "PRIEST", state = 5 },
            { name = "Doom Dock", guid = "Player-1-0000000B", classFile = "MAGE", state = 3, roll = 50 },
            { name = "Brakk", guid = "Player-1-0000000A", classFile = "WARRIOR", state = 0, roll = 87, isWinner = true },
        } }
end

local function hasGuid(t)
    for k, v in pairs(t) do
        if k == "guid" or (type(v) == "string" and v:find("^Player%-")) then return true end
        if type(v) == "table" and hasGuid(v) then return true end
    end
    return false
end

test("history: a rolled drop keeps rolls { at, allPassed, n, w, r } with no GUIDs", function()
    local NS = T.newAddon()
    local Hi = NS.History
    local e = Hi.Snapshot(rec({ roll = wonRoll() }), 1234, true)
    local r = e.rolls
    assertEqual(type(r), "table", "the roll table is kept")
    assertEqual(r.at, 1234); assertEqual(r.allPassed, false); assertEqual(r.n, 3); assertEqual(r.w, 1)
    assertEqual(#r.r, 3)
    assertEqual(r.r[1].name, "Brakk"); assertEqual(r.r[1].class, "WARRIOR"); assertEqual(r.r[1].s, 0)
    assertEqual(r.r[1].n, 87)
    assertEqual(r.r[2].name, "Doom Dock", "a two-word name kept whole"); assertEqual(r.r[2].s, 3)
    assertEqual(r.r[2].n, 50)
    assertEqual(r.r[3].name, "Ann"); assertEqual(r.r[3].s, 5); assertNil(r.r[3].n, "a pass has no number")
    assertFalse(hasGuid(r), "no GUIDs kept")
    assertNil(Hi.Snapshot(rec(), 1, true).rolls, "a drop with no roll keeps none")
    -- The kept table reads back as a plain roll table the roll cells draw.
    local back = Hi.RollTable(r)
    assertEqual(back.winner.name, "Brakk"); assertEqual(back.winner.roll, 87)
    assertTrue(back.rolls[1].isWinner); assertEqual(back.count, 3)
    local plain = NS.RollCells.Summary(back).text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    assertEqual(plain, "Won by Brakk (Need 87)")
    assertNil(Hi.RollTable(nil)); assertNil(Hi.RollTable({ r = "broken" }))
end)

test("history: 50 rollers keep 40 rows and n = 50", function()
    local Hi = H()
    local roll = { allPassed = false, rolls = {} }
    for i = 1, 50 do
        roll.rolls[i] = { name = "P" .. i, guid = "Player-1-" .. i, classFile = "MAGE", state = 3, roll = i + 10 }
    end
    roll.rolls[1].isWinner = true   -- the lowest number won (win protection above it)
    roll.winner = { name = "P1", guid = "Player-1-1", classFile = "MAGE", roll = 11 }
    local e = Hi.Snapshot(rec({ roll = roll }), 1, true)
    assertEqual(#e.rolls.r, Hi.ROLL_ROWS); assertEqual(Hi.ROLL_ROWS, 40)
    assertEqual(e.rolls.n, 50, "every roller counted")
    assertEqual(e.rolls.r[e.rolls.w].name, "P1", "the winner is among the rows kept")
    -- A restored table (40 rows, its count) keeps the same snapshot: nothing moves.
    local again = { roll = Hi.RollTable(e.rolls) }
    local _, moved = Hi.Refresh(e, rec(again), 99, true)
    assertFalse(moved, "the restored table is the kept one")
    assertEqual(e.rolls.n, 50); assertEqual(e.rolls.at, 1, "its time stands")
end)

test("history: the roll arriving after the entry fires HistoryChanged", function()
    local NS, m, seen, byId = enabled({ rec() })
    added(NS, 1)
    assertEqual(seen.changed, 1)
    assertNil(NS.History.EntryOf(1).rolls)
    -- red under: takeSnaps not comparing the roll (a merge that attaches it changes nothing kept)
    byId[1] = rec({ roll = wonRoll() })
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "source")
    assertEqual(seen.changed, 2, "the roll landing is a change")
    local kept = NS.History.EntryOf(1).rolls
    assertEqual(kept.n, 3); assertEqual(kept.at, m.time())
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 1, "inspect")
    assertEqual(seen.changed, 2, "the same table again changes nothing")
end)

test("history: rolls.keep off keeps no rolls", function()
    local NS, _, seen, byId = enabled({ rec({ roll = wonRoll() }), rec({ id = 2 }) })
    assertTrue(NS.SchemaRuntime.Set("rolls.keep", false))
    added(NS, 1); added(NS, 2)
    assertNil(NS.History.EntryOf(1).rolls, "recorded with no roll table")
    local before = seen.changed
    byId[2] = rec({ id = 2, roll = wonRoll() })
    NS.addon:SendMessage(NS.MSG.DROP_UPDATED, 2, "source")
    assertNil(NS.History.EntryOf(2).rolls, "nor taken when it lands later")
    assertEqual(seen.changed, before)
    assertNil(NS.History.Snapshot(rec({ roll = wonRoll() }), 1, false).rolls, "the pure half too")
end)
