# Analysis — 20261129-013617

- **Addon:** DropWatcher 1.1.0
- **Verdict:** green
- **Commit:** d2ae01b (feat/2026-11-28-audit-review)
- **Previous run:** 20261129-002956

## Headline

All four suites pass on a clean tree at `d2ae01b`, and the headless suite also passes under the Forever kit profile with 0 failed. This is the close-out run of the 2026-11-28 audit and review fixes (plan task D1, re-run). It replaces `20261129-002956` as the current record. That bundle measured `39942db` plus the staged, uncommitted work of B1, B3 and C1 (`dirty`), so its figures belonged to no commit. That work has now landed as `68f2eb8` (B1), `77567f7` (B3) and `e938c31` (C1). This run measured the same code at a commit, and no figure moved except the perf timings. Nothing needs acting on now.

## Suites

Every row links its artifact, so a reader can get from a figure to the evidence in one click. A
skipped suite links nothing — there is no artifact — and says what was not measured.

| Suite | Status | Result | Artifact | Moved since 20261129-002956 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 266 files | [`lint.txt`](lint.txt) | unchanged |
| tests (Retail profile) | pass | 2609 passed, 6 skipped, 0 failed, 2615 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| tests (Forever profile, `KA0S_KIT_CLIENT=forever`, no bundle) | pass | 2497 passed, 113 skipped, 0 failed, 2610 total | console of `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle` (bounded) at `d2ae01b`, run `20261129-013911`. The second profile writes no bundle artifact | unchanged |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | every bytes/iter figure unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged: `complexity.txt` matches the previous bundle's line for line |

The six Retail skips are the same as the previous run's ([`tests.txt`](tests.txt)). One is the kit's diagnostics opt-out case, which does not apply to this addon. The other five are the `golden me: forever:` cases of `test_verdict_golden`, each pinned to the Forever profile (`clients-§6`, plan task B5). The 113 Forever skips are the Retail-only cases. Skips count in the total and never in passed.

**Complexity is reported in full**, from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of [`complexity.txt`](complexity.txt):

| Metric | Value |
|---|---|
| Total NLOC | 74100 |
| Functions | 8976 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 78.2 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 10 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both 0. Against the last clean run, `20261116-102800`, totals fell (NLOC 76362 → 74100, functions 9196 → 8976) because code left the addon with the Item Search split and B5's dropped kernel half. The averages held (avg NLOC 7.6, avg CCN 2.5).

**perf.** Every bytes/iter figure matches the previous run ([`perf.json`](perf.json)): the refresh pair 11120, the compact pair 6768, `showDecisionStoodDown` 0, the parse pair 664, `insightsCompute` 4957904, `rollsPanelRaid` 79392. Timings are not compared across runs (`perf.txt`'s own footer). Perf records and does not gate.

## What moved

- **lint**: 0/0 over 266 files, unchanged ([`lint.txt`](lint.txt) matches the previous bundle's).
- **tests**: Retail 2615 and Forever 2610, unchanged, 0 failed on both. [`test-cases.md`](test-cases.md) matches the previous bundle's and `docs/test-cases.md` at HEAD. The previous run's cases came from the staged B1, B3 and C1 work. This run counts the same cases at their commits.
- **perf**: bytes/iter unchanged on all nine scenarios. Only the timings differ, and they are never compared across runs.
- **complexity**: [`complexity.txt`](complexity.txt) matches the previous bundle's line for line. Max CCN 15, 0 warnings, 10 band files, 0 over the cap.

Between the two runs the tree moved by commits only: B1, B3 and C1 landed the code the previous run measured staged, the ledger rows were set, and `docs/testing.md` gained the new cases' descriptions (`d2ae01b`). No Lua changed beyond what the previous run had already measured.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** No file newly crossed. The ten entries are in `RESULTS.md` with their dispositions. This run ruled again on `tests/test_window_shell.lua` (1298) and `tests/wow_mock.lua` (1090), the two band test files the 2026-11-28 audit (DRW-19) found with a stale ruling, and on `tests/test_feed.lua` (1207, grown since `20261116-102800`). All three stay **Accepted**, with the triggers their cells name, now cited to this clean run. Six files have left the band since `20261116-102800`. A file under 1000 has no row in the generated table, so their rulings stand here. Each was checked against this run's line counts:

| Band | File | LOC | Disposition |
|---|---|---|---|
| left the band (< 1000) | `core/Compat.lua` | 748 (1050 at `20261116-102800`) | **Closed**: the reads that duplicated LibKa0s-Verdict-1.0's went with LibKa0s#111 (`4514c64`). Its old "split before 1250" condition no longer applies. |
| left the band (< 1000) | `modules/Window.lua` | 977 (1054 at `20261116-102800`) | **Closed**, on notice: 23 lines under the band, after the tooltips moved onto LibKa0s-Tooltip-1.0's placers (AD-92-DW, `fc45884`). The RX-27 rule still holds: peel the next surface out before it passes 1100. |
| left the band (< 1000) | `modules/LootFeed.lua` | 706 (1099 at `20261116-102800`, 1113 at the audit) | **Closed** by C1 (`e938c31`, DRW-19): the judge went to `modules/FeedJudge.lua` (238) and the re-judge path to `modules/FeedRejudge.lua` (281). A `test_feed` case pins all three files under the 1100-line split point. |
| left the band (< 1000) | `tests/test_test_mode.lua` | 712 (1304 at `20261116-102800`, 1445 at the audit) | **Closed** by C2 (`879b721`, DRW-19): its sample-data cases went to `tests/test_test_mode_data.lua` (782), and the live surfaces stayed. |
| left the band (< 1000) | `tests/test_compat.lua` | 869 (1098 at `20261116-102800`) | **Closed**: the cases of the deleted duplicate reads went with them (`4514c64`). |
| left the band (< 1000) | `tests/test_evaluate.lua` | gone (1099 at `20261116-102800`) | **Closed**: the file went with the Item Search split. The verdict kernel's cases live in LibKa0s. |

No **Accepted** entry has been carried across three consecutive release runs. Only the 1.1.0 release run has carried the band entries so far, so anti-pattern #53 is not met (as the 2026-11-28 audit found under DRW-19). `modules/TestData.lua`, at 1222, is 28 lines short of its own **Peel next** trigger of 1250.

## Actions

1. `modules/TestData.lua` (1222): move the Forever sample tables into their own data file before the next addition takes it past 1250. This is its existing **Peel next** disposition, not new.
