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
LibKa0s v1.124.1 payload (twenty-nine majors; media/icons pruned to the declared subset,
media/sounds to none), twenty-one wired with one setup file each, two reached directly by the
files that use them (`LibKa0s-Role-1.0` from `core/Compat.lua` and `core/CompatClient.lua`, and
`LibKa0s-Tooltip-1.0` from `modules/RowTooltip.lua`, whose minor 2 `PlaceOr` and `FollowGrowth`
place every tooltip and follow the item tooltips' late growth, RV124A-DW) and six deliberately
unwired: `LibKa0s-IconBrowser-1.0`, since this addon offers no icon picker, `LibKa0s-Callout-1.0`,
since it draws no callout, `LibKa0s-ForeverDB-1.0` and `LibKa0s-WaypointArrow-1.0`, which only Item
Search read and which went with it to Ka0s Item Search (DropWatcher#19), `LibKa0s-Feed-1.0`, since
the addon hosts no feed widget, and `LibKa0s-TooltipBlock-1.0`, whose port of the tip grid and the
item-tooltip refill hook the owner declined (v1.124.0 re-vendor,
[`revendor/2026-12-01-v1.124.0/03_DECISIONS.md`](revendor/2026-12-01-v1.124.0/03_DECISIONS.md));
each loads and creates nothing until a host calls it. `modules/IconStyle.lua` also reads Core's
`PixelSize` (CorePixel minor 2, RV124A-DW) directly for the icon edge (`DEPENDENCIES.md` lists the
toolchain):

| Major | Setup file | Gives |
|---|---|---|
| Core | `core/CoreSetup.lua` | the `[DW]` printer, secret-safe stringifier, SafeRegister family, the skin, the close mark, the resize grip |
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
| Widgets | `core/WidgetsSetup.lua` | the window's flat dropdowns (`NS.MakeDropdown`), the shared menu on a host's rows (`NS.ContextMenu`: the compact Filters ▾ cascade, V89A-DW, and the History row menu at the pointer, V89A-DWH) and its `NS.CloseMenu`, TestStrip (the mode strips, `NS.MakeTestStrip`: the amber test-mode banner, DW-06, LibKa0s#48, and the cyan simulation strip, `kind = "sim"`, Widgets minor 14, DW-10; docked under a title bar, `dock = "title"`, Widgets minor 27, with `NS.TestStripHeight`), Footer (the main window's footer, `NS.MakeFooter` and `NS.FooterMetric`, Widgets minor 27, UC-DW), HeaderButtons (every window's title-bar marks, `NS.HeaderButtons`, WidgetsHeader minor 1, AD-86-DW) and SearchBox (the filter bar's search, `NS.MakeSearchBox`; DW-07, LibKa0s#52) |
| Sim | `core/SimSetup.lua` + `modules/Sim.lua` | the simulator: the answer seam over the compat family (`NewSeam`) and the verdict instance's reads (`Cover`), the session and its two-phase stop, the timeline, the `/dw sim` grammar and the step panel; DropWatcher hosts its scenarios, world providers, event drivers, restriction model and nine verbs (DW-02..DW-04) |
| Charts | `core/ChartsSetup.lua` | the Insights tab's cards and chart renderers (`NS.Charts`, a context per pane through `NS.ChartsHost()`, the skin owner `DropWatcher`; issue #12); without it `NS.Charts` is nil, with no drawing stub (anti-pattern #73), and the tab keeps its filters and strip and says the charts are unavailable |
| Glow | `core/GlowSetup.lua` | the stateless LibCustomGlow-1.0 driver behind the upgrade glow (`NS.GlowLib`, read by `modules/Glow.lua`; DW-08, LibKa0s#56); without it no icon glows |
| Toast | `core/ToastSetup.lua` | the alert-toast shell under the upgrade toast (`NS.NewToast`, called by `modules/Toast.lua`; LibKa0s#60, AT-A2): the queue, the stack (Toast-1.0 minor 4's opt-in `stack`, `stackGrow` and `SetStack`: up to `toast.stack` toasts at once, each on its own pooled frame, DW-T2), the countdown and its hover pause, the close mark and right-click, the HIGH tier, the drag, the scale and the sound, around the content `modules/Toast.lua` builds; without it (`NS.ToastStub`) no toast shows. |
| Skin | `core/SkinSetup.lua` | the skin the addon wears (skinning-§3): the owner `DropWatcher` with its twenty-three `dw.*` owner tokens, the facade `NS.Skin`, the Skin tab's read and write seams and the first-run skin picker ([§ Skins](#skins)); without it a degraded facade answers Ka0s Default's values |

Without LibKa0s-Widgets-1.0 the window draws no dropdown and no search box at all (`NS.MakeDropdown`
and `NS.MakeSearchBox` answer nil, and nothing filters by text), `NS.ContextMenu` answers nil (no
Filters ▾ in compact; the History row menu is the client's `MenuUtil` menu), `NS.CloseMenu` is a
no-op, and test mode and a simulation draw no strip (`NS.MakeTestStrip` answers nil, the body moves
nothing and the `TEST MODE` / `SIM` title word marks the mode; with the library, a word shows only
while the window is minimized, DW-10; the Rolls panel then draws no strip either and its body stays
under the band, RX-21). Each setup file holds a descriptor and a degradation stub (no library,
`NS.MakeFooter` answers nil and the window and the Offer panel lay `NS.BareFooter`, a frame of the
footer's height with its two lines and the same marks, plain buttons at the published size and
pitch, and no hairline or grip corner, so the footer's controls stay in reach, RX-30), and
`tests/test_surface_parity.lua` holds every stub to the live surface.

The main window (`modules/Window.lua`) is a non-secure standalone frame with the shared Ka0s edge,
built on its first show; one ladder decides when it is on screen ([`data-flow.md`](data-flow.md)).

## Module Map

The authored files load from the TOC in the standard's folder order; every one, its kind, its
one-line responsibility and why its position is load-bearing or conventional is in
[`module-map.md`](module-map.md), the only inventory. In short:

- `locales/` and `core/`: the strings, the identity, one setup file per LibKa0s major, the compat
  family (`Compat.lua`, `CompatClient.lua`, `CompatWorld.lua`, `CompatItem.lua`, `CompatJournal.lua`, `CompatCollect.lua`, `CompatLoot.lua`, the only files that name the client
  globals they wrap, with the pure parsers in `TextParse.lua`) and the simulator's answer seam over
  it (`SimSetup.lua`, LibKa0s-Sim-1.0's `NewSeam`), the game-data tables, the session state, the
  addon object with its lifecycle and shared host handlers, the verdict engine's seam
  (`VerdictSetup.lua`: this addon's one instance of LibKa0s-Verdict-1.0, its host and its
  stand-in; `VerdictViews.lua`: the names the readers reach it by), and the migration runner.
- `defaults/Profile.lua`: every default value (`NS.C`).
- `modules/`: the simulator's session (`Sim.lua`: LibKa0s-Sim-1.0 hosting DropWatcher's scenarios,
  world providers, event drivers, restriction model and nine verbs); the login session
  (`Session.lua`, the session start and This instance kept per character across a reload); the
  verdict engine is LibKa0s-Verdict-1.0's since the Item Search split (DropWatcher#19): the kernel
  and its off-spec pass (a drop your current spec can't use judged for the other specs of your
  class), the class lists, the item kinds and the collection verdict (issue #13: a mount, pet,
  toy, recipe or cosmetic is judged new or collected, feed-only; since RX-04 a lockbox (`lockbox`,
  its own kind since RX-15), a bag, quiver or ammo pouch (`container`), a crafting reagent
  (`reagent`, the Trade Goods class, DW-RG1) and an item of no kind rolled on under the catch-all
  (`other`) read their kind word, Lockbox, Container, Reagent or Item, feed-only with no gain, on
  the rows, the cards, Rolling now and the roll popup), the tier-token pass (the slot a token
  makes, read from its Use text, else its name (TT-1), and the best tier slot of a token whose
  slot it cannot read or an omni Curio, so a token is judged as gear), the scorers, the item
  facts cache and your gear snapshot, all reached through `core/VerdictViews.lua`. This addon
  keeps what is its own: the feed's re-read of the collectibles (`CollectFeed.lua`, run on the
  engine's collection change, and its `IsFeedOnly`), the worn quality per slot the quality gate
  reads (`GearQualities.lua`), the group-side judging (`Inspect.lua`, which calls the same kernel
  with another player's candidate); the item lists' one writer (`ItemLists.lua`: Always watch and
  Never watch, which the panel and the CLI share); the edges that read the client; the feed that orchestrates
  them, with its judge and its re-judge path (`FeedJudge.lua`, `FeedRejudge.lua`, DRW-19), its
  counts, rosters, places and recorders, and beside it the store of drops seen but
  not yet assigned (`Pending.lua`: open group-loot rolls, and `PendingML.lua`'s master-loot drops
  awaiting the master looter, drawn by the Drops tab's Rolling now section, `WindowPending.lua`,
  over the pure `RollCells.lua`, with your verdict marked on Blizzard's own roll popup,
  `RollPopup.lua`); the recorded and opt-in features (History, its retention and the feed rebuilt
  from it after a reload, `FeedRestore.lua`; the Insights tab's pure filters and one stats pass over
  the kept history, `InsightsFilters.lua` and `InsightsStats.lua`, issue #12; the toast, its content
  on LibKa0s-Toast-1.0's shell, and auto-ask); the simulator's host half: its world providers
  (`SimWorld.lua`), item pool and group (`SimPool.lua`, `SimRoster.lua`), event drivers
  (`SimEvents.lua`), scenarios and timeline steps (`SimScenario.lua`), loot report (`SimReport.lua`)
  and the step panel's fields (`SimPanel.lua`; the panel, the session, the step machine and the verb
  grammar are LibKa0s-Sim-1.0's); then the window: its shell, chrome, its tab strip
  (`WindowTabs.lua`, RX-27: the tabs, their panes and the tabs' registry), three tabs (Drops,
  History and Insights, whose cards and chart sections draw through LibKa0s-Charts-1.0:
  `InsightsRows.lua`, `InsightsSections.lua`, `WindowInsights.lua`), the footer's controls as the
  library footer's marks and Expand all / Collapse all (`FooterRow.lua`), pure cell composers (an
  off-spec verdict's look, `OffSpecCells.lua`, and a collectible's, `CollectCells.lua`, among them),
  the two detail cards (the Drops card, and the History card drawn from a kept snapshot,
  `HistoryCard.lua`), tooltip placement, the upgrade glow on a drop's icon (`Glow.lua`,
  LibCustomGlow-1.0), every item icon's look (`IconStyle.lua`: Window › Icons' zoom and border),
  compact mode's switch and bodies, auto-close (`WindowAutoClose.lua`, RX-10: a window an auto-open
  showed closes once nothing is rolling and no drop has come for `window.autoClose.seconds`), the
  Rolls panel (`RollsPanel.lua` and the pure `RollsPanelRows.lua`, RX-17: a read-only panel docked
  beside the window listing every watched roll and every player's roll on it; finished rolls stay
  until every roll is over, then the panel stays `rolls.panel.linger` seconds and closes (RX-21's
  panel-level linger); auto-close waits while it holds a block its close button has not put away
  (RX-28); RX-18's raid mode past five members (or a roll of more than five players) folds Pass and
  Waiting, the body scrolling; RX-19: test mode's sample roll fills it and `/dw sim raid` shows raid
  mode; RX-21: flush with the window, 290 wide (250 compact), the test or sim strip under its title
  bar, item headers in the section-header look with a collapser, one Expand all / Collapse all
  toggle (RX-25), every item open by default, no verdict line, alternate row shading, every roll
  number, tooltips), test mode and the diagnostics.
- `settings/`: the schema seam and its rows (the hand-written ones, then the composed blocks the
  Options instance emits: Master controls in `Panel.lua`, Window › Icons' border in
  `ComposedRows.lua`), the options pages and their editors (Drops › Item lists' in
  `ListEditors.lua`), the slash table,
  the slash-only and `/dw sim` verbs, and Profiles, last.

The window only listens: it reads the engine through read-only accessors and the bus, and every
button goes through the host handler its slash verb shares.

### Per-client features (clients-§4)

Drop Watcher serves Retail and WoW Forever. The table names each feature that serves one client,
or that both clients have in a shape of their own (Forever port design §4.4); every feature it does
not name serves both. The Client column takes the standard's tokens alone: `retail`, `forever` or
`both`. A feature both clients have in their own shape is two rows, one `retail` and one `forever`,
its two lists picked once by `ClientKey()` (clients-§5), never a filtered Retail list. A `both` row
is a feature the port added that serves both clients in one shape, listed so the port's surface is
in one place. A declaration is `clients = { ... }` on the row, the event row, the column or the
seed list; `C.FEATURE_CLIENTS` (`core/Constants.lua`) names the Retail-only features DW-FP10 and
DW-FP11 gate, and `C.FEATURE` holds each one's `ForClient` answer, read once. A default only a
Retail-only feature reads is added on Retail alone (`defaults/Profile.lua`, DW-FP21). The table
stays in this hub as clients-§4 asks, though it is most of Module Map's length and keeps the hub
over documentation-§3's roughly 400 lines; [WowAddonStandards#19](https://github.com/tusharsaxena/WowAddonStandards/issues/19)
tracks that conflict between the two rules.

The two class lists are seed data, LibKa0s-Verdict-1.0's `VerdictClassData.lua` since the Item
Search split (vendored at `libs/LibKa0s/`), and their seed contract is LibKa0s's since LibKa0s#109:
its `tools/seeds/classseeds.py`, flavors `retail-classes` and `forever-classes` of its
`docs/validate-seeds.md`. This repo's `tools/seeds/seeds.py` re-validates its own seeds against each
client's DB2 on wago.tools (clients-§10, product `wow` for Retail and `wowf` for Forever):
`core/Constants.lua`'s enum fallback literals and the recipe skill lines (`C.RECIPE_SKILL_LINE`,
`modules/CollectCells.lua`'s `PROFESSION`). Every flag is ruled as data
(`tools/seeds/<flavor>_rulings.json`) and each run is a frozen bundle under
`docs/seed-research/`. The procedure is [`validate-seeds.md`](validate-seeds.md). The generated
recipe-reagent table and the hand-curated gathering nodes went with Item Search to Ka0s Item
Search (DropWatcher#19), with their generator `tools/seeds/recipes.py`.

| Feature | Client | Gated in |
|---|---|---|
| The default skin: Ka0s Default (`NS.DEFAULT_SKIN = Skin:DefaultSkin()`, skinning-§2, DW-FP03) | `retail` | `core/SkinSetup.lua`, `defaults/Profile.lua` (`skin.skin`) |
| The default skin: WoW Forever (the same read) | `forever` | `core/SkinSetup.lua`, `defaults/Profile.lua` (`skin.skin`) |
| The open-world group's defaults, untracked and not auto-opening, and the feed's Fixed minimum quality, Rare (`feed.quality.fixed = 3`) | `retail` | `defaults/Profile.lua` (`SITUATIONS`, `FIXED_QUALITY`, picked by the client once at load) |
| The open-world group's defaults, tracked and auto-opening, and the Fixed minimum quality, Uncommon (`2`; rolls UX ruling 7, RX-01) | `forever` | `defaults/Profile.lua` (`SITUATIONS`, `FIXED_QUALITY`) |
| Character names: `Name-Realm` (`Compat.UnitCharacterName`, `Compat.CharacterKey`, forever-quirks-§4, DW-FP04) | `retail` | `core/CompatClient.lua`, `modules/Roster.lua`, `modules/SimRoster.lua` (sim names per client) |
| Character names: the whole name, first name and surname, no realm (the same reads) | `forever` | `core/CompatClient.lua`, `modules/Roster.lua`, `modules/SimRoster.lua` |
| The class data: Retail's classes and specs (DW-FP05) | `retail` | `libs/LibKa0s/VerdictClassData.lua` (LibKa0s-Verdict-1.0's lists), `core/VerdictViews.lua` (`NS.ClassData`, the client's list), `libs/LibKa0s/VerdictEvaluate.lua` |
| The class data: Forever's nine classes keyed `"<classFile>:<tree>"` by talent tree, armor by level (`CD.ArmorFor`, plate or mail from 40, reason `armorLevel`) and the soft stat gate (`CD.STAT_GATE`, DW-FP05) | `forever` | `libs/LibKa0s/VerdictClassData.lua`, `core/VerdictViews.lua`, `libs/LibKa0s/VerdictEvaluate.lua` (the stat and armor gates) |
| The ranged slot plan: a bow, gun, crossbow or wand fills both hands (DW-FP06) | `retail` | `core/Constants.lua` (`SLOT_PLAN_RANGED` per client, joined into `C.SLOT_PLAN`) |
| The ranged slot plan: slot 18 (`C.SLOT.RANGED`) holds ranged and thrown weapons, wands and relics, and the snapshot and the inspect read it (DW-FP06) | `forever` | `core/Constants.lua`, `libs/LibKa0s/VerdictGear.lua` (the engine's snapshot), `modules/Inspect.lua` |
| Pawn and your weights by spec (DW-FP07) | `retail` | `core/Compat.lua` (`PawnScaleForSpec`, `PawnVisibleScale`), `libs/LibKa0s/VerdictReads.lua` (`PawnClassScales`), `libs/LibKa0s/VerdictScore.lua`, `libs/LibKa0s/VerdictSettings.lua` (the weights editor) |
| Pawn and your weights by talent tree: Pawn's Classic scale per tree, the best of the class's scales for a looter, weights keyed `"<classFile>:<tree>"`, the class list's `PAWN_BY_TREE` (DW-FP07) | `forever` | `core/Compat.lua`, `libs/LibKa0s/VerdictScore.lua`, `libs/LibKa0s/VerdictSettings.lua` (the weights strip's trees) |
| Item-level-first verdicts: `opts.verdictMode` is `ilvlFirst` (DW-FP08) | `retail` | `modules/LootFeed.lua` (`LF.VERDICT_MODE`), `libs/LibKa0s/VerdictEvaluate.lua` (`decide`) |
| Score-first verdicts: `opts.verdictMode` is `scoreFirst` (the score decides, item level breaks a tie within 1%, `noScore` falls back to item level; the verdict's `led` says which decided, and a score-led upgrade passes the toast's and auto-ask's least gain, DW-FP08) | `forever` | `modules/LootFeed.lua`, `libs/LibKa0s/VerdictEvaluate.lua`, `modules/Toast.lua`, `modules/AutoAsk.lua`, `modules/Asks.lua` (`{mygain}`), `modules/WindowCells.lua` (`VERDICT_MEANS`), `modules/MineCells.lua` (`EXPLAIN`: the Offer panel's For them on an upgrade reads a higher score, item level breaking a tie) |
| Test mode's and the simulator's seeds: Retail's classes, places and history samples (DW-FP09) | `retail` | `modules/TestData.lua`, `modules/SimScenario.lua`, `modules/SimRoster.lua` (seed lists per client) |
| Test mode's and the simulator's seeds: Forever's nine classes, its places and its history samples (DW-FP09) | `forever` | `modules/TestData.lua`, `modules/SimScenario.lua`, `modules/SimRoster.lua` |
| Mythic+, delves, follower dungeons, Raid Finder, scenarios: their situations, rows and sim scenarios | `retail` | `core/Constants.lua` (`C.SITUATIONS`, `C.DIFFICULTY_KIND`), `defaults/Profile.lua`, `modules/SimScenario.lua` (seed lists per client) |
| The words Mythic+, delve and follower in shared text: the Compact view in a run row's tooltip (a dungeon or raid on Forever), By boss's empty line (no whole-key runs on Forever), your own drop's solo No action hint (no followers or companions on Forever), the `/dw diagnostics` and `/dw situation` inputs `challengeMode`/keystone, `delve` and `follower` | `retail` | `settings/SchemaRows.lua`, `modules/InsightsSections.lua` (`SX.EMPTY`), `modules/MineCells.lua` (`ALONE_HINT`), `modules/Diagnostics.lua` and `settings/SlashVerbs.lua` (`INPUT_LINES` per client) |
| `CHALLENGE_MODE_START`, `CHALLENGE_MODE_COMPLETED` and the keystone header | `retail` | `modules/Situations.lua`, `modules/LootFeed.lua`, `modules/Asks.lua`, `modules/WindowCompact.lua` (event rows) |
| `PLAYER_SPECIALIZATION_CHANGED` | `retail` | `core/VerdictSetup.lua` (event row), `libs/LibKa0s/VerdictGear.lua` |
| `TRAIT_CONFIG_UPDATED`, `CHARACTER_POINTS_CHANGED`, `PLAYER_LEVEL_UP` | `forever` | `core/VerdictSetup.lua` (event rows), `libs/LibKa0s/VerdictGear.lua` |
| The Encounter Journal item pool and `EJ_LOOT_DATA_RECIEVED` | `retail` | `modules/SimPool.lua` (`BuildInto`, event row), `modules/SimPanel.lua` (Start's tooltip) |
| The simulator's item pool from your own gear | `forever` | `modules/SimPool.lua` (`BuildInto`), `modules/SimPanel.lua` |
| Transmog: the look read, `TRANSMOG_COLLECTION_UPDATED`, the look chip, the `transmog` template, `messages.transmogAsk` and `messages.templates.transmog` (rows and defaults), the CanIMogIt and transmog diagnostics lines | `retail` | `core/VerdictSetup.lua` (event row), `libs/LibKa0s/VerdictFacts.lua`, `modules/DetailCells.lua`, `modules/Messaging.lua`, `modules/Asks.lua`, `settings/SchemaRows.lua`, `defaults/Profile.lua`, `modules/Diagnostics.lua`, `core/DropWatcher.lua`, `modules/TestData.lua` |
| Upgrade tracks: the Track row, the track in the item level chip and the Ilvl tooltip, the `{track}` token | `retail` | `modules/DetailCells.lua`, `modules/WindowCells.lua`, `core/Constants.lua` (`C.MESSAGE_TOKENS`) |
| Off-spec: the off-spec pass (`OffSpec.Initialized`), the candidates' off-spec gear, the `askOffSpec` template (row and default), the off-spec glow (`Glow.KINDS`, its rows, its defaults, its skin companion), its legend and notes, the auto-ask diagnostics line's `offSpec=` | `retail` | `core/VerdictViews.lua` (`NS.OffSpec.Initialized`, the gate), `libs/LibKa0s/VerdictEvaluate.lua`, `libs/LibKa0s/VerdictGear.lua`, `modules/Inspect.lua`, `core/Constants.lua` (`C.MESSAGE_TEMPLATES`), `settings/SchemaRows.lua`, `defaults/Profile.lua`, `modules/Glow.lua`, `core/Database.lua` (`NS.FULL_SKIN_KEYS`), `modules/OffSpecCells.lua`, `modules/WindowGroup.lua`, `modules/OfferPanel.lua`, `modules/Diagnostics.lua`, `modules/TestData.lua` |
| The simulator's bonus rolls | `retail` | `modules/SimEvents.lua` (`Plan`) |
| The trade rules `personal`, `group` and `legacy` | `retail` | `core/Constants.lua` (`C.TRADE_RULE_NAMES` per client), `defaults/Profile.lua` (`trade.rules` per client), `modules/TradeRules.lua` |
| The trade rule `soulbound` alone: a BoP drop is `no soulbound`, basis `bind`; only a BoE drop changes hands (design §4.6) | `forever` | `core/Constants.lua`, `defaults/Profile.lua`, `modules/TradeRules.lua` |
| The trade timer's countdown and warning (`TradeTimer.Initialized`; on Forever the bag match runs and every entry is permanent), the Drops table's Trade window column and its Shown columns row (`window.columns.tradeWindow`), the `trade.warnAt` row and default, the card's bag-timer basis line, the words `Trade window` on the Offer panel's item line | `retail` | `modules/TradeTimer.lua`, `modules/WindowGroup.lua` (the column's `clients`), `settings/SchemaRows.lua`, `defaults/Profile.lua`, `modules/DetailCells.lua`, `modules/MineCells.lua` (`PanelHeader`), `modules/Diagnostics.lua` |
| General › Role, the role override (`char.role`: Automatic, Tank, Healer or Damage, saved per character through LibKa0s `Role.SetOverride`; on a Druid it picks the Feral Pawn scale, design §11.4, DW-FP22) | `forever` | `settings/SchemaRows.lua` (`role`, `Settings.RefreshRoleTooltip`), `settings/Schema.lua` (the `CHAR` closure row), `core/CompatClient.lua` (`Compat.AutomaticRole`, `Compat.SetRoleOverride`), `settings/Panel.lua`, `defaults/Profile.lua` (`ROLE_DEFAULT`) |
| The per-situation loot rule rows (`trade.rules.<situation>`) and the Situations table's Loot rule column | `retail` | `settings/SchemaRows.lua`, `settings/Editors.lua` (`SITUATION_FIELDS`), `settings/PageEditors.lua` |
| Everyone's group-loot rolls: the pending store's roll kind, the Drops tab's Rolling now section, a rolled drop's Rolls box, the roll table kept in History, the Drops › Rolls rows, `/dw sim roll` and test mode's sample roll (design §5, §8; DW-FP13 to DW-FP17), and `/dw sim raid`'s 40-player roll on six items for the Rolls panel's raid mode (RX-19); since the rolls UX round the icon count line and the every-roll tooltip that Rolling now (full and compact), the Rolls box, History and the popup mark share (`RollCells.CountLine`, `RollCells.Tooltip`, RX-06), and the time left read from your own popup's timer (`Compat.LootRollTimeLeft`) or derived from the history and shown only up to 5 minutes (`RollCells.MAX_LEFT`, RX-02) | `both` | `core/CompatLoot.lua`, `modules/Pending.lua`, `modules/WindowPending.lua`, `modules/RollCells.lua`, `modules/History.lua`, `modules/SimEvents.lua`, `modules/SimRoster.lua` (`Raiders`), `modules/TestData.lua` |
| Master-loot pending and Ask the master looter: an item at or above the group's loot threshold in the loot window you opened, held as awaiting the master looter until a receipt names who got it, the `askML` template and its row, `/dw sim ml` (design §6; DW-FP18, DW-FP19). On Retail the method is Guild Master Loot alone (design §11.2): a declared reach of the client, not a client gate | `both` | `core/CompatLoot.lua` (`LootMethod`, `LootThreshold`, `LootSlots`), `modules/PendingML.lua`, `modules/Asks.lua`, `modules/WindowPending.lua` (`AskAction`), `modules/SimEvents.lua` |
| The roll popup mark: a side card beside each of Blizzard's `GroupLootFrame1..4` (flipped to its left near the screen's right edge), in the window's skin, under a small `Drop Watcher` header painted as the window's title bar with no window control (AF-DW-ROLLHDR), with your verdict (a non-gear item its kind), the RollCells count line, and every roll on hover (design §7, DW-FP20; rolls UX design §3.3, RX-07; not drawn in the gamepad UI) | `both` | `modules/RollPopup.lua`, `modules/RollCells.lua`, `core/CompatLoot.lua` (`HookRollPopup`, `RollPopupOpen`, `RollPopupRight`) |
| Disenchant in the roll count line and the roll tooltip: its icon (the game's DE button art), its count and its group (`RollCells.DISENCHANT`, the addon's own key; RX-06). On Forever a table that named one would count it as Greed, and the word is never shown | `retail` | `modules/RollCells.lua` (`RETAIL`, the client read once at load) |
| The roll popup mark's wording on any verdict: the verdict word | `retail` | `modules/RollPopup.lua` (`RP.Verdict`, the client read once at load) |
| The roll popup mark's wording on a bound-on-pickup drop: an upgrade reads `Need: upgrade` and one you can't use `Greed / Pass: you can't use it` (a BoP drop is soulbound once looted, design §4.6, §7); any other verdict, the verdict word | `forever` | `modules/RollPopup.lua` (`RP.Verdict`) |

The filter bar is shared by the tabs and never reflows between them: a control a tab does not use is
grayed, not removed (Ka0s Loot History's pattern, `modules/WindowFilterBar.lua`). The one exception
is a tab registered with `ownBar` (`Window.RegisterTab`, `Window.TabOwnsBar`): Insights, whose seven
filters none of the shared controls apply to. While it is active the window hides the shared bar,
its Sort included, starts the pane under the tabs, and never syncs the shared bar. This is a
DropWatcher convention, not a rule of the standard (Insights design spec §4.1), so it owes no
deviation row.

The mode strips (test mode's amber, the simulation's cyan) sit directly under the title bar, full
width, above the tabs, the filter bar and the body, on every tab (preview-mode, *Where the strip
sits*; WowAddonStandards v2.110.0): the library docks them (`dock = "title"` on `f.titleBar`,
LibKa0s Widgets minor 27, UC-DW) and the body's top moves down by the strip in force's
`BodyOffset()` (`relayBody` in `modules/Window.lua`, on each strip's show and hide and on every
layout pass, since the compact layout's two-line strip changes height with no show). The Rolls
panel docks its two strips the same way under `p.titleBar`, a bare frame `NS.Skin.Header` lays on
its title band's rect (`bars`), and its body starts `RP.TOP + BodyOffset()` down.

The window has one footer line (RX-09, rolls-UX design §3.7), on the library's lines and marks
(RX-24; standalone-windows' *The footer*, anti-pattern #118). The footer is `f.footerHost`, LibKa0s
Widgets' `Footer` (Widgets minor 27, UC-DW: no fill, a hairline in the skin's `divider` along its
top, `FOOTER.HEIGHT` 24 px tall across the body's foot, read through `NS.FooterMetric`). Its words
are its own left line, set through `foot:SetLeft` in `text.muted`: the active tab's info (the
tradeable count, next expiry and new count on Drops, the kept-history line on History, the period on
Insights) and then the status line (inspect freshness, the last loot, the situation or the
simulation, Pawn; `NS.WindowFooter`), ` · ` between (`WindowFooter.LineText`), one line the library
cuts with an ellipsis where the marks start. One tooltip covers the line (`WindowFooter.LineTip`:
the tab info's lines, then every status segment's words and reasons), on a mouse frame that draws
nothing; the right line is unused. The tab's controls are the footer's `marks` slot, catalog icon
buttons with tooltips, right to left from the corner (`NS.FooterRow`): Drops `Expand all` /
`Collapse all`, `Scan group` and `Post my tradeables` (only while one of your listed drops can be
traded), History the toggle, Insights `Reset filters`, the same in both layouts. The window builds
`FooterRow.SLOTS` (3) marks and each tab binds its controls to them on its paint (its pane's `foot`
model, `WindowFooter.PaintTab`); a mark no control takes is hidden and takes no slot (LibKa0s
Widgets minor 30, LibKa0s#94, and `NS.BareFooter`'s own layout without the library; SD-DW-94), so the
left line runs up to the leftmost shown mark. Nothing of the host's is laid over the footer. The resize grip is built in the footer's bottom-right corner (`MakeResizable`
`gripParent`, the footer built with `grip = true` and told `SetGrip` as the grip shows and hides, so
the marks clear the grip only while it shows), hidden while the window is locked or minimized
(RX-08). The tab's Sort is on the filter bar's right edge (`modules/WindowFilterBar.lua`), in the
compact Filters menu, and never on the footer. Until RX-24 the footer carried each tab's strip, laid
over it, with 150 px labeled buttons (feedback-15 spec §2) and the Sort dropdown: the owner ruled on
2026-11-15 to rework it rather than record a deviation or change the standard. The Offer panel's
footer follows the same rule: the order note on its right line, Announce to group its one mark, and
the announce state's word on its left line once it is not ready.

Every window's title-bar marks are one strip of LibKa0s Widgets' `HeaderButtons` (WidgetsHeader
minor 1, LibKa0s#86, AD-86-DW; standalone-windows, *Title-bar controls*, WowAddonStandards
v2.113.0), built through `NS.WindowTitleBar.Marks` over the seam `NS.HeaderButtons`
(`core/WidgetsSetup.lua`, the owner this addon's folder, which is the launcher's `name`, and the
close through `NS.MakeCloseButton`): right-aligned, left to right extras · settings · close, each
18 px, 6 px in from the corner and 6 px apart, and the window keeps the answer as `headerButtons`
and the settings mark as `settingsButton`. The main window's strip is the lock, the layout toggle,
minimize, settings and close (the restriction badge stays left of the lock). The settings mark opens
Drop Watcher's settings through the opener the launcher registered; the window is in the window tier,
under the settings panel, so it passes no `hideOnSettings`. Its three companions carry no settings
mark (FB-DW-01; standard v2.119.0, standalone-windows' *Settings is on every window but a companion*),
each passing `companion = true` through `NS.WindowTitleBar.Marks` and `NS.HeaderButtons`, which copy
the spec whole, to `W.HeaderButtons` (WidgetsHeader 2, LibKa0s v1.112.0): the Rolls panel (Expand all
/ Collapse all and close) and the Offer panel (close), both docked beside the window, showing only its
drops and closed through it, and the Edit message box (close), the one modal, in the DIALOG strata
over the window, closed by Send, Cancel or Escape. Each extra keeps its behavior and tooltip (`Window.AttachTooltip`'s `title` placement), its
state (the lock dimmed and desaturated while unlocked, the minimize and layout marks following the
state through `SetIconMark`) and the title-bar colors, `icon.tint` at rest and `text.link` under the
pointer, the close `close.rest` and `close.hot`. An extra has two paint paths, on purpose: the
library's own hover and skin-switch paint of its `icon` or `label`, and the host's of `art` and
`glyph` (`TB.MARK_REST` / `TB.MARK_HOT`), which must stay because `SetIconMark` may show a texture or
word the library never made; the two agree because the host's tokens are the library's, which
`test_header_marks` pins. The settings mark's tooltip, `Open settings`, is this addon's `NS.L`
string (`NS.HeaderButtons` passes it as `settingsTip`); its fallback glyph is the library's. The popovers' strips are laid on the title band by
`S.Header` at the strip's own offsets (`right`). Without LibKa0s Widgets the window builds the
host's strip (its own icon marks and the close) on the same pitch, with no settings mark.
The settings mark widened the main window's cluster by a mark and a gap, so a centered compact title
with its `TEST` or `SIM` word moves left as far as it must to end `TITLE_RESERVE` short of the lock
(`NS.CompactChrome`, `centerShift`). Not on the strip: the detail card (an expanded row with no title
bar), the upgrade toast (a notification, whose close is the toast shell's) and the library's own
windows (the debug console, the copy window, the perf panel, the sim panel and the skin picker, which
carry the library's strip from the re-vendor). The addon builds no LibKa0s `DragHandle` (it draws no
HUD strip), so the drag strip's settings mark (DragHandle minor 14) has nothing to turn on.

## Settings Schema

One write seam, `NS.SchemaRuntime.Set` (LibKa0s-Schema), reached by the panel, the CLI, the launcher
and the host verbs alike, and one read, `NS.Setting(path)`. The rows are `settings/Schema.lua`'s
`Settings.Schema` array: the composed Master controls rows (`settings/Panel.lua`), then every
hand-written row of design spec §12.1 (`settings/SchemaRows.lua`), then the composed blocks of the
later pages (`settings/ComposedRows.lua`: Window › Icons' border, options-ui-§16; feedback-21 G11),
which take SchemaRows' checks. Each row's `group` is its tab on
its page, a `disabledIf` predicate dims a row with nothing to do, its `default` references
`defaults/Profile.lua`, and its `validate` refuses a value before the seam stores it. The two
specID-keyed tables are whole-value `map` rows (architecture-§5's value route), and so are the two
item lists, `feed.whitelist` and `feed.blacklist` (issue #13): flat `{ [itemID] = true }` sets
whose one writer, `NS.ItemLists` (`modules/ItemLists.lua`), the panel's Item lists tab and
`/dw whitelist|blacklist` both call, so an ID on one list is refused by the other on both surfaces.
The seam's `resetExempt` keeps them out of the Drops page's Defaults (plan #13, Q9). On WoW Forever, General › Role
(`char.role`) is a per-character closure row over the role store, which no profile reset reaches.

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
which the Drops tab's Rolling now section and the roll popup mark receive (and the window's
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

The window and the toast are plain `Frame`s, never secure, so showing, hiding and moving them are
allowed in combat and nothing defers (the toast waits out combat by choice, `toast.inCombat`). The
upgrade glow (`modules/Glow.lua`) is LibCustomGlow-1.0's plain frames parented to the window's item
buttons (never the toast's), none of them secure, so it starts and stops in combat too. Settings
writes touch no protected frame. Opening the settings panel is refused in combat by the options
library, which also locks a page shown in combat; the addon adds no lock of its own and never closes
Blizzard's settings window (options-ui-§2). The trade action (`InitiateTrade`) and the chat sender
are wrapped in `core/Compat.lua` and guard nothing themselves: the trade helper
(`modules/TradeHelper.lua`) and the messaging edge (`modules/Asks.lua`) call them only from a click,
or for a queued ask from the flush timer, and check combat, range and restriction state first
(design spec §4, §9). The chat sender runs inside `pcall`, so a client refusal is a failed ask,
never a Lua error; a whisper and a PARTY, RAID or INSTANCE_CHAT message need no hardware event, so
the timer may send them, and SAY and YELL, which do, are never used. The trade helper reads
`NS.Restrictions.CanTrade()` before the trade range, because `CheckInteractDistance` is not to be
called in combat. The inspect broker (`modules/Inspect.lua`) watches `NotifyInspect` through
`hooksecurefunc` (in `core/Compat.lua`), never by replacing it; it never inspects in combat or while
Blizzard's inspect window is open, and calls `ClearInspectPlayer` only for an inspect it started and
nobody took over, so another addon's or the player's inspect is never cleared under them. While a
simulation runs (`modules/Sim.lua`), the seam over `core/Compat.lua` (`core/SimSetup.lua`,
LibKa0s-Sim-1.0's `NewSeam`) keeps the chat sender, the inspect calls and the trade action from the
client altogether: a send is printed with `[sim]`, a trade is printed, and nothing is inspected or
traded (simulator spec §5). The stop cancels every queued ask before it lifts its simulated
restrictions (its `OnStopGuarded` step), so nothing it queued can reach the real sender.
`NS.Sim:Fire` calls each handler under `pcall` (through `NS.DeliverEvent`), as the client's event
dispatch and the live shared dispatcher (`DW:OnSharedFeatureEvent`) isolate it, and the library's
stop runs each `OnStop` step under `pcall`, so one that raises never skips the rest nor the later
stand-down steps; the failure is a `SIM` debug line. The live stand-down and stand-up run their
`NS.STAND_DOWN` / `NS.STAND_UP` steps, and the loot parser's, the roster's and the feed's removal sinks
run, through `NS.RunIsolated` (`core/CoreSetup.lua`, DW-2, DW-3): each step or sink under
`NS.Rethrowable`, so one that raises never skips a later one, and the first error is raised once
they all ran (the stand-down's and stand-up's after the rest of their own work), never left in a
debug line that is off by default. While its combat edge is up, the simulator
answers `InCombatLockdown` and the player's combat flag `true` through the seam and never `false`,
so a caller that must not act in combat is never told it may (DW-90). The roll popup mark
(`modules/RollPopup.lua`, since DW-FP20) draws its own cards over Blizzard's roll popups,
`GroupLootFrame1..4`, which are plain frames on both clients (no secure template, no protected
attribute: R2 §10.1). Each card is parented to UIParent and, on every paint, anchored beside its
popup (since RX-07: its TOPLEFT on the popup's TOPRIGHT, 4 px out, or its TOPRIGHT on the popup's
TOPLEFT when the screen has no room on the right), so the card depends on the popup and never the
other way round. The popup's right edge is read through `Compat.RollPopupRight`, a read only. The
one call made on a Blizzard popup is `HookScript("OnShow")` and `HookScript("OnHide")`, installed
once at enable through `core/CompatLoot.lua` (`Compat.HookRollPopup`);
`hooksecurefunc("GroupLootFrame_OnShow")` is not used, because the XML binds that function at load.
The hooks can't be removed, so their bodies gate on the disabled state; OnShow re-checks the popup
is still shown with a plain rollID (`Compat.RollPopupOpen`), because Blizzard can close it inside
its own OnShow. Nothing is written to a popup or its table: no field, no `SetScript`, `SetParent`,
`SetPoint` or strata change, and the buttons (on the frame on Retail, in `LootButtonContainer` on
Forever) are never touched, so the container's managed layout is not tainted. None of it is
protected, so it draws in combat too. Auto-close (`modules/WindowAutoClose.lua`, RX-10) closes the
window with a `Hide` of that owned frame, so it runs in combat as the auto-open's `Show` does. The
one-way `OnMouseDown`, `OnEnter` and `OnLeave` `HookScript`s it lays (each once per frame; under the
Rolls panel only the pointer's, RX-20) are on the window's own frames, none of them protected, and
never on a Blizzard frame; only on a frame that already takes the mouse (`IsMouseEnabled`), so a
frame the window leaves mouse-transparent is never mouse-enabled by a script (RX-12). The
master-loot pending kind (`modules/PendingML.lua`, DW-FP18) only reads the loot window you opened,
through `core/CompatLoot.lua` (`LootSlots`: each slot's link, quality, lock and source GUID, after
LOOT_READY or LOOT_OPENED, and the group's loot threshold, `Compat.LootThreshold`, once per opening,
RX-03); it never touches the loot frame or its buttons, never loots a slot and never calls a
master-loot assignment. The addon's three confirmations, Clear history (`modules/History.lua`'s
`AskClear`, since DW-Q3), a shorter Keep history for (`modules/HistoryRetention.lua`, since DW-A5)
and Reset all settings (`settings/Schema.lua`), set `preferredIndex = 3`, so none shares a
StaticPopup slot with Blizzard's own dialogs (DW-62).

## Known Limitations

What the addon does not do yet, or cannot know without the client. In short: no in-game check has a
recorded client pass yet, so the encounter-time chat and loot readings and the raid trade rule are
unconfirmed; a non-English client shows no upgrade-track change; a delve's tier is not read, and a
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
or sample beyond `/dw sim ml`; the Forever port's features have no recorded client pass yet; the
History card shows only what a kept entry holds; Insights reads only the kept history (the retention
window, pruned a whole group at a time), infers asks and offers from trades settled before they were
stamped (so the old success rate reads high, and an old gain is the verdict as last judged), has no
per-boss breakdown inside a Mythic+ key, and reads a collectible recorded before issue #13 as
equipment; an install missing LibKa0s shows no toast (its shell is LibKa0s-Toast-1.0); and a
simulation does not exercise every live path (a member's spec, cross-source de-duplication, a
situation's tracking switch); auto-close's settings row sits on the line beneath Auto-open the
window rather than indented (RX-10). Item Search's limitations went with it to Ka0s Item Search
(DropWatcher#19). Every limitation, with its smoke-check id, is in
[`known-limitations.md`](known-limitations.md).

## Documentation map

Every `.md` under `docs/` appears in exactly one table below. Out of scope and named once each as
directories, never row by row: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`,
`docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/`, `docs/seed-research/<date>-<flavor>/`
(the seed-validation bundles), `docs/superpowers/` (the research bundle, the design spec and the
checkpointed plan) and `docs/investigations/`.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon is for, what exists at this version, and what it deliberately does not do |
| `module-map.md` | Every non-vendored file, its responsibility, and the TOC load order (the verdict engine's seam `core/VerdictSetup.lua` and its views `core/VerdictViews.lua`, the off-spec look `modules/OffSpecCells.lua`, the upgrade glow `modules/Glow.lua` and every item icon's look `modules/IconStyle.lua`) |
| `schema.md` | The SavedVariables shape, every default, and the migration path |
| `settings-panel.md` | The `Page \| Covers` table and the page → tab → row tree |
| `data-flow.md` | The loot pipeline end to end, then each stage (and, last, Event Subscriptions: every game event with its handlers, and the simulator's host contract): a setting written, the show decision, the repaints, the feed, inspecting, the trade timer, the sends, the history, the Insights tab, the toast and auto-ask, and the off-spec verdict with its tones and ask precedence, Can't use and Trade's Can't use in dim red, and the upgrade glow |
| `common-tasks.md` | Recipes for the changes made most often here |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | 35 commands in `NS.COMMANDS` on both clients |
| `profiles.md` | Present | The Profiles page ships in the options UI |
| `debug.md` | Present | The diagnostics dump ships in every addon (debug-logging-§14) |
| `midnight-quirks.md` | Present | Clients includes Retail (documentation-§3): the vendored Retail catalog block (client-quirks-§1), then the addon's own Retail client-version workarounds; `core/Compat.lua` carries the addon's own client-version workarounds (secret guards on tooltip and gate answers, the deprecated-global fallbacks, enums by name, the trade-time decode) |
| `forever-quirks.md` | Present | Clients includes Forever (`Retail · Forever`, forever-quirks-§1): the vendored Forever catalog block, then the addon's own Forever workarounds (the WoW Forever table: spec, Pawn, ranged slot, `lootListKey`) |
| `compat-layer.md` | Present | The compat family publishes addon-specific shims (three or more), counted across the family per documentation-§3: `cat core/Compat*.lua \| grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` answered 99 on 2026-12-02 (`core/Compat.lua` 42, `core/CompatClient.lua` 10, `core/CompatLoot.lua` 17, `core/CompatWorld.lua` 18, `core/CompatItem.lua` 4, `core/CompatJournal.lua` 5, `core/CompatCollect.lua` 3; down from 132 when LibKa0s#111 moved the duplicate reads out, and from 100 when `PixelFactor` retired into LibKa0s-Core-1.0's `PixelSize`, RV124A-DW) |
| `message-bus.md` | Present | 11 messages are defined, more than ten (`PENDING_CHANGED`, DW-FP14, was the eleventh) |
| `known-limitations.md` | Present | Known Limitations passed roughly 60 lines in this hub and spilled there |
| `taint.md` | Not applicable | Taint Notes is under roughly 60 lines |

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
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:validate-seeds` runs: the enum-literal and skill-line flavors (`retail` on `wow`, `forever` on `wowf`; the class lists' are LibKa0s's `retail-classes` and `forever-classes`), `tools/seeds/seeds.py`'s steps, the precedent a ruling follows and the gate |
| `forever-probes.md` | The WoW Forever port's in-game probe sheet: each open read of the port's design and research, a line to type and what to read (linked from `smoke-tests.md` and `known-limitations.md`) |
| `skins.md` | Skins and Tooltip placement, spilled from this hub (documentation-§3): every surface the skin paints, the Skin tab's rows, the HUD border, the companions, fonts, the intentional exceptions, and where every tooltip opens |

## Documented deviations

The single home for a ratified deviation from the Ka0s WoW Addon Standard (documentation-§3). A
deviation not in this table is not ratified.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| library-stack-§7, anti-pattern #47 | The chat sender (`Compat.ChatSender`) and the tooltip line reader with its duration decoder (`Compat.ReadTooltipLine`, `DecodeDuration`, its parsing in `core/TextParse.lua`) are written in this addon, not taken from LibKa0s | No LibKa0s major carries them, and MultiMeters' `ChatSender` is the only other copy; the promotion bars (two consumers with the same semantics) are not met. The LibKa0s promotion issue, [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) (design spec §14), was rejected | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): no new major (v1.72.0 moves Perf.lua to minor 15 and the kit to revision 39 only). Re-checked 2026-10-22 against LibKa0s v1.75.0: LibKa0s#49 was ruled will-not-do, the chat sender for having no content (its fallback rung is unreachable on every admitted client) and the reader and decoder for having one consumer; the recorded rejection is the library repo's `docs/api/Compat/version-1-docs.md`, *Censused for #49 and rejected* and the standard's `open-evolutions`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | The chat sender: Blizzard moves or reshapes the send API again so the resolver's second rung becomes reachable, or a third roster addon sends chat through the API with the same resolution. The reader and decoder: a second roster addon reads tooltip lines with first-answer semantics keyed by `Enum.TooltipDataLineType`, or decodes a whole localized duration sentence from the client's GlobalStrings |
| (no rule yet) chat sent by an addon | The addon whispers and posts to group chat on the player's behalf: an ask or offer whispered to one member, an ask whispered to the master looter for an item awaiting them (`askML`, DW-FP19, both clients, the same guards), an announce to INSTANCE_CHAT, RAID or PARTY, each from a click or, when queued under a restriction, from the 1.5-second flush timer (`modules/Asks.lua`) | The standard has no rule for addon-sent chat. The addon holds itself to design spec §9: one send per click, the one-ask guard, the 255-byte limit, the restriction queue, `pcall` around the sender, never SAY or YELL, a confirmation line per send, and test mode printing instead. A WowAddonStandards proposal issue is filed as [WowAddonStandards#11](https://github.com/tusharsaxena/WowAddonStandards/issues/11) (design spec §14) | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): WowAddonStandards#11 is still open and the standard (v2.81.0 branch) has no addon-sent-chat rule, so the trigger has not fired. Re-checked 2026-10-22 against the standard v2.86.0: the rule is still absent (the chat-sender row of LibKa0s v1.75.0's `docs/api/Compat/version-1-docs.md`, *Censused for #49 and rejected*, says addon chat-send policy belongs in the standard, which has not adopted one) | The standard adopts a rule for addon-sent chat |
| library-stack-§7, anti-pattern #47 | The loot parser (`modules/LootParser.lua`: the `LOOT_ITEM*` GlobalStrings compiled into patterns for every looter, rebuilt when the globals change, the upgrade and crafting echoes rejected) is written in this addon, not taken from LibKa0s | No LibKa0s major parses loot lines. LootHistory carries the only other parser (`core/Util.lua`), and it reads the player's own loot only, so the semantics differ. The LibKa0s promotion issues, [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) (design spec §14) and [LibKa0s#51](https://github.com/tusharsaxena/LibKa0s/issues/51) (its second candidate), were rejected for it | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): no new major. Re-checked 2026-10-22 against LibKa0s v1.75.0: the parser was ruled will-not-do under #49 and #51 for a correctness disagreement, not only scope (LootHistory treats crafting and refund lines as receipts, this addon rejects crafting lines and has no refund shape); the recorded rejection is the library repo's `docs/api/Item/version-3-docs.md`, *What this major is not* and the standard's `open-evolutions`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | A second addon needs every looter's loot **and** the consumers agree in writing on which line kinds are receipts (crafted, refund, bonus roll, pushed), or a third loot addon appears whose receipt set matches one of the two exactly. LootHistory needing third-person loot alone does not fire it, because it leaves the crafted-line disagreement in place |
| library-stack-§7, anti-pattern #47 | The restriction tracker (`modules/Restrictions.lua`: the restriction event's hints, the chat lockdown and the combat edges folded into `CanSendChat`, `CanInspect`, `CanTrade` and `ActiveReason`) is written in this addon, not taken from LibKa0s | No LibKa0s major tracks the 12.0 restrictions. AuraMaster, ConsumableMaster and MultiMeters react to `ADDON_RESTRICTION_STATE_CHANGED`, but to re-run their own work, not to answer what is allowed, so the semantics differ. QuickComms carries a copy of this tracker whose announce edge differs (it also has no `CanInspect` / `CanTrade`). The LibKa0s promotion issue, [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) (design spec §14), was rejected | 2026-10-10 (design spec §2, §14). Re-checked 2026-10-14 against LibKa0s v1.72.0 (DW-P22): no new major. Re-checked 2026-10-22 against LibKa0s v1.75.0: LibKa0s#49 was ruled will-not-do for the tracker (a same-author copy under ten days old whose edges already diverged) and deferred the four restriction readers as guards; the recorded rejection is the library repo's `docs/api/Compat/version-1-docs.md`, *Censused for #49 and rejected* and the standard's `open-evolutions`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | At least two of: a third roster addon, not a copy, needs a restriction answer set; this tracker and QuickComms' copy converge on one announce edge and one answer set; 12.2 ships with no change to `Enum.AddOnRestrictionType`, the event payload or the chat-blocking classification |
| localization-§4 (anti-pattern #37) | A tier token's slot is read from its own text against English words held in the enUS locale table (`locales/enUS.lua`, the TT-1 block): its Use text (the `appropriate for your class` phrase and `set <slot> item`) and, for an older class-group token, the slot nouns in its item name (`Gauntlets of the Foreseen Conqueror`); an omni Curio is told by its name ending in `Curio`. The parsing is LibKa0s-Verdict-1.0's TierTokens (since the Item Search split), handed the locale table's words (`NS.L`, `core/VerdictViews.lua`) | No ID-based answer exists without a hand-kept itemID table each season, which the owner's TT-1 request rules out; no GlobalString carries these phrases. A miss degrades, unevenly. On a non-English client the Use-text and name rungs match nothing: a token with a Classes line is read by its localized tooltip slot line where it has one (the verdict engine's own `TierTokenSlot` read, LibKa0s-Verdict-1.0's `lib.Reads` through `v.R`, matches the client's `INVTYPE_*` GlobalStrings), else judged as `any` slot (the best of the five tier slots); a Curio, or a token with neither a Classes line nor the English Use phrase (the Midnight tokens), is not seen as a token at all and is judged as the plain item it is (`unknown`, not gear). The `any` fold can also pick a slot the token does not make (it tries all five tier slots), on English clients too, for a token whose text names no slot. Curio detection by name works on English clients only | 2026-11-05 (owner, TT-1) | A non-enUS locale ships, or Blizzard exposes a token's slot through an API or an ID field |
| localization-§4 (anti-pattern #37) | `C.TRACK_TIER` (LibKa0s-Verdict-1.0's `VerdictConstants.lua`, which the engine's facts read since the Item Search split) maps an upgrade track's English name (`Explorer`, `Adventurer`, `Veteran`, `Champion`, `Hero`, `Myth`) to its tier, the fallback the engine's `Facts.TrackTier` takes when the track carries no `trackStringID` that `C.TRACK_TIER_BY_STRING_ID` knows | That id table is still empty (smoke check `FEED-5` records the client's ids), so the English name is the only ID-less key to a track's order. A miss degrades safely: a localized track name matches nothing, the tier stays nil and the kernel leaves the track delta unset, never a wrong one | 2026-11-05 (owner, by the TT-1 ruling) | A non-enUS locale ships, or `C.TRACK_TIER_BY_STRING_ID` is filled from the client's ids |
| standalone-windows, *Tooltip placement* rule 1 | A main-window row's body tooltip opens flush beside the window itself (right when it fits, else left, 2 px off, level with the row) and goes outside the whole window group only when that flush spot would overlap a shown docked panel (the Rolls or Offer panel); rule 3 (never over a frame of the group) still holds. A docked panel's own rows keep rule 1 | The owner's ruling on the adoption smoke (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/inputs/OWNER_FEEDBACK.md`, img-15 and img-16): a tooltip beyond the Rolls panel when the panel is nowhere near it is too far from the row (AF-DW-TIP) | 2026-11-19 | the standard adopting a flush-first body rule, or LibKa0s-Tooltip-1.0 gaining one |
| standalone-windows, *Which marks a window owes* (anti-pattern #120) | The roll popup mark's side card carries a `Drop Watcher` header and no close (nor settings or lock) | The owner's ruling (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/inputs/OWNER_FEEDBACK.md`, img-17): "no window controls needed". The card is an overlay that lives and dies with Blizzard's roll popup (and test mode's stand-in), not a window the player opens or closes; Settings › Drops › Rolls › Mark the roll popup turns it off (AF-DW-ROLLHDR) | 2026-11-19 | the card becoming movable or outliving its popup |
| options-ui-§17 | the class-color companion sits below its swatch in the tab's mirrored two-column layout | owner's choice: main spec left, off-spec right on every row | 2026-10-18. Re-checked 2026-11-28 against v2.119.0 and v2.122.0 (audit DRW-11): neither edit moves the companion's placement. v2.119.0 added the class, skin, swatch precedence and *A preview shows a class*, and v2.122.0 the `disabledIf` MAY; the placement sentence (*placed immediately to its right in the two-column layout*) is unchanged since v2.38.0 | options-ui-§17's placement sentence changes, or LibKa0s gains a mirrored color-pair layout |
| documentation-§1 item 1 | The README H1 is `# Drop Watcher`, without the `Ka0s` brand; the TOC Title, the launcher label and the in-game settings paths keep `Ka0s Drop Watcher` | The owner's ruling R6-NAME (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/inputs/OWNER_ANSWERS.md`), applied in commit `2df58ad`: the README title drops "Ka0s" (audit DRW-13) | 2026-11-04 | The standard rules on whether a README H1 may drop the brand ([WowAddonStandards#18](https://github.com/tusharsaxena/WowAddonStandards/issues/18), U-1) |

### Files over the 1500-line cap

The layout-§1 census of authored `.lua` files over the 1500-line cap. Vendored code (`libs/`,
`tests/_kit/`) is out of scope. The one generated file, `core/RecipeReagentsForever.lua`, went with
Item Search (DropWatcher#19).

Nothing is over the cap today. `locales/enUS.lua` came back under it when the settings panel's
strings moved to the topic file `locales/enUS_Settings.lua` (feedback-21), and it left the
1000-line band when the tooltips' rows moved to `locales/enUS_Tooltips.lua` (2026-10-31), both split
on localization-§6's shape, which owes no row here.
