# Ka0s Drop Watcher: debug coverage, plan (2026-12-31, second check)

Status: closed

Nothing to rule on. The counts are the *after* counts of DC-17 and DC-18:

| | Before, Retail | After, Retail | Before, WoW Forever | After, WoW Forever |
|---|---|---|---|---|
| Lines in a normal session | 162 | 162 | 140 | 140 |
| Lines in a steady state of 100 passes | 415 | 415 | 415 | 415 |
| Lines in the diagnostics report | 116 | 116 | 117 | 117 |

What the log can now explain: a drop whose trade estimate reads `unknown/error`. The line names the error behind it.
