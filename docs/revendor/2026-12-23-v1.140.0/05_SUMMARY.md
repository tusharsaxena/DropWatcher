# Summary: LibKa0s v1.139.1 -> v1.140.0

- **Tag:** v1.139.1 -> v1.140.0 (local tag, commit `2aebed8f`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Shipped here: Stepper 1 -> 2. ForeverDBLoad 2 -> 3, ForeverDBCreatures 3 -> 4
  and Recipes 3 -> 4 moved upstream and are pruned (`forever no`). No cross-major skew, no span bundle, no
  base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune cut the copy back to the
  declarations: 32 icons declared (37 files kept), no sounds line (sound files removed), 7 Forever files
  removed, leaving the tree as at v1.139.1 apart from Stepper.lua. No README credit change, no dead stub
  mirror.
- **Delivered free (class A):** `st:Stats().paused`; the announcer is silent until a host registers.
- **Blockers:** none (3g: additive; no descriptor passed `announce`/`host` before the adoption).
- **Re-pins:** none needed (no suite pins Stepper's minor; no Stepper stub under surface parity).
- **Adopted:** the announcer, as LN-AD-DropWatcher (pre-decided by the cross-repo bundle). Other
  candidates: deferred: none needed. No issue filed.
- **Gate (after the copy):** `lua tests/run.lua` 2803 passed, 0 failed, 6 skipped (2809), also with
  `--jobs auto`; `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2691 passed, 0 failed, 113 skipped (2804),
  also with `--jobs auto`; `luacheck .` 0/0 in 280 files; `pytest -q tools/seeds` 14 passed.
  `tests/perf.lua`: exit 0 on one of three runs; the other two put `testModeOnFirst` (transition) over
  its 32 ms wall-clock budget (33.9, 36.2 ms) with bytes and API counts identical to master. The same
  scenario goes over on unmodified master (58.4 and 32.5 ms in two of three runs), so it is a
  pre-existing timing flake, reported and not fixed.
