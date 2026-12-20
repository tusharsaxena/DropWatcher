# Candidates: LibKa0s v1.135.0 -> v1.137.0 (Ka0s Drop Watcher)

Sources: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` (41 commits), the tag's `CHANGELOG.md`
blocks `## v1.137.0` and `## v1.136.0` ("What a consumer owes" / "To adopt"), and the `docs/api/`
documents of the majors that moved. Contract changes classed as blockers in `01_DELTA.md` are not
listed here.

## A. Delivered on the re-vendor alone (not offered)

| Item | Evidence | Note |
|---|---|---|
| Search box typing debounce (0.15 s; Enter, the clear mark, SetText and focus loss flush) | CHANGELOG v1.137.0 *The search box's typing debounce* (PL-LK-X2); WidgetsSearchBox 1 | Closes the audit's DW row 3 (DEBOUNCE) on the filter-bar box (`modules/WindowFilterBar.lua` via `core/WidgetsSetup.lua` `NS.MakeSearchBox`). Also a contract change (blocker 1). |
| Search box clear mark ("x") | CHANGELOG v1.137.0 *The search box's clear mark* (PL-LK-148) | Drawn by `W.SearchBox` by default; DW drew no clear control of its own, so nothing is deleted. Smoke row owed by PL-R-DropWatcher. |
| Skin change paints only what is shown | CHANGELOG v1.137.0 *A skin change paints what is shown* (PL-LK-X3); Skin 20 | Cheaper skin switches on the window's hidden tabs. |
| Verdict judge keeps its scorer for `Gear.SCORER_TTL` | CHANGELOG v1.137.0 *The verdict judge keeps its scorer* (PL-LK-152); VerdictGear 4, VerdictScore 3 | The audit's X-11 saving for DW's group-loot judge, with no host change. Verdicts can lag a Pawn edit by up to 10 s. |
| Bounded Pawn score retry | CHANGELOG v1.136.0 *A Pawn score that never comes* (NS-FIX-7); VerdictGear 3 | |
| Refresh of a hidden settings page marks it dirty only (stated) | CHANGELOG v1.137.0 PL-LK-X13; Options 42 | Doc only. |

## B. Host change required (candidates)

| # | Candidate | Evidence | Files it would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `W.VirtualList` for the Drops / History tables and compact cards | CHANGELOG v1.137.0 *A virtual list* (PL-LK-X6); `docs/api/Widgets/version-34.*-docs.md` | `modules/Window*.lua`, `modules/Compact*.lua` | Replaces owned row-building code | adopt: PL-R-DropWatcher (audit DW row 1, VIRT) |
| B2 | `Stepper` frame stepper for gear re-judging and `FR.Run`; `Stepper.WhenIdle` for login work (Insights pre-warm) | CHANGELOG v1.137.0 *The frame stepper* (PL-LK-149), *The font preload runs in idle time* | `modules/FeedRejudge.lua`, Insights modules | Replaces owned one-frame loops | adopt: PL-R-DropWatcher (audit DW rows 4, 5) |
| B3 | `W.LoadingState` for a view waiting on stepped work | CHANGELOG v1.137.0 PL-LK-149 | window views | Additive | adopt: PL-R-DropWatcher (with B2, where a view waits) |
| B4 | `D:OpenTimer` on each window open / transition, `D:WatchLongFrames(true)`, `{ "timing", D.TimingSection }` | CHANGELOG v1.137.0 PL-LK-149; DebugLog doc lines 25-53 | `core/DebugLogSetup.lua`, `modules/Diagnostics.lua`, window open paths | Additive | adopt: PL-R-DropWatcher (audit section 4 baseline step 4) |
| B5 | Kit `perf_budget.lua`: a budget scenario per window and transition in `tests/perf.lua` | CHANGELOG v1.137.0 *Frame-budget helpers* (PL-LK-KIT) | `tests/perf.lua` | Additive (tests) | adopt: PL-R-DropWatcher (baseline step 3) |
| B6 | `fontPreload = "idle"`, `skinPickerWarm = "idle"` in the Options descriptor | CHANGELOG v1.137.0 PL-LK-X7, PL-LK-X8 | `settings/OptionsSetup.lua` | Additive (opt-in) | adopt: PL-R-DropWatcher (S-2, never in the PEW frame) |
| B7 | Kept tabs (`keep = true`, `O.ViewSwitch`, `O.ForgetTabs`) on tabbed settings pages | CHANGELOG v1.137.0 PL-LK-X1; Options doc lines 28-35 | `settings/Pages.lua`, `settings/Panel.lua` | Behaviour of settings tab switches | adopt: PL-R-DropWatcher (X-1; settings pages are in budget scope) |
| B8 | `stepReports = true` and `D:CancelReport()` in standDown | CHANGELOG v1.137.0 PL-LK-X9 | `core/DebugLogSetup.lua`, `core/DropWatcher.lua` | Additive | adopt: PL-R-DropWatcher (report verbs are in §13 scope) |

## C. Whole-module adoption

| Module | Status |
|---|---|
| `LibKa0s-Stepper-1.0` (new) | adopt: PL-R-DropWatcher (B2) |
| `LibKa0s-ForeverDB-1.0` (scheduler, creatures, load gate) | Settled: not consumed; DropWatcher's ForeverDB reads went to Ka0s Item Search (DropWatcher#19, `docs/ARCHITECTURE.md`). Nothing in v1.137.0 changes that premise. |
| `LibKa0s-IconBrowser-1.0`, `LibKa0s-Feed-1.0` | Settled: not consumed (no icon picker, no feed widget). |
