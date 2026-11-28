# Analysis — 20261129-002956

- **Addon:** DropWatcher 1.1.0
- **Verdict:** green
- **Commit:** 39942db (feat/2026-11-28-audit-review), dirty
- **Previous run:** 20261116-102800

## Headline

All four suites pass, and the headless suite also passes under the Forever kit profile with 0 failed. This is the close-out run of the 2026-11-28 audit and review fixes (plan task D1). It answers DRW-10 (the record was 233 commits behind HEAD) and DRW-19 (the watch list's band dispositions had drifted). The tree is **dirty**: the run measured `39942db` plus the staged, not yet committed work of plan tasks B1, B3 and C1 (the skin notice hold, the refusal wording, and the `modules/LootFeed.lua` split into `FeedJudge.lua` and `FeedRejudge.lua`), plus this task's two doc edits. The figures describe that tree, not `39942db` alone. Nothing needs acting on now. The band list fell 16 → 10: the four files the audit named have left it, and two more left with the Item Search split.

## Suites

Every row links its artifact, so a reader can get from a figure to the evidence in one click. A
skipped suite links nothing — there is no artifact — and says what was not measured.

| Suite | Status | Result | Artifact | Moved since 20261116-102800 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 266 files | [`lint.txt`](lint.txt) | files 265 → 266 |
| tests (Retail profile) | pass | 2609 passed, 6 skipped, 0 failed, 2615 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2599 → 2615, skipped 1 → 6 |
| tests (Forever profile, `KA0S_KIT_CLIENT=forever`, no bundle) | pass | 2497 passed, 113 skipped, 0 failed, 2610 total | console of `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) on the same tree. The second profile writes no bundle artifact | total 2598 → 2610, skipped 108 → 113 |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `insightsCompute` 4987024 → 4957904 bytes/iter; every other bytes figure unchanged |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 76362 → 74100, functions 9196 → 8976; max CCN 15 and 0 warnings, unchanged; band files 16 → 10 |

There are six Retail skips ([`tests.txt`](tests.txt)). One is the kit's diagnostics opt-out case, which does not apply to this addon, as before. The other five are new: the `golden me: forever:` cases of `test_verdict_golden`. Each is pinned to the Forever profile, where its client-gated module initializes (`clients-§6`, plan task B5). They are a declared skip on Retail, not a gap. The 113 Forever skips are the Retail-only cases, which the kit skips on that profile, including the Retail `golden me:` cases. Skips count in the total and never in passed.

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

The run is sighted: `blindFiles` and `crashedFiles` are both 0. Totals fell (NLOC −2262, functions −220) because code left the addon: the Item Search split (DropWatcher#19) and the golden suite's dropped kernel half (B5) took more than the 233 commits added. The averages held (avg NLOC 7.6, avg CCN 2.5), and avg tokens went 78.7 → 78.2. The addon got smaller without getting denser.

**perf.** The refresh pair (11120), compact pair (6768), `rollsPanelRaid` (79392), `parseCaptureOff`/`parseCaptureOn` (664) and `showDecisionStoodDown` (0) bytes/iter match the previous run. `insightsCompute` reads 4957904 ([`perf.json`](perf.json)). That is the figure every bundle before `20261116-102800` recorded, so that run's 4987024 did not hold. Timings are not compared across runs (`perf.txt`'s own footer). Perf records and does not gate.

## What moved

- **lint**: 0/0, now over 266 files (265 before): the C1 split added `modules/FeedJudge.lua` and `modules/FeedRejudge.lua`, C2 added `tests/test_test_mode_data.lua`, and files left with the Item Search split. The scope is unchanged: six excluded paths (`RESULTS.md` › Lint).
- **tests**: Retail 2599 → 2615 and Forever 2598 → 2610, 0 failed on both ([`test-cases.md`](test-cases.md)). The cases came with the 233 commits since `c03cddd`, this plan's B1 (+2 skin notice cases), B3 (+2 collect feed refusal cases), B4, B5 (the golden suite's view tests, with its 48 copied kernel cases dropped) and C1 (+1 feed module case).
- **perf**: `insightsCompute` 4987024 → 4957904 bytes/iter, back at its long-run figure. Every other bytes figure unchanged.
- **complexity**: max CCN 15 and 0 warnings, unchanged. Band files 16 → 10 and over-cap files 0, unchanged. Two band entries grew (`tests/test_feed.lua` 1078 → 1207, `tests/test_window_shell.lua` 1256 → 1298), as did `modules/TestData.lua` (1147 → 1222), `tests/test_rolls_panel.lua` (1236 → 1273), `modules/WindowGroup.lua` (1170 → 1177), `locales/enUS.lua` (1053 → 1061) and `tests/test_window_group.lua` (1108 → 1112). `tests/test_settings_pages.lua` fell 1214 → 1141. `modules/WindowCells.lua` (1194) and `tests/wow_mock.lua` (1090) did not move.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** No file newly crossed. The ten entries are in `RESULTS.md` with their dispositions. This run ruled again on three of them: `tests/test_window_shell.lua` and `tests/wow_mock.lua` (DRW-19 found both in the band with a stale ruling) and `tests/test_feed.lua` (grown 129 lines). The six that left the band are ruled here, since a file under 1000 has no row in the generated table:

| Band | File | LOC | Disposition |
|---|---|---|---|
| left the band (< 1000) | `core/Compat.lua` | 748 (1050 at the previous run) | **Closed**: the reads that duplicated LibKa0s-Verdict-1.0's went with LibKa0s#111 (`4514c64`, 309 lines out). Its old "split before 1250" condition no longer applies. |
| left the band (< 1000) | `modules/Window.lua` | 977 (1054 at the previous run) | **Closed**, on notice: 23 lines under the band, after the tooltips moved onto LibKa0s-Tooltip-1.0's placers (AD-92-DW, `fc45884`). The RX-27 rule still holds: peel the next surface out before it passes 1100. |
| left the band (< 1000) | `modules/LootFeed.lua` | 706 (1099 at the previous run, 1113 at the audit) | **Closed** by C1 (DRW-19): the judge went to `modules/FeedJudge.lua` (238) and the re-judge path to `modules/FeedRejudge.lua` (281), as its own disposition asked once it passed 1100. A `test_feed` case pins the split point. |
| left the band (< 1000) | `tests/test_test_mode.lua` | 712 (1304 at the previous run, 1445 at the audit) | **Closed** by C2 (DRW-19): its sample-data cases went to `tests/test_test_mode_data.lua` (782), and the live surfaces stayed. |
| left the band (< 1000) | `tests/test_compat.lua` | 869 (1098 at the previous run) | **Closed**: the cases of the deleted duplicate reads went with them (`4514c64`, 235 lines out). |
| left the band (< 1000) | `tests/test_evaluate.lua` | gone (1099 at the previous run) | **Closed**: the file went with the Item Search split. The verdict kernel's cases live in LibKa0s. |

No **Accepted** entry has been carried across three consecutive release runs. So far only the 1.1.0 release run has carried the band entries (anti-pattern #53 not met, as the 2026-11-28 audit found under DRW-19). `modules/TestData.lua`, at 1222, is 28 lines short of its own **Peel next** trigger of 1250.

## Actions

1. Commit or re-run plan tasks B1, B3 and C1. Their work is staged and uncommitted at `39942db`, and this bundle measured it. Until they land, the bundle's figures belong to no commit (the `dirty` cell).
2. `modules/TestData.lua` (1222): move the Forever sample tables into their own data file before the next addition takes it past 1250. This is its existing **Peel next** disposition, not new.
