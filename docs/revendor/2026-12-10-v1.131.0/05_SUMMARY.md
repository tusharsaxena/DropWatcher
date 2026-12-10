# Summary: LibKa0s v1.130.1 -> v1.131.0

- **Moved:** from v1.130.1 (the base, read from the CLAUDE.md provenance line) to the local tag v1.131.0 (`1eb4f011`,
  pushed at the run's finalize); no tag between. Four files moved a minor: TooltipBlock 2 -> 3,
  OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3, Perf 17 -> 18. No file or major is new, no `NEEDS_*`
  floor rises, no file behind. Kit revision 74, unchanged. No span bundle and no base correction.
- **Free with the copy (class A):** Perf 18's `(no bucket fired)` line under an empty bucket table (PF-LK-01), and
  the picker's client default on a close with no choice (PF-LK-04). Drop Watcher already met the second: its `get`
  answers `NS.DEFAULT_SKIN` (`Skin:DefaultSkin()`) on a new profile, so the close leaves Ka0s Default worn on Retail
  and WoW Forever on Forever, and the library's settle writes nothing. A new case,
  `tests/test_skin_picker.lua` "a new profile's picker closed with no pick leaves the client's default skin", pins
  it for both keys on both kit profiles.
- **Not reaching this addon:** TooltipBlock 3's `perfParent` (PF-LK-02); Drop Watcher builds no tooltip block.
- **Contract blockers:** none (01_DELTA.md 3g).
- **Copy:** both payloads whole from `git archive v1.131.0`; content and byte diffs empty before the prune. The tag's
  prune kept the 32 declared icons and no sounds, removing the 362 sound files the copy brought back; `git status`
  shows nothing under `libs/LibKa0s/media/` changed. The `LibKa0s icons:` line kept, README credits unchanged, no
  provenance split, no dead stub mirror, no README provenance line. `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
  `docs/module-map.md:5` name v1.131.0.
- **Adopted:** nothing. **Declined:** nothing; no GitHub issue owed (this run makes no GitHub writes).
- **Skipped or unreached:** none.
- **Smoke owed:** on a new profile, close the first-run skin picker with its close control without picking: the
  window wears Ka0s Default on Retail, WoW Forever on Forever.
- **Gate at the copy commit:** luacheck 0 warnings / 0 errors in 269 files; Retail 2669 passed, 0 failed, 6 skipped;
  Forever 2557 passed, 0 failed, 113 skipped. `docs/test-cases.md` regenerated and the README badge moved to 2669.
  Largest Lua file outside the vendored folders: 1298 lines.
