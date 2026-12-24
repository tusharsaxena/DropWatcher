# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0, base from the CLAUDE.md provenance line (v1.141.0 was a provenance-only
  roll; payload matched); kit revision 81 unchanged. Minors moved: Toast 5 -> 6, Feed 5 -> 6, FeedModel
  9 -> 10, FeedInput 3 -> 4, Callout 8 -> 9, CalloutSettings 7 -> 8, WaypointArrow 5 -> 6,
  WaypointArrowSettings 3 -> 4. No new file or major, no cross-major skew, no span bundle, no base
  correction.
- **Declarations:** `LibKa0s icons:` (32 names) and `LibKa0s forever: no.` kept. The prune kept the 32
  declared icons, removed 362 undeclared icon and sound files and the 8 Forever-list files. No TOC change,
  no README credit change (Open Iconic, Phosphor and Game-icons still ship), no dead stub mirror, no
  provenance split.
- **Delivered free (class A):** nothing visible; Toast 6 draws and sounds as minor 5 without `alpha` or
  `channel`.
- **Blocker:** Toast 6's instance gains `SetAlpha`; `tests/test_surface_parity.lua` failed the stub after
  the copy. Fixed in the re-vendor commit: `NS.ToastStub.SetAlpha` answering 1 (`core/ToastSetup.lua`).
- **Adopted:** nothing. **Deferred** to the addon's next settings coverage pass: toast opacity, toast sound
  channel. Declined: nothing. No issue filed.
- **Gate (after the copy and the stub fix):** `lua tests/run.lua --jobs auto` 2808 passed, 0 failed,
  6 skipped (2814); `KA0S_KIT_CLIENT=forever` 2696 passed, 0 failed, 113 skipped (2809); `luacheck .`
  0/0 in 281 files; `lua tests/perf.lua` exit 0 (a first run under load average 17 went over
  `testModeOnFirst`'s wall-clock budget alone, the known flake; the re-run passed).
