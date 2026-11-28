# Summary: LibKa0s v1.119.0 -> v1.120.0

- **Moved:** v1.119.0 (base, from the CLAUDE.md provenance line) to the tag v1.120.0. Minors:
  Verdict 1 -> 3, VerdictGear 1 -> 2, VerdictSettings 1 -> 2, Sim 5 -> 6; kit revision 66 -> 67
  (`01_DELTA.md`). No span bundle and no base correction.
- **Written late:** the re-vendor commit `161927d` carried no bundle. The 2026-11-28 audit filed
  that as DRW-16, and this bundle closes it.
- **Reached the addon for free:** LibKa0s#107 (the weight slider's range, on the Comparison page
  drawn from `V.Settings`) and LibKa0s#110 (kit revision 67's vendor-sync skip).
- **Contract blockers:** none. One re-pin in the re-vendor commit itself: Verdict minor 3's per-read
  forwarders (`01_DELTA.md`, *Contract notes*).
- **Icons:** the `LibKa0s icons:` line kept; the prune left the 32 declared icons and no sounds. No
  README credit changed.
- **Adopted** (decided by the plan, tasks D1 to D3 of
  `docs/superpowers/plans/2026-11-28-issue-fixes.md`; no interview, no issue):
  - `161927d` D1: the re-vendor itself, with the verdict-setup read case re-pinned.
  - `02c3507` D2a: the verdict instance's event rows come from `lib.EventsFor` of both clients
    (DropWatcher#21).
  - `ea0b9d8` D2b: the instance stands up lazily at OnEnable; the provisional read, `NS.VerdictFresh`
    and the host's quiet-gear flags go (LibKa0s#108).
  - `4514c64` D2c: the verdict host names only `PlayerRole`, `Sim:Cover` guards the engine's reads,
    and the compat reads that duplicated the engine's are deleted (LibKa0s#111). The compat family
    went from 132 shims to 100.
  - `aa6f0eb` D2d: the class-list seed contract leaves Drop Watcher for LibKa0s `tools/seeds`
    (LibKa0s#109); the class sentinels become item-class and skill-line sentinels.
  - `77cb9a8` and `bf08c0c` D3: characterization cases, then `RT.FlushOverlaps`, `buildMembers` and
    `RC.Left` split into named helpers to max CCN 15 (DropWatcher#20). These ride the same run but
    are not adoptions of the payload.
- **Declined:** none. **Unreached:** none.
