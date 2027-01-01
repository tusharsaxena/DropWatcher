# Analysis — 20270101-032725

- **Addon:** DropWatcher 2.2.0 → 2.3.0 (release run, `--release 2.3.0`)
- **Verdict:** green
- **Commit:** c7e6e24 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-120846 (the 2.2.0 release run)

## Headline

The release gate for 2.3.0 passed: all four suites pass, no function is above CCN 15, and `lizard` ran
sighted, with no blind and no crashed files ([`manifest.json`](manifest.json)). The headless tests are
green on both clients: Retail 2864 passed, 6 skipped and 0 failed of 2870 ([`tests.txt`](tests.txt)),
and Forever 2751 passed, 114 skipped and 0 failed of 2865 (the `KA0S_KIT_CLIENT=forever` run over this
commit, which writes no bundle). Nothing here holds the release; two files over 1000 lines are waiting
for the owner's ruling (Actions).

## Release gate

RELEASE GATE PASSED — 2.3.0

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 286 files |
| Tests | PASS | 0 failed of 2870 |
| Perf | PASS | 10 scenarios, budgets 82/82 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 0 failed of 2865 |

A trial of the same battery, on both clients, was green on this commit just before the recorded run.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-120846 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 286 files | [`lint.txt`](lint.txt) | five more files in scope, still 0/0 |
| tests | pass | 2864 passed, 6 skipped, 0 failed, 2870 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2815 to 2870; Forever run (no bundle): 2810 to 2865, 0 failed, 114 skipped (113 before) |
| perf | pass | 10 scenarios, budgets 82/82 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same scenarios; 83 checks to 82, since the Chat tab is gone |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings and Max CCN 15, unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 82031 |
| Functions | 10028 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 77.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 17 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The 6 Retail skips are the same ones as in the previous run: five golden
cases pinned to the Forever profile, which run in the Forever pass, and one diagnostics-contract case
for addons that opt out. They count in the total and never in `passed`.

## What moved

- **lint:** still 0/0, now over 286 files. The five new files are `modules/TestDataForever.lua`,
  `modules/WindowActions.lua`, `modules/WindowLog.lua`, `tests/test_debug_rows.lua` and
  `tests/test_settings_review.lua`.
- **tests:** 55 more cases on each client. They cover tradeable quest items and the Darkmoon cards, the
  When items drop chart, the 90-day History and its migration, the toast's opacity and sound, Tool window
  scale, the tooltip defaults, and the new debug lines. The cases of the removed readers went with them.
  See [`test-cases.md`](test-cases.md).
- **perf, scenarios:** bytes/iter moved in two of ten, `insightsCompute` (4958064 to 4974296) and
  `insightsPickKept` (409136 to 425368). ms/iter is lower almost everywhere, which depends on the host,
  so read it as unchanged.
- **perf, frame budgets:** 82 checks, 0 `OVER`. Each also holds deterministic ceilings (bytes, API calls,
  frames, rows, widgets), so none passed on time alone. By share of the time budget the closest are
  `restore50Step` (7.4 of 10 ms), `gear50Step` (7.3 of 10 ms), `testModeOnFirst` (23.1 of 32 ms) and
  `insights5000First` (22.5 of 32 ms).
- **perf, what grew:** Insights costs more to draw, because When items drop adds a grid of 168 cells
  (1bd8cd1). The first switch to the tab makes 400 frames (228 before) and allocates 13586480 bytes (9375320
  before); over a 5000-entry History it makes 284 frames (94) and 8193505 bytes (3773620). A pick over
  that History makes 1227 API calls (409). The frames are made once. Test mode's start makes 319 frames
  (297), for one more sample. Several ceilings were raised between the two runs, each with its reason in
  `tests/perf_budgets.lua` or `tests/perf_ceilings.lua`, so 82 of 82 is measured against the new ceilings.
- **complexity:** NLOC 80415 to 82031 and functions 9844 to 10028. Avg NLOC per function held at 7.6 and
  avg CCN at 2.5; avg tokens 77.5 to 77.8. The addon grew without getting denser. `TD.History`
  (`modules/TestData.lua`) measured CCN 18 in a trial earlier in this pre-release, and c420990 split it.
- **file bands:** 15 to 17 files in the band, none over the cap. `tests/test_history.lua` (995 to 1012)
  and `tests/test_toast.lua` (989 to 1011) newly crossed. `modules/WindowGroup.lua` fell from 1252 to 1195
  and `modules/TestData.lua` from 1249 to 1241 after their splits. LOC moved in seven others:
  `locales/enUS.lua` 1079 to 1084, `modules/CompactGroup.lua` 1054 to 1052, `modules/History.lua` 1011 to
  1016, `tests/test_feed.lua` 1329 to 1385, `tests/test_schema_rows.lua` 1049 to 1061,
  `tests/test_settings_pages.lua` 1231 to 1260 and `tests/test_window_shell.lua` 1358 to 1359.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A passing release gate leaves this table empty by construction.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1084 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `modules/CompactGroup.lua` | 1052 | **Third release run**: owed a peel or a tracked id, asked as `BAND:third-release-run` |
| 1000–1500 (on notice) | `modules/History.lua` | 1016 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1241 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `modules/Window.lua` | 1099 | **Third release run**: owed a peel or a tracked id, asked as `BAND:third-release-run` |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1198 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1195 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `modules/WindowHistory.lua` | 1078 | Accepted, second release run; owed at the next |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1385 | Tracked as DRW-30, 15 lines from its 1400-line trigger |
| 1000–1500 (on notice) | `tests/test_history.lua` | 1012 | **Newly crossed**: accepted, first release run |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1313 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1061 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1260 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `tests/test_toast.lua` | 1011 | **Newly crossed**: accepted, first release run |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1359 | Tracked as DRW-30 |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | Tracked as DRW-30 |

DRW-30 is the row in `docs/ARCHITECTURE.md`, `## Documented deviations`. The dispositions are written in
full in `RESULTS.md`.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2027-01-01/`, made
  for this release.
- **Files reviewed:** that bundle covers the commits since the one before it and checked
  `modules/TestData.lua`; it takes the rest of its inventory from the earlier bundles. Test-mode data:
  `modules/TestData.lua`, `modules/TestDataForever.lua`, `modules/TestMode.lua`, `modules/Toast.lua`,
  `modules/WindowTabs.lua`, `core/SkinSetup.lua`, `settings/Editors.lua`, `settings/PageEditors.lua`.
  Simulator: `core/SimSetup.lua`, `core/VerdictSetup.lua`, `modules/Sim.lua`, `modules/SimEvents.lua`,
  `modules/SimPanel.lua`, `modules/SimPool.lua`, `modules/SimReport.lua`, `modules/SimRoster.lua`,
  `modules/SimScenario.lua`, `modules/SimWorld.lua`, `settings/SimVerbs.lua`. Suites:
  `tests/test_sample_names.lua`, `tests/test_test_mode.lua`, `tests/test_test_mode_data.lua`,
  `tests/test_sim_checkbox.lua`, `tests/test_sim_core.lua`, `tests/test_sim_e2e.lua`,
  `tests/test_sim_events.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_pool.lua`,
  `tests/test_sim_report.lua`, `tests/test_sim_scenario.lua`, `tests/test_verdict_setup.lua`,
  `tests/test_card_styles.lua`, `tests/test_real_name.lua`, `tests/test_toast.lua`.
- **Commits since `2.2.0-release` touching them:** 20 (non-merge)
- **Note:** the newest look found nothing to change. Two earlier looks in this same pre-release did refresh
  the data: 6e097df (`docs/test-sim/2026-12-30/`) and 91e7a19 (`docs/test-sim/2026-12-31/`). No P1 or P2 row
  is open. One P3 stays: C-1, the curated samples of the other kinds, which ship empty because each id has
  to be seen in the client first; the owner answered `leave` for this release.

## Actions

1. `modules/CompactGroup.lua` (1052) and `modules/Window.lua` (1099) reach their third accepted release run,
   so each is owed a peel or a tracked id (automated-tests-§4, anti-pattern #53). New here, and asked of the
   owner as `BAND:third-release-run`: add both to DRW-30's row. It does not hold the release.
2. `modules/Window.lua` still sits one line under the 1100-line pin in `tests/test_window_shell.lua`, so its
   next added line fails the suite. Carried.
3. `tests/test_feed.lua` (1385) is 15 lines from DRW-30's 1400-line trigger. Split it before it gains more
   cases. New here.
