# Slash dispatch — Ka0s Drop Watcher

`/dw` (alias `/dropwatcher`), registered through AceConsole in `OnInitialize`. The dispatcher is
LibKa0s-Slash's; `NS.COMMANDS` in `settings/Slash.lua` is passed in as ordered positional triples.
The bare command opens the settings panel.

| Verb | Kind | Live while disabled | Handler |
|---|---|---|---|
| `help` | reserved | yes | the library's index |
| `config` | reserved | yes | `DW:OpenSettings` |
| `skin` | reserved (LibKa0s v1.82.0, ruling D-16) | no | `NS.RunSkinVerb` (`core/SkinSetup.lua`): `O.SkinVerb` with the first-run spec, so the skin picker opens whatever `skin.pickerSeen` says; in combat the library's gray line on every call, `Another Ka0s addon's skin picker is open…` while another's is up, and without LibKa0s `/dw skin is unavailable: the LibKa0s library did not load.` |
| `enable` / `disable` | reserved | yes | `runEnabled`, writing `enabled` through the seam |
| `version` | reserved | yes | the library |
| `list` / `get` / `set` / `reset` / `resetall` | reserved | yes | the library over the schema seam; `reset` takes a path, `resetall` asks first |
| `profile` | reserved | yes (added to the live list) | the library's profile verb |
| `debug` | reserved | yes | `DebugVerb` (diagnostics first, then on/off), else the console toggle |
| `diagnostics` | reserved | yes | `NS.DebugLog:RunDiagnostics` |
| `perf` | reserved | yes | `NS.Perf.OnCommand`, lines printed by the addon |
| `lock` / `unlock` | window | no | `NS.SetLocked` |
| `show` / `hide` / `toggle` | window | no | `NS.ShowWindow` / `NS.HideWindow` / `NS.ToggleWindow` |
| `test` | window | no | `NS.ToggleTestMode` |
| `scan` | feature | no | `NS.ScanGroup`, the window's Scan group button |
| `clear` | feature | no | `SlashVerbs.Clear`: empties the live feed (`NS.LootFeed.Clear("live")`, which stores the clear with `Session.MarkCleared` so a `/reload` does not bring the cleared drops back) and repaints; the test feed and the history stay |
| `history` / `insights` / `mine` | feature | no | `SlashVerbs.OpenTab`: opens the window, expands it when minimized and selects the tab (`insights`, issue #12, the Insights tab); `mine` selects Drops, where your own drops are listed since the My drops tab was retired (feedback-5 spec §3) |
| `rolls` | feature | no | `NS.RollsPanel.Toggle` (RX-17): hides a shown Rolls panel, or shows it by hand beside the shown, expanded window (empty, it reads `No rolls right now`, and stays until closed); it never opens the window, and says why when the window is closed or minimized, `rolls.panel.enabled` is off or `rolls.show` is off (RX-20) |
| `compact` | feature | no | `SlashVerbs.Compact`: `NS.ToggleWindowMode` (the `window.mode` row through the seam, the title-bar toggle's handler), then prints the layout, `Compact view.` or `Full view.` (compact spec §1) |
| `full` | feature | no | `SlashVerbs.Full`: `NS.SetWindowMode("full")`, then prints `Full view.` |
| `situation` | feature | no | `SlashVerbs.Situation`: a **report** (debug-logging-§15, AD-79-DW): `/dw situation` and three lines in the debug console, the situation with its Track, Auto-open and Quality, then the classifier's inputs, read live; chat gets the one pointer line |
| `offer <link>` | feature | no | `SlashVerbs.Offer`: your newest live drop of that item, or the bag item added as your drop (`NS.LootFeed.Add`); then the Drops tab and `NS.OfferPanel.Open`; refused with the reason while no other player is in your group (`NS.WindowOwn.Alone`, DW-07); refused for a collectible (feed-only, issue #13: `Collectibles are watched, not offered.`), judged from the bag item's facts before it would be adopted, so none is added to the feed |
| `add <link> [player]` | feature | no | `SlashVerbs.Add`: `NS.LootFeed.Add(link, player)`, you when no player is named; prints the drop's id, that it is loading, or why the feed refused it |
| `whitelist add\|remove <id\|link>` / `whitelist [list]` | feature | no | `SlashVerbs.ItemList("whitelist", rest)`: `NS.ItemLists.Add` / `Remove` (the Always watch list's one writer, which the panel's Item lists tab shares); prints `Added 19019 [Name] to Always watch.`, `Removed …`, or the refusal (`That item is on Never watch: remove it there first.`); a bare verb or `list` is a **report** (debug-logging-§15, AD-79-DW): `/dw whitelist list`, then `Always watch (n)` (no trailing colon, slash-commands-§4) and one line per entry, `12345 [Name]` once cached, else `item 12345`, or `(none)`, in the debug console, with the one chat pointer; another word prints the usage, in chat; a write repaints open settings pages |
| `blacklist add\|remove <id\|link>` / `blacklist [list]` | feature | no | `SlashVerbs.ItemList("blacklist", rest)`: the same, on the Never watch list |
| `sim [verb]` | feature | no | `NS.Sim:RunVerb` (simulator spec §4; DW-03): LibKa0s-Sim-1.0's grammar, `sim` alone (the status, the usage and the library's step panel), `status` (the library's status line, then `SimVerbs.StatusLine`), `start <key\|dungeon\|raid\|lfr\|delve\|world> [size]` (`NS.Sim:Start`, refused per the simulator's safety rules; WoW Forever's scenarios are `dungeon`, `raid` and `world` alone, `SimScenario.NAMES` per client), `run` / `step` / `pause` / `resume` / `restart` / `stop`, `panel` (the library's panel); plus DropWatcher's nine verbs from `NS.SimVerbs.VERBS`: `pull` / `kill` (`NS.SimEvents.Pull` / `Kill`), `loot [n] [player\|me]` (`NS.SimReport.Loot`), `drop <equipment\|token\|mount\|pet\|toy\|recipe\|cosmetic> [player\|me]` (`NS.SimReport.Drop`: one item of that kind, the pool's or a curated sample's, issue #13), `lockdown on\|off` (`NS.SimHost.SetLockdown`), `trade <dropID>` (`NS.SimEvents.Trade`), `roll` (`NS.SimEvents.Roll`: a group-loot roll chosen and won over the next seconds, DW-FP17), `raid` (`NS.SimEvents.Raid`: a 40-player roll on six items, the group and raiders past it, each chosen and won over the next seconds, for the Rolls panel's raid mode; RX-19), `ml` (`NS.SimEvents.MasterLoot`: an Epic awaiting a simulated master looter, handed out after `E.ML_ASSIGN` seconds, DW-FP18); anything else prints the usage (no `help` verb) |

**Reports go to the console (debug-logging-§15, slash-commands-§4, LibKa0s#79, AD-79-DW).** The
multi-line read-outs, `situation` and an item list's `list` (a bare `whitelist` or `blacklist`
too), are written through `NS.DebugLog:Report("Report", title, fn)`: a `/dw <title>` header and the
lines under the `Report` tag, ungated (they land with debug logging off and leave it off), the
console shown when hidden, and exactly one chat line, `<title>: N lines written to the debug
console. Use Copy to share it.` Usage, refusals and acknowledgments stay in chat and write no
report. `scan` is not a report: it queues the inspects and answers one line. Without LibKa0s the
stub streams the lines to chat with no pointer. `tests/test_slash_report.lua` pins all of it.

While disabled, a verb that is not live prints the one refusal line, `Ka0s Drop Watcher is disabled —
enable it with /dw enable`, and does nothing else. The gate reads the stored `enabled`, not the
latch, so a perf capture never refuses a verb.

A verb or a button that gets past the gate and then finds the latch down refuses through
`NS.StoodDownRefusal()` (`core/LifecycleSetup.lua`), the one line for every stood-down refusal: `scan`
and Scan group, `test`, `sim start`, Post my tradeables, Retry inspect, Ask, Offer, Announce to group
and Trade. With the `disabled` hold taken it is the refusal line above; with the `perf` hold alone it
is `Not available during a performance capture.`, since `/dw enable` would change nothing. The line is
printed alone, never inside `Not asked: …`; `NS.PressAsk`, `PressOffer` and `PressAnnounce` return
the reason `disabled` or `perf` (`NS.StoodDownReason()`).

The Show window key binding (launcher-§6, `Bindings.xml`) refuses as `/dw toggle` does. A key press
never passes through the dispatcher, so its button (`DropWatcherToggleWindow`,
`core/LauncherSetup.lua`) asks `NS.StoodDownRefusal()` itself and prints that one line, chosen by
hold, before it would call `NS.ToggleWindow`; standing up, it calls the toggle verb's handler.

The feature verbs are spec §12.3's (and compact spec §1's `full`, issue #12's `insights` and issue #13's
`whitelist` and `blacklist`). `scan`, `compact` and `full` call the host handlers their window
controls call; the slash-only ones live in `settings/SlashVerbs.lua` (`NS.SlashVerbs`), loaded just before
`settings/Slash.lua`. A verb that takes an item link reads it with the pure `SlashVerbs.SplitLink`:
the link runs to its closing `|h` (and `|r` when colored), so an item name's spaces stay in it and
what follows is the player. A verb with no link prints its usage line. `offer` refuses an item that
is in neither the feed nor your bags, and an item still loading asks to run it again in a moment.

`sim` is the simulator's (simulator spec §4). Its row hands the argument to `NS.Sim:RunVerb`, so
LibKa0s-Sim-1.0 reads it: the generic grammar first, then the host verbs `settings/SimVerbs.lua`
fills into the descriptor (`NS.SimVerbs.VERBS`, `WHY`, `USAGE`, `StatusLine`; DW-03), else the usage.
Every verb but the bare form, `status`, `start` and `panel` says `No simulation is running: start one
with /dw sim start <scenario>.` when none runs (DropWatcher's words for the library's line, through
the descriptor's `L`), each refusal the simulator answers (a boss already engaged, no such drop, the
timeline finished, the pool still loading) prints its own line, and a refused start prints only its
refusal. There is no simulator key binding (OWNER_SCOPE C.11). The slash verbs and the step panel are
its interface, and every click on the panel runs one of these verbs through `NS.Sim:RunVerb`, so a
click prints what the typed verb prints. The launcher menu's Sim mode entry and Master controls' Sim
mode box (since LibKa0s v1.85.0; SG-RV, R6-SIM) are the two other doors, on one pair,
`NS.IsSimMode` / `NS.ToggleSim` (`core/DropWatcher.lua`). Both read ticked while the step panel is
shown or a sim runs (R7-SIM). From unticked either one runs the bare `sim` (the status and the step
panel, where a scenario is picked); from ticked it runs `sim stop` if a sim runs and closes the panel.
The step panel is pinned (`panel.close = false`, TS-2 of `docs/test-sim/2026-12-09/`): it has no close
mark and Escape leaves it up, because a session can run with the window hidden and the panel is then
its only marker (preview-mode, *The in-game simulator*). It closes through `/dw sim panel`, the Sim
mode entry, the Sim mode box, and the stand-down.

**What the scenarios play, and why some things are verbs (TS-6 of `docs/test-sim/2026-12-09/`;
preview-mode, *Kept current at every release*, the coverage count's "or why not").** A scenario's
timeline plays a run's boss events (pull, the combat and chat lockdown, kill, loot, the lockdown
lifting, and a key's start and completion), so a player can watch the engine take them in. Five things
are host verbs rather than steps:

- `trade <dropID>`: the player picks which drop to settle, so no timeline can choose it.
- `roll`: on Retail a group-loot roll is the exception, so it is a verb there; WoW Forever's scenarios
  carry a `roll` step, because group loot is the party's and the raid's way there
  (`modules/SimScenario.lua`).
- `raid`: a showcase of the Rolls panel's raid mode, forty players on six items, not one boss's loot.
- `ml`: a loot method, not a boss event, and it waits about twenty seconds for the hand-out.
- `drop <kind>`: one item of a kind on demand, which a burst draws only about one line in eight.

No scenario plays a follower dungeon (its party is NPCs, which the simulated roster cannot draw as
players), a scenario or PvP (neither drops group loot to judge), solo play (the real world outside a
session), or a looter leaving the group (the simulator forms its group once and has no driver that
removes a member; test mode's samples already show a looter who left). The ten-minute trade warning,
your own gear or spec changing, the reload restore and the login prune are suite cases and smoke rows:
each runs on the wall clock, on the real character, or across a `/reload` that ends a session.

**The 2026-12-13 batch's four features under `test` and `sim` (docs/test-sim/2026-12-14; TS-10).** `/dw test`
draws every Card style over its samples on Drops and History, the compact fit's overflow (the window fills to
its own height, 560 after Reset and never past it, and the cards scroll, the TEST strip counted in the chrome) and, folded, the `TEST MODE` (`TEST`
compact) word on the band; turning it off shows the fit's least height and the empty state. `/dw sim` draws
the fit's growth with each loot step (the SIM strip counted), the `SIM` word on a folded band with `n new`
counting the simulated drops, and on Retail the loot-spec reminder: each run scenario's join (`key`,
`dungeon`, `raid`, `lfr`, `delve`) is an instance entry, and the session's seam answers the first other spec
of your class, so one line marked `[sim]` follows; a key's start and `world` say nothing, and WoW Forever has
no loot specialization. No scenario plays the reminder's combat hold: the simulator refuses to start in
combat, and its join, the entry, comes before the first `pull`, so the hold is a suite case
(`test_loot_spec`) and SIT-9 in game.

**After that batch, under `test` and `sim` (docs/test-sim/2026-12-16).** What either verb opens fades in
and out at General › Window's speed: `/dw test` and `/dw test` again fade the window in and out (a second
press inside the fade-out turns it back), a scenario's join fades it in, and `/dw sim roll` fades its
stand-in popup and side card in, then out on the roll's end or `/dw sim stop`; combat ending test mode
leaves nothing half faded (FADE-12). The folded word is the fold's marker, `TEST MODE` (`TEST` compact)
in the strip's amber or `SIM` in its cyan, at the title's own size. Without LibKa0s-Widgets the same word
sits beside the title whenever a mode is live, expanded or minimized, since there is no strip or fold
(TS2-1; `docs/known-limitations.md`).

**The tradeable quest item, the kind words in History and the weekly strips (docs/test-sim/2026-12-30).**
`/dw sim drop questitem` drops Ace of Portals, a Darkmoon card, on WoW Forever; Retail has no curated
quest item, so there it says the simulation has none of that kind. `/dw test`'s History reaches ten weeks
back, but no further than Keep history for, so under the default 90 days Insights' Asks and Drops strips
are by week, as they are on a long-kept log; picking Last 30 days draws them by day. Its History also holds
the lockbox, container, reagent, quest item and catch-all entries, which Insights counts by kind.

**The toast's opacity, sound and channel (docs/test-sim/2026-12-31).** The toasts `/dw test` and `/dw sim` bring up
are drawn at Toast opacity and play the picked sound on the picked channel, as a live drop's does. Their TEST and
SIM strips stay solid at any opacity, so a faint toast still says its drop is made up.

With the library absent, the stub in `settings/Slash.lua` dispatches the same table, keeps the
same live list, and the schema CLI verbs say the library is missing.
