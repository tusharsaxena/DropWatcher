# Ka0s Drop Watcher: debug coverage, plan (2026-12-31)

Status: closed

The owner approved both rows on 2026-12-31, as recommended. They are in one commit. The check was run again after it:
`docs/debug-coverage/2026-12-31-2/`, which has the counts before and after.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-17 | `DEBUG:missing:modules/TradeRules.lua:Estimate` | yes, 2026-12-31 | an error in the trade estimate leaves its message | - | dfb66e2 |
| DC-18 | `DEBUG:missing:docs/debug.md:not-traced` | yes, 2026-12-31 | none: documentation | - | dfb66e2 |

DC-17 has no smoke row: the line needs an error in the estimate, and a player has no way to cause one. The test is named by the
start of its case in `tests/test_debug_rows.lua` (without `debug: `), and was seen failing before the change.
