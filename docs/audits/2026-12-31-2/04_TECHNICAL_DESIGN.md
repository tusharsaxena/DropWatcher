# Technical design: Ka0s Drop Watcher (standards audit, 2026-12-31, second run)

## DRW-31: move the five ceilings (ruled yes)

`tests/perf_budgets.lua`, the `CEIL` table. Each byte figure is the larger of the two client profiles plus about 2%.

| Row | Before | After |
|---|---|---|
| `page_general` (`:120`) | 380400 bytes, 26 widgets | 396900 bytes, 29 widgets |
| `page_general_Appearance` (`:126`) | 498400 bytes | 527500 bytes |
| `page_feed` (`:128`) | 1002700 bytes | 1065900 bytes |
| `page_alerts` (`:152`) | 253500 bytes, 21 widgets | 308300 bytes, 26 widgets |
| `reportList` (`:158`) | 132500 bytes, 210 calls, 209 lines | 135700 bytes, 213 calls, 212 lines |

- Add one dated comment naming the cause, the settings review of 2026-12-31, with the old figures.
- Measure again first, on both profiles, and pin what that run prints. Move no time budget.

## DRW-32 (derived from DRW-31): the count

`docs/performance.md:144` reads 61, and `page_general_Chat` (`tests/perf_budgets.lua:125`) goes.

## DRW-33: register the fade in `OnInitialize`

- In `core/WidgetsSetup.lua`, wrap the block at `:274-279` in `function NS.RegisterFade()`.
- Call it once in `DW:OnInitialize` (`core/DropWatcher.lua`), after the store is made.
- `tests/test_window_fade.lua` already goes red without a registration.
- Risk: a window shown before `OnInitialize` would use the library's defaults. No window is.

## DRW-34: the line about the band

`docs/ARCHITECTURE.md:394-396`: end the sentence at "(feedback-21)" and drop the clause about the 1000-line band. The DRW-30
row already says where the file stands.
