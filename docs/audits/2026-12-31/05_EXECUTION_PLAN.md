# Execution plan: Ka0s Drop Watcher (standards audit, 2026-12-31)

The item waits for the owner's ruling. Put the deviation's id first in the commit subject.

| Row | Id | Grade | Rule | Work |
|---|---|---|---|---|
| 1.1 | DRW-31 | Low, MUST | performance-§13 | move the five ceilings in `tests/perf_budgets.lua`, with the reason beside them |
| 1.2 | DRW-32 | Low, MUST, derived from DRW-31 | documentation-§3 | correct the count in `docs/performance.md:144` and delete the unused ceiling |

- Both go in one commit, after any other change to the settings pages in the same pass.
- Gate: `lua tests/perf.lua` on both client profiles with no byte, widget, frame, call or line breach, then
  the usual suite and lint.

Not remediation, but owed before a tag: run `lua tests/perf.lua` on a quiet machine and read
`insights5000First` first (`03_EVIDENCE.md` §P).
