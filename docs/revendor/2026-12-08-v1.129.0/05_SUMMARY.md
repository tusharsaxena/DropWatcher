# Summary: LibKa0s v1.124.1 -> v1.129.0

- **Moved:** from v1.124.1 (the base, read from the CLAUDE.md provenance line) to the pushed tag v1.129.0, across
  v1.125.0 to v1.128.0, none of which Drop Watcher vendored. Forty payload files moved a minor and six are new
  (Recipes, RecipesForever, GatherNodes, Export, ExportWindow, IconBrowserLease); two majors are new (Recipes,
  Export). Kit revision 68 -> 72. No `NEEDS_*` floor rises, no file behind. Table in `01_DELTA.md` 3c. No span bundle
  and no base correction. Settles DW-16.
- **Free with the copy (class A):** the unread-receiver renames (LKA-7), secret-safe number readers in Toast, Core
  and DragHandle (LKA-25), the verdict editor notes' 8 px gap (VerdictSettings 3), the cheaper kit `M.__fire`.
- **Contract blockers:** none. The by-name stub parity cases owed Slash `PerfHeldLine` and Options `SkinNoticeArm`
  (both ignored with the grep proving no call site) and the Skin facade `Escape` (stubbed, with a byte case); all in
  the copy commit.
- **Copy:** both payloads whole from `git archive v1.129.0`; content and byte diffs empty before the prune. The tag's
  prune kept the 32 declared icons and no sounds. The `LibKa0s icons:` line kept, README credits unchanged, no
  provenance split, no dead stub mirror. Re-pins: `tests/test_verdict_setup.lua` Verdict 4, Sim 7.
- **Adopted:** kit 72 `M.__fireHooks` in disabled step 6 (DW-18, `9c5da0f`); `TextRow{ gapBelow }` and
  `ROW_VSPACER` at the five LibKa0s#127 sites (`8055373`); Sim `panel.onShown` in place of the ShowPanel wrap and the
  frame hook (`55a887b`).
- **Declined (no GitHub issue, owner ruling):** B4 to B14, C1, C2, fourteen rows in the sweep's `DECLINES.md`
  (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/DropWatcher.md`).
- **Smoke owed (Result left blank):** PANEL-12 (the note gaps), SIM-27 (the Sim mode box through onShown).
- **Gate at each commit:** luacheck 0 warnings / 0 errors (267, then 268 files); Retail 2638 -> 2642 -> 2643
  passed, 0 failed, 6 skipped; Forever 2526 -> 2530 -> 2531 passed, 0 failed, 113 skipped; `python3 -m pytest -q
  tools/seeds` 14 passed. Largest Lua file outside the vendored folders: 1298 lines.
