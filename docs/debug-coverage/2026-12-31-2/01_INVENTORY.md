# Ka0s Drop Watcher: debug coverage, inventory (2026-12-31, second check)

- **Standard:** v2.154.0
- **Evaluated:** dfb66e2d4bbb9ffe794a450a925fa513d7961bc1
- **Clients:** Retail and WoW Forever (roster). One codebase; every row is for both unless it says otherwise.
- **LibKa0s:** v1.152.0, read from the vendored files.
- **Earlier bundles:** `docs/debug-coverage/2026-12-30/` and `docs/debug-coverage/2026-12-31/`, both closed. The two rows of the
  second one are built, in the commit evaluated here.
- **Since the second bundle:** the message boxes store on Enter again, as plain settings boxes; a faint toast keeps its test and
  simulation strips solid; the grayed settings say what they need; and those two rows. None adds a flow.
- **Read in the standard:** `debug-logging`, unchanged since v2.153.1; `releasing-§2` B18 and W7.
- **Commit gate:** Retail 2864 passed, 0 failed, 6 skipped; WoW Forever 2751 passed, 0 failed, 114 skipped, in order and in
  parallel (four shards); luacheck 0 warnings, 0 errors in 286 files; the seed tools' 14 tests pass; no function above CCN 15.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace |
|---|---|---|---|
| F1 login: saved settings upgraded, drops restored after a reload, old history pruned | main | `core/DropWatcher.lua:783`, `modules/FeedRestore.lua:155`, `modules/HistoryRetention.lua:213` | `[Migrate]`, `[Init]`, `[Launcher]`, `[FEED]`, a prune held for combat included |
| F2 where you are, and whether it is watched | main | `modules/Situations.lua:162` | `[SIT]`, on change, with the event |
| F3 group members and their gear read | main | `modules/Roster.lua:164`, `modules/Inspect.lua:178` | `[ROSTER]`, `[INSPECT]` with the reason of a failure |
| F4 loot line, or loot history, to a drop | main | `modules/LootParser.lua:294`, `modules/LootFeed.lua:313` | `[PARSE]`, `[ITEM]`, `[FEED]`, `[QUAL]`, each refusal with its reason, and a full list |
| F5 verdicts and the trade estimate, and judging again | main | `modules/FeedRejudge.lua:188`, `modules/FeedJudge.lua:198` | `[FEED]`, `[EVAL]`, `[SCORE]`, `[GEAR]`; an error in the estimate with its message |
| F6 group rolls and master loot, before anyone has the item | main | `modules/Pending.lua:256`, `modules/PendingML.lua:133` | `[PENDING]`: the item, your popup, how it ended and after how many changes, what was not taken in |
| F7 the window opens, hides and closes by itself | main | `modules/Window.lua:860`, `modules/Window.lua:995`, `modules/WindowAutoClose.lua:115` | `[UI]`: shown, hidden, kept hidden, opened by itself or not, each with its reason |
| F8 the Rolls panel beside it | main | `modules/RollsPanel.lua:820` | `[UI]`: shown, hidden, kept hidden, refused, each with its reason |
| F9 toasts | main | `modules/Toast.lua:639` | `[UI]` queued, shown, held for combat, gone |
| F10 ask, offer and announce, sent, held or refused | main | `modules/Asks.lua:391`, `core/DropWatcher.lua:338` | `[MSG]`, with the reason, a press refused early included |
| F11 Auto-ask | minor | `modules/AutoAsk.lua:179` | `[MSG]`: scheduled, left out and why, canceled, held, prompted |
| F12 your own drops' trade time | main | `modules/TradeTimer.lua:182` | `[TRADE]` scan, warning, over |
| F13 history: written, declined, traded, purged | main | `modules/History.lua:832` | `[FEED]`, `[TRADE]` |
| F14 messages, inspecting and trading blocked by the game | main | `modules/Restrictions.lua:161` | `[RES]`, on change |
| F15 a setting written, reset | main | `settings/Schema.lua:328` | `[Set]`, the new toast and comparison rows and a template included |
| F16 profile switched, copied, reset, deleted | main | `core/DropWatcher.lua:755` to `core/DropWatcher.lua:804` | `[Profile]`, `[Set]` |
| F17 disabled and enabled | main | `core/DropWatcher.lua:145` | `[Lifecycle]`, `[Set]` |
| F18 test mode and simulation | minor | `core/DropWatcher.lua:205`, `modules/Sim.lua:165` | `[State]`, `[SIM]`, a refusal included |
| F19 first-run skin picker and notice | minor | `core/SkinSetup.lua:600` | `[Skin]` when held for combat |
| F20 one part raising on an event another part shares | minor | `core/CoreSetup.lua:44` | once per part and error |

Six small flows write nothing on purpose: `docs/debug.md`, `## Not traced on purpose` (ruled 2026-12-31).

## The addon's own lines

| Tag | Where |
|---|---|
| `[Init]` | `core/DropWatcher.lua:74`, `:815`, `:816`; `core/VerdictSetup.lua:176` |
| `[State]` | `core/DropWatcher.lua:205`, `:210`, `:701`, `:712`; `modules/TestMode.lua:243` |
| `[Profile]` | `core/DropWatcher.lua:756`, `:778` |
| `[Skin]` | `core/SkinSetup.lua:600`, `:639` |
| `[Set]` | `core/DropWatcher.lua:761`, `:769`, `:771`; `settings/Schema.lua:328` |
| `[SIT]` | `modules/Situations.lua:162`; `modules/LootSpec.lua:68`, `:75` |
| `[RES]` | `modules/Restrictions.lua:161` |
| `[ROSTER]` | `modules/Roster.lua:164` |
| `[INSPECT]` | `modules/Inspect.lua:178`, `:308`, `:483`, `:604` |
| `[PARSE]` | `modules/LootParser.lua:137`, `:139`, `:294`, `:297` |
| `[FEED]` | `modules/Session.lua:84`, `:86`, `:109`; `modules/FeedCounts.lua:34`, `:62`; `modules/LootFeed.lua:307`, `:309`, `:438`, `:576`, `:597`, `:619`, `:638`, `:652`, `:661`; `modules/FeedRejudge.lua:226`; `modules/History.lua:825`, `:837`; `modules/HistoryRetention.lua:205`, `:220`, `:229`; `modules/FeedRestore.lua:155`, `:183` |
| `[QUAL]` | `modules/FeedCounts.lua:38` |
| `[EVAL]` | `modules/CollectFeed.lua:49`; `modules/FeedRejudge.lua:177`, `:188`, `:281` |
| `[SCORE]` | `core/VerdictViews.lua:208`; `modules/FeedRejudge.lua:67`, `:83` |
| `[TRADE]` | `modules/FeedRejudge.lua:134`; `modules/TradeRules.lua:159`, through `NS.DebugError`; `modules/TradeTimer.lua:170`, `:178`, `:364`; `modules/TradeHelper.lua:65`, `:104`; `modules/History.lua:933`, `:959` |
| `[MSG]` | `core/DropWatcher.lua:332`, `:339`, `:654`, `:660`, `:671`; `modules/Asks.lua:363`, `:372`, `:389`, `:391`, `:420`, `:504`, `:519`, `:568`, `:614`, `:631`, `:701`; `modules/DetailCard.lua:829`; `modules/AutoAsk.lua:173`, `:196`, `:212`, `:250`, `:258`, `:263`, `:267`, `:329`, `:340`, `:348` |
| `[PENDING]` | `modules/Pending.lua:95`, `:97`, `:108`, `:118`, `:322`, `:341`, `:402`, `:405`; `modules/PendingML.lua:74`, `:84`, `:133`, `:148`, `:164` |
| `[POPUP]` | `modules/RollPopup.lua:497`, `:548` |
| `[UI]` | `core/DropWatcher.lua:499`, `:678`; `modules/WindowLog.lua:28`, `:30`, `:32`, `:38`, `:44`, `:54`; `modules/Window.lua:700`, `:750`; `modules/WindowCompact.lua:400`, `:414`, `:422`, `:464`; `modules/WindowAutoClose.lua:115`, `:195`; `modules/WindowFilterBar.lua:300`, `:742`; `modules/WindowGroup.lua:204`, `:223`; `modules/OfferPanel.lua:488`; `modules/WindowInsights.lua:90`, `:166`, `:335`; `modules/CompactChrome.lua:306`, `:316`, `:445`; `modules/Toast.lua:541`, `:639`, `:671`, `:750`, `:758`, `:792`, `:801`, `:837`; `modules/RollsPanel.lua:201`, `:785`, `:813`, `:820`, `:908`, `:913`, `:918` |
| `[SIM]` | `core/DropWatcher.lua:104`; `modules/Sim.lua:165`, `:196`, `:353`; `modules/SimRoster.lua:342`; `modules/SimPool.lua:332`, `:405`; `modules/SimWorld.lua:283`, `:287`; `modules/SimEvents.lua:461`, `:653`, `:775`; `modules/SimScenario.lua:182`, `:217` |

The library writes `[Debug]`, `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]`, `[Set]`, `[ITEM]`, `[GEAR]`, `[EVAL]`, `[SCORE]`, `[SIM]`,
`[Skin]`, `[TIMING]`, `[Perf]` and `[Diag]` through the sinks the addon passes it.

## The report's sections (`modules/Diagnostics.lua:559`)

| Section | What it prints |
|---|---|
| identity, state, settings | schema versions, profile, the holds, the situation; what differs from the defaults |
| window | built, shown, should show, layout, points and sizes, tab, minimized; the toast's state |
| situation, restrictions | where you are and the inputs read; what the game allows now |
| roster, inspect, gear | each member; the queue and each result; your own worn items |
| feed, drops | counts by reason, the encounter, the quality gate, the history; the latest drops with both verdicts and the trade estimate |
| pending | the rolls and master-loot items not yet assigned, each with its leader, your popup and its changes |
| trade, scoring, messaging | live timers; the scorer; asks by state, Auto-ask's counts |
| sim, registration, integrations, timing | the simulation; events and refusals; optional addons; how long opens took |
