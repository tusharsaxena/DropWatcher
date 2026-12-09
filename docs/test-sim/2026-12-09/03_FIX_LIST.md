# Test and sim mode re-look 2026-12-09: fix list

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. One row per gap in `02_COVERAGE.md`, ranked. No
addon code has changed; Phase 2b runs only on approval. IDs are stable from here on.

## Coverage now

67 rows on each client. **Retail:** 51 covered by test mode, a scenario or a preview, 9 by headless
cases only, 4 gaps, 3 not applicable. **WoW Forever:** 46 covered, 2 headless only, 4 gaps, 15 not
applicable (the Retail-only features). Test mode's three data sets (35 session drops, one open roll,
26 History groups) reach every verdict, trade, inspect, ask, candidate and History state the window
draws, and the simulator's six Retail and three Forever scenarios plus nine host verbs drive the rest
through the real engine. Both pass the standard's sample-character rules in full. The gaps are two
missing simulation markers, four item kinds neither mode makes, and one lifetime rule no case pins.

## The fix list

| ID | Priority | Closes | Kind | Files | Characterization test (red without the fix) | Smoke owed | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **P1** | F3 | standard (preview-mode, *Where the strip sits* and *The in-game simulator*; anti-pattern #97) | `modules/Toast.lua`, `locales/enUS.lua`, `tests/test_toast.lua` | `toast: a simulated drop's toast carries the cyan SIM strip, never the amber one`: start a session (`T.simBare`), add a qualifying drop with `sim = true`, assert the shown toast's `simStrip` is shown and its `testStrip` hidden, and that the stack gap grows by the strip's height while a session runs. Red under: `f.simStrip` never built (today's `modules/Toast.lua:390`, `:497`) | new TOAST-10 (both): `/dw sim start raid`, play to the first loot step → each upgrade's toast carries the cyan SIM strip on its top edge, outside it, flipping under it near the screen's top; no toast covers the strip of the one beside it. Result blank | both |
| TS-2 | **P1** | E5 | standard (preview-mode, *The in-game simulator*, the marker bullet; anti-pattern #97) | `modules/SimPanel.lua` (`F.close = false`), `tests/test_sim_panel.lua`, `tests/test_sim_checkbox.lua`, `docs/slash-dispatch.md`, `docs/debug.md` if it names the close mark | `sim panel: the step panel is pinned, so a running session is never unmarked`: assert `NS.SimPanel.FIELDS.close == false`, then show the panel and assert it has no close mark and is not on `UISpecialFrames`; `/dw sim` (the toggle), the Sim mode box and the stop still hide it. Red under: `close` absent (today's `modules/SimPanel.lua:125-136`, the library's default `true`) | new SIM-28 (both): start a session, close the window → the step panel stays, with no close mark, and Escape leaves it up; untick Sim mode → the session stops and the panel goes. SIM-10, SIM-16, SIM-20 and SIM-27 are re-read: any whose steps press the panel's close mark or Escape has its Result cleared | both |
| TS-3 | P2 | A8 | data | `modules/TestData.lua` (four rows on the sixth boss, `stampKind` taught the non-collectible kinds), `tests/test_test_mode_data.lua`, `tests/test_test_mode.lua`, `docs/scope.md:118-120`, `README.md:75` | `test mode data: the sixth boss drops a lockbox, a container, a reagent and a catch-all item, each feed-only with its kind word`: each sample's facts carry the `category`, its Me is the kind word and not a verdict, it has no Ask, Offer or glow. Red under: no such row | new STATE-13 (both): `/dw test` → the sixth boss also shows `Lockbox`, `Container`, `Reagent` and `Item` rows, each with no Ask and no glow; a kind the pool lacks is drawn on another item, named for its kind. Result blank | both |
| TS-4 | P3 | the Sim host contract's H4 test (no matrix cell: `01_INVENTORY.md` 1.2 F) | suite-only (standard: preview-mode, *The in-game simulator*, the MUST NOT on SavedVariables) | `tests/test_sim_scenario.lua` | `sim e2e: a whole session leaves DropWatcherDB and DropWatcherPerfDB byte-identical`: serialize both saved tables (sorted keys) before `sim start key` (Retail) / `dungeon` (Forever), play every step, a `trade`, a `roll`, stop, and compare. Red under: any write a simulated event reaches (`modules/History.lua` writing `H.Store()` in place of the session log is the known one). If it goes red today, the write is reported as a new P1 before anything else lands | none (headless) | both |
| TS-5 | P3 | M10 | suite-only | `tests/test_test_mode.lua` | `test mode: Reset all settings ends it; the picker's preview is the only test mode after`: turn test mode on, run `RestoreAllDefaults`, assert the test feed was cleared through `TM.Clear` and that `HideSkinPicker()` leaves test mode off. Red under: `state.testMode` dropped from the reset walk | none (PANEL-3 covers the reset in game) | both |
| TS-6 | P3 | the "why not" list under the matrix | doc | `docs/slash-dispatch.md` (the `sim` row), `docs/scope.md` | none: a doc line. The scenario list says why `trade`, `roll` (on Retail), `raid`, `ml` and `drop` are verbs and not steps, and why no scenario plays a follower dungeon, a scenario, PvP or a looter leaving | none | both |

### Evidence

- **TS-1.** A simulated upgrade is toasted like a live one: `Toast.Consider` queues any qualifying
  record (`modules/Toast.lua:589-599`), and `tests/test_sim_scenario.lua:748-749` presses a prompt
  toast in the middle of a raid session. The toast builds one strip, the amber one, and shows it for
  `rec.test` alone (`modules/Toast.lua:390`, `:497`); no line of `modules/Toast.lua` reads `rec.sim`.
  The window, the Offer panel, the Rolls panel and the roll popup's stand-in each carry the cyan strip
  (`modules/Window.lua:383-386`, `modules/OfferPanel.lua:267`, `modules/RollsPanel.lua:502`,
  `modules/RollPopup.lua:431`). The toast is a HUD display by its own header (`modules/Toast.lua:86-88`).
- **TS-2.** `NS.SimPanel.FIELDS` sets `title`, `stepLabel`, `stepTip`, `startTip`, `stopTip`,
  `anchorTo`, `check` and `onShown`, never `close` (`modules/SimPanel.lua:125-136`,
  `modules/Sim.lua:285`), so the library's default `true` gives the panel a close mark and puts it on
  `UISpecialFrames`. A session runs with the window hidden (`tests/test_sim_checkbox.lua:140`) and
  with its panel closed (`core/DropWatcher.lua:228`), and the window's strip is the only other mark.
  `d.panel.close` arrived in Sim minor 7, LibKa0s v1.129.0, the vendored tag; its Sim document names
  this exact rule as its reason (*What changed at this version: `d.panel.close` passes through*).
- **TS-3.** `C.CATEGORIES` carries `lockbox`, `container`, `reagent` and `other`
  (`core/Constants.lua:366-367`); test mode's sixth boss draws six kinds (`modules/TestData.lua:868-880`);
  `/dw sim drop` knows seven words, none of these four (`settings/SimVerbs.lua:46-48`), and the burst's
  extras come from the journal, which lists such items rarely if ever (`modules/SimEvents.lua:221-235`).
  `docs/scope.md:118-120` says the two "produce every kind", which is true only of the six.

## Side findings

None. Nothing seen along the way is a render bug or an unrelated defect.

## Upstream items

- **The Sim document's host contract still calls the simulator slash-only.** `docs/api/Sim/version-7.3.12.5-docs.md`
  at LibKa0s v1.129.0, *The host contract (H1–H10)*: H7 reads "**Slash-only** (C.11): no launcher
  entry and no key binding", the ruling list repeats "the simulator has no launcher entry", and H8
  names the marker as "the title or a `W.TestStrip` label, plus the footer". The standard has required
  the launcher's *Sim mode* entry and the Master-controls checkbox since v2.99.0 (preview-mode, *The
  in-game simulator*, the three-surfaces bullet; launcher-§2) and the docked strip since v2.110.0. A
  library documentation gap, recorded in the run's gaps file; nothing local changes.

## Deferred carry-overs

- **C-1. The curated kind samples ship empty.** `NS.SimPool.COLLECTIBLE_SAMPLES`
  (`modules/SimPool.lua:144-145`) holds no id until each is checked in the client (COLL-8), so a kind
  the journal lacks, and every kind on WoW Forever (whose pool is your own gear), is drawn on a gear
  item standing in for it. Recorded in `docs/known-limitations.md:237-241`; it waits on in-game ids,
  not on this command. No earlier `docs/test-sim/` bundle or release answer deferred anything else.

## Trade-offs

- **One data set against many states.** Kept: test mode has no state words, and its one default view
  already shows every state at once under View All. TS-3 adds four rows to the sixth boss rather than
  a `/dw test kinds` word, because the boss that shows the item kinds is where a player looks for
  them and the session grows from 35 to 39 drops, still one scroll of the table.
- **Overflow without noise.** The session's 35 drops overflow the window at its default size and font;
  39 still read at the largest font because rows scroll. Tuned to the default size.
- **Determinism.** Test mode is deterministic (fixed rows, crowd seed 1, the journal's order). The
  simulator seeds each start from the clock (`modules/SimScenario.lua:256`), so each run draws a new
  group. Kept: the simulator's value is a different group each time, and its smoke rows check
  behavior, not exact names. No row proposes a seed word.
- **A scenario against a suite case.** No new scenario: every gap is a marker, a data row or a case.
  The verb-only features stay verbs, explained by TS-6.
- **Per-client scenarios.** Each Retail-only scenario is absent from Forever's list, so none errors
  there; nothing to change.
- **Test churn.** TS-3 moves the session's count (35 → 39) in `test_test_mode_data: the session drops
  what such groups see`, `test_test_mode: test mode draws every sample …` and the header comment of
  `modules/TestData.lua`, and the sixth boss's kind list in `the sixth boss drops every item kind`.
  TS-2 changes any `test_sim_panel` or `test_sim_checkbox` case that closes the panel through its
  mark or Escape. TS-1 moves the toast's stack-gap case in `test_toast`. TS-4, TS-5 and TS-6 move
  nothing existing.

## Open decisions

The run lead decides on the owner's behalf. Each with Claude's recommendation:

1. **TS-2's shape.** (a) Pin the panel, `close = false`, as the library and the standard both name
   (**recommended**): the cost is that an idle panel closes through `/dw sim`, the Sim mode box or
   the launcher rather than its own mark or Escape. (b) Keep the mark, and stop the session when the
   panel closes while the window is hidden: host code the library does not describe, and a click that
   ends a session without saying so.
2. **TS-3 now or later.** Take it now, as test-mode data only (**recommended**). `/dw sim drop` is left
   as it is: COLL-8, signed off, expects `drop reagent` to print the usage, and the verb could draw
   nothing of these kinds until C-1's curated ids exist.
3. **TS-1's strip text.** `SIM: a simulated drop. Nothing is sent; /dw sim stop ends it.`
   (**recommended**: the toast's TEST text, `modules/Toast.lua:390`, in the simulation's words).
4. **The P3 rows.** Take TS-4, TS-5 and TS-6 now (**recommended**): each is small, and TS-4 is the
   only proof behind the started line's "your saved history is not touched".
