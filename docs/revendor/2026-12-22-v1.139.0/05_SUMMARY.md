# Summary: LibKa0s v1.138.0 -> v1.139.0 (Ka0s Drop Watcher)

- **Tag:** v1.138.0 -> v1.139.0 (local tag, `d4f23162`), base from the CLAUDE.md provenance line,
  cross-checked against `828d066` (the last payload commit). Kit revision 81 -> 81 (unchanged).
  Per-file minors in `01_DELTA.md` 3c: TooltipBlock 5, TooltipBlockRoles 2, WidgetsReorder 9,
  WidgetsReorderPool 2, WidgetsVirtualBand 2, ExportWindow 4, OptionsTabbed 6, and one new file,
  ExportChat 1. No new major. No cross-major skew.
- **Span bundle:** none. **Base correction:** none (Step 0 ok).
- **Diffs after the copy:** content and bytes empty against the tag before the prune, both payloads.
- **Delivered for free (class A):** the band never redraws inside its own pass (the owner's
  `WidgetsVirtualBand.lua:272` error on looting a skinned item).
- **Contract blocker, fixed in the re-vendor commit only as far as the gate needed:**
  `settings/OptionsSetup.lua`'s degraded stub gains `H.KeepOwn` and `H.KeepDefer` (OptionsTabbed 6,
  `Kit.assertSurfaceParity`).
- **Declarations:** `LibKa0s icons:` (32 names) and `LibKa0s forever: no.` kept unchanged. The prune
  removed the undeclared icons, the sound packs and the seven Forever files again after the whole copy;
  the tree is as at v1.138.0 apart from the moved files. No provenance split. **README credits:**
  unchanged (all three sets still ship). **Dead stub mirrors:** none.
- **Docs moved with the bytes:** `docs/ARCHITECTURE.md` and `docs/module-map.md` (v1.139.0).
  `docs/test-cases.md` and the README test badge unchanged (the inventory did not move: 2802).
- **Refresh file:** none.
- **Adopted in this step:** nothing. **Declined:** none; no GitHub issue filed (non-interactive run).
  B1, B2 deferred, out of scope.
- **Gate after the copy:** Retail and Forever `lua tests/run.lua` 2802 passed / 0 failed / 6 skipped
  (Retail) and 2690 / 0 / 113 (Forever), both also with `--jobs auto`; luacheck 0/0 in 280 files;
  `tests/perf.lua` exit 0 on both profiles (Retail needed a rerun: the wall-clock `ms` of
  `testModeOnFirst` and the `insights5000` scenarios went over 32 ms under a machine load average near
  20 from parallel workers; the same overs reproduce on an extract of `master`, and every deterministic
  figure is identical to master's); `python3 -m pytest -q tools/seeds` 14 passed.
