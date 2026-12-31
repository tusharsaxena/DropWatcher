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
| [`20270101-032725`](20270101-032725/) | `c7e6e24` | clean | 2.2.0 → 2.3.0 | 0/0 | 286 | 2864/6/2870 | pass (budgets 82/82) | 82031 | 10028 | 7.6 | 2.5 | 15 | 0 | **green** |
| [`20261226-120846`](20261226-120846/) | `27a803b` | clean | 2.1.0 → 2.2.0 | 0/0 | 281 | 2809/6/2815 | pass (budgets 83/83) | 80415 | 9844 | 7.6 | 2.5 | 15 | 0 | **green** |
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

**2870 cases** — 2864 passed, 0 failed, 6 skipped. The generated inventory
[`20270101-032725/test-cases.md`](20270101-032725/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2815 → 2870** since the previous run.

**6 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 286 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**10 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-032725/perf.json`](20270101-032725/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `refreshCaptureOff` | 1000 | 0.10221 | 0.00 | 11600.0 |
| `refreshCaptureOn` | 1000 | 0.09792 | 1.00 | 11600.0 |
| `refreshCompactCaptureOff` | 1000 | 0.09680 | 0.00 | 7248.0 |
| `refreshCompactCaptureOn` | 1000 | 0.09108 | 1.00 | 7248.0 |
| `showDecisionStoodDown` | 1000 | 0.00095 | 0.00 | 0.0 |
| `parseCaptureOff` | 1000 | 0.01272 | 0.00 | 664.0 |
| `parseCaptureOn` | 1000 | 0.01268 | 1.00 | 664.0 |
| `insightsCompute` | 20 | 24.74720 | 0.00 | 4974296.0 |
| `insightsPickKept` | 20 | 7.15245 | 0.00 | 425368.0 |
| `rollsPanelRaid` | 200 | 1.23428 | 0.00 | 80256.0 |

**Frame budgets: 82 of 82 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `windowFirstOpen` | open | ok | `ms=8.538/100 bytes=3996526/4156000 api=911/927 rows=0/0 frames=113/118 widgets=0/0` |
| `windowHide` | frame | ok | `ms=0.021/32 bytes=736/800 api=1/2 frames=0/0 widgets=0/0` |
| `windowReshow` | frame | ok | `ms=0.290/32 bytes=15537/15900 api=34/35 rows=0/0 frames=0/0 widgets=0/0` |
| `testModeOnFirst` | transition | ok | `ms=23.072/32 bytes=11720481/11957600 api=4276/6424 rows=11/11 frames=319/319 widgets=0/0` |
| `testModeOn` | transition | ok | `ms=10.150/32 bytes=1283655/1312000 api=1723/1732 rows=11/11 frames=0/0 widgets=0/0` |
| `testModeOff` | transition | ok | `ms=0.535/32 bytes=20010/20100 api=32/33 rows=0/0 frames=0/0 widgets=0/0` |
| `dropsRepaint` | repaint | ok | `ms=2.985/32 bytes=318568/325000 api=511/522 rows=11/11 frames=0/0 widgets=0/0` |
| `dropsSearch` | repaint | ok | `ms=3.135/32 bytes=274936/293600 api=382/452 rows=10/10 frames=0/0 widgets=0/0` |
| `dropsViewPick` | repaint | ok | `ms=1.775/32 bytes=136991/138200 api=259/265 rows=1/2 frames=0/0 widgets=0/0` |
| `dropsSortPick` | repaint | ok | `ms=3.636/32 bytes=330625/337300 api=511/522 rows=11/11 frames=0/0 widgets=0/0` |
| `dropsCardOpen` | transition | ok | `ms=3.539/32 bytes=318251/324700 api=511/522 rows=11/11 frames=0/0 widgets=0/0` |
| `dropsCardClose` | transition | ok | `ms=2.979/32 bytes=318211/324700 api=511/522 rows=11/11 frames=0/0 widgets=0/0` |
| `editorFirstOpen` | frame | ok | `ms=0.717/32 bytes=310109/377800 api=58/60 frames=9/10 widgets=0/0` |
| `offerFirstOpen` | frame | ok | `ms=3.794/32 bytes=915498/933900 api=665/679 frames=20/21 widgets=0/0` |
| `offerReopen` | frame | ok | `ms=4.020/32 bytes=337153/343900 api=572/584 frames=0/0 widgets=0/0` |
| `compactSwitchFirst` | transition | ok | `ms=16.463/32 bytes=9730670/9925200 api=2985/3045 frames=223/223 widgets=0/0` |
| `compactSwitch` | transition | ok | `ms=4.061/32 bytes=385138/400800 api=724/739 frames=0/0 widgets=0/0` |
| `compactRepaint` | repaint | ok | `ms=3.418/32 bytes=363057/378700 api=714/729 frames=0/0 widgets=0/0` |
| `fullSwitch` | transition | ok | `ms=4.109/32 bytes=345202/352200 api=571/583 rows=11/11 frames=0/0 widgets=0/0` |
| `fold` | transition | ok | `ms=0.468/32 bytes=15279/15600 api=23/24 frames=0/0 widgets=0/0` |
| `unfold` | transition | ok | `ms=3.312/32 bytes=335024/341800 api=573/585 rows=11/11 frames=0/0 widgets=0/0` |
| `tabHistoryFirst` | transition | ok | `ms=12.322/32 bytes=4577586/4669000 api=2164/2208 rows=5/6 frames=103/103 widgets=0/0` |
| `tabInsightsFirst` | transition | ok | `ms=17.994/32 bytes=13586480/13850300 api=2892/2964 frames=400/423 widgets=0/0` |
| `tabDrops` | transition | ok | `ms=3.673/32 bytes=337275/344100 api=574/586 rows=11/11 frames=0/0 widgets=0/0` |
| `tabHistory` | transition | ok | `ms=4.194/32 bytes=283883/374800 api=771/787 rows=5/6 frames=0/0 widgets=0/0` |
| `tabInsights` | transition | ok | `ms=0.635/32 bytes=17771/20800 api=26/27 frames=0/0 widgets=0/0` |
| `historyRepaint` | repaint | ok | `ms=3.270/32 bytes=272241/359900 api=759/775 rows=5/6 frames=0/0 widgets=0/0` |
| `historyCardOpen` | transition | ok | `ms=7.287/32 bytes=3201849/3264600 api=1448/1477 rows=5/6 frames=73/73 widgets=0/0` |
| `historyCollapseAll` | transition | ok | `ms=4.196/32 bytes=206387/289700 api=715/730 rows=0/0 frames=0/0 widgets=0/0` |
| `insightsPick` | repaint | ok | `ms=7.750/32 bytes=933824/952500 api=1377/1383 frames=6/6 widgets=0/0` |
| `insightsReset` | repaint | ok | `ms=8.677/32 bytes=928234/945800 api=1539/1612 frames=0/0 widgets=0/0` |
| `simStart` | transition | ok | `ms=6.796/32 bytes=2333464/2382600 api=702/1333 frames=44/48 lines=3/4 widgets=0/0` |
| `page_general` | open | ok | `ms=1.087/100 bytes=389082/396900 api=15/16 frames=7/8 widgets=28/29` |
| `page_general_Simulator` | transition | ok | `ms=0.367/32 bytes=62293/65900 api=2/3 frames=0/0 widgets=3/4` |
| `page_general_Window` | transition | ok | `ms=0.409/32 bytes=108730/129500 api=2/3 frames=0/0 widgets=8/9` |
| `page_general_Appearance` | transition | ok | `ms=0.885/32 bytes=517156/527500 api=2/3 frames=0/0 widgets=48/49` |
| `page_general_Keybindings` | transition | ok | `ms=0.328/32 bytes=105593/111700 api=5/6 frames=0/0 widgets=8/9` |
| `page_feed` | open | ok | `ms=1.656/100 bytes=1044947/1065900 api=36/37 frames=28/29 widgets=63/65` |
| `page_feed_Quality` | transition | ok | `ms=0.591/32 bytes=122697/123200 api=2/3 frames=0/0 widgets=9/10` |
| `page_feed_Items` | transition | ok | `ms=0.852/32 bytes=343923/347700 api=2/3 frames=0/0 widgets=33/33` |
| `page_feed_Itemlists` | transition | ok | `ms=0.620/32 bytes=154435/491500 api=4/5 frames=2/3 widgets=10/11` |
| `page_feed_Retention` | transition | ok | `ms=0.558/32 bytes=210638/211900 api=2/3 frames=0/0 widgets=17/18` |
| `page_feed_Rolls` | transition | ok | `ms=0.699/32 bytes=246786/582700 api=2/3 frames=0/0 widgets=23/24` |
| `page_comparison` | open | ok | `ms=0.558/100 bytes=171234/202200 api=12/14 frames=4/5 widgets=10/14` |
| `page_comparison_Weights` | transition | ok | `ms=0.824/32 bytes=241100/363800 api=11/12 frames=3/4 widgets=19/20` |
| `page_comparison_Unwantedtypes` | transition | ok | `ms=0.658/32 bytes=177075/514900 api=11/12 frames=3/4 widgets=12/13` |
| `page_messages` | open | ok | `ms=0.470/100 bytes=171824/173100 api=12/13 frames=4/5 widgets=10/11` |
| `page_messages_Autoask` | transition | ok | `ms=0.359/32 bytes=85341/420600 api=2/3 frames=0/0 widgets=7/8` |
| `page_messages_Templates` | transition | ok | `ms=1.044/32 bytes=463476/805200 api=8/9 frames=0/0 widgets=42/43` |
| `page_window` | open | ok | `ms=3.328/100 bytes=1175874/1470600 api=285/291 frames=34/35 widgets=47/48` |
| `page_window_Columns` | transition | ok | `ms=0.772/32 bytes=301971/347400 api=2/3 frames=0/0 widgets=30/31` |
| `page_window_Startingview` | transition | ok | `ms=0.760/32 bytes=219695/261500 api=2/3 frames=0/0 widgets=21/22` |
| `page_window_Icons` | transition | ok | `ms=0.782/32 bytes=274976/277100 api=6/7 frames=0/0 widgets=27/28` |
| `page_alerts` | open | ok | `ms=0.783/100 bytes=302228/308300 api=11/12 frames=3/4 widgets=25/26` |
| `page_alerts_Upgradeglow` | transition | ok | `ms=1.174/32 bytes=445903/683100 api=2/3 frames=0/0 widgets=45/46` |
| `reportDiagnostics` | frame | ok | `ms=2.868/32 bytes=401405/404400 api=218/224 frames=17/18 lines=111/113 widgets=0/0` |
| `reportSituation` | frame | ok | `ms=0.179/32 bytes=5972/6000 api=11/12 frames=0/0 lines=4/5 widgets=0/0` |
| `reportList` | frame | ok | `ms=1.340/32 bytes=132962/135700 api=211/213 frames=0/0 lines=210/212 widgets=0/0` |
| `reportProfile` | frame | ok | `ms=0.063/32 bytes=2076/2200 api=4/5 frames=0/0 lines=3/4 widgets=0/0` |
| `reportWhitelist` | frame | ok | `ms=0.166/32 bytes=3841/4000 api=5/6 frames=0/0 lines=3/4 widgets=0/0` |
| `reportBlacklist` | frame | ok | `ms=0.144/32 bytes=3844/4000 api=5/6 frames=0/0 lines=3/4 widgets=0/0` |
| `drops200Repaint` | repaint | ok | `ms=8.085/32 bytes=433898/665500 api=385/642 rows=16/28 frames=0/0` |
| `drops200Search` | repaint | ok | `ms=4.972/32 bytes=440827/666700 api=385/642 rows=16/28 frames=0/0` |
| `drops200Card` | transition | ok | `ms=4.553/32 bytes=303308/414300 api=291/424 rows=8/14 frames=0/0` |
| `drops200Scroll` | frame | ok | `ms=5.164/32 bytes=564713/839400 api=511/783 rows=23/38 frames=0/0` |
| `compact200First` | transition | ok | `ms=13.042/32 bytes=7139933/7267500 api=1894/2002 frames=164/164` |
| `compact200Repaint` | repaint | ok | `ms=3.437/32 bytes=241229/255300 api=266/344 frames=0/0` |
| `full200Switch` | transition | ok | `ms=5.628/32 bytes=460359/696700 api=396/650 rows=16/28 frames=0/0` |
| `history5000Warm` | step | ok | `ms=5.191/10 bytes=7854805/9000000 api=126/400 steps=5 frames=0/0` |
| `history5000TabFirst` | transition | ok | `ms=15.966/32 bytes=10246844/10399900 api=2310/2357 rows=30/30 frames=374/374` |
| `history5000Repaint` | repaint | ok | `ms=4.230/32 bytes=440240/448200 api=316/323 rows=30/30 frames=0/0` |
| `history5000Search` | repaint | ok | `ms=9.469/32 bytes=437049/437600 api=445/455 rows=7/7 frames=0/0` |
| `history5000ExpandAll` | transition | ok | `ms=8.031/32 bytes=951415/970500 api=319/323 rows=30/30 frames=0/0` |
| `history5000Collapse` | transition | ok | `ms=2.029/32 bytes=131905/134600 api=481/488 rows=0/0 frames=0/0` |
| `history5000Changed` | repaint | ok | `ms=3.607/32 bytes=136772/137600 api=479/489 rows=0/0 frames=0/0` |
| `insights5000Warm` | step | ok | `ms=5.187/10 bytes=5334219/5650000 api=2307/3000 steps=5 frames=0/0` |
| `insights5000First` | transition | ok | `ms=22.504/32 bytes=8193505/8354100 api=1676/1706 frames=284/284` |
| `insights5000Pick` | repaint | ok | `ms=18.603/32 bytes=1433836/1709800 api=1227/1248 frames=18/18` |
| `insights5000Reset` | repaint | ok | `ms=16.573/32 bytes=833498/847100 api=1041/1058 frames=0/0` |
| `insights5000Changed` | repaint | ok | `ms=16.739/32 bytes=847437/861400 api=1076/1094 frames=0/0` |
| `restore50Step` | step | ok | `ms=7.399/10 bytes=883547/1000000 api=1375/1600 steps=58 frames=0/0` |
| `gear50Step` | step | ok | `ms=7.332/10 bytes=386520/450000 api=279/340 steps=44 frames=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-032725`](20270101-032725/) — **this run's measurement, not its diff.** Max CCN **15** across 10028
functions, **0** of them warned on; 17 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `locales/enUS.lua` | 1084 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `modules/CompactGroup.lua` | 1052 | **Newly crossed** (903 at 2.0.0, 1024 at 2.1.0), from DW-9's card styles (`Metrics`, `PlaceHalves`, `PaintOptional`, the preview card) and DW-23's fit. **Accepted**, first release run in the band. Peel seam: the settings preview card (`NewPreviewCard` / `PaintPreviewCard`) into its own file before it passes 1100. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1054 (+30, the VirtualBand drawing); second release run in the band, owed a peel or a tracked id at the next. At the 2.3.0 release run [`20270101-032725`](20270101-032725/): 1052 (-2), **third release run in the band**, so it is owed a peel or a tracked id now (automated-tests-§4). Asked of the owner as `BAND:third-release-run`. |
| 1000–1500 (on notice) | `modules/History.lua` | 1016 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1241 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). Split on 2026-12-31: WoW Forever's sample lists went to `modules/TestDataForever.lua`. |
| 1000–1500 (on notice) | `modules/Window.lua` | 1099 | **Newly crossed** (977 at 2.0.0, 1099 at 2.1.0), from MIN-DW's fold, FF-2's fader routes, FF-3's marker, DW-23's fit and R8B-GRIP. **Accepted**, first release run in the band, at the limit: `tests/test_window_shell.lua` pins it under 1100 lines, so the next line added fails the suite. Peel the fold and fade wiring (`foldMarker`, `makeResizable`) into a sibling before the next feature lands. Unchanged at 1099 at the 2.2.0 release run [`20261226-120846`](20261226-120846/), still one line under the suite pin; second release run in the band. Unchanged at 1099 at the 2.3.0 release run [`20270101-032725`](20270101-032725/), **third release run in the band**, so it is owed a peel or a tracked id now (automated-tests-§4). Asked of the owner as `BAND:third-release-run`. |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1198 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1195 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). Split on 2026-12-31: the action buttons went to `modules/WindowActions.lua`. |
| 1000–1500 (on notice) | `modules/WindowHistory.lua` | 1078 | **Newly crossed at the 2.2.0 release run [`20261226-120846`](20261226-120846/)** (700 at 2.1.0, 1078 now): the PL-R History cache (`670c342`, entries kept per group and warmed on open) and the 2.2.0 gate's split of `visibleDrops` into named helpers (`27a803b`, +40). **Accepted**, first release run in the band: one tab's rows and their cache. Peel seam: the entries cache (`keptSort` through `keptShown` and `visibleDrops`) into `modules/WindowHistoryCache.lua` if it grows toward 1250. Unchanged at 1078 at the 2.3.0 release run [`20270101-032725`](20270101-032725/); second release run in the band, owed a peel or a tracked id at the next. |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1385 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `tests/test_history.lua` | 1012 | **Newly crossed at the 2.3.0 release run [`20270101-032725`](20270101-032725/)** (995 at 2.2.0, 1012 now): the 90-day default and the kind words the History keeps (`f123c62`, `1b0e4a8`). **Accepted**, first release run in the band: one suite growing with its cases, not tangled code. Peel seam: the `history tab` cases into a suite of their own. |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1313 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1061 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1260 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `tests/test_toast.lua` | 1011 | **Newly crossed at the 2.3.0 release run [`20270101-032725`](20270101-032725/)** (989 at 2.2.0, 1011 now): the case that keeps the TEST and SIM strips solid on a faint toast (`91e7a19`). **Accepted**, first release run in the band: one suite growing with its cases, not tangled code. Peel seam: the pure core's cases (the qualifier and the composer) into a suite of their own. |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1359 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | Tracked as DRW-30 ([`ARCHITECTURE.md`](../ARCHITECTURE.md#documented-deviations), Documented deviations). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

