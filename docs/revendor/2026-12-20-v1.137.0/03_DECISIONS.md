# Decisions: LibKa0s v1.137.0 (Ka0s Drop Watcher)

Non-interactive run: Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` pre-decides the
adoptions (`01_AUDIT.md` sections 4-6, `04_EXECUTION_PLAN.md` M4, `M4_REVENDOR_STEP.md`). No
interview; no GitHub issue is filed by this step.

| Candidate | Decision | Source |
|---|---|---|
| B1 VirtualList | adopt: PL-R-DropWatcher | 01_AUDIT.md section 5, DropWatcher row 1 |
| B2 Stepper (stepper, WhenIdle) | adopt: PL-R-DropWatcher | 01_AUDIT.md DW rows 4, 5; S-2 |
| B3 LoadingState | adopt: PL-R-DropWatcher | 01_AUDIT.md DW row 5 |
| B4 OpenTimer / WatchLongFrames / TimingSection | adopt: PL-R-DropWatcher | 01_AUDIT.md section 4 step 4 |
| B5 perf_budget.lua scenarios | adopt: PL-R-DropWatcher | 01_AUDIT.md section 4 step 3 |
| B6 fontPreload / skinPickerWarm idle | adopt: PL-R-DropWatcher | S-2, X-7, X-8 |
| B7 Kept tabs | adopt: PL-R-DropWatcher | X-1 (settings pages in budget scope, owner ruling) |
| B8 stepReports / CancelReport | adopt: PL-R-DropWatcher | X-9, S-1 |
| ForeverDB / IconBrowser / Feed modules | settled, not adopted | `docs/ARCHITECTURE.md` (DropWatcher#19) |

Any candidate PL-R-DropWatcher does not take is recorded there as "deferred, out of scope for this
run"; none is filed as an issue by this run.
