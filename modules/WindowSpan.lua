local _, NS = ...
-- modules/WindowSpan.lua — visible rows first for the drop tables and the compact cards
-- (performance-§13; Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS, PL-R-DropWatcher VIRT,
-- the audit's ranks 1, 4, 6, 9 and 11).
--
-- THE COST IT REMOVES. Drops, History and both compact views drew a pooled frame for EVERY entry of
-- every open group on every repaint, off screen too: Drops at its 200-drop cap took 66-101 ms a
-- repaint offline, a search or a detail card the same, the compact switch 365 ms and 2,673 frames,
-- and History's Expand all at its 5,000-entry ceiling 6.2 s and 59,400 frames (all measured
-- 2026-12-20, tests/perf_ceilings.lua). Now each draw lays every entry out (arithmetic only) and
-- acquires a frame only for the entries that cross the BAND: the viewport plus OVERSCAN pixels past
-- each edge. The pools therefore grow to the viewport, never to the data.
--
-- WHY NOT LibKa0s-Widgets' VirtualList. It draws rows of ONE fixed height through its own scroll
-- bar. These tables mix three heights (a group header, a row, a compact card) with an open detail
-- card or roll table of a height known only once it is painted, and a Rolling now section on top;
-- their scroll frames, skinned bars and scroll carry between layouts (CompactGroup.Swap) stay. The
-- band is the same idea over the scroll frames they already have.
--
-- THE CONTRACT for a draw loop:
--   local lo, hi = Span.Band(scroll)          -- nil, nil while no height is known: draw everything
--   ... for each entry at y, h:  if Span.Shows(lo, hi, y, h) then acquire and paint end
--   Span.Drawn(holder, lo, hi)                -- what this draw covered
-- and once, at build: Span.Watch(scroll, holder, redraw), which re-runs `redraw()` when a scroll or
-- a resize shows pixels outside the band last drawn. A redraw lays the SAME entries out again (no
-- feed walk, no filter): the tab keeps them on its pane.
--
-- PURE: Shows, Covers. The frame edge: Band, Drawn, Watch.

NS.WindowSpan = NS.WindowSpan or {}
local Span = NS.WindowSpan

--- Pixels drawn past each edge of the viewport: a wheel notch or two scrolls without a redraw.
Span.OVERSCAN = 120

local function num(v) return type(v) == "number" and v or nil end

-- The viewport's height: the scroll frame's, or nil while it has none (a frame the client has not
-- laid out yet, and the harness's frames, which answer only a height a case set). With none, the
-- draw takes every entry, as before the band; the client's OnSizeChanged then draws the band.
local function viewHeight(scroll)
    local h = num(scroll:GetHeight())
    return (h and h > 0) and h or nil
end

local function offsetOf(scroll)
    return num(scroll:GetVerticalScroll()) or 0
end

--- The band of the scroll child to draw, in pixels from its top: lo, hi. Both nil while no height
--- is known, which draws every entry, as before the band.
--- @param scroll table a ScrollFrame
--- @return number|nil lo
--- @return number|nil hi
function Span.Band(scroll)
    local h = viewHeight(scroll)
    if not h then return nil, nil end
    local top = offsetOf(scroll)
    return top - Span.OVERSCAN, top + h + Span.OVERSCAN
end

--- Whether an entry at `y`, `h` pixels tall, crosses the band (always, with no band).
--- @param lo number|nil
--- @param hi number|nil
--- @param y number
--- @param h number
--- @return boolean
function Span.Shows(lo, hi, y, h)
    if not lo then return true end
    return y + h > lo and y < hi
end

--- Whether the band `lo`..`hi` covers the pixels `top`..`top + h` (a nil band covers everything).
--- @return boolean
function Span.Covers(lo, hi, top, h)
    if not lo then return true end
    return top >= lo and top + h <= hi
end

--- Record the band a draw covered on `holder` (a pane or a compact view): no table is made.
--- @param holder table
--- @param lo number|nil
--- @param hi number|nil
function Span.Drawn(holder, lo, hi)
    holder.spanLo, holder.spanHi, holder.spanDrawn = lo, hi, true
end

--- Watch `scroll` once: when a scroll or a resize shows pixels outside the band `holder` last drew,
--- run `redraw()` (the tab's: lay its kept entries out again over the new band).
--- @param scroll table
--- @param holder table
--- @param redraw function
function Span.Watch(scroll, holder, redraw)
    local function check()
        local h = viewHeight(scroll)
        if not h or not holder.spanDrawn then return end   -- nothing drawn yet, or no height to band
        if not Span.Covers(holder.spanLo, holder.spanHi, offsetOf(scroll), h) then redraw() end
    end
    scroll:HookScript("OnVerticalScroll", check)
    scroll:HookScript("OnSizeChanged", check)
end
