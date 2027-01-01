# Architecture — Ka0s Drop Watcher

The hub: what this addon is, in ten mandated sections, each a summary with a link to its topic doc.
The design it was built to is
[`superpowers/specs/2026-10-10-drop-watcher-v1-design.md`](superpowers/specs/2026-10-10-drop-watcher-v1-design.md);
this page describes what exists.

## Overview

A Retail and WoW Forever addon that watches the loot a party or raid receives, judges each drop for you and for the
looter, estimates whether it can be traded, and asks for it in one click ([`scope.md`](scope.md)).
Ace3 (AceAddon, AceDB, AceEvent, AceTimer, AceConsole, AceGUI, AceConfig, AceDBOptions),
LibSharedMedia, LibDataBroker, LibDBIcon and LibCustomGlow are vendored under `libs/`, and so is the
LibKa0s payload (its tag is in `CLAUDE.md`; thirty majors; media/icons pruned to the declared subset,
media/sounds to none, and the WoW Forever data files `LibKa0sForever.xml` lists pruned by
`LibKa0s forever: no.`), twenty-one wired with one setup file each, three reached directly by the
files that use them (`LibKa0s-Role-1.0` from `core/CompatClient.lua`,
`LibKa0s-Tooltip-1.0` from `modules/RowTooltip.lua`, whose minor 2 `PlaceOr` and `FollowGrowth`
place every tooltip and follow the item tooltips' late growth, RV124A-DW, and
`LibKa0s-Stepper-1.0`, new at v1.137.0, whose four steppers PL-R-DropWatcher made: the History
and Insights warms in `modules/WindowHistory.lua` and `modules/WindowInsights.lua`, the gear
re-judge in `modules/FeedRejudge.lua` and the reload's restore in `modules/FeedRestore.lua`) and
six unwired: `LibKa0s-IconBrowser-1.0`, since this addon offers no icon picker, `LibKa0s-Callout-1.0`,
since it draws no callout, `LibKa0s-WaypointArrow-1.0`, which only Item Search read and which went
with it to Ka0s Item Search, now Ka0s Search Master (DropWatcher#19), `LibKa0s-Feed-1.0`, since the addon hosts no feed
widget, `LibKa0s-Export-1.0`, since none of its views offers an export (v1.129.0 re-vendor,
[`revendor/2026-12-08-v1.129.0/01_DELTA.md`](revendor/2026-12-08-v1.129.0/01_DELTA.md)), and `LibKa0s-TooltipBlock-1.0`, whose port of the tip grid and the
item-tooltip refill hook the owner declined (v1.124.0 re-vendor,
[`revendor/2026-12-01-v1.124.0/03_DECISIONS.md`](revendor/2026-12-01-v1.124.0/03_DECISIONS.md));
each loads and creates nothing until a host calls it. `modules/IconStyle.lua` also reads Core's
`PixelSize` (CorePixel minor 2, RV124A-DW) directly for the icon edge (`DEPENDENCIES.md` lists the
toolchain):

| Major | Setup file | Gives |
|---|---|---|
| Core | `core/CoreSetup.lua` | the `[DW]` printer, secret-safe stringifier, SafeRegister family, the skin, the close mark, the resize grip, the icon crop (`NS.ICON_CROP`, `NS.CropIcon`, `NS.SetIcon`, `NS.IconFloor`, `NS.IsIconArt`: game icon art cropped 0.08 and a player's zoom floored at it, skinning-§11, IR-R-DropWatcher) |
| Compat | `core/Compat.lua` | the secret guards (`IsSecret`, `CanAccess`, `IsSafeKey`); the file is also the addon's own compat seam |
| Media | `core/MediaSetup.lua` | the icon catalog and the monospace face |
| Env | `core/EnvSetup.lua` | the addon's own TOC metadata and version |
| Pool | `core/PoolSetup.lua` | the row pool (for the drop tables) |
| Item | `core/ItemSetup.lua` | link parsing, quality labels, the item load (this addon's own callers; the verdict engine's item reads are its library's own) |
| Verdict | `core/VerdictSetup.lua` + `core/VerdictViews.lua` | the verdict engine (Item Search split, DropWatcher#19): the kernel and its off-spec pass, the class lists, the tier tokens, the collection verdict, the scorers, the item facts cache and your gear snapshot, through one instance (`NS.VerdictEngine`, `V:New(host)`: this client, the verdict's config, its one host read `PlayerRole` (every other read the library's own, under the simulator's seam through `Sim:Cover`, LibKa0s#111), the lazy stand-up (LibKa0s#108), the combat defer, its events as `NS.FEATURE_EVENTS` rows, `GearChanged` and the feed's collection pass on its changes) and the views the readers keep (`NS.Evaluate`, `NS.ClassData`, `NS.OffSpec`, `NS.TierTokens`, `NS.ItemRead`, `NS.ItemFacts`, `NS.Gear`, `NS.Scoring`, `NS.Collectibles`); the Comparison page's rows and editors (`Settings.Rows`, `Settings.Tabs`). Without it every verdict reads `unknown`, nothing is read and the Comparison page has no rows |
| Bus | `core/Bus.lua` | the strict message catalog and the tracked receivers |
| Lifecycle | `core/LifecycleSetup.lua` | the stand-down latch; `NS.StoodDownRefusal()`, the one stood-down refusal line (the dispatcher's under the `disabled` hold, `Not available during a performance capture.` under the `perf` hold alone) |
| Perf | `core/PerfSetup.lua` | the performance harness |
| DebugLog | `core/DebugLogSetup.lua` | the debug console and the diagnostics report |
| Launcher | `core/LauncherSetup.lua` | the minimap button and broker plugin, one object |
| Schema | `settings/SchemaSetup.lua` | the write seam's runtime |
| Options | `settings/OptionsSetup.lua` | the settings panel |
| Slash | `settings/Slash.lua` | the `/dw` dispatcher |
| Widgets | `core/WidgetsSetup.lua` | the window's flat dropdowns (`NS.MakeDropdown`), the shared menu on a host's rows (`NS.ContextMenu`: the compact Filters ▾ cascade, V89A-DW, and the History row menu at the pointer, V89A-DWH) and its `NS.CloseMenu`, TestStrip (the mode strips, `NS.MakeTestStrip`: the amber test-mode banner, DW-06, LibKa0s#48, and the cyan simulation strip, `kind = "sim"`, Widgets minor 14, DW-10; docked under a title bar, `dock = "title"`, Widgets minor 27, with `NS.TestStripHeight`), Footer (the main window's footer, `NS.MakeFooter` and `NS.FooterMetric`, Widgets minor 27, UC-DW), HeaderButtons (every window's title-bar marks, `NS.HeaderButtons`, WidgetsHeader minor 1, AD-86-DW) SearchBox (the filter bar's search, `NS.MakeSearchBox`; DW-07, LibKa0s#52) and VirtualBand (the tables' and compact views' visible rows first, `NS.VirtualBand`, LibKa0s#162, IR-R-DropWatcher; a band drawing every entry without the library) |
| Sim | `core/SimSetup.lua` + `modules/Sim.lua` | the simulator: the answer seam over the compat family (`NewSeam`) and the verdict instance's reads (`Cover`), the session and its two-phase stop, the timeline, the `/dw sim` grammar and the step panel; DropWatcher hosts its scenarios, world providers, event drivers, restriction model and nine verbs (DW-02..DW-04) |
| Charts | `core/ChartsSetup.lua` | the Insights tab's cards and chart renderers (`NS.Charts`, a context per pane through `NS.ChartsHost()`, the skin owner `DropWatcher`; issue #12); without it `NS.Charts` is nil, with no drawing stub (anti-pattern #73), and the tab keeps its filters and strip and says the charts are unavailable |
| Glow | `core/GlowSetup.lua` | the stateless LibCustomGlow-1.0 driver behind the upgrade glow (`NS.GlowLib`, read by `modules/Glow.lua`; DW-08, LibKa0s#56); without it no icon glows |
| Toast | `core/ToastSetup.lua` | the alert-toast shell under the upgrade toast (`NS.NewToast`, called by `modules/Toast.lua`; LibKa0s#60, AT-A2): the queue, the stack (Toast-1.0 minor 4's opt-in `stack`, `stackGrow` and `SetStack`: up to `toast.stack` toasts at once, each on its own pooled frame, DW-T2), the countdown and its hover pause, the close mark and right-click, the HIGH tier, the drag, the scale and the sound, around the content `modules/Toast.lua` builds; without it (`NS.ToastStub`) no toast shows. |
| Skin | `core/SkinSetup.lua` | the skin the addon wears (skinning-§3): the owner `DropWatcher` with its twenty-five `dw.*` owner tokens, the facade `NS.Skin`, the Skin tab's read and write seams and the first-run skin picker ([§ Skins](#skins)); without it a degraded facade answers Ka0s Default's values |

Without LibKa0s-Widgets-1.0 the window draws no dropdown and no search box at all (`NS.MakeDropdown`
and `NS.MakeSearchBox` answer nil, and nothing filters by text), `NS.ContextMenu` answers nil (no
Filters ▾ in compact; the History row menu is the client's `MenuUtil` menu), `NS.CloseMenu` is a
no-op, and test mode and a simulation draw no strip (`NS.MakeTestStrip` answers nil, the body moves
nothing, and with no library fold the title bar says `TEST MODE` / `SIM` beside the title itself,
expanded and minimized, in the strip's amber or cyan, TS2-1; with the
library, the fold's `spec.marker` says `TEST MODE` / `SIM` after the title only while the window is
minimized, DW-10 and FF-3; the Rolls panel then draws no strip either and its body stays
under the band, RX-21). Each setup file holds a descriptor and a degradation stub (no library,
`NS.MakeFooter` answers nil and the window and the Offer panel lay `NS.BareFooter`, a frame of the
footer's height with its two lines and the same marks, plain buttons at the published size and
pitch, and no hairline or grip corner, so the footer's controls stay in reach, RX-30), and
`tests/test_surface_parity.lua` holds every stub to the live surface.

The main window (`modules/Window.lua`) is a non-secure standalone frame with the shared Ka0s edge,
built on its first show; one ladder decides when it is on screen ([`data-flow.md`](data-flow.md)).

## Module Map

The authored files load from the TOC in the standard's folder order. Every file, its kind, its
one-line responsibility and why its position is load-bearing or conventional, the folder-by-folder
overview, and the per-client feature table (clients-§4) with the class-list seeds, the footer and
the title-bar marks are in [`module-map.md`](module-map.md), the only inventory. In short:

- `locales/` and `core/`: the strings, the identity, one setup file per LibKa0s major, the compat
  family (the only files that name the client globals they wrap), the simulator's answer seam, the
  game-data tables, the session state, the addon object, the verdict engine's seam and the
  migration runner.
- `defaults/Profile.lua`: every default value (`NS.C`).
- `modules/`: the simulator's and the login session, what this addon judges itself around
  LibKa0s-Verdict-1.0 (collectibles, worn quality, the group's inspect), the item lists' one writer,
  the feed and its store of drops not yet assigned, History and Insights, the toast and auto-ask,
  the simulator's host half, and the window with its tabs, footer, cards, Rolls panel, test mode and
  diagnostics.
- `settings/`: the schema seam and its rows, the options pages and their editors, the slash table
  and verbs, and Profiles, last.

The window only listens: it reads the engine through read-only accessors and the bus, and every
button goes through the host handler its slash verb shares. Drop Watcher serves Retail and WoW
Forever, and a feature serves both unless the per-client table names it.

## Settings Schema

One write seam, `NS.SchemaRuntime.Set` (LibKa0s-Schema), reached by the panel, the CLI, the launcher
and the host verbs alike, and one read, `NS.Setting(path)`. The rows are `settings/Schema.lua`'s
`Settings.Schema` array: the composed Master controls rows (`settings/Panel.lua`), then every
hand-written row of design spec §12.1 (`settings/SchemaRows.lua`), then the composed blocks of the
later pages (`settings/ComposedRows.lua`: Window › Icons' border, options-ui-§16; feedback-21 G11),
which take SchemaRows' checks, with General › Window's three fade rows and Tool window scale (the
library's `O.FadeRows`, LibKa0s#98 and #167) put in after the last Simulator row by `settings/Panel.lua`. Each row's `group` is its tab on
its page, a `disabledIf` predicate dims a row with nothing to do, its `default` references
`defaults/Profile.lua`, and its `validate` refuses a value before the seam stores it. The two
specID-keyed tables are whole-value `map` rows (architecture-§5's value route), and so are the two
item lists, `feed.whitelist` and `feed.blacklist` (issue #13): flat `{ [itemID] = true }` sets
whose one writer, `NS.ItemLists` (`modules/ItemLists.lua`), the panel's Item lists tab and
`/dw whitelist|blacklist` both call, so an ID on one list is refused by the other on both surfaces.
The seam's `resetExempt` keeps them out of the Drops page's Defaults (plan #13, Q9). On WoW Forever, Comparison ›
Scoring › Role (`char.role`, General › Role until the settings rework of 2026-12-09) is a per-character closure row
over the role store, which no profile reset reaches; `resetExempt` keeps it out of the Comparison page's Defaults too.

State written outside the seam (architecture-§5) is named, each key with its one owner module and
every writer, in one place: the window's per-layout geometry and its minimized flag, the toast's
position (the simulation panel's is session-only, held by LibKa0s-Sim-1.0), auto-ask's one-time notice, the history's own record, the per-character session
(`char.session`, feedback-15 spec §0), the per-character role store (`char.role`, LibKa0s-Role-1.0's, DW-FP02) and LibDBIcon's own write; schema step 19 deletes the `itemSearch` tables Item Search left behind (DropWatcher#19). The load pass is `NS:RunMigrations` (`core/Database.lua`), and
no structural registry exists yet. The shape, every default, the named state with its writers, the
session-only state and each migration step are in [`schema.md`](schema.md).

## Message Bus

`core/Bus.lua` declares the catalog once, `NS.MSG`, as `Ka0s_DropWatcher_<Event>` wire names with one
named sender each (design spec §3). With LibKa0s-Bus present the table is the strict `Catalog` copy,
so a mistyped key raises. Receivers take their own `NS.Bus:NewTarget()`; `NS.StandDown` /
`NS.StandUp` take every tracked registration down and replay it. Without LibKa0s-Bus the seam degrades to an untracked
factory, and `NS.Bus.tracked` (the seam's one answer, false there) tells each receiving module to
unregister and re-register its own receivers in its stand-down and stand-up steps; no module
resolves the library itself.

Eleven messages are sent today; the Forever port added the eleventh, `PENDING_CHANGED` (DW-FP14),
which the Drops tab's Rolling now section, the roll popup mark and the Rolls panel receive (and the window's
auto-open, when a roll item holding your popup opens or is claimed by it, RX-16, RX-20), and the
master-loot ask rides `ASK_STATE_CHANGED` as kind `askML` (DW-FP19). The window only listens: it
reads records through the engine's read-only accessors, and a button goes through the host handler
its slash verb shares. Every message's sender, payload and consumers, and every receiver's list, are
in [`message-bus.md`](message-bus.md).

## Slash Commands

`/dw`, alias `/dropwatcher`. The reserved verbs (`help config skin enable disable version list get
set reset resetall profile debug diagnostics perf`; `skin`, LibKa0s v1.82.0's `O.SkinVerb`, is
refused while disabled) plus `lock`, `unlock`, `show`, `hide`, `toggle`, `test` and the feature
verbs of design spec §12.3 (`scan clear history mine compact situation offer add`, plus compact spec
§1's `full`, RX-17's `rolls` (shows or hides the Rolls panel beside the shown window,
`NS.RollsPanel.Toggle`; it never opens the window) and issue #12's `insights`, which opens the
Insights tab as `history` opens History; `mine` opens Drops since My drops was retired, feedback-5
spec §3; and issue #13's `whitelist` and `blacklist`, each `add|remove <id|link>` or `list`, through
the item lists' one writer, `NS.ItemLists`, which the settings panel shares; Item Search's `search`
went with it, DropWatcher#19). The two reports,
`situation` and an item list's `list`, write to the debug console through `NS.DebugLog:Report` with
one chat pointer line (debug-logging-§15, AD-79-DW; [`debug.md`](debug.md)); the full table, the
live-while-disabled set and the handlers are in [`slash-dispatch.md`](slash-dispatch.md). Every
toggle verb calls the same handler as its Master controls row and its launcher entry
(`core/DropWatcher.lua`); `scan`, `compact` and `full` share the window's own handlers, and the
slash-only verbs are answered by `settings/SlashVerbs.lua`. `sim` is one feature-verb row that hands
its argument to LibKa0s-Sim-1.0's `NS.Sim:RunVerb` (the library's grammar plus DropWatcher's nine
verbs, `settings/SimVerbs.lua`; DW-03), so it is refused while disabled like any other and has no
key binding. The launcher menu's Sim mode entry and Master controls' Sim mode box are its one other
door: both take the same `NS.IsSimMode` / `NS.ToggleSim` pair (`core/DropWatcher.lua`).
`NS.IsSimMode` answers whether the step panel is shown or a sim runs (R7-SIM), and `NS.ToggleSim`
runs the verb itself: from off the bare `sim` (the status and the step panel), from on `stop` while
a sim runs and then the panel closed. A verb or button refused while stood down prints
`NS.StoodDownRefusal()`, so a perf capture never tells the player to `/dw enable` an addon that is
already enabled.

The launcher's Show window entry has a key binding (launcher-§6, LibKa0s#58). The root
`Bindings.xml`, which the client reads without a TOC line, declares the
`CLICK DropWatcherToggleWindow:LeftButton` binding in the addon's own category,
`BINDING_HEADER_DROPWATCHER`, with no `header` attribute and no default key, so Options →
Keybindings shows it in a section of its own titled with the brand. It is the one binding: the
Item Search key went with Item Search (DropWatcher#19). `core/LauncherSetup.lua` builds that
button at load, above its library check: a plain, named, hidden, non-secure Button registered
`AnyDown`. Its OnClick asks
`NS.StoodDownRefusal()` first, because `NS.ToggleWindow` relies on the dispatcher's gate for
`/dw toggle`, and prints that one line when it answers (the disabled line under the disabled hold,
`Not available during a performance capture.` under the perf hold alone). Otherwise it calls
`NS.ToggleWindow`, so the menu entry, the toggle verb and the key are one handler. The header label
is `NS.BRAND` and the row label `Toggle drop feed` goes through `NS.L`. `NS.BINDINGS`, beside the
button, lists the commands in `Bindings.xml` order (Show window first) with each one's tooltip; the
General page's last tab, Keybindings, is LibKa0s's `O.KeybindingsTab` over it (options-ui-§20,
`settings/Panel.lua`), and `tests/test_bindings.lua` holds `Bindings.xml` to it through
`Kit.assertBindingsXml`. The button's name is permanent: a rename unbinds every player's key.

## Event Subscriptions

Every game event is declared in `NS.FEATURE_EVENTS` and registered through
`NS.SafeRegisterEvent`, so `OnEnable` and the stand-up register exactly that list and the stand-down
unregisters it; an event two modules declare is registered once, on `DW:OnSharedFeatureEvent`, which
calls each handler in TOC order under `pcall`. The simulator replays the same rows through
`NS.DeliverEvent`. The event table (every event, its handlers in order and why), the dispatcher's
error rule and the simulator's host contract (H1-H10) spilled to
[`data-flow.md`](data-flow.md#event-subscriptions) (documentation-§3).

## Frame budgets at the data ceilings

The owner's budgets (a window's first open 50 ms, a transition and any other frame 16 ms, a stepped
step 5 ms; performance-§13) hold at the addon's ceilings (200 live drops, 5,000 kept entries) through
four mechanisms (PL-R-DropWatcher, [`performance.md`](performance.md#at-the-ceilings-pl-r-dropwatcher)):

- **Visible rows first.** The library's `W.VirtualBand` (LibKa0s#162, through `NS.VirtualBand` in
  `core/WidgetsSetup.lua`; it was this addon's `modules/WindowSpan.lua`, promoted and adopted back in
  IR-R-DropWatcher) gives the Drops table, the History table and both compact views a band (the
  viewport plus 120 px): every entry is laid out, only the band's are drawn, the open row's detail
  card is a measured kind, and a scroll or resize past the band draws again.
- **Caches keyed by what moves them.** History keeps its entries per group, keyed by the log and the
  filter's signature; Insights keeps the log's rows and each row's reads. `HistoryChanged` carries
  the entry it is about when it is one ([`message-bus.md`](message-bus.md)), so one group, or one
  row, is read again; a change naming none reads everything again.
- **Warms on the window's show.** Shown on another tab, the window warms History's groups and then
  Insights' rows a step at a time (LibKa0s-Stepper-1.0, paused in combat, canceled at the hide and the
  stand-down), so the first switch to either tab builds none.
- **Stepped judging.** A gear change re-judges the drops newest first, and a reload restores the
  session's drops oldest first, a step a frame (never in the PLAYER_ENTERING_WORLD frame); the feed's
  judge keeps your scorer and candidate per gear snapshot (LibKa0s#152), and `FeedJudge.WarmScorer`
  values your worn items ahead of the drops. The login prune waits out combat.

`NS.Timed` writes a TIMING line for the window's open and its heavy transitions; `/dw diagnostics`
ends with the `timing` section (each timed label, each stepped build's last run, `large loads: none`).

## Tooltip placement

Every tooltip the addon places goes through `LibKa0s-Tooltip-1.0`, by where the hovered element
sits and never by where the pointer is (`modules/RowTooltip.lua`, `Window.AttachTooltip`). The body
and chrome rules, the Insights charts, the fallback and the tooltips left out are in
[`skins.md`](skins.md#tooltip-placement); its one deviation is in *Documented deviations* below.

## Frame layering

Every strata and frame level the addon sets reads one table, `NS.Constants.LAYERS`
(`core/Constants.lua`, frame-layering-§5), whose header comment states the whole stack with its
levels; every level is relative to the frame's parent. The tiers, low to high: the main window
(`MEDIUM`, toplevel, clamped) with its chrome, content and the Offer panel and the Rolls panel
docked beside it (both children of the window at its `DOCKED` level); the library's resize grip; the
window's popover in its own strata, by level (the floating Offer panel); the toast (`HIGH`, toplevel
and clamped: LibKa0s-Toast-1.0 sets its frame-layering T5 tier, which `LAYERS.STRATA.ALERT` names),
with the roll popup mark's side cards and the simulator's stand-in popups on the same tier
(`modules/RollPopup.lua`, parented to UIParent, never toplevel); the Edit message box (`DIALOG`,
toplevel), beside the library's debug console, perf and sim panels; the library's Copy window
(`FULLSCREEN`); the library's dropdown menu (`FULLSCREEN_DIALOG`, the compact Filters ▾ cascade
included); tooltips. Inside an item button, the border frame sits under the upgrade glow. A row's or
card's action button (Ask, Offer, No action, Ask ML) sits at `LAYERS.LEVEL.ROW_ACTION` over its row,
above the row's text cells and their hit frames (`WindowRows.RaiseAction`, rolls UX spec §3.1), so a
long line never covers it or takes its clicks. No frame changes strata at runtime.
`tests/test_layers.lua` pins each class.

## Skins

The window and every surface around it are painted from the skin the player picks
(LibKa0s-Skin-1.0, skinning-§4): `core/SkinSetup.lua` registers the owner `DropWatcher` with its
`dw.*` owner tokens and publishes `NS.Skin`, and no look value is typed at a call site. The choice,
the HUD border, the colors and shadow companions, the row washes, the window's surfaces, the header
band, the first-run picker, the settings panel, fonts and the intentional exceptions are in
[`skins.md`](skins.md#skins).

## Taint Notes

Every frame the addon builds is a plain, never secure `Frame`, so it shows, hides and moves in
combat; the chat sender and the trade action are wrapped in `core/Compat.lua` and called only from
a click or the ask queue's timer, after combat, range and restriction checks; the inspect broker
watches `NotifyInspect` through `hooksecurefunc` and never clears an inspect it did not start; the
simulator's seam keeps sends, inspects and trades from the client; the roll popup mark only reads
Blizzard's popups and hooks their `OnShow` / `OnHide` once; the master-loot kind only reads the loot
window; and the four confirmations take `preferredIndex = 3`. The whole account, touch by touch,
is in [`taint.md`](taint.md).

## Known Limitations

What the addon does not do yet, or cannot know without the client. In short: the owner has recorded a
client pass for most in-game checks, the encounter-time chat and loot readings and the raid trade
rule among them; nine are marked passed only provisionally (issue #15) and some newer checks have
no result yet; a non-English client shows no upgrade-track change; a delve's tier is not read, and a
tier token's slot is read from its English text (TT-1), and a token it misses is judged in any slot;
a caged battle pet (a `|Hbattlepet:` link) is never watched, a recipe's known state is read from its
*Already known* tooltip line (`ITEM_SPELL_KNOWN`), a lockbox from its *Locked* or *<Right Click to
Open>* line (RX-04, probe P-BOX), the rolled-on catch-all sees only rolls (never a master-loot
hold), and the item kinds and item lists apply to new drops only; your gear is a per-slot best, not
a loadout planner; your own drop is offered only while another player is in your group (never to
followers or a delve companion); an off-spec is judged on item level alone, and a looter's on the
gear they wear; a reload brings the session's drops back (a cleared one stays cleared, an asked one
reads Asked) but starts a new key header mid-key and forgets who your own drops were offered to, and
a relog starts an empty Drops tab (the session is the login); the roll popup mark is not drawn in
WoW Forever's gamepad mode, whose roll list (`GamepadGroupLootRollFrame`) is not the four popups;
the roll clock's units, your popup's own timer and when a roll's numbers appear are unconfirmed
(probes P-R1, P-R4 and P-R6), the loot history gives the count line no Disenchant choice (probe
P-R7); under master loot two copies of one item on one corpse collapse to one awaiting item, and a
raider may not see the master looter's slots at all (probe P-ML1), nor is the loot threshold a
raider reads confirmed (probe P-ML3); the simulator and test mode have no master-loot timeline step
or sample beyond `/dw sim ml`; the Forever port's probe sheet is still unanswered; the
History card shows only what a kept entry holds; Insights reads only the kept history (the retention
window, pruned a whole group at a time), infers asks and offers from trades settled before they were
stamped (so the old success rate reads high, and an old gain is the verdict as last judged), has no
per-boss breakdown inside a Mythic+ key, and reads a collectible recorded before issue #13 as
equipment; an install missing LibKa0s shows no toast (its shell is LibKa0s-Toast-1.0); and a
simulation does not exercise every live path (a member's spec, cross-source de-duplication, a
situation's tracking switch); auto-close's settings row sits on the line beneath Auto-open the
window rather than indented (RX-10). Item Search's limitations went with it to Ka0s Item Search, now Ka0s Search
Master (DropWatcher#19). Every limitation, with its smoke-check id, is in
[`known-limitations.md`](known-limitations.md).

## Documentation map

Every `.md` under `docs/` appears in exactly one table below. Out of scope and named once each as
directories, never row by row: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`,
`docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/`, `docs/seed-research/<date>-<flavor>/`
(the seed-validation bundles), `docs/test-sim/<date>/` (the test and sim mode re-looks of
`/dev-copilot:wow-test-sim-mode-data`, frozen from approval but for their plan's ledger),
`docs/settings-rework/<date>/` (older settings re-looks, kept as history, frozen
like every bundle store; the kit's prose gate skips it and `docs/test-sim/` from LibKa0s v1.130.0),
`docs/settings/<date>/` (the settings panel reviews of `/dev-copilot:wow-settings`, frozen from approval but for
their plan's ledger),
`docs/debug-coverage/<date>/` (the debug coverage checks of `/dev-copilot:wow-debug-coverage`, frozen from approval but for
their plan's ledger),
`docs/pre-release-checklist/` (the release records, one `<date>/` bundle per check, and the living
`attempt.json` beside them),
`docs/superpowers/` (the research bundle, the design spec and the checkpointed plan) and
`docs/investigations/`.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon is for, what exists at this version, and what it deliberately does not do |
| `module-map.md` | Every non-vendored file, its responsibility, and the TOC load order, the folders read in turn, and the per-client feature table (clients-§4), spilled whole from the hub (the verdict engine's seam `core/VerdictSetup.lua` and its views `core/VerdictViews.lua`, the off-spec look `modules/OffSpecCells.lua`, the upgrade glow `modules/Glow.lua` and every item icon's look `modules/IconStyle.lua`) |
| `schema.md` | The SavedVariables shape, every default, and the migration path |
| `settings-panel.md` | The `Page \| Covers` table and the page → tab → row tree |
| `data-flow.md` | The loot pipeline end to end, then each stage (and, last, Event Subscriptions: every game event with its handlers, and the simulator's host contract): a setting written, the show decision, the repaints, the feed, inspecting, the trade timer, the sends, the history, the Insights tab, the toast and auto-ask, and the off-spec verdict with its tones and ask precedence, Can't use and Trade's Can't use in dim red, and the upgrade glow |
| `common-tasks.md` | Recipes for the changes made most often here |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | The slash surface is non-trivial: `grep -cE '^    \{"[a-z]' settings/Slash.lua` (the rows of the static `NS.COMMANDS` table, the same on both clients) answered 35 on 2026-12-08 |
| `profiles.md` | Present | The Profiles page ships in the options UI |
| `debug.md` | Present | The diagnostics dump ships in every addon (debug-logging-§14) |
| `midnight-quirks.md` | Present | Clients includes Retail (documentation-§3): the vendored Retail catalog block (client-quirks-§1), then the addon's own Retail client-version workarounds; `core/Compat.lua` carries the addon's own client-version workarounds (secret guards on tooltip and gate answers, the deprecated-global fallbacks, enums by name, the trade-time decode) |
| `forever-quirks.md` | Present | Clients includes Forever (`Retail · Forever`, forever-quirks-§1): the vendored Forever catalog block, then the addon's own Forever workarounds (the WoW Forever table: spec, Pawn, ranged slot, `lootListKey`) |
| `compat-layer.md` | Present | The compat family publishes addon-specific shims (three or more), counted across the family per documentation-§3: `cat core/Compat*.lua \| grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` answered 101 on 2026-12-31 (`core/Compat.lua` 42, `core/CompatClient.lua` 13, `core/CompatLoot.lua` 16, `core/CompatWorld.lua` 18, `core/CompatItem.lua` 4, `core/CompatJournal.lua` 5, `core/CompatCollect.lua` 3; down from 132 when LibKa0s#111 moved the duplicate reads out, and from 100 when `PixelFactor` retired into LibKa0s-Core-1.0's `PixelSize`, RV124A-DW; up from 99 with the loot-spec reminder's `PlayerSpecID` and `LootSpecID`, DW-7, and the simulator's `ClassSpecIDs`, TS-3) |
| `message-bus.md` | Present | More than ten messages are defined: `grep -cE '^    [A-Z_]+ += "Ka0s_DropWatcher_' core/Bus.lua` (the `NS.MSG` catalog) answered 11 on 2026-12-08 (`PENDING_CHANGED`, DW-FP14, was the eleventh) |
| `known-limitations.md` | Present | Known Limitations passed roughly 60 lines in this hub and spilled there |
| `taint.md` | Present | Taint Notes passed roughly 60 lines in this hub (65 on 2026-12-08) and spilled there |
| `forever-probes.md` | Present | Clients includes Forever and the port carries unanswered probes (documentation-§3, v2.127.0): `grep -c 'Result:$' docs/forever-probes.md` answered 34 on 2026-12-08. The WoW Forever port's in-game probe sheet: each open read of the port's design and research, a line to type and what to read (linked from `smoke-tests.md` and `known-limitations.md`) |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate and the release gate |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `design-readings.md` | How the code reads every case the design spec leaves open, module by module (linked from `known-limitations.md`) |
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:wow-validate-seeds` runs: the enum-literal and skill-line flavors (`retail` on `wow`, `forever` on `wowf`; the class lists' are LibKa0s's `retail-classes` and `forever-classes`), `tools/seeds/seeds.py`'s steps, the precedent a ruling follows and the gate |
| `skins.md` | Skins and Tooltip placement, spilled from this hub (documentation-§3): every surface the skin paints, the Skin tab's rows, the HUD border, the companions, fonts, the intentional exceptions, and where every tooltip opens |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |

## Documented deviations

The single home for a ratified deviation from the Ka0s WoW Addon Standard (documentation-§3). A
deviation not in this table is not ratified.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| library-stack-§7, anti-pattern #47 | The chat sender (`Compat.ChatSender`) and the tooltip line reader with its duration decoder (`Compat.ReadTooltipLine`, `DecodeDuration`, its parsing in `core/TextParse.lua`) are written in this addon, not taken from LibKa0s | No LibKa0s major carries them, and MultiMeters' `ChatSender` is the only other copy; the promotion bars (two consumers with the same semantics) are not met. The LibKa0s promotion issue, [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) (design spec §14), was rejected | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): no new major (v1.72.0 moves Perf.lua to minor 15 and the kit to revision 39 only). Re-checked 2026-10-22 against LibKa0s v1.75.0: LibKa0s#49 was ruled will-not-do, the chat sender for having no content (its fallback rung is unreachable on every admitted client) and the reader and decoder for having one consumer; the recorded rejection is the library repo's `docs/api/Compat/version-1-docs.md`, *Censused for #49 and rejected* and the standard's `open-evolutions`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58*. Re-checked 2026-12-08 against v2.127.0 (audit DRW-25): the chat sender's third-copy trigger fired at the 2026-12-07 harvest (Combat Trail `core/Compat.lua`, beside this addon's and MultiMeters'), and `open-evolutions` records no promotion: the fallback rung is still unreachable, so events-frames-taint-§11 keeps the seam one host line and the standard re-armed the trigger on the send API moving alone | The chat sender: Blizzard moves or reshapes the send API again so the resolver's second rung becomes reachable. The reader and decoder: a second roster addon reads tooltip lines with first-answer semantics keyed by `Enum.TooltipDataLineType`, or decodes a whole localized duration sentence from the client's GlobalStrings |
| library-stack-§7, anti-pattern #47 | The loot parser (`modules/LootParser.lua`: the `LOOT_ITEM*` GlobalStrings compiled into patterns for every looter, rebuilt when the globals change, the upgrade and crafting echoes rejected) is written in this addon, not taken from LibKa0s | No LibKa0s major parses loot lines. LootHistory carries the only other parser (`core/Util.lua`), and it reads the player's own loot only, so the semantics differ. The LibKa0s promotion issues, [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) (design spec §14) and [LibKa0s#51](https://github.com/tusharsaxena/LibKa0s/issues/51) (its second candidate), were rejected for it | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): no new major. Re-checked 2026-10-22 against LibKa0s v1.75.0: the parser was ruled will-not-do under #49 and #51 for a correctness disagreement, not only scope (LootHistory treats crafting and refund lines as receipts, this addon rejects crafting lines and has no refund shape); the recorded rejection is the library repo's `docs/api/Item/version-3-docs.md`, *What this major is not* and the standard's `open-evolutions`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | A second addon needs every looter's loot **and** the consumers agree in writing on which line kinds are receipts (crafted, refund, bonus roll, pushed), or a third loot addon appears whose receipt set matches one of the two exactly. LootHistory needing third-person loot alone does not fire it, because it leaves the crafted-line disagreement in place |
| library-stack-§7, anti-pattern #47 | The restriction tracker (`modules/Restrictions.lua`: the restriction event's hints, the chat lockdown and the combat edges folded into `CanSendChat`, `CanInspect`, `CanTrade` and `ActiveReason`) is written in this addon, not taken from LibKa0s | No LibKa0s major tracks the 12.0 restrictions. AuraMaster, ConsumableMaster and MultiMeters react to `ADDON_RESTRICTION_STATE_CHANGED`, but to re-run their own work, not to answer what is allowed, so the semantics differ. QuickComms carries a copy of this tracker whose announce edge differs (it also has no `CanInspect` / `CanTrade`). The LibKa0s promotion issue, [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) (design spec §14), was rejected | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): no new major. Re-checked 2026-10-22 against LibKa0s v1.75.0: LibKa0s#49 was ruled will-not-do for the tracker (a same-author copy under ten days old whose edges already diverged) and deferred the four restriction readers as guards; the recorded rejection is the library repo's `docs/api/Compat/version-1-docs.md`, *Censused for #49 and rejected* and the standard's `open-evolutions`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | At least two of: a third roster addon, not a copy, needs a restriction answer set; this tracker and QuickComms' copy converge on one announce edge and one answer set; 12.2 ships with no change to `Enum.AddOnRestrictionType`, the event payload or the chat-blocking classification |
| localization-§4 (anti-pattern #37) | A tier token's slot is read from its own text against English words held in the enUS locale table (`locales/enUS.lua`, the TT-1 block): its Use text (the `appropriate for your class` phrase and `set <slot> item`) and, for an older class-group token, the slot nouns in its item name (`Gauntlets of the Foreseen Conqueror`); an omni Curio is told by its name ending in `Curio`. The parsing is LibKa0s-Verdict-1.0's TierTokens (since the Item Search split), handed the locale table's words (`NS.L`, `core/VerdictViews.lua`) | No ID-based answer exists without a hand-kept itemID table each season, which the owner's TT-1 request rules out; no GlobalString carries these phrases. A miss degrades, unevenly. On a non-English client the Use-text and name rungs match nothing: a token with a Classes line is read by its localized tooltip slot line where it has one (the verdict engine's own `TierTokenSlot` read, LibKa0s-Verdict-1.0's `lib.Reads` through `v.R`, matches the client's `INVTYPE_*` GlobalStrings), else judged as `any` slot (the best of the five tier slots); a Curio, or a token with neither a Classes line nor the English Use phrase (the Midnight tokens), is not seen as a token at all and is judged as the plain item it is (`unknown`, not gear). The `any` fold can also pick a slot the token does not make (it tries all five tier slots), on English clients too, for a token whose text names no slot. Curio detection by name works on English clients only | 2026-11-05 (owner, TT-1) | A non-enUS locale ships, or Blizzard exposes a token's slot through an API or an ID field |
| localization-§4 (anti-pattern #37) | `C.TRACK_TIER` (LibKa0s-Verdict-1.0's `VerdictConstants.lua`, which the engine's facts read since the Item Search split) maps an upgrade track's English name (`Explorer`, `Adventurer`, `Veteran`, `Champion`, `Hero`, `Myth`) to its tier, the fallback the engine's `Facts.TrackTier` takes when the track carries no `trackStringID` that `C.TRACK_TIER_BY_STRING_ID` knows | That id table is still empty (smoke check `FEED-5` records the client's ids), so the English name is the only ID-less key to a track's order. A miss degrades safely: a localized track name matches nothing, the tier stays nil and the kernel leaves the track delta unset, never a wrong one | 2026-11-05 (owner, by the TT-1 ruling) | A non-enUS locale ships, or `C.TRACK_TIER_BY_STRING_ID` is filled from the client's ids |
| standalone-windows, *Tooltip placement* rule 1 | A main-window row's body tooltip opens flush beside the window itself (right when it fits, else left, 2 px off, level with the row) and goes outside the whole window group only when that flush spot would overlap a shown docked panel (the Rolls or Offer panel); rule 3 (never over a frame of the group) still holds. A docked panel's own rows keep rule 1 | The owner's ruling on the adoption smoke (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/inputs/OWNER_FEEDBACK.md`, img-15 and img-16): a tooltip beyond the Rolls panel when the panel is nowhere near it is too far from the row (AF-DW-TIP) | 2026-11-19 | the standard adopting a flush-first body rule, or LibKa0s-Tooltip-1.0 gaining one |
| standalone-windows, *Which marks a window owes* (anti-pattern #120) | The roll popup mark's side card carries a `Drop Watcher` header and no close (nor settings or lock) | The owner's ruling (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/inputs/OWNER_FEEDBACK.md`, img-17): "no window controls needed". The card is an overlay that lives and dies with Blizzard's roll popup (and test mode's stand-in), not a window the player opens or closes; Settings › Drops › Rolls › Mark the roll popup turns it off (AF-DW-ROLLHDR) | 2026-11-19 | the card becoming movable or outliving its popup |
| options-ui-§17 | the class-color companion sits below its swatch in the tab's mirrored two-column layout | owner's choice: main spec left, off-spec right on every row | 2026-10-18. Re-checked 2026-11-28 against v2.119.0 and v2.122.0 (audit DRW-11): neither edit moves the companion's placement. v2.119.0 added the class, skin, swatch precedence and *A preview shows a class*, and v2.122.0 the `disabledIf` MAY; the placement sentence (*placed immediately to its right in the two-column layout*) is unchanged since v2.38.0 | options-ui-§17's placement sentence changes, or LibKa0s gains a mirrored color-pair layout |
| automated-tests-§4 (anti-pattern #53) | DRW-30: fourteen files stay in the 1000-1500 line band past three release runs: `locales/enUS.lua`, `modules/CompactGroup.lua`, `modules/History.lua`, `modules/TestData.lua`, `modules/Window.lua`, `modules/WindowCells.lua`, `modules/WindowGroup.lua`, `tests/test_feed.lua`, `tests/test_rolls_panel.lua`, `tests/test_schema_rows.lua`, `tests/test_settings_pages.lua`, `tests/test_window_group.lua`, `tests/test_window_shell.lua` and `tests/wow_mock.lua`. Owned by the addon's owner | They are flat tables, suites that grow with their cases, and modules with no function over CCN 15; none is over layout-§1's 1500-line cap. `TestData.lua` and `WindowGroup.lua`, the two past the 1250 lines their own dispositions set, were split under this id (`modules/TestDataForever.lua`, `modules/WindowActions.lua`) and are listed because they are still over 1000 | 2026-12-31 (owner, audit `docs/audits/2026-12-30` DRW-30); `CompactGroup.lua` and `Window.lua` added 2027-01-01 (owner, at their third release run) | One of them passes 1400 lines, or gains a function over CCN 15 |

### Files over the 1500-line cap

The layout-§1 census of authored `.lua` files over the 1500-line cap. Vendored code (`libs/`,
`tests/_kit/`) is out of scope. The one generated file, `core/RecipeReagentsForever.lua`, went with
Item Search (DropWatcher#19).

Nothing is over the cap today. `locales/enUS.lua` came back under it when the settings panel's
strings moved to the topic file `locales/enUS_Settings.lua` (feedback-21); the
tooltips' rows moved to `locales/enUS_Tooltips.lua` after them (2026-10-31). Both are split on
localization-§6's shape, which owes no row here. The file has since grown back into the 1000-1500
band, which the DRW-30 row above covers.
