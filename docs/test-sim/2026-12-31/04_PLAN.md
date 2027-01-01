# Test and sim mode re-look 2026-12-31: plan and ledger (Ka0s Drop Watcher)

Phase 2b. Files 01 to 03 are frozen; only the ledger below moves.

## Approval

`release`, the owner's standing ruling of 2026-12-28. The work is on `feat/2026-12-30-pre-release`.

## Claude's calls

- **Fixed here, not left as a change to what the addon draws.** The strip is test and sim mode's own marker, and only
  their toasts have one.
- **No case for the sound over the samples.** A sample's toast plays through the same call as a live one, which
  `test_settings_review` pins.
- **A new smoke row, not a longer PANEL-16.** PANEL-16 is about the slider.

## Left for later

C-1, with its reason in `03_FIX_LIST.md`.

## Smoke rows owed

TOAST-11 (TS-1), new, Result blank.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the `TS6:` commit on `feat/2026-12-30-pre-release` |

Gate at the commit: luacheck 0/0 in 287 files; Retail 2868 passed, 0 failed; WoW Forever 2755 passed, 0 failed, both
serially and with `--jobs 4`; the seed tests pass.
