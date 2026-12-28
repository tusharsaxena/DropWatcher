# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune removed 5,805 icon files, 362 sound files and the ten Forever
  files (ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots, ForeverDBStore, GatherNodes,
  Recipes, RecipesForever and `LibKa0sForever.xml`). No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`general.toolScale`), in the re-vendor's own commit.
- **Later items:** DW-26A (quest items) and DW-169 (heatmap). Nothing declined, so no issue was filed.
- **Owed in game:** FADE-13 and FADE-14, not run yet.
- **Gate:** `lua tests/run.lua` 2815 passed, 0 failed, 6 skipped on Retail; 2703, 0, 113 on WoW Forever; the same with
  `--jobs`. `luacheck` 0/0. Complexity: 0 over CCN 15 (max 15). `tools/seeds`: 14 passed.
- **Offline perf** (recorded, not a commit gate): the page budgets are all within. At the data ceilings,
  `insights5000Reset` and `insights5000Changed` are over by under 1,000 bytes on both profiles, and `drops200Card` by 9
  API calls on WoW Forever, with the same figures on `master` before this re-vendor.
