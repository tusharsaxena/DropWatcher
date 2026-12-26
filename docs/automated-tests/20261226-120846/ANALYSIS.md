# Analysis — 20261226-120846

- **Addon:** DropWatcher 2.1.0 → 2.2.0 (release run, `--release 2.2.0`)
- **Verdict:** green
- **Commit:** 27a803b (master)
- **Previous run:** 20261217-223427 (the 2.1.0 release run)

## Headline

This is the release record for 2.2.0, and the release gate passed on it: all four suites pass, no
function is above CCN 15, and `lizard` ran sighted with no blind and no crashed files
([`manifest.json`](manifest.json)). Headless tests are green on both clients: Retail 2809 passed,
6 skipped and 0 failed of 2815 ([`tests.txt`](tests.txt)), and Forever 2697 passed, 113 skipped and 0
failed of 2810 (the `KA0S_KIT_CLIENT=forever` run over this commit, which writes no bundle). Perf now
records frame budgets, and all 83 checks are within them.

The first release gate run on 2026-12-26 (20261226-115509 at 8989bdb, not kept in this repo) was
refused: `visibleDrops` (`modules/WindowHistory.lua`) measured CCN 46, `WI.WarmStep`
(`modules/WindowInsights.lua`) 20 and `factsOf` (`modules/InsightsStats.lua`) 17, all from the
2026-12-19 PL-R caches. One commit cleared it: 27a803b (REL: complexity: split visibleDrops,
WI.WarmStep and factsOf under CCN 15 for the 2.2.0 gate). This run measured that commit.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-223427 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 281 files | [`lint.txt`](lint.txt) | four more files in scope, still 0/0 |
| tests | pass | 2809 passed, 6 skipped, 0 failed, 2815 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2769 to 2815; Forever run (no bundle): 2764 to 2810, 0 failed, 113 skipped |
| perf | pass | 10 scenarios, budgets 83/83 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 9 to 10 scenarios (`insightsPickKept` new); 83 frame-budget checks are new |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings and Max CCN 15, unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 80415 |
| Functions | 9844 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 77.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 15 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. Complexity ran sighted (`blindFiles` 0, `crashedFiles` 0), so the zero
warnings is a measurement and not an undercount. The 6 Retail skips are the same standing skips as the
previous run (five Forever-pinned golden cases and one diagnostics-contract case); they are counted in
the total and never in `passed`.

## What moved

- **lint:** 0/0, now over 281 files. The four new files are `tests/perf_budgets.lua` and
  `tests/perf_ceilings.lua` (the frame-budget scenarios), `tests/test_load_notices.lua` (the load-time
  notice, LN-AD-DropWatcher) and `tests/test_window_band.lua` (the band redrawn inside its own pass,
  FU-DW-BAND).
- **tests:** 2769 to 2815 on Retail and 2764 to 2810 on Forever, from the PL-R work, the VirtualBand
  adoption, the load notice and the 2026-12-26 re-look's TS-1 case. See [`test-cases.md`](test-cases.md).
- **perf:** one new scenario, `insightsPickKept` (a filter pick over the kept Insights rows, 409136
  bytes/iter against `insightsCompute`'s 4958064). The refresh scenarios allocate 384 bytes/iter more
  (`refreshCaptureOff` 11216 to 11600, `refreshCompactCaptureOff` 6864 to 7248) and `rollsPanelRaid`
  768 more (79488 to 80256); `parse*` and `showDecisionStoodDown` are unchanged. ms/iter moved both ways
  and depends on the host, so read it as unchanged. New in this run: 83 frame-budget checks
  (performance-§13), all within budget; the closest are `testModeOnFirst` (28.3 of 32 ms),
  `compactSwitchFirst` (23.5 of 32 ms) and `insights5000Pick` (22.0 of 32 ms), each also held to its
  deterministic ceilings.
- **complexity:** NLOC 78150 to 80415 and functions 9453 to 9844. Avg NLOC per function held at 7.6 and
  avg CCN at 2.5; avg tokens 78.3 to 77.5. Warnings stayed at 0 and Max CCN at 15, after 27a803b.
- **file bands:** 14 to 15 files in the band, none over the cap. `modules/WindowHistory.lua` newly
  crossed (700 at 2.1.0, 1078 now). LOC moved in eight others: `locales/enUS.lua` 1076 to 1079,
  `modules/CompactGroup.lua` 1024 to 1054, `modules/History.lua` 1001 to 1011, `modules/WindowGroup.lua`
  1209 to 1252, `tests/test_feed.lua` 1222 to 1329, `tests/test_rolls_panel.lua` 1303 to 1313,
  `tests/test_schema_rows.lua` 1047 to 1049 and `tests/test_window_shell.lua` 1307 to 1358.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A passing release gate leaves this table empty by construction.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1079 | Accepted ×5, still owed a split or a deviation ID |
| 1000–1500 (on notice) | `modules/CompactGroup.lua` | 1054 | Accepted, second release run; owed at the next |
| 1000–1500 (on notice) | `modules/History.lua` | 1011 | Accepted ×3: owed a peel or a deviation ID |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1249 | Peel next, ×3: owed the peel or a deviation ID |
| 1000–1500 (on notice) | `modules/Window.lua` | 1099 | Accepted, second release run; one line under the suite pin |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1198 | Accepted ×4, still owed |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1252 | **Past its 1250 line**; Accepted ×4, still owed a split |
| 1000–1500 (on notice) | `modules/WindowHistory.lua` | 1078 | **Newly crossed**: accepted, first release run; peel seam the entries cache |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1329 | Accepted ×3: owed a peel or a deviation ID |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1313 | Accepted ×3: owed a peel or a deviation ID |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1049 | Accepted ×3: owed a peel or a deviation ID |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1231 | Accepted ×3: owed a peel or a deviation ID |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | Accepted ×4, still owed |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1358 | Accepted ×4, still owed |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | Accepted ×3: owed a peel or a deviation ID |

`modules/WindowHistory.lua` newly crossed: the History cache (670c342) took it from 700 to 1038, and
the gate's split of `visibleDrops` (27a803b) added 40 more. Its disposition is written in
`RESULTS.md`, with the rest in full.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the run
  lead, who answered Refreshed for Drop Watcher)
- **Files reviewed:** 31 files. Test-mode data: `core/SkinSetup.lua`, `modules/TestMode.lua`,
  `modules/WindowTabs.lua`, `settings/Editors.lua`, `settings/PageEditors.lua`, `modules/TestData.lua`.
  Simulator: `core/SimSetup.lua`, `core/VerdictSetup.lua`, `modules/Sim.lua`, `modules/SimEvents.lua`,
  `modules/SimPanel.lua`, `modules/SimPool.lua`, `modules/SimReport.lua`, `modules/SimRoster.lua`,
  `modules/SimScenario.lua`, `modules/SimWorld.lua`, `settings/SimVerbs.lua`. Suites:
  `tests/test_sample_names.lua`, `tests/test_test_mode.lua`, `tests/test_test_mode_data.lua`,
  `tests/test_sim_checkbox.lua`, `tests/test_sim_core.lua`, `tests/test_sim_e2e.lua`,
  `tests/test_sim_events.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_pool.lua`,
  `tests/test_sim_report.lua`, `tests/test_sim_scenario.lua`, `tests/test_verdict_setup.lua`,
  `tests/test_card_styles.lua`, `tests/test_real_name.lua`. The match on
  `media/screenshots/showcase/social-preview.png` is an image, not data, and is dropped.
- **Commits since `2.1.0-release` touching them:** 5 (non-merge: 848c233, decbca6, 8c8c67a, c9e0a5c,
  46bc1f7), against 20 non-merge commits touching `core/`, `modules/` or `settings/`.
- **Note:** refreshed by the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`): 848c233 (TS-1, a gate
  case for the sample History built on its first read, which only the perf budgets watched before).

## Showcase

Showcase: captured at 3463130 (2026-12-12), 38 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/WindowGroup.lua` (1252) is past the 1250 line its disposition set: split the action buttons'
   painting out, or record a tracked deviation ID. Carried; the crossing is new here.
2. Seven band rows reach their third accepted release run and five are past it (see the table): each is
   owed a peel or a tracked deviation ID in `docs/ARCHITECTURE.md`'s `## Documented deviations`
   (anti-pattern #53). Carried from the 2.1.0 release run's action 1.
3. `modules/Window.lua` (1099) still sits one line under `tests/test_window_shell.lua`'s `< 1100` pin,
   and `modules/TestData.lua` (1249) one line under its 1250 peel line. Carried.
4. The showcase predates 38 UI commits. Re-run `/dev-copilot:wow-screenshot-showcase`.
