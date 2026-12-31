# Debug — Ka0s Drop Watcher

The console is LibKa0s-DebugLog's, built from the descriptor in `core/DebugLogSetup.lua`. The
logging flag is `NS.State.debug`: session-only, default off, never saved, independent of the window.

## Commands

| Command | What it does |
|---|---|
| `/dw debug` | open or close the console window; logging is untouched |
| `/dw debug on` / `off` | turn logging on or off for this session |
| `/dw diagnostics` | write the diagnostics report to the console |
| `/dw debug diagnostics` | the same report; `diagnostics` is tested first |

No other name runs the report: there is no `diag`, `dump` or other alias.

## Report verbs (debug-logging-§15)

A report is a multi-line read-out asked for by name. Each one writes to the console, not chat,
through the library's `NS.DebugLog:Report` (AD-79-DW, LibKa0s#79): a `/dw <title>` header, then the
lines, under the `Report` tag, written whether or not logging is on (the flag is left as it was);
the console opens if it is hidden; chat gets exactly one pointer line, `<title>: N lines written to
the debug console. Use Copy to share it.` A usage or refusal line stays in chat and writes nothing.
Without LibKa0s the lines print to chat with no pointer.

| Command | Report title | What it writes |
|---|---|---|
| `/dw situation` | `situation` | the situation with its Track, Auto-open and Quality, then the classifier's inputs |
| `/dw whitelist list` (or `/dw whitelist`) | `whitelist list` | `Always watch (n)`, then one line per entry or `(none)` |
| `/dw blacklist list` (or `/dw blacklist`) | `blacklist list` | `Never watch (n)`, the same |

The diagnostics report keeps its own pointer line. `/dw list` (every setting) stays in chat, by the
owner's ruling, as do `scan` and every other one-line answer.

## The diagnostics report (debug-logging-§14)

Both forms run the same report, also reachable from the console's orange **Diagnostics** link. It
runs while the addon is disabled, **turns debug logging on for the session** before it writes when
it is off, **appends** after whatever the console already holds and never clears it, and stays under
the library's cap (a `truncated` line says when it was reached). The library writes the markers, the
identity header (client build, locale, the debug flag, both combat reads, the running LibKa0s minors,
the `[Init]` line) and wraps each section in its own `pcall`.

The addon's sections (`modules/Diagnostics.lua`), in order:

| Section | What it reports |
|---|---|
| `identity` | schema stored and in code, the profile, `enabled`, whether stood down, the latch's holds |
| `state` | design spec §13's State line: `enabled`, the situation classified now, test mode, the restriction in force and the asks queued (`state: enabled=… situation=… testMode=… restriction=… queuedSends=…`) |
| `settings` | every setting that differs from its default, and `enabled` always |
| `window` | built, shown and the show decision; the player's choice, test mode, visibility, lock; the stored point and size; the active tab, whether it is minimized and its `n new` count; the toast: on or off, built, shown and its first drop, how many wait, whether combat holds them, and its stored point; the stack and its direction in force and how many are on screen (`toast: stack=3 grow=DOWN visible=2`, DW-T2), and while any are, their drop ids from the first (`toast: on screen 1, 2`); while toasts wait, their drop ids in queue order (`toast: queue 4, 7`) |
| `situation` | the situation classified now and the last one announced, its track, auto-open and quality settings, and the classifier inputs read live |
| `restrictions` | the four answers now (reason, can send chat, can inspect, can trade), every reason in effect (the Map type included) and the answers last announced, the combat flag last |
| `roster` | the group as last read (stored state, so the report never triggers a read): the member count, then per member the Name-Realm, unit token, classFile, online state, specID and whether it is the player |
| `inspect` | the inspect broker (stored state): the queue's length, the GUID in flight, whether it is parked and the spacing left, then per member asked about the status, reason, spec, slots read, age and whether it is stale |
| `gear` | your gear snapshot as last read (stored state, so the report never triggers a read): your class, spec, hand flags and the items still loading, then per slot the worn item level and quality (or `empty`, `loading`) and the best owned level when it is not the worn item |
| `feed` | what the loot parser has read since login (stored state): the lines turned into loot (`hits`), ignored, rejected (upgrade and crafting echoes) and secret, and the last loot seen with its age, kind and looter; then the feed's drops (others' `group` and your own `mine`, the test feed, the groups, the reports merged, the drops still loading), the drops hidden by reason, the encounter and keystone run in progress (and the last encounter's id, whether it ended and whether it was a kill), and the quality mode in force here with its threshold (one per slot, compact, for the per-slot mode); the History kept (`feed: history groups=… drops=…/<ceiling> keep=<days>d session=… trade=open\|accepted\|none`); then the item kinds that are on, in the categories' order (`collect: on equipment, tierToken, mount, …`), and the size of each item list (`collect: whitelist=1 blacklist=2`) |
| `drops` | the receipts the feed hid and refused, by reason (`drops: hidden notWatched=2, quality=1`, `drops: refused pushed=1`; feedback-2 spec §0: nothing is dropped silently), then one line per live drop, newest first, the newest 20 (ui spec §0): its id, its sources, the stored link's item string and whether it is complete (bonus or modifier data), its item kind (`kind=<category>`, `none` for an item of no kind), the item level and where it came from (`detailed`, `base`, or `current` from its bag item), the quality and where it came from (`item`, `link`, or `location` from its bag item), whether it is yours and whether a bag item matched it (`drops: 3 sources=chat,encounter item=item:159617:… complete=true kind=equipment ilvl=311 (current) quality=4 (location) mine=true bag=yes`), for a tier token a line naming the slot it makes and the rung that read it (`drops: 3 token slot=INVTYPE_HAND source=use`; the source is `table`, `use`, `name` or `any`, TT-1), and a second line with its looter, both verdicts with their item-level differences (and an off-spec part's verdict and spec when your spec can't use it) and the trade estimate with its reason (`drops: 3 looter=Brakk-Mockrealm me=downgrade-7 them=upgrade+19 trade=likely (notUpgrade)`); `drops: none` with none. Paste these when a drop reads wrongly |
| `pending` | the rolls and master-loot items not yet assigned (stored state; the newest 20, oldest first): how many are open, how many of your roll popups are up and whether the ticker runs (`pending: open=2 popups=1 ticker=on`), then one line per item with its id, kind (`roll` or `ml`), link, state, leading player and roll, whether you have its popup, how often the roll changed and its age (`pending: 2 roll [Item 305] state=open leader=Brakk roll=87 popup=yes changes=3 age=12s`); `pending: nothing seen yet` before the first |
| `trade` | the trade helper's counts once it has been used (`trade helper: opens=… refused=… last=<reason>`), then the trade timer (stored state): the live and expired entries, the scans so far and the ticker's period (`off` with nothing live), then per entry the drop id, the item, the seconds left, whether it has expired or warned, and the item GUID |
| `scoring` | the scorer chosen (`comparison.scorer`) and the adapter actually in use (`inUse=pawn`, `weights` or `none`: `pawn` without Pawn initialized is none, `auto` falls back to your weights, then none), whether Pawn is ready and your Pawn scale (from the stored gear snapshot's class and spec), then the score retries: drops still retrying a pending score, drops that used up their tries, and whether the shared retry timer is armed |
| `messaging` | the one-ask registry by state (asks, queued, sent, failed, ready), the sends, failures, refusals and flushes and whether a flush is running, each template's length (the transmog ask's included), `oneAsk`, the announce channel and `transmogAsk`, then one line per queued ask; then auto-ask: on or off, its delay and least gain, how many asks wait, the seconds until the next is due, whether an encounter holds them, and how many were scheduled, prompted and canceled (`auto-ask: enabled=… delay=… minGain=… waiting=… nextDue=… inEncounter=…`, `auto-ask: scheduled=… prompted=… canceled=…`), then one line per waiting automatic ask with its drop, looter, the seconds until it is due (`held` while an encounter holds it) and whether it is off-spec |
| `sim` | the simulator: when none runs, `sim: active=false` with the sends it printed and the hand-overs; when one runs, its scenario, situation, member count and events delivered, then the item pool (size, source, still building, entries pending), the timeline (step/steps, the next step, ready, playing), and the sends printed, hand-overs, chat lockdown and restrictions (`sim: sendsPrinted=… handOvers=… lockdown=… restrictions=…`) |
| `registration` | the declared feature events (each once), whether they are registered, the events the client refused |
| `integrations` | the launcher's registration and button; whether Pawn and CanIMogIt are loaded; which source answers whether you have collected a look (`transmog: source=CanIMogIt`, `C_TransmogCollection` or `none`) |
| `timing` | the library's TIMING lines for each timed label (the window's open and its heavy transitions, `NS.Timed`), then one `steps:` line for each stepped build's last run (`history warm`, `insights warm`, `gear re-judge`, `feed restore`: state, runs, steps, ms, largest, over, skipped, or `not run`), then `large loads: none` with the History log's ceiling (performance-§13, PL-R-DropWatcher) |

The report reads state only: it calls no client API that changes anything, takes no hold, starts no
timer and registers no event. It reads no chat, no inventory and no other addon's data.

## Tags

`Report` (the report verbs above, written whatever the flag reads), `State` (test mode, with one line when it is refused and why: `test mode refused: combat`; combat edges), `Set` (one line per setting written at the seam, one per bulk
reset), `Profile` (a profile switched to, and one deleted: `deleted 'Alt'`), `Skin` (the first-run skin picker or the
skin notice held for combat, once per hold: `picker held: in combat`), `Init` (the session summary and the optional integrations, held until logging is
turned on), `Migrate`, `SIT` (one line per situation change, with the event that caused it), `RES` (one line per change
of what the restrictions allow, with the event that caused it), `ROSTER` (one line per change of the
group's members, tokens, names or online states, with the member count and the cause), `ITEM` (an
item given up after its loads, and the least recently used quarter of the item facts cache dropped at its cap), `GEAR` (one line per
change of your gear snapshot, with your spec, the items still loading and the cause), `PARSE` (the
loot patterns built, with how many globals were usable; one line per loot line read, with the kind,
the link, the quantity, the looter and its GUID; one per line skipped as rejected, secret or not an
item; and a sink that raised), `INSPECT` (one line per inspect job when it ends, with the member, the
status and its reason, the spec and the slots read, and one per scan with how many were queued),
`FEED` (one line per drop added, with its item level and where it came from, its looter, source,
group, both verdicts and the trade state with its reason (`trade=likely/notUpgrade`); one per report merged into a drop; one per drop hidden by the situation, a filter or the
quality gate, with the reason; one per receipt refused (`notItem`, `noLooter`, your own `pushed`
line, a C_LootHistory drop with no winner yet or already `seen`, or `stoodDown`), with the reason;
one when a feed is cleared; one the first time a full list pushes its oldest drop out (`list full (200): the
oldest drop leaves with each new one`), once per list a session; one per history purge, with its counts (`history: purged 42 groups (310 drops)`),
and one when the clean-up after login waits for combat (`history: login prune held: in combat`); one per encounter started, with its id and label, and ended, with `kill`
or `wipe`; one per keystone run started, with its name and map, and completed), `SCORE` (one line per drop whose scorer answered "not ready", with the tries it gets, and one per
score retry pass, with the drops re-scored and whether any is still pending; once per key, a Pawn
import key or a stored weight's stat key the scorer does not score, which counts 0), `QUAL` (one line per drop the quality gate hides, with
its quality, the threshold, the mode and the reason), `EVAL` (one line per re-judging pass after an
inspect or a gear change, with the number of drops; one per drop re-judged on new facts, with the
cause (`source`, `bag`, `collection`), its item level and source, both verdicts and the trade state; one per collection re-read, with its scope and the drops whose verdict moved: `collections read again (all): 2 drops moved`), `TRADE` (one line per change of the trade-timer
scan's counts while you have own drops, the own drops and the live timers: an unchanged scan writes
nothing, debug-logging-§9; one per trade re-estimate that moved drops, with how many; one per warning, with the
drop, the item and the seconds left; one when a drop's trade time is over (`trade time over: drop 5 [Item 302]`); one per trade-helper give or open, with the bag slot and the
unit, and one per refusal, with its reason; one when working out a trade estimate raises, with the error's message, once per distinct error (`trade estimate raised: <the error>`), the drop itself reading `trade=unknown/error`), `MSG` (one line per ask, offer or announce sent, queued
with the restriction that held it, failed with its reason, refused with its reason (a press refused before the messaging edge names itself
and its drop: `refused offer, drop 5: alone`), or canceled by a
click or because its looter left; one per flush started, with its trigger and the queue length; one
when the stand-down drops queued asks; one per automatic ask scheduled, with its drop and looter and
whether an encounter holds it, one per automatic ask prompted, which waits for your click, one the first time a drop good enough to ask for is left out,
with its reason (`auto-ask skipped: drop 8 (asked)`; also `noTarget`, `received` and `older`), and one
per automatic ask canceled or dropped when due, with its reason; one when an encounter holds
the waiting automatic asks and one when its end makes them due, each with how many), `UI` (one line when the window is shown, and one when it is hidden, with the reason: `closed`, `stood down`,
`in combat (visibility outOfCombat)`, `out of combat (visibility inCombat)` or `visibility never`; one per reason when it is asked for and
stays shut (`window kept hidden: visibility never`); one when a drop or a roll does not open it, once per kind of content and
reason (`no auto-open in dungeon: Auto-open is off`, or `off for this content`); the same for the Rolls panel (`rolls panel hidden: dismissed`, also
`the window is hidden`, `the window is minimized`, `nothing to list`, `no room beside the window`, `off in settings`, `stood down`), with a refused `/dw rolls` and
its reason; one line per tab selected, per filter changed on a
tab (the search box once, when it loses focus with new text, never per keystroke), per minimize and expand, per auto-open with its situation, per layout switch and per run override taken and let go (compact mode, DW-C0), and per Drops header
collapsed or expanded, and per detail card expanded or collapsed and per Retry
inspect with the broker's answer; per Offer panel opened with its drop,
and per Post my tradeables with the lines posted; per toast queued, with the drop, how many wait and whether combat holds it, per toast shown and per toast held back for combat, and one when combat ends with toasts waiting; one when the stack's size or direction changes (`toast stack: 3 DOWN`, issue #14), one when toasts leave with their drops, and one when the toast is switched off and its queue emptied; per Insights recompute, with the drops and how many the filters keep (`insights: 452 drops, 84 after filters`), one per Insights Reset filters (`insights: filters reset`), and one when the Insights tab is built without LibKa0s-Charts-1.0 (`insights: LibKa0s-Charts-1.0 absent, the tab draws no charts`));
`INSPECT` also writes one line when combat parks the inspect queue and one when it resumes, each
with the jobs waiting (nothing with an empty queue); `SIM` (one line per simulation started, with its scenario and situation, and per simulation stopped, with the reason, the events it delivered and the sends it printed; one per event it delivered; one per chat lockdown it turned on or off; one per cleanup step that raised; one per item pool built, with its size, its source (the journal or the fallback) and how many entries were still loading; one per journal read that raised; one per group drawn, with its size, the item-level band and the pool entries it drew from; one per event delivered to the handlers after the stop, by its cleanup; one per inspect a member answers, with the reply's delay, or that a failing member never answers; one per loot burst, with its line count; one per scenario made ready, with its members and its pool's size and source; one when its timeline starts playing, one per timeline step, with its position and kind (and `nothing to do` when its driver refused), and one when the timeline has finished); `PENDING` (one line when an item seen but not yet assigned opens, with its id and link, and one when your popup or your verdict on it changes;
none per member who rolls or passes: the line that ends the roll counts them (`item 4: closed (won by Brakk, 25 changes)`, `item 2: everyone passed`,
`item 3: time ran out`); one per roll or master-loot slot not taken in, with the reason, a roll with no item link and a corpse with nothing at the
threshold included; one per roll popup the game gives no details for, or that matches no open roll yet; one per master-loot item expired, assigned or asked), `POPUP` (one line when the roll popup mark is installed, with how many popups it covers, and one when every simulated stand-in popup is up and a roll is not drawn); `Set` logs `window.mode` like every row (the title-bar toggle, `/dw compact` and `/dw full` write it through the seam). The
libraries add their own: `Cmd`, `Cfg`, `Launcher`, `Lifecycle`, `Perf`.
An error the addon catches on a shared event or in a list of its own steps is one line per part and distinct
error (`NS.DebugError`), under the caller's tag; the error itself still goes to the game's handler each time.
Nothing is written out for the log while logging is off: a value goes to the sink as it is, and text that
needs work is built behind `NS.DebugLog:IsEnabled()` (`tests/test_debug_rows.lua` reads every call for it).

Every feature tag of design spec §13 is in use (`PARSE`, `FEED`, `EVAL`, `INSPECT`, `TRADE`, `MSG`,
`SIT`, `QUAL`, `UI`, `SCORE`); `RES`, `ROSTER`, `ITEM` and `GEAR` are this build's additions for the
edges the spec's module map added, and `PENDING` and `POPUP` the Forever port's (the store of drops not yet assigned and the roll popup mark).

## Not traced on purpose

These write no line, by the owner's ruling (debug-logging-§8). Another line or the report already answers
the question, or a line for each would flood the log.

| Flow | Why it writes nothing | Ruled |
|---|---|---|
| A chat line that is not loot | Every such line would write one; the report's `feed` section counts them as ignored | 2026-12-31 |
| A repaint, or a pass of the bag scan that finds the same as before | Both repeat for as long as the window is open or the bags change; the `[TRADE]` line comes when a scan's counts move | 2026-12-31 |
| A drop not good enough for a toast or for Auto-ask | The drop's own `[FEED]` line gives both verdicts | 2026-12-31 |
| A roll you get no popup for, which opens no window | The report's `pending` section says whether each open roll has your popup | 2026-12-31 |
| A click that stops the window from closing by itself | An `auto-close armed` line with no `auto-close` after it means that | 2026-12-31 |
| A send held in the middle of a run of queued messages | The `[RES]` line at that moment names what stopped it, and the report lists what is still queued | 2026-12-31 |
