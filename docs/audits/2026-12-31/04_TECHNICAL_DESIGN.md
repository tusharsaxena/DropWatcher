# Technical design: Ka0s Drop Watcher (standards audit, 2026-12-31)

One change, to a test table and one line of a document. No addon code moves.

## DRW-31: move the five ceilings

`tests/perf_budgets.lua`, the `CEIL` table. Each new byte figure is the larger of the two client
profiles plus about 2%, the file's own rule. Counts keep the small margin the table already uses.

| Row | Before | After |
|---|---|---|
| `page_general` (`:120`) | 380400 bytes, 26 widgets | 396900 bytes, 29 widgets |
| `page_general_Appearance` (`:126`) | 498400 bytes | 527500 bytes |
| `page_feed` (`:128`) | 1002700 bytes | 1065700 bytes |
| `page_alerts` (`:152`) | 253500 bytes, 21 widgets | 308300 bytes, 26 widgets |
| `reportList` (`:158`) | 132500 bytes, 210 calls, 209 lines | 135700 bytes, 213 calls, 212 lines |

- Add one dated comment naming the cause: the settings review of 2026-12-31 (`a95aba9`, `03cfb27`), with the
  old figures.
- Measure again first, on both profiles, because the fixes step may change settings pages before it gets
  here. Pin what that run prints, not this table.
- Move no time budget. Those are the owner's.

**Not chosen:** trimming the pages back under the old figures. The growth is three settings and a default
in each tooltip, all approved, and the pages draw in 3 ms or less.

## DRW-32 (derived from DRW-31): the count

- `docs/performance.md:144`: "62 checks" becomes "61 checks".
- `tests/perf_budgets.lua:125`: delete `page_general_Chat`, whose tab is gone.
