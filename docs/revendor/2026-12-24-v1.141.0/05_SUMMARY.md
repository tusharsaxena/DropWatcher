# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged. No
  file in `LibKa0s.xml` moved a minor; the release moves only Forever-only files (ForeverDB 10 -> 11, new
  ForeverDBSpots 1). No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` (32 names) and `LibKa0s forever: no.` kept. The prune removed the 8
  Forever-list files (now including `ForeverDBSpots.lua`) and the undeclared icons and sound pack; the
  shipped payload is byte-identical to v1.140.1's. No TOC change, no README credit change, no dead stub
  mirror, no provenance split.
- **Delivered free (class A):** nothing this addon ships.
- **Blockers:** none (3g: no ForeverDB lookup, stub or by-name load).
- **Adopted:** nothing. Declined: nothing. Other candidates: deferred: none needed. No issue filed.
- **Gate (after the copy):** `lua tests/run.lua` 2808 passed, 0 failed, 6 skipped (2814);
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2696 passed, 0 failed, 113 skipped (2809); both again with
  `--jobs auto` (16 shards), same figures; `luacheck .` 0/0 in 281 files; `pytest -q tools/seeds` 14
  passed. `tests/perf.lua` (recorded, never a commit gate, `docs/testing.md`): under load average 17-24
  from parallel runs, wall-clock ms budgets went over (run 1: testModeOnFirst, insights5000First; run 2:
  testModeOnFirst alone); never bytes or API counts, and the shipped Lua did not change, so this is the
  known wall-clock flake.
