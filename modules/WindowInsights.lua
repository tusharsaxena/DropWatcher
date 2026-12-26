local _, NS = ...
-- modules/WindowInsights.lua — the Insights tab's body (issue #12, Insights design spec §4.3, §5):
-- its own filter bar, the KPI cards and the chart sections over the kept history (the sections'
-- layout pass is modules/InsightsSections.lua) and the period it covers on the window's footer,
-- drawn through LibKa0s-Charts-1.0 (NS.Charts, core/ChartsSetup.lua).
--
-- A BAR OF ITS OWN. The tab registers with `ownBar`, so the window hides the shared filter bar, its
-- Sort included, while it shows (modules/Window.lua). Its seven dropdowns (Character, Instance,
-- Difficulty, Situation, Date, Quality, Category) are single-select, data-driven and session-only
-- (NS.State.insightsFilters): each lists the values present once the other six apply, with their
-- counts (NS.InsightsFilters.Options), and a pick that empties another dropdown puts that one back
-- to All (Normalize). The bar wraps to the width (NS.InsightsRows.BarPlan). Reset filters, the
-- footer's one mark on this tab (RX-24, NS.FooterRow), puts every one back to All; the period starts
-- the footer's own left line, the status after it (NS.WindowFooter.PaintTab).
--
-- THE PASS. refresh runs on every window repaint while the tab is on screen (a hidden or minimized
-- window does no Insights work; the frame's OnShow draws it), so it compares a cache key first: the
-- log's identity and its groups' (test mode swaps the groups of one persistent table, and turning
-- it off sends no message), this tab's HistoryChanged revision, the test-mode and simulation flags, the
-- filters, the retention, the day, the width and the layout. A HistoryChanged while the tab is on
-- screen settles first (DW-4): it (re)arms one C_Timer of C.INSIGHTS_SETTLE, and while it is armed a
-- pass whose key moved only by the revision keeps the last pass; the timer's end repaints. A filter
-- pick, Reset or any other key change computes at once; a hide and the stand-down drop the timer. The data changed: the
-- kept rows (built only when the log moved, below), Normalize, Filter, Period and the one stats
-- pass (NS.InsightsStats.Compute, each row's reads kept on it), then the layout. Only the width
-- or the layout changed: the layout alone. Nothing changed: nothing. H.Log() already answers test
-- mode's sample log and a running simulation's, so both fill the tab with no code of their own.
--
-- DEGRADED. Without LibKa0s-Charts-1.0 the bar and the footer's words are built and one line says the charts
-- are unavailable (no drawing stub, anti-pattern #73). Without LibKa0s-Widgets-1.0 NS.MakeDropdown
-- answers nil: no dropdowns, the filters stay All, and the cards still draw.

NS.WindowInsights = NS.WindowInsights or {}
local WI = NS.WindowInsights
local K = NS.Constants.WINDOW
local L = NS.L
local Perf = NS.Perf
local IF = NS.InsightsFilters

local TAG = "UI"
local PAD = 8           -- the content's left and right margin
local SCROLL_STEP = 40  -- one wheel notch
local revision = 0      -- bumped by each HistoryChanged
local settle            -- the C_Timer that ends a HistoryChanged burst on screen (DW-4), or nil

-- ── the filters ─────────────────────────────────────────────────────────────────────────────

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

local function filters()
    local f = NS.State.insightsFilters
    if type(f) ~= "table" then
        f = copy(IF.DEFAULTS)
        NS.State.insightsFilters = f
    end
    return f
end

local function signature(f)
    local out = {}
    for i, key in ipairs(IF.ORDER) do out[i] = tostring(f[key]) end
    return table.concat(out, "\31")
end

local function pane()
    local f = NS.Window.Frame()
    return f and f.panes and f.panes.insights
end

-- Repaint the shown window now: a pick is the player's own click.
local function changed() NS.Window.OnFilterChanged("insights") end

--- Pick one filter's value; the other picks are checked against it on the next pass.
--- @param key string an InsightsFilters.ORDER key
--- @param value any
function WI.SetFilter(key, value)
    filters()[key] = value
    local p = pane()
    if p then p.keep = key end
    changed()
end

--- Every filter back to All.
function WI.ResetFilters()
    NS.State.insightsFilters = copy(IF.DEFAULTS)
    NS.Debug(TAG, "insights: filters reset")
    changed()
end

--- Mark the tab for a fresh pass on the next repaint (a skin switch): the colors the cards were
--- bound with are read again, and so are the Quality rows' colors, set when the options were built.
function WI.MarkLayout()
    local p = pane()
    if p then p.layoutKey, p.dataKey = nil, nil end
    NS.Window.ScheduleRepaint()
end

-- ── construction ────────────────────────────────────────────────────────────────────────────

local function buildBar(p)
    local bar = CreateFrame("Frame", nil, p)
    bar:SetPoint("TOPLEFT", p, "TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, 0)
    bar:SetHeight(1)
    p.bar, p.dropdowns = bar, {}
    for _, key in ipairs(IF.ORDER) do
        local dd = NS.MakeDropdown(bar, NS.InsightsRows.BAR_MIN_W)
        if dd then
            dd.onSelect = function(v) WI.SetFilter(key, v) end
            p.dropdowns[key] = dd
        end
    end
end

local function resetTip()
    return L["Reset filters"], NS.TipMarks.Row(L["Sets"], L["every filter on this tab back to All"])
end

-- The tab's footer model (RX-24): the period and Reset filters, its one control.
local function buildFoot(p)
    local reset = NS.FooterRow.Control("reset", "reset", resetTip, function() WI.ResetFilters() end)
    p.foot = { info = "", tip = nil, controls = { reset } }
end

local function buildScroll(p)
    local scroll = CreateFrame("ScrollFrame", nil, p, "UIPanelScrollFrameTemplate")
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    local bar = rawget(scroll, "ScrollBar")
    if bar then NS.Skin.ScrollBar(bar) end
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local max = self:GetVerticalScrollRange() or 0
        self:SetVerticalScroll(math.max(0, math.min(max, (self:GetVerticalScroll() or 0) - delta * SCROLL_STEP)))
    end)
    p.scroll, p.content = scroll, content
end

local function buildCards(p)
    p.cards = {}
    for i, c in ipairs(NS.InsightsRows.CARDS) do p.cards[i] = p.ctx:card(p.content, c.caption) end
end

local function build(p)
    buildBar(p)
    buildFoot(p)
    buildScroll(p)
    p.empty = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    NS.Skin.Text(p.empty, "text.muted")
    -- Held between both sides of the scroll and wrapped, so a long line fits compact's width.
    p.empty:SetPoint("LEFT", p.scroll, "LEFT", 2 * PAD, 0)
    p.empty:SetPoint("RIGHT", p.scroll, "RIGHT", -2 * PAD, 0)
    p.empty:SetJustifyH("CENTER")
    p.empty:SetWordWrap(true)
    p.empty:Hide()
    if NS.Charts then
        p.ctx = NS.Charts:New(p.content, NS.ChartsHost())
        buildCards(p)
        NS.InsightsSections.Build(p)
    else
        NS.Debug(TAG, "insights: LibKa0s-Charts-1.0 absent, the tab draws no charts")
    end
end

-- ── the pass ────────────────────────────────────────────────────────────────────────────────

local function isCompact() return NS.WindowCompact.Mode() == "compact" end

local function paneWidth(p)
    local w = p:GetWidth()
    if not w or w <= 0 then
        local f = NS.Window.Frame()
        w = (f and f:GetWidth() or K.WIDTH) - 2 * K.INSET
    end
    return w
end

local function options()
    return { current = NS.CharFilter.CurrentKey(), classColor = NS.Compat.ClassColor,
        qualityColor = NS.QualityColor, days = NS.HistoryRetention.Days() }
end

-- The cache key without the revision: what a HistoryChanged burst must not move to hold the pass.
local function baseKey(log, groups, f, now)
    return table.concat({ tostring(log), tostring(groups), tostring(NS.State.testMode == true),
        tostring(NS.Sim:IsActive()), signature(f), NS.HistoryRetention.Days(), IF.Midnight(now) }, "|")
end

local function dataKey(log, groups, f, now)
    return baseKey(log, groups, f, now) .. "|" .. revision
end

local function dropSettle()
    if settle then settle:Cancel() end
    settle = nil
end

-- ── the kept rows ───────────────────────────────────────────────────────────────────────────

-- The log's rows (IF.Rows) kept while the log has not moved (PL-R-DropWatcher CACHE), so a pick,
-- Reset or a layout change reads them, and InsightsStats keeps each row's reads on it: { log, groups,
-- rev, rows, at = { [entry] = index } }. A HistoryChanged naming a kept entry reads its row again in
-- place; one naming none (a purge, a prune, a completed trade, test mode) or an entry the rows do
-- not hold (a new drop) moves `rowsRev`, and the next pass builds them all. `built` counts the builds.
-- `warm` is a stepped build in progress (the window shown on another tab), its groups done so far.
local kept = { built = 0 }
local rowsRev = 0

local function index(rows)
    local at = {}
    for i, r in ipairs(rows) do at[r.e] = i end
    return at
end

local function keepRows(log, groups, rows)
    kept.log, kept.groups, kept.rev, kept.rows, kept.at, kept.warm = log, groups, rowsRev, rows, index(rows), nil
    kept.built = kept.built + 1
end

local function rowsFor(log, groups)
    if kept.rows and kept.log == log and kept.groups == groups and kept.rev == rowsRev then return kept.rows end
    local w = kept.warm
    if w and w.log == log and w.groups == groups and w.rev == rowsRev then
        for i = w.next, #groups do IF.RowsInto(w.rows, groups[i], w.memo) end
        keepRows(log, groups, w.rows)
        return kept.rows
    end
    keepRows(log, groups, IF.Rows(groups))
    return kept.rows
end

-- A HistoryChanged: the named entry's row read again in place, in the rows that will be read next
-- (the kept ones while they are current, else the warm's, whose `at` it keeps as it goes), else
-- every row built again (a stale kept copy is never patched: the warm would keep its old reads).
local function rowsChanged(e)
    local current = kept.rows ~= nil and kept.rev == rowsRev
    local held = current and kept or kept.warm
    local i = type(e) == "table" and held and held.at[e]
    local row = i and IF.Row(e, held.rows[i].g)
    if row then
        held.rows[i] = row
        return
    end
    rowsRev = rowsRev + 1
    kept.warm = nil
end

--- How many times the rows were built, for the suites.
--- @return number
function WI.RowsBuilt() return kept.built end

--- One step of the warm: the log's rows a group at a time, and each row's reads
--- (NS.InsightsStats.Facts), until `budget` ms have passed; true once the rows are kept.
--- @param budget number ms
--- @return boolean done
-- Whether the History tab's warm is running (one warm a frame: it goes first).
local function historyWarming()
    local first = NS.WindowHistory.Warmer and NS.WindowHistory.Warmer()
    return first ~= nil and first:IsRunning() == true
end

-- Whether a table read `log` and `groups` at the current rows revision.
local function readsCurrent(t, log, groups)
    return t ~= nil and t.log == log and t.groups == groups and t.rev == rowsRev
end

-- The warm under way for this log, or a new one.
local function warmFor(log, groups)
    local w = kept.warm
    if not readsCurrent(w, log, groups) then
        w = { log = log, groups = groups, rev = rowsRev, rows = {}, memo = {}, at = {}, next = 1 }
        kept.warm = w
    end
    return w
end

function WI.WarmStep(budget)
    if historyWarming() then return false end
    local log = NS.History.Log()
    local groups = log and log.groups or {}
    if kept.rows and readsCurrent(kept, log, groups) then return true end
    local w = warmFor(log, groups)
    local clock = debugprofilestop
    local t0 = clock and clock()
    while w.next <= #groups do
        local from = #w.rows + 1
        IF.RowsInto(w.rows, groups[w.next], w.memo)
        for i = from, #w.rows do
            NS.InsightsStats.Facts(w.rows[i])
            w.at[w.rows[i].e] = i
        end
        w.next = w.next + 1
        if t0 and clock() - t0 >= budget and w.next <= #groups then return false end
    end
    keepRows(log, groups, w.rows)
    return true
end

local warmer

local function newWarmer()
    local S = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    if not S then return nil end
    return S:New{ name = "DropWatcher insights warm", step = WI.WarmStep, lifecycle = NS.Lifecycle,
        debug = function(tag, msg) NS.Debug(tag, "%s", msg) end }
end

--- Start the warm (the window shown on another tab). A no-op without LibKa0s-Stepper-1.0.
function WI.StartWarm()
    warmer = warmer or newWarmer()
    if warmer then warmer:Start() end
end

--- The warm's stepper, for the suites: nil before the first WI.StartWarm.
--- @return table|nil
function WI.Warmer() return warmer end

local function compute(p, log, groups, now)
    local t0 = Perf.on and debugprofilestop()
    local opts = options()
    local rows = rowsFor(log, groups)
    local f, opt = IF.Normalize(rows, filters(), now, p.keep, opts)
    NS.State.insightsFilters, p.keep = f, nil
    local shown = IF.Filter(rows, f, now)
    local period = IF.Period(shown, opts.days, f.date, now)
    p.data = { rows = rows, shown = shown, options = opt, period = period, days = opts.days,
        stats = NS.InsightsStats.Compute(shown, period) }
    p.dataKey, p.baseKey = dataKey(log, groups, f, now), baseKey(log, groups, f, now)
    p.computes = (p.computes or 0) + 1
    NS.Debug(TAG, "insights: %d drops, %d after filters", #rows, #shown)
    if t0 then Perf.Note("insights.compute", debugprofilestop() - t0, "window.refresh") end
end

-- The dropdowns' rows and their closed labels, from the last pass.
local function paintBar(p)
    local f, opt = filters(), p.data.options
    for key, dd in pairs(p.dropdowns) do
        dd:SetOptions(opt[key])
        dd:SetValue(f[key], IF.ClosedLabel(opt[key], f[key]))
    end
end

-- The bar wrapped to the width; answers its height (0 with no dropdowns).
local function placeBar(p, width)
    local keys = {}
    for _, key in ipairs(IF.ORDER) do
        if p.dropdowns[key] then keys[#keys + 1] = key end
    end
    if #keys == 0 then p.bar:SetHeight(1); return 0 end
    local cells, rows = NS.InsightsRows.BarPlan(width, #keys)
    for i, key in ipairs(keys) do
        local dd, c = p.dropdowns[key], cells[i]
        dd:ClearAllPoints()
        dd:SetPoint("TOPLEFT", p.bar, "TOPLEFT", c.x, -(c.y + 5))
        dd:SetWidth(c.w)
    end
    local h = rows * NS.InsightsRows.BAR_ROW_H + 6
    p.bar:SetHeight(h)
    return h
end

-- The period, handed to the window's footer (RX-24), in both layouts.
local function paintFoot(p)
    p.foot.info = NS.InsightsRows.PeriodText(p.data.period)
    NS.WindowFooter.PaintTab(p)
end

local function placeScroll(p, barH)
    if p.scrollTop == barH then return end
    p.scrollTop = barH
    p.scroll:ClearAllPoints()
    p.scroll:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -barH)
    p.scroll:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -K.SCROLL_W, NS.FooterMetric("HEIGHT"))
end

local function toneColor(tone)
    if not tone then return nil end
    local r, g, b = NS.SkinColor(NS.Constants.TONE_TOKEN[tone])
    return r and { r, g, b } or nil
end

-- The cards in their grid from the top of the content; answers the cursor under them.
local function placeCards(p, width, compact)
    local cw = width - 2 * PAD
    local cells, h = NS.InsightsRows.CardGrid(#p.cards, cw, compact and 2 or 4,
        NS.InsightsRows.CARD_GAP, NS.Charts.K.CARD_H)
    local totals = p.data.stats.totals
    for i, card in ipairs(p.cards) do
        local c = cells[i]
        card.frame:ClearAllPoints()
        card.frame:SetPoint("TOPLEFT", p.content, "TOPLEFT", PAD + c.x, -(PAD + c.y))
        card.frame:SetWidth(c.w)
        local value, tip, tone = NS.InsightsRows.Card(NS.InsightsRows.CARDS[i].key, totals)
        p.ctx:setCard(card, value, tip, c.w - 12, toneColor(tone))
        card.frame:Show()
    end
    return -(PAD + h + NS.Charts.K.SECTION_GAP)
end

local function showCards(p, on)
    for _, card in ipairs(p.cards or {}) do card.frame:SetShown(on) end
end

local function emptyLine(p)
    if not p.ctx then return L["The charts need LibKa0s-Charts-1.0, which did not load."] end
    if #p.data.shown == 0 then return NS.InsightsRows.EmptyText(#p.data.rows, p.data.days) end
    return nil
end

local function layout(p, width, compact)
    local t0 = Perf.on and debugprofilestop()
    placeScroll(p, placeBar(p, width))
    paintFoot(p)
    paintBar(p)
    local line = emptyLine(p)
    p.empty:SetShown(line ~= nil)
    if line then p.empty:SetText(line) end
    local cw = width - K.SCROLL_W
    if p.ctx then
        p.ctx:ReleaseAll()
        NS.InsightsSections.Hide(p)
    end
    showCards(p, line == nil)
    local y = -PAD
    if line == nil then
        y = NS.InsightsSections.Layout(p, p.data.stats, placeCards(p, cw, compact), cw, PAD, compact)
    end
    p.content:SetSize(cw, math.max(1, PAD - y))
    if t0 then Perf.Note("insights.layout", debugprofilestop() - t0, "window.refresh") end
end

local function refresh(p)
    -- No work for a pane that is not on screen (a hidden or minimized window): the cache key is
    -- still compared on the pass that shows it, the frame's OnShow below.
    if not (NS.Window.IsShown() and p:IsVisible()) then return end
    local now = time()
    local log = NS.History.Log()
    local groups = log and log.groups or {}
    local f = filters()
    local held = settle ~= nil and not p.keep and p.baseKey == baseKey(log, groups, f, now)
    if (p.dataKey ~= dataKey(log, groups, f, now) or p.keep) and not held then
        compute(p, log, groups, now)
        p.layoutKey = nil
    end
    local width, compact = paneWidth(p), isCompact()
    local key = p.dataKey .. "|" .. width .. "|" .. tostring(compact)
    if p.layoutKey == key then return end
    p.layoutKey = key
    layout(p, width, compact)
end

--- The drawn pane, for the suites: { pane, dropdowns, cards, foot, empty, data, computes, ctx, bar,
--- headers, dividers, panels, strips, sections (each section's row count this pass) } or nil.
--- @return table|nil
function WI.Drawn()
    local p = pane()
    if not (p and p.foot) then return nil end
    return { pane = p, dropdowns = p.dropdowns, cards = p.cards, foot = p.foot, empty = p.empty,
        data = p.data, computes = p.computes or 0, ctx = p.ctx, bar = p.bar, headers = p.headers,
        dividers = p.dividers, panels = p.panels, strips = p.strips, sections = p.drawn }
end

NS.Window.RegisterTab("insights", { build = build, refresh = refresh, ownBar = true })

-- The window refreshes before it shows its frame (Window.UpdateVisibility), a pass refresh skips
-- above; the show itself then draws the tab, so it never opens on a stale pass.
NS.Window.AddVisibilityListener(function(shown)
    if not shown then dropSettle() end   -- the show computes at once, never on a held pass (DW-4)
    if shown and not NS.IsStoodDown() and NS.Window.ActiveTab() ~= "insights" then WI.StartWarm() end
    if not shown and warmer then warmer:Cancel() end
    if not shown or NS.IsStoodDown() or NS.Window.ActiveTab() ~= "insights" then return end
    local p = pane()
    if p and p.foot then refresh(p) end
end)

-- ── the bus ─────────────────────────────────────────────────────────────────────────────────

-- HistoryChanged moves the revision, so the next pass recomputes. On screen it settles (DW-4): one
-- C_Timer of C.INSIGHTS_SETTLE, re-armed by each message, whose end asks for the repaint; the full
-- pass (~44 ms at the history's ceiling) then runs once per burst of recorded drops, not per drop.
-- Off screen nothing is armed: the show's pass reads the moved revision at once.
local target = NS.Bus:NewTarget()

local function settled()
    settle = nil
    NS.Window.ScheduleRepaint()
end

local function onScreen()
    local p = pane()
    return p ~= nil and NS.Window.IsShown() and NS.Window.ActiveTab() == "insights" and p:IsVisible()
end

local function listen()
    if not target then return end
    target:RegisterMessage(NS.MSG.HISTORY_CHANGED, function(_, e)
        revision = revision + 1
        rowsChanged(e)
        dropSettle()
        if onScreen() then
            settle = C_Timer.NewTimer(NS.Constants.INSIGHTS_SETTLE, settled)
        else
            NS.Window.ScheduleRepaint()
        end
    end)
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    dropSettle()
    if warmer then warmer:Cancel() end
    kept.rows, kept.at, kept.warm = nil, nil, nil   -- a disabled addon holds no copy of the log
    if target and not NS.Bus.tracked then target:UnregisterAllMessages() end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end
