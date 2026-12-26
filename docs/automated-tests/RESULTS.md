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

**2815 cases** — 2809 passed, 0 failed, 6 skipped. The generated inventory
[`20261226-120846/test-cases.md`](20261226-120846/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2769 → 2815** since the previous run.

**6 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 281 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**10 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-120846/perf.json`](20261226-120846/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `refreshCaptureOff` | 1000 | 0.14959 | 0.00 | 11600.0 |
| `refreshCaptureOn` | 1000 | 0.13734 | 1.00 | 11600.0 |
| `refreshCompactCaptureOff` | 1000 | 0.14593 | 0.00 | 7248.0 |
| `refreshCompactCaptureOn` | 1000 | 0.12759 | 1.00 | 7248.0 |
| `showDecisionStoodDown` | 1000 | 0.00038 | 0.00 | 0.0 |
| `parseCaptureOff` | 1000 | 0.01483 | 0.00 | 664.0 |
| `parseCaptureOn` | 1000 | 0.01747 | 1.00 | 664.0 |
| `insightsCompute` | 20 | 33.69815 | 0.00 | 4958064.0 |
| `insightsPickKept` | 20 | 8.46585 | 0.00 | 409136.0 |
| `rollsPanelRaid` | 200 | 1.67517 | 0.00 | 80256.0 |

**Frame budgets: 83 of 83 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `windowFirstOpen` | open | ok | `ms=16.806/100 bytes=4001246/4156000 api=911/927 rows=0/0 frames=113/118 widgets=0/0` |
| `windowHide` | frame | ok | `ms=0.043/32 bytes=736/800 api=1/2 frames=0/0 widgets=0/0` |
| `windowReshow` | frame | ok | `ms=0.692/32 bytes=15537/15900 api=34/35 rows=0/0 frames=0/0 widgets=0/0` |
| `testModeOnFirst` | transition | ok | `ms=28.295/32 bytes=11001957/11130100 api=4112/6280 rows=10/10 frames=297/297 widgets=0/0` |
| `testModeOn` | transition | ok | `ms=16.995/32 bytes=1260338/1285100 api=1698/1732 rows=10/10 frames=0/0 widgets=0/0` |
| `testModeOff` | transition | ok | `ms=1.807/32 bytes=20010/20100 api=32/33 rows=0/0 frames=0/0 widgets=0/0` |
| `dropsRepaint` | repaint | ok | `ms=6.135/32 bytes=298521/303900 api=484/494 rows=10/11 frames=0/0 widgets=0/0` |
| `dropsSearch` | repaint | ok | `ms=6.742/32 bytes=254877/274500 api=355/428 rows=9/10 frames=0/0 widgets=0/0` |
| `dropsViewPick` | repaint | ok | `ms=4.399/32 bytes=136847/138200 api=259/265 rows=1/2 frames=0/0 widgets=0/0` |
| `dropsSortPick` | repaint | ok | `ms=6.264/32 bytes=310134/316400 api=484/494 rows=10/11 frames=0/0 widgets=0/0` |
| `dropsCardOpen` | transition | ok | `ms=9.037/32 bytes=298268/304000 api=484/494 rows=10/11 frames=0/0 widgets=0/0` |
| `dropsCardClose` | transition | ok | `ms=5.996/32 bytes=298228/303900 api=484/494 rows=10/11 frames=0/0 widgets=0/0` |
| `editorFirstOpen` | frame | ok | `ms=1.343/32 bytes=371549/377800 api=58/60 frames=9/10 widgets=0/0` |
| `offerFirstOpen` | frame | ok | `ms=7.742/32 bytes=894695/910600 api=632/645 frames=20/21 widgets=0/0` |
| `offerReopen` | frame | ok | `ms=6.871/32 bytes=316350/322300 api=539/550 frames=0/0 widgets=0/0` |
| `compactSwitchFirst` | transition | ok | `ms=23.509/32 bytes=9143327/9257200 api=2797/2850 frames=210/215 widgets=0/0` |
| `compactSwitch` | transition | ok | `ms=6.372/32 bytes=362194/370900 api=681/692 frames=0/0 widgets=0/0` |
| `compactRepaint` | repaint | ok | `ms=6.672/32 bytes=340785/354300 api=671/685 frames=0/0 widgets=0/0` |
| `fullSwitch` | transition | ok | `ms=6.566/32 bytes=323823/329900 api=538/546 rows=10/11 frames=0/0 widgets=0/0` |
| `fold` | transition | ok | `ms=1.398/32 bytes=15279/15600 api=23/24 frames=0/0 widgets=0/0` |
| `unfold` | transition | ok | `ms=6.600/32 bytes=314221/321400 api=540/551 rows=10/11 frames=0/0 widgets=0/0` |
| `tabHistoryFirst` | transition | ok | `ms=15.573/32 bytes=4223892/4306700 api=1914/1953 rows=5/6 frames=99/99 widgets=0/0` |
| `tabInsightsFirst` | transition | ok | `ms=21.473/32 bytes=9375320/9536200 api=1945/1984 frames=228/238 widgets=0/0` |
| `tabDrops` | transition | ok | `ms=9.293/32 bytes=316536/322600 api=541/552 rows=10/11 frames=0/0 widgets=0/0` |
| `tabHistory` | transition | ok | `ms=6.724/32 bytes=259041/374800 api=677/691 rows=5/6 frames=0/0 widgets=0/0` |
| `tabInsights` | transition | ok | `ms=1.117/32 bytes=17829/20800 api=26/27 frames=0/0 widgets=0/0` |
| `historyRepaint` | repaint | ok | `ms=5.884/32 bytes=247399/359900 api=665/679 rows=5/6 frames=0/0 widgets=0/0` |
| `historyCardOpen` | transition | ok | `ms=8.794/32 bytes=3201250/3264600 api=1338/1365 rows=5/6 frames=73/73 widgets=0/0` |
| `historyCollapseAll` | transition | ok | `ms=6.813/32 bytes=182009/289700 api=621/631 rows=0/0 frames=0/0 widgets=0/0` |
| `insightsPick` | repaint | ok | `ms=8.367/32 bytes=443124/556200 api=620/735 frames=0/0 widgets=0/0` |
| `insightsReset` | repaint | ok | `ms=8.725/32 bytes=539046/656800 api=840/965 frames=0/0 widgets=0/0` |
| `simStart` | transition | ok | `ms=9.479/32 bytes=2331615/2382600 api=702/1333 frames=44/48 lines=3/4 widgets=0/0` |
| `page_general` | open | ok | `ms=1.993/100 bytes=372890/380400 api=16/16 frames=8/8 widgets=25/26` |
| `page_general_Simulator` | transition | ok | `ms=0.922/32 bytes=64597/65900 api=2/3 frames=0/0 widgets=3/4` |
| `page_general_Window` | transition | ok | `ms=0.675/32 bytes=102034/104100 api=2/3 frames=0/0 widgets=7/8` |
| `page_general_Chat` | transition | ok | `ms=0.696/32 bytes=64976/66300 api=2/3 frames=0/0 widgets=3/4` |
| `page_general_Appearance` | transition | ok | `ms=1.431/32 bytes=492335/498400 api=2/3 frames=0/0 widgets=48/49` |
| `page_general_Keybindings` | transition | ok | `ms=0.841/32 bytes=109417/111700 api=5/6 frames=0/0 widgets=8/9` |
| `page_feed` | open | ok | `ms=2.211/100 bytes=941984/947900 api=36/37 frames=28/29 widgets=63/65` |
| `page_feed_Quality` | transition | ok | `ms=1.189/32 bytes=121977/123200 api=2/3 frames=0/0 widgets=9/10` |
| `page_feed_Items` | transition | ok | `ms=1.307/32 bytes=330859/335000 api=2/3 frames=0/0 widgets=32/33` |
| `page_feed_Itemlists` | transition | ok | `ms=0.847/32 bytes=154435/157700 api=4/5 frames=2/3 widgets=10/11` |
| `page_feed_Retention` | transition | ok | `ms=1.051/32 bytes=189678/211900 api=2/3 frames=0/0 widgets=17/18` |
| `page_feed_Rolls` | transition | ok | `ms=1.696/32 bytes=245106/248800 api=2/3 frames=0/0 widgets=23/24` |
| `page_comparison` | open | ok | `ms=0.616/100 bytes=170274/202200 api=12/14 frames=4/5 widgets=10/14` |
| `page_comparison_Weights` | transition | ok | `ms=0.933/32 bytes=241073/363800 api=11/12 frames=3/4 widgets=19/20` |
| `page_comparison_Unwantedtypes` | transition | ok | `ms=0.917/32 bytes=177048/181500 api=11/12 frames=3/4 widgets=12/13` |
| `page_messages` | open | ok | `ms=0.849/100 bytes=170864/173100 api=12/13 frames=4/5 widgets=10/11` |
| `page_messages_Autoask` | transition | ok | `ms=0.785/32 bytes=84621/85100 api=2/3 frames=0/0 widgets=7/8` |
| `page_messages_Templates` | transition | ok | `ms=1.501/32 bytes=461620/805200 api=8/9 frames=0/0 widgets=42/43` |
| `page_window` | open | ok | `ms=3.610/100 bytes=1172424/1470600 api=285/291 frames=34/35 widgets=47/48` |
| `page_window_Columns` | transition | ok | `ms=0.976/32 bytes=340531/347400 api=2/3 frames=0/0 widgets=30/31` |
| `page_window_Startingview` | transition | ok | `ms=0.885/32 bytes=218015/261500 api=2/3 frames=0/0 widgets=21/22` |
| `page_window_Icons` | transition | ok | `ms=1.084/32 bytes=272816/277100 api=6/7 frames=0/0 widgets=27/28` |
| `page_alerts` | open | ok | `ms=0.828/100 bytes=250988/253500 api=11/12 frames=3/4 widgets=20/21` |
| `page_alerts_Upgradeglow` | transition | ok | `ms=1.739/32 bytes=441455/683100 api=2/3 frames=0/0 widgets=45/46` |
| `reportDiagnostics` | frame | ok | `ms=4.914/32 bytes=394583/404400 api=216/224 frames=17/18 lines=109/111 widgets=0/0` |
| `reportSituation` | frame | ok | `ms=0.165/32 bytes=5972/6000 api=11/12 frames=0/0 lines=4/5 widgets=0/0` |
| `reportList` | frame | ok | `ms=2.327/32 bytes=130356/132500 api=206/210 frames=0/0 lines=205/209 widgets=0/0` |
| `reportProfile` | frame | ok | `ms=0.093/32 bytes=2076/2200 api=4/5 frames=0/0 lines=3/4 widgets=0/0` |
| `reportWhitelist` | frame | ok | `ms=0.197/32 bytes=3841/4000 api=5/6 frames=0/0 lines=3/4 widgets=0/0` |
| `reportBlacklist` | frame | ok | `ms=0.171/32 bytes=3844/4000 api=5/6 frames=0/0 lines=3/4 widgets=0/0` |
| `drops200Repaint` | repaint | ok | `ms=9.190/32 bytes=441836/665500 api=460/642 rows=16/28 frames=0/0` |
| `drops200Search` | repaint | ok | `ms=7.792/32 bytes=451243/666700 api=464/642 rows=16/28 frames=0/0` |
| `drops200Card` | transition | ok | `ms=8.663/32 bytes=308705/414300 api=347/424 rows=8/14 frames=0/0` |
| `drops200Scroll` | frame | ok | `ms=8.604/32 bytes=559780/839400 api=515/783 rows=23/38 frames=0/0` |
| `compact200First` | transition | ok | `ms=15.731/32 bytes=7155188/7267500 api=1965/2002 frames=164/164` |
| `compact200Repaint` | repaint | ok | `ms=5.554/32 bytes=251816/255300 api=337/344 frames=0/0` |
| `full200Switch` | transition | ok | `ms=10.342/32 bytes=468351/696700 api=471/650 rows=16/28 frames=0/0` |
| `history5000Warm` | step | ok | `ms=5.856/10 bytes=7857853/9000000 api=131/400 steps=6 frames=0/0` |
| `history5000TabFirst` | transition | ok | `ms=18.432/32 bytes=10246927/10399900 api=2310/2357 rows=30/30 frames=374/374` |
| `history5000Repaint` | repaint | ok | `ms=5.743/32 bytes=440240/448200 api=316/323 rows=30/30 frames=0/0` |
| `history5000Search` | repaint | ok | `ms=12.717/32 bytes=437049/437600 api=445/455 rows=7/7 frames=0/0` |
| `history5000ExpandAll` | transition | ok | `ms=10.487/32 bytes=951416/970500 api=319/323 rows=30/30 frames=0/0` |
| `history5000Collapse` | transition | ok | `ms=5.134/32 bytes=131905/134600 api=481/488 rows=0/0 frames=0/0` |
| `history5000Changed` | repaint | ok | `ms=5.995/32 bytes=136772/137600 api=479/489 rows=0/0 frames=0/0` |
| `insights5000Warm` | step | ok | `ms=5.172/10 bytes=5334248/5650000 api=2307/3000 steps=5 frames=0/0` |
| `insights5000First` | transition | ok | `ms=17.961/32 bytes=3773620/4020000 api=638/651 frames=94/94` |
| `insights5000Pick` | repaint | ok | `ms=22.032/32 bytes=1073468/1090000 api=409/418 frames=18/18` |
| `insights5000Reset` | repaint | ok | `ms=15.841/32 bytes=473098/482100 api=223/228 frames=0/0` |
| `insights5000Changed` | repaint | ok | `ms=17.173/32 bytes=487037/496000 api=258/264 frames=0/0` |
| `restore50Step` | step | ok | `ms=8.116/10 bytes=883715/1000000 api=1375/1600 steps=58 frames=0/0` |
| `gear50Step` | step | ok | `ms=7.494/10 bytes=386340/450000 api=279/340 steps=44 frames=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-120846`](20261226-120846/) — **this run's measurement, not its diff.** Max CCN **15** across 9844
functions, **0** of them warned on; 15 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `locales/enUS.lua` | 1079 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** In the band at every release run (1.0.0 1329, 1.1.0 1317, 2.0.0 1070, 2.1.0 1076): fourth consecutive release run carried as Accepted, already owed at 2.0.0 and still neither split nor tracked. A flat key table with no control flow; its length is the string count. Fix: split by surface. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1079 (+3); fifth consecutive release run in the band, still owed a split or a tracked deviation ID. |
| 1000–1500 (on notice) | `modules/CompactGroup.lua` | 1054 | **Newly crossed** (903 at 2.0.0, 1024 at 2.1.0), from DW-9's card styles (`Metrics`, `PlaceHalves`, `PaintOptional`, the preview card) and DW-23's fit. **Accepted**, first release run in the band. Peel seam: the settings preview card (`NewPreviewCard` / `PaintPreviewCard`) into its own file before it passes 1100. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1054 (+30, the VirtualBand drawing); second release run in the band, owed a peel or a tracked id at the next. |
| 1000–1500 (on notice) | `modules/History.lua` | 1011 | **Accepted**, second consecutive release run in the band (1001 at 2.0.0 and at 2.1.0, unchanged): one line over since the Purge history row (`3582b57`) and LG's combat refusal (`f72e8d0`). Owed a peel or a tracked id if it is still in the band at the next release. Peel the purge flow into its own file before it passes 1100. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1011 (+10, the login prune waiting out combat); third consecutive release run in the band: owed a peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/TestData.lua` | 1249 | **Peel next**, second consecutive release run in the band (1246 at 2.0.0, 1249 at 2.1.0): one line under the 1250 line this disposition set. Move the Forever sample tables into their own data file before anything else lands here; owed a peel or a tracked id if it is still in the band at the next release. Unchanged at 1249 at the 2.2.0 release run [`20261226-120846`](20261226-120846/); third consecutive release run in the band: owed the peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Window.lua` | 1099 | **Newly crossed** (977 at 2.0.0, 1099 at 2.1.0), from MIN-DW's fold, FF-2's fader routes, FF-3's marker, DW-23's fit and R8B-GRIP. **Accepted**, first release run in the band, at the limit: `tests/test_window_shell.lua` pins it under 1100 lines, so the next line added fails the suite. Peel the fold and fade wiring (`foldMarker`, `makeResizable`) into a sibling before the next feature lands. Unchanged at 1099 at the 2.2.0 release run [`20261226-120846`](20261226-120846/), still one line under the suite pin; second release run in the band. |
| 1000–1500 (on notice) | `modules/WindowCells.lua` | 1198 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** In the band at three consecutive release runs (1.1.0 1167, 2.0.0 1194, 2.1.0 1198) under a move-before-1250 disposition that was never carried out. Fix: move the Trade cell's composers (`TradeShort`, `TradeText`, `TradeRows`) into their own file, or track it. Unchanged at 1198 at the 2.2.0 release run [`20261226-120846`](20261226-120846/); fourth consecutive release run, still owed. |
| 1000–1500 (on notice) | `modules/WindowGroup.lua` | 1252 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Accepted at 1.1.0 (1118), 2.0.0 (1178) and 2.1.0 (1209), the third consecutive release run. Fix: split the action buttons' painting and tones out before it passes 1250. **At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1252 (+43, the VirtualBand drawing), past the 1250 line this disposition set**; fourth consecutive release run, still owed a split (the action buttons) or a tracked deviation ID. |
| 1000–1500 (on notice) | `modules/WindowHistory.lua` | 1078 | **Newly crossed at the 2.2.0 release run [`20261226-120846`](20261226-120846/)** (700 at 2.1.0, 1078 now): the PL-R History cache (`670c342`, entries kept per group and warmed on open) and the 2.2.0 gate's split of `visibleDrops` into named helpers (`27a803b`, +40). **Accepted**, first release run in the band: one tab's rows and their cache. Peel seam: the entries cache (`keptSort` through `keptShown` and `visibleDrops`) into `modules/WindowHistoryCache.lua` if it grows toward 1250. |
| 1000–1500 (on notice) | `tests/test_feed.lua` | 1329 | **Accepted**, second consecutive release run in the band (1222 at 2.0.0 and at 2.1.0, unchanged): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split it by receipt source before it passes 1350. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1329 (+107); third consecutive release run in the band: owed a peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_rolls_panel.lua` | 1313 | **Accepted**, second consecutive release run in the band (1273 at 2.0.0, 1303 at 2.1.0, +30 from FF-2's fade case): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split the side card's cases from the panel shell's. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1313 (+10); third consecutive release run in the band: owed a peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_schema_rows.lua` | 1049 | **Accepted**, second consecutive release run in the band (1034 at 2.0.0, 1047 at 2.1.0): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split it by settings page before it passes 1350. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1049 (+2); third consecutive release run in the band: owed a peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_settings_pages.lua` | 1231 | **Accepted**, second consecutive release run in the band (1228 at 2.0.0, 1231 at 2.1.0): a suite file that grows with its cases. Owed a peel or a tracked id if it is still in the band at the next release. Split it by settings page before it nears the 1500 cap. Unchanged at 1231 at the 2.2.0 release run [`20261226-120846`](20261226-120846/); third consecutive release run in the band: owed a peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_window_group.lua` | 1113 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Accepted at 1.1.0 (1040), 2.0.0 (1113) and 2.1.0 (1113, unchanged), the third consecutive release run. Fix: split it by surface. Unchanged at 1113 at the 2.2.0 release run [`20261226-120846`](20261226-120846/); fourth consecutive release run, still owed. |
| 1000–1500 (on notice) | `tests/test_window_shell.lua` | 1358 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Accepted at 1.1.0 (1031), 2.0.0 (1298) and 2.1.0 (1307), the third consecutive release run (audit 2026-11-28 DRW-19 names it, without a deviation ID). Fix: split it by surface, the filter bar's cases into their own file first, before it passes 1400. At the 2.2.0 release run [`20261226-120846`](20261226-120846/): 1358 (+51); fourth consecutive release run, still owed. |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1095 | **Accepted**, second consecutive release run in the band (1095 at 2.0.0 and at 2.1.0, unchanged): the shared headless mock, flat stubs with little control flow. Owed a peel or a tracked id if it is still in the band at the next release. The next API family goes into a file of its own, as `tests/wow_mock_collect.lua` and `tests/wow_mock_loot.lua` did. Unchanged at 1095 at the 2.2.0 release run [`20261226-120846`](20261226-120846/); third consecutive release run in the band: owed a peel or a tracked deviation ID (anti-pattern #53). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

