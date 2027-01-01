# Ka0s Drop Watcher: debug coverage, fix list (2026-12-30)

Every row is for both clients. None is in the newest audit (`docs/audits/2026-12-30/`).

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/LootFeed.lua:add` | F4, F10 | `modules/LootFeed.lua:313`, `modules/LootParser.lua:139`, `modules/FeedCounts.lua:33`, `modules/Asks.lua:388`, `modules/Pending.lua:88`, and the other debug calls that call `tostring` or join text in their arguments | debug-logging-§4 |
| DC-2 | `DEBUG:missing:modules/Window.lua:UpdateVisibility` | F7, F8 | `modules/Window.lua:859`, `modules/RollsPanel.lua:772` | debug-logging-§8 |
| DC-3 | `DEBUG:missing:modules/Window.lua:maybeAutoOpen` | F7 | `modules/Window.lua:995`, `modules/Window.lua:998` | debug-logging-§8 |
| DC-4 | `DEBUG:missing:modules/Pending.lua:linger` | F6 | `modules/Pending.lua:88`, `modules/Pending.lua:211`, `modules/Pending.lua:193` | debug-logging-§8 |
| DC-5 | `DEBUG:missing:modules/History.lua:Clear` | F13 | `modules/History.lua:832` | debug-logging-§8 |
| DC-6 | `DEBUG:missing:core/DropWatcher.lua:OnInitialize` | F16 | `core/DropWatcher.lua:779` to `core/DropWatcher.lua:781` | debug-logging-§8, §10 |

| Row | Before | After, with an example | Fires | Change in the counts | Test |
|---|---|---|---|---|---|
| DC-1 | With logging off, 28 debug calls of the 92 that name a function or join text still turned values into text, 531 times in the measured session. A drop added also writes out both verdicts and the estimate | The values go in as they are, and the console turns them into text only when logging is on. The three texts that need work (verdict, estimate, a joined list) are built behind the check. Every line reads the same | as today | none | the measured session with logging off builds no text at any debug call; the existing line tests stay as they are |
| DC-2 | Nothing says the window or the Rolls panel was shown or hidden, or why. A window hidden by Visibility in combat looks the same as one the player closed | `[UI] window shown`, `[UI] window hidden: closed`, `[UI] window hidden: in combat (visibility outOfCombat)`, `[UI] window kept hidden: visibility never`; `[UI] rolls panel shown`, `[UI] rolls panel hidden: dismissed` | on change | about 10 more in the normal session; none in steady state except one per edge of a pull when Visibility follows combat | each reason played once; 100 repaints write nothing |
| DC-3 | A drop that opens the window has a line. One that does not, because Auto-open is off for everything or for this kind of content, has none | `[UI] no auto-open in dungeon: Auto-open is off`, `[UI] no auto-open in delve: off for this content` | on change, per kind of content | 1 more in the normal session | both reasons, then 100 more drops: one line each |
| DC-4 | `[PENDING] item 2: rolls`, then `[PENDING] item 2: closed`. The item is never named, and a roll everyone passed or whose time ran out reads like any other change | `[PENDING] item 2 [Item 305]: open`, `[PENDING] item 2: everyone passed`, `[PENDING] item 3: time ran out`, `[PENDING] item 1: closed (won by Brakk)` | per event, as today | none | a roll won, one everyone passes and one that runs out, each with its words |
| DC-5 | Purge history empties the saved history of the whole account and writes no line. Pruning by age does write one | `[FEED] history: purged 42 groups (310 drops)` | per purge | 1 more in the normal session | a purge with groups: one line with the counts |
| DC-6 | Switching, copying and resetting a profile each write a line. Deleting one does not | `[Profile] deleted 'Alt'` | per deletion | 1 more in the normal session | a deleted profile: one line |

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-7 | `DEBUG:missing:diagnostics:pending` | F6 | `modules/Diagnostics.lua:521` | debug-logging-§15 |
| DC-8 | `DEBUG:missing:core/DropWatcher.lua:PressAsk` | F10, F18 | `core/DropWatcher.lua:204`, `core/DropWatcher.lua:369`, `core/DropWatcher.lua:430`, `core/DropWatcher.lua:470`, `core/DropWatcher.lua:545`, `core/DropWatcher.lua:578`, `core/DropWatcher.lua:636`, `modules/RollsPanel.lua:883` | debug-logging-§8 |
| DC-9 | `DEBUG:missing:modules/Pending.lua:OnStartRoll` | F6 | `modules/Pending.lua:348`, `modules/Pending.lua:291`, `modules/PendingML.lua:119` | debug-logging-§8 |
| DC-10 | `DEBUG:missing:modules/AutoAsk.lua:Consider` | F11 | `modules/AutoAsk.lua:175` | debug-logging-§8 |
| DC-11 | `DEBUG:missing:modules/TradeTimer.lua:sweep` | F12 | `modules/TradeTimer.lua:182` | debug-logging-§8 |
| DC-12 | `DEBUG:missing:modules/LootFeed.lua:add:trim` | F4 | `modules/LootFeed.lua:309` | debug-logging-§8 |
| DC-13 | `DEBUG:missing:modules/HistoryRetention.lua:LoginPrune` | F1 | `modules/HistoryRetention.lua:218` | debug-logging-§8 |
| DC-14 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | F19 | `core/SkinSetup.lua:600`, `core/SkinSetup.lua:637` | debug-logging-§8 |
| DC-15 | `DEBUG:noise:modules/Pending.lua:update` | F6 | `modules/Pending.lua:240` | debug-logging-§9 |
| DC-16 | `DEBUG:noise:core/DropWatcher.lua:OnSharedFeatureEvent` | F20 | `core/DropWatcher.lua:74`, `core/CoreSetup.lua:51` | debug-logging-§9 |

| Row | Before | After, with an example | Fires | Change in the counts | Test |
|---|---|---|---|---|---|
| DC-7 | The report has no section for the rolls and master-loot items still open, or for your roll popups | `pending: open=2 popups=1 ticker=on`, then one line per item: `pending: 2 roll [Item 305] state=open leader=Brakk mine=yes age=12s` | in the report | 2 to 12 lines of the report | an open roll, a master-loot item, and none |
| DC-8 | A press refused before it reaches the message code is told in chat only: the drop is gone, it is yours, you are alone, the addon is disabled, test mode in combat, the Rolls panel is off | `[MSG] refused offer, drop 5: alone`, `[State] test mode refused: combat`, `[UI] rolls panel refused: off in settings` | per refused press | 2 more in the normal session | each refusal played once |
| DC-9 | Your roll popup that the game describes with nothing, or that matches no open roll, is dropped or waits without a word. So does a roll with no item link, and a corpse opened under master loot with nothing at the threshold | `[PENDING] popup 77: no details from the game`, `[PENDING] popup 78 [Item 320]: no open roll for it yet`, `[PENDING] roll 2902:4: no item link`, `[PENDING] master loot: 0 of 3 items at the threshold` | per popup; per corpse opened; the roll once per key | none when a popup is matched | each cause played once |
| DC-10 | With Auto-ask on, a drop good enough to ask for can still be left out: nobody to ask, already asked, already received. No line says so | `[MSG] auto-ask skipped: drop 8 (asked)` | once per drop and reason, only for a drop that is good enough | none in the normal session | each reason once; an update of the same drop writes nothing more |
| DC-11 | The warning before the trade time runs out has a line. The moment it runs out, when the drop stops being tradeable, has none | `[TRADE] trade time over: drop 5 [Item 302]` | once per drop | none in the normal session | one timer run out: one line |
| DC-12 | The list holds 200 drops. The next one pushes the oldest out without a line | `[FEED] list full (200): the oldest drop leaves with each new one` | once per session and list | none in the normal session | 201 drops, then 50 more: one line |
| DC-13 | The clean-up of old history after login waits while you are in combat, and says nothing until it runs | `[FEED] history: login prune held: in combat` | once per login that waits | none in the normal session | login in combat with three retries: one line, then the usual one |
| DC-14 | The first-run skin picker, or the skin notice, held because you are in combat leaves no line | `[Skin] picker held: in combat`, `[Skin] notice held: in combat` | once per hold | none in the normal session | the picker asked for in combat |
| DC-15 | Each member who rolls or passes writes the same `[PENDING] item 4: rolls`: 100 changes gave 100 identical lines, and a raid with several rolls up writes one per member per item | No line per change. The line that ends the roll counts them: `[PENDING] item 4: closed (won by Brakk, 25 changes)` | per roll, at its end | 100 fewer of the 515 steady-state lines | 100 changes to one roll: no line until it ends, then one |
| DC-16 | If a part of the addon raises an error on a frequent event, the log gets the same line each time it fires | Once per part and error. The error itself still goes to the game's error handler every time | once per distinct error | none unless something raises | the same error 100 times: one line; a second error: one more |

**Better left untraced** (to go in `docs/debug.md` under `## Not traced on purpose` with the ruling):

- Chat lines that are not loot. The report counts them.
- Each repaint, and each pass of the bag scan that finds the same as before.
- A drop that is not good enough for a toast or for Auto-ask. Its own line gives the verdict.
- A roll you get no popup for, which opens no window.
- A click that stops the window from closing by itself. An `auto-close armed` line with no `auto-close` after it means that.
- A send held in the middle of a run of queued messages. The `[RES]` line at that moment names what stopped it.

## For LibKa0s

No new finding. Three known ones reach this addon and are already asked about by other addons' bundles of today, so they are
not asked again: `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (hit in the measuring run with logging off),
`DEBUG:unsafe:LibKa0s/Stepper.lua:log` and `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted`.

## Side findings

- `docs/debug.md` has no `## Not traced on purpose` heading. A ruling that leaves a flow untraced should add it.
- `docs/debug.md` describes the automatic ask as sent. It is prompted and waits for your click, as the line itself says
  (`modules/AutoAsk.lua:253`).
