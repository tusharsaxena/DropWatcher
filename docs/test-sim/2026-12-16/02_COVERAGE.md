# Test and sim mode re-look 2026-12-16: coverage

The matrix for the changes since the 2026-12-14 bundle (`01_INVENTORY.md` 1.1), and the standards
check against `STANDARDS.md` v2.134.0. The addon's other rows are already covered or not applicable:
67 rows a client in `docs/test-sim/2026-12-09/02_COVERAGE.md` and 39 for the 2026-12-13 batch in
`docs/test-sim/2026-12-14/02_COVERAGE.md`. All of those bundles' rows landed, and nothing since has
moved a row out of coverage.

## 1.3 The coverage matrix

Marks as the command defines them: `T` test mode, `S:<scenario>#<step>` a scenario step or a host
verb through the real engine, `K:<file>:<line>` a headless case, `M:<ID>` a smoke row, `—` not
covered, `n/a` cannot apply (reason given). `✗` marks a source that draws the row **wrongly**
against the standard (a finding in 1.6). Every row applies to both clients alike (`01_INVENTORY.md`
1.4), so one value stands for Retail and WoW Forever.

### The fade (FF-2)

| Row | T | S | K | M |
|---|---|---|---|---|
| FD1 the window test mode opens fades in; off, it fades out | T | n/a | **—** (`test_window_fade` never turns test mode on; `test_window:246` at the instant fade) | **—** (FADE-2 opens it with `/dw show`) |
| FD2 test mode off and on inside the fade-out reverses it | T | n/a | **—** | **—** |
| FD3 combat ends test mode: the window goes, no half-faded frame | n/a (test mode ends in combat) | n/a (refused in combat) | K:test_window:235 (instant fade only) | **—** |
| FD4 test mode's stand-ins and side cards fade | T | n/a | K:test_roll_popup:651 | M:FADE-7 |
| FD5 the Offer panel and Edit message box in test mode | T | n/a | K:test_offer_panel:649 | M:FADE-5 |
| FD6 the Rolls panel on a sample or simulated roll | T (the test roll) | S:Forever#roll, `roll` | K:test_rolls_panel:1280 | M:FADE-6 |
| FD7 the window a scenario's join opens fades in | n/a | S:every#join | **—** | **—** |
| FD8 a simulated roll's stand-in and side card fade in, and out on its cancel or the stop | n/a | S:`roll`, Forever#roll | **—** (`test_roll_popup:445`, `test_sim_events:713` at the instant fade) | **—** (FADE-7 is test mode's) |
| FD9 the Simulation step panel fades | n/a | S (every start) | the library's own suite | M:FADE-8 |
| FD10 the fade rows and the Master opacity as the resting alpha | n/a (settings rows; test mode draws over them) | n/a | K:test_window_fade:37, :65, :163 | M:FADE-1..4 |

### The folded mode word (FF-3, R8-DW1)

| Row | T | S | K | M |
|---|---|---|---|---|
| FM1 folded in test mode: `TEST MODE`, amber, `n new` after it | T | n/a | K:test_window_shell:104-120, test_window_fold:155 | M:FADE-10 |
| FM2 folded in a simulation: `SIM`, cyan | n/a | S:every | K:test_window_fold:177, test_skin_chrome:136 | M:FADE-10 |
| FM3 the title's face and size | T | S | K:test_window_shell | M:FADE-11 |
| FM4 a skin switch while folded recolors it | T | S | K:test_skin_chrome:115, :136 | M:FADE-10, FADE-11 |
| FM5 compact: `TEST` / `SIM`, centered, clear of the controls | T | S | K:test_compact_chrome:135, :267 | M:FADE-10, FADE-11 |
| FM6 a load with no LibKa0s-Widgets: the mode marked in the title | **T ✗** (test data drawn with no marker, expanded or minimized) | **S ✗** (simulated data drawn with no marker) | K:test_window:200 (**pins the missing marker**) | n/a (no in-game route to a load without the vendored library) |
| FM7 expand, or the mode's end: the word goes, the strip is back | T | S | K:test_window_fold:155, test_sim_scenario:592-605 | M:FADE-10, FEED-119 |

### The compact fit's ceiling (DW-FIT)

| Row | T | S | K | M |
|---|---|---|---|---|
| CF14 test mode fills to the stored height (560 after Reset), never 900 | T | n/a | K:test_compact_fit:165, :263 | M:COMPACT-16, COMPACT-17 |
| CF15 a simulation grows to the same height | n/a | S:every#loot | K:test_compact_fit:284 | M:COMPACT-16 |

### The grip while locked (R8B-GRIP)

| Row | T | S | K | M |
|---|---|---|---|---|
| GL1 locked: the grip hidden, an expand leaves it hidden, every route re-syncs | n/a (the lock is the player's; neither mode sets it) | n/a | K:test_window_grip_lock (7 cases) | M:STATE-16 |
| GL2 the window test mode or a simulation opens follows the stored lock | T | S | K:test_window_grip_lock | M:STATE-16 |

### Totals (21 rows, the same on each client)

| | Retail | WoW Forever |
|---|---|---|
| Covered by test mode or a scenario | 18 | 18 |
| Drawn, but wrongly against the standard (`✗`) | 1 (FM6) | 1 (FM6) |
| Headless cases only (`K`) | 1 (FD3) | 1 (FD3) |
| Not covered (`—`) | 0 | 0 |
| Not applicable | 1 (GL1) | 1 (GL1) |

The 18 covered rows are FD1, FD2, FD4–FD10, FM1–FM5, FM7, CF14, CF15 and GL2. FD10 is counted as
covered because test mode and the simulator draw over the rows it sets. Some covered rows have a
depth gap that a fix-list row closes:

- FD1, FD2 and FD7 have no case under the live fade and no smoke row.
- FD8 has no case under the live fade, and no smoke row covers the simulator.
- FD3 has no case under the live fade and no smoke row.

### Event-driven features with no scenario step

None is new. The fade, the folded word, the fit's ceiling and the grip each change how an existing
show, hide, fold or resize draws, and each existing step already plays them:

| Feature | Step, or why not |
|---|---|
| A window opened by a simulation fades in | Every scenario's join (FD7) |
| A simulated roll's stand-in fades in and out | `/dw sim roll`; each WoW Forever scenario's `roll` step (FD8) |
| `SIM` on a folded band | Any step played while folded (FM2) |
| The fit stopping at the window's height | `raid`'s two five-drop bursts (CF15) |
| The grip hiding on lock | Why not: the lock is the player's act, never a game event, and neither mode moves it. Covered by K and STATE-16 |

## 1.6 The standards check

Cited against `STANDARDS.md` v2.134.0 as fetched 2026-12-16. Sections with numbered subsections are
cited `filename-§N`; preview-mode and standalone-windows are cited by heading.

### preview-mode, the test mode

- ***A display fades in and out*** (MUST from the re-vendor of LibKa0s v1.134.0, which FF-1 is).
  **Compliant.** Every show and hide that test mode or a simulation makes goes through the fader:
  - the window, through `Window.UpdateVisibility` (`modules/Window.lua:864`, `:872`);
  - the stand-ins (`modules/RollPopup.lua:461`, `:464`, `:611`, `:661`);
  - the Offer panel, the Rolls panel and the Edit message box (`01_INVENTORY.md` FD5, FD6).

  The toggles read the logical state (`Window.IsShown` `:920`, `OP.IsShown`, `RP.IsShown`).
- ***A minimized window keeps a marker, and from LibKa0s v1.134.0 the marker is the fold's own.***
  **Compliant.** The window's `W.Fold` carries `spec.marker`, whose `mode` is `TB.ModeKind`, whose
  `word` is `TB.FoldWord` and whose `strips` are the test and sim strips (`modules/Window.lua`,
  `foldMarker`). No hand-built word remains on the folding path. The fold calls `RefreshMarker`
  from its `lay`, which `Window.Refresh` reaches through `fold:Apply()` on every pass
  (`modules/Window.lua:595`; `libs/LibKa0s/WidgetsHeader.lua:745`). So a mode change, which always
  refreshes the window, re-reads the mode. The word's colors are `strip.test` and `strip.sim` at full
  alpha (K:test_skin_chrome:115, :136).
- ***One marker per mode on screen*** (SHOULD NOT). **Compliant.** Expanded, the strip shows and no
  word does. Folded, the word shows and the strips are hidden (K:test_window:100).
- ***The marker … in every layout in which the placeholder data is visible***, and *One marker per
  mode*'s sentence that "the header word, or a badge, remains the marker in any state that hides the
  strip but still shows the display, a minimized window **or a load with no Widgets library**".
  **Not compliant since FF-3 (`accc5bc`), anti-pattern #97.** With LibKa0s-Widgets-1.0 absent,
  three things are missing:
  - `NS.MakeTestStrip` answers nil (`core/WidgetsSetup.lua:129`), so there is no strip;
  - `fold` is nil (`modules/Window.lua:594-602`'s hand lay), so there is no fold marker;
  - FF-3 deleted the hand-built `f.testText` / `f.simText`, which used to show `(min or not
    f.banner)`, so there is no title word.

  Test mode's 39 sample drops and a simulation's drops then draw unmarked, expanded and minimized.
  FF-3's commit note recorded this as a decision without the owner, and `tests/test_window.lua:200`
  pins it. The fold rule does not forbid a fix: *a window that folds with logic of its own … keeps
  its own word*, which is exactly the no-fold path. Fix list TS-1.
- Lifetime, refusals, the Master-controls row, the launcher entry and the skin picker are unchanged
  and compliant (2026-12-09's check). *A test mode is not cleared by re-locking*: test mode is not
  tied to the lock, and R8B-GRIP does not change that (GL2).
- ***MUST NOT hand an invented game-content id to the client.*** Compliant since 2026-12-14's TS-2.
  Nothing new names content.

### preview-mode, the in-game simulator

- Built on LibKa0s-Sim-1.0. Compat routing through the seam with `Unwrapped()` asserted empty
  (`tests/test_sim_e2e.lua`). The refusals, the step panel on every start route (anti-pattern #126)
  and pinned, and the three surfaces on one handler with the Master-controls *Sim mode* row
  (anti-pattern #112). All unchanged and compliant.
- **The step panel fades** through the library (Sim 9.3.13.8, `LK-FADE`). The Sim document's
  *What changed at this version* says the host passes nothing for this. `NS.IsSimMode`
  (`core/DropWatcher.lua:232`) reads `IsPanelShown`, which is logical from v1.134.0 (FF-1's commit
  note). Compliant.
- The host contract H1–H10: no change moves a host duty. The fade sends nothing and writes no
  SavedVariables.

### preview-mode, the sample characters

Unchanged since 2026-12-14. Rules 1 to 6 are compliant (`tests/test_sample_names.lua` green at the
baseline).

### preview-mode, *Kept current at every release*

- **Coverage.** Test mode and the simulator draw every change since 2.0.0-release. The 2026-12-13
  batch was brought in by 2026-12-14's ten rows. The fade, the folded word, the fit's ceiling and the
  grip are drawn by the existing data (the matrix above). The one exception is FM6, a layout in
  which the marker is missing. No new configurable look goes undrawn: General › Window's fade rows
  act on every surface either mode shows.
- **Currency.** Nothing new names game content. The data are unchanged since 2026-12-14's check
  against the TOC's interface numbers.
- **Fidelity.** No test-mode field, step or verb reads a removed member. `git grep` finds no
  remaining reader of `f.testText`, `f.simText`, `TB.TEST_TOKEN` or `TB.SIM_TOKEN` outside the frozen
  docs. `tests/test_rolls_panel.lua:512`'s `assertNil(p.testText)` reads the Rolls panel's own field,
  not the window's. Every scenario plays to its end headless (`tests/test_sim_scenario.lua`, green).

### standalone-windows, *Fading in and out* and *Locking*

- ***A toggle reads the logical state*** (MUST). Compliant for every routed toggle, test mode's
  included: `Window.OnTestModeChanged` → `Window.UpdateVisibility` reads `NS.FadeShown`.
- ***Testing*** (SHOULD): "Each toggle the addon routes SHOULD carry one case under
  `W.FadeMode("live")` … that presses it twice inside a fade-out and finds the window shown." The
  window's `/dw toggle` (K:test_window_fade:104), the Offer panel, the Rolls panel and test mode's
  stand-in each have one. **Test mode's own toggle, which opens and closes the window, has none
  (FD1, FD2), and neither does the simulator's stand-in (FD8).** Fix list TS-2, TS-3.
- ***Locking*** (MUST from LibKa0s v1.135.0). Compliant: R8B-GRIP's `isLocked`, `grip:Sync()` on
  every lock route, the verification case (`tests/test_window_grip_lock.lua`) and the smoke row
  (STATE-16). Neither mode touches the lock.

### Neighbors

- **slash-commands.** No verb is added or changed. `/dw test` and `/dw sim …` are unchanged.
- **events-frames-taint.** No send under either mode. A fade-out in combat runs only on frames with
  no secure child (`01_INVENTORY.md` 1.5).
- **localization.** TS-1's fallback word reuses the existing `TEST MODE`, `TEST` and `SIM` words
  (`NS.CompactChrome.ModeWord`). No new key, and no name passes through `L`.
- **savedvariables.** The fade's stores are the library's session state. The three fade rows are
  profile settings, never written by either mode.
- **testing.** testing-§12 (a test that cannot fail): each proposed case names what turns it red.
  `tests/test_window.lua:200` today asserts a state the standard rules out, and TS-1 re-pins it.
  testing-§5: `docs/test-cases.md` and the badge are regenerated in Phase 2b when case counts move.
- **documentation.** `docs/test-sim/` is already registered in `docs/ARCHITECTURE.md`'s
  Documentation map as a directory. This bundle adds nothing to it.
