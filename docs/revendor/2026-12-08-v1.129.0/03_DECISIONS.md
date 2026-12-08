# Decisions (2026-12-08, RV-DropWatcher)

Not an interview. The collection sweep's bundle pre-decides the adoptions (Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6, and the owner's ruling "Re-vendor adoptions: the lead decides"):
the mandated items are adopted, the other candidates are adopted when they retire host code or a deviation with no
behavior regression and are testable headless, and every decline is a row in that run's `DECLINES.md` (collated
from `plan-data/declines/DropWatcher.md`), never a GitHub issue, by the owner's mid-run ruling.

| # | Decision | Why | Commit |
|---|---|---|---|
| B1 | adopt | mandated (DW-18) | `9c5da0f` |
| B2 | adopt | mandated (ISS-LK127 sites) | `8055373` |
| B3 | adopt | retires the ShowPanel wrap, the frame hook and `NS.SimPanelFrame` | `55a887b` |
| B4 to B14 | decline | each in `DECLINES.md` with its reason and evidence | none |
| C1, C2 | decline | in `DECLINES.md` | none |
| C3 | settled | recorded reasons stand | none |

The library-absent stubs owed two members and one facade name at the copy (01_DELTA.md *After the copy*); those
were settled in the copy commit `9d4526d`, not as candidates.
