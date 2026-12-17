# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261217-223427`](20261217-223427/) | `4e78326` | clean | 2.0.0 → 2.1.0 | 0/0 | 277 | 2763/6/2769 | pass | 78150 | 9453 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261210-233342`](20261210-233342/) | `b0d3949` | clean | 1.1.0 → 2.0.0 | 0/0 | 269 | 2669/6/2675 | pass | 75418 | 9142 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261209-221018`](20261209-221018/) | `06eae08` | clean | 1.1.0 | 0/0 | 269 | 2668/6/2674 | pass | 75402 | 9140 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261209-203059`](20261209-203059/) | `8e8abaa` | clean | 1.1.0 | 0/0 | 269 | 2666/6/2672 | pass | 75368 | 9130 | 7.6 | 2.5 | 16 | 2 | **green** |
| [`20261129-013617`](20261129-013617/) | `d2ae01b` | clean | 1.1.0 | 0/0 | 266 | 2609/6/2615 | pass | 74100 | 8976 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261129-002956`](20261129-002956/) | `39942db` | **dirty** | 1.1.0 | 0/0 | 266 | 2609/6/2615 | pass | 74100 | 8976 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261116-102800`](20261116-102800/) | `c03cddd` | clean | 1.1.0 | 0/0 | 265 | 2598/1/2599 | pass | 76362 | 9196 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261116-102122`](20261116-102122/) | `add159d` | clean | 1.1.0 | 0/0 | 265 | 2598/1/2599 | pass | 76356 | 9194 | 7.6 | 2.5 | 16 | 1 | **green** |
| [`20261115-200343`](20261115-200343/) | `ee7cadd` | clean | 1.1.0 | 0/0 | 264 | 2563/1/2564 | pass | 75596 | 9093 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261115-183637`](20261115-183637/) | `fa8cf5a` | clean | 1.1.0 | 0/0 | 264 | 2559/1/2560 | pass | 75518 | 9082 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261115-161114`](20261115-161114/) | `31873cb` | clean | 1.1.0 | 0/0 | 264 | 2559/1/2560 | pass | 75691 | 9081 | 7.7 | 2.5 | 15 | 0 | **green** |
| [`20261115-064052`](20261115-064052/) | `20c6364` | clean | 1.1.0 | 0/0 | 264 | 2541/1/2542 | pass | 75106 | 9017 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261114-194343`](20261114-194343/) | `2118228` | clean | 1.1.0 | 0/0 | 261 | 2486/1/2487 | pass | 73241 | 8802 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261114-191609`](20261114-191609/) | `fe183b3` | clean | 1.1.0 | 0/0 | 261 | 2486/1/2487 | fail | 73237 | 8801 | 7.6 | 2.5 | 16 | 1 | **amber** |
| [`20261114-001058`](20261114-001058/) | `912a109` | clean | 1.1.0 | 0/0 | 259 | 2414/1/2415 | pass | 71503 | 8601 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261105-100457`](20261105-100457/) | `fcc2815` | clean | 1.1.0 | 0/0 | 241 | 2215/1/2216 | pass | 63279 | 7785 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261104-042156`](20261104-042156/) | `5add81d` | clean | 1.1.0 | 0/0 | 213 | 1960/1/1961 | pass | 56014 | 6986 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261101-203422`](20261101-203422/) | `6074774` | clean | 1.1.0 | 0/0 | 210 | 1927/1/1928 | pass | 55305 | 6869 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261101-150352`](20261101-150352/) | `a2a1dbf` | clean | 1.1.0 | 0/0 | 210 | 1877/1/1878 | pass | 55132 | 6802 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261101-025807`](20261101-025807/) | `18ddf3c` | clean | 1.1.0 | 0/0 | 208 | 1849/1/1850 | pass | 54464 | 6714 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261101-001631`](20261101-001631/) | `ec6b6c5` | clean | 1.1.0 | 0/0 | 208 | 1849/1/1850 | pass | 54463 | 6714 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261031-213421`](20261031-213421/) | `091e1b8` | clean | 1.1.0 | 0/0 | 208 | 1845/1/1846 | pass | 54377 | 6706 | 7.4 | 2.4 | 15 | 0 | **green** |
| [`20261031-202124`](20261031-202124/) | `f799d32` | clean | 1.1.0 | 0/0 | 206 | 1844/1/1845 | fail | 54383 | 6712 | 7.4 | 2.4 | 15 | 0 | **amber** |
| [`20261025-153954`](20261025-153954/) | `343370a` | clean | 1.0.0 → 1.1.0 | 0/0 | 194 | 1712/1/1713 | pass | 51201 | 6214 | 7.5 | 2.5 | 15 | 0 | **green** |
| [`20261025-152417`](20261025-152417/) | `21ba4a4` | clean | 1.0.0 → 1.1.0 | 0/0 | 194 | 1712/1/1713 | pass | 51159 | 6201 | 7.5 | 2.5 | 23 | 7 | **green** |
| [`20261017-012204`](20261017-012204/) | `80df719` | clean | 0.1.0 → 1.0.0 | 0/0 | 178 | 1480/1/1481 | pass | 45215 | 5611 | 7.4 | 2.5 | 14 | 0 | **green** |
| [`20261017-011710`](20261017-011710/) | `05b777c` | clean | 0.1.0 → 1.0.0 | 0/0 | 178 | 1480/1/1481 | pass | 45208 | 5609 | 7.4 | 2.5 | 19 | 1 | **green** |
| [`20261015-001310`](20261015-001310/) | `0109f2a` | clean | 0.1.0 | 0/0 | 170 | 1422/1/1423 | pass | 42998 | 5377 | 7.3 | 2.4 | 14 | 0 | **green** |
| [`20261014-231415`](20261014-231415/) | `fb8128c` | clean | 0.1.0 | 0/0 | 170 | 1417/1/1418 | pass | 42869 | 5359 | 7.3 | 2.4 | 14 | 0 | **green** |
| [`20261014-133254`](20261014-133254/) | `5996818` | clean | 0.1.0 | 0/0 | 169 | 1399/1/1400 | pass | 41539 | 5304 | 7.3 | 2.4 | 14 | 0 | **green** |
| [`20261014-124905`](20261014-124905/) | `d34072e` | clean | 0.1.0 | 0/0 | 169 | 1399/1/1400 | pass | 41520 | 5304 | 7.3 | 2.4 | 14 | 0 | **green** |
| [`20261013-200128`](20261013-200128/) | `98688dc` | clean | 0.1.0 | 0/0 | 169 | 1397/1/1398 | pass | 41508 | 5303 | 7.3 | 2.4 | 14 | 0 | **green** |
| [`20261013-160309`](20261013-160309/) | `453bab1` | clean | 0.1.0 | 0/0 | 168 | 1366/1/1367 | pass | 40379 | 5201 | 7.2 | 2.4 | 14 | 0 | **green** |
| [`20261013-141937`](20261013-141937/) | `d2c4e7a` | clean | 0.1.0 | 0/0 | 164 | 1335/1/1336 | pass | 39524 | 5106 | 7.2 | 2.4 | 13 | 0 | **green** |
| [`20261013-104522`](20261013-104522/) | `189a13d` | clean | 0.1.0 | 0/0 | 161 | 1333/1/1334 | pass | 39660 | 5143 | 7.2 | 2.4 | 13 | 0 | **green** |
| [`20261011-230412`](20261011-230412/) | `7b77749` | clean | 0.1.0 | 0/0 | 161 | 1321/1/1322 | pass | 39401 | 5110 | 7.2 | 2.4 | 13 | 0 | **green** |
| [`20261011-211521`](20261011-211521/) | `0bca5ca` | clean | 0.1.0 | 0/0 | 148 | 1196/1/1197 | pass | 35560 | 4635 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-204356`](20261011-204356/) | `c6b3161` | clean | 0.1.0 | 0/0 | 146 | 1175/1/1176 | pass | 35025 | 4563 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-192657`](20261011-192657/) | `8fcfe45` | clean | 0.1.0 | 0/0 | 142 | 1150/1/1151 | pass | 34430 | 4487 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-184145`](20261011-184145/) | `2176e48` | clean | 0.1.0 | 0/0 | 141 | 1131/1/1132 | pass | 33900 | 4423 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-142452`](20261011-142452/) | `51d7065` | clean | 0.1.0 | 0/0 | 133 | 1065/1/1066 | pass | 31928 | 4162 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-132717`](20261011-132717/) | `8257eea` | clean | 0.1.0 | 0/0 | 130 | 1031/1/1032 | pass | 30605 | 4008 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-115548`](20261011-115548/) | `394af4f` | clean | 0.1.0 | 0/0 | 125 | 984/1/985 | pass | 29037 | 3808 | 7.1 | 2.4 | 13 | 0 | **green** |
| [`20261011-091808`](20261011-091808/) | `eb7aafb` | clean | 0.1.0 | 0/0 | 109 | 886/1/887 | pass | 25529 | 3369 | 7.0 | 2.4 | 13 | 0 | **green** |
| [`20261010-232937`](20261010-232937/) | `43d3792` | clean | 0.1.0 → 0.1.0 | 0/0 | 39 | 137/1/138 | pass | 2829 | 533 | 4.3 | 2.0 | 10 | 0 | **green** |

## Test suite

**2769 cases** — 2763 passed, 0 failed, 6 skipped. The generated inventory
[`20261217-223427/test-cases.md`](20261217-223427/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2675 → 2769** since the previous run.

**6 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 277 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**9 scenarios** from `tests/perf.lua`; the measurements are in
[`20261217-223427/perf.json`](20261217-223427/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `refreshCaptureOff` | 1000 | 0.14916 | 0.00 | 11216.0 |
| `refreshCaptureOn` | 1000 | 0.16239 | 1.00 | 11216.0 |
| `refreshCompactCaptureOff` | 1000 | 0.15092 | 0.00 | 6864.0 |
| `refreshCompactCaptureOn` | 1000 | 0.13870 | 1.00 | 6864.0 |
| `showDecisionStoodDown` | 1000 | 0.00061 | 0.00 | 0.0 |
| `parseCaptureOff` | 1000 | 0.02145 | 0.00 | 664.0 |
| `parseCaptureOn` | 1000 | 0.01538 | 1.00 | 664.0 |
| `insightsCompute` | 20 | 33.08395 | 0.00 | 4957904.0 |
| `rollsPanelRaid` | 200 | 1.36431 | 0.00 | 79488.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261217-223427`](20261217-223427/) — **this run's measurement, not its diff.** Max CCN **15** across 9453
functions, **0** of them warned on; 14 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1076 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** In the band at every release run (1.0.0 1329, 1.1.0 1317, 2.0.0 1070, 2.1.0 1076): fourth consecutive release run carried as Accepted, already owed at 2.0.0 and still neither split nor tracked. A flat key table with no control flow; its length is the string count. Fix: split by surface. |
| 1000–1500 (on notice) | `modules/CompactGroup.lua` | 1024 | **Newly crossed** (903 at 2.0.0, 1024 at 2.1.0), from DW-9's card styles (`Metrics`, `PlaceHalves`, `PaintOptional`, the preview card) and DW-23's fit. **Accepted**, first release run in the band. Peel seam: the settings preview card (`NewPreviewCard` / `PaintPreviewCard`) into its own file before it passes 1100. |
| 1000–1500 (on notice) | `modules/History.lua` | 1001 | **Accepted**, second consecutive release run in the band (1001 at 2.0.0 and at 2.1.0, unchanged): one line over since the Purge history row (`3582b57`) and LG's combat refusal (`f72e8d0`). Owed a peel or a tracked id if it is still in the band at the next release. Peel the purge flow into its own file before it passes 1100. |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1249 | **Peel next**, second consecutive release run in the band (1246 at 2.0.0, 1249 at 2.1.0): one line under the 1250 line this disposition set. Move the Forever sample tables into their own data file before anything else lands here; owed a peel or a tracked id if it is still in the band at the next release. |
| 1000–1500 (on notice) | `modules/Window.lua` | 1099 | **Newly crossed** (977 at 2.0.0, 1099 at 2.1.0), from MIN-DW's fold, FF-2's fader routes, FF-3's marker, DW-23's fit and R8B-GRIP. **Accepted**, first release run in the band, at the limit: `tests/test_window_shell.lua` pins it under 1100 lines, so the next line added fails the suite. Peel the fold and fade wiring (`foldMarker`, `makeResizable`) into a sibling before the next feature lands. |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1198 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** In the band at three consecutive release runs (1.1.0 1167, 2.0.0 1194, 2.1.0 1198) under a move-before-1250 disposition that was never carried out. Fix: move the Trade cell's composers (`TradeShort`, `TradeText`, `TradeRows`) into their own file, or track it. |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1209 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Accepted at 1.1.0 (1118), 2.0.0 (1178) and 2.1.0 (1209), the third consecutive release run. Fix: split the action buttons' painting and tones out before it passes 1250. |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1222 | **Accepted**, second consecutive release run in the band (1222 at 2.0.0 and at 2.1.0, unchanged): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split it by receipt source before it passes 1350. |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1303 | **Accepted**, second consecutive release run in the band (1273 at 2.0.0, 1303 at 2.1.0, +30 from FF-2's fade case): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split the side card's cases from the panel shell's. |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1047 | **Accepted**, second consecutive release run in the band (1034 at 2.0.0, 1047 at 2.1.0): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split it by settings page before it passes 1350. |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1231 | **Accepted**, second consecutive release run in the band (1228 at 2.0.0, 1231 at 2.1.0): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split it by settings page before it nears the 1500 cap. |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Accepted at 1.1.0 (1040), 2.0.0 (1113) and 2.1.0 (1113, unchanged), the third consecutive release run. Fix: split it by surface. |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1307 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Accepted at 1.1.0 (1031), 2.0.0 (1298) and 2.1.0 (1307), the third consecutive release run (audit 2026-11-28 DRW-19 names it, without a deviation ID). Fix: split it by surface, the filter bar's cases into their own file first, before it passes 1400. |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | **Accepted**, second consecutive release run in the band (1095 at 2.0.0 and at 2.1.0, unchanged): the shared headless mock, flat stubs with little control flow. Owed a peel or a tracked id if it is still in the band at the next release. The next API family goes into a file of its own, as `tests/wow_mock_collect.lua` and `tests/wow_mock_loot.lua` did. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

