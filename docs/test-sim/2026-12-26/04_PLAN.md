# Test and sim mode re-look 2026-12-26: plan and ledger (Ka0s Drop Watcher)

Phase 2b. Files 01 to 03 are frozen from approval on; only the ledger below moves.

## Approval

The owner asked for every roster addon's test and sim data to be refreshed for the 2026-12-26 release
and said "use your best judgement for this, dont wait for my approval". The run lead recorded the
rulings in Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: for Drop Watcher,
**TS-1 taken**. The work ran on the release branch, `feat/2026-12-26-release`.

## Rows

| ID | Ruling | Reason |
|---|---|---|
| TS-1 | Taken | Moves a pin that only `tests/perf_budgets.lua` held, outside the gate, into the gate. |
| C-1 (carry-over) | Deferred | The curated item-kind samples still need each id checked in the client (COLL-8), as `03_FIX_LIST.md` records. |

The two rows `03_FIX_LIST.md` lists under *Not taken* stay not taken, for the reasons it gives.

## Claude's calls during the build

- **The case passes before and after.** Test mode's start already defers the build (`8c8c67a`), so
  this case pins behavior the code already has. It goes red if `fill` builds `TD.History` itself
  (one call at the start) or if `TM.HistoryLog` rebuilds on every read (two calls).
- **The group count is `#NS.TestData.HISTORY`**, the 22 groups, read from the data rather than
  hard-coded, as the neighboring History case does.

## Smoke rows owed

None. FEED-127 already checks how the start feels and what the History tab shows.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the `TS3-1:` commit on `feat/2026-12-26-release` |

Gate at the commit: Retail and WoW Forever each 0 failed (totals in the run report), the same with
`--jobs auto`, luacheck 0 warnings / 0 errors, the seed tests passing. `docs/test-cases.md` and the
README badge moved by one case, to 2809.

The next `/dev-copilot:bump-version` asks Step 1b's question. This bundle and its commit are the
evidence for a *Refreshed* answer.
