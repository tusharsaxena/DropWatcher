# Summary: LibKa0s v1.132.0 -> v1.133.0

- **Moved:** from v1.132.0 (the base, read from the CLAUDE.md provenance line) to the local tag v1.133.0
  (`07813e50`); no tag between. Payload minors: DebugLogWindow 6 (DebugLog key 24.17.2.6). No major is new, no
  `NEEDS_*` floor rises. Kit revision 75, unchanged. No span bundle, no base correction.
- **Free with the copy (class A):** the debug console's stock minimize mark and fold (LK-139, ruling D9).
- **Contract blockers:** none (`01_DELTA.md` 3g). No suite here pins the console's title-bar offsets, order,
  minimum width or `MODULES.DebugLogWindow`, so no re-pin was owed.
- **Copy:** both payloads whole from `git archive v1.133.0`; content diffs against the tag empty apart from the
  declared icon and sound prune. The `LibKa0s icons:` line gains `expand` (33 names); the prune kept 33 icons and
  removed the undeclared rest and every sound. README credits unchanged (no set added or removed).
- **Adopted:** none in this range; the main window's move onto the stock mark is item MIN-DW, its own commit.
- **Declined:** none. **Skipped or unreached:** none.
- **Gate at the copy commit:** luacheck 0 warnings / 0 errors in 274 files; Retail 2713 passed, 0 failed,
  6 skipped; Forever 2601 passed, 0 failed, 113 skipped; `python3 -m pytest -q tools/seeds` 14 passed.
