# Analysis — 20261210-233342

- **Addon:** DropWatcher 1.1.0 → 2.0.0 (release run, `--release 2.0.0`)
- **Verdict:** green
- **Commit:** b0d3949 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261209-221018

## Headline

The 2.0.0 release run is green on all four suites, with 0 functions above CCN 15, `blindFiles` 0 and
`crashedFiles` 0 (`manifest.json`), so the release gate passed. Against the previous run one test case
was added and the code grew by 16 NLOC; nothing newly crossed a threshold. One watch-list entry,
`locales/enUS.lua`, is now on its third consecutive release run carried as Accepted and is owed a fix
or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-221018 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 269 files | [`lint.txt`](lint.txt) | unchanged (0/0, 269 files) |
| tests | pass | 2669 passed, 6 skipped, 0 failed, 2675 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +1 case (2674 → 2675), +1 passed |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 9 scenarios; bytes/iter identical in all nine |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +16 NLOC, +2 functions; averages unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 75418 |
| Functions | 9142 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 78.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted (`blindFiles` 0, `crashedFiles` 0). Every suite passed cleanly. The 6 skipped
cases are standing skips with reasons, not failures (`tests.txt`): five `golden me: forever:` cases
pinned to the Forever profile, where their client-gated module initializes (clients-§6), and one
diagnostics-contract case that applies only to an addon opting out of the default. The Forever
profile was run separately for the gate (`KA0S_KIT_CLIENT=forever`, no bundle): 2557 passed,
0 failed, 113 skipped, 2670 total.

## What moved

- **lint:** did not move: 0 warnings / 0 errors over 269 files.
- **tests:** 2674 → 2675 cases, 2668 → 2669 passed, skips steady at 6, 0 failed both runs. The
  commits between the two runs (`06eae08..b0d3949`) are re-vendors of LibKa0s v1.130.1 and v1.131.0,
  a perf capture record, README title work and the Interface 120107 bump. The added case is
  `Skin picker: a new profile's picker closed with no pick leaves the client's default skin`
  (`test-cases.md`); one README case was retitled for the H1 clients check.
- **perf:** the same 9 scenarios; `bytes/iter` and `notes/iter` are identical in every one
  (`perf.json`). `ms/iter` rose in most scenarios (for example `refreshCaptureOff` 0.11378 → 0.14889,
  `insightsCompute` 37.99 → 58.82) with no code on those paths changed between the runs and the
  allocation figures flat; the run shared the machine with other addons' release runs (the complexity
  suite alone took 23.5 s against 8.0 s last time, `manifest.json` `durationMs`), so this reads as host
  load, not a regression. Timings are for orientation only (`perf.txt`).
- **complexity:** NLOC 75402 → 75418, functions 9140 → 9142; avg NLOC 7.6, avg CCN 2.5, max CCN 15
  and avg tokens 78.1 all unchanged; warnings 0 both runs; band files 12 both runs, 0 over the cap.

Against the previous release run (`20261025-153954`, 1.1.0): tests 1713 → 2675 cases, NLOC
51201 → 75418, functions 6214 → 9142, files 194 → 269, with avg CCN 2.5 and max CCN 15 unchanged.
The addon grew by about half through the Forever port and its follow-ups without getting denser.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1070 | Accepted at 1.0.0, 1.1.0 and 2.0.0: third consecutive release run, owed a fix or a tracked deviation ID (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/History.lua` | 1001 | Crossed since 1.1.0; Accepted at one line over, peel the purge flow before 1100 |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1246 | Crossed since 1.1.0; peel next, Forever sample tables into their own file before 1250 |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1194 | Crossed at 1.1.0; move the Trade cell composers out before 1250 |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1178 | Crossed at 1.1.0; Accepted for the second release run, split painting and tones before 1250 |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1222 | Crossed since 1.1.0; Accepted, split by receipt source before 1350 |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1273 | Crossed since 1.1.0; Accepted, split side card from panel shell |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1034 | Crossed since 1.1.0; Accepted, split by settings page before 1350 |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1228 | Crossed since 1.1.0; Accepted, split by settings page |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | Crossed at 1.1.0; Accepted for the second release run, split by surface |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1298 | Accepted at 1.1.0 and 2.0.0; split by surface before 1400 |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | Crossed since 1.1.0; Accepted, next API family goes into its own file |

Nothing newly crossed since the previous run: the twelve band files are the same twelve, and every
disposition is in `RESULTS.md`.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** 28 files.
  Test-mode data: `core/SkinSetup.lua`, `modules/TestMode.lua`, `modules/WindowTabs.lua`,
  `settings/Editors.lua`, `modules/TestData.lua`.
  Simulator: `core/SimSetup.lua`, `core/VerdictSetup.lua`, `modules/Sim.lua`, `modules/SimEvents.lua`,
  `modules/SimPanel.lua`, `modules/SimPool.lua`, `modules/SimReport.lua`, `modules/SimRoster.lua`,
  `modules/SimScenario.lua`, `modules/SimWorld.lua`, `settings/SimVerbs.lua`.
  Suites: `tests/test_sample_names.lua`, `tests/test_test_mode.lua`, `tests/test_test_mode_data.lua`,
  `tests/test_sim_checkbox.lua`, `tests/test_sim_core.lua`, `tests/test_sim_e2e.lua`,
  `tests/test_sim_events.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_pool.lua`,
  `tests/test_sim_report.lua`, `tests/test_sim_scenario.lua`, `tests/test_verdict_setup.lua`.
- **Commits since the previous release touching them:** 115 (since `1.1.0-release`), against 352
  commits touching `core/`, `modules/` or `settings/` in the same span.
- **Note:** refreshed by the 2026-12-09 test and sim mode pass (`docs/test-sim/2026-12-09/`). Its fix
  commits that touched the files above: `f3edb47` (TS-2, the sim step panel stays up until stopped),
  `d98bc08` (TS-3, test mode's sixth boss drops a lockbox, a container, a reagent and a catch-all),
  `89f0c7b` (TS-4, a whole simulated session leaves the saved tables byte-identical) and `c9e3046`
  (TS-5, Reset all settings ends test mode). The pass's other commits, `a401f23` (TS-1, the SIM strip
  on a simulated toast, in `modules/Toast.lua`) and `e2019d4` (TS-6, docs), touched none of the listed
  files.

## Actions

1. `locales/enUS.lua`: carried as Accepted across three consecutive release runs (1.0.0, 1.1.0,
   2.0.0). Split it by surface, or record a tracked deviation with an ID in `docs/ARCHITECTURE.md`'s
   `## Documented deviations` (anti-pattern #53). New here.
2. `modules/TestData.lua` (1246) is 4 lines under its own 1250 peel line: move the Forever sample
   tables into their own data file before the next feature lands in it. Already ruled in `RESULTS.md`.
