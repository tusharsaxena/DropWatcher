# Test and sim mode re-look 2026-12-16: fix list

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. There is one row per gap in `02_COVERAGE.md`,
ranked. No addon code has changed. IDs are stable from here on. This file is frozen from the
approval below, and Phase 2b's `04_PLAN.md` carries the ledger.

## Coverage now

The changes since the 2026-12-14 bundle add 21 rows, the same on each client: the fade, the folded
mode word, the compact fit's ceiling and the grip while locked. The addon's other 106 rows a client
are covered or not applicable, per `docs/test-sim/2026-12-09/` and `docs/test-sim/2026-12-14/`.

On each client, the 21 rows split as follows:

| Covered by test mode or a scenario | Drawn wrongly against the standard | Headless cases only | Not covered | Not applicable |
|---|---|---|---|---|
| 18 | 1 (FM6) | 1 (FD3) | 0 | 1 (GL1) |

Test mode and the simulator already show every change, because each one changes how an existing
surface shows, hides, folds or sizes. Each mode exercises all of them by drawing what it always drew.
That leaves three gaps:

- **One standard finding.** Since FF-3, a load without LibKa0s-Widgets marks neither mode anywhere,
  and a case pins that.
- **No live-fade case or smoke row** for the window that test mode or a scenario opens.
- **No live-fade case or smoke row** for the simulator's stand-in popups.

## The fix list

| ID | Priority | Closes | Kind | Files | Characterization test (red without the fix) | Smoke owed | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **P1** | FM6 | standard (preview-mode, the marker *in every layout in which the placeholder data is visible* and *One marker per mode*'s "a load with no Widgets library"; anti-pattern #97) + state | `modules/WindowTitleBar.lua` (a title word built only when the window has no library fold; `TB.ModeWord` answers it then), `modules/Window.lua` (`paintMinimized`'s no-fold branch shows it), `tests/test_window.lua` (`:200` re-pinned), `docs/known-limitations.md` | `window: with no Widgets, test mode and a simulation mark the title with their word, expanded and minimized, in both layouts`: skip the Widgets files, enable, show the window, `NS.SetTestMode(true)`. Assert a shown `TEST MODE` word beside the title in the full layout, `TEST` in compact, and the same with the window minimized; the `n new` counter after it. Then test mode off, a simulation answered active: `SIM`. Then neither: no word. Red under FF-3's state, which is no word with no fold (today's `:200` assertions `f.fold == nil, "no library fold, so no mode word"`) | none in game: a load without the vendored LibKa0s-Widgets has no player route. `docs/known-limitations.md` gets a line: without the library the window marks test mode and a simulation with the title word (no strip) | both |
| TS-2 | P3 | FD1, FD2, FD3 (depth) | suite-only + smoke | `tests/test_window_fade.lua`, `docs/smoke-tests.md` | `fade: test mode opens the window with a fade-in and closes it with a fade-out, and off then on inside the fade-out keeps it open`: window closed, `W.FadeMode("live")`, `NS.SetTestMode(true)`. The frame is shown at alpha 0, logically shown, and at the Master opacity after `W.FadeStep(0.3)`. `NS.SetTestMode(false)`: logically hidden at once and still on screen until the step ends it. Off, then on again before the step: the fade reverses, the window stays and the TEST strip shows. Red under `Window.UpdateVisibility` showing and hiding with bare `Show` / `Hide` (planted). `fade: combat ending test mode leaves no window half-faded`: test mode on (live fade, the window opened by it), combat answered true and PLAYER_REGEN_DISABLED fired. Test mode is off, and after the fader's combat finish the window is hidden at its resting alpha. Red under a fade-out left running past combat start (planted: the combat finish skipped) | new FADE-12 (both): durations at 1 s, the window closed. `/dw test` → the window fades in with the TEST strip; `/dw test` → it fades out; `/dw test` twice quickly → it fades back in and stays. Test mode on, pull a training dummy → test mode ends and the window goes, at once or in a quick fade, with no Lua error or blocked-action message. Result blank | both |
| TS-3 | P3 | FD7, FD8 (depth) | suite-only + smoke | `tests/test_roll_popup.lua` (or `tests/test_sim_events.lua`), `docs/smoke-tests.md` | `roll popup: a simulated roll's stand-in and side card fade in, carry the SIM strip, and fade out on its cancel and at the stop`: a session started headless, `W.FadeMode("live")`, `/dw sim roll`. The stand-in and its card are shown at alpha 0 with the sim strip, not the test strip, and at 1 after `W.FadeStep(0.3)`. The roll's CANCEL_LOOT_ROLL fades them out. A second roll, then `NS.Sim:Stop("stop")`, fades out what remains, and nothing is left shown after the step. Red under the stand-in's bare `Show` (planted in `refresh`). `fade: a scenario's join opens the window with a fade-in`: window closed, the session's pool ready, so the frame is at alpha 0 and logically shown. Red under `NS.ShowWindow` bypassing the fader | FADE-12's simulation clause: durations at 1 s, the window closed, `/dw sim start dungeon` → the window fades in when the group forms; during the session `/dw sim roll` → the stand-in popup and its side card fade in, each with the cyan SIM strip; `/dw sim stop` → they fade out and nothing is left on screen. Result blank | both |
| TS-4 | P3 | the docs (H) for FD1–FD9 and FM1–FM5 | doc | `docs/scope.md` (the test mode and simulator bullet, `:102-113`), `docs/slash-dispatch.md` (`:105-113`) | none: doc lines. They say that the surfaces either mode opens fade in and out at General › Window's speed, the step panel included. The folded word is the fold's marker in the strip's amber or cyan and the title's size. The compact fit stops at the window's own height. Without LibKa0s-Widgets (after TS-1), the title word marks both modes | none | both |

### Evidence

- **TS-1.** `core/WidgetsSetup.lua:129`: `if not W then return nil end`, so there is no strip.
  `modules/Window.lua:594-602`: with no `fold`, the body and grip are laid by hand, and nothing marks
  a mode. `accc5bc`'s note: "With no LibKa0s-Widgets there is no fold, so no word … the degraded
  install no longer marks the mode in the title". Before it, `TB.PaintModeText` showed the word
  while `test and (min or not f.banner)` held (`git show accc5bc -- modules/WindowTitleBar.lua`).
  `tests/test_window.lua:214-230` pins the missing word in test mode and in a simulation.
- **TS-2.** `modules/Window.lua:926-936` (`OnTestModeChanged` → `UpdateVisibility`) and `:864`,
  `:872` (the fader). `tests/test_window_fade.lua` holds seven cases and none turns test mode on.
  `tests/test_window.lua:235`, `:246` run at the kit's instant fade (`LIBKA0S_FADE_MODE`). FADE-2
  and FADE-3 open the window with `/dw show` and `/dw toggle`.
- **TS-3.** `modules/SimScenario.lua:221` (`NS.ShowWindow` at the join).
  `modules/RollPopup.lua:600` (`showStandIn` while `NS.Sim:IsDelivering()`), `:461`, `:464`, `:611`
  (the stand-ins' fades). `tests/test_roll_popup.lua:651` fades only test mode's stand-in.
  `:445` and `tests/test_sim_events.lua:713` drive the simulated one at the instant fade. FADE-7
  checks test mode's stand-ins only.
- **TS-4.** `docs/scope.md:102-113` and `docs/slash-dispatch.md:105-113` name no fade, and do not
  say that the word is drawn by the fold.

## Side findings

- **An unused palette token.** `sem.modeTest` (`core/SkinSetup.lua:203`) has had no reader in the
  window since FF-3 moved the folded word to `strip.test`. The commit kept it on purpose ("that token
  stays in the palette, unused by the window"). It is still listed in `tests/test_skin_chrome.lua:292`'s
  token sweep. Reported, not changed.
- **Fix-list IDs repeat across bundles.** As 2026-12-14 noted, `TS-<n>` subjects exist from the
  2026-12-09 and 2026-12-14 runs. A checkpoint script for this run should look only at
  `master..feat/2026-12-16-pre-release`.
- No render bug was seen along the way.

## Upstream items

- **LibKa0s: none.** The fader, the fold's marker, the strips and the step panel serve every row as
  they are. TS-1's gap exists because the library is absent, so it cannot be a library fix. The
  standard already says the host keeps its own word on a path with no `W.Fold`.
- **WowAddonStandards, carried from 2026-12-14 and still unfiled:** the sample-person scan should
  also catch any person literal outside `tests/`, not only the `Sample…`/`Mock…` shape. A search of
  the standards repo's issues on 2026-12-16 found no issue for it. It is not a defect in this addon.

## Deferred carry-overs

- **C-1. The curated kind samples ship empty** (from `docs/test-sim/2026-12-09/03_FIX_LIST.md`,
  carried by 2026-12-14). `NS.SimPool.COLLECTIBLE_SAMPLES` (`modules/SimPool.lua`) still holds no id
  until each is checked in the client (COLL-8). It concerns an older feature that is unchanged since
  2.0.0-release, and it waits on in-game ids. It stays **Deferred** for the owner.
  `docs/known-limitations.md` records it.
- No other row from an earlier bundle or release answer is open.

## Trade-offs

- **One data set against many states.** No data set and no state word is added. Every change since
  the last bundle is a way of drawing what test mode and the simulator already draw.
- **Overflow without noise.** Unchanged. CF14 is test mode's 39 drops filling the stored height at
  the default size and font.
- **Determinism.** Unchanged. The fade's timing is the player's setting, and the suites step it by
  hand (`W.FadeStep`), so every case is deterministic.
- **A scenario against a suite case.** No scenario or step changes. The simulator's joins and
  `roll` verb already play FD7 and FD8, so a case and a smoke clause are enough (TS-3).
- **Per-client scenarios.** Nothing is per client. TS-3's `/dw sim roll` is a host verb on both
  clients.
- **Test churn.** TS-1 rewrites `tests/test_window.lua:200` (its "no word" assertions turn into
  "the word shows"). TS-2 and TS-3 add cases and move none. `docs/test-cases.md` and the README badge
  move with the counts.

## Calls made (the open decisions, decided here)

No one is available to answer, so Claude made these calls. Each can be overturned before Phase 2b
starts.

1. **TS-1 is P1, and the fix is a host word on the no-fold path only.** The standard names "a load
   with no Widgets library" as a state in which the header word stays the marker, and the vendored
   library can go missing only through a damaged install. The word is built only when the window has
   no `W.Fold`, so it never sits beside the fold's marker (*A hand-built folded mode word … on a
   window that folds through `W.Fold`* stays ruled out). It shows whenever a mode is live, expanded
   or minimized, because there is no strip on that path either. That matches the pre-FF-3 rule
   `(min or not f.banner)`. It reuses `NS.CompactChrome.ModeWord`'s words and the strip's
   `strip.test` / `strip.sim` colors, the same colors the fold's marker uses, so both paths draw the
   same thing.
2. **TS-1 owes no smoke row.** No player route reaches a load without the vendored library, and a
   smoke row the owner cannot run would sit unsigned. A `docs/known-limitations.md` line and the
   case stand in for it.
3. **TS-2 and TS-3 share one new smoke row, FADE-12** (a test-mode clause and a simulation clause),
   rather than amending FADE-2, FADE-3 or FADE-7. Those are owner-marked passed, and amending them
   would clear their sign-off.
4. **TS-4 is approved as a doc line on changed features**, per the approval rule below.
5. **No state word, no new scenario.** None is needed (*Trade-offs*).

## Owner approval

The owner's instruction (2026-12-16), relayed by the run lead: **"update test/sim mode data (we'll be
releasing changes soon) for all addons that support it"**. It is applied as follows:

- Every P1 row is approved.
- So is every P2 or P3 row that closes a gap on a feature changed since `2.0.0-release`, whether it
  is test-mode data, a held state word, a scenario or step, a characterization case, a smoke row or
  a doc line. Here those features are the fade (FF-2), the folded mode word (FF-3, R8-DW1), the
  compact fit's ceiling (DW-FIT) and the grip while locked (R8B-GRIP). The 2026-12-13 batch's
  features were closed by 2026-12-14's rows.
- Rows only about older, unchanged features are deferred for the owner.

| Row | Priority | Decision | Why |
|---|---|---|---|
| TS-1 | P1 | **APPROVED** | P1; the folded mode word (FF-3) |
| TS-2 | P3 | **APPROVED** | characterization cases and a smoke row, the fade (FF-2) under test mode |
| TS-3 | P3 | **APPROVED** | characterization cases and a smoke clause, the fade (FF-2) under the simulator |
| TS-4 | P3 | **APPROVED** | doc lines for the fade (FF-2), the folded word (FF-3, R8-DW1) and the fit's ceiling (DW-FIT) |
| C-1 | carry-over | **DEFERRED** | an older, unchanged feature (the item-kind samples, DW-CAT6), waiting on in-game ids; for the owner to choose later |

Phase 2b runs on `feat/2026-12-16-pre-release` and writes `04_PLAN.md` with the ledger.
