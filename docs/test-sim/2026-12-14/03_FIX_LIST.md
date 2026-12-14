# Test and sim mode re-look 2026-12-14: fix list

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. One row per gap in `02_COVERAGE.md`, ranked. No
addon code has changed. IDs are stable from here on; this file is frozen from the approval below,
and Phase 2b's `04_PLAN.md` carries the ledger.

## Coverage now

39 rows for the four focus features on each client (the addon's other 67 a client are covered or not
applicable, per `docs/test-sim/2026-12-09/`). **Retail:** 25 covered by test mode, a scenario or verb,
or the card preview; 2 drawn wrongly against the standard; 6 by headless cases only; 2 not covered;
4 not applicable. **WoW Forever:** 24 covered, 3 drawn wrongly, 1 headless only, 1 not covered, 10
not applicable (the loot-spec reminder is Retail's alone). Test mode and the simulator already
draw the card styles, the compact fit and the folded window well, because all three are ways of
drawing drops both modes already make. Two features fall outside that. The **loot-spec reminder**
is a chat line on an instance entry, and the simulator deliberately stays silent at every entry it
plays. The **card preview** is a new data set with its own literal looter names and an invented
item id.

## The fix list

| ID | Priority | Closes | Kind | Files | Characterization test (red without the fix) | Smoke owed | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **P1** | CS9 | standard (preview-mode, *Sample characters*, rules 1 and 6; anti-pattern #128) + data | `settings/Editors.lua` (`E.CardPreviewDrops`), `tests/test_card_styles.lua` (`:328-329` re-pinned), `tests/test_sample_names.lua`, `docs/smoke-tests.md` (COMPACT-13) | `card preview: the two looters are the library's sample crowd, in the client's identity shape`: each looter's name is a `Sim.SampleCrowd(client, Sim.CROWD_MAX, 1)` row's (`First Surname` on WoW Forever), the legs' looter wears plate. Red under: the literals `Thrallgar` and `Lysaria` (`settings/Editors.lua:271`, `:281`). Plus `sample names: no looter-name literal lives in the addon's own code`: a scan for `looter = { name = "<literal>"` outside `tests/`, with a planted line proving it bites. Red under the same two lines | COMPACT-13 amended: the two cards name two of the library's sample people (`Sample…`/`Mock…`), never Thrallgar or Lysaria. Its Result is blank today and stays blank | both |
| TS-2 | **P1** | CS10 | standard (preview-mode, *MUST NOT hand an invented game-content id to the client*; *Kept current*, Fidelity) + data | `settings/Editors.lua`, `modules/CompactGroup.lua` (`CG.PaintPreviewCard`, `CG.NewPreviewCard`), `tests/test_card_styles.lua` (`:355` re-pinned) | `card preview: a slot you wear nothing in names no item id to the client`: with an empty gear snapshot, paint both cards and hover each item button. Record every link and id that reaches `WG.SetItem`, the icon read and the tooltip setter, and assert none carries an id the sample invented. The card still draws the sample's name in its quality color, a stock icon and a text tooltip of its name and level. Red under the `\|Hitem:0::…\|h` fallback links (`settings/Editors.lua:243-244`) | new COMPACT-15 (both): unequip both rings and your legs, open Window › Layout › Cards → the ring card shows a ring picture and `Signet of the Hidden Door` in epic purple, the legs card a plate-legs picture; hover each → a text tooltip with the name and item level, never an empty tooltip, a question mark or another item. Result blank | both |
| TS-3 | P2 | LS1, LS3, LS4 (and the event-driven list) | scenario (the joins) + doc | `core/CompatClient.lua` (new `Compat.ClassSpecIDs`, before `core/SimSetup.lua` so the seam wraps it), `modules/SimWorld.lua` (a Retail-only `LootSpecID` provider), `modules/LootSpec.lua` (the `NS.Sim:IsActive()` bail at `:88` goes; the header's last sentence), `locales/enUS.lua` (`[sim] %s`), `locales/enUS_Settings.lua` (the row's tooltip names `/dw sim start dungeon`), `tests/test_loot_spec.lua` (`:170` replaced), `tests/test_sim_scenario.lua`, `docs/slash-dispatch.md`, `docs/scope.md`, `docs/smoke-tests.md` | `loot spec: a simulated entry reminds once through the seam, marked [sim]`: the live client answers loot spec 0 (no mismatch), a session's `LootSpecID` provider answers another spec of your class, `OnSituationChanged("dungeon", "solo")` with the row on prints exactly one line that starts `[sim] ` and names both specs. Red under the `IsActive` bail. `sim e2e: each Retail run scenario's join reminds once; key's runStart and world say nothing; WoW Forever says nothing`: play `dungeon`, `key` and `world` headless with the row on and count reminder lines (1, 1 at the join and 0 at runStart, 0). Red under: no provider (the live answer of 0 never reminds). The second also asserts `Unwrapped()` stays empty and the real `GetLootSpecialization` result is unchanged after the stop | SIT-9 amended: its simulation clause now expects one `[sim]` line naming another spec of your class once the group forms, and none with the row off. Its Result is blank today and stays blank. New SIT-10 (Retail): with the row on, `/dw sim start dungeon` → one `[sim] Your loot specialization is <another spec>, but you are playing <yours>.` line when the group forms; `/dw sim start key` → one line at the join, none when the key starts; `/dw sim start world` → none; after `/dw sim stop`, your real loot specialization is unchanged. WoW Forever: no line from any scenario. Result blank | Retail (Forever asserted silent) |
| TS-4 | P2 | CS11 | data (per client) | `settings/Editors.lua`, `tests/test_card_styles.lua` | `card preview: on WoW Forever the legs' reason is the client's own rule, and with nothing worn the levels follow your gear`: under `KA0S_KIT_CLIENT=forever`, the legs' `trade.reasonKey` is not `bonusRoll` (it is the soulbound rule WoW Forever has); with an empty ring and legs slot, the cards' levels come from the average of your snapshot's equipped levels, not 626/640. Red under the Retail constants (`settings/Editors.lua:262-266`) and `reasonKey = "bonusRoll"` (`:286`) | COMPACT-15's WoW Forever clause: the legs card's Trade tooltip gives WoW Forever's reason, never "Bonus roll loot", and both cards' item levels are near your own gear's. Result blank | Forever (the reason), both (the levels) |
| TS-5 | P3 | CS1–CS7 (depth) | suite-only | `tests/test_card_styles.lua` | `card styles: test mode's every sample paints in each of the four styles, on Drops and History`: test mode on (pool ready), then for each style set `window.cardStyle`, repaint the compact Drops and History panes, and assert that every card's height is the style's metric and every card's line 1 holds its item's name, with no error. Red under a style that stops drawing a field a test sample relies on (planted: `CC.Styled` answering nil for your own drop) | none: COMPACT-12 already starts from `/dw test` | both |
| TS-6 | P3 | CF7, CF8 | suite-only + smoke | `tests/test_compact_fit.lua`, `docs/smoke-tests.md` | `fit: test mode on fills to the tallest and scrolls, the TEST strip in the chrome; off, back to the least and the empty state`: no card is clipped under the strip, and the scroll view's bottom is the footer's top. Red under a measure that leaves the strip out of the chrome (planted: chrome measured from the title bar's bottom). `fit: a simulation's loot step grows the window by its cards, the SIM strip counted`. Red under no fit request on the simulation's repaint | new COMPACT-16 (both): `/dw compact` with the fit on; `/dw test` → the window grows to 900 at once and its cards scroll, the TEST strip above the first card with no overlap; `/dw test` off → back to 220 and the empty state. `/dw sim start dungeon` → 220 until the first loot step, then grows with each step; `/dw sim drop mount` adds one card's height; the SIM strip never covers a card. Result blank | both |
| TS-7 | P3 | CF12 | suite-only | `tests/test_compact_fit.lua` | `fit: a fit runs with combat answered true, and the frame stays free of protected calls`: with `NS.Restrictions.InCombat` true, a repaint's fit resizes the window to its cards. Red under a fit gated on combat | none: COMPACT-14 checks loot in combat | both |
| TS-8 | P3 | MN2, MN3 (depth; no smoke since MIN-DW) | suite-only + smoke | `tests/test_window_fold.lua`, `docs/smoke-tests.md` | `fold: a click on the stock mark in test mode and during a simulation shows the TEST / SIM word on the band, and the strip again on expand`: press `frame.minimizeButton` (not `SetMinimized`), in the full and compact layouts. Red under a fold that hides the title-bar words with the body (planted: `testText` parented to `f.body`) | new FEED-119 (both): `/dw test`, press the minimize mark → the band reads `TEST MODE` (`TEST` in compact), and expand → the TEST strip again. `/dw sim start dungeon`, press the mark, let a loot step play → the `SIM` word on the band and `n new` counting the simulated drops, and expand → the SIM strip. Nothing whispered. Result blank | both |
| TS-9 | P3 | LS6 | suite-only | `tests/test_loot_spec.lua` | `loot spec: a secret spec or loot-spec answer reads nil and never reminds`: `Kit.secret` answers from `GetSpecialization`, `GetSpecializationInfo` and `GetLootSpecialization`, so `Compat.PlayerSpecID` and `Compat.LootSpecID` are nil and an entry prints nothing. Red under `safeNumber` returning the raw value (no `plainNumber`) | none (headless) | Retail |
| TS-10 | P3 | the event-driven list's "why not" | doc | `docs/scope.md`, `docs/slash-dispatch.md` (the `test` and `sim` rows) | none: a doc line. Write down what each mode shows of the four features: test mode draws the card styles, the overflow fit and the folded TEST word. The simulator draws the fit's growth, the SIM word with `n new`, and (after TS-3) the reminder at each Retail run's join. Also say why no scenario plays the reminder's combat hold: the simulator refuses in combat, and its entry precedes the first `pull` | none | both |

### Evidence

- **TS-1.** `settings/Editors.lua:271` `looter = { name = "Thrallgar", classFile = "WARRIOR" }` and
  `:281` `looter = { name = "Lysaria", classFile = "PALADIN" }`, shipped in the TOC's settings files;
  `tests/test_sample_names.lua:28-36` matches only `^Sample%l+$`/`^Mock%l+$` words, so these pass it.
  Rule 6 bound the addon at its LibKa0s v1.113.0 adoption (FB2-DW-01), before DW-9 added the preview
  on 2026-12-14.
- **TS-2.** `settings/Editors.lua:243-244` build `|Hitem:0::::::::::::|h[…]|h` links, used whenever
  `wornOf` finds no worn ring or legs (`:246-250`, `:269-290`). `CG.PaintPreviewCard` → `paintCard` →
  `WG.SetItem(card.icon, drop.link, …)` (`modules/CompactGroup.lua:441`); the hover is
  `WG.ItemHover(item.hit, card.icon)` (`:272`), and `CG.NewPreviewCard` clears only OnClick
  (`:695-697`).
- **TS-3.** `modules/LootSpec.lua:88` returns while `NS.Sim:IsActive()`; `tests/test_loot_spec.lua:170`
  pins the silence; `modules/SimWorld.lua`'s provider table registers no `LootSpecID`. The join fires
  PLAYER_ENTERING_WORLD with the scenario's situation answered by the seam
  (`modules/SimEvents.lua:318-320`), which is an entry into a run for `key`, `dungeon`, `raid`, `lfr`
  and `delve` (`NS.WindowCompact.IsRun`).
- **TS-4.** `settings/Editors.lua:262` `local base = ring and ring.ilvl or 626`, `:266`
  `legs and legs.ilvl or 640`, `:286` `reasonKey = "bonusRoll"`; `C.FEATURE_CLIENTS.bonusRollSim =
  { "retail" }` (`core/Constants.lua:404`); `modules/WindowCells.lua:361` words it "Bonus roll loot
  can't be traded."
- **TS-5 to TS-9.** The suites' case lists in `01_INVENTORY.md` 1.2 F; none turns test mode or a
  simulation on, presses the stock mark in either mode, runs a fit in combat or feeds a secret.

## Side findings

- **Fix-list IDs repeat across bundles.** The 2026-12-09 bundle's TS-1 to TS-6 already have commits
  in this repo's history (`a401f23`, `f3edb47`, `d98bc08`, `89f0c7b`, `c9e3046`, `e2019d4`). Their
  subjects start `TS: TS-<n>: `, so a strict "subject starts `TS-<n>: `" check does not collide, but
  a looser `git log --grep 'TS-<n>:'` does. A checkpoint script for this run should look only at
  `master..feat/2026-12-14-test-sim`. Reported, not changed.
- No render bug or unrelated defect was seen along the way.

## Upstream items

- **WowAddonStandards (preview-mode, *Sample characters*, the conformance sentence).** The suggested
  suite assertion targets `Sample…`/`Mock…` person literals by shape, so a person literal that breaks
  rule 1 as well as rule 6 (`Thrallgar`, TS-1) passes every suite built to that wording. A candidate
  evolution: the suite **SHOULD** also scan the person fields of sample data (a looter's or member's
  `name`) for any string literal outside `tests/`. To file on the standards repo; nothing local beyond
  TS-1's own scan.
- LibKa0s: none. The library's crowd, sample "you", strip and step panel serve every row as they are.

## Deferred carry-overs

- **C-1. The curated kind samples ship empty** (from `docs/test-sim/2026-12-09/03_FIX_LIST.md`).
  `NS.SimPool.COLLECTIBLE_SAMPLES` (`modules/SimPool.lua`) still holds no id until each is checked in
  the client (COLL-8). It concerns an older feature and waits on in-game ids, so it stays **Deferred**
  for the owner to choose later. `docs/known-limitations.md` records it.
- No other row from an earlier bundle or release answer is open.

## Trade-offs

- **One data set against many states.** No state word is added. The card styles are a setting the
  player switches over test mode's one data set, which already shows every state. The reminder rides
  the scenario joins rather than a `/dw sim lootspec` verb, because the joins are the entries a player
  meets live and a verb would add a usage line and a smoke row for one chat line.
- **Overflow without noise.** The fit's overflow is test mode's 39 drops at the default size and
  font; the growth is the simulator's. Tuned to the default size; nothing new is added to test mode.
- **Determinism.** The card preview stays deterministic. Its looters come from the crowd at seed 1,
  picked by a fixed rule, and its fallback items are fixed. The simulated loot spec is a fixed rule
  (the first of your class's specs, in the client's order, that is not your current one). The
  simulator's own seed per start is unchanged.
- **A scenario against a suite case.** One scenario change (TS-3), because the reminder is the one
  focus feature a player would want to watch happen. The combat hold, the secret path and the fit in
  combat stay as cases (TS-7, TS-9).
- **Per-client scenarios.** TS-3's provider registers on Retail only (`C.FEATURE.lootSpec`), and its
  case asserts WoW Forever's scenarios print nothing, so no scenario errors on the client without the
  feature.
- **Test churn.** TS-1 re-pins `test_card_styles.lua:328-329` (the names). TS-2 re-pins `:355` (the
  fallback's link). TS-3 replaces `test_loot_spec.lua:170` and changes SIT-9's simulation clause
  (unsigned). TS-4 adds a Forever branch to the preview cases. TS-5 to TS-9 move no existing case.

## Calls made (the open decisions, decided here)

No one is available to answer, so Claude made these calls. Each can be overturned before Phase 2b
starts.

1. **TS-3's shape: the scenario joins, not a verb.** Every Retail run scenario's join is an instance
   entry, so the real `LS.OnSituationChanged` → `LS.Check` path runs there once the bail goes. The
   session's `LootSpecID` provider answers the first spec of your class (the client's order) that is
   not your current one. When the class's spec list cannot be read, the provider hands the call to
   the live member, which answers the real loot spec, and that seldom reminds.
2. **The simulated line is marked `[sim] `** (a new locale key `[sim] %s` wrapping the reminder's own
   text). Without the mark, a player could read the line as a real mismatch, since their real loot
   spec is never touched. The prefix matches the guarded sends' `[sim] …` lines.
3. **The row's tooltip names the scenario:** "…and it waits until combat ends. `/dw sim start
   dungeon` shows it." (preview-mode, *Kept current*, Coverage's SHOULD for a setting only a scenario
   draws).
4. **TS-1's looters:** from `Sim.SampleCrowd(client, Sim.CROWD_MAX, 1)`. The ring's looter is the
   crowd's first row whose class is not plate-wearing. The legs' looter is the first plate wearer
   (Warrior, Paladin, Death Knight on Retail; Warrior, Paladin on WoW Forever), so that "an upgrade for
   them" stays true. With the library absent, the cards draw no looter name.
5. **TS-2's fallback: no id at all, rather than a borrowed real item.** A slot you wear nothing in
   draws a sample that names no item to the client. It keeps its name, its quality color, a stock
   icon file for the slot and a text tooltip of its own name and level (preview-mode's "a sample row
   answers from its own values"). A borrowed pool item would need the pool built on a settings page
   that does not otherwise build it.
6. **TS-4's levels: the average of your snapshot's equipped item levels.** Retail's 626/640 are used
   only on Retail and only for a character wearing nothing. On WoW Forever, the legs' reason is the
   soulbound rule WoW Forever has (`trade.rules`' one value there).
7. **Smoke IDs:** COMPACT-15 (TS-2, TS-4), COMPACT-16 (TS-6), FEED-119 (TS-8), SIT-10 (TS-3), each
   with Result blank. COMPACT-13 and SIT-9 are amended; both are unsigned today, so no sign-off is
   cleared.

## Owner approval

The owner's instruction in this conversation (2026-12-14): **"add test mode/sim mode data for all the
new features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs."** The
run lead relayed it and applies it as follows. Every P1 row is approved. So is every P2 or P3 row
that closes a gap on one of the 2026-12-13 batch's features (the loot-spec reminder, Card style and
its preview, the compact fit, the minimize), whether test-mode data, a scenario, a characterization
case, a smoke row or a doc line. Rows about older features are deferred for the owner to choose
later.

| Row | Priority | Decision | Why |
|---|---|---|---|
| TS-1 | P1 | **APPROVED** | P1; the card preview (DW-9) |
| TS-2 | P1 | **APPROVED** | P1; the card preview (DW-9) |
| TS-3 | P2 | **APPROVED** | sim data for the loot-spec reminder (DW-7) |
| TS-4 | P2 | **APPROVED** | the card preview's WoW Forever data (DW-9) |
| TS-5 | P3 | **APPROVED** | characterization case, Card style (DW-9) |
| TS-6 | P3 | **APPROVED** | case and smoke row, the compact fit (DW-23) |
| TS-7 | P3 | **APPROVED** | characterization case, the compact fit (DW-23) |
| TS-8 | P3 | **APPROVED** | case and smoke row, the minimize (MIN-DW) |
| TS-9 | P3 | **APPROVED** | characterization case, the loot-spec reminder (DW-7) |
| TS-10 | P3 | **APPROVED** | doc lines for the four features |
| C-1 | carry-over | **DEFERRED** | an older feature (the item-kind samples, DW-CAT6); waits on in-game ids, for the owner to choose later |

Phase 2b runs on `feat/2026-12-14-test-sim` and writes `04_PLAN.md` with the ledger.
