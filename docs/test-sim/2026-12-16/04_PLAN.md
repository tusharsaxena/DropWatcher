# Test and sim mode re-look 2026-12-16: plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, on `feat/2026-12-16-pre-release`. Files `01` to
`03` are frozen from the approval in `03_FIX_LIST.md`; only this file's ledger moves.

## What runs

The four rows `03_FIX_LIST.md` approved, in its order. Each lands as one `TS2-<n>:` commit (the
`TS2-` prefix keeps them apart from the earlier bundles' `TS-<n>` subjects; a checkpoint reads
`master..feat/2026-12-16-pre-release`).

| Row | Commit prefix | Priority | What |
|---|---|---|---|
| TS-1 | TS2-1 | P1 | With no LibKa0s-Widgets, the title bar's own `TEST MODE` / `TEST` / `SIM` word marks test mode and a simulation, expanded and minimized, in `strip.test` / `strip.sim`; `tests/test_window.lua`'s degraded case re-pinned; a known-limitations line; no smoke row |
| TS-2 | TS2-2 | P3 | Live-fade cases for the window test mode opens and closes (a reversal inside the fade-out; combat ending test mode); smoke FADE-12, its test clause |
| TS-3 | TS2-3 | P3 | Live-fade cases for a simulated roll's stand-in and side card, and for the window a scenario's join opens; FADE-12's simulation clause |
| TS-4 | TS2-4 | P3 | Doc lines in `docs/scope.md` and `docs/slash-dispatch.md`: the fade, the folded word, the compact fit's ceiling, the no-Widgets word |

## The owner's answers and Claude's calls

- The owner's instruction (2026-12-16, relayed by the run lead) and its reading are in
  `03_FIX_LIST.md`, *Owner approval*. No question was asked in this phase.
- `03_FIX_LIST.md`'s *Calls made* 1 to 5 stand, none overturned.
- **TS2-1's color source.** The no-fold word reads `strip.test` / `strip.sim` through `NS.Skin.Color`,
  as the fold's marker does. `strip.test` joined `NS.SKIN_FALLBACK` (`core/SkinSetup.lua`), beside
  `strip.sim`, so the degraded skin facade answers it too; the surface-parity case holds it to the
  library's Ka0s Default value. No color literal sits in the module (the kit's skin-values gate).
- **TS2-1's word ends no mode.** The strip's right-click ends its mode; a FontString takes no mouse,
  and the pre-FF-3 word's tooltip is not brought back. `/dw test` and `/dw sim stop` end either mode.
  The known-limitations line says so.

## Left for later

- **C-1** (the curated kind samples ship empty) stays **Deferred**, as `03_FIX_LIST.md` records.
- The side findings (`sem.modeTest` unused by the window; IDs repeating across bundles) are left
  alone, as reported.

## Ledger

| Row | Status | Commit | Gate (Retail / Forever / luacheck) |
|---|---|---|---|
| TS-1 | Done | a122aa7 | 2759 passed, 0 failed, 6 skipped / 2647 passed, 0 failed, 113 skipped / 0 warnings, 0 errors |
| TS-2 | Done | 442692e | 2761 passed, 0 failed, 6 skipped / 2649 passed, 0 failed, 113 skipped / 0 warnings, 0 errors |
| TS-3 | Done | a2b5d91 | 2763 passed, 0 failed, 6 skipped / 2651 passed, 0 failed, 113 skipped / 0 warnings, 0 errors |
| TS-4 | Done | TS2-4 (this commit) | 2763 passed, 0 failed, 6 skipped / 2651 passed, 0 failed, 113 skipped / 0 warnings, 0 errors |

## The matrix after the run

The 21 rows a client, the same on Retail and WoW Forever:

| | Before | After |
|---|---|---|
| Covered by test mode or a scenario | 18 | 20 (FM6 now drawn right by the no-fold title word; FD3 played from test mode by FADE-12's combat clause) |
| Drawn wrongly against the standard | 1 (FM6) | 0 |
| Headless cases only | 1 (FD3) | 0 (FD3 also has a live-fade case now) |
| Not covered | 0 | 0 |
| Not applicable | 1 (GL1) | 1 (GL1) |

FD1, FD2, FD7 and FD8 gained live-fade cases and FADE-12's clauses. FM6's in-game column stays n/a:
no player route reaches a load without the vendored library.

Smoke owed: FADE-12 (both clients), its test-mode clause (TS2-2) and its simulation clause (TS2-3),
Result blank.
