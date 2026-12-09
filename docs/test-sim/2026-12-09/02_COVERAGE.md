# Test and sim mode re-look 2026-12-09: coverage and standards check

The matrix of what Drop Watcher draws (`01_INVENTORY.md` 1.1) against what test mode and the
simulator exercise (1.2), per client, then the event-driven features with no scenario step, then the
standards check against v2.128.0. Rows are grouped by surface; one matrix covers the whole addon.

## 1.3 The coverage matrix

**Marks.** `T` test mode draws it (`T:session`, `T:pending`, `T:history` name the data set, 1.2 A);
`S:<scenario>#<step>` a scenario step drives it through the real engine (`all` is every scenario,
`forever` every Forever scenario), `S:verb <word>` a host verb inside a running session does; `P` a
one-shot preview; `K` a headless case only, which **the player cannot see before meeting it live**;
`M` a smoke row (a blank Result is marked); `—` not covered; `n/a` cannot apply, with the reason.
No row is drawn by an unlock preview (1.2 B), so there is no `U` column.

**The client columns** give the row's best coverage on each client: *covered* (by `T`, `S` or `P`),
*K only*, **—** (a gap, which `03_FIX_LIST.md` takes up), or *n/a*.

| # | Surface | Row (feature or state) | T | S | P | K (headless) | M (smoke) | Retail | Forever | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| A1 | Drops | Me and Them verdicts: upgrade, sidegrade, downgrade, can't use, doesn't want, unknown | T:session (board 03) | S:all#loot |  | test_test_mode_data: every Me and Them verdict | STATE-3 | covered | covered |  |
| A2 | Drops | Trade estimates Yes / Likely / ? / No, every reason the cell words | T:session (feedback-22 rows) | S:all#loot |  | test_test_mode_data: every trade estimate | FEED-95 | covered | covered |  |
| A3 | Drops | Inspect states: fresh, cached, pending, out of range, combat, failed, not in group | T:session | S:all#loot (SimWorld inspect replies) |  | test_test_mode_data: every inspect state | SIM-4 | covered | covered |  |
| A4 | Drops | Ask states: ready, queued, asked, retry, traded, dash | T:session (testAsk) | S:all#lockdownOn (queued), #lockdownOff (flush) |  | test_test_mode: every ask state | ASK-1..4 | covered | covered |  |
| A5 | Drops | Your drops: exact countdown, ending soon, estimated, BoE, expired; candidate statuses | T:session (yours) | S:key#loot (Retail trade windows) |  | test_test_mode_data: every countdown and candidate status | FEED-41, FEED-42, SIM-5 | covered | covered | Forever: countdown is Retail's alone; BoE and expired rows still draw |
| A6 | Drops | Off-spec verdicts (cyan, spec name), empty slot, bag and worn baseline | T:session (boss 4) |  |  | test_test_mode_data: off-spec samples | FEED-80 | covered | n/a | Forever: off-spec is Retail's alone |
| A7 | Drops | Item kinds: mount, pet, toy, recipe, cosmetic, tier token | T:session (boss 6) | S:verb drop <kind>; burst extras 1 in 8 |  | test_test_mode_data: every item kind | COLL-8, COLL-9 | covered | covered | Forever and any kind the journal lacks: a gear item stands in (carry-over C-1) |
| A8 | Drops | Item kinds: lockbox, container, reagent, catch-all Item | — | — (DROP_KIND has no such word; journal extras rarely carry them) |  | test_collect_surfaces, test_feed | ROLLS-11 | **—** | **—** | TS-3 |
| A9 | Drops | Unique-equipped ring on both sides; only a tradeable upgrade glows | T:session (boss 5) |  |  | test_test_mode: unique ring | FEED-94 | covered | covered |  |
| A10 | Drops | Upgrade glow, main spec and off-spec | T:session | S:all#loot |  | test_test_mode: glow | GLOW-1, GLOW-2 | covered | covered | Forever: main-spec glow only |
| A11 | Drops | Look chip and For transmog ask | T:session (look true/false) |  |  | test_test_mode_data | TMOG-1 | covered | n/a | Forever: transmog is Retail's alone |
| A12 | Drops | A looter who left keeps their read | T:session (left) |  |  | test_test_mode: looter who left | INSPECT-5 | covered | covered |  |
| A13 | Drops | A cross-realm looter (Realm row in the compact card's looter tip) | — (names are one word) | S:all#loot (SimEvents crossRealm) |  | test_compact_cards |  | covered | n/a | Forever: no cross-realm play (core/CompatClient.lua:55) |
| A14 | Drops | Group headers: key run, Heroic raid boss | T:session | S:key, S:raid |  | test_test_mode_data: each group one real place | STATE-6 | covered | covered | Forever: dungeon and 20-player raid headers |
| A15 | Drops | Group headers: dungeon boss, Raid Finder, delve, world boss | — (History only) | S:dungeon, S:lfr, S:delve, S:world |  | test_sim_scenario | SIM-2, SIM-3 | covered | covered | Forever: dungeon, raid, world |
| A16 | Drops | Detail card: gear grid, Replaces row, Spec row, roll table | T:session | S:all#loot |  | test_test_mode: detail card | FEED-90, FEED-91 | covered | covered |  |
| A17 | Drops | Rolling now: an open group-loot roll with every choice | T:pending | S:forever all#roll; S:verb roll |  | test_test_mode: one open roll | STATE-7 (blank) | covered | covered |  |
| A18 | Drops | Rolling now: awaiting the master looter, Ask the master looter | — | S:verb ml |  | test_pending_ml | SIM-23 (blank) | covered | covered |  |
| A19 | Drops | Empty state (no drops) | n/a |  |  | test_test_mode: the empty state comes back | FEED-64 | n/a | n/a | the idle view itself: a player sees it with no live drop |
| A20 | Drops | Loading state while the pool builds | T (TM.IsLoading) | S (building) |  | test_test_mode: while the pool loads | STATE-4 | covered | covered |  |
| A21 | Drops | Overflow: more rows than the window shows, scrolling | T:session (35 drops) | S:raid (large roster bursts) |  | test_window | STATE-3 | covered | covered | tuned to the default size |
| A22 | Drops | Footer: tradeable count, Post my tradeables, Expand / Collapse all, Scan group | T:session | S:all#loot |  | test_test_mode: footer counts | FEED-45, ASK-7 | covered | covered |  |
| A23 | Drops | Restriction badge and queued-ask count | — | S:all#pull, #lockdownOn |  | test_restrictions | COMBAT-4 | covered | covered |  |
| A24 | Drops | Trade countdown's ten-minute chat warning | — | — (wall clock) |  | test_trade_timer | TRADE-5 | K only | n/a | Forever: no trade countdown |
| B1 | History | Groups of every content | T:history (26 Retail, 26 Forever groups) | S (session log) |  | test_test_mode_data: History every content | STATE-4 | covered | covered |  |
| B2 | History | Every outcome: seen, asked, offered, expired, declined, received, traded away | T:history | S:verb trade (received) |  | test_test_mode_data: every outcome | FEED-73 | covered | covered |  |
| B3 | History | Character dropdown with an alt | T:history (ALT) |  |  | test_test_mode_data: alt | FEED-23 | covered | covered |  |
| B4 | History | Keep history for: a group past the retention | T:history (10-day alt group) |  |  | test_history_retention | HIST-3 | covered | covered |  |
| B5 | History | A kept roll table | T:history (rolled) | S:forever #roll |  | test_test_mode: History drop with rolls | ROLLS-2 | covered | covered |  |
| B6 | History | Empty History | n/a |  |  | test_history | HIST-2 | n/a | n/a | the idle view itself |
| C1 | Insights | Eight cards and fourteen sections | T:history (stamps, legacy, generous member) | S (session log) |  | test_window_insights | INSIGHT-5, INSIGHT-6 | covered | covered |  |
| C2 | Insights | A Watched item (Always watch, no category) | — | S:verb drop / list |  | test_insights_stats | INSIGHT-8 | covered | covered |  |
| C3 | Insights | Empty lines with no history | n/a |  |  | test_window_insights | INSIGHT-3 | n/a | n/a | the idle view itself |
| D1 | Compact | Cards on Drops and History in every state | T | S |  | test_compact_cards | COMPACT-2, COMPACT-3 | covered | covered |  |
| D2 | Compact | The two-line strip in the narrow layout | T | S |  | test_compact_chrome | FEED-106 | covered | covered |  |
| D3 | Compact | Auto-open compact inside a key run | — | S:key#runStart |  | test_sim_e2e: auto-open compact | SIM-2 | covered | n/a | Forever: no key |
| E1 | Window | TEST strip under the title bar | T |  |  | test_window | FEED-100, FEED-106 | covered | covered |  |
| E2 | Window | SIM strip under the title bar |  | S |  | test_sim_scenario: the sim strip | SKIN-11 | covered | covered |  |
| E3 | Window | Minimized: TEST / SIM word in the title bar | T | S |  | test_window_shell |  | covered | covered |  |
| E4 | Window | Every skin the picker offers | T (picker preview) |  |  | test_skin_picker | SKIN-5, SKIN-51 | covered | covered |  |
| E5 | Window | A running session with the window hidden and the step panel closed carries a marker | n/a | — |  | test_sim_checkbox R7 (a sim running with the window hidden) |  | **—** | **—** | TS-2 |
| F1 | Toast | An upgrade's toast: rows, stack of up to five, scale, sound | T (sticky) | S:all#loot |  | test_toast, test_toast_stack | TOAST-1, TOAST-9 | covered | covered |  |
| F2 | Toast | The TEST strip on a sample's toast | T |  |  | test_toast | SKIN-8 | covered | covered |  |
| F3 | Toast | A simulated drop's toast carries the SIM strip | n/a | — |  | — | — | **—** | **—** | TS-1 |
| F4 | Toast | Held in combat, released after |  | S:all#pull (simulated InCombatLockdown) |  | test_toast | TOAST-1 | covered | covered |  |
| F5 | Toast | Auto-ask's prompt toast |  | S:raid (auto-ask after its delay) |  | test_auto_ask; test_sim_scenario raid e2e | ASK-15 (blank) | covered | n/a | Forever: soulbound boss drops, no auto-ask (test_sim_scenario raid e2e) |
| G1 | Offer panel | Candidates in every status, TEST / SIM strip | T:session (yours) | S:all#loot |  | test_offer_panel | ASK-6, FEED-56 | covered | covered |  |
| H1 | Rolls panel | Dungeon mode with one roll, every choice and number | T:pending | S:verb roll; S:forever #roll |  | test_rolls_panel | ROLLS-18 (blank) | covered | covered |  |
| H2 | Rolls panel | Raid mode: several items, collapsers | — | S:verb raid |  | test_rolls_panel | SIM-24 (blank), ROLLS-15 | covered | covered |  |
| H3 | Rolls panel | Countdown bar, winner wash, [YOU] | T:pending (looping 60 s) | S:verb roll |  | test_rolls_panel | ROLLS-22 | covered | covered |  |
| I1 | Roll popup mark | Side card with verdict and count line, strip | T (stand-in) | S:verb roll (stand-in, sim strip) |  | test_roll_popup | ROLLS-19 (blank), ROLLS-9 | covered | covered |  |
| J1 | Tooltips | Row tooltips as bulleted rows; item tooltips | T | S |  | test_row_tooltip | FEED-89 | covered | covered |  |
| J2 | Launcher | Tooltip and menu: Test mode, Sim mode | T | S |  | test_sim_checkbox | STATE-2 | covered | covered |  |
| K1 | Settings | Messages page template preview |  |  | P (TM.PreviewSpecs) | test_settings_pages | PANEL-6 | covered | covered |  |
| K2 | Settings | Master controls: Test mode and Sim mode rows | T | S |  | test_sim_checkbox | PANEL-2, SIM-19 | covered | covered |  |
| L1 | Step panel | Shown on every start route |  | S |  | test_sim_scenario; test_sim_panel | SIM-25 (blank) | covered | covered |  |
| L2 | Chat | [sim] lines for every send; test-mode prints | T | S |  | test_sim_core; test_test_mode sends | SIM-1, ASK-7 | covered | covered |  |
| M1 | Combat | Loot line text arriving secret in combat |  |  |  | test_loot_parser: secret text (Kit) | COMBAT-1 | K only | n/a | Forever: no secret values |
| M2 | Combat | Roster GUID and name secret |  |  |  | test_roster: secret answers (Kit) | — | K only | n/a | as M1 |
| M3 | Combat | Inspect GUID, unit and spec secret |  |  |  | test_inspect: secret (Kit) | — | K only | n/a | as M1 |
| M4 | Combat | Chat lockdown answer secret reads locked |  |  |  | test_restrictions, test_compat (Kit) | COMBAT-2 | K only | n/a | as M1 |
| M5 | Combat | Tooltip grid width secret in combat |  |  |  | test_tip_marks (Kit) | — | K only | n/a | as M1 |
| M6 | Combat | Roll infos and winner secret |  |  |  | test_compat_loot (Kit) | — | K only | n/a | as M1 |
| M7 | Combat | Test mode ends on combat start |  |  |  | test_test_mode: combat empties the feed | COMBAT-3 | K only | K only | a combat edge cannot be shown in test mode by rule |
| M8 | Combat | A simulation refuses in combat |  |  |  | test_sim_core: refused in combat | SIM-1 | K only | K only | by rule |
| M9 | Combat | A simulated fight's combat edge |  | S:all#pull |  | test_sim_e2e: the combat flags answer the simulated fight | SIM-2 | covered | covered |  |
| M10 | Test mode lifetime | Reset all settings ends test mode |  |  |  | — (no case; the first-run picker re-enters it) | PANEL-3 | **—** | **—** | TS-5 (suite-only) |

### Totals

| | Rows | Covered by `T`, `S` or `P` | `K` only | **—** | `n/a` |
|---|---|---|---|---|---|
| Retail | 67 | 51 | 9 | 4 | 3 |
| WoW Forever | 67 | 46 | 2 | 4 | 15 |

The `K`-only rows are the combat states (M1 to M8: by rule neither mode can show a combat-only state,
and each has a case with the kit's secrets, so none is `—`) and the ten-minute trade warning (A24).
The four gaps are the same on both clients: A8 (four item kinds neither mode makes), E5 (a running
session that can go unmarked), F3 (a simulated drop's toast with no marker) and M10 (*Reset all
settings* ending test mode, unpinned). Forever's extra `n/a` rows are the Retail-only features.

### Event-driven features with no scenario step

Each of `01_INVENTORY.md`'s event-driven features that no scenario timeline plays, with the step that
would exercise it or the reason a scenario cannot:

| Feature | Covered instead by | Why no step |
|---|---|---|
| 1, the encounter loot source (`ENCOUNTER_LOOT_RECEIVED`) and the feed's de-duplication across sources | `test_feed` (K) | recorded: "the feed's de-duplication across sources is not exercised by a simulation" (`docs/known-limitations.md:229-230`) |
| 7, the ten-minute trade warning | `test_trade_timer` (K), TRADE-5 | a countdown read from the item's tooltip runs on the wall clock; a step would wait up to two hours, or need a simulated countdown, which the simulator has no provider for |
| 8, a completed trade | `S:verb trade <dropID>` | the player picks which drop to settle, so it is a verb, not a step |
| 9, a group-loot roll on Retail; a raid's rolls on several items | `S:verb roll`, `S:verb raid`; Forever's scenarios carry a `roll` step | the `roll` step is Forever's, "where group loot is the party's and the raid's way" (`modules/SimScenario.lua:65-67`); on Retail a group roll is the exception, so it is a verb; the raid roll is a showcase of the panel's raid mode, not one boss's loot |
| 10, a master-looted Epic | `S:verb ml` | a loot method, not a boss event; it waits 20 seconds for the hand-out |
| 11, a looter leaving the group | `T:session` (`left` samples), INSPECT-5 | no step and no verb: the simulator fires `GROUP_ROSTER_UPDATE` once, when the drawn group forms (`modules/SimEvents.lua:314-320`), and has no driver that removes a member. A `leave` driver is possible; test mode's samples already show the state, so it is not proposed |
| 12, your gear or spec changing | `test_feed`, `test_gear` (K) | real input on the real character; the simulator answers no gear of yours and never acts on it |
| 13, the situations no scenario names: follower dungeon, scenario, PvP, solo | `test_situations` (K), SIT-1 | follower dungeons field NPCs, which the roster cannot draw as players; a scenario and PvP drop no group loot to judge; solo is the real world outside a session |
| 14, the reload restore and the login prune | `test_feed_restore`, `test_history_retention` (K), HIST-2, HIST-3 | a `/reload` ends a session (nothing about it is saved), and a simulated drop is never in the account's log |

The scenario list itself does not say why the verb-only features are verbs (`docs/slash-dispatch.md:33`
lists them without a reason); preview-mode, *Kept current at every release*, asks for "or the scenario
list says why it is not". That is fix row TS-6.

## 1.6 The standards check

Against v2.128.0 as fetched. preview-mode and standalone-windows carry no numbered subsections, so
they are cited by heading.

### preview-mode, the test mode

| Rule | Evidence | Verdict |
|---|---|---|
| A test mode, on until turned off, independent of the lock, session-only, ended at combat start and refused during it | `core/DropWatcher.lua:185-207`, `:672-675`; stores in 1.2 A | compliant |
| The Master-controls *Test mode* row (options-ui-§15) | `settings/Schema.lua:45-48`, `settings/Panel.lua:53` | compliant |
| The launcher's *Test mode* entry drives the same handler, grayed while disabled (launcher-§2) | `core/LauncherSetup.lua:101` | compliant |
| The skin picker enters test mode and every close puts it back (skinning-§10) | `core/SkinSetup.lua:530-533`; `test_skin_picker` | compliant |
| Not cleared by re-locking; ends by its own switch, combat or *Reset all settings* | the reset ends it through the row's default (1.2 A); no case pins it (M10) | compliant, unpinned: TS-5 |
| The same render path as live data | samples enter `NS.LootFeed.AddTest`, the test feed the views read (`modules/Window.lua:113`) and never the bus's recorder; History reads `TM.HistoryLog` (`modules/History.lua:632`) | compliant |
| A marker on every display in every layout showing placeholder data; the strip in a window and on a HUD display (*Where the strip sits*) | window strip under the title bar (`modules/Window.lua:352-387`), its two-line form in compact (`modules/CompactChrome.lua:577-596`), the minimized word (`modules/WindowTitleBar.lua:582-595`); toast strip on its top edge (`modules/Toast.lua:390`, `:497`); Offer and Rolls panels (`modules/OfferPanel.lua:267`, `modules/RollsPanel.lua:502`); the roll popup stand-in (`modules/RollPopup.lua:429-431`) | compliant |
| One marker per mode on screen (SHOULD NOT) | the title word shows only while minimized or with no strip (`modules/WindowTitleBar.lua:586-595`) | compliant |

### preview-mode, the in-game simulator

| Rule | Evidence | Verdict |
|---|---|---|
| Built on `LibKa0s-Sim-1.0` | `modules/Sim.lua:289-312` | compliant |
| Every client read and outward action through `NS.Compat`; `Unwrapped()` asserted empty (Sim H1, H2) | `core/SimSetup.lua`; `test_sim_e2e: no module reads the world … except through NS.Compat`, `nothing escapes the seam` | compliant |
| Refuses while stood down, in test mode, in combat, in an instance, in a group, on every surface | `modules/Sim.lua:144-153`; `test_sim_core` (all five refusals) | compliant |
| Sends nothing, acts on no real player | the four guarded members (`core/SimSetup.lua:75-79`); `test_sim_core: sim seam` cases | compliant |
| Writes no SavedVariables from a simulated event; Sim H4's byte-identical before/after test | History writes the session log (`test_sim_core: sim history`); no test compares the whole saved tables across a session | the behavior is pinned for `global.history` only: TS-4 |
| Leaves the addon as it was at stop | `modules/Sim.lua:325`, `:358-373`; `test_sim_core: sim stop` cases | compliant |
| **Marks the session on screen for its whole length; a host whose session no window strip marks builds the step panel with `close = false`** | the panel keeps its close mark and Escape (`NS.SimPanel.FIELDS` has no `close`, `modules/SimPanel.lua:125-136`); a session runs with the window hidden (`tests/test_sim_checkbox.lua:140`, "a sim running with the window hidden reads ticked") and with its panel closed (`core/DropWatcher.lua:228-229`, "a run whose panel was closed"). Close both and nothing on screen marks the session | **not compliant**: anti-pattern #97 ("one the player can close where no window strip marks the session"). The library's `d.panel.close` is in the vendored tag (Sim minor 7, LibKa0s v1.129.0). TS-2 |
| **Every window and every HUD display drawing simulated data carries the cyan strip** (*Where the strip sits*; MUST from the re-vendor of LibKa0s v1.103.0) | window (`modules/Window.lua:383-386`, `:568-570`), Offer panel, Rolls panel, roll popup stand-in: yes. **The toast:** a simulated drop that qualifies is toasted like a live one (`modules/Toast.lua:589-599`; `tests/test_sim_scenario.lua:748-749` presses a prompt toast mid-session), and the toast builds only the amber strip, shown for `rec.test` alone (`modules/Toast.lua:390`, `:497`); nothing in `modules/Toast.lua` reads `rec.sim` | **not compliant**: anti-pattern #97 ("a HUD display drawing test or simulated data with no `TestStrip`"). TS-1 |
| The step panel on every start route (anti-pattern #126) | the library's own from v1.113.0 (vendored v1.129.0); the host hides it after no start; `test_sim_scenario: a typed start plays on its own`; SIM-25 (blank) | compliant |
| Three surfaces onto one handler, the *Sim mode* checkbox, no key binding (anti-pattern #112) | `NS.ToggleSim`, `NS.IsSimMode` (`core/DropWatcher.lua:232-249`), `core/LauncherSetup.lua:111`, `settings/Panel.lua:56-57`; `test_sim_checkbox` | compliant |
| Host members off the library instance | `NS.SimHost` (`modules/Sim.lua:55-57`) | compliant |

### preview-mode, the sample characters

The rule's binding tags are behind the vendored v1.129.0 (rules 1 to 5 at the adoption, AD-87-DW;
rule 6 at v1.113.0, FB2-DW-01), so both bind.

| Rule | Evidence | Verdict |
|---|---|---|
| 1, 2: `Sample`/`Mock` names, fictional realms, never a real realm | every name the library's; no realm in a Retail sample; `test_test_mode_data: every sample name follows the convention` | compliant |
| 3: the client's identity shape | one word on Retail (your realm), `First Surname` on Forever (`modules/TestData.lua:361-364`); specs: Retail spec ids, Forever `CLASS:tree` (`:411-414`) | compliant |
| 4: a pet only on a class that has one | no sample draws a pet | compliant (n/a) |
| 5: names never localized | names are the library's rows, never through `L` | compliant |
| 6: every name from the library (anti-pattern #128) | `Sim.Sample`, `Sim.SampleCrowd` (1.2 E); `test_sample_names` with a falsifier | compliant |

### preview-mode, *Kept current at every release*

- **Coverage:** the matrix above; four gaps, none added since the last release answer (1.1.0's
  *Current*, 2026-10-25), all found by this deeper walk. The verb-only features lack the "why not" in
  the scenario list (TS-6).
- **Currency:** Retail draws from the live journal and names no id (1.4); the spec ids are current.
  Forever's place names are checked in game by FOREVER-15 (blank). The curated kind samples are empty
  by design (carry-over C-1).
- **Fidelity:** every field the samples set is read by a renderer (`testLeft` by
  `modules/DetailCard.lua`; `testInspect`, `testGear`, `testOffGear`, `testAsk` by
  `modules/FeedRecords.lua` and `modules/TestMode.lua`); the only option test mode sets, the Drops
  tab's View, is live (`modules/TestMode.lua:182-193`); every scenario plays to its end headless on
  both clients (`test_sim_scenario: sim run: plays every step …`, the key and raid e2e cases), and the
  host verbs' controls all exist. Compliant.

### Neighbors

| Rule | Evidence | Verdict |
|---|---|---|
| The `test` and `sim` verb rows; `sim` a feature verb refused while disabled (slash-commands-§7) | `settings/Slash.lua:71`, `:99`; `test_sim_scenario: refused while the addon is disabled` | compliant |
| Sends under either mode print instead (events-frames-taint-§11) | `modules/Asks.lua:177`; `core/SimSetup.lua:53-62` | compliant |
| New labels through the locale table, names never (localization) | every strip, refusal and step line through `L`; names data | compliant |
| Session-only stores (savedvariables) | 1.2 A and C; the panel position in memory (Sim H10, `modules/SimPanel.lua:20-21`) | compliant |
| Characterization first, a test that can fail (testing-§12, testing-§13) | the suites in 1.2 F read rendered output | compliant |
| The case inventory and badge (testing-§5) | `docs/test-cases.md`; moves only with Phase 2's cases | — |
| Where the re-look is recorded (automated-tests-§5, documentation-§3) | 1.1.0's `ANALYSIS.md` answered; `docs/test-sim/` not yet in the Documentation map | Phase 2b registers it |
| Ratified deviations touching these surfaces | none of the seven rows covers a preview or sim surface | — |
