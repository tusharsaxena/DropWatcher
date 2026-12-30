# Execution plan: Ka0s Drop Watcher (standards audit, 2026-12-30)

Every item waits for the owner's ruling. None blocks a release. Put the deviation's id first in the
commit subject.

| Row | Id | Grade | Rule | Work |
|---|---|---|---|---|
| 1.1 | DRW-29 | Low, MUST | documentation-§1 | shorten the auto-ask sentence at `README.md:15` |
| 1.2 | DRW-27 | Low, MUST | documentation-§3 | name `docs/pre-release-checklist/` in the map's store list |
| 1.3 | DRW-28 | Low, MUST | documentation-§7, documentation-§3 | correct the five stale lines |
| 2.1 | DRW-30 | Low, MUST | automated-tests-§4 | split `modules/WindowGroup.lua` and `modules/TestData.lua` |
| 2.2 | DRW-30 | Low, MUST | automated-tests-§4 | add the register row for the other ten files and point their dispositions at it |

- **1.1 to 1.3** can share one commit. They need the suite only for its prose and line-ending cases.
- **2.1** is one commit per file. Gate each: both client runs of `lua tests/run.lua`, `luacheck .`, and
  the complexity suite at 0 functions over CCN 15. Then `docs/module-map.md` and the TOC.
- **2.2** goes last, so the row lists what is really left.

Not remediation, but owed before a tag: run `lua tests/perf.lua` on a quiet machine, and read the
Insights budgets first (`03_EVIDENCE.md` §P).
