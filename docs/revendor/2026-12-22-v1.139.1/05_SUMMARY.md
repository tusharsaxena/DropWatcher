# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune cut the copy back to
  the declarations: 5805 undeclared icon files (32 declared, 37 files kept), the 362 sound files (no
  `LibKa0s sounds:` line) and the 7 Forever files (`forever no`), leaving the tree as it was at
  v1.139.0 apart from WidgetsSearchBox.lua. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the library search box's re-fire loop is gone (FU-LK-SBLOOP): the
  filter bar's search box no longer re-runs its onChange once a frame, and its caret blinks.
- **Blockers:** none (3g: the bar's only host SetText changes the text, inside its own sync guard).
- **Adopted / declined:** none; no issue filed.
- **Gate:** `lua tests/run.lua` (Retail) 2803 passed, 0 failed, 6 skipped (2809);
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2691 passed, 0 failed, 113 skipped (2804);
  `luacheck .` 0 warnings / 0 errors in 280 files; `tests/perf.lua` exit 0 (61 + 21 budget checks,
  0 over). No authored Lua changed, so the 1500-line cap is unaffected.
