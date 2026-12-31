# Deviations: Ka0s Drop Watcher (standards audit, 2026-12-31)

Audited against standard **v2.153.1 (2026-12-30)** at `2a41941`.

**Verdict: minor deviations.** One new entry, Low. Nothing found can hurt a player, a SavedVariables
file or a game session, and nothing blocks a release under releasing-§2.B17. DRW-31 does keep
`tests/perf.lua` red, though, and that suite has to pass before a tag (releasing-§2.B4).

| Grade | Roots (headline) | Total incl. dependents | Roots failing a MUST |
|---|---|---|---|
| High | 0 | 0 | 0 |
| Medium | 0 | 0 | 0 |
| Low | 1 (DRW-31) | 2 | 1 |
| Info | 1 (DRW-09) | 1 | 0 |
| **Total** | **2** | **3** | **1** |

The headline counts roots only. The one dependent, DRW-32, also fails a MUST.

## Low

### DRW-31: the settings review outgrew five frame-budget ceilings, and nobody moved them

- **Rule:** performance-§13 (MUST): a scenario over a ceiling is `perf` not passing. Anti-pattern #137.
- **Where:** `tests/perf_budgets.lua:120`, `:126`, `:128`, `:152` and `:158`. The checks are
  `page_general`, `page_general_Appearance`, `page_feed`, `page_alerts` and `reportList`.
- **Cause:** `a95aba9` (2026-12-31), the owner-approved settings review. All five pass on its
  direct parent, `0dfa0a4`, and fail on it. It put three rows on Alerts, moved the load-time
  notice onto General's first tab, and made `/dw list` three lines longer. `03cfb27` added a little more, by
  writing each row's default into its tooltip.
- **Impact:** Low. The pages draw in 1 to 3 ms against a limit of 100, so no player notices. The cost is
  to the release gate: a suite that is always red cannot show the next real regression.
- **Fix:** set the five ceilings to today's figures plus about 2%, with the reason beside them. The
  growth is explained and wanted, so there is no code to change.

### DRW-32: `docs/performance.md` counts 62 budget checks; the run makes 61 (derived from DRW-31)

- **Rule:** documentation-§3 (MUST): the document describes the current tree.
- **Where:** `docs/performance.md:144`. The same commit removed General's Chat tab, and its check went
  with it. The ceiling for that tab is still in the table, unused (`tests/perf_budgets.lua:125`).
- **Fix:** write 61, and delete the unused ceiling.

## Info

### DRW-09: the deviation register, re-read (recurs every audit)

All nine rows of `## Documented deviations` are recorded deviations, accepted under their own rule and
date, and none counts here. No trigger has fired: the evidence is in `03_EVIDENCE.md` §R. No decision was
found that lives only in an issue.

## Closed since 2026-12-30

| Id | Closed by |
|---|---|
| DRW-27 | `d636a6a`: the documentation map names `docs/pre-release-checklist/` |
| DRW-28 | `7040650`: the five stale lines are corrected (one has gone stale again since: DRW-32) |
| DRW-29 | `36ad76c`: `README.md:15` ends at "unless you click Ask" |
| DRW-30 | `2de36c6` and `23b6add` split two files; `0dfa0a4` added the register row for the band |

## Not findings, for other repos

- **LibKa0s.** `settings/PageEditors.lua:229` calls `lib.__withDefault`, so that a hand-drawn table's
  tooltips say their default as every other row does. The call is guarded. No library document describes
  the member, though Quick Comms calls it too. The library should document it, or offer a public name.
- **LibKa0s.** `Item.LoadItem` still waits on a timer that cannot be canceled, as recorded on 2026-12-30.
  Drop Watcher's one call passes no callback, so no timer is armed here.

## Not measured

- The wall-clock frame budgets, because the machine was loaded. `insights5000First` missed in all three
  runs of this HEAD, so the quiet re-run should read it first (`03_EVIDENCE.md` §P).
- The Blizzard side of the `NotifyInspect` and roll popup hooks: no `wow-ui-source` checkout is beside
  this repo. The 2026-12-08 bundle checked them, and the hooks are the same.
- Anything in game. Smoke rows are the owner's.
