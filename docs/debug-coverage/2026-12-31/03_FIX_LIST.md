# Ka0s Drop Watcher: debug coverage, fix list (2026-12-31)

Nothing here blocks a release. The sixteen rows of `docs/debug-coverage/2026-12-30/` are built.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-17 | `DEBUG:missing:modules/TradeRules.lua:Estimate` | F5 | `modules/TradeRules.lua:156` | debug-logging-§8, errors caught |
| DC-18 | `DEBUG:missing:docs/debug.md:not-traced` | F4, F6, F7, F9 to F11 | `docs/debug.md:71` | debug-logging-§8, not traced on purpose |

| Row | Before | After, with an example | Fires | Change in the counts | Test |
|---|---|---|---|---|---|
| DC-17 | When working out the trade estimate raises an error, the addon catches it and calls the drop unknown. The drop's line reads `trade=unknown/error`, and the error's message is nowhere | `[TRADE] trade estimate raised: <the error>` | once per distinct error | none unless something raises | an estimate that raises 100 times: one line with the message; a second error: one more |
| DC-18 | Six small flows write nothing. The 2026-12-30 bundle proposed leaving them so, but the owner was never asked, so `docs/debug.md` does not list them | `docs/debug.md` gains `## Not traced on purpose` with the six, each with its reason and the date | never | none | none: documentation |

The six flows of DC-18:

- Chat lines that are not loot. The report counts them.
- Each repaint, and each pass of the bag scan that finds the same as before.
- A drop that is not good enough for a toast or for Auto-ask. Its own line gives the verdict.
- A roll you get no popup for, which opens no window.
- A click that stops the window from closing by itself. An `auto-close armed` line with no `auto-close` after it means that.
- A send held in the middle of a run of queued messages. The `[RES]` line at that moment names what stopped it.

## For LibKa0s

No new finding. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` still reaches this addon (hit in the measuring run with
logging off); it, `DEBUG:unsafe:LibKa0s/Stepper.lua:log` and `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` are already asked about
by other addons' bundles, so they are not asked again.

## Side findings

- `lua tests/perf.lua` is over its byte, widget or line ceilings for `page_general`, `page_general_Appearance`, `page_feed`, `page_alerts`
  and `reportList` (Retail; `page_general`, its Appearance tab and `page_alerts` on WoW Forever). They were over
  before these rows too (measured on the commit before), and probably come from settings rows added since the ceilings were last set.
