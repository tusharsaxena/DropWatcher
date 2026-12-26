local _, NS = ...
-- modules/WindowHistory.lua — the History tab (design spec §10, §11.1): the drops kept across
-- sessions (modules/History.lua), under a collapsible header per encounter or run, in the Drops
-- table's row style, read-only (Purge history… lives in Settings, feedback-15 spec §3).
--
-- THE COLUMNS. Item (a real item button and the name), Ilvl, Slot, Looter (in class color; ` [YOU]`
-- in gold after your own name, feedback-7 spec §2), Me,
-- Them, Trade (each as it was last judged while the drop was in the feed) and Outcome (seen, asked,
-- offered, received, traded away, expired or declined). A narrow row sheds Slot, Looter, Them, Ilvl,
-- Trade and Me, in that order (NS.WindowGroup.Fit); Item and Outcome stay. The cells are
-- modules/WindowCells.lua's composers over each entry turned into a drop-shaped record (AsDrop);
-- this file adds the Outcome cell and a header that reads days for an old group. Nothing is blank.
-- Me and Them read as the Drops table's (NS.SideCells, feedback-6 spec §1: the glyph and the
-- unsigned difference, `▲6`, or a word), but a kept entry holds no worn items, so they are the
-- verdict alone, never the gear the Drops table shows before it.
-- Them's column tooltip draws the verdict marks as NS.TipMarks' inline textures (feedback-6 spec §3).
-- A row's height, item button and text size are the Drops rows' (modules/WindowRows.lua, the
-- Window page's Layout rows; feedback-2 spec §8, FB2-9).
--
-- READ-ONLY. No row asks or offers. A right-click on a row opens its menu, one row: Mark as
-- declined, or Clear declined. It is LibKa0s-Widgets' shared menu at the pointer, in this addon's
-- skin (NS.ContextMenu, core/WidgetsSetup.lua; V89A-DWH), the one Filters ▾ opens. Without the
-- library it is the client's menu (core/Compat.lua's ContextMenu), and a client without that menu
-- toggles it at once.
--
-- THE DETAIL CARD (feedback-15 spec §4, DW-Q4). A row draws the Drops rows' chevron and is indented
-- as they are (K.ROW_INDENT, the columns after WindowGroup.LEAD); a click on it (a cell, or a plain
-- click on its item button) expands NS.HistoryCard's card under it, the rows below moving down by
-- its height, the chevron up while it is open. One row at a time: the view's own `expanded`, the
-- entry itself (a kept entry's list place moves as the log grows), session-only. A row filtered out
-- or collapsed under its header takes its card with it. The compact cards expand the same way
-- (modules/CompactHistory.lua); both layouts read the one `expanded`.
--
-- THE FILTER. The tab honors View, Character, Content, the search box and Sort
-- (modules/WindowFilterBar.lua). History is account-wide, so Character (All by default since
-- feedback-13 spec §0) filters it by who saw each drop; an entry kept before that was recorded shows
-- only under All.
-- An entry's `at` is time(), so This instance and This session are the window's GetTime() marks
-- turned into time() (ctx: instanceSince, sessionSince = NS.History.SessionStart()). The tab opens
-- on View: All, Content: All and Character: All (WindowFilterBar.TAB_FIXED, feedback-13 spec §0):
-- it is a record of earlier sessions and every character, not a feed to act on.
--
-- THE COMPACT LAYOUT draws the same entries as cards: modules/CompactHistory.lua (DW-C3).
--
-- ON THE FOOTER (RX-24, NS.WindowFooter and NS.FooterRow): the kept-history line starts the window
-- footer's own left line, the status after it, and Expand all / Collapse all (WH.FoldAll) is its one
-- mark, the same in both layouts; the tab's Sort is on the filter bar. Purge history… (Clear history
-- until 2026-12-09) left the strip for Settings, now Drops › Retention (feedback-15 spec §3, DW-Q3; its confirmation is
-- NS.History.AskClear).
--
-- THE UI LISTENS. HistoryChanged repaints the shown window on the next frame, the Drops rows
-- included (their Ask button reads `Traded` once a trade settles the drop). Collapsed groups are
-- session-only (NS.State.windowHistory).

NS.WindowHistory = NS.WindowHistory or {}
local WH    = NS.WindowHistory
local K     = NS.Constants.WINDOW
local L     = NS.L
local State = NS.State
local WC    = NS.WindowCells
local SC    = NS.SideCells
local TM    = NS.TipMarks

local max, floor = math.max, math.floor

WH.COLUMNS = {
    { key = "item", label = L["Item"], flex = true,
      tip = { TM.Row(L["Shows"], L["the drop"]),
          TM.Hint(L["Hover its icon for the game's tooltip; shift-click links it, ctrl-click tries it on."]) } },
    { key = "ilvl", label = L["Ilvl"], width = 40, shed = 4, tip = { TM.Row(L["Shows"], L["the drop's item level"]) } },
    { key = "slot", label = L["Slot"], width = 72, shed = 1, tip = { TM.Row(L["Shows"], L["where the drop is worn"]) } },
    { key = "armorType", label = L["Type"], width = 64, shed = 0,
      tip = { TM.Row(L["Shows"], L["what kind of item it is"]),
          TM.Row(L["Values"], L["Cloth, Leather, Mail, Plate, Jewelry, Trinkets, Cloak, Weapons"]) } },
    { key = "looter", label = L["Looter"], width = 104, shed = 2, tip = { TM.Row(L["Shows"], L["who looted it, in their class color"]) } },
    { key = "me", label = L["Me"], width = 70, shed = 6,
      tip = { TM.Row(L["Shows"], L["the drop judged for you"]), TM.Row(L["As of"], L["its last judgment in the feed"]) } },
    { key = "them", label = L["Them"], width = 70, shed = 3,
      tip = { TM.Row(L["Shows"], L["the drop judged for its looter"]), TM.Row(L["As of"], L["its last judgment in the feed"]),
          TM.Row(L["Colors"], L["%s upgrade, %s sidegrade, %s downgrade"]:format(TM.Mark("upgrade"), TM.Mark("sidegrade"),
              TM.Mark("downgrade"))) } },
    { key = "trade", label = L["Trade"], width = 112, shed = 5,
      tip = { TM.Row(L["Shows"], L["the last trade estimate"]), TM.Row(L["Values"], L["Yes, No or ?, then why in a few words"]) } },
    { key = "outcome", label = L["Outcome"], width = 92,
      tip = { TM.Row(L["Shows"], L["what became of it"]),
          TM.Row(L["Values"], L["seen, asked, offered, received, traded away, expired, declined"]),
          TM.Hint(L["Right-click a row to mark it declined."]) } },
}
local GLYPH_COLS = { me = true, them = true }

-- Each outcome's word, tone and line. The tones follow the action buttons' (feedback-12 spec §0,
-- WindowCells.ActionTone): yellow while it waited on someone else (Asked, Offered), green once done
-- (Received, Traded away), gray where nothing came of it (Seen, Declined, as No action), and red where
-- it fell through (Expired, as Retry).
local OUTCOME = {
    seen       = { L["Seen"], "bad", L["shown in the feed, nothing more"] },
    asked      = { L["Asked"], "yellow", L["you asked its looter for it"] },
    offered    = { L["Offered"], "yellow", L["you offered or announced your drop"] },
    received   = { L["Received"], "good", L["a completed trade gave it to you"] },
    tradedAway = { L["Traded away"], "good", L["a completed trade passed it on"] },
    expired    = { L["Expired"], "red", L["its trade window passed"] },
    declined   = { L["Declined"], "bad", L["you marked it declined"] },
}

local NO_HISTORY = L["Drops from earlier encounters appear here."]
local NO_MATCH = L["No kept drop matches the filters. View: All, Character: All and Content: All show everything."]

-- ── the view state (session-only) ───────────────────────────────────────────────────────────

local function view()
    local v = State.windowHistory
    if not v then
        v = { collapsed = {} }
        State.windowHistory = v
    end
    return v
end

local function repaint()
    if NS.Window.IsShown() then NS.Window.Refresh() end
end

--- Expand one kept entry's detail card, or collapse it when it is the one open (feedback-15 spec
--- §4): one at a time.
--- @param e table|nil the entry
function WH.ToggleExpand(e)
    if type(e) ~= "table" then return end
    local v = view()
    if v.expanded == e then v.expanded = nil else v.expanded = e end
    repaint()
end

--- The entry whose detail card is open, or nil.
--- @return table|nil
function WH.Expanded() return view().expanded end

--- The card's context for a drawn entry (HistoryCard.Model's): the clock, your class, the kept
--- group's situation in words and the live drop it is, if any.
--- @param drop table WH.AsDrop's
--- @return table
function WH.CardContext(drop)
    local snap = NS.Gear.Snapshot()
    local g = type(drop.group) == "table" and drop.group or {}
    return { nowEpoch = time(), dateFn = date, classFile = type(snap) == "table" and snap.classFile or nil,
        situationLabel = NS.WindowFooter.SITUATION_LABEL[g.situation], liveId = NS.History.DropOf(drop.entry),
        showRolls = NS.Setting("rolls.show") ~= false }
end

--- Collapse, or open, every header the tab shows (Expand all / Collapse all, feedback-15 spec §2).
--- @param entries table|nil the drawn entries (WH.Entries')
--- @param collapse boolean
function WH.FoldAll(entries, collapse)
    NS.Timed(collapse and "history collapse all" or "history expand all", "transition", function()
        NS.FooterRow.FoldAll(entries, view().collapsed, collapse)
        repaint()
    end)
end

--- Collapse or expand one kept group.
--- @param key string
--- @param collapsedNow boolean
function WH.ToggleGroup(key, collapsedNow)
    view().collapsed[key] = not collapsedNow
    repaint()
end

-- ── the pure halves ─────────────────────────────────────────────────────────────────────────

-- Each kept roll table read back once (History.RollTable), keyed by the entry's own `rolls`: History
-- replaces that table whole when the roll moves (takeRolls) and never edits it in place, so a moved
-- roll is a new key and a repaint reuses the read-back instead of building it again for every row.
-- Weak keys: a trimmed or cleared entry's goes with it. `false` marks a table with nothing to read.
local rollReads = setmetatable({}, { __mode = "k" })

local function rollOf(rolls)
    if type(rolls) ~= "table" then return nil end
    local t = rollReads[rolls]
    if t == nil then
        t = NS.History.RollTable(rolls) or false
        rollReads[rolls] = t
    end
    return t or nil
end

--- An entry as the drop record the cell composers read: { id, link, at, isMine, looter, facts,
--- me, them, trade, roll, outcome, entry, group }; `roll` is the kept roll table read back
--- (History.RollTable, the card's Rolls box: Forever port design §5.4), once per kept table and
--- shared by every repaint: read it, never write it.
--- @param e table a history entry
--- @param id number its place in the list (Sort's tiebreak)
--- @param group table|nil the kept group it is in (the detail card's When and where)
--- @return table
function WH.AsDrop(e, id, group)
    return WH.AsDropInto({ looter = {}, facts = {} }, e, id, group)
end

--- WH.AsDrop written into `d`, a record it made before (its `looter` and `facts` tables kept), so a
--- rebuild of the History tab's entries allocates no record (PL-R-DropWatcher CACHE). Answers `d`.
--- @param d table
--- @param e table
--- @param id number
--- @param group table|nil
--- @return table
function WH.AsDropInto(d, e, id, group)
    d.id, d.link, d.at, d.isMine, d.outcome, d.entry, d.group = id, e.itemLink, e.at, e.isMine == true, e.outcome, e, group
    d.looter.name, d.looter.classFile = e.looter, e.class
    d.seenBy, d.seenByClass = e.seenBy, e.seenByClass
    -- The kept kind (issue #13): an entry with none reads as equipment; a token's Slot cell is its own.
    local f = d.facts
    f.ilvl, f.equipLoc, f.quality, f.category = e.ilvl, e.equipLoc, e.quality, e.category
    f.tokenSlot, f.tokenUsers, f.isTierToken = e.tokenSlot, e.tokenUsers, e.category == "tierToken" or nil
    d.me, d.them, d.trade, d.roll = e.me, e.them, e.trade, rollOf(e.rolls)
    return d
end

--- The Outcome cell, with its explanation and the row menu's hint.
--- @param drop table WH.AsDrop's
--- @return table cell
function WH.Outcome(drop)
    local o = OUTCOME[drop.outcome] or OUTCOME.seen
    local hint = drop.outcome == "declined" and L["Right-click to clear declined."]
        or L["Right-click to mark it declined."]
    return { text = o[1], tone = o[2], tip = { L["Outcome: %s"]:format(o[1]), TM.Row(L["Means"], o[3]), TM.Hint(hint) } }
end

--- The Them verdict alone (WH.ThemCell is the merged cell the table and the card draw): as the
--- Drops table says it, except that a looter whose gear was never read says so plainly (the inspect
--- is long over), and a collectible's is a dash: it was judged for you alone (issue #13).
--- @param drop table
--- @return table cell
function WH.ThemVerdict(drop)
    if NS.Collectibles.IsFeedOnly(drop) then return NS.CollectCells.Them() end   -- judged for you alone
    if drop.isMine or type(drop.them) == "table" then return WC.Them(drop) end
    local who = WC.ShortName(drop.looter.name)
    return { text = "?", tone = "muted", verdict = "unknown",
        tip = { L["For %s: Unknown"]:format(who), TM.Row(L["Their gear"], L["not read while it was in the feed"]) } }
end

--- How long ago, in words: `40s`, `1h 59m`, then `1 day`, `3 days`.
--- @param seconds number
--- @return string
function WH.Ago(seconds)
    local s = max(0, tonumber(seconds) or 0)
    if s < 86400 then return L["%s ago"]:format(WC.Duration(s)) end
    local days = floor(s / 86400)
    return days == 1 and L["1 day ago"] or L["%d days ago"]:format(days)
end

--- A kept group's header: `Instance · Boss · Difficulty · 2 days ago · 4 drops · Recorder` (the
--- place and the character that saw it, class-colored, feedback-3 spec §4; a group kept before them
--- reads `Label · Situation`; `... · 4 drops · 3 shown` while the filter hides some, feedback-2 spec
--- §0), and its tooltip its facts as rows (NS.WindowCells.HeaderFacts) and each hidden drop.
--- @param group table { label, kind, situation, at, instance, difficulty, seenBy, seenByClass, roster }
--- @param shown number
--- @param now number time()
--- @param situationLabel string|nil
--- @param collapsed boolean
--- @param hidden table|nil { { drop, why }, ... }
--- @param filter table|nil the tab's filter state
--- @return table { text, tip }
function WH.Header(group, shown, now, situationLabel, collapsed, hidden, filter)
    local parts, who = WC.Place(group, situationLabel)
    local when = (type(group.at) == "number" and type(now) == "number") and WH.Ago(now - group.at) or nil
    parts[#parts + 1] = when
    parts[#parts + 1] = WC.DropCount(shown, hidden)
    parts[#parts + 1] = who
    local text = table.concat(parts, " · ")
    if collapsed then text = text .. " " .. L["(collapsed)"] end
    local rows = WC.HeaderFacts(group, situationLabel, when, shown, hidden)
    return { text = text, tip = WC.HeaderTip(tostring(group.label or "?"), rows,
        L["the history, kept across sessions"], hidden, filter, collapsed) }
end

-- The group's kept sort, while its entries have not moved (`fresh`) and the sort and count match.
local function keptSort(keep, group, fresh, sortKey, n)
    local srt = keep and keep.sorted[group]
    if srt and not (fresh and srt.sort == sortKey and srt.n == n) then return nil end
    return srt
end

-- Whether the cache's base reads for `group` are still good (fresh entries, the same base filters);
-- the group's base signature is then stamped for the next read.
local function baseState(keep, group, fresh)
    if not keep then return false end
    local bf = keep.baseFor[group]
    local ok = fresh and bf ~= nil and bf.sig == keep.sigBase
    keep.baseFor[group] = { sig = keep.sigBase }
    return ok and true or false
end

-- An entry's record: the kept one (only its id moved when `fresh`), rewritten, or made anew.
local function recordFor(records, e, id, group, fresh)
    local d = records and records[e]
    if d and fresh then
        d.id = id   -- the entry is as it was read: only the filter moved
    elseif d then
        d = WH.AsDropInto(d, e, id, group)
    else
        d = WH.AsDrop(e, id, group)
    end
    if records then records[e] = d end
    return d
end

-- The cache reads every filter but Search once while they and the entry stay as they were
-- (`baseWhy`), then the Search text alone: FB.HiddenBy's own order, view, char, content, search.
local function cachedWhy(d, ctx, keep, baseOk)
    local b
    if baseOk then b = keep.baseWhy[d] end
    if b == nil then
        b = ctx.hiddenByBase(d) or false
        keep.baseWhy[d] = b
    end
    local why = b or nil
    if why == nil and not NS.WindowFilterBar.MatchesSearch(d, ctx.search) then why = "search" end
    return why
end

-- One filter read a drop: what hides it, nil when nothing does (FB.Matches is that nil).
local function hiddenWhy(d, ctx, keep, baseOk)
    if keep and ctx.hiddenByBase then return cachedWhy(d, ctx, keep, baseOk) end
    if ctx.hiddenBy then return ctx.hiddenBy(d) end
    if not ctx.matches(d) then return "filter" end
    return nil
end

-- A hidden drop's line, the kept one written again when the cache holds it.
local function hiddenLine(hides, d, why)
    local h = hides and hides[d]
    if h then h.why = why else h = { drop = d, why = why } end
    if hides then hides[d] = h end
    return h
end

-- The shown drops in Sort's order: the kept sort filtered, or the group's records sorted and kept.
local function keptShown(keep, group, srt, all, sortKey, n, passes, compare)
    if not srt then
        table.sort(all, compare)
        srt = { sort = sortKey, n = n, list = all }
        keep.sorted[group] = srt
    end
    local shown = {}
    for _, d in ipairs(srt.list) do if passes[d] then shown[#shown + 1] = d end end
    return shown
end

local function sortKeyOf(ctx)
    return type(ctx.filter) == "table" and ctx.filter.sort or false
end

-- `keep` (the entries cache's, nil for a pure call): each entry's record, and each record's hidden
-- line, kept and written again rather than made anew; and the group's records in Sort's order, kept
-- while the group's entries have not moved (`fresh`), so a moved filter only reads which of them
-- pass and sorts nothing (a sorted list filtered stays sorted).
local function visibleDrops(group, ctx, base, keep, fresh)
    local shown, hidden = {}, {}
    local records, hides = keep and keep.records, keep and keep.hides
    local list = group.drops or {}
    local sortKey = sortKeyOf(ctx)
    local srt = keptSort(keep, group, fresh, sortKey, #list)
    local passes = keep and keep.passes
    local all = keep and not srt and {} or nil
    local baseOk = baseState(keep, group, fresh)
    for i, e in ipairs(list) do
        local d = recordFor(records, e, base + i, group, fresh)
        if all then all[#all + 1] = d end
        local why = hiddenWhy(d, ctx, keep, baseOk)
        if passes then passes[d] = why == nil end
        if why ~= nil then
            hidden[#hidden + 1] = hiddenLine(hides, d, why)
        elseif not keep then
            shown[#shown + 1] = d
        end
    end
    if not keep then
        table.sort(shown, ctx.compare)
        return shown, hidden
    end
    return keptShown(keep, group, srt, all, sortKey, #list, passes, ctx.compare), hidden
end

-- One group's header, then its shown drops unless it is collapsed (`items`, the group's kept drop
-- entries, when the cache holds them).
local function appendGroup(out, g, drops, hidden, filter, c, items)
    out[#out + 1] = { kind = "header", group = g, count = #drops, total = #drops + #hidden,
        hidden = hidden, filter = filter, collapsed = c }
    if c then return end
    if items then
        for _, item in ipairs(items) do out[#out + 1] = item end
        return
    end
    for _, d in ipairs(drops) do out[#out + 1] = { kind = "drop", drop = d } end
end

-- One group's shown and hidden drops (and, cached, its drop entries): from the cache while the
-- group reads as it did (its count and first entry the same, no entry of it changed since), else
-- built and kept. Only the place numbers move with the groups before it.
local function groupLists(g, ctx, base, cache)
    if not cache then return visibleDrops(g, ctx, base) end
    local list = g.drops or {}
    local c = cache.groups[g]
    if c and not c.dirty and c.n == #list and c.first == list[1] then
        if c.base ~= base then
            local shift = base - c.base
            for _, d in ipairs(c.shown) do d.id = d.id + shift end
            for _, h in ipairs(c.hidden) do h.drop.id = h.drop.id + shift end
            c.base = base
        end
        return c.shown, c.hidden, c.items
    end
    -- Its records were read from the entries since they last moved: a moved filter reads them as they are.
    local f = cache.fresh[g]
    local fresh = f ~= nil and f.n == #list and f.first == list[1]
    local shown, hidden = visibleDrops(g, ctx, base, cache, fresh)
    cache.fresh[g] = { n = #list, first = list[1] }
    local items, itemOf = {}, cache.items
    for i, d in ipairs(shown) do
        local item = itemOf[d]
        if not item then
            item = { kind = "drop", drop = d }
            itemOf[d] = item
        end
        items[i] = item
    end
    cache.groups[g] = { n = #list, first = list[1], base = base, shown = shown, hidden = hidden, items = items }
    cache.built = cache.built + 1
    return shown, hidden, items
end

--- The tab's entries, top to bottom: { kind = "header", group, count, total, hidden, filter,
--- collapsed } (as NS.WindowCells.Entries') and
--- { kind = "drop", drop }. Groups newest first (oldest first under Sort: Oldest); a group with no
--- entry passing the filter keeps an open header with count 0 while the View filter hid them; it is
--- left out when Search, Content or the Character filter did (WC.KeepsHeader; entries with no
--- recorder too, feedback-12 spec §1). A group never toggled is open
--- when it is the first shown.
--- @param groups table NS.History.Groups(), oldest first
--- @param ctx table { matches = fn(drop), compare = fn(a, b), filter = { sort } }
--- @param state table|nil { collapsed }
--- @param cache table|nil WH.EntriesCache's (the tab's refresh passes it; a pure call builds all)
--- @return table
function WH.Entries(groups, ctx, state, cache)
    local collapsed = (state or {}).collapsed or {}
    local oldest = type(ctx.filter) == "table" and ctx.filter.sort == "oldest"
    local from, to, step = #groups, 1, -1
    if oldest then from, to, step = 1, #groups, 1 end
    local out, first, base = {}, true, 0
    for i = from, to, step do
        local g = groups[i]
        local drops, hidden, items = groupLists(g, ctx, base, cache)
        base = base + #(g.drops or {})
        if #drops > 0 then
            local c = collapsed[g.key]
            if c == nil then c = not first end
            first = false
            appendGroup(out, g, drops, hidden, ctx.filter, c, items)
        elseif WC.KeepsHeader(0, hidden) then
            appendGroup(out, g, drops, hidden, ctx.filter, false, items)
        end
    end
    return out
end

-- ── the entries cache (PL-R-DropWatcher CACHE, the audit's rank 4) ──────────────────────────
--
-- The tab turned every kept entry into a record, filtered and sorted every group on each repaint,
-- collapsed ones too (their headers count the drops): 26-42 ms a repaint offline at the 5,000-entry
-- ceiling. The refresh now keeps each group's shown and hidden drops, keyed by the log being read
-- and the filter's signature, and builds a group again only when it moved: its drop count or first
-- entry changed (a new drop, a trim), or HistoryChanged named one of its entries (modules/History.lua
-- sends the entry it changed). A HistoryChanged with no entry (a purge, a prune, a completed trade,
-- test mode's samples) drops every group. The records themselves are kept per entry and written
-- again in place, so even a rebuild allocates none. They are held strongly and let go by hand: in
-- WoW's Lua 5.1 a weak-keyed table whose value names its key (a record its entry, a hidden line or
-- an item its record) is never collected. Another log lets every one go; a HistoryChanged naming no
-- entry (a prune, a purge) keeps only those of entries the log still holds (keepLive).

local PER_RECORD = { "passes", "hides", "items", "baseWhy" }   -- keyed by a record
local PER_GROUP = { "sorted", "baseFor", "fresh" }             -- keyed by a group

local entriesCache = { groups = {}, fresh = {}, sorted = {}, passes = {}, records = {}, hides = {},
    items = {}, baseWhy = {}, baseFor = {}, built = 0 }

local function forgetAll(c)
    c.records = {}
    for _, k in ipairs(PER_RECORD) do c[k] = {} end
    for _, k in ipairs(PER_GROUP) do c[k] = {} end
end

-- Keep what the log `groups` still holds, and nothing else.
local function keepLive(c, groups)
    local records, keep = {}, {}
    for _, k in ipairs(PER_RECORD) do keep[k] = {} end
    local perGroup = {}
    for _, k in ipairs(PER_GROUP) do perGroup[k] = {} end
    for _, g in ipairs(type(groups) == "table" and groups or {}) do
        for _, k in ipairs(PER_GROUP) do perGroup[k][g] = c[k][g] end
        for _, e in ipairs(type(g.drops) == "table" and g.drops or {}) do
            local d = c.records[e]
            if d then
                records[e] = d
                for _, k in ipairs(PER_RECORD) do keep[k][d] = c[k][d] end
            end
        end
    end
    c.records = records
    for _, k in ipairs(PER_RECORD) do c[k] = keep[k] end
    for _, k in ipairs(PER_GROUP) do c[k] = perGroup[k] end
end

-- The filter's signature: every value of the tab's state that moves what a drop shows, and the
-- context marks This session and This instance read.
local function signature(filter, ctx, withSearch)
    local parts = {}
    for _, key in ipairs({ "view", "char" }) do
        local set, keys = filter[key], {}
        if type(set) == "table" then
            for k, on in pairs(set) do if on then keys[#keys + 1] = tostring(k) end end
            table.sort(keys)
        end
        parts[#parts + 1] = table.concat(keys, ",")
    end
    parts[#parts + 1] = tostring(filter.content)
    parts[#parts + 1] = withSearch and tostring(filter.search) or ""
    parts[#parts + 1] = tostring(filter.sort)
    parts[#parts + 1] = tostring(ctx.sessionSince)
    parts[#parts + 1] = tostring(ctx.instanceSince)
    parts[#parts + 1] = tostring(ctx.current)
    parts[#parts + 1] = tostring(NS.CharFilter.CurrentKey and NS.CharFilter.CurrentKey())
    return table.concat(parts, "|")
end

--- The tab's entries cache, made current for `groups` (the log read now) and the filter: a new log
--- or a moved filter drops every kept group. For the refresh and the suites.
--- @param groups table NS.History.Groups()
--- @param filter table the tab's filter state
--- @param marks table|nil { sessionSince, instanceSince, current }
--- @return table cache { groups, records, built }
function WH.EntriesCache(groups, filter, marks)
    filter, marks = type(filter) == "table" and filter or {}, marks or {}
    local sig = signature(filter, marks, true)
    if entriesCache.log ~= groups or entriesCache.sig ~= sig then
        if entriesCache.log ~= groups then forgetAll(entriesCache) end   -- another log: none of it is ours
        entriesCache.groups, entriesCache.log, entriesCache.sig = {}, groups, sig
        entriesCache.sigBase = signature(filter, marks, false)
    end
    return entriesCache
end

--- The entries cache as it stands, for the suites (read it, never write it): { groups, records,
--- built (groups built since the load) }.
--- @return table
function WH.EntriesCacheState() return entriesCache end

--- HistoryChanged: the group holding `e` is built again on the next refresh; with no entry (or one
--- never drawn), every group is.
--- @param e table|nil the entry that changed
function WH.InvalidateEntries(e)
    local d = type(e) == "table" and entriesCache.records[e]
    local c = d and entriesCache.groups[d.group]
    if d then entriesCache.fresh[d.group] = nil end
    if c then
        c.dirty = true
    elseif type(e) ~= "table" then
        keepLive(entriesCache, entriesCache.log)
        entriesCache.groups, entriesCache.fresh = {}, {}
    end
end

--- The tab's filter context: the filter bar's state for `history`, with This instance and This
--- session as time() marks.
--- @param tc table Window.TabContext("history")
--- @param nowEpoch number time()
--- @param nowClock number GetTime()
--- @param sessionSince number|nil
--- @return table { filter, matches, hiddenBy, compare }
function WH.Context(tc, nowEpoch, nowClock, sessionSince)
    local FB = NS.WindowFilterBar
    local since = tc.ctx and tc.ctx.instanceSince
    local ctx = { sessionSince = sessionSince, current = tc.ctx and tc.ctx.current,
        instanceSince = type(since) == "number" and nowEpoch - (nowClock - since) or nil }
    -- Every filter but Search, for the entries cache: a moved Search text re-reads the text alone.
    local noSearch = setmetatable({ search = "" }, { __index = tc.filter })
    local honors = tc.honors
    return {
        filter = tc.filter,
        search = (honors == nil or honors.search) and tc.filter.search or "",
        matches = function(d) return FB.Matches(d, tc.filter, ctx, tc.honors) end,
        hiddenBy = function(d) return FB.HiddenBy(d, tc.filter, ctx, tc.honors) end,
        hiddenByBase = function(d) return FB.HiddenBy(d, noSearch, ctx, tc.honors) end,
        compare = FB.Comparator(tc.filter.sort),
    }
end

-- ── painting ────────────────────────────────────────────────────────────────────────────────

-- A table row's plain text takes the Tables font block's color (NS.WindowRows.SetTone, DW-01).
local function setTone(fs, tone) NS.WindowRows.SetTone(fs, tone) end

local function tipOf(frame) return unpack(frame.tipLines or {}) end

--- A row's menu: Mark as declined, or Clear declined. The library's skinned menu at the pointer
--- (V89A-DWH); without the library the client's menu; without either it acts at once.
--- @param e table the history entry
--- @param owner table|nil the row or card the menu is on
function WH.OpenMenu(e, owner)
    if type(e) ~= "table" then return end
    local on = e.outcome ~= "declined"
    local text = on and L["Mark as declined"] or L["Clear declined"]
    local act = function() NS.History.SetEntryDeclined(e, on) end
    if NS.ContextMenu(owner, { { label = text, onClick = act } }, { cursor = true }) then return end
    if not NS.Compat.ContextMenu(owner, { { text = text, fn = act } }) then act() end
end

-- The row's own mouse-up opens the menu (its left click is OnClick); a cell's is its row's click.
local function onMouseUp(self, button)
    local row = self.row or self
    if button == "RightButton" then WH.OpenMenu(row.entry, row) end
end

local function cellMouseUp(self, button)
    if button == "LeftButton" then return WH.ToggleExpand(self.row.entry) end
    onMouseUp(self, button)
end

--- A kept entry's item button: shift-click links and ctrl-click tries on (WindowGroup.OnItemClick);
--- a plain click expands the entry's card (`self.entry`), as a row click does.
--- @param self table the item button
function WH.OnItemClick(self)
    if IsShiftKeyDown() or IsControlKeyDown() then return NS.WindowGroup.OnItemClick(self) end
    WH.ToggleExpand(self.entry)
end

local function textCell(row, key)
    local f = CreateFrame("Frame", nil, row)
    f.key, f.row = key, row
    f:SetScript("OnMouseUp", cellMouseUp)
    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.text:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.text:SetJustifyH("LEFT")
    f.text:SetWordWrap(false)
    NS.Skin.Font(f.text)   -- the skin's face; the color is the cell's tone, set at paint time
    NS.Window.AttachTooltip(f, function() return tipOf(f) end)
    return f
end

local function glyphCell(row, key)
    local f = textCell(row, key)
    f.glyph = f:CreateFontString(nil, "OVERLAY")
    NS.SkinMono(f.glyph, 12)
    f.glyph:SetPoint("LEFT", f, "LEFT", 0, 0)   -- the arrow before the number (feedback-4 spec §0)
    return f
end

local function itemCell(row)
    local f = textCell(row, "item")
    f.button = NS.WindowGroup.ItemButton(f, K.ROW_ICON)
    f.button:SetScript("OnClick", WH.OnItemClick)
    NS.WindowGroup.ItemHover(f, f.button)
    f.showItem = true   -- the real item tooltip on the name too (DW-80)
    f.button:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.text:ClearAllPoints()
    f.text:SetPoint("LEFT", f.button, "RIGHT", 5, 0)
    return f
end

local function newRow(content)
    local row = CreateFrame("Button", nil, content)
    row:SetHeight(NS.WindowRows.ROW_H)
    row.tipRow = true   -- its tooltips rise from its top right (modules/RowTooltip.lua)
    row.stripe = row:CreateTexture(nil, "BACKGROUND")
    row.stripe:SetAllPoints(row)
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints(row)
    NS.WindowGroup.PaintRowWashes(row)   -- the Drops rows' stripe and expanded wash, from the skin
    NS.WindowRows.HoverWash(row)
    row.chevron = NS.WindowGroup.RowChevron(row)   -- the Drops rows' expand indicator (feedback-15 spec §4)
    row.chevron:SetPoint("LEFT", row, "LEFT", K.CHEVRON_X, 0)
    row.cells = {}
    for _, col in ipairs(WH.COLUMNS) do
        local make = (col.key == "item" and itemCell) or (GLYPH_COLS[col.key] and glyphCell) or textCell
        row.cells[col.key] = make(row, col.key)
    end
    NS.WindowRows.MarkedCell(row.cells.looter)   -- ` [YOU]` after your own name (feedback-7 spec §2)
    row:SetScript("OnMouseUp", onMouseUp)
    row:SetScript("OnClick", function(self) WH.ToggleExpand(self.entry) end)
    return row
end

-- A kept group's header: the Drops tab's own button (WindowGroup.NewHeader), toggling this tab's.
local function newHeader(content)
    local h = NS.WindowGroup.NewHeader(content)
    h:SetScript("OnClick", function(self) WH.ToggleGroup(self.groupKey, self.collapsed) end)
    return h
end

local function paintText(f, c)
    f.text:SetText(c.text)
    setTone(f.text, c.tone)
    f.tipLines = c.tip
    if f.glyph then
        f.glyph:SetText(c.glyph or "")
        setTone(f.glyph, c.tone)
        NS.WindowGroup.PlaceGlyph(f, c.glyph)
    end
end

local TEXT_INSET = { item = K.ROW_ICON + 5, me = 16, them = 16 }

local function placeCells(row, layout, height)
    for key, f in pairs(row.cells) do
        local at = layout[key]
        f:SetShown(at ~= nil)
        if at then
            f:ClearAllPoints()
            f:SetPoint("LEFT", row, "LEFT", NS.WindowGroup.CHEVRON_LEAD + at.x, 0)   -- after the chevron
            f:SetSize(at.w, height)
            f.text:SetWidth(max(at.w - (TEXT_INSET[key] or 0), 10))
        end
    end
end

local function tone(fs, r, g, b)
    if r then fs:SetTextColor(r, g, b) end
end

local function qualityColor(q)
    return NS.QualityColor(q)   -- the skin's q.* token, else the client's color (E4)
end

--- The Me cell: the verdict alone, as the Drops table words it (NS.SideCells.Merge with no gear);
--- the tooltip grid's `You` in your class color (the gear snapshot's, NS.Gear), as on Drops.
--- @param drop table
--- @return table cell
function WH.MeCell(drop)
    local snap = NS.Gear.Snapshot()
    return SC.Merge(WC.Me(drop, type(snap) == "table" and snap.classFile or nil))
end

--- The Them cell: WH.ThemVerdict's verdict alone, as the Drops table words it.
--- @param drop table
--- @return table cell
function WH.ThemCell(drop) return SC.Merge(WH.ThemVerdict(drop)) end

local function tradeCell(drop) return WC.TradeDrawn(WC.Trade(drop)) end   -- `No Bonus roll` (feedback-22)

local SIMPLE = { ilvl = WC.Ilvl, slot = WC.Slot, armorType = WC.ArmorType, me = WH.MeCell, trade = tradeCell,
    them = WH.ThemCell, outcome = WH.Outcome }

local function paintRow(row, drop, layout, metrics)
    row.entry = drop.entry
    local open = view().expanded == drop.entry
    row.selected:SetShown(open)
    NS.WindowGroup.PaintChevron(row.chevron, open)
    row:SetHeight(metrics.height)
    placeCells(row, layout, metrics.height)
    NS.WindowRows.ApplyRowFont(row, metrics.fontSize, metrics.font)
    NS.WindowRows.ApplyRowIcon(row, metrics.icon)
    local cells = row.cells
    paintText(cells.item, WC.Item(drop))
    tone(cells.item.text, qualityColor(drop.facts.quality))
    NS.WindowGroup.SetItem(cells.item.button, drop.link)
    cells.item.button.entry = drop.entry
    cells.item.tipLines = nil
    for key, fn in pairs(SIMPLE) do paintText(cells[key], fn(drop)) end
    local lc = WC.Looter(drop)
    paintText(cells.looter, lc)
    tone(cells.looter.text, NS.Compat.ClassColor(lc.classFile))
    NS.WindowRows.PaintMark(cells.looter, lc.you, layout.looter)
end

local function paintHeader(h, e, now)
    local g = e.group
    local hd = WH.Header(g, e.count, now, NS.WindowFooter.SITUATION_LABEL[g.situation], e.collapsed, e.hidden,
        e.filter)
    h.groupKey, h.collapsed = g.key, e.collapsed
    h.text:SetText(hd.text)
    h.tipLines = hd.tip
    h.chevron:SetTexture(NS.Icon(e.collapsed and "chevron-right" or "chevron-down"))
end

-- ── the pane ────────────────────────────────────────────────────────────────────────────────

local function buildHeads(pane)
    local head = CreateFrame("Frame", nil, pane)
    head:SetPoint("TOPLEFT", pane, "TOPLEFT", 0, 0)
    head:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -K.SCROLL_W, 0)
    head:SetHeight(K.COLHEAD_H)
    head.labels = {}
    for _, col in ipairs(WH.COLUMNS) do
        local f = CreateFrame("Frame", nil, head)
        f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        f.text:SetPoint("LEFT", f, "LEFT", 0, 0)
        NS.Skin.Text(f.text, "list.header.text")   -- gold, as Loot History's (feedback-4 spec §4)
        f.text:SetText(col.label)
        NS.Window.AttachTooltip(f, function() return col.label, unpack(col.tip) end)
        head.labels[col.key] = f
    end
    NS.Skin.SortHeaderBar(head)   -- its band, `list.header.bg` (FS-DW-FIX, cause A1)
    pane.colHead = head
end

-- The tab's footer model (RX-24): the kept-history line and the toggle, its one control.
local function buildFoot(pane)
    local fold = NS.FooterRow.FoldControl(function(collapse) WH.FoldAll(pane.entries, collapse) end)
    pane.foot = { info = "", tip = nil, fold = fold, controls = { fold } }
end

local makeBand   -- below: the band's kinds read the draw's helpers

local function build(pane)
    buildHeads(pane)
    buildFoot(pane)
    local scroll = CreateFrame("ScrollFrame", nil, pane, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", pane.colHead, "BOTTOMLEFT", 0, -2)
    scroll:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -K.SCROLL_W, NS.FooterMetric("HEIGHT"))
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    pane.scroll, pane.content = scroll, content
    local bar = rawget(scroll, "ScrollBar")
    if bar then NS.Skin.ScrollBar(bar) end   -- the skin's corridor and knob (D2)
    makeBand(pane)
    NS.WatchBand(scroll, function() WH.RedrawBand(pane) end)
    -- The entry card is built on its first open (drawCard), not with the pane: the tab's first
    -- switch is a transition, held to 16 ms (performance-§13).
    pane.entries = {}
end

local function paintHeads(pane, layout)
    for key, f in pairs(pane.colHead.labels) do
        local at = layout[key]
        f:SetShown(at ~= nil)
        if at then
            f:ClearAllPoints()
            f:SetPoint("LEFT", pane.colHead, "LEFT", NS.WindowGroup.LEAD + at.x, 0)   -- over their cells
            f:SetSize(at.w, K.COLHEAD_H)
        end
    end
end

local function rowWidth(pane)
    local w = pane:GetWidth()
    if not w or w <= 0 then
        local f = NS.Window.Frame()
        w = (f and f:GetWidth() or K.WIDTH) - 2 * K.INSET
    end
    return w - K.SCROLL_W
end

-- `x` indents a row and its card (K.ROW_INDENT, as on Drops); a header takes the full width.
local function place(frame, content, y, width, x)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", content, "TOPLEFT", x or 0, -y)
    frame:SetWidth(width - (x or 0))
end

-- THE BAND (LibKa0s#162, W.VirtualBand through NS.VirtualBand, core/WidgetsSetup.lua): every entry
-- is laid out, and only those crossing the viewport and its overscan take a pooled frame, so Expand
-- all over the whole log builds frames for the viewport alone. The open entry's card is a `measured`
-- kind, built on its first open (the tab's first switch is a transition, held to 16 ms), its height
-- read once painted wherever it sits, so the rows under it land in their place. The band's pools are
-- the pane's `rowPool` and `headPool`; what a bind paints with is the draw's, kept on the pane.
makeBand = function(pane)
    local content = pane.content
    local kinds = {
        header = { height = K.GROUP_H,
            make = function() return newHeader(content) end,
            place = function(f, _, y) place(f, content, y, pane.drawWidth) end,
            bind = function(f, e) paintHeader(f, e, pane.drawNow) end },
        drop = { height = function() return pane.drawMetrics.height end,
            make = function() return newRow(content) end,
            place = function(f, _, y) place(f, content, y, pane.drawWidth, K.ROW_INDENT) end,
            bind = function(f, e, i)
                f.stripe:SetShown(NS.BandEntryIndex(i, pane.cardAt) % 2 == 0)
                paintRow(f, e.drop, pane.layout, pane.drawMetrics)
            end },
        card = { measured = true,
            make = function()
                pane.card = pane.card or NS.HistoryCard.Build(content)
                return pane.card
            end,
            place = function(f, _, y) place(f, content, y, pane.drawWidth, K.ROW_INDENT) end,
            bind = function(f, e)
                pane.cardEntry = e.drop.entry
                return NS.HistoryCard.Paint(f, e.drop, pane.drawWidth - K.ROW_INDENT, WH.CardContext(e.drop))
            end },
    }
    pane.band = NS.VirtualBand(pane.scroll, { content = content, kinds = kinds, watch = false })
    pane.rowPool, pane.headPool = pane.band:Pool("drop"), pane.band:Pool("header")
    pane.bandItems, pane.cardItem = {}, { kind = "card" }
end

local function opensCard(drop)
    local open = view().expanded
    return open ~= nil and drop.entry == open
end

local function drawEntries(pane, entries, layout, width, now)
    pane.layout, pane.drawWidth, pane.drawNow, pane.drawMetrics = layout, width, now, NS.WindowRows.Metrics()
    pane.cardEntry = nil
    local items, at = NS.BandItems(pane.bandItems, entries, opensCard, pane.cardItem)
    pane.cardAt = at
    if not at and pane.card then pane.card:Hide() end
    pane.content:SetWidth(width)
    pane.band:SetItems(items, 0)
end

-- The kept-history line and the toggle, handed to the window's footer (RX-24), in both layouts.
local function paintFoot(pane, groups, entries)
    local st = NS.History.Stats()
    local foot = pane.foot
    foot.info = NS.HistoryRetention.FooterText(#groups, st.drops, st.days)
    NS.FooterRow.PaintFold(foot.fold, entries)
    NS.WindowFooter.PaintTab(pane)
end

local function paintEmpty(pane, entries, groups, compact)
    local none = #entries == 0
    pane.placeholder:SetShown(none)
    if none then pane.placeholder:SetText(#groups == 0 and NO_HISTORY or NO_MATCH) end
    pane.colHead:SetShown(not (none or compact))
end

local function drawTable(pane, entries)
    local width = rowWidth(pane)
    local layout, kept = NS.WindowGroup.Layout(WH.COLUMNS, width - NS.WindowGroup.LEAD)   -- after the indent and chevron
    paintHeads(pane, layout)
    drawEntries(pane, entries, layout, width, time())
    pane.columns, pane.layout, pane.drawWidth = kept, layout, width
end

--- Draw the shown table again over the band its scroll now shows (the band's redraw, run on every
--- scroll and resize; a suite drives it after moving the offset): no layout and no log walk, and
--- nothing while the band drawn still covers the viewport.
--- @param pane table|nil the History pane (the shown one by default)
function WH.RedrawBand(pane)
    if not pane then
        local f = NS.Window.Frame()
        pane = f and f.panes.history
    end
    if not (pane and pane.drawMetrics) or NS.WindowGroup.IsCompact() then return end
    pane.drawNow = time()
    pane.band:Redraw()
end

-- The table, or (compact) the cards over the same entries (modules/CompactHistory.lua, DW-C3).
-- The log, the filter context and the entries cache made current for it, for a refresh or a warm
-- step. The marks are the filter bar's own (This instance's GetTime() mark, not its time() reading,
-- which moves with the clock), so an unchanged filter keeps its signature.
local function prepare(tc)
    local groups = NS.History.Groups()
    local session = NS.History.SessionStart()
    local ctx = WH.Context(tc, time(), GetTime(), session)
    local tcx = tc.ctx or {}
    local cache = WH.EntriesCache(groups, tc.filter,
        { sessionSince = session, instanceSince = tcx.instanceSince, current = tcx.current })
    return groups, ctx, cache
end

local function refresh(pane, tc)
    local groups, ctx, cache = prepare(tc)
    local entries = WH.Entries(groups, ctx, view(), cache)
    local compact = NS.WindowGroup.IsCompact()
    pane.band:Release()
    if pane.card then pane.card:Hide() end
    pane.cardEntry = nil
    pane.scroll:SetShown(not compact)
    if not compact then drawTable(pane, entries) end
    pane.entries = entries
    paintFoot(pane, groups, entries)
    NS.CompactHistory.Refresh(pane, entries, compact)
    paintEmpty(pane, entries, groups, compact)
end

--- The drawn pane, for the suites: { rows, headers, entries, columns, pane, foot, card, cardEntry }
--- or nil (`cardEntry` nil while no card is open on screen).
--- @return table|nil
function WH.Drawn()
    local f = NS.Window.Frame()
    local pane = f and f.panes.history
    if not (pane and pane.rowPool) then return nil end
    if NS.WindowGroup.IsCompact() then return NS.CompactHistory.Drawn(pane) end
    return { rows = pane.rowPool.active, headers = pane.headPool.active, entries = pane.entries,
        columns = pane.columns, pane = pane, foot = pane.foot, card = pane.card, cardEntry = pane.cardEntry }
end

NS.Window.RegisterTab("history", { build = build, refresh = refresh })

-- ── the warm (PL-R-DropWatcher CACHE) ───────────────────────────────────────────────────────
--
-- The tab's first show built every group's lists in its frame: 85-110 ms offline at the 5,000-entry
-- ceiling. When the window shows on another tab, LibKa0s-Stepper-1.0 builds them into the entries
-- cache a step at a time, at most the step budget (5 ms) each, in later frames, paused in combat,
-- under the filter the tab will open with; so a History click finds them built and a change since
-- costs only the groups it moved. Started by the window's show rather than in the idle slot after
-- login: a player who never opens the window pays nothing for it, and the stand-down and the hide
-- cancel it (the idle queue's timer is the library's and outlives both). Without the library nothing
-- is warmed and the first show builds them, as before.

--- One warm step: build the groups the cache lacks, in the tab's order, until `budget` ms have gone.
--- Answers true once every group is in the cache. For the stepper and the suites.
--- @param budget number ms
--- @return boolean done
function WH.WarmStep(budget)
    local tc = NS.Window.TabContext("history")
    local groups, ctx, cache = prepare(tc)
    local clock = debugprofilestop
    local t0 = clock and clock()
    local oldest = type(tc.filter) == "table" and tc.filter.sort == "oldest"
    local from, to, step = #groups, 1, -1
    if oldest then from, to, step = 1, #groups, 1 end
    local base = 0
    for i = from, to, step do
        local g = groups[i]
        local before = cache.built
        groupLists(g, ctx, base, cache)
        base = base + #(g.drops or {})
        if cache.built > before and t0 and clock() - t0 >= budget and i ~= to then return false end
    end
    -- Last, the filter bar's Character rows (a walk of the whole log, kept until it moves), which
    -- the tab's first Sync read otherwise: a step of their own when the groups used this one up.
    if t0 and clock() - t0 >= budget then return false end
    NS.WindowFilterBar.CharOptions("history")
    return true
end

local warmer

local function newWarmer()
    local S = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    if not S then return nil end
    return S:New{ name = "DropWatcher history warm", step = WH.WarmStep, lifecycle = NS.Lifecycle,
        debug = function(tag, msg) NS.Debug(tag, "%s", msg) end }
end

--- Start the warm (the window shown on another tab). A no-op without LibKa0s-Stepper-1.0.
function WH.StartWarm()
    warmer = warmer or newWarmer()
    if warmer then warmer:Start() end
end

--- The warm's stepper, for the suites: nil before the first WH.StartWarm.
--- @return table|nil
function WH.Warmer() return warmer end

NS.Window.AddVisibilityListener(function(shown)
    if shown and NS.Window.ActiveTab() ~= "history" then
        WH.StartWarm()
    elseif not shown and warmer then
        warmer:Cancel()
    end
end)

-- ── the bus ─────────────────────────────────────────────────────────────────────────────────

-- HistoryChanged repaints the shown window once on the next frame, however many arrive, through
-- the window's own coalesced repaint: a DropUpdated that also changed the history costs one pass.
local target = NS.Bus:NewTarget()

local function listen()
    if not target then return end
    target:RegisterMessage(NS.MSG.HISTORY_CHANGED, function(_, e)
        WH.InvalidateEntries(e)
        NS.WindowFilterBar.InvalidateChars()
        NS.Window.ScheduleRepaint()
    end)
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    if warmer then warmer:Cancel() end
    if target and not NS.Bus.tracked then target:UnregisterAllMessages() end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    WH.InvalidateEntries()   -- a change while stood down went unheard
    if not NS.Bus.tracked then listen() end
end
