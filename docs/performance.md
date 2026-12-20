# Performance — Ka0s Drop Watcher

How much this addon costs, and how to find out. The shared protocol, the record contract and the
step panel are `LibKa0s-Perf-1.0`'s and are documented in the library repo's `docs/api/Perf/`; this
page covers what is this addon's.

## The harness

`core/PerfSetup.lua` builds one instance at load (performance-§1): `DropWatcherPerfDB` is the
capture ring, the latch from `core/LifecycleSetup.lua` is handed over so Suspend and Resume take and
release its `perf` hold, and the `perf` verb is the addon's (`settings/Slash.lua`), printing the
lines the library returns. A suspended addon is inert through the same stand-down the disabled
state uses, and the window's show decision refuses at its source while the latch is held. A feature
pressed or typed during a suspended run (Ask, Offer, Announce, Trade, Scan group, Post my
tradeables, `/dw test`, `/dw sim start`) answers `Not available during a performance capture.`
through `NS.StoodDownRefusal()`, never the disabled line's `enable it with /dw enable`, since
`enabled` is still on (DW-P16; smoke check DIAG-2).

## The buckets

| Bucket | Bracketed in | What one note is |
|---|---|---|
| `parse` | `modules/LootParser.lua` `LootParser.Parse` | one `CHAT_MSG_LOOT` line read |
| `inspect.read` | `modules/Inspect.lua` `readSlots` | one read of a member's 17 slots (the fast path, or after `INSPECT_READY`) |
| `feed.add` | `modules/LootFeed.lua` `LootFeed.Receive` | one receipt taken into the feed: the dedupe, the gates and the judging done at once (a drop whose item is still loading is judged later, outside the bracket) |
| `evaluate` (within `feed.add`) | `modules/FeedJudge.lua` `evaluate` | one verdict for one candidate (you, the looter, or a member for your own drop) |
| `quality.gate` (within `feed.add`) | `modules/FeedJudge.lua` `timedGate` | one minimum-quality decision |
| `tradeTimer.scan` | `modules/TradeTimer.lua` `TradeTimer.Scan` | one read of your own drops' bag items and their trade-time lines (at most one per 2 seconds) |
| `gear.rebuild` | `libs/LibKa0s/VerdictGear.lua` `RefreshGear` (the engine's instance, timed through `core/VerdictSetup.lua`'s `host.perf`) | one read of your worn and bag items into the gear snapshot (deferred out of combat for bag events; a bag-only rebuild reads no worn tooltip) |
| `window.refresh` | `modules/Window.lua` `Window.Refresh` | one repaint pass of the window |
| `insights.compute` (within `window.refresh`) | `modules/WindowInsights.lua` `compute` | one Insights recompute: Rows, Normalize, Filter, Period and the stats pass (issue #12), run only when the tab's cache key says the data or the filters changed; a burst of HistoryChanged on screen settles first, one recompute C.INSIGHTS_SETTLE (1.5s) after the last (DW-4) |
| `insights.layout` (within `window.refresh`) | `modules/WindowInsights.lua` `layout` | one Insights layout pass: the cards and every chart section, run on a recompute, a width or layout change, or a skin switch |

Every bracket is the gated form (performance-§2): one upvalue read, one field read and one boolean
test when capture is off. Every bucket of design spec §13 is declared, plus `gear.rebuild` (added by the M2 review:
the rebuild runs on frequent bag events), each with the bracket that reaches it, and `tests/test_setup.lua` fails if a declared bucket is never reached.

`evaluate` and `quality.gate` declare `within = "feed.add"` (performance-§3) and are sometimes nested:
inside `LootFeed.Receive` when the item is cached, at top level when it loads later or a re-judge
runs (an inspect, a gear change, a bag read). Each note passes its observed parent: `feed.add`
while Receive is open, Perf 15's `false` (top level) otherwise, read from a depth counter that
Receive raises and lowers around a `pcall`, so a re-entrant Receive cannot clear it early and a raise
cannot leave it set. A report therefore reads `observed inside feed.add and at top level`. **Do not
sum** `evaluate` or `quality.gate` with `feed.add`: their nested calls are already inside it.
`tests/test_setup.lua` covers the declaration, a Receive-only capture, the mixed capture and the raise.

## Offline scenarios

`lua tests/perf.lua`, outside the green gate (performance-§9), asserting bytes per iteration and
notes per iteration, never time:

| Scenario | What it shows | Ceiling |
|---|---|---|
| `refreshCaptureOff` | the shown window's whole repaint with capture off: the bracket notes nothing, and allocates nothing over the same pass with capture on (zero overhead, paired) | 14500 bytes (the pass's own labels, footer strings, tab context and empty state, plus M10's group-header hidden-drop predicates and Character context; 14168 measured 2026-10-11, DW-A6, after the filter bar stopped rebuilding its dropdown rows on every sync), 0 notes |
| `refreshCaptureOn` | the same with capture on: one note per pass, at most 64 bytes over the off run | 14500 bytes, 1 note |
| `refreshCompactCaptureOff` | the same repaint in the compact layout (compact spec §5, DW-C5): the cards' pane and the compact chrome; the bracket notes nothing and allocates nothing over the on run (paired) | 11500 bytes (11065 measured 2026-10-11, under the full pass: no column labels or table to lay out), 0 notes |
| `refreshCompactCaptureOn` | the same with capture on: one note per pass, at most 64 bytes over the off run | 11500 bytes, 1 note |
| `showDecisionStoodDown` | the stood-down show decision returns before any work | 0 bytes, 0 notes |
| `parseCaptureOff` | one third-person loot line parsed, the looter in the group; the bracket notes nothing | 700 bytes (the parse's own captures, record and roster lookup; 664 measured), 0 notes |
| `parseCaptureOn` | the same with capture on: one note, and the same bytes, so the bracket adds none | 700 bytes, 1 note |
| `insightsCompute` | the Insights recompute's pure pass alone (Rows, Normalize, Filter, Period, Compute) over a log at the safety ceiling, `NS.History.CEILING` (5,000) drops; it builds a row a drop and the options and stats tables by design, so its ceiling is that work; it calls no bracket, so it notes nothing | 5200000 bytes (4956816 measured 2026-11-05), 0 notes |
| `rollsPanelRaid` | the Rolls panel's raid refresh (rolls panel design §3.3, RX-18): `RollsPanel.Refresh` over six watched rolls of 40 players in a group of 40, all six blocks open with their rows and their folded Pass and Waiting lines (RX-21 removed the one-open rule); each block's rows are kept while its roll reads the same and a pooled frame already in place is left there, so a repaint composes the headers and the time left; every frame comes from the pools; it calls no bracket, so it notes nothing | 95000 bytes (89376 measured 2026-11-15 with one block open; 79328 with all six after RX-21, 427136 before it kept the rows), 0 notes |

The warm-up and the measured loop call each scenario through one helper, so both run at the same Lua
stack depth. Before DW-C5 the measured loop sat one frame deeper, and the first scenario paid a one-time
stack reallocation, about 1.8 KB, once DW-C2 deepened the refresh path. That put `refreshCaptureOff`
at 14249.9 bytes against `refreshCaptureOn`'s 14248.1 and failed the pair's check (found by bisecting
the M12 commits).

Re-run 2026-10-14 after the M24 remediation (DW-P16..DW-P27), again after DW-P24 (no scenario
reaches `feed.add`, so the figures do not move), and 2026-10-15 after DW-P25 (tests only): every pair still matches, off and on
allocating the same bytes (`refreshCaptureOff`/`On` 14240.8, `refreshCompactCaptureOff`/`On` 10432.9,
`parseCaptureOff`/`On` 664.2), each under its ceiling, and `showDecisionStoodDown` 0.

Re-run 2026-10-16: the four refresh scenarios had gone over their ceilings, `refreshCaptureOff`/`On`
16048.8 and `refreshCompactCaptureOff`/`On` 12672.9 (14240.8 and 10432.9 before feedback-15; the run sits
outside the green gate, so nothing failed). Bisected to feedback-15's footer row (DW-Q2) and
feedback-16's icon-only compact strip: the Drops strip built its row and slot tables and re-anchored its
three buttons and its text on every repaint, in both layouts, and History's strip its row. Each strip now
places itself only when what decides it changes (the layout, and on Drops whether Post shows), pinned by
`test_drops_strip`. After it: `refreshCaptureOff`/`On` 14096.8 and `refreshCompactCaptureOff`/`On`
10864.9, every pair matching and under its ceiling; the parse pair and `showDecisionStoodDown` unmoved.

Re-run 2026-10-18 after feedback-21: `refreshCaptureOff`/`On` 13713.0 and `refreshCompactCaptureOff`/`On`
10481.1, every pair matching and under its ceiling; the parse pair and `showDecisionStoodDown` unmoved.

Re-run 2026-10-31: `refreshCaptureOff`/`On` had gone over the ceiling at 14577.0 and
`refreshCompactCaptureOff`/`On` had risen to 11345.0 (recorded in `automated-tests/20261031-202124/`).
Bisected to two commits. DW-02 of the skinning rollout (52b9951) added 336 bytes by painting both tab
labels through `S.Text` on every pass (32 more came with the later skin work, 14081.0 at 0d9d843). DW-01 of the
skin fonts run (bc3c5dc) added 496 by building a fresh table in `NS.WindowRows.ReadFont` and widening
the metrics table. A tab label is now painted only when its role changes, since the library replays
the recorded role on a skin switch, and `ReadFont` rewrites one table, pinned by `test_skin_chrome` and
`test_table_font`. After it: `refreshCaptureOff`/`On` 13456.0 and `refreshCompactCaptureOff`/`On`
10224.0 over repeated runs, every pair matching and under its ceiling, which did not move;
`parseCaptureOff`/`On` 664.0 and `showDecisionStoodDown` 0.

The same day the off bracket read 1.9 bytes over the on one once two files joined the TOC, a stack
artifact rather than a cost: the full collect shrinks the Lua stack, how far depends on what the load
left it at, and the first iteration after it pays the regrowth. `measure` now runs one settling call
with the collector stopped, so the loop measures only what each iteration allocates, and the figures
above are whole numbers.

Re-run 2026-11-05 after the Insights tab (issue #12): `refreshCaptureOff`/`On` 14288.0 and
`refreshCompactCaptureOff`/`On` 11056.0, every pair matching and under its ceiling (the window
measured is on Drops: the third tab's label and its tooltip function cost the rise from 13456 and
10224, and the Insights pane is not built); `insightsCompute` 4956816.0 under its 5200000; the parse
pair 664.0 and `showDecisionStoodDown` 0. The two Insights brackets are the gated form and declare
`within = "window.refresh"`, because the tab's refresh runs inside the window's repaint: do not sum
them with it.

Re-run 2026-11-13 on the WoW Forever port branch: the refresh pairs had read 14752.0 and 11520.0, over
their 14500 and 11500 ceilings. Bisected to two commits: DW-FP15 (the Rolling now section, +256 bytes a
pass: `Pending.All`'s list and its empty fallback, built even with nothing pending, and the empty
state's second `WindowPending.Items` call) and DW-FP17 (+208: `Window.FeedView`'s fresh table read for
its feed name). The ceilings stay where they are: the repaint now asks `WindowPending.None`
(`Pending.Count`, `Window.FeedName`) before it builds anything, so with nothing pending the pairs are
back to 14288.0 and 11056.0, the 2026-11-05 figures exactly.

Re-run 2026-11-16 (RX-27): the refresh pairs had climbed from 12624.0 and 8272.0 (after 2118228's
quality readout fix) to 13552.0 and 9200.0, with 948 bytes left under the 14500 ceiling. Bisected
with `tests/perf.lua` over every commit of 2118228..b19707c, each exported to its own directory: two
steps, UC-DW's bee9b9f (+480, the mode strips docked and the footer built with W.Footer) and RX-24's
c5d9613 (+448, the footer's words and controls on W.Footer's lines and marks), every other commit
flat. A per-function profile under the mock put both on one call: `paintMinimized` handed the footer
its grip on every pass, and W.Footer's `SetGrip` lays its marks and both lines out again each time,
which with RX-24's three marks cost more. The shell now calls `SetGrip` only when the grip turns, and
`NS.WindowTabs.Layout` anchors a pane again only when its top moves (a further 1152 bytes: all three
panes were re-anchored on every pass), both pinned by `test_window_shell`.
After it: `refreshCaptureOff`/`On` 11120.0 and `refreshCompactCaptureOff`/`On` 6768.0, the ceilings
unmoved.

Re-run 2026-12-14 (DW-16, issue #16): `insightsCompute` had read 4987024 in one bundle and 4957904 in
every other, with no change on its path. The scenario took its clock from `os.time()`, so the 14- and
30-day filters bucketed the log by the wall clock and the day boundary. It now runs on a fixed clock,
`INSIGHTS_NOW` (2026-01-01 12:00 UTC, noon so no day boundary falls near it), and reads 4957904.0 on
every run and in UTC, Asia/Kolkata, America/Los_Angeles and Pacific/Auckland alike (4957584.0 under the
WoW Forever kit profile). The 5200000 ceiling is unmoved.

## Frame budgets

The owner's frame budgets (performance-§13; Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS):
a window's first open 50 ms, a tab switch, fold, filter or sort repaint and every other frame 16 ms,
one step of stepped work 5 ms. `tests/perf.lua` ends with 59 checks from `tests/perf_budgets.lua`
(not a suite), run through the kit's `tests/_kit/perf_budget.lua` on a fresh addon of their own, the
gear journal seeded so test mode fills from real-looking items. Each prints one `budget:` line.

- **Wall clock**, the largest iteration, is held to the budget times the kit's machine factor (2, or
  `KA0S_PERF_FACTOR`): the frames are the mock's, so the ms is Drop Watcher's Lua alone.
- **The deterministic figures** are held strictly to the file's `CEIL` table, measured on both kit
  profiles (the larger of two runs each) plus about 2%: bytes allocated (gross, the collector
  stopped), client API calls (wrapped before the files load), frames created, AceGUI widgets, and per
  check the rows drawn or the lines written. A count that grows is the regression.
- Each timed body ends with `m.advance(0)`, so the work a message or a coalesced repaint defers to the
  next frame is charged to the check that caused it.
- A breach fails the run (`budget: <n> checks, <n> over`, and a line per breach in the failures).

What they cover: the main window's first open (empty feed), hide and re-show; test mode's end; the
Drops tab over test mode's 39 samples (repaint, search, View and Sort picks, a row's detail card); the
message editor's first open; the Offer panel's first open and re-open; full and compact (the cards'
first build, the switch again, the compact repaint, back to full); fold and unfold; the tab switches,
first and again; the History tab over the sample log (repaint, an entry's card, Collapse all);
Insights' filter pick and Reset; a simulation's start (solo); each settings page's first draw and each
of its tabs (the Situations table, Quality readout, Item lists, History tail, Templates, Columns note
and Cards preview draw inside them); and the report verbs `/dw diagnostics`, `situation`, `list`,
`profile`, `whitelist list` and `blacklist list`.

Not yet, because they are over budget and the runner has no expected-over marker (they land with
their fixes, PL-R-DropWatcher step 3): test mode's start (about 40 ms and 270-300 frames on its
first, found by these checks), History's Expand all (about 40 ms and 840 frames on the 75-row sample
log), Drops at 200 rows in one group, History at 5,000 kept, a search at those sizes, Insights' first
open and picks at 5,000, full and compact at 200, the detail card and Offer panel over 200 rows, and
the gear-change and reload re-judges with a Forever-with-Pawn stand-in scorer.

Watch: `compactSwitchFirst` (17-25 ms), `tabInsightsFirst` (13-17 ms) and `tabHistoryFirst` (12-20 ms)
are over the raw 16 ms though within the factor; each is a first build (210, 233 and 172 frames).
`reportList` writes 156 lines (Forever) to 204 (Retail) in one frame, over `REPORT_SYNC_LINES` (100):
the library's schema CLI.

Measured 2026-12-20 (Retail kit profile; ms = largest iteration / limit; zero figures left out):

| Check | Kind | ms | Figures |
|---|---|---|---|
| `windowFirstOpen` | open | 12.0 / 100 | bytes=3989022 api=908 frames=113 |
| `windowHide` | frame | 0.0 / 32 | bytes=736 api=1 |
| `windowReshow` | frame | 0.4 / 32 | bytes=13861 api=31 |
| `testModeOff` | transition | 1.4 / 32 | bytes=41066 api=90 |
| `dropsRepaint` | repaint | 5.3 / 32 | bytes=297905 api=484 rows=10 |
| `dropsSearch` | repaint | 4.5 / 32 | bytes=250085 api=355 rows=9 |
| `dropsViewPick` | repaint | 2.9 / 32 | bytes=134321 api=259 rows=1 |
| `dropsSortPick` | repaint | 4.9 / 32 | bytes=303018 api=484 rows=10 |
| `dropsCardOpen` | transition | 8.9 / 32 | bytes=297966 api=484 rows=10 |
| `dropsCardClose` | transition | 5.0 / 32 | bytes=297926 api=484 rows=10 |
| `editorFirstOpen` | frame | 1.4 / 32 | bytes=370357 api=58 frames=9 |
| `offerFirstOpen` | frame | 9.4 / 32 | bytes=892657 api=632 frames=20 |
| `offerReopen` | frame | 5.2 / 32 | bytes=315920 api=539 |
| `compactSwitchFirst` | transition | 20.6 / 32 | bytes=9075614 api=2794 frames=210 |
| `compactSwitch` | transition | 4.5 / 32 | bytes=356000 api=678 |
| `compactRepaint` | repaint | 5.3 / 32 | bytes=339435 api=671 |
| `fullSwitch` | transition | 6.4 / 32 | bytes=323381 api=535 rows=10 |
| `fold` | transition | 0.7 / 32 | bytes=14951 api=21 |
| `unfold` | transition | 4.2 / 32 | bytes=315071 api=540 rows=10 |
| `tabHistoryFirst` | transition | 14.2 / 32 | bytes=6246333 api=1930 rows=5 frames=172 |
| `tabInsightsFirst` | transition | 17.1 / 32 | bytes=9349165 api=1945 frames=228 |
| `tabDrops` | transition | 6.4 / 32 | bytes=316234 api=541 rows=10 |
| `tabHistory` | transition | 5.2 / 32 | bytes=357014 api=677 rows=5 |
| `tabInsights` | transition | 0.6 / 32 | bytes=17482 api=26 |
| `historyRepaint` | repaint | 4.4 / 32 | bytes=345372 api=665 rows=5 |
| `historyCardOpen` | transition | 6.8 / 32 | bytes=414018 api=695 rows=5 |
| `historyCollapseAll` | transition | 5.7 / 32 | bytes=276733 api=618 |
| `insightsPick` | repaint | 8.9 / 32 | bytes=545231 api=720 |
| `insightsReset` | repaint | 12.1 / 32 | bytes=643887 api=946 |
| `simStart` | transition | 14.1 / 32 | bytes=2335815 api=720 frames=44 lines=3 |
| `page_general` | open | 2.4 / 100 | bytes=357118 api=15 frames=7 widgets=25 |
| `page_general_Simulator` | transition | 0.8 / 32 | bytes=58289 api=2 widgets=3 |
| `page_general_Window` | transition | 0.7 / 32 | bytes=97006 api=2 widgets=7 |
| `page_general_Appearance` | transition | 2.3 / 32 | bytes=488595 api=2 widgets=48 |
| `page_general_Keybindings` | transition | 0.8 / 32 | bytes=105677 api=5 widgets=8 |
| `page_feed` | open | 2.6 / 100 | bytes=929260 api=36 frames=28 widgets=63 |
| `page_feed_Quality` | transition | 1.2 / 32 | bytes=120773 api=2 widgets=9 |
| `page_feed_Items` | transition | 1.2 / 32 | bytes=328375 api=2 widgets=32 |
| `page_feed_Itemlists` | transition | 1.0 / 32 | bytes=154519 api=4 frames=2 widgets=10 |
| `page_feed_Retention` | transition | 1.0 / 32 | bytes=207674 api=2 widgets=17 |
| `page_feed_Rolls` | transition | 1.1 / 32 | bytes=243902 api=2 widgets=23 |
| `page_comparison` | open | 0.6 / 100 | bytes=169070 api=12 frames=4 widgets=10 |
| `page_comparison_Weights` | transition | 0.7 / 32 | bytes=241157 api=11 frames=3 widgets=19 |
| `page_comparison_Unwantedtypes` | transition | 0.9 / 32 | bytes=177132 api=11 frames=3 widgets=12 |
| `page_messages` | open | 0.6 / 100 | bytes=169660 api=12 frames=4 widgets=10 |
| `page_messages_Autoask` | transition | 0.5 / 32 | bytes=83417 api=2 widgets=7 |
| `page_messages_Templates` | transition | 1.9 / 32 | bytes=789384 api=8 widgets=42 |
| `page_window` | open | 4.1 / 100 | bytes=1173653 api=285 frames=34 widgets=47 |
| `page_window_Columns` | transition | 1.2 / 32 | bytes=297087 api=2 widgets=30 |
| `page_window_Startingview` | transition | 1.0 / 32 | bytes=215531 api=2 widgets=21 |
| `page_window_Icons` | transition | 1.2 / 32 | bytes=271612 api=6 widgets=27 |
| `page_alerts` | open | 1.4 / 100 | bytes=248504 api=11 frames=3 widgets=20 |
| `page_alerts_Upgradeglow` | transition | 2.0 / 32 | bytes=669627 api=2 widgets=45 |
| `reportDiagnostics` | frame | 4.3 / 32 | bytes=382847 api=209 frames=17 lines=100 |
| `reportSituation` | frame | 0.3 / 32 | bytes=5836 api=11 lines=4 |
| `reportList` | frame | 1.5 / 32 | bytes=129872 api=205 lines=204 |
| `reportProfile` | frame | 0.1 / 32 | bytes=2076 api=4 lines=3 |
| `reportWhitelist` | frame | 0.2 / 32 | bytes=3705 api=5 lines=3 |
| `reportBlacklist` | frame | 0.2 / 32 | bytes=3708 api=5 lines=3 |

## Item Search

Item Search's budgets (the item hover, ForeverDB and ForeverDB_Full, the recipe table) and its
five `itemSearchTip*` scenarios went with it to Ka0s Item Search (DropWatcher#19); nothing of
Drop Watcher reads ForeverDB.

## In game

`/dw perf` opens the step panel; [`perf-analysis/README.md`](perf-analysis/README.md) is the
capture store and says how a capture becomes a bundle.

The nesting of `evaluate` and `quality.gate` is confirmed in game, not headless: a two-arm capture
whose report reads each bucket observed inside `feed.add` and at top level (an item judged later,
once it loads, is judged outside the bracket) is smoke check DIAG-4, recorded with
`/dev-copilot:wow-perf-analysis` as a `docs/perf-analysis/<YYYYMMDD-HHMMSS>/` bundle. The
`within = "feed.add"` declarations it confirms landed with DW-P24 (LibKa0s Perf 15). DIAG-4 records
the owner's pass (2026-10-23), but no capture in `perf-analysis/` observes the nesting yet; the
bundle is owed until the owner supplies one, and none is ever invented.
