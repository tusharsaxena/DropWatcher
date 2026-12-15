# Test and sim mode re-look 2026-12-14: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), run on branch
`feat/2026-12-14-test-sim`. Read-only on addon code.

**Focus area:** the four features the 2026-12-13 issue batch added (merged 2026-12-14,
`37da89e`):

| Feature | Commit | Issue |
|---|---|---|
| The loot-spec reminder on entering an instance | `904ad3b` DW-7 | #7 |
| Card style (Detailed / Two / Three / Four lines) with a live preview | `d31948e` DW-9 | #9 |
| The compact view fits its drops | `b4f11c0` DW-23 | #23 |
| The main window minimizes through the stock mark and one LibKa0s Fold | `67b642a` MIN-DW | (standalone-windows v2.132.0) |

The inventory still covers the whole addon. Its base is the previous deep re-look,
`docs/test-sim/2026-12-09/` (frozen, read here as evidence): its groups A to H, client split and
secret-value notes still hold. This file records what changed since that bundle and adds the four
features in full. Since `ac62cc1` (the last commit of that bundle), two commits touched the test or
sim files: `d607593` (RV-DW: test mode and the simulator draw the sample "you", Sim minor 9) and
`06eae08` (RG: two functions brought under CCN 15, no behavior change).

**Inputs read.**

- The standard, fetched 2026-12-14: `STANDARDS.md` **v2.132.0** (2026-12-14), and from its Sections
  list `preview-mode`, `anti-patterns`, `options-ui`, `slash-commands`, `localization`, `testing`,
  `clients` and `standalone-windows`, saved to the session scratchpad and cited by heading.
- The Sim major's document at the vendored tag: LibKa0s **v1.133.0** (the root `CLAUDE.md`
  provenance line), `docs/api/Sim/version-9.3.13.7-docs.md` (`libs/LibKa0s/Sim.lua` minor 9), read
  with `git -C ../LibKa0s show v1.133.0:…`: *The host contract (H1–H10)*, the descriptor table and
  *Sample characters* (`Sim.Sample`, `Sim.SampleCrowd`, the sample "you").
- `docs/ARCHITECTURE.md` → `## Documented deviations`: no row touches test mode, the simulator, the
  card preview or the sample data.
- The newest release answer: `docs/automated-tests/20261210-233342/ANALYSIS.md` →
  `## Preview and simulation data`, **Refreshed** (2026-12-10). The newest deep re-look:
  `docs/test-sim/2026-12-09/`, all six rows landed; one carry-over deferred (C-1, below).
- Clients: `roster_clients.py DropWatcher` → **`retail+forever`**. The matrix has a Retail and a
  WoW Forever column for every source that can differ.

## 1.1 What the addon draws (the focus features)

The whole addon's surfaces, options and states are `2026-12-09/01_INVENTORY.md` 1.1 (67 rows a
client). The rows below are the four features, each walked through the state list.

### The loot-spec reminder (DW-7) — `modules/LootSpec.lua`

Surface: **one chat line** (`NS.Print`), no frame. Retail only: `C.FEATURE_CLIENTS.lootSpec =
{ "retail" }` (`core/Constants.lua:403`) gates the settings row and its default; on WoW Forever
`NS.Compat.PlayerSpecID` and `NS.Compat.LootSpecID` answer nil (`core/CompatClient.lua`).

| Row | State |
|---|---|
| LS1 | The line naming both specs: `Your loot specialization is %s, but you are playing %s.` (`LS.Message`) |
| LS2 | The plain line when the client names either spec not (`LS.Message`'s fallback) |
| LS3 | No line: the loot spec is 0 ("current spec") or your own spec (`LS.Decide`) |
| LS4 | Once per instance entry: SITUATION_CHANGED into a run from a key that is not one; a keystone starting inside its dungeon (run to run) says nothing more; a `/reload` inside is a new entry |
| LS5 | Combat: held while in combat, said on the RESTRICTION_CHANGED that ends it; leaving the run in combat drops it |
| LS6 | A secret, raised or missing client answer reads nil and never reminds (`safeNumber`, `plainNumber`) |
| LS7 | A running simulation reminds nothing (`LS.OnSituationChanged`: `NS.Sim:IsActive()` bail) |
| LS8 | The settings row: Drops › Situations › Loot specialization › Loot specialization reminder, off by default, Retail only |

Event-driven: **"entering a dungeon, raid, Mythic+ key or delve with another loot spec set prints one
line"**. It is the feature's only player-visible effect.

### Card style (DW-9) — `modules/CompactCards.lua`, `modules/CompactGroup.lua`, `modules/CompactHistory.lua`, `settings/Editors.lua`, `settings/PageEditors.lua`

Option: `window.cardStyle` ∈ `detailed`, `two`, `three`, `four` (`CC.STYLES`,
`modules/CompactCards.lua:381`), read on every Drops and History card (`modules/CompactGroup.lua:940`,
`CC.Styled`). Each value draws differently, so each is a row.

| Row | State |
|---|---|
| CS1–CS4 | A Drops card in Detailed, Two, Three and Four lines: someone else's drop in every verdict and Trade state, the action button (Ask, Offer, No action), the off-spec cyan (Retail) |
| CS5 | Your own drop's card (Offer, the countdown on Retail) in each style |
| CS6 | A History card in each style; on two lines its time folds into the outcome's tooltip |
| CS7 | The tooltips each lighter style folds Slot, Type, Them and time into |
| CS8 | The live preview on Window › Layout › Cards: two sample cards in the stored style, redrawn on a style, font or skin change; clicks do nothing (`P.CardPreview`, `CG.NewPreviewCard`) |
| CS9 | The preview's two looters (names, classes) |
| CS10 | The preview's two items when you wear a ring and legs (your own links and levels) and when you wear nothing in the slot (the fallback links, `settings/Editors.lua:243-244`) |
| CS11 | The preview on WoW Forever: its trade reason and its item levels |

### The compact fit (DW-23) — `modules/WindowCompact.lua`, `modules/Window.lua`

Option: `window.compactFit` (on by default) and `window.geometry.compact.fitMax` (a drag's height on
Drops, 220–900).

| Row | State |
|---|---|
| CF1 | Empty: no drops → COMPACT_MIN_H (220) and the empty state |
| CF2 | One card |
| CF3 | Typical: the window grows by each loot burst, from its top edge |
| CF4 | Overflow: stops at the tallest (900, or the dragged fitMax) and the cards scroll |
| CF5 | Each card style's cards measured, not counted |
| CF6 | The Rolling now section, the group headers and an open detail card counted |
| CF7 | The TEST or SIM strip in the chrome (the compact two-line strip changes its height with no show) |
| CF8 | Test mode turning on (fills to the tallest) and off (back to the least, the empty state) |
| CF9 | A corner drag on Drops sets the tallest; Reset position forgets it |
| CF10 | History and Insights keep the stored height; back on Drops it fits again |
| CF11 | The full layout and a minimized window are left alone; the expand fits again |
| CF12 | Loot arriving in combat resizes it (no secure child) |
| CF13 | The row off: Drops keeps its dragged size |

### The minimize (MIN-DW) — `modules/Window.lua`, `modules/WindowTitleBar.lua`

| Row | State |
|---|---|
| MN1 | The stock mark folds the window to its band and expands it; its two faces and the "Minimize window" / "Expand window" tooltips |
| MN2 | Folded in test mode: the strip goes with the body, the title-bar word (`TEST MODE`, `TEST` in compact) marks it |
| MN3 | Folded during a simulation: the `SIM` word marks it |
| MN4 | The `n new` counter counts drops that arrive while folded |
| MN5 | The Offer panel, the Edit message box and the menu close with the fold; the Rolls panel too |
| MN6 | The folded state kept in the profile; the saved size and point untouched |
| MN7 | It folds and expands in combat |

## 1.2 The inventory of test and sim data

Discovery ran both of the command's searches (the name pattern over tracked files outside `libs/`,
`tests/_kit/` and `docs/`, and the switch and builder grep). Nothing new by name since 2026-12-09.
The one new data set is found by code: **`settings/Editors.lua`'s `E.CardPreviewDrops`**, the card
preview's two sample drops, which no name pattern lists (it is named "Preview" only in a function).

### A. Test mode — unchanged since 2026-12-09, plus the sample "you"

`NS.SetTestMode` (`core/DropWatcher.lua`) is the one handler for `/dw test`, the Master-controls
*Test mode* row, the launcher entry and the skin picker's preview. It fills the session test feed
(`modules/TestData.lua` `TD.Placeholders`, 39 drops after the 2026-12-09 TS-3), one test roll
(`NS.Pending.AddTest`), and the History tab's 26 sample groups (`State.testHistory`); all
session-only, deterministic (fixed rows, crowd seed 1, the journal's order). It holds no state
words. Since `d607593`, the player's own looter draws as the library's sample "you"
(`NS.SampleYou`, `core/SimSetup.lua`), class and spec kept.

What test mode now shows of the focus features:

- **Card style:** the compact Drops and History tabs draw test mode's samples in whatever style is
  stored (`modules/CompactGroup.lua:940`; `modules/CompactHistory.lua` through `CC.Styled`), so all
  four styles are on screen by switching the row. COMPACT-12's steps start from `/dw test`.
- **Compact fit:** 39 drops overflow the window at every style, so test mode shows only the
  *overflow* state (CF4); turning it off shows the empty state (CF1) on a character with no session
  drops.
- **Minimize:** the title-bar word marks a folded window (MN2).
- **Loot-spec reminder:** nothing. Test mode draws frames; the reminder is a chat line on an
  instance-entry edge, which turning test mode on is not.

### B. The unlock preview

Not the preview here: Drop Watcher has an explicit test mode (preview-mode's exception does not
apply). Unchanged.

### C. The simulator — unchanged since 2026-12-09

`core/SimSetup.lua` wraps `NS.Compat` (its TOC slot after the seven `core/Compat*.lua` files, the
LOAD-BEARING header), `NS.Sim` is LibKa0s-Sim-1.0's session (`modules/Sim.lua`), the step panel is
pinned (`modules/SimPanel.lua`). Scenarios (`modules/SimScenario.lua:79-99`):

| Scenario | Retail | WoW Forever | Steps |
|---|---|---|---|
| `key` | yes | — (no keys) | runStart, (pull, kill) × 3, lockdownOn, runEnd, loot 2, lockdownOff |
| `dungeon` | yes | yes (with `roll` per boss) | (pull, lockdownOn, kill, loot 3, [roll], lockdownOff) × 3 |
| `raid` | yes | yes (with `roll`) | the same × 2, loot 5, sizes 9/12/15/19 |
| `lfr` | yes | — | the same × 2, loot 4 |
| `delve` | yes | — | × 1, loot 3 |
| `world` | yes | yes (with `roll`) | × 1, loot 3 |

The join (`NS.SimEvents.Join`, `modules/SimEvents.lua:318-320`) fires GROUP_ROSTER_UPDATE and
PLAYER_ENTERING_WORLD once the roster is drawn; the seam answers the scenario's situation, so the
addon's SITUATION_CHANGED moves into the scenario's key there. The nine host verbs
(`settings/SimVerbs.lua`): `pull`, `kill`, `loot [n] [player|me]`, `roll`, `trade`, `drop <kind>`,
`raid`, `ml`, `lockdown`.

What the simulator shows of the focus features:

- **Compact fit:** the growth (CF2 by `/dw sim drop`, CF3 by every loot step, CF4 by a raid's two
  five-drop bursts), the empty state before the first loot step (CF1), and the SIM strip in the chrome
  (CF7). COMPACT-14's steps use `/dw sim`.
- **Card style:** every simulated drop draws in the stored style.
- **Minimize:** the `SIM` word on the band (MN3), and loot steps played while folded drive the
  `n new` counter (MN4).
- **Loot-spec reminder:** **nothing, by design.** Every Retail scenario but `world` enters a run at
  its join, and `LS.OnSituationChanged` returns at `NS.Sim:IsActive()` (`modules/LootSpec.lua:88`),
  because the loot spec it would read is the real one. No provider answers `LootSpecID` or
  `PlayerSpecID` (`modules/SimWorld.lua`'s provider table names neither). SIT-9 checks the silence.

### D. One-shot previews and showcases

- **New: the card preview** (Window › Layout › Cards, DW-9). `E.CardPreviewDrops(now, equipped)`
  (`settings/Editors.lua:259-290`) builds two drops in test mode's shape (`test = true`, their own
  `testInspect` and `testGear`): a ring someone looted (upgrade for you, Likely tradeable) and plate
  legs (downgrade, not tradeable, reason `bonusRoll`). `P.CardPreview` paints them through
  `CG.NewPreviewCard` / `CG.PaintPreviewCard` (`modules/CompactGroup.lua:692-717`), the pane's own
  card with its clicks removed. Deterministic. When you wear a ring or legs, your own link and level
  stand in; otherwise the fallback links `|Hitem:0::…|h[Signet of the Hidden Door]|h` and
  `[Greaves of Quiet Water]` (`settings/Editors.lua:243-244`), at item levels 639 and 636 built from
  Retail constants (626, 640).
  - The card's item button is painted with `WG.SetItem(card.icon, drop.link, …)`
    (`modules/CompactGroup.lua:441`) and keeps its `WG.ItemHover` (`:272`); `NewPreviewCard` removes
    only the OnClick scripts (`:695-697`). The fallback link's item id `0` therefore reaches the
    client's icon read and, on hover, its hyperlink tooltip.
- The Messages page's template preview (unchanged; it reads the feed, else test mode's samples).
- The skin picker's preview turns on test mode (unchanged).
- `media/screenshots/showcase.json` and its slides (unchanged; drawn from test mode).

### E. Sample people

- Test mode and the simulator: the library's five (`Sim.Sample`), its crowd
  (`Sim.SampleCrowd(client, n, seed)`) and, since `d607593`, the sample "you" (`Sim.SampleYouAs`).
  Unchanged and compliant (`tests/test_sample_names.lua`).
- **New: the card preview's two looters are literals in the addon's shipped code:**
  `looter = { name = "Thrallgar", classFile = "WARRIOR" }` and
  `looter = { name = "Lysaria", classFile = "PALADIN" }` (`settings/Editors.lua:271`, `:281`). Neither
  comes from the library, neither follows the `Sample…`/`Mock…` shape, and `tests/test_sample_names.lua`
  cannot see them (its scan matches only `Sample…`/`Mock…` words). They are pinned by
  `tests/test_card_styles.lua:328-329` and named in COMPACT-13's steps.
- No real realm and no `Name-Realm` pair anywhere in the new data.

### F. Suites (the focus features)

| Suite | Cases | What touches test or sim |
|---|---|---|
| `tests/test_loot_spec.lua` | 9 | `a running simulation reminds nothing` (`:170`) stubs `NS.Sim.IsActive`; every other case feeds plain numbers through a stubbed client. No case feeds a secret answer. |
| `tests/test_card_styles.lua` | 16 | Hand-built drops for each style; three `card preview:` cases (`:319`, `:337`, `:347`) on `E.CardPreviewDrops`, which pin the two literal names and the fallback link's name. No case paints **test mode's** samples in a style. |
| `tests/test_compact_fit.lua` | 13 | Hand-built drops; no case turns test mode or a simulation on, none measures the chrome with a strip showing, none runs in combat. |
| `tests/test_window_fold.lua` | 9 | No test or sim state. |
| `tests/test_compact_chrome.lua` | (existing) | `:132-142` folds a compact window in test mode through `Window.SetMinimized` (now the fold) and asserts the `TEST` word; `:144-153` the `SIM` word. |
| `tests/test_window.lua` | (existing) | `:216-228` the full layout's `TEST MODE` and `SIM` words while minimized. |

Each focus case would go red if its feature's data stopped reaching the renderer; none is a case that
cannot fail.

### G. Smoke rows (the focus features)

| ID | Client | Runs test mode or the sim | Results |
|---|---|---|---|
| SIT-8 | Retail | no (real instance entry) | blank |
| SIT-9 | both | `/dw sim start dungeon` → **no** reminder line | blank |
| COMPACT-12 | both | `/dw test` | blank |
| COMPACT-13 | both | no (the settings page's preview; names Thrallgar and Lysaria) | blank |
| COMPACT-14 | both | `/dw sim` (or a real run) | blank |
| FEED-117, FEED-118 | both | no | blank |
| FEED-102 | both | the title words while minimized, test and sim (DW-10, before MIN-DW's fold) | signed off |

### H. Docs

`docs/scope.md`, `docs/slash-dispatch.md` (the `test` and `sim` rows), `docs/debug.md`, the README's
usage, `docs/testing.md`. None names the four features under test mode or the simulator. The
loot-spec row's tooltip (`locales/enUS_Settings.lua`) names no scenario.

## 1.4 The client split

| Feature | Retail | WoW Forever | Notes |
|---|---|---|---|
| Loot-spec reminder | yes | **n/a**: no loot specialization; the row is not registered | A sim answer must exist on Retail only |
| Card style, both tabs | yes | yes | Test mode's samples are per client already |
| Card preview | yes | yes | Its fallback levels are Retail's (626/640, `settings/Editors.lua:262-266`); its legs' trade reason is `bonusRoll`, a Retail-only loot source (`C.FEATURE_CLIENTS.bonusRollSim`) drawn as `Bonus roll loot can't be traded.` on Forever |
| Compact fit | yes | yes | |
| Minimize | yes | yes | |

Currency: the card preview's fallback names item id **0**, which no client holds (drawn as a blank or
question-mark icon and an empty hover on both clients). Test mode's and the simulator's items come
from the journal or your own gear (unchanged, checked 2026-12-09). The loot-spec reminder names no
game content in data (the spec names are the client's own `SpecName` answers).

## 1.5 Secret values and combat

- **Loot-spec reminder.** `GetSpecialization`, `GetSpecializationInfo` and `GetLootSpecialization`
  are read through `safeNumber` → `plainNumber` (`core/CompatClient.lua`), so a secret answer is nil.
  The read happens in `LS.Check`, which returns early while `NS.Restrictions.InCombat()`; the held
  reminder is said on the combat-ending RESTRICTION_CHANGED. **No case drives the reads with a
  secret** (`tests/test_loot_spec.lua:44-60` feeds plain numbers and a raise). The combat hold is
  covered by `test_loot_spec.lua:146` and `:159` (booleans, which a secret cannot reach here) and by
  SIT-9. A scenario cannot play the hold: the simulator refuses to start in combat and its join, the
  entry, comes before the first `pull`.
- **Compact fit.** The heights are the addon's own frame's, never secret; the frame has no secure
  child, so it resizes in combat. **No case runs a fit with combat answered true**; COMPACT-14 checks
  it in game.
- **Minimize.** `test_window_fold.lua:80` folds and expands in combat.
- **Card style.** The verdicts, levels and trade states are the engine's computed values, never a
  raw secret; nothing new.
- Test mode ends on combat start and refuses in it; a simulation refuses in combat (both unchanged,
  `2026-12-09/01_INVENTORY.md` 1.5).

## 1.7 The baseline

Run 2026-12-14 on `feat/2026-12-14-test-sim` at `37da89e`, output in the session scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` (Retail) | 2722 passed, 0 failed, 6 skipped |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 2610 passed, 0 failed, 113 skipped |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 275 files |
| `python3 -m pytest -q tools/seeds` | 14 passed |

Green: Phase 2b may run over it.
