# Candidates: LibKa0s v1.138.0 -> v1.139.0 (Ka0s Drop Watcher)

Sources: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` (9 commits), the tag's `CHANGELOG.md`
block `## v1.139.0` ("What a consumer owes"), and the `docs/api/` documents of the majors that moved.
Contract changes classed as blockers in `01_DELTA.md` are not listed here.

## A. Delivered on the re-vendor alone (not offered)

| Item | Evidence | Note |
|---|---|---|
| The band is never redrawn inside its own pass | CHANGELOG v1.139.0 *The band is never redrawn inside its own pass* (FU-LK-VB); WidgetsVirtualBand 2 | Fixes the owner's `WidgetsVirtualBand.lua:272` error on looting a skinned item: the compact and Drops bands' size hooks (`core/WidgetsSetup.lua:466`) no longer redraw before the pass laid out. FU-DW-BAND adds the host-side regression test and the smoke row. |

## B. Host change required (candidates)

| # | Candidate | Evidence | Files here | Recommendation | Blast radius |
|---|---|---|---|---|---|
| B1 | `W.ReorderPool` extensions (kinds, heights, headings, host widgets, stepped build) and `W.RowBox` | CHANGELOG v1.139.0 (FU-LK-POOL); `docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md` | none (no reorder list here) | deferred, out of scope (03_SPEC.md §2 names no adoption for this addon) | Additive |
| B2 | `O.KeepOwn` / `O.KeepDefer` for kept tab bodies | CHANGELOG v1.139.0 (FU-LK-KEEP); `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md` | settings pages (no `keep` tab today) | deferred, out of scope | Additive |

## C. Whole-module adoption

None new. Export (now with ExportChat 1) and TooltipBlock (with the FU-LK-TIPFONT fix) stay unwired for
the reasons `docs/ARCHITECTURE.md` records; IconBrowser, Callout, Feed and WaypointArrow likewise.
