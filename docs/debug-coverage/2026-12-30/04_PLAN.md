# Ka0s Drop Watcher: debug coverage, plan (2026-12-30)

Status: closed

The owner approved all sixteen rows on 2026-12-31, as recommended. They are in one commit, since most of them share
`modules/Pending.lua`, `core/DropWatcher.lua` and the window's files. The check was run again after it:
`docs/debug-coverage/2026-12-31/`.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/LootFeed.lua:add` | yes, 2026-12-31 | no call writes its values out before the gate; with logging off a drop added | DIAG-6 | the DC-1 to DC-16 commit |
| DC-2 | `DEBUG:missing:modules/Window.lua:UpdateVisibility` | yes, 2026-12-31 | the window says when it is shown; the Rolls panel says when it is shown | DIAG-6 | the DC-1 to DC-16 commit |
| DC-3 | `DEBUG:missing:modules/Window.lua:maybeAutoOpen` | yes, 2026-12-31 | a drop that does not open the window says why | DIAG-6 | the DC-1 to DC-16 commit |
| DC-4 | `DEBUG:missing:modules/Pending.lua:linger` | yes, 2026-12-31 | a roll names its item; a roll nobody took | DIAG-6 | the DC-1 to DC-16 commit |
| DC-5 | `DEBUG:missing:modules/History.lua:Clear` | yes, 2026-12-31 | purging the history and deleting a profile | - | the DC-1 to DC-16 commit |
| DC-6 | `DEBUG:missing:core/DropWatcher.lua:OnInitialize` | yes, 2026-12-31 | purging the history and deleting a profile | DIAG-6 | the DC-1 to DC-16 commit |
| DC-7 | `DEBUG:missing:diagnostics:pending` | yes, 2026-12-31 | diagnostics: the pending section | DIAG-6 | the DC-1 to DC-16 commit |
| DC-8 | `DEBUG:missing:core/DropWatcher.lua:PressAsk` | yes, 2026-12-31 | a press refused before the messaging edge; the Rolls panel says when it is shown | - | the DC-1 to DC-16 commit |
| DC-9 | `DEBUG:missing:modules/Pending.lua:OnStartRoll` | yes, 2026-12-31 | a roll popup not taken in | - | the DC-1 to DC-16 commit |
| DC-10 | `DEBUG:missing:modules/AutoAsk.lua:Consider` | yes, 2026-12-31 | a drop good enough for Auto-ask and left out | - | the DC-1 to DC-16 commit |
| DC-11 | `DEBUG:missing:modules/TradeTimer.lua:sweep` | yes, 2026-12-31 | the trade time running out (Retail) | - | the DC-1 to DC-16 commit |
| DC-12 | `DEBUG:missing:modules/LootFeed.lua:add:trim` | yes, 2026-12-31 | a full list says once | - | the DC-1 to DC-16 commit |
| DC-13 | `DEBUG:missing:modules/HistoryRetention.lua:LoginPrune` | yes, 2026-12-31 | the login prune and the first-run skin picker | - | the DC-1 to DC-16 commit |
| DC-14 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | yes, 2026-12-31 | the login prune and the first-run skin picker | - | the DC-1 to DC-16 commit |
| DC-15 | `DEBUG:noise:modules/Pending.lua:update` | yes, 2026-12-31 | a roll names its item | DIAG-6 | the DC-1 to DC-16 commit |
| DC-16 | `DEBUG:noise:core/DropWatcher.lua:OnSharedFeatureEvent` | yes, 2026-12-31 | the same caught error is one line | - | the DC-1 to DC-16 commit |

A test is named by the start of its case in `tests/test_debug_rows.lua` (without `debug: `). Before the change all sixteen
of its cases fail. A dash under smoke row means the headless test is enough. DIAG-6 is in `docs/smoke-tests.md`, for the
owner to run.

## Before and after

Made headless by the script in `02_COVERAGE.md`, on the commit before the rows and on the tree with them.

| | Retail before | Retail after | WoW Forever before | WoW Forever after |
|---|---|---|---|---|
| A normal session | 138 | 162 | 116 | 140 |
| Steady state | 515 | 415 | 515 | 415 |
| 100 changes to one open roll (DC-15) | 100 | 0 | 100 | 0 |
| The report (of 1200) | 114 | 116 | 115 | 117 |
| The report while disabled | 91 | 92 | 91 | 92 |
| Texts built at the addon's debug calls with logging off (DC-1) | 531 | 0 | 493 | 0 |

The 415 left in steady state are 100 pulls: combat and what the game then allows, each a real change.

## Where the change differs from the fix list

- DC-2 adds two reasons for the Rolls panel, `off in settings` and `no room beside the window`, and keeps the window's
  lines in a new file, `modules/WindowLog.lua`, because `modules/Window.lua` is at its line limit.
- DC-4 also says `gone from the loot history` for a roll the game drops before it ends.
- DC-7 prints `popup=yes` where the list had `mine=yes`, and adds the leader's roll and the number of changes.
- DC-10 also has the reason `older`, for a drop from before Auto-ask was turned on.
- DC-7 moves the report's line ceiling in `tests/perf_budgets.lua` from 111 to 113. WoW Forever's figure is 112. Its other
  ceilings did not move.
