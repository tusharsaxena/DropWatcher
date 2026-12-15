# Summary: LibKa0s v1.133.0 -> v1.134.0

- **Moved:** from v1.133.0 (the base, read from the CLAUDE.md provenance line) to the local tag v1.134.0
  (`a7d4b3a8`); no tag between. Eleven files moved a minor and `WidgetsFade.lua` is new (01_DELTA.md 3c). No major
  is new, no `NEEDS_*` floor rises. Kit revision 75 -> 76. No span bundle, no base correction.
- **Free with the copy (class A):** the library's own windows fade.
- **Contract blockers:** one, the Options stub's missing `FadeRows`, fixed in the copy commit. The logical
  `IsShown` of the library windows is what both host reads want.
- **Copy:** both payloads whole from `git archive v1.134.0`; content diffs against the tag empty apart from the
  declared icon and sound prune. The `LibKa0s icons:` line is unchanged (33 names). README credits unchanged.
- **Adopted:** B1 (FF-2) and B2 (FF-3), each in its own commit.
- **Declined:** none. **Skipped or unreached:** none.
- **Gate at the copy commit:** luacheck 0 warnings / 0 errors in 275 files; Retail 2738 passed, 0 failed,
  6 skipped; Forever 2626 passed, 0 failed, 113 skipped; `python3 -m pytest -q tools/seeds` 14 passed.
