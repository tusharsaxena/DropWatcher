# Summary: LibKa0s v1.131.1 -> v1.132.0

- **Moved:** from v1.131.1 (the base, read from the CLAUDE.md provenance line) to the local tag v1.132.0
  (`0c70eaf4`, carrying the run's review fixes `af5e44a2`); no tag between. Payload minors: OptionsTabs 19,
  OptionsComposeMaster 3, WidgetsHeader 5, SkinEUI 5, Sim 9, Perf 19, and the new `WidgetsFramePick.lua` (minor 1).
  No major is new, no `NEEDS_*` floor rises. Kit revision 74 -> 75. Table in `01_DELTA.md`. The v1.131.1 hotfix
  re-vendor (`a2bc024`) wrote no bundle; the span bundle `../2026-12-13-v1.131.1-v1.131.1/` records it. No base
  correction.
- **Free with the copy (class A):** Perf 19's `client:` line (A1); kit revision 75's real-name guard (A2).
- **Contract blockers:** none (`01_DELTA.md` 3g). The one re-pin owed, `tests/test_verdict_setup.lua`'s
  `MODULES.Sim` 8 -> 9, is in the copy commit.
- **Copy:** both payloads whole from `git archive v1.132.0`; content diffs against the tag empty apart from the
  declared icon prune. The `LibKa0s icons:` line kept (32 names), sounds at none, README credits unchanged. Copy
  commit `a495dcb`.
- **Adopted:** B1, LibKa0s#138: test mode and the simulator draw the sample "you"
  (`Sim.SampleYouAs(nil, <your classFile>, <your spec>)`), never the player's name or realm; class and spec stay
  real (the owner's ruling, 2026-12-13); every "is this me" key stays real. Plan in `04_EXECUTION_PLAN.md`, item 2.
  The adoption commit carries the `RV-DW:` subject.
- **Declined or not applicable (no GitHub issue, this run writes none):** B2 the stock minimize mark (`W.Fold`,
  left to the batch's M4 follow-up), B3 frame picker, B4 muted tab, B5 EllesmereUI checkbox inset. Reasons in
  `03_DECISIONS.md`.
- **LibKa0s#135:** no row of the issue's *To address* list names Drop Watcher (`03_DECISIONS.md`). Nothing fixed.
- **Skipped or unreached:** none.
- **Smoke owed (Result left blank):** STATE-15 and SIM-29, new.
- **Gate at the adoption commit:** luacheck 0 warnings / 0 errors in 270 files; Retail 2675 passed, 0 failed,
  6 skipped; Forever 2563 passed, 0 failed, 113 skipped; `python3 -m pytest -q tools/seeds` 14 passed. Largest Lua
  file outside the vendored folders: 1298 lines.
