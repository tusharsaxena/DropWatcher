# Ka0s Drop Watcher: debug coverage, inventory (2026-12-30)

- **Standard:** v2.153.1
- **Evaluated:** d69ad06eef59c6e15f7cf42d1b9129fcfe2578d8
- **Clients:** Retail and WoW Forever (roster). One codebase; every row is for both unless it says otherwise.
- **LibKa0s:** v1.150.0, read from the vendored files.
- **Earlier bundles:** none. The newest audit (`docs/audits/2026-12-30/`) files no debug-logging deviation.
- **Read in the standard:** `debug-logging` whole; `releasing-§2` B18 and W7; anti-patterns #90 and #91. The other sections
  the check names were not read for this bundle.
- **Commit gate:** Retail 2833 passed, 0 failed, 6 skipped; WoW Forever 2721 passed, 0 failed, 113 skipped, in order and in parallel;
  luacheck 0 warnings, 0 errors in 281 files; the seed tools' 14 tests pass.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace today |
|---|---|---|---|
| F1 login: saved settings upgraded, drops restored after a reload, old history pruned | main | `core/DropWatcher.lua:761`, `modules/FeedRestore.lua:155`, `modules/HistoryRetention.lua:209` | `[Migrate]`, `[Init]`, `[Launcher]`, `[FEED]`; a prune waiting for combat is silent (DC-13) |
| F2 where you are, and whether it is watched | main | `modules/Situations.lua:162` | `[SIT]`, on change, with the event |
| F3 group members and their gear read | main | `modules/Roster.lua:164`, `modules/Inspect.lua:177` | `[ROSTER]`, `[INSPECT]` with the reason of a failure |
| F4 loot line, or loot history, to a drop | main | `modules/LootParser.lua:294`, `modules/LootFeed.lua:303` | `[PARSE]`, `[ITEM]`, `[FEED]`, `[QUAL]`, each refusal with its reason (DC-1); the oldest drop leaving a full list is silent (DC-12) |
| F5 verdicts and the trade estimate, and judging again | main | `modules/FeedRejudge.lua:187`, `modules/FeedJudge.lua:285` | `[FEED]`, `[EVAL]`, `[SCORE]`, `[GEAR]` |
| F6 group rolls and master loot, before anyone has the item | main | `modules/Pending.lua:87`, `modules/PendingML.lua:119` | `[PENDING]`, by number; not how a roll ended (DC-4), nor why a popup was not taken in (DC-9); repeats (DC-15) |
| F7 the window opens, hides and closes by itself | main | `modules/Window.lua:859`, `modules/Window.lua:994`, `modules/WindowAutoClose.lua:115` | `[UI]` for an auto-open and an auto-close; nothing for the rest (DC-2, DC-3) |
| F8 the Rolls panel beside it | main | `modules/RollsPanel.lua:772` | one line for finished rolls; showing and hiding are silent (DC-2) |
| F9 toasts | main | `modules/Toast.lua:601` | `[UI]` queued, shown, held for combat, gone |
| F10 ask, offer and announce, sent, held or refused | main | `modules/Asks.lua:388`, `core/DropWatcher.lua:369` | `[MSG]`, with the reason; a press refused before it gets there is in chat only (DC-8) |
| F11 Auto-ask | minor | `modules/AutoAsk.lua:169` | `[MSG]` from scheduled on; not why a good drop was left out (DC-10) |
| F12 your own drops' trade time | main | `modules/TradeTimer.lua:174` | `[TRADE]` scan, warning; the end is silent (DC-11) |
| F13 history: written, declined, traded, purged | main | `modules/History.lua:832` | `[FEED]`, `[TRADE]`; Purge history is silent (DC-5) |
| F14 messages, inspecting and trading blocked by the game | main | `modules/Restrictions.lua:161` | `[RES]`, on change |
| F15 a setting written, reset | main | `settings/Schema.lua:328` | `[Set]` |
| F16 profile switched, copied, reset, deleted | main | `core/DropWatcher.lua:738` to `core/DropWatcher.lua:781` | `[Profile]`, `[Set]`; a deleted profile is silent (DC-6) |
| F17 disabled and enabled | main | `core/DropWatcher.lua:145`, `core/DropWatcher.lua:165` | `[Lifecycle]`, `[Set]` |
| F18 test mode and simulation | minor | `core/DropWatcher.lua:199`, `modules/Sim.lua:165` | `[State]`, `[SIM]`; a refusal is in chat only (DC-8) |
| F19 first-run skin picker and notice | minor | `core/SkinSetup.lua:591` | held for combat is silent (DC-14) |
| F20 one part raising on an event another part shares | minor | `core/DropWatcher.lua:69`, `core/CoreSetup.lua:46` | one line per raise, so per event (DC-16) |

## The addon's own lines

| Tag | Where |
|---|---|
| `[Init]` | `core/DropWatcher.lua:74`, `:792`, `:793`; `core/VerdictSetup.lua:176` |
| `[State]` | `core/DropWatcher.lua:208`, `:684`, `:695`; `modules/TestMode.lua:242` |
| `[Profile]` | `core/DropWatcher.lua:739` |
| `[Set]` | `core/DropWatcher.lua:744`, `:752`, `:754`; `settings/Schema.lua:328` |
| `[SIT]` | `modules/Situations.lua:162`; `modules/LootSpec.lua:68`, `:75` |
| `[RES]` | `modules/Restrictions.lua:161` |
| `[ROSTER]` | `modules/Roster.lua:164` |
| `[INSPECT]` | `modules/Inspect.lua:177`, `:307`, `:482`, `:603` |
| `[PARSE]` | `modules/LootParser.lua:137`, `:139`, `:294`, `:297` |
| `[FEED]` | `modules/LootFeed.lua:313`, `:427`, `:565`, `:586`, `:608`, `:627`, `:641`, `:650`; `modules/FeedCounts.lua:34`, `:61`; `modules/FeedRejudge.lua:224`; `modules/FeedRestore.lua:155`, `:183`; `modules/History.lua:825`; `modules/HistoryRetention.lua:204`, `:225`; `modules/Session.lua:84`, `:86`, `:109` |
| `[QUAL]` | `modules/FeedCounts.lua:37` |
| `[EVAL]` | `modules/FeedRejudge.lua:177`, `:187`, `:279`; `modules/CollectFeed.lua:49` |
| `[SCORE]` | `modules/FeedRejudge.lua:67`, `:83` |
| `[TRADE]` | `modules/TradeTimer.lua:170`; `modules/TradeHelper.lua:65`, `:104`; `modules/FeedRejudge.lua:134`; `modules/History.lua:930`, `:956` |
| `[MSG]` | `modules/Asks.lua:363`, `:372`, `:388`, `:416`, `:500`, `:515`, `:564`, `:610`, `:627`, `:697`; `modules/AutoAsk.lua:182`, `:198`, `:236`, `:244`, `:249`, `:253`, `:315`, `:326`, `:334`; `modules/DetailCard.lua:829`; `core/DropWatcher.lua:330` |
| `[PENDING]` | `modules/Pending.lua:88`, `:273`; `modules/PendingML.lua:74`, `:84`, `:139`, `:155` |
| `[POPUP]` | `modules/RollPopup.lua:497`, `:548` |
| `[UI]` | `modules/Window.lua:699`, `:749`, `:999`; `modules/WindowAutoClose.lua:115`, `:195`; `modules/WindowCompact.lua:400`, `:414`, `:422`, `:464`; `modules/CompactChrome.lua:306`, `:316`, `:445`; `modules/WindowFilterBar.lua:299`; `modules/WindowGroup.lua:203`, `:222`; `modules/WindowInsights.lua:90`, `:166`, `:335`; `modules/RollsPanel.lua:201`; `modules/OfferPanel.lua:488`; `modules/Toast.lua:527`, `:608`, `:626`, `:705`, `:712`, `:745`, `:754`, `:790`; `core/DropWatcher.lua:487`, `:661` |
| `[SIM]` | `modules/Sim.lua:165`, `:196`, `:353`; `modules/SimEvents.lua:461`, `:653`, `:775`; `modules/SimPool.lua:324`, `:396`; `modules/SimRoster.lua:342`; `modules/SimScenario.lua:182`, `:217`; `modules/SimWorld.lua:283`, `:287`; `core/DropWatcher.lua:104` |

The library writes `[Debug]`, `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]`, `[Set]`, `[ITEM]`, `[GEAR]`, `[EVAL]`, `[SCORE]`, `[SIM]`,
`[Skin]`, `[TIMING]`, `[Perf]` and `[Diag]` through the sinks the addon passes it.

## The report's sections (`modules/Diagnostics.lua:521`)

| Section | What it prints |
|---|---|
| identity, state, settings | schema versions, profile, the holds, the situation; what differs from the defaults |
| window | built, shown, should show, layout, points and sizes, tab, minimized; the toast's state |
| situation, restrictions | where you are and the inputs read; what the game allows now |
| roster, inspect, gear | each member; the queue and each result; your own worn items |
| feed, drops | counts by reason, the encounter, the quality gate, the history; the latest drops with both verdicts and the trade estimate |
| trade, scoring, messaging | live timers; the scorer; asks by state, Auto-ask's counts |
| sim, registration, integrations, timing | the simulation; events and refusals; optional addons; how long opens took |

There is no section for the rolls and master-loot items still open (DC-7).
