# Summary: LibKa0s v1.130.0 -> v1.130.1

- **Moved:** from v1.130.0 (the base, read from the CLAUDE.md provenance line) to the pushed tag v1.130.1; no tag
  between. No payload file moved a minor (`files=113 moved=0`), no file or major is new, no `NEEDS_*` floor rises, no
  file behind. Kit revision 73 -> 74. No span bundle and no base correction.
- **Free with the copy (class A):** kit revision 74's runner counts and tables perf rows wider than five columns
  (KC-AT-1). Drop Watcher's `tests/perf.lua` prints five, so its runner output is unchanged.
- **Contract blockers:** none. No major moved; the kit's version-74 document keeps a five-column table byte for byte.
- **Copy:** both payloads whole from `git archive v1.130.1`; content and byte diffs empty before the prune. The tag's
  prune kept the 32 declared icons and no sounds, removing the undeclared icon files and the 362 sound files the copy
  brought back; `git status` shows nothing under `libs/LibKa0s/media/` changed against v1.130.0's pruned folder. The
  `LibKa0s icons:` line kept, README credits unchanged, no provenance split, no dead stub mirror, no README provenance
  line. `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and `docs/module-map.md:5` name v1.130.1.
- **Adopted:** nothing. The range adds no library surface (02_CANDIDATES.md lists no B or C candidate).
- **Declined:** nothing; no GitHub issue owed.
- **Skipped or unreached:** none.
- **Smoke owed:** none; no player-visible change.
- **Gate at the copy commit:** luacheck 0 warnings / 0 errors in 269 files; Retail 2668 passed, 0 failed, 6 skipped;
  Forever 2556 passed, 0 failed, 113 skipped. The test count did not move, so `docs/test-cases.md` and the README
  badge stay at 2668. Largest Lua file outside the vendored folders: 1298 lines.
