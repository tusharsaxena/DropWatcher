# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. No span bundle and no base correction.
- **Moved:** `ForeverDBCreatures.lua` 5 -> 6, which this addon prunes, and the test kit 83 -> 84. The shipped library files
  are the same bytes as before.
- **For free:** the kit revision only.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The ten Forever files are pruned, and no TOC line changed.
- **README credits and stub mirrors:** no change.
- **Adopted, declined, unreached:** nothing. There was no candidate, so there is no `04_EXECUTION_PLAN.md`.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 2833 passed, 0 failed, 6 skipped on Retail; 2721, 0, 113 on WoW Forever; the same with
  `--jobs auto`. `luacheck` 0/0 in 281 files. `tools/seeds`: 14 passed.
