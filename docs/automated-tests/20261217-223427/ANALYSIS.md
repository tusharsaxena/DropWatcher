# Analysis — 20261217-223427

- **Addon:** DropWatcher 2.0.0 (release run for **2.1.0**; `manifest.json` `release: "2.1.0"`)
- **Verdict:** green
- **Commit:** `4e78326` (feat/2026-12-17-release-2.1.0)
- **Previous run:** `20261210-233342` (`b0d3949`, the 2.0.0 release run, 74 commits behind this run's HEAD)

## Headline

The 2.1.0 release run is green on all four suites, with 0 functions above CCN 15, `blindFiles` 0 and `crashedFiles` 0 (`manifest.json`), so the release gate passed. Since 2.0.0 the addon gained the card styles, the compact fit, the loot specialization reminder, the stock fold and the window fade: 94 more cases and 2732 more NLOC, with the averages flat. Two files newly crossed into the 1000–1500 band (`modules/CompactGroup.lua`, `modules/Window.lua`, the second one line under its own suite pin), and five watch-list entries now carry Accepted across three or more consecutive release runs (see Actions).

This is the second gate run of 2026-12-17. The first, on the commit before `4e78326`, was refused for 2 functions over CCN 15 (`E.CardPreviewDrops` CCN 19, `settings/Editors.lua:308`; `window` CCN 16, `modules/Diagnostics.lua:59`); its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/DropWatcher/`. `4e78326` REL-FIX (split CCN>15 functions (window, CardPreviewDrops) for the 2.1.0 gate) cleared it, with the same output in the same order.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233342 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 277 files | [`lint.txt`](lint.txt) | 269 → 277 files, still 0/0 |
| tests | pass | 2763 passed, 6 skipped, 0 failed, 2769 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +94 cases (2675 → 2769), skips steady at 6 |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 9 scenarios; three scenarios +96 bytes/iter, the rest identical |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +2732 NLOC, +311 functions; avg tokens 78.1 → 78.3, other averages unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 78150 |
| Functions | 9453 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 78.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted (`blindFiles` 0, `crashedFiles` 0). Every suite passed cleanly. The 6 skipped cases are standing skips with reasons, not failures (`tests.txt` lines 1579–1583 and 2640): five `golden me: forever:` cases pinned to the Forever profile, where their client-gated module initializes (clients-§6), and one diagnostics-contract case that applies only to an addon opting out of the default. The Forever profile was run separately for the gate (`KA0S_KIT_CLIENT=forever`, `--jobs auto`, no bundle): 2651 passed, 0 failed, 113 skipped, 2764 total.

## What moved

- **lint:** still 0 warnings / 0 errors, over 277 files (269 before). The eight new Lua files are `modules/LootSpec.lua` and seven suites: `tests/test_card_styles.lua`, `tests/test_compact_fit.lua`, `tests/test_loot_spec.lua`, `tests/test_real_name.lua`, `tests/test_window_fade.lua`, `tests/test_window_fold.lua`, `tests/test_window_grip_lock.lua`.
- **tests:** 2675 → 2769 cases, 2669 → 2763 passed, skips steady at 6, 0 failed both runs. The new cases pin DW-9's card styles, DW-23 and DW-FIT's compact fit, DW-7's loot specialization reminder, MIN-DW's fold, FF-2's fade, FF-3 and R8-DW1's folded mode word, R8B-GRIP's locked grip, RV-DW's sample "you", and the test/sim passes TS-1 to TS-10 and TS2-1 to TS2-3.
- **perf:** the same 9 scenarios, all under their ceilings in `tests/perf.lua`. `bytes/iter` rose by 96 in `refreshCaptureOff`/`On` (11120 → 11216), `refreshCompactCaptureOff`/`On` (6768 → 6864) and `rollsPanelRaid` (79392 → 79488), the paint path's share of the fold, fade and compact-fit work; the stood-down, parse and `insightsCompute` figures are identical (`insightsCompute` still 4957904, DW-16's fixed clock). `ms/iter` fell in most scenarios (`insightsCompute` 58.82 → 33.08) because the 2.0.0 run shared the machine with other release runs; timings are for orientation only (`perf.txt`).
- **complexity:** NLOC 75418 → 78150, functions 9142 → 9453; avg NLOC 7.6, avg CCN 2.5 and max CCN 15 unchanged, avg tokens 78.1 → 78.3; warnings 0 both runs; band files 12 → 14, 0 over the cap. The growth is size, not density.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A release run that passed the gate has no warned function by construction.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1076 | **Accepted ×3** (now four release runs: 1.0.0, 1.1.0, 2.0.0, 2.1.0): owed a fix or a tracked deviation ID (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/CompactGroup.lua` | 1024 | **Newly crossed** (903 at 2.0.0); Accepted, peel the preview card before 1100 |
| 1000–1500 (on notice) | `modules/History.lua` | 1001 | Accepted, second release run; peel the purge flow before 1100 |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1249 | Peel next, second release run; one line under its 1250 line |
| 1000–1500 (on notice) | `modules/Window.lua` | 1099 | **Newly crossed** (977 at 2.0.0); Accepted, at its `test_window_shell` pin of < 1100 |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1198 | **Accepted ×3** (1.1.0, 2.0.0, 2.1.0): owed a fix or a tracked deviation ID |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1209 | **Accepted ×3** (1.1.0, 2.0.0, 2.1.0): owed a fix or a tracked deviation ID |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1222 | Accepted, second release run; split by receipt source before 1350 |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1303 | Accepted, second release run; split side card from panel shell |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1047 | Accepted, second release run; split by settings page before 1350 |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1231 | Accepted, second release run; split by settings page |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | **Accepted ×3** (1.1.0, 2.0.0, 2.1.0): owed a fix or a tracked deviation ID |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1307 | **Accepted ×3** (1.1.0, 2.0.0, 2.1.0): owed a fix or a tracked deviation ID |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | Accepted, second release run; next API family in its own file |

Line counts at the release tags (`1.0.0-release`, `1.1.0-release`, `2.0.0-release`) and this run give the release-run counts above; the full disposition text is in [`../RESULTS.md`](../RESULTS.md).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** 29 files.
  Test-mode data: `core/SkinSetup.lua`, `modules/TestMode.lua`, `modules/WindowTabs.lua`,
  `settings/Editors.lua`, `settings/PageEditors.lua`, `modules/TestData.lua`.
  Simulator: `core/SimSetup.lua`, `core/VerdictSetup.lua`, `modules/Sim.lua`, `modules/SimEvents.lua`,
  `modules/SimPanel.lua`, `modules/SimPool.lua`, `modules/SimReport.lua`, `modules/SimRoster.lua`,
  `modules/SimScenario.lua`, `modules/SimWorld.lua`, `settings/SimVerbs.lua`.
  Suites: `tests/test_sample_names.lua`, `tests/test_test_mode.lua`, `tests/test_test_mode_data.lua`,
  `tests/test_sim_checkbox.lua`, `tests/test_sim_core.lua`, `tests/test_sim_e2e.lua`,
  `tests/test_sim_events.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_pool.lua`,
  `tests/test_sim_report.lua`, `tests/test_sim_scenario.lua`, `tests/test_verdict_setup.lua`.
  This is the 2.0.0 list plus `settings/PageEditors.lua`, which the heuristic now matches (DW-9's card
  preview); the match on `media/screenshots/showcase/social-preview.png` is an image, not data, and was
  dropped.
- **Commits since `2.0.0-release` touching them:** 11 (non-merge), against 18 non-merge commits
  touching `core/`, `modules/` or `settings/` in the same span.
- **Note:** refreshed by the 2026-12-16 pre-release test/sim pass (`docs/test-sim/2026-12-16/`), merged
  2026-12-17: `07d53e6` TS2-0 (test/sim re-look before the release), `a122aa7` TS2-1 (with no
  LibKa0s-Widgets, the title word marks test mode and a simulation), `442692e` TS2-2 (live-fade cases
  for the window test mode opens and closes), `a2b5d91` TS2-3 (live-fade cases for the simulator's
  stand-ins and the window a join opens) and `76e7368` TS2-4 (scope and slash docs say what test and sim
  mode show since the last re-look). Before it, the 2026-12-14 pass (`docs/test-sim/2026-12-14/`, TS-0 to
  TS-10) covered the 2026-12-13 batch features: card preview looters and levels, the loot-spec reminder
  in the simulator, the fold and the compact fit under test mode and a simulation.

## Showcase

Showcase: captured at 3463130 (2026-12-12), 18 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `locales/enUS.lua`, `modules/WindowCells.lua`, `modules/WindowGroup.lua`,
   `tests/test_window_group.lua` and `tests/test_window_shell.lua`: carried in the band across three or
   more consecutive release runs with no tracking id. Split each on its named seam, or record a tracked
   deviation with an ID in `docs/ARCHITECTURE.md`'s `## Documented deviations` (anti-pattern #53).
   `locales/enUS.lua` was already owed at 2.0.0. New here for the other four.
2. `modules/Window.lua` (1099) sits one line under `tests/test_window_shell.lua`'s `< 1100` pin: the next
   line added there fails the suite. Peel the fold and fade wiring into a sibling module first. New here.
3. `modules/TestData.lua` (1249) is one line under its own 1250 peel line: move the Forever sample
   tables into their own data file before the next feature lands in it. Already ruled in `RESULTS.md`.
