# Summary: LibKa0s v1.124.0 -> v1.124.1

- **Moved:** from v1.124.0 (the base, read from the CLAUDE.md provenance line) to the pushed tag v1.124.1. Minors
  moved: WidgetsDragPlace 1 -> 2, Feed 3 -> 4, FeedModel 5 -> 6, FeedRow 4 -> 5, FeedRowFit 1 -> 2, FeedInput 2 -> 3,
  FeedPreview 1 -> 2 and Callout 6 -> 7 (Widgets key 31.4.7.18.3.8.8.7.3.2.2, Feed key 4.6.5.2.3.2, Callout key
  7.1.1.6). No file added or removed, kit revision 68 unchanged, no `NEEDS_*` floor rises. No span bundle and no base
  correction (`01_DELTA.md`).
- **Free with the copy (class A):** every payload `finite` reader now asks `issecretvalue` before it compares, so a
  secret number reads as "not a number" instead of raising. Drop Watcher drives Feed (its feed rows, where a secret
  text width is the likeliest case) and Callout. It sets no drag-handle `spec.place`, so the WidgetsDragPlace fix is
  a library-internal path here.
- **Copy:** both payloads copied whole from `git archive v1.124.1`. The content diffs were empty before the prune.
  The tag's `tools/prune-icons.lua` kept the 32 declared icons and no sounds, so nothing under `libs/LibKa0s/media/`
  changed. The `LibKa0s icons:` line is kept as it was, and so are the README credits. No provenance split, no dead
  stub mirror.
- **Contract blockers:** none. All three API documents say "No member, field or default changes", and the Feed and
  Callout ones say the consumer owes nothing. The Widgets document asks the six place-spec hosts for an unlock smoke,
  and Drop Watcher is not one of them.
- **Candidates:** none. The release adds no surface, so Steps 5 to 7 do not apply. Nothing adopted, nothing declined.
- **Re-pins:** no test pins a moved minor or version key. The bundled version was rolled in `CLAUDE.md:48`,
  `docs/ARCHITECTURE.md:14` and `docs/module-map.md:4`. Test totals did not change, so `docs/test-cases.md` and the
  README badge stay as they are.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 266 files. `ka0s-bounded lua tests/run.lua` 2618
  passed, 0 failed, 6 skipped. `KA0S_KIT_CLIENT=forever` 2506 passed, 0 failed, 113 skipped.
  `python3 -m pytest -q tools/seeds` 14 passed. Largest Lua file outside the vendored folders: 1298 lines, under the
  1500 cap.
