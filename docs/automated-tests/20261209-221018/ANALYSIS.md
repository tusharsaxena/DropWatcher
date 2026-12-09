# Analysis — 20261209-221018

- **Addon:** DropWatcher 1.1.0
- **Verdict:** green
- **Commit:** 06eae08 (feat/2026-12-09-addon-polish)
- **Previous run:** 20261209-203059

## Headline

All four suites pass on a clean tree at `06eae08`, and complexity reports **0 warnings at max CCN 15** ([`manifest.json`](manifest.json)). That clears the two CCN 16 functions that blocked the next tag at the previous run. The headless suite also passes under the Forever kit profile with 0 failed. This run is labeled `release-gate` and is **not** a release record: `release` is `null`, no version was bumped, and the release gate itself is still `/dev-copilot:bump-version`'s to evaluate from this manifest. Read against that gate, every suite passes and `suites.complexity.warnings` is 0 with `blindFiles` and `crashedFiles` both 0.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-203059 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 269 files | [`lint.txt`](lint.txt) | unchanged (269 files, 0/0) |
| tests (Retail profile) | pass | 2668 passed, 6 skipped, 0 failed, 2674 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2672 → 2674 (+2), skips unchanged at 6 |
| tests (Forever profile, `KA0S_KIT_CLIENT=forever`, no bundle) | pass | 2556 passed, 113 skipped, 0 failed, 2669 total | console of `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle` (bounded) at `06eae08`, run `20261209-221333`. The second profile writes no bundle artifact | total 2667 → 2669 (+2), skips unchanged at 113 |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | every bytes/iter figure unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | max CCN 16 → 15, warnings 2 → 0 |

The six Retail skips are the same as the previous run's ([`tests.txt`](tests.txt)): five `golden me: forever:` cases of `test_verdict_golden`, pinned to the Forever profile (`clients-§6`), and the kit's diagnostics opt-out case, which does not apply because this addon keeps the default. The 113 Forever skips are the Retail-only cases. Skips count in the total and never in passed.

| Metric | Value |
|---|---|
| Total NLOC | 75402 |
| Functions | 9140 |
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

The run is sighted: `blindFiles` and `crashedFiles` are both 0 ([`manifest.json`](manifest.json)). NLOC rose 75368 → 75402 and functions 9130 → 9140, the RG commit's (`06eae08`) four helpers, its two test cases and the four stubs inside them. Avg tokens per function dropped 78.2 → 78.1, and avg NLOC and avg CCN held at 7.6 and 2.5. So the split spread the same logic over more, smaller functions without making anything denser.

- `NS.PostTradeables` (`core/DropWatcher.lua`) was CCN 16. Its paced send loop moved into `sendPostLines` and its one-line failure report into `reportPostFailure`. Two new cases in `tests/test_offer_panel.lua` pin the two report paths no case reached before (a failure after the first line, and a failure on the first line). Both passed on the unsplit code before the split.
- The `each group is one real place` case in `tests/test_test_mode_data.lua` was CCN 16. Its per-placeholder and per-history-group asserts moved into `assertPlaceholderPlace` and `assertHistoryGroupPlace`, with the assertions unchanged.

No function in [`complexity.txt`](complexity.txt) is above CCN 15. Complexity records and does not gate the run or a commit. The tag does gate on it (`automated-tests-§3`), and at this run that condition holds.

**perf.** Every bytes/iter figure matches the previous run ([`perf.json`](perf.json)): the refresh pair 11120, the compact pair 6768, `showDecisionStoodDown` 0, the parse pair 664, `insightsCompute` 4957904, `rollsPanelRaid` 79392. The ms/iter figures are higher than the previous run's across the board. That is the host: this run queued for a bounded-run slot behind other repos' suites, and tests took 166293 ms against 126356 ms. Timings are for orientation only (`perf.txt`'s own footer), so this run does not read the rise as a regression. Neither touched code path is in a perf scenario. Perf records and does not gate the run or a commit, but it does gate the tag, and it passes.

## What moved

- **lint**: unchanged, 0/0 over 269 files.
- **tests**: +2 on each profile, the two `handlers: a post ...` characterization cases in `tests/test_offer_panel.lua`. Skips unchanged.
- **perf**: bytes/iter unchanged in all 9 scenarios; timings not compared.
- **complexity**: max CCN 16 → 15, warnings 2 → 0, NLOC +34, functions +10, avg tokens 78.2 → 78.1. Band files unchanged at 12 with the same members. `modules/TestData.lua` still sits at 1246, 4 lines under its own **Peel next** trigger of 1250. Nothing is over the 1500 cap.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1070 | Carried forward: **Accepted**, a flat key table with no control flow. |
| 1000–1500 (on notice) | `modules/History.lua` | 1001 | Carried forward: **Accepted** at one line over; peel the purge flow out before it passes 1100. |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1246 | Carried forward: **Peel next**, move the Forever sample tables into their own data file before it passes 1250. |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1194 | Carried forward: move the Trade cell's composers into their own file before it passes 1250. |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1178 | Carried forward: **Accepted** for 1.1.0; split the action buttons' painting and tones out before it passes 1250. |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1222 | Carried forward: **Accepted**, split by receipt source before it passes 1350. |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1273 | Carried forward: **Accepted**, split the side card's cases from the panel shell's before it nears the cap. |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1034 | Carried forward: **Accepted**, split by settings page before it passes 1350. |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1228 | Carried forward: **Accepted**, split by settings page before it nears the cap. |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | Carried forward: **Accepted**, split by surface before it nears the cap. |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1298 | Carried forward: **Accepted**, split by surface before it passes 1400. |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | Carried forward: **Accepted**, the next API family goes into a file of its own. |

The full disposition text for each row is in `RESULTS.md`; every one was carried forward by the runner and none arrived blank.

## Actions

1. `modules/TestData.lua` (1246): move the Forever sample tables into their own data file before the next addition takes it past 1250. This is its existing **Peel next** disposition, not new, and it does not block a tag.

Nothing in this run blocks the release gate. The release record itself (`--release X.Y.Z`, with its `## Preview and simulation data` section) is produced by `/dev-copilot:bump-version` at the bump, which this run did not do.
