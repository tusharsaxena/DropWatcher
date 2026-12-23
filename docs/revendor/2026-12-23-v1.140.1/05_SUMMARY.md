# Summary: LibKa0s v1.140.0 -> v1.140.1

- **Tag:** v1.140.0 -> v1.140.1 (local tag, commit `7f201247`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Stepper 2 -> 3, nothing else moved. No cross-major skew, no span bundle, no
  base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed the 7 Forever files
  again (kept 0); icons unchanged. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the load-time notice is the end line alone.
- **Blockers:** none (3g: the host supplies no `ANNOUNCE_START`).
- **Re-pins:** `tests/test_load_notices.lua` reload case (2 lines -> 1, `Indexing done` only, renamed),
  `docs/test-cases.md` regenerated (count unchanged, 2808), tooltip text, `docs/settings-panel.md`,
  `docs/schema.md`, smoke row LN-DW-1 (Result left blank for the owner) and three comments.
- **Adopted:** nothing. Other candidates: deferred: none needed. No issue filed.
- **Gate (after the copy):** `lua tests/run.lua` 2808 passed, 0 failed, 6 skipped (2814);
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2696 passed, 0 failed, 113 skipped (2809); `luacheck .` 0/0
  in 281 files. `tests/perf.lua`: the first run under load average 16.9 put four wall-clock ms budgets
  over (testModeOnFirst, history5000TabFirst, insights5000First, insights5000Pick); re-run alone three
  times: exit 0, exit 1 (insightsReset ms, load 11.3), exit 0. Only ms timings went over, never bytes or
  API counts, and the delta only deletes code, so this is the known wall-clock flake.
