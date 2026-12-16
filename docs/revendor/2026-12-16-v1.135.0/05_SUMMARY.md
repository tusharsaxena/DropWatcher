# Summary: LibKa0s v1.134.0 -> v1.135.0

- **Moved:** from v1.134.0 (the base, read from the CLAUDE.md provenance line) to the local tag v1.135.0
  (`ec4c6d03`); no tag between. Four files moved a minor (Core 22, Widgets 33, WidgetsHeader 7,
  OptionsComposeMaster 4; 01_DELTA.md 3c). No file added, no major new, no `NEEDS_*` floor rises. Kit stays at
  revision 76. No span bundle, no base correction.
- **Free with the copy (class A):** the *Lock frame* tooltip's new sentence.
- **Contract blockers:** none.
- **Copy:** both payloads whole from `git archive v1.135.0`; content diffs against the tag empty apart from the
  declared icon and sound prune. The `LibKa0s icons:` line is unchanged. README credits unchanged.
- **Adopted:** B1 (R8B-GRIP), its own commit.
- **Declined:** none. **Skipped or unreached:** none.
- **Gate at the copy commit:** luacheck 0 warnings / 0 errors in 276 files; Retail 2748 passed, 0 failed,
  6 skipped; Forever 2636 passed, 0 failed, 113 skipped; `python3 -m pytest -q tools/seeds` 14 passed.
