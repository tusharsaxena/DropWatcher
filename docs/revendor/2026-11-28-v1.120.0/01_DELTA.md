Delta: LibKa0s v1.119.0 -> v1.120.0

The payload is the LibKa0s tag `v1.120.0` (merge `26e9ee7b`, "v1.120.0, the Item Search split's
follow-ups"), copied whole into `libs/LibKa0s/` and `tests/_kit/` by commit `161927d` (task D1 of
`docs/superpowers/plans/2026-11-28-issue-fixes.md`). That commit rolled the provenance line but
wrote no bundle; this one is written after the fact, on 2026-11-28, by task A1 of
`docs/superpowers/plans/2026-11-28-audit-review-fixes.md` (audit `docs/audits/2026-11-28/`,
DRW-16). The adoption was the plan's (tasks D2 and D3), so there was no interview and no GitHub
issue.

## Base
- `CLAUDE.md` before the copy (`git show 161927d^:CLAUDE.md`): `Bundles
  [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.119.0 (MIT).`
- The newest single-tag bundle, `2026-11-28-v1.119.0`, records v1.119.0, so no base correction is
  owed. v1.120.0 is the one tag this addon vendored without a bundle (the audit's comparison:
  `vendored: 36 recorded: 35`, `unrecorded: v1.120.0`), and this bundle is it, so no span bundle.

## Per-file minors that moved
```
Verdict.lua          MAJOR "LibKa0s-Verdict-1.0", MINOR 1 -> 3  (#108 lazy stand-up, #111 read seam)
VerdictGear.lua      GEAR_MINOR 1 -> 2                          (#108 the first gear read deferred)
VerdictSettings.lua  SETTINGS_MINOR 1 -> 2                      (#107 weight slider -5..20)
Sim.lua              MAJOR "LibKa0s-Sim-1.0", MINOR 5 -> 6      (#111 Sim:Cover)
```
`git -C ../LibKa0s diff --stat v1.119.0 v1.120.0 -- LibKa0s testkit` lists seven files: the four
above and `testkit/README.md`, `testkit/framework.lua`, `testkit/vendor_sync.lua`. No file added
or removed, and `LibKa0s.xml` is unchanged.

## The library issues
- **LibKa0s#107:** the Comparison page's weight slider runs -5..20 and stretches to a stored weight
  outside that range (`VerdictSettings.lua`).
- **LibKa0s#108:** `StandUp{ lazy = true }` defers the first gear read to the first ask, which reads
  quietly; a gear event before it still announces (`Verdict.lua`, `VerdictGear.lua`).
- **LibKa0s#110:** kit revision 67: the vendor-sync cases skip a tag the sibling `../LibKa0s`
  cannot resolve, instead of failing (`testkit/vendor_sync.lua`).
- **LibKa0s#111:** the read seam: a Verdict host names only its own reads (Drop Watcher's is
  `PlayerRole`), and `Sim:Cover` wraps the engine's other reads while a simulation runs
  (`Verdict.lua`, `Sim.lua`).
- **LibKa0s#109:** the class-list seed contract moves to the library's `tools/seeds/classseeds.py`.
  `tools/` is not a vendored payload, so nothing of it lands in `libs/` or `tests/_kit/`; the host
  side is commit `aa6f0eb`.

## Diffs
`diff -rq --strip-trailing-cr` of the tag's `LibKa0s/` against `libs/LibKa0s/` and of its
`testkit/` against `tests/_kit/` is empty apart from the icon and sound files the prune removes.
The prune (the tag's `tools/prune-icons.lua`) left the 32 declared icons and no sound files (no
`LibKa0s sounds:` line), as last time, so `161927d` changes nothing under `libs/LibKa0s/media/`.

## Kit
`Kit.VERSION` 66 -> 67 (LibKa0s#110). Both payloads moved in the one commit, `161927d`.

## Consumption
Drop Watcher consumes both majors that moved. `LibKa0s-Verdict-1.0` is the verdict engine
(`core/VerdictSetup.lua`, `core/VerdictViews.lua`) and `LibKa0s-Sim-1.0` the simulator
(`core/SimSetup.lua`). The testkit is the harness.

## Contract notes
- Verdict minor 3 gives `v.R` a forwarder per read, so a read is no longer the host's function by
  identity. `161927d` re-pinned the verdict-setup read case to compare answers (a sentinel returned
  through each read) instead of function identities (the library's `docs/releasing.md`, step 8).
- Under the same major, `lib.EventsFor(client)` is what a host builds its event rows from. Drop
  Watcher's hand-kept list predated it (DropWatcher#21, commit `02c3507`).

## Blockers
None. The vendor-sync payload cases skipped (LibKa0s#110) until the `v1.120.0` tag was cut, and
pass now that it exists.

## Icons and credits
The `LibKa0s icons:` line is kept as it is; nothing in v1.120.0 adds an icon. The README credits
are unchanged.
