# Test and sim mode re-look 2026-12-31, second run: 03 Fix list (Ka0s Drop Watcher)

Nothing to fix.

## Side findings

`lua tests/perf.lua` was over its size ceilings on `page_general`, `page_general_Appearance`, `page_feed`,
`page_alerts` and `reportList` when the debug step last ran it. That is audit question DRW-31, and nothing here
moves them.

## Upstream items

None.

## Deferred carry-overs

| ID | Question id | What | Why it waits |
|---|---|---|---|
| C-1 | `SIM:2026-12-09:C-1` | The curated samples of the other kinds ship empty (`modules/SimPool.lua`, COLLECTIBLE_SAMPLES) | The owner answered `leave` for this release and nothing about it changed, so it is not asked again. P3 |
