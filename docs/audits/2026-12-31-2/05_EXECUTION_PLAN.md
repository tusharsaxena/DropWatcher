# Execution plan: Ka0s Drop Watcher (standards audit, 2026-12-31, second run)

Put the deviation's id first in the commit subject.

| Row | Id | Grade | Rule | Work | State |
|---|---|---|---|---|---|
| 1.1 | DRW-31 | Low, MUST | performance-§13 | move the five ceilings in `tests/perf_budgets.lua`, with the reason beside them | ruled yes 2026-12-31, waits for the fixes step |
| 1.2 | DRW-32 | Low, MUST, derived from DRW-31 | documentation-§3 | correct the count in `docs/performance.md:144` and delete the unused ceiling | the same answer |
| 2.1 | DRW-33 | Low, MUST | standalone-windows | register the fade from `OnInitialize` | not asked; a leftover for a later change |
| 2.2 | DRW-34 | Low, MUST | documentation-§3 | drop the stale clause at `docs/ARCHITECTURE.md:394` | not asked; a leftover for the next docs sync |

- Rows 1.1 and 1.2 go in one commit, after any other change to the settings pages.
- Gate: `lua tests/perf.lua` on both client profiles with no byte, widget, frame, call or line breach, then the usual suite and lint.

Not remediation, but owed before a tag: run `lua tests/perf.lua` on a quiet machine and read `tabInsightsFirst` and
`insights5000First` first (`03_EVIDENCE.md` §P).
