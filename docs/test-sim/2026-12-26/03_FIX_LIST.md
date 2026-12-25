# Test and sim mode re-look 2026-12-26 — 03 Fix list (Ka0s Drop Watcher)

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. No addon code changed in this stage.

**Summary: 1 fix** (P3, small). The data needs no regenerating: since `2.1.0-release` the changes
that reach test mode (the virtual band, the History and Insights caches, the sample History built on
first read, the plain titles, the icon crop) are all drawn by test mode's existing samples (39 drops
that overflow the Drops table, 22 History groups that overflow on *Expand all*) and the sim's loot
steps, and are pinned by gate cases and owner-passed smoke rows (FEED-121, FEED-122, FEED-127,
RV138-2). The samples' game content is read from the running client, so it is current by construction.
The one row left is a lifecycle pin that today lives only in a measurement runner.

| ID | Priority | What | Files | Effort | Clients |
|---|---|---|---|---|---|
| TS-1 | P3 | Gate case: `/dw test`'s start leaves the sample History unbuilt, and its first read builds the 22 groups once | `tests/test_test_mode.lua` | S | Both |

## P3 — depth

### TS-1 — The sample History's build-on-first-read has no gate case

- **Closes:** L-b (02).
- **Kind:** suite-only.
- **Evidence:** `fill` stores `{ now, you, pool }` on the test log (`modules/TestMode.lua:239`) and
  `TM.HistoryLog` builds `TD.History` on the first read (`:177-188`), so test mode's start stays a
  16 ms transition (`8c8c67a`). Only `tests/perf_budgets.lua:59-62` (`testModeOnFirst`, `testModeOn`)
  watches it, and that runner is outside the gate (testing-§7). The gate's test-mode History cases
  (`tests/test_test_mode.lua:203`, `tests/test_test_mode_data.lua:274`, `:759`) read through
  `TM.HistoryLog`, so they stay green whether the build is eager or lazy.
- **Test:** "test mode: the start leaves the sample History for its first read, which builds it once".
  Count calls to `NS.TestData.History` (wrap it): `NS.SetTestMode(true)` → 0 calls and
  `NS.State.testHistory.build` is set; `NS.History.Log()` read (the History tab's source, `modules/History.lua:633`) → 1 call, the 22
  groups, `build` cleared; a second read → still 1 call; `NS.SetTestMode(false)` → `State.testHistory`
  nil. `-- red under:` `fill` building `TD.History` itself (one call at start), or `TM.HistoryLog`
  rebuilding on every read (two calls).
- **Test churn:** none. `docs/test-cases.md` and the README badge move by one case per profile.
- **Smoke:** none of its own (FEED-127 already checks the start's feel and the History tab's content).
- **Effort:** S.

## Not taken (Claude's call)

- **A smoke row for Insights alone under test mode** (C-b): `tests/test_window_insights.lua:165`,
  `:203` pin the swap both ways, and FEED-127 already walks test mode into History; a row that clicks
  one more tab adds little.
- **A *why not* line for the reload's announce:** the existing *the reload restore* entry in
  `docs/slash-dispatch.md` covers it, since the announce is the restore's own line.

## Side findings (reported, left alone)

None.

## Upstream items

None. The band is the library's `W.VirtualBand`, used as documented.

## Deferred carry-overs

- **C-1: the curated item-kind samples ship empty** (from `docs/test-sim/2026-12-09/`, carried by
  2026-12-14 and 2026-12-16). `NS.SimPool.COLLECTIBLE_SAMPLES` (`modules/SimPool.lua:144`) still holds
  no id until each is checked in the client (COLL-8); `docs/known-limitations.md` records it. The
  journal supplies the kinds on Retail, so the fallback matters only where the journal has none of a
  kind. Unchanged since 2.0.0. **DEFERRED** unless the owner takes it (it waits on in-game ids).
