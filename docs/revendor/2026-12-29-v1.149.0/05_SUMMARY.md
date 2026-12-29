# Summary: LibKa0s v1.148.0 -> v1.149.0

- **Base:** v1.148.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83, unchanged.
- **For free:** a tradeable quest item locked to classes reads Quest item, not a tier token (DropWatcher#27).
- **Blockers:** none.
- **Declarations:** icons and forever lines kept; the prune left no file more or fewer than before.
- **Adopted:** the scale tooltip names five windows and Master scale (LibKa0s#179); the verdict host passes `debugEnabled`
  (LibKa0s#175).
- **Declined:** nothing.
- **Owed in game:** FADE-15 and COLL-13, not run yet.
- **Gate:** `lua tests/run.lua --jobs 3` 2830 passed, 0 failed, 6 skipped on Retail; 2718, 0, 113 on WoW Forever.
  `luacheck` 0/0. `tools/seeds`: 14 passed. Offline perf: no ceiling moved.
