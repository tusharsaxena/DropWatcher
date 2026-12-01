# 02 — Candidates: LibKa0s v1.120.0 -> v1.124.0

Source: the collection run's read-only discovery (Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry `DropWatcher`): one scan, then one skeptic that
refuted, corrected and added to it. Every candidate below was re-checked against the tree after the re-vendor
(RV124-DW). Line numbers are the tree before RV124A-DW.

## Candidates

### `tooltip2-placeor-follow` (Tooltip minor 2: `PlaceOr`, `FollowGrowth`) — both passes: adopt

- **Evidence.** `modules/RowTooltip.lua:240-244` (`attachAbove`: `BOTTOM` on `TOP` + `K.TIP_GAP`), `:252-257`
  (`RT.PlaceChrome` = `Tip.PlaceAttached` or `attachAbove`), `:297-301` (`RT.PlaceOrFallback` = `RT.Place` or
  `attachAbove(RT.RowOf(owner))`). `RT.Place` (`:230-237`) ends in `Tip.PlaceBeside`, which measures the tooltip once,
  at Show. Callers: `modules/Window.lua:136-139` (PLACERS), `modules/WindowGroup.lua:456-467` (`itemEnter`: bag slot,
  inventory slot or link, then the Kind, Rolls and hint rows, Show, place once), `modules/RollsPanel.lua:333-344`
  (`headerEnter`: link, roll lines, Show, place once). Nothing re-placed a tooltip after it grew: no `OnSizeChanged`,
  `Replace` or `FollowGrowth` outside `libs/`.
- **Library.** `libs/LibKa0s/Tooltip.lua` minor 2: `PlaceOr` (a function kind runs as `kind(tip, el)`, the call is
  remembered as one `PlaceOr`, and the fallback is the same attach-above), `FollowGrowth` (`Replace` on each
  `OnSizeChanged` while the element owns the shown tooltip, plus one next-frame pass). LibKa0s
  `docs/api/Tooltip/version-2-docs.md`.
- **Change.** `RT.PlaceChrome` becomes `PlaceOr(tip, owner, "chrome")`; `RT.PlaceOrFallback` becomes
  `PlaceOr(tip, RT.RowOf(owner), <RT.Place>)`, so `Replace` re-runs the flush-first body rule. The two item
  tooltips (a row's item button or name, a Rolls panel header) follow their growth.
- **Value.** A bag-slot or uncached item tooltip that the client fills in after Show stays beside the window group
  and on screen. The host's own attach-above goes.

### `pixelsize` (CorePixel minor 2: `Core.PixelSize`) — both passes: adopt

- **Evidence.** `modules/IconStyle.lua:149-155` (`edgeSize`: `c.px * NS.Compat.PixelFactor() / scale`), used by
  `paintBorder` and as `IS.Apply`'s cache key. `core/Compat.lua:686-697` (`Compat.PixelFactor`, whose only runtime
  reader is IconStyle), `tests/test_compat.lua:808-815`, and four doc mentions (`docs/compat-layer.md`,
  `docs/data-flow.md`, `docs/skins.md`).
- **Library.** `libs/LibKa0s/CorePixel.lua` minor 2: `PixelSize(frame, n)` = `n * PixelUtil.GetPixelToUIUnitFactor() /
  frame:GetEffectiveScale()`, else `n`. LibKa0s `docs/api/Core/version-20.2-docs.md`.
- **Change.** `edgeSize` reads `Core.PixelSize(b, c.px)` (feature-detected), keeps its own scale read as the cache key,
  and `Compat.PixelFactor` goes. IconStyle already re-snaps on `UI_SCALE_CHANGED` and `DISPLAY_SIZE_CHANGED`, so no
  `__OnPixelScale` hook is owed.
- **Value.** One fewer Compat shim; the edge follows the library's pixel read. The drawn edge does not change.

### `keybind-mock` (kit revision 68: `Kit.keybindThroughTab(row, slot, key, mods, mock)`) — both passes: adopt

- **Evidence.** `tests/test_bindings.lua:164-173` (`bindThroughTab` swapped the global `LibStub` for the case's
  `m.LibStub` around the press, then put it back). Kit 68: `tests/_kit/bindings_xml.lua` (`M = mock or env()`),
  LibKa0s `docs/api/testkit/version-68-docs.md`.
- **Change.** Each press passes the case's mock as the fifth argument; the wrapper and its global swap go.
- **Value.** Test-only: one global mutation removed.

### `itemtip-refill-rows` (TooltipBlock `HookType("Item")`) — first pass: owner

- **Evidence.** `modules/WindowGroup.lua:456-467` and `modules/RollsPanel.lua:333-344` append DW's own rows once,
  after the game's fill; nothing re-adds them on a client refill. LibKa0s `docs/api/TooltipBlock/version-1-docs.md:33-39,83,87`.
- **Change (not made).** One `HookType("Item", fn)` re-adding the Kind, Rolls and hint rows while a DW item frame owns
  the tooltip, gated on stand-down.
- **Risk.** A global post-call must gate tightly or it writes into every addon's item tooltips; unverified in the
  client whether DW's tooltips refill at all.

### `tipgrid-tooltipblock` (TooltipBlock `Hang` / `MinWidth` / `ResetWidth` for the tip grid) — first pass: owner

- **Evidence.** `modules/TipGrid.lua:70-89` (release and its clear hooks), `:158-164` (cell anchoring), `:178-197`
  (font read, minimum width). LibKa0s `docs/api/TooltipBlock/version-1-docs.md:119,138-140,186-190` names Drop
  Watcher's tip grid.
- **Change (not made).** One `NewBlock{ name = "DropWatcherTipGrid" }` carrying the grid's hang, width and clear.
- **Risk.** Visual regressions in every grid tooltip if the block's sweep or clear timing differs; the gain is about
  20 lines of working code.

## Looked at and not candidates

From discovery's `notApplicable`: `header-setart` (WidgetsHeader 3 `SetArt`; the skin repaint never re-sets the
texture, so nothing is retired); ForeverDB, Verdict and the v1.120 lazy stand-up (already adopted); the `dash` icon
(Item Search's mark); the Feed majors (DW is not a Feed host; its toast is LibKa0s-Toast-1.0); PageBanner's fourth
act; `shownWhen {all=}` (no AND clause in `settings/SchemaRows.lua`); header badges and the shown flag; the DragHandle
place spec (DW has no DragHandle); `O.IconChooser` and `IB.Lease` (no icon picker); TooltipBlock `Separator` and
`LineFont` (DW writes only its own tooltips); Tooltip `HideFor` (the three leave-time hides run while DW owns the
tooltip); Tooltip `ShowLines` (`Window.showTooltip` must run TipGrid around Show); `Core.__OnPixelScale` (already
re-snapped on the scale events). The kit's `test_toc_paths` was a blocker, fixed in RV124-DW.
