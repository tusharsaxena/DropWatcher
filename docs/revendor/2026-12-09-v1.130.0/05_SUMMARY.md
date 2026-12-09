# Summary: LibKa0s v1.129.0 -> v1.130.0

- **Moved:** from v1.129.0 (the base, read from the CLAUDE.md provenance line) to the pushed tag v1.130.0; no tag
  between. Eleven payload files moved a minor (Callout 8, WaypointArrow 4, Options 41, OptionsWidgets 48,
  OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2, Sim 8, SimPanel 13, SimPanelRender 6),
  and `Schema.lua` and `SimTimeline.lua` changed comments only. No file or major is new, no `NEEDS_*` floor rises,
  no file behind. Kit revision 72 -> 73. Table in `01_DELTA.md` 3c. No span bundle and no base correction.
- **Free with the copy (class A):** the Sim document's corrected host contract (LG-01, closing the Upstream item of
  the frozen `docs/test-sim/2026-12-09/03_FIX_LIST.md`); the composed Test mode row's own `default = false` (LG-03);
  the Font flags *From skin* tooltip naming "the General page > Skin" (LG-05); the prose gate skipping
  `docs/test-sim/`, `docs/settings-rework/` and `docs/seed-research/` (LG-13); `Kit.expose` carrying the secret
  simulator (LG-12).
- **Contract blockers:** none. OptionsFlow 4's stray-row report (a changed sentence under the `subgroup` field) was
  checked before the copy: every page and tab on both clients opens with zero reports, and a planted row is reported.
  The walk is now a standing case. The copy commit also owed the Options stub's `RefuseInCombat` and the Sim 8 re-pin.
- **Copy:** both payloads whole from `git archive v1.130.0`; content and byte diffs empty before the prune. The tag's
  prune kept the 32 declared icons (37 files) and no sounds, removing the 5805 undeclared icon files and 362 sounds
  the copy brought back. The `LibKa0s icons:` line kept, README credits unchanged, no provenance split, no dead stub
  mirror, no README provenance line. Copy commit `ed092b9`.
- **Adopted:** B1 `O.RefuseInCombat` on Reset all settings, Purge history… and Keep history for's confirmation,
  press and Yes (G-37, options-ui-§2, `f72e8d0`); B2 data-flow's Sim host contract against the 8.3.13.6 document
  (G-02, `88331b6`); B3 the Documentation map names `docs/settings-rework/` (G-23, `d29338f`; it also answers the
  test-sim run's side finding DW-TS-1); B4 the host `defaults.testMode` dropped for the library's default (G-11,
  `9e1cda5`); B5 Sim `panel.close = "session"` (LG-02, `a7e6c1d`); B6 the secret simulator from `Kit.expose`
  (LG-12, `f5213cd`).
- **Declined (no GitHub issue, run-lead ruling):** B7 `needs` (no composed group under an outside switch), B8
  `PageHeader{ layout }` (no band of its own), B9 `Section{ parent }` (no hand-built heading), B10 the kit's secret
  installers (per-case mocks need no restore). Reasons in `03_DECISIONS.md`; none is tracked as a side finding.
- **Side finding (filed, not a candidate):** LG-SF-1 in Ka0sAddonsCommonTasks
  `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/DropWatcher.md`: the Sim contract's H5 clause that
  destructive host commands refuse while a session runs is not met by Reset all settings. It predates v1.130.0.
- **Skipped or unreached:** none.
- **Smoke owed (Result left blank):** PANEL-13 (B1), new; SIM-28 (B5) amended, with SIM-20, SIM-27 and SKIN-37's
  notes.
- **Gate at each commit:** luacheck 0 warnings / 0 errors (268, then 269 files); Retail 2658 -> 2663 -> 2663 ->
  2663 -> 2665 -> 2665 -> 2665 passed, 0 failed, 6 skipped; Forever 2546 -> 2551 -> 2551 -> 2551 -> 2553 -> 2553 ->
  2553 passed, 0 failed, 113 skipped; `python3 -m pytest -q tools/seeds` 14 passed. Largest Lua file outside the
  vendored folders: 1298 lines.
