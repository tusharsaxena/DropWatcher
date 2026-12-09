# Analysis — 20261209-203059

- **Addon:** DropWatcher 1.1.0
- **Verdict:** green
- **Commit:** 8e8abaa (feat/2026-12-09-addon-polish)
- **Previous run:** 20261129-013617

## Headline

All four suites pass on a clean tree at `8e8abaa`. The headless suite also passes under the Forever kit profile, with 0 failed. This run is 63 commits past the previous record (`d2ae01b`): the DW-1 to DW-8 send fixes, the TS test-mode work, the 2026-12-09 settings rework, LG and the re-vendor to LibKa0s v1.130.0. Tests grew by 57 cases on each profile, and two functions now score CCN 16 (`NS.PostTradeables` and one `test_test_mode_data` case). Neither gates this run or a commit, but both block the next tag, so each carries a **Peel next** ruling below. This is not a release run.

## Suites

Every row links its artifact, so a reader can get from a figure to the evidence in one click. A
skipped suite links nothing — there is no artifact — and says what was not measured.

| Suite | Status | Result | Artifact | Moved since 20261129-013617 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 269 files | [`lint.txt`](lint.txt) | files 266 → 269 (`tests/test_confirm_combat.lua`, `tests/test_flush_notes.lua`, `tests/test_run_isolated.lua` added), still 0/0 |
| tests (Retail profile) | pass | 2666 passed, 6 skipped, 0 failed, 2672 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2615 → 2672 (+57), skips unchanged at 6 |
| tests (Forever profile, `KA0S_KIT_CLIENT=forever`, no bundle) | pass | 2554 passed, 113 skipped, 0 failed, 2667 total | console of `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle` (bounded) at `8e8abaa`, run `20261209-203328`. The second profile writes no bundle artifact | total 2610 → 2667 (+57), skips unchanged at 113 |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | every bytes/iter figure unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | max CCN 15 → 16, warnings 0 → 2, band files 10 → 12 |

The six Retail skips are the same kinds as the previous run's ([`tests.txt`](tests.txt)): five `golden me: forever:` cases of `test_verdict_golden`, each pinned to the Forever profile (`clients-§6`), and the kit's diagnostics opt-out case, which does not apply to this addon because it keeps the default. The 113 Forever skips are the Retail-only cases. Skips count in the total and never in passed.

**Complexity is reported in full**, from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of [`complexity.txt`](complexity.txt):

| Metric | Value |
|---|---|
| Total NLOC | 75368 |
| Functions | 9130 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.5 |
| Max CCN | 16 |
| Avg tokens / function | 78.2 |
| Warnings (CCN > 15) | 2 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both 0. Totals rose with the addon (NLOC 74100 → 75368, functions 8976 → 9130), and the averages held (avg NLOC 7.6, avg CCN 2.5, avg tokens 78.2). So the code grew without getting denser on average. The two warnings are local:

- `NS.PostTradeables` (`core/DropWatcher.lua`, lines 605-649 in [`complexity.txt`](complexity.txt)) went from CCN 12 / NLOC 35 to CCN 16 / NLOC 44. DW-6 (`9e02631`) added the paced send loop and the single failure report. The added branches are guards and reporting (sent/queued/failed, then posted-none vs posted-some), not tangled control flow.
- The `(anonymous)` case at lines 319-359 of `tests/test_test_mode_data.lua` went from CCN 14 to 16 when TS-3 (`d98bc08`) added the stand-in carve-out. The score comes from assertion branching and `and`/`or` in expected values.

Complexity records and does not gate the run or a commit. The tag does gate on zero functions above CCN 15 (`automated-tests-§3`), so both functions must come down before the next release.

**perf.** Every bytes/iter figure matches the previous run ([`perf.json`](perf.json)): the refresh pair 11120, the compact pair 6768, `showDecisionStoodDown` 0, the parse pair 664, `insightsCompute` 4957904, `rollsPanelRaid` 79392. Timings are not compared across runs (`perf.txt`'s own footer). Perf records and does not gate the run or a commit.

## What moved

- **lint**: 0/0, now over 269 files (266 before). The three new files are the test suites listed above ([`lint.txt`](lint.txt)).
- **tests**: Retail 2615 → 2672 and Forever 2610 → 2667, 0 failed on both. Skips held at 6 and 113. [`test-cases.md`](test-cases.md) matches `docs/test-cases.md` at HEAD, and the README badge (2666/2666) matches the Retail passed count.
- **perf**: bytes/iter unchanged on all nine scenarios. Only the timings differ, and they are never compared across runs.
- **complexity**: max CCN 15 → 16, warnings 0 → 2 (both newly crossed, above). Band files 10 → 12: `modules/History.lua` (989 → 1001) and `tests/test_schema_rows.lua` (979 → 1034) crossed in. `modules/TestData.lua` grew 1222 → 1246 and is now 4 lines short of its own **Peel next** trigger of 1250. Nothing is over the 1500 cap.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `NS.PostTradeables` | 16 | `core/DropWatcher.lua` | **Newly crossed** (12 at the previous run). **Peel next**: lift the `if why then` report tail into a local helper before the next release. |
| `(anonymous)` | 16 | `tests/test_test_mode_data.lua` | **Newly crossed** (14 at the previous run). **Peel next**: move the placeholder loop's per-group asserts into a local helper before the next release. |

**Files by `layout-§1` band.** Two files newly crossed. The full table, with all twelve entries and their dispositions, is in `RESULTS.md`. The new rows:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/History.lua` | 1001 | **Newly crossed** (989). **Accepted** at one line over; peel the purge flow into its own file before it passes 1100. |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1034 | **Newly crossed** (979). **Accepted**: a suite file that grows with its cases; split it by settings page before it passes 1350. |

No **Accepted** entry has been carried across three consecutive release runs. There has been no release run since the 1.1.0 run of 2026-10-25, so anti-pattern #53 is not met.

## Actions

1. `core/DropWatcher.lua` `NS.PostTradeables` (CCN 16): lift the failure-report tail into a helper. This is new here, and it blocks the next tag.
2. `tests/test_test_mode_data.lua` lines 319-359 (CCN 16): move the per-group asserts into a helper. This is new here, and it blocks the next tag.
3. `modules/TestData.lua` (1246): move the Forever sample tables into their own data file before the next addition takes it past 1250. This is its existing **Peel next** disposition, not new.
