# Summary: LibKa0s v1.135.0 -> v1.137.0 (Ka0s Drop Watcher)

- **Tag:** v1.135.0 -> v1.137.0 (local tag, `19be9735`), base from the CLAUDE.md provenance line,
  cross-checked against `ca08a16` (the last payload commit). Kit revision 76 -> 78. Per-file minors in
  `01_DELTA.md` 3c: 23 files moved or are new, among them seven new files (Stepper, ForeverDBCreatures,
  ForeverDBLoad, WidgetsSearchBox, WidgetsLoading, WidgetsVirtualList, DebugLogTiming) and one new
  major (`LibKa0s-Stepper-1.0`, now thirty-two). No cross-major skew.
- **Span bundle:** none (no vendored tag unrecorded). **Base correction:** none (Step 0 ok).
- **Diffs after the copy:** content and bytes empty against the tag before the prune, both payloads.
  After it, only the undeclared icons and the `media/sounds/callout` packs (no `LibKa0s sounds:` line).
- **Delivered for free (class A):** the search box's typing debounce and clear mark on the filter
  bar; skin changes paint only shown frames; the verdict judge keeps its scorer (`SCORER_TTL` 10 s)
  and bounds its Pawn retry; the hidden-page refresh contract documented.
- **Contract blockers, fixed in the re-vendor commit only as far as the gate needed:**
  1. Search box debounce: `tests/test_window_shell.lua`, two cases now call `W.SearchFlush(box)`
     after a typed `OnTextChanged` (no `debounce = 0`).
  2. Degraded stubs (`Kit.assertSurfaceParity`): `core/DebugLogSetup.lua` gains `CancelReport` (0),
     `OpenTimer` (a timer whose `Done` does nothing), `TimingNote`, `Timings` ({}), `TimingSection`,
     `WatchLongFrames`; `settings/OptionsSetup.lua` gains `ViewSwitch` (runs `fn(ctx)`) and
     `ForgetTabs`.
  3. ForeverDB's load-scheduler frame, made at file load, hears `PLAYER_ENTERING_WORLD`:
     `tests/run.lua` `bootAddon` fires that event at `__loadFrame` and Stepper's `__idleFrame`, as the
     client does at login (disabled 2, 7 and 11 had counted it after a stand-down).
  4. Kit suite inventory: `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` in `tests/run.lua`.
  Skin repaint, VerdictGear TTL and `vendorInfo` moved no case here.
- **Icons:** `LibKa0s icons:` line kept unchanged (32 names). Prune: Open Iconic kept 30 of 225
  (195 removed), Phosphor kept 1 of 1434, Game-icons kept 1 of 4178; sound packs: all removed (none
  declared). No provenance split. **README credits:** unchanged (all three sets still ship).
  **Dead stub mirrors:** none (`__releaseChrome` absent).
- **Docs moved with the bytes:** `docs/ARCHITECTURE.md` (v1.137.0, thirty-two majors, Stepper
  unwired at the re-vendor), `docs/module-map.md` (v1.137.0), `docs/test-cases.md` regenerated (2767),
  README test badge 2767/2767.
- **Refresh file:** none.
- **Adopted in this step:** nothing. **Pre-decided for PL-R-DropWatcher:** B1-B8 (`03_DECISIONS.md`).
- **Declined:** none; no GitHub issue filed (non-interactive run).
- **Gate after the copy:** `ka0s-bounded lua tests/run.lua` Retail 2767 passed, 0 failed, 6 skipped;
  `KA0S_KIT_CLIENT=forever` 2655 passed, 0 failed, 113 skipped; both again with `--jobs auto`, same
  totals; `ka0s-bounded luacheck .` 0/0 in 277 files; `ka0s-bounded lua tests/perf.lua` exit 0;
  `python3 -m pytest -q tools/seeds` 14 passed.
