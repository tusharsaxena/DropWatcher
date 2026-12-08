# Final summary — Ka0s Drop Watcher review 2026-12-08 (written as if every check in `03_SMOKE_TESTS.md` passed)

## Headline

This cycle made Drop Watcher's failures visible. A broken loot, roster or removal sink, or a stand-down step
that raises, now runs everything else first and then reports one Lua error, where before it either vanished
into an off-by-default debug log or left later modules half torn down. Every failed whisper or announce now
says what went wrong in plain words, in chat and in the Retry tooltip, instead of an internal key or a Lua
path. The Insights tab stops recomputing on every loot event while it is on screen, and the inspect queue no
longer depends on combat-edge ordering to resume. The LibKa0s minor split with Loot History and TradeCraft
closes with the collection sweep's re-vendor.

## Counts

Critical fixed: 0, High fixed: 0, Medium fixed: 4 (F-001, F-002, F-003, F-004), Low fixed: 3 (F-005, F-006,
F-007). Deferred: F-008 — closed by the collection sweep's re-vendor commit, not by a code change here.

## Changes by theme

### A — A raise is isolated, then reported

- **What changed:** one helper, `NS.RunIsolated`, runs a list of functions, logs each failure and re-raises
  the first after the loop; the loot-parser sinks, roster change sinks, feed removal sinks and the stand-down
  and stand-up steps all use it.
- **Why it mattered:** the only loot sink could fail on every drop with no error shown; a raising stand-down
  step could leave timers and frames live while the addon reported itself disabled.
- **Findings / changes:** F-001, F-003 / C-01.
- **Files:** `core/CoreSetup.lua`, `core/DropWatcher.lua`, `modules/LootParser.lua`, `modules/Roster.lua`,
  `modules/LootFeed.lua`, `tests/test_loot_parser.lua`, `tests/test_disabled.lua`.

### B — Recompute Insights only when someone is looking

- **What changed:** a HistoryChanged burst while the Insights tab is shown costs one recompute after a short
  settle (`INSIGHTS_SETTLE`), not one per event; filter clicks still recompute at once.
- **Why it mattered:** the pass costs ~44 ms and ~5 MB at the history ceiling (offline `insightsCompute`), and
  ran once per drop or roll update during loot.
- **Findings / changes:** F-002 / C-02.
- **Files:** `modules/WindowInsights.lua`, `core/Constants.lua`, an Insights suite, optionally `tests/perf.lua`
  and `docs/performance.md`.

### C — Every send outcome is worded

- **What changed:** failure reasons have localized sentences used by chat and the Retry tooltip; Ask, Offer
  and Announce print a line when a send fails; a stored Raid/Instance channel in a party is named as the
  reason; Post my tradeables prints one summary line and paces multiple lines through the queue.
- **Why it mattered:** a failed announce printed nothing and its tooltip read `Not sent: noChannel`.
- **Findings / changes:** F-004, F-007 / C-03.
- **Files:** `locales/enUS.lua`, `locales/enUS_Tooltips.lua`, `modules/Asks.lua`, `modules/WindowCells.lua`,
  `core/DropWatcher.lua`, `tests/test_mine_cells.lua`, `tests/test_window_group.lua`, `tests/test_asks.lua`.

### D — Inspect resilience

- **What changed:** the inspect broker also wakes on a restriction change; its own-inspect flag is restored
  even if `NotifyInspect` raises.
- **Findings / changes:** F-005, F-006 / C-04.
- **Files:** `modules/Inspect.lua`, `tests/test_inspect.lua`.

## API / behavior changes

- New chat lines: `Not sent: <reason>` for a failed Ask/Offer/Announce; one Post my tradeables summary line.
- New locale keys for the failure sentences (enUS).
- A raising sink or stand step now surfaces as a Lua error (one per event/loop).
- No slash verb, SavedVariables key, schema version or default changed.

## Saved-variable / migration notes

None. No stored shape changed.

## Deprecated-API migrations

None.

## Performance impact

To be filled from the records only: the `insights.compute` bucket count per loot burst from the C-02 capture
(`docs/perf-analysis/<stamp>/`), before vs after; `tests/perf.lua` `insightsCompute` per-pass figures are
expected unchanged (the pass itself is not cheaper). No estimate is stated here.

## Test and complexity movement

- Before: Retail `2618 passed, 6 skipped, 2624 total`; Forever `2506 passed, 113 skipped, 2619 total`.
- After: the new cases from C-01…C-04 are added; `docs/test-cases.md` and the README badge moved in each
  commit that added them (testing-§5).
- Watch list: `NS.PressAsk` and `NS.PressAskML` gain one branch each; confirm at the next release run that
  neither crosses CCN 15 (the record's max is 15 today). `docs/automated-tests/RESULTS.md` is regenerated at
  release, not here.

## Known follow-ups

- F-008: re-vendor LibKa0s to the collection's tag (collection sweep, its own commit).
- Audit referral: whether opt-in auto-ask meets events-frames-taint-§11's "player's act" MUST is for the next
  standards audit, not this review.
- The 2026-11-29 automated-test record is 16 commits stale; the release run refreshes it.

## Verification evidence

- `03_SMOKE_TESTS.md` with its sign-off table filled.
- Commit range: the four commits of `04_EXECUTION_PLAN.md` on the owner's branch (to be filled).

## Suggested PR description

```
Drop Watcher: report failures instead of hiding them (review 2026-12-08)

- Sink fan-outs and stand-down/up steps isolate each call and re-raise the first error after the loop
  (NS.RunIsolated) — F-001, F-003.
- Failed whispers/announces are worded in chat and in the Retry tooltip; a mismatched Announce channel is
  named; Post my tradeables prints one line and paces its sends — F-004, F-007.
- Insights recomputes once per loot burst while shown, not once per HistoryChanged — F-002.
- Inspect queue wakes on restriction changes; its own-inspect flag survives a raise — F-005, F-006.

Gate: Retail and Forever suites 0 failed, luacheck 0/0, seeds green; docs/test-cases.md and the
[tests] badge move with the new cases.
```
