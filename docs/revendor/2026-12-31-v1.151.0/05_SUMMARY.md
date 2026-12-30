# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. No span bundle and no base correction.
- **Moved:** `Options.lua` 43 -> 44, `OptionsWidgets.lua` 49 -> 50; new, `OptionsSaveBox.lua` 1 and `WidgetsSaveBox.lua` 1.
  The test kit stays at 84.
- **For free:** the message boxes on Messages › Templates show whether their text is saved, and keep unsaved text.
- **Blockers:** two, both fixed with the payload (`b2aeb6d`): the profile handler drops unsaved text, and the
  library-absent stub has the three new members.
- **Declarations:** icons and forever lines kept. The ten Forever files are pruned, and no TOC line changed.
- **README credits and stub mirrors:** no change.
- **Adopted:** the token chips, Escape and Reset templates follow the save box (the commit that adds this file). A token
  chip no longer stores the message at once.
- **Declined, unreached:** nothing.
- **For the library:** the Pawn import box and the item list's add box are not save boxes yet (`02_CANDIDATES.md`).
- **Owed in game:** PANEL-14 in `docs/smoke-tests.md`, its Result blank.
- **Gate, at both commits:** all green. At the second, `lua tests/run.lua` 2842 passed, 0 failed, 6 skipped on Retail and 2730, 0, 113 on WoW Forever, the same
  in 4 shards; `luacheck` 0/0 in 282 files; `tools/seeds` 14 passed.
- **Offline perf (`lua tests/perf.lua`, no gate of this step, run before the second commit):** every byte, call and frame budget held. Eight time budgets
  were over while other suites ran on the machine, so those times say nothing; the release battery measures them again.
