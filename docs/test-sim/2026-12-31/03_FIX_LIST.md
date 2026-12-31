# Test and sim mode re-look 2026-12-31: 03 Fix list (Ka0s Drop Watcher)

One P1, closed in this run (`04_PLAN.md`). One old carry-over stays open.

| ID | Priority | What | Kind | Clients |
|---|---|---|---|---|
| TS-1 | P1 | A sample or simulated toast's TEST or SIM strip fades with Toast opacity, down to 10% | standard (the marker) | Both |

- **TS-1.** Closes O-b. `modules/Toast.lua`, where the toast's two strips are made. New with Toast opacity (`a95aba9`),
  never released. The strips ignore the toast's opacity; a live toast has none, so nothing changes for it. Test:
  `at a low Toast opacity the TEST and SIM strips stay solid` (`tests/test_toast.lua`). Smoke: TOAST-11.

## Left as they are

- **The window's strips under Master opacity.** They fade with the whole window, whose fade in and out runs on the same
  opacity: a strip that ignored it would appear before the window and stay after it. Unchanged since Master opacity
  exists, and the same in every Ka0s window, so it would be the library's to change. A toast has no fade, so TS-1 has
  no such cost.

## Side findings

`lua tests/perf.lua` is still over its size ceilings on `page_general`, `page_general_Appearance`, `page_feed`,
`page_alerts` and `reportList`, as the debug step reported. This run's change moves none of them.

## Upstream items

None.

## Deferred carry-overs

| ID | Question id | What | Why it waits |
|---|---|---|---|
| C-1 | `SIM:2026-12-09:C-1` | The curated samples of the other kinds ship empty (`modules/SimPool.lua`, COLLECTIBLE_SAMPLES) | The owner answered `leave` for this release and nothing about it changed, so it is not asked again. P3 |
