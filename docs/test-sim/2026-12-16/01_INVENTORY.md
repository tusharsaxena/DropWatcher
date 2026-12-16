# Test and sim mode re-look 2026-12-16: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), run on branch
`feat/2026-12-16-pre-release` at `4bf07ea`. Read-only on addon code.

**Why now.** The owner asked on 2026-12-16 to "update test/sim mode data (we'll be releasing changes
soon) for all addons that support it". The release carries everything on `master` since the tag
`2.0.0-release`: 35 commits (`git log 2.0.0-release..HEAD`). They fall into two groups.

1. **The 2026-12-13 issue batch** (merged `37da89e`, 2026-12-14): the loot-spec reminder (DW-7,
   #7), Card style with its live preview (DW-9, #9), the compact fit (DW-23, #23) and the minimize
   through the stock mark and one LibKa0s Fold (MIN-DW), plus the sample "you" (`d607593`). The
   previous deep re-look, `docs/test-sim/2026-12-14/` (frozen), covered these four in full. All ten
   of its rows landed (TS-1 to TS-10, `87f9fe3` to `9b2a0d9`, merged `4587bac`), and their smoke rows
   were owner-marked passed on 2026-12-16 (`cf9aca6`). This bundle does not reopen them.
2. **What landed after that bundle**, and what this re-look adds:

| Change | Commit | Player-visible effect |
|---|---|---|
| The compact fit's ceiling | `26cc006` DW-FIT | With no drag on Drops, the fit grows no taller than the window's stored height (else 560), never 900 |
| The fade (LibKa0s#98) | `92dee3d` FF-2 (re-vendor `2a9a2df` FF-1, LibKa0s v1.134.0) | General › Window's three fade rows. The main window, the Offer panel, the Rolls panel, the Edit message box, the roll popup's side cards and the test-mode and simulator stand-in popups fade in and out. The library's windows (the debug console, the copy window, the Simulation step panel) fade with them |
| The folded mode word becomes the fold's marker | `accc5bc` FF-3 | `TEST MODE` / `TEST` / `SIM` on a minimized window is drawn by the library's `W.Fold` (`spec.marker`), in the strip's amber or cyan (TEST MODE was red). The hand-built `f.testText` / `f.simText` are gone |
| The folded word in the title's font and size | `1525e14` R8-DW1 | The word is no larger than the `Drop Watcher` title |
| The grip hides while locked | `6bddef0` R8B-GRIP (re-vendor `ca08a16` R8B-RV1, LibKa0s v1.135.0) | The main window's resize grip is gone while locked, and stays gone on an expand while locked |

The inventory still covers the whole addon. Its base is the two earlier deep re-looks,
`docs/test-sim/2026-12-09/` and `docs/test-sim/2026-12-14/` (both frozen, read here as evidence).
Their groups A to H, client split and secret-value notes still hold except where this file says
otherwise.

**Inputs read.**

- The standard, fetched 2026-12-16 from raw GitHub: `STANDARDS.md` **v2.134.0** (2026-12-16). From
  its Sections list: `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`,
  `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`,
  `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`,
  `automated-tests`, `documentation` and `anti-patterns`. Saved to the session scratchpad and cited
  by heading.
- The Sim major's document at the vendored tag: LibKa0s **v1.135.0** (the root `CLAUDE.md`
  provenance line), `docs/api/Sim/version-9.3.13.8-docs.md` (`libs/LibKa0s/Sim.lua` minor 9), read
  with `git -C ../LibKa0s show v1.135.0:…`. Its one change since 9.3.13.7 is *the step panel fades*
  (`LK-FADE`, LibKa0s#98), which the library does by itself. *The host contract (H1–H10)*, the
  descriptor table and *Sample characters* are unchanged.
- `docs/ARCHITECTURE.md` → `## Documented deviations`: no row touches test mode, the simulator,
  the fade, the fold's marker or a load with no LibKa0s-Widgets.
- The newest release answer: `docs/automated-tests/20261210-233342/ANALYSIS.md` →
  `## Preview and simulation data`, **Refreshed** (2026-12-10). No release has run since. The newest
  deep re-look: `docs/test-sim/2026-12-14/`, all rows landed, one carry-over deferred (C-1, below).
- Clients: `roster_clients.py DropWatcher` → **`retail+forever`**.

## 1.1 What the addon draws (the changes since the 2026-12-14 bundle)

The whole addon's surfaces, options and states are `2026-12-09/01_INVENTORY.md` 1.1 (67 rows a
client) and `2026-12-14/01_INVENTORY.md` 1.1 (39 rows for the 2026-12-13 batch). The rows below are
the changes since then. Each is walked through the state list, and each row applies to both clients.

### The fade (FF-2) — `core/WidgetsSetup.lua` (`NS.Fader`, `NS.FadeShow`, `NS.FadeHide`, `NS.FadeShown`), `modules/Window.lua`, `modules/OfferPanel.lua`, `modules/RollsPanel.lua`, `modules/DetailCard.lua`, `modules/RollPopup.lua`, `settings/Panel.lua`

| Row | State |
|---|---|
| FD1 | The main window opened by **test mode** (`Window.OnTestModeChanged`, `modules/Window.lua:926`, `openedByTestMode`) fades in through `Window.UpdateVisibility`'s `NS.FadeShow` (`:864`). With test mode off it fades out (`:872`), logically hidden from the start of the fade |
| FD2 | Test mode turned off and on again inside that fade-out: the fade reverses and the window stays |
| FD3 | Combat start ends test mode (`core/DropWatcher.lua`'s OnCombatStart branch), and the window test mode opened goes. Every fade-out under way finishes at combat start (the library's rule). The window holds no secure child |
| FD4 | Test mode's stand-in popups and their side cards fade in, and fade out when test mode goes off (`modules/RollPopup.lua:461`, `:464`) |
| FD5 | Test mode's own-drop Offer panel and its Edit message box fade (`modules/OfferPanel.lua:489`, `:498`; `modules/DetailCard.lua:803`) |
| FD6 | The Rolls panel on test mode's sample roll or a simulated roll fades (`modules/RollsPanel.lua:798`) |
| FD7 | The window a scenario opens at its pool-ready join (`modules/SimScenario.lua:221`, `NS.ShowWindow`) fades in |
| FD8 | A **simulated** roll's stand-in popup and side card (`RP.OnStartRoll` → `showStandIn` under `NS.Sim:IsDelivering()`, `modules/RollPopup.lua:600`) fade in, and fade out on its CANCEL_LOOT_ROLL (`:611`) or at the stop |
| FD9 | The Simulation step panel fades in and out (the library's, Sim 9.3.13.8) |
| FD10 | The settings: General › Window's switch and two durations, and the Master opacity as the fader's resting alpha (`modules/Window.lua:308`, `:512`) |

Event-driven: none new. The fade is how existing shows and hides happen, so every scenario step and
every test-mode toggle that shows or hides a surface now plays a fade.

### The folded mode word (FF-3, R8-DW1) — `modules/Window.lua` (`foldMarker`), `modules/WindowTitleBar.lua` (`TB.ModeKind`, `TB.FoldWord`, `TB.ModeWord`, `TB.PaintModeText`), `modules/CompactChrome.lua`

| Row | State |
|---|---|
| FM1 | Folded in test mode: `TEST MODE` (full) after the title, in the skin's `strip.test` amber, with the `n new` counter after it |
| FM2 | Folded during a simulation: `SIM` in `strip.sim` cyan |
| FM3 | The word in the title's own face and size (R8-DW1) |
| FM4 | A skin switch while folded recolors the word |
| FM5 | Compact: `TEST` / `SIM`, centered with the title, fitting between the bar's controls |
| FM6 | **A load with no LibKa0s-Widgets-1.0**: no strip (`NS.MakeTestStrip` answers nil, `core/WidgetsSetup.lua:129`), no fold and, since FF-3, **no word**. Test mode's and a simulation's data draw in the window with no marker, expanded or minimized |
| FM7 | Expand, or the mode's end: the word goes and the strip is the marker again |

### The compact fit's ceiling (DW-FIT) — `modules/WindowCompact.lua`

| Row | State |
|---|---|
| CF14 | Test mode on a compact Drops tab: the window fills to its stored height (560 after Reset position), never 900, and the cards scroll |
| CF15 | A simulation's loot steps grow the window up to that same height |

### The grip while locked (R8B-GRIP) — `modules/Window.lua` (`makeResizable`, `Window.ApplySettings`)

| Row | State |
|---|---|
| GL1 | Locked: the grip is hidden, and an expand while locked leaves it hidden; every lock route re-syncs it |
| GL2 | The window that test mode or a simulation opens follows the stored lock like any other. Test mode is not tied to the lock (preview-mode: re-locking does not clear it) |

## 1.2 The inventory of test and sim data

Both of the command's searches ran: the name pattern over tracked files outside `libs/`,
`tests/_kit/` and `docs/`, and the switch and builder grep. **No new data set since 2026-12-14.**
The five changes above alter how existing data is shown, not what data exists.

### A. Test mode — unchanged data

`NS.SetTestMode` (`core/DropWatcher.lua:199`) is still the one handler for `/dw test`, the
Master-controls *Test mode* row, the launcher entry and the skin picker's preview. It fills the
session test feed (`modules/TestData.lua`, 39 drops), one test roll, and the History tab's 26 sample
groups. All of them are session-only and deterministic. It holds no state words. What changed is
how it shows them:

- **The window test mode opens** now fades in, and fades out when test mode goes off (FD1). It
  reaches the fader through `Window.OnTestModeChanged` → `Window.UpdateVisibility`, the same path
  as `/dw show`.
- **The stand-ins** fade (FD4), and so do the Offer panel and the Rolls panel it fills (FD5, FD6).
- **Folded**, the window's word is now the fold's marker, amber and in the title's size (FM1, FM3).
- **Compact**, its 39 drops fill to the stored height rather than 900 (CF14).

### B. The unlock preview

Not the preview here: Drop Watcher has an explicit test mode. Unchanged.

### C. The simulator — unchanged scenarios

`core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimScenario.lua` (six scenarios: `key`, `dungeon`,
`raid`, `lfr`, `delve`, `world`; `key`, `lfr` and `delve` Retail only) and the nine host verbs
(`settings/SimVerbs.lua`) are as `2026-12-14/01_INVENTORY.md` C records, with TS-3's loot-spec
provider since then. No scenario, step or verb changed after `4587bac`. What changed is how sessions
are drawn:

- The join opens the window through `NS.ShowWindow` (`modules/SimScenario.lua:221`), now a fade-in
  (FD7).
- `/dw sim roll` and every scenario's `roll` step build the stand-in popups, which now fade (FD8).
- The step panel fades, through the library (FD9).
- Folded, the `SIM` word is the fold's marker (FM2).
- Compact, the growth stops at the stored height (CF15).

### D. One-shot previews and showcases

The card preview (Window › Layout › Cards), the Messages page's template preview, the skin picker's
preview and `media/screenshots/showcase.json`: unchanged since 2026-12-14. The card preview is drawn
inside the settings canvas and is not routed through the fader. It is a preview drawn in the
settings panel's own canvas, not a display (preview-mode's marker bullet).

### E. Sample people

Unchanged: `Sim.Sample`, `Sim.SampleCrowd(client, n, seed)` and the sample "you"
(`Sim.SampleYouAs`), with the card preview's looters from the crowd since 2026-12-14's TS-1.
`tests/test_sample_names.lua` passes at the baseline. No new person literal, no real realm and no
`Name-Realm` pair.

### F. Suites (the changes)

| Suite | Case | What it touches in test or sim |
|---|---|---|
| `tests/test_window_fade.lua` | 7 cases (`:37`–`:163`) | The window's fade through `/dw show`, `/dw hide`, toggles and the combat ladder. **No case turns test mode or a simulation on** |
| `tests/test_roll_popup.lua:651` | `the side card and the test-mode stand-in fade in and out` | The test-mode stand-in under `W.FadeMode("live")`. The simulated stand-in's fade is not driven (`:445` and `tests/test_sim_events.lua:713` run at the kit's instant fade) |
| `tests/test_offer_panel.lua:649`, `tests/test_rolls_panel.lua:1280` | one each | The panels' fades, in test mode |
| `tests/test_window.lua:200` | `with no Widgets … no word shows` | **Pins FM6's missing marker**: asserts `f.fold == nil` and that no word shows, in test mode and in a simulation, expanded and compact |
| `tests/test_window.lua:235` | `combat ends test mode …` | At the kit's instant fade only |
| `tests/test_window_fold.lua:155`, `:177` | the stock mark in test mode and a simulation | FM1, FM2, FM7 through `f.fold:MarkerShown()` |
| `tests/test_window_shell.lua:104`–`:120`, `tests/test_skin_chrome.lua:115`, `:136`, `tests/test_compact_chrome.lua:135`, `:267` | | FM1–FM5: amber and cyan, the title's face and size, a skin switch, compact width |
| `tests/test_sim_scenario.lua:592`–`:605`, `tests/test_test_mode.lua:299` | | The word against the strip, in each mode |
| `tests/test_compact_fit.lua:165`, `:263`, `:284` | | CF14, CF15 |
| `tests/test_window_grip_lock.lua` | 7 cases | GL1 (no mode involved) |

Each listed case would go red if its feature's data stopped reaching the renderer. None is a case
that cannot fail. The one exception is `test_window.lua:200`, which pins an unmarked state as
correct (FM6).

### G. Smoke rows (the changes)

| ID | Client | Runs test mode or the sim | Results |
|---|---|---|---|
| FADE-1..4 | both | no (`/dw show`, `/dw hide`, toggles) | pass (owner-marked 2026-12-16) |
| FADE-5 | both | `/dw test` (the Offer panel) | pass (owner-marked) |
| FADE-6 | both | `/dw sim` dungeon or a real roll (the Rolls panel) | pass (owner-marked) |
| FADE-7 | both | `/dw test` (the stand-ins). **No simulated stand-in** | pass (owner-marked) |
| FADE-8 | both | `/dw sim` (the step panel) | pass (owner-marked) |
| FADE-9 | both | no (the combat ladder) | pass (owner-marked) |
| FADE-10, FADE-11 | both | `/dw test on`, `/dw sim start raid 10` (the folded word) | pass (owner-marked) |
| COMPACT-16, COMPACT-17 | both | `/dw test`, `/dw sim start dungeon` (the fit's ceiling) | pass (owner-marked) |
| STATE-16 | both | no (the grip) | pass (owner-marked) |

**No row opens the window through test mode or a scenario's join with the fade slowed enough to see
it** (FD1, FD2, FD7). No row checks the fade-out when combat ends test mode (FD3). No row checks a
simulated stand-in's fade (FD8).

### H. Docs

`docs/scope.md:102-113` and `docs/slash-dispatch.md:105-113` describe what test mode and the
simulator show of the 2026-12-13 batch, written by 2026-12-14's TS-10. Neither names the fade. Both
still describe the folded word in words that hold after FF-3, but neither says it is amber, cyan or
the title's size. `docs/known-limitations.md:66` records the footer without LibKa0s-Widgets. It does
not record that, since FF-3, such a load marks neither mode at all.

## 1.4 The client split

| Change | Retail | WoW Forever | Notes |
|---|---|---|---|
| The fade | yes | yes | One fader on both clients. The kit's suites run it under both profiles |
| The folded word | yes | yes | |
| The fit's ceiling | yes | yes | |
| The grip while locked | yes | yes | |

No change names game content, so there is nothing new to check for currency. Test mode's and the
simulator's items are unchanged since 2026-12-14's check. Each client's baseline is below.

## 1.5 Secret values and combat

- **The fade** animates only the addon's own frames' alpha. It reads no game value, so no secret
  reaches it. The window, the panels and the stand-ins hold no secure child (FF-2's commit note), so
  a fade-out in combat is legal. The library finishes every fade-out under way at combat start.
  When combat ends test mode (FD3), the window test mode opened goes at once or after a short fade.
  `tests/test_window.lua:235` asserts the mode's end at the kit's instant fade. No case runs that
  transition under the live fade, and no smoke row checks it.
- **The folded word, the fit's ceiling and the grip** read only the addon's own state and frame
  sizes. None of them meets a secret value. A test mode or simulation cannot show a combat-only
  state of any of them, because both refuse combat (unchanged).
- The loot-spec reminder's secret path is pinned since 2026-12-14's TS-9 (unchanged).

## 1.7 The baseline

Run 2026-12-16 on `feat/2026-12-16-pre-release` at `4bf07ea`, output in the session scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` (Retail) | 2758 passed, 0 failed, 6 skipped (2764 total) |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 2646 passed, 0 failed, 113 skipped (2759 total) |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 277 files |

Green: Phase 2b may run over it.
