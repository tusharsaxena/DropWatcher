# Test and sim mode re-look 2026-12-09: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot, unreleased command read from the
plugin's working tree), run on branch `feat/2026-12-09-addon-polish`. It was read-only on addon
code. This is the first `docs/test-sim/` bundle in this repo, so there is no earlier deep re-look to
carry forward from.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**, fetched from
  `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master` on 2026-12-09: `STANDARDS.md`,
  then, through its Sections list, `preview-mode`, `options-ui`, `launcher`, `slash-commands`,
  `skinning`, `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`,
  `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`,
  `testing`, `automated-tests`, `documentation` and `anti-patterns`.
- **Library:** LibKa0s **v1.129.0** as vendored (`CLAUDE.md` provenance line). `libs/LibKa0s/Sim.lua`
  is LibStub minor 7 (timeline 3, render 5, panel 12), so the Sim document read is
  `docs/api/Sim/version-7.3.12.5-docs.md` at tag `v1.129.0` of the sibling `../LibKa0s` checkout:
  *Sample characters*, *The session* (descriptor table), *What the library enforces, and what it only
  documents* and *The host contract (H1–H10)*.
- **Clients:** `retail+forever` (`scripts/roster_clients.py DropWatcher`), so every source carries a
  Retail and a WoW Forever column.
- **Earlier answers read:** the newest release answer, `docs/automated-tests/20261025-153954/ANALYSIS.md`
  → `## Preview and simulation data` (**Current**, asked 2026-10-25 for 1.1.0, the last tagged
  release, `1.1.0-release`); `docs/ARCHITECTURE.md` → `## Documented deviations` (seven rows, none on
  a preview or sim surface); the audit of 2026-12-08 (`docs/audits/2026-12-08/`), which records no
  preview-mode finding.
- **Focus area:** none (the whole addon).

## 1.1 What the addon draws

The row axis of `02_COVERAGE.md`. Sources: `docs/scope.md` (What exists at v1.1.0, Item categories),
`docs/module-map.md`, the README, and the render code under `core/` and `modules/`.

### Surfaces

| Surface | Where | Notes |
|---|---|---|
| Main window, Drops tab (full layout) | `modules/Window.lua`, `modules/WindowRows.lua`, `modules/WindowCells.lua`, `modules/WindowGroup.lua` | boss and key headers, rows with Me / Them / Trade / Ask, the inline detail card (`modules/DetailCard.lua`), the Rolling now section (`modules/WindowPending.lua`), the footer (`modules/WindowFooter.lua`), the filter bar (`modules/WindowFilterBar.lua`) |
| Main window, History tab | `modules/WindowHistory.lua`, `modules/HistoryCard.lua` | outcomes, the Character dropdown, the row menu |
| Main window, Insights tab | `modules/WindowInsights.lua`, `modules/InsightsSections.lua`, `modules/InsightsRows.lua` | eight cards and fourteen sections over the kept history |
| Compact layout | `modules/CompactCards.lua`, `modules/CompactGroup.lua`, `modules/CompactHistory.lua`, `modules/CompactChrome.lua` | four-line cards on both tabs, the Filters menu, the two-line strip |
| Window chrome | `modules/WindowTitleBar.lua`, `modules/Window.lua:352-387` | the TEST and SIM strips under the title bar, the minimized mode word, the restriction badge, the `n new` chip |
| Upgrade toast | `modules/Toast.lua` | a HUD display, stacked up to five; the TEST strip on a sample's toast (`modules/Toast.lua:390`, `:497`) |
| Offer panel | `modules/OfferPanel.lua` | candidates per status; TEST and SIM strips (`modules/OfferPanel.lua:267`) |
| Rolls panel | `modules/RollsPanel.lua`, `modules/RollsPanelRows.lua` | dungeon and raid modes; TEST and SIM strips (`modules/RollsPanel.lua:502`) |
| Roll popup mark | `modules/RollPopup.lua` | the side card on Blizzard's popup, the owned stand-in for test and sim rolls with both strips (`modules/RollPopup.lua:429-431`) |
| Tooltips | `modules/RowTooltip.lua`, `modules/TipGrid.lua`, `modules/TipMarks.lua` | bulleted rows; the item tooltip beside the window |
| Launcher | `core/LauncherSetup.lua:101`, `:111` | tooltip and right-click menu (Test mode, Sim mode) |
| Settings | `settings/Schema.lua:45`, `settings/Panel.lua:53-57`, `settings/PageEditors.lua:347` | Master controls' Test mode and Sim mode rows; the Messages page's template preview |
| Simulation step panel | the library's (`libs/LibKa0s/SimPanel.lua`), presented by `modules/SimPanel.lua` | |
| Chat lines | `core/SimSetup.lua:53-69`, `modules/Asks.lua:177` | `[sim]` lines in place of sends; test mode prints instead of sending |

### Options that change rendering

The settings rework of 2026-12-09 (`docs/settings-rework/2026-12-09/01_INVENTORY.md`) inventories
every schema row with its readers: 191 rows on Retail and 144 on WoW Forever. The ones whose values
draw differently on a surface that test mode or a simulation fills are the layout (`window.mode`:
full or compact), minimize, lock, the skin and its font, texture and outline rows, the icon zoom and
border block, both upgrade glows (style, color, knobs), the toast's scale, stack size and grow
direction, the Drops tab's View and Sort, the Character filter, Drops › Rolls (`rolls.show`,
`rolls.keep`, `rolls.popupMark`) and Drops › Items › Kinds. Test mode forces View to All while it is
on (`modules/TestMode.lua:182-193`), so every state is on screen whatever View the player keeps. The
others are live: a player changes them with test mode on and sees the samples redraw. They are
counted once in the matrix, under the surface each affects, not row by row.

### States walked per surface

Each kept state is a matrix row. The categories, with the ones that do not apply:

- **Amount:** empty (Drops, History, Insights), loading, typical, overflow (the Drops table scrolls).
  The feed's cap (`modules/LootFeed.lua:92`, 200 drops) evicts silently and draws nothing of its own,
  so it is not a row.
- **Values:** zero and negative changes (the verdict changes run from −26 to +23), a long name
  (Forever's `First Surname`), an unknown or uncached item. Names are the library's and ASCII by the
  convention's rule 1, so a non-ASCII name cannot arise from sample data; the addon ships enUS only.
- **Variety:** every verdict, trade estimate, inspect, ask and candidate state; every item kind; every
  class the client has (thirteen on Retail, nine on Forever); party, 20-player and 25-player groups;
  your own drops against others'; cross-realm (Retail only).
- **Time:** a countdown exact, ending soon, estimated, expired; a roll's looping countdown; History
  across four weeks.
- **Mode:** locked, unlocked, minimized, stood down, test mode on, a simulation running, every skin.
- **Client:** off-spec, transmog, the trade countdown, Mythic+, delves and Raid Finder are Retail's
  alone (`docs/scope.md`, WoW Forever); the identity shape and the contents differ.
- **Combat and restriction:** in combat, out of it, the chat lockdown, the Encounter restriction,
  and the Retail secret values (1.5).

### Event-driven features

In the player's words, each with the event the addon reacts to:

1. A looted item joins the Drops tab (`CHAT_MSG_LOOT`, `ENCOUNTER_LOOT_RECEIVED`, `LOOT_HISTORY_UPDATE_DROP`).
2. A boss kill starts a group header; a key run's start and completion head a key group and may auto-open the window compact (`ENCOUNTER_START`, `ENCOUNTER_END`, `CHALLENGE_MODE_START`, `CHALLENGE_MODE_COMPLETED`).
3. An inspect reply fills a looter's Them verdict (`INSPECT_READY`).
4. The chat lockdown and the Encounter restriction queue an ask and flush it when they lift (`ADDON_RESTRICTION_STATE_CHANGED`).
5. A combat edge holds the toast and ends test mode (`PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED`).
6. An upgrade toasts; auto-ask prompts after its delay.
7. Your own drop gains a trade countdown; at ten minutes it warns once in chat (`BAG_UPDATE_DELAYED`).
8. A completed trade settles History as received or traded away (`TRADE_SHOW`, `TRADE_ACCEPT_UPDATE`, `TRADE_CLOSED`, `UI_INFO_MESSAGE`).
9. A group-loot roll opens in Rolling now and the Rolls panel, and marks Blizzard's popup (`START_LOOT_ROLL`, `CANCEL_LOOT_ROLL`, `LOOT_HISTORY_UPDATE_*`).
10. A master-looted Epic waits as awaiting the master looter (`LOOT_READY`, `LOOT_OPENED`, `PARTY_LOOT_METHOD_CHANGED`).
11. A looter who leaves the group keeps the read their drop was judged with (`GROUP_ROSTER_UPDATE`).
12. Your gear or spec changing re-judges the feed (`UNIT_INVENTORY_CHANGED`, `BAG_UPDATE_DELAYED`).
13. The situation follows the zone and decides what shows (`PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA`).
14. After a `/reload` this session's drops come back (`modules/FeedRestore.lua`); at login History prunes past its retention.

## 1.2 The inventory of test and sim data

Discovered by the command's two greps over tracked files outside `libs/`, `tests/_kit/` and `docs/`,
then by reading every hit.

### A. Test mode

- **Switch and handler.** One handler, `NS.SetTestMode` / `NS.ToggleTestMode`
  (`core/DropWatcher.lua:199-222`), driven by the `test` verb (`settings/Slash.lua:71`), the
  Master-controls *Test mode* row (`settings/Schema.lua:45-48`, `settings/Panel.lua:53`), the
  launcher's *Test mode* entry (`core/LauncherSetup.lua:101`) and the skin picker's preview
  (`core/SkinSetup.lua:530-533`).
- **What refuses or ends it.** Refused while stood down, in combat and while a simulation runs
  (`core/DropWatcher.lua:185-207`); ended by combat start (`core/DropWatcher.lua:672-675`), by the
  stand-down (`core/DropWatcher.lua:148-149`, `modules/TestMode.lua:269-271`), by the strip's end
  mark (`core/WidgetsSetup.lua:115`), by the picker's exit and by its own switch. *Reset all
  settings* writes the row's default and so ends it, after which the reset raises the first-run skin
  picker, whose preview turns it on again (`tests/test_sim_checkbox.lua:82-85` records that order).
  Re-locking does not clear it.
- **Data sets**, all built by `modules/TestData.lua` (pure) over real items from the simulator's pool
  (`modules/TestMode.lua:52-54`, `NS.SimPool.BuildInto`), filled once the pool is ready
  (`modules/TestMode.lua:223-254`):
  - **Session** (`TD.Placeholders`, `modules/TestData.lua:906-922`): Retail two key runs and six
    Heroic raid bosses (`modules/TestData.lua:771-881`), Forever two dungeon bosses and six 20-player
    raid bosses with the same rows (`modules/TestData.lua:884-896`): 35 drops covering boards 03 and
    04, off-spec (boss 4), the trade showcase (boss 5) and the item kinds (boss 6).
  - **Pending** (`TD.PendingSamples`, `modules/TestData.lua:944-961`): one open group-loot roll with
    you and eight members, three Need, two Greed, two choosing, one Pass, on a looping 60-second
    countdown.
  - **History** (`TD.History`, `modules/TestData.lua:1192-1222`): 26 groups over four weeks per
    client (`modules/TestData.lua:1044-1101`), every outcome, the alt's group, the collectibles, a
    kept roll table, the Insights stamps, a legacy entry and a twice-generous member.
- **Determinism.** No `math.random`: the rows are fixed tables, the people the library's seeded crowd
  (`TD.CROWD_SEED = 1`, `modules/TestData.lua:340`), and the items the pool's in its journal order.
- **Where it lives.** Session-only: the test feed (`NS.LootFeed`'s `test` feed), test mode's own
  pending store (`NS.Pending.AddTest`) and `State.testHistory` (`modules/TestMode.lua:173-178`),
  never SavedVariables. The read paths switch on `State.testMode`: `modules/Window.lua:113`,
  `modules/History.lua:632`, `modules/RollsPanel.lua:243`.
- **State words.** None. `/dw test` takes no argument; the one default view shows every state.

### B. The unlock preview

None. The window and the toast are positioned with explicit test mode on (the toast is draggable
only then, `modules/Toast.lua:567`); unlocking the window draws no placeholder. The preview-mode
exception does not apply, and the explicit test mode carries the marker rule.

### C. The simulator

- **Setup file.** `core/SimSetup.lua`, loaded straight after the seven `core/Compat*.lua` files,
  before any reader (its TOC LOAD-BEARING comment); `Sim:NewSeam` over `NS.Compat` with the PURE
  members unwrapped (`core/SimSetup.lua:45-48`) and four guarded members: `ChatSender`,
  `NotifyInspect`, `ClearInspectPlayer`, `InitiateTrade` (`core/SimSetup.lua:75-79`). The verdict
  engine's read table is covered by the same seam (`Sim:Cover`, `core/VerdictSetup.lua`).
- **Descriptor** (`modules/Sim.lua:289-312`): `refusal` = `Host.Refusal` (stood down, test mode,
  combat, instance, group, `modules/Sim.lua:144-153`), no `gate`, `prepare` = `Host.Begin` then
  `NS.SimScenario.Prepare`, `play` = `NS.SimScenario.Play`, `stepDelay` = the `sim.stepDelay`
  setting (which predates the major and survives as a reader, as the Sim document records), host
  `verbs` / `why` / `usage` / `statusLine` from `settings/SimVerbs.lua`, `panel` =
  `NS.SimPanel.FIELDS` (`title`, `stepLabel`, `stepTip`, `startTip`, `stopTip`, `anchorTo`, `check`,
  `onShown`; **no `close`**, `modules/SimPanel.lua:125-136`, `modules/Sim.lua:285`), `stopText` for
  `group`, `instance`, `standDown`.
- **World.** `prepare` builds the pool (`modules/SimPool.lua`), draws the group from the library's
  seeded crowd (`modules/SimRoster.lua:46-55`), forms it (`NS.SimEvents.Join`) and opens the window
  (`modules/SimScenario.lua:212-242`).
- **Seed.** The start's own, else the client clock in milliseconds (`modules/SimScenario.lua:256`):
  each start draws a different group; `/dw sim start` takes no seed word.
- **Scenarios** (`modules/SimScenario.lua:72-97`), each a timeline of event-driver steps
  (`SC.Timeline`, `:130-139`): a boss is pull → lockdownOn → kill → loot (n) → (roll) → lockdownOff;
  a key is runStart, (pull, kill) × bosses, lockdownOn, runEnd, loot, lockdownOff.

| Scenario | Label | Clients | Group | Bosses | Burst | Roll step | Steps |
|---|---|---|---|---|---|---|---|
| `key` | Mythic+ key | Retail | party of 4 | 3 | 2 | no | 11 |
| `dungeon` | Dungeon | Retail; Forever | party of 4 | 3 | 3 | Forever only | 15 Retail, 18 Forever |
| `raid` | Raid | Retail; Forever | 9, 12, 15 or 19 | 2 | 5 | Forever only | 10 Retail, 12 Forever |
| `lfr` | Raid Finder | Retail | 9, 12, 15 or 19 | 2 | 4 | no | 10 |
| `delve` | Delve | Retail | party of 4 | 1 | 3 | no | 5 |
| `world` | Open world | Retail; Forever | party of 4 | 1 | 3 | Forever only | 5 Retail, 6 Forever |

  A Retail-only scenario is absent from Forever's list (`SC.NAMES` per client, `:94-102`), so none
  errors on the other client (`tests/test_sim_scenario.lua:147`).
- **Host verbs** (`settings/SimVerbs.lua:138-146`), each needing a running session: `pull`, `kill`,
  `loot [n] [player|me]`, `drop <equipment|token|mount|pet|toy|recipe|cosmetic> [player|me]`,
  `lockdown on|off`, `trade <dropID>`, `roll`, `raid`, `ml`.
- **Events the simulator fires** (`modules/SimEvents.lua`, `modules/SimWorld.lua`, `modules/Sim.lua`):
  `CHAT_MSG_LOOT`, `ENCOUNTER_START`, `ENCOUNTER_END`, `CHALLENGE_MODE_START`,
  `CHALLENGE_MODE_COMPLETED`, `INSPECT_READY`, `ADDON_RESTRICTION_STATE_CHANGED`,
  `PLAYER_REGEN_DISABLED`/`ENABLED`, `START_LOOT_ROLL`, `CANCEL_LOOT_ROLL`,
  `LOOT_HISTORY_UPDATE_DROP`/`ENCOUNTER`, `LOOT_READY`, `LOOT_OPENED`, `PARTY_LOOT_METHOD_CHANGED`,
  `TRADE_SHOW`, `TRADE_ACCEPT_UPDATE`, `TRADE_CLOSED`, `UI_INFO_MESSAGE`, `BAG_UPDATE_DELAYED`,
  `GROUP_ROSTER_UPDATE`, `PLAYER_ENTERING_WORLD`. Handled but never fired: `ENCOUNTER_LOOT_RECEIVED`,
  `LOOT_CLOSED`, `LOOT_HISTORY_CLEAR_HISTORY`, `UNIT_INVENTORY_CHANGED`.
- **Stop.** The library's two-phase stop: queued asks canceled while guarded
  (`modules/Sim.lua:325`), then restrictions lifted, sim drops removed, members forgotten, roster,
  log, trade timer and situation re-read (`modules/Sim.lua:358-373`); automatic stop on a real group
  or instance (`:378-397`); `Stop("standDown")` the first stand-down step (`:400-402`).

### D. One-shot previews and showcases

- **The Messages page's template preview** (`settings/PageEditors.lua:347`, `TM.PreviewSpecs`,
  `modules/TestMode.lua:154-164`): the session's samples over test mode's pool when one is built,
  else over your equipped gear.
- **The skin picker's preview** is test mode itself (A), not a separate data set.
- No `debug hold` verb, no showcase screen.

### E. Sample people

- **Test mode:** the five protagonists are `Sim.Sample(client)` (`modules/TestData.lua:349-352`,
  keys `m22`, `m05`, `m09`, `m01`, `m19`), the nineteen others and the alt the first person of each
  slot's class in `Sim.SampleCrowd(client, CROWD_MAX, 1)` (`:355-358`, `:368-377`, `:967-968`). Each
  slot's class and spec are the addon's (`OTHERS`, `:380-400`); the names are the library's. Without
  the library, members are numbered placeholders `MemberNN` (`:366`).
- **Simulator:** the library's crowd, seeded per session (`modules/SimRoster.lua:46-55`, `:142-145`).
- **Literals:** no `Sample…`/`Mock…` person word in shipped code (`tests/test_sample_names.lua`, which
  scans every tracked `.lua`, `.xml` and `.toc` outside `tests/`, `libs/`, `docs/`). No real realm;
  on Retail the samples carry one word (your realm), on Forever `First Surname`.

### F. Suites

| Suite | Cases | What it pins | Would it go red if the data stopped reaching the renderer? |
|---|---|---|---|
| `tests/test_test_mode.lua` | 28 | test mode live: feed, loading, combat and stand-down, View All, History swap, every cell of every sample row, ask and trade states, glow, item kinds, sends printed | yes: the window cases read the rendered rows (`window: every cell of every sample row says something`) |
| `tests/test_test_mode_data.lua` | 27 | the pure data: every verdict, estimate, state, kind, off-spec, History outcome, stamps, people, GUIDs | data only; the live suite above carries the render |
| `tests/test_sample_names.lua` | 4 | rule 6 by static scan, with a planted-name falsifier | yes, by construction |
| `tests/test_sim_core.lua` | 22 | seam, guards, refusals (all five), fire, history log isolation, stop, auto-stop, stand-down | yes |
| `tests/test_sim_e2e.lua` | 10 | the H1 scan, `Unwrapped()` empty, the verdict reads covered, combat flags, raid units | yes |
| `tests/test_sim_scenario.lua` | 32 | verbs, timelines, Forever's list, start, step, run, pause, delay, stop, the sim strip, diagnostics, debug, the key and raid runs end to end | yes: the e2e cases read the feed, toasts and prints |
| `tests/test_sim_events.lua` | 37 | the event drivers and the world providers | yes |
| `tests/test_sim_pool.lua` | 27 | the item pool and its fallback | data |
| `tests/test_sim_report.lua` | 12 | the loot step's report | yes |
| `tests/test_sim_panel.lua` | 15 | the step panel's content, placement, stand-down hide | yes |
| `tests/test_sim_checkbox.lua` | 12 | the Sim mode row, launcher pair, R7 shown-or-running, `onShown` | yes |
| `tests/test_skin_picker.lua` | 26 | the picker's preview is test mode, every close restores it | yes |

Also exercising either mode: `test_toast` (the TEST strip), `test_rolls_panel`, `test_roll_popup`,
`test_offer_panel` (both strips), `test_compact_chrome`, `test_window`, `test_window_shell`.

Not pinned anywhere: a before/after comparison of the whole saved tables across a session (the Sim
host contract's H4; `test_sim_core: sim history` checks `global.history` alone); *Reset all settings*
ending a test mode the player turned on; a simulated drop's toast and its marker.

### G. Smoke rows

From `docs/smoke-tests.md`, the rows whose steps run test mode or the simulator: 190 of them, most
signed off between 2026-10-16 and 2026-11-25. The ones still without a Result that bear on this
re-look:

| ID | Client | What it checks |
|---|---|---|
| STATE-7 | both | test mode's sample roll and Rolling now |
| ROLLS-18 | both | test mode's sample in the Rolls panel |
| ROLLS-19 | both | test mode's roll popup |
| SIM-22 | both | `/dw sim roll` |
| SIM-23 | both | `/dw sim ml` and the master-loot ask |
| SIM-24 | both | `/dw sim raid` |
| SIM-25 | both | every start shows the step panel |
| SIM-27 | both | the Sim mode box hears the panel through the library |
| PANEL-11 | Retail | the sim checkbox re-cut |
| ASK-15 | both | auto-ask prompts |
| FOREVER-14 | WoW Forever | the simulator |
| FOREVER-15 | WoW Forever | test mode (the Forever places by name) |

No smoke row checks a simulated drop's toast for a marker, or a session left running with the window
and the step panel both closed.

### H. Docs

`README.md:75` (`/dw test`), `README.md:112-113` (troubleshooting), `docs/slash-dispatch.md:21`,
`:33`, `:69-82` (the `test` and `sim` rows, the verbs, the refusals), `docs/debug.md:49`, `:62`,
`:108` (the state, window and sim diagnostics lines, the SIM tag), `docs/testing.md:382-400`,
`:758-866` (the suites), `docs/known-limitations.md:229-241` (the simulator's sources, its item kinds
and `COLLECTIBLE_SAMPLES`), `docs/scope.md:118-120` (the kinds the simulator and test mode make).
`docs/ARCHITECTURE.md` → `## Documentation map` does not register a `docs/test-sim/` store yet.

## 1.4 The client split

- **What exists on each client.** Retail-only: off-spec (`modules/TestData.lua:553-554` gates the
  samples on `NS.OffSpec.Initialized()`), the look (`:693-694`, `C.FEATURE.transmog`), the trade
  countdown, the `key`, `lfr` and `delve` scenarios, Mythic+ auto-open compact, cross-realm looters.
  Forever-only: the `roll` step in every scenario (group loot is the party's and the raid's way
  there). Both: everything else. Each one-client sample is gated by the addon's own client check
  (`CLIENT`, picked once, `modules/TestData.lua:102`, `modules/SimScenario.lua:98`).
- **What differs.** The identity shape (one word on Retail, `First Surname` on Forever,
  `modules/TestData.lua:361-364`); the contents (`CONTENT_LISTS`, `:478-498`): Retail's key, Heroic
  dungeon, Heroic, Mythic and Raid Finder raids and world boss from the journal, Forever's Shadowfang
  Keep, Zul'Gurub (20 Player), Molten Core (40 Player) and Azuregos / Lord Kazzak by name; Forever's
  classes (no Death Knight, Monk, Demon Hunter or Evoker, pinned by
  `test_test_mode_data: Forever samples use only the nine classes`).
- **Currency of game content.** Retail names no item, spell, encounter or instance id: the items,
  the places and the bosses come from the live Encounter Journal at the current tier, and the key
  level is a constant 10 (`TD.KEY_LEVEL`). Retail spec ids in `OTHERS` and `OFF_MAIN` (66, off-spec
  65) are each class's own. `NS.SimPool.COLLECTIBLE_SAMPLES` ships empty (`modules/SimPool.lua:144`),
  so no hard-coded item id exists to go stale. Forever's places and bosses are names through the
  locale table, not ids; they cannot be checked offline against the client and are read in game by
  FOREVER-15 (Result blank). Forever's pool is your own gear, so every Forever item kind sample is a
  stand-in (carry-over C-1 in `03_FIX_LIST.md`).

## 1.5 Secret values and combat

Test mode ends at combat start and refuses during it; a simulation refuses in real combat. Neither
can show a combat-only state, so combat paths are `K` at best and `M` in game.

| Value arriving secret in Retail combat (client-quirks' secret-values section) | Render path | Headless case with the kit's secrets (`tests/_kit/secrets.lua`) |
|---|---|---|
| Loot line text and its GUID | `modules/LootParser.lua` → the feed | `test_loot_parser: secret text is dropped before any pattern touches it`, `a secret event GUID is not used` |
| Roster GUIDs and names | `modules/Roster.lua` → looter names, Them | `test_roster: secret answers never raise` |
| Inspect GUID, unit, spec | `modules/Inspect.lua` → Them | `test_inspect: secret GUIDs, units and specs are never used` |
| Chat lockdown state, restriction payload | `modules/Restrictions.lua` → asks, badge | `test_restrictions: a secret payload never raises; a secret state reads as active`; `test_compat: InChatMessagingLockdown reads … a secret as locked` |
| Tooltip width and line count | `modules/TipGrid.lua` | `test_tip_marks: a secret width or line count in combat paints the grid on the estimate` |
| Roll infos, winner, player names | `core/CompatLoot.lua` → Rolling now, Rolls panel | `test_compat_loot: a secret rollInfos answers rolls = {}`, `a secret winner counts as closed`, `a secret playerName drops the name` |
| Item links, equip locations, bag links | `core/CompatItem.lua`, the gear snapshot (`core/VerdictViews.lua:182`) | `test_compat: a secret item answer is never copied`; `test_gear: … a secret bag link` |

Seventeen suites (and `tests/run.lua`) load the kit's secrets (`grep -l 'Kit.secret|installSecretValue' tests/*.lua`). No
combat path found here is tested with plain numbers only.

**The combat transition.** Test mode ending on combat start: `test_test_mode: combat and the
stand-down both empty the test feed`, COMBAT-3. A simulation refusing in combat: `test_sim_core: sim
start: refused in combat`, SIM-1. A simulated combat edge: every scenario's `pull` step answers
`InCombatLockdown` through the seam (`test_sim_e2e: the combat flags answer the simulated fight, and
the client's again after it`), which also holds the toast (`modules/Toast.lua:277-281`).

**The restriction model.** `modules/Restrictions.lua` (a ratified deviation from the library); the
`lockdownOn` / `lockdownOff` steps and the `lockdown on|off` verb drive it, and `test_sim_core: sim
restrictions` pins it.

## 1.7 The baseline

Run once on 2026-12-09 at `124b3b4`, each through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in
the scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 268 files |
| `lua tests/run.lua` (Retail) | 2649 passed, 0 failed, 6 skipped (2655) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2537 passed, 0 failed, 113 skipped (2650) |
| `python3 -m pytest -q tools/seeds` | 14 passed |

Green: Phase 2 has nothing to wait on.
