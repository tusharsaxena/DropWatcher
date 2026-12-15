# Test and sim mode re-look 2026-12-14: coverage

The matrix for the four focus features (`01_INVENTORY.md` 1.1), and the standards check against
`STANDARDS.md` v2.132.0. The rest of the addon's 67 rows a client are
`docs/test-sim/2026-12-09/02_COVERAGE.md`'s, all covered or not applicable after that bundle's six
rows landed; nothing since has moved them (`01_INVENTORY.md`, the opening).

## 1.3 The coverage matrix

Marks as the command defines them: `T` test mode, `P` a one-shot preview (here the card preview),
`S:<scenario>#<step>` a scenario step or a host verb through the real engine, `K:<file>:<line>` a
headless case only, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply (reason in the note).
`✗` marks a source that draws the row **wrongly** against the standard (a finding in 1.6).

The T, P and S columns carry a Retail / WoW Forever pair where the two differ; one value means both.

### The loot-spec reminder (Retail only)

| Row | T | P | S (Retail) | K | M | Forever |
|---|---|---|---|---|---|---|
| LS1 the line naming both specs | n/a (a chat line on an entry edge; test mode is no entry) | n/a | **—** (every scenario's join is an entry, but the reminder returns while a simulation runs) | K:test_loot_spec:24, :117 | M:SIT-8 | n/a |
| LS2 the plain line | n/a | n/a | — (needs a client that names no spec) | K:test_loot_spec:24 | — | n/a |
| LS3 no line on spec 0 or your own | n/a | n/a | **—** | K:test_loot_spec:134 | M:SIT-8 | n/a |
| LS4 once per entry; a key starting inside says nothing more | n/a | n/a | **—** (`key`'s runStart would show it) | K:test_loot_spec:117 | M:SIT-8 | n/a |
| LS5 held in combat, said after; dropped on leaving | n/a | n/a | n/a: the simulator refuses in combat, and its entry (the join) precedes the first `pull` | K:test_loot_spec:146, :159 | M:SIT-9 | n/a |
| LS6 a secret or raised answer reads nil | n/a | n/a | n/a | **—** (plain numbers and a raise only, `:44-60`) | — | n/a |
| LS7 a simulation reminds nothing | n/a | n/a | S:dungeon#join (silence) | K:test_loot_spec:170 | M:SIT-9 | n/a |
| LS8 the settings row, off by default | n/a (always drawn: a settings row) | n/a | n/a | K:test_loot_spec:100 | M:SIT-8, SIT-9 | n/a (not registered; K asserts) |

### Card style (both clients)

| Row | T | P | S | K | M |
|---|---|---|---|---|---|
| CS1 Drops card, Detailed | T (session drops) | P | S:every#loot | K:test_card_styles:75 | M:COMPACT-12 |
| CS2 Drops card, Two lines | T | P | S:every#loot | K:test_card_styles:85, :224 | M:COMPACT-12 |
| CS3 Drops card, Three lines | T | P | S:every#loot | K:test_card_styles:103, :242 | M:COMPACT-12 |
| CS4 Drops card, Four lines | T | P | S:every#loot | K:test_card_styles:120, :257 | M:COMPACT-12 |
| CS5 your own drop's card per style | T (your samples) | — | S:`loot me` | K:test_card_styles:139 | M:COMPACT-12 |
| CS6 History card per style | T (26 sample groups) | — | S:`trade` (a simulated trade into the session log) | K:test_card_styles:168, :282 | M:COMPACT-12 |
| CS7 the folded tooltips | T | P (hover) | S | K:test_card_styles:85-120 | M:COMPACT-12 |
| CS8 the live preview, redrawn on style, font, skin | — | P | — | K:test_card_styles:319, :337 | M:COMPACT-13 |
| CS9 the preview's looters | — | **P ✗** (two addon literals, `settings/Editors.lua:271`, `:281`) | — | K:test_card_styles:328-329 (pins the literals) | M:COMPACT-13 (names them) |
| CS10 the preview's items with nothing worn | — | **P ✗** (item id 0 reaches the icon read and the hover) | — | K:test_card_styles:355 (pins the fallback's name) | — |
| CS11 the preview on WoW Forever | — | Retail n/a / **Forever P ✗** (Retail levels 626/640; `bonusRoll` reason) | — | — | — |

Depth note: no case paints **test mode's own** samples (every verdict, trade and ask state, your own
drops, the History outcomes) in each of the four styles; the styles are pinned on hand-built drops
only. A test-mode field a lighter style stopped reading would go unseen.

### The compact fit (both clients)

| Row | T | S | K | M |
|---|---|---|---|---|
| CF1 empty: least height, empty state | T (off, no session drops) | S:every#join (before the first loot step) | K:test_compact_fit:42 | M:COMPACT-14 |
| CF2 one card | — | S:`drop <kind>` | K:test_compact_fit:42 | M:COMPACT-14 |
| CF3 grows per burst, top edge fixed | — | S:every#loot | K:test_compact_fit:70 | M:COMPACT-14 |
| CF4 overflow: stops at the tallest, scrolls | T (39 drops) | S:raid#loot | K:test_compact_fit:42 | M:COMPACT-14 |
| CF5 every card style measured | T | S | K:test_compact_fit:53 | M:COMPACT-14 |
| CF6 Rolling now, headers, an open detail card | T (the test roll) | S:Forever#roll | K:test_compact_fit:53 (generic measure) | M:COMPACT-14 |
| CF7 the TEST / SIM strip in the chrome | T | S | **—** (no case fits with a strip showing) | — |
| CF8 test mode on fills to the tallest, off back to the least | T | n/a | **—** | — |
| CF9 a drag sets the tallest; Reset forgets | n/a (the player's drag) | n/a | K:test_compact_fit:141 | M:COMPACT-14 |
| CF10 History and Insights keep their height | T (History samples) | S | K:test_compact_fit:111 | M:COMPACT-14 |
| CF11 full layout and folded left alone | T | S | K:test_compact_fit:125 | M:COMPACT-14 |
| CF12 a fit in combat | n/a (test mode ends in combat) | n/a (refused in combat) | **—** | M:COMPACT-14 |
| CF13 the row off | T | S | K:test_compact_fit:174 | M:COMPACT-14 |

### The minimize (both clients)

| Row | T | S | K | M |
|---|---|---|---|---|
| MN1 the stock mark, its faces and words | T | S | K:test_window_fold:93, :102 | M:FEED-117 |
| MN2 folded in test mode: the TEST word | T | n/a | K:test_compact_chrome:132, test_window:216 | M:FEED-102 (signed off before MIN-DW's fold) |
| MN3 folded during a simulation: the SIM word | n/a | S:every | K:test_compact_chrome:144, test_window:228 | M:FEED-102 (before the fold) |
| MN4 `n new` counts drops while folded | — | S:every#loot | K:test_window_shell | M:FEED-117 |
| MN5 panels close with the fold | T (your sample's Offer panel) | S | K:test_window_fold:25 | M:FEED-117 |
| MN6 the state kept, size untouched | n/a (profile and geometry) | n/a | K:test_window_fold:41, :70 | M:FEED-118 |
| MN7 folds in combat | n/a | n/a | K:test_window_fold:80 | M:FEED-117 |

Depth note: MN2 and MN3's cases fold through `Window.SetMinimized`, now the fold's `Set`; no case
presses the stock mark itself in either mode, and no smoke row checks either word since MIN-DW
replaced the mark and the fold (FEED-117 and FEED-118 run in neither mode).

### Totals (39 rows)

| | Retail | WoW Forever |
|---|---|---|
| Covered by test mode, a scenario or verb, or the preview | 25 | 24 |
| Drawn, but wrongly against the standard (`✗`) | 2 (CS9, CS10) | 3 (CS9, CS10, CS11) |
| Headless cases only (`K`) | 6 (LS1–LS5, MN7) | 1 (MN7) |
| Not covered (`—`) | 2 (LS6, CF12) | 1 (CF12) |
| Not applicable | 4 (LS8, CS11, CF9, MN6) | 10 (LS1–LS8, CF9, MN6) |

Covered rows with a depth gap a fix list row closes: CS1–CS7 (test mode's samples unpinned per
style), CF7, CF8 (no case), MN2, MN3 (no case through the mark, no smoke since the fold).

### Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| The loot-spec reminder on an instance entry | **The join of `key`, `dungeon`, `raid`, `lfr` and `delve`** (Retail): each is an entry into a run. Today the simulation is silent by design (LS7). A seam answer for the loot spec lets the real `LS.OnSituationChanged` → `LS.Check` path run (fix list TS-3). `world` is no run and says nothing, as live. |
| The reminder held through combat | Why not: the simulator refuses to start in combat, and its entry is the join, which comes before the first simulated `pull`. Covered by K and SIT-9. |
| A key starting inside its dungeon says nothing more | `key`'s `runStart` step, once TS-3 lets the join remind (it moves `dungeon` → `mythicPlus`, run to run). |
| The compact window growing as drops arrive | Covered: every scenario's `loot` steps and `/dw sim drop`. |
| `n new` counting while folded | Covered: any `loot` step played while the window is folded. |

## 1.6 The standards check

Cited against `STANDARDS.md` v2.132.0 as fetched 2026-12-14, by heading (preview-mode has no numbered
subsections).

### preview-mode, the test mode

- **The marker on every display and layout** (anti-pattern #97). The window's strip, docked under the
  title bar (anti-pattern #118), and the title-bar word while folded: compliant in both layouts and
  both modes (K:test_compact_chrome:132-153, test_window:216-228). The fold moved to LibKa0s's Fold
  (MIN-DW) without changing which element shows; no smoke row has looked since (MN2, MN3: depth).
- **The card preview on the settings page** is a preview drawn in a page whose own caption says what it
  is (`P.CardPreview`'s explanation line), not a display placed on screen; it needs no strip.
- **MUST NOT hand an invented game-content id to the client (v2.129.0).** **Not compliant:** the card
  preview's fallback links carry item id `0` (`settings/Editors.lua:243-244`), which reach
  `WG.SetItem` (`modules/CompactGroup.lua:441`) and the item hover (`:272`, not removed by
  `CG.NewPreviewCard`). Fix list TS-2.
- Lifetime, refusals, the Master-controls row, the launcher entry, the skin picker: unchanged and
  compliant (2026-12-09's check; TS-5 of that bundle pinned the reset).

### preview-mode, the in-game simulator

- Built on LibKa0s-Sim-1.0, Compat routing through the seam with `Unwrapped()` asserted empty
  (`tests/test_sim_e2e.lua`), the step panel on every start route (anti-pattern #126) and pinned, the
  three surfaces on one handler with the Master-controls *Sim mode* row (anti-pattern #112): unchanged
  and compliant.
- **Nothing sent, no SavedVariables written.** The loot-spec reminder is a local `NS.Print`, never a
  send; letting a simulation say it (TS-3) adds no send and no write. TS-3 adds a seam provider and
  must keep `Unwrapped()` empty: a new `NS.Compat` member it needs (the class's spec ids) goes in a
  `core/Compat*.lua` file that loads before `core/SimSetup.lua`.
- The Sim document's host contract (H1–H10) at 9.3.13.7: H4 (no SavedVariables write) and H6 (sends
  through the guarded `ChatSender`) bind TS-3; nothing else moves.

### preview-mode, the sample characters

- Test mode and the simulator: rules 1 to 6 compliant (`tests/test_sample_names.lua`), the sample
  "you" since `d607593`.
- **The card preview: not compliant with rules 1 and 6** (anti-pattern #128). `Thrallgar` and
  `Lysaria` (`settings/Editors.lua:271`, `:281`) are named sample people in a preview, in the addon's
  own shipped code, not the library's, and not in the `Sample…`/`Mock…` shape. Rule 6 bound this addon
  at its LibKa0s v1.113.0 adoption (FB2-DW-01), long before DW-9. The suite's scan matches only
  `Sample…`/`Mock…` words, so it cannot see them. Fix list TS-1.

### preview-mode, *Kept current at every release*

- **Coverage.** Card style, the compact fit and the minimize are drawn by test mode and the
  simulator. **The loot-spec reminder is not, and the scenario list does not say why** (the silence is
  recorded only in `modules/LootSpec.lua`'s header and SIT-9). Fix list TS-3; the setting's row
  **SHOULD** name the scenario that shows it (`/dw sim start dungeon`), folded into TS-3.
- **Currency.** The card preview's fallback item levels are Retail's on WoW Forever, and its item id
  `0` exists on neither client (TS-2, TS-4).
- **Fidelity.** The card preview's legs carry the trade reason `bonusRoll`, a Retail-only loot source
  (`C.FEATURE_CLIENTS.bonusRollSim`), drawn on WoW Forever (TS-4). Every scenario plays to its end
  headless (`tests/test_sim_scenario.lua`, green at the baseline).

### Neighbors

- **slash-commands.** No new verb is proposed: TS-3 rides the existing scenario joins.
- **events-frames-taint.** No new send under either mode.
- **localization.** TS-3's `[sim]` prefix (if taken, see `03_FIX_LIST.md`'s calls) and the row's
  scenario mention go through `L`; the preview's names, once the library's, never do.
- **savedvariables.** The card preview's samples, test mode's stores and the simulator's answers stay
  session-only.
- **testing.** testing-§12 (a test that cannot fail): each proposed case names what turns it red.
  testing-§5: `docs/test-cases.md` and the badge are regenerated in Phase 2b if case counts move.
- **documentation.** `docs/test-sim/` is already registered in `docs/ARCHITECTURE.md`'s
  Documentation map (2026-12-09's TS rows); this bundle adds nothing to it.
