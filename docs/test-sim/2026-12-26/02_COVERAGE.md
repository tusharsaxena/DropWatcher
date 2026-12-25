# Test and sim mode re-look 2026-12-26 — 02 Coverage (Ka0s Drop Watcher)

Rows are 01's 1.1 plus a re-check of the 2026-12-16 rows. Marks: `T` test mode, `S:<scenario>#<step>` a
scenario step, `K:<file>:<line>` a headless case, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot
apply. Every row is the same on Retail and WoW Forever (the pool differs, the drawing does not), so
one column stands for both.

## The band (VIRT, #162)

| # | Row | Test mode | Scenario | Suite | Smoke |
|---|---|---|---|---|---|
| B-a | Drops overflows its viewport: every row there as it scrolls, none blank or doubled | T (39 sample drops overflow the default 560 height) | S:raid#loot (grows past it) | K:test_window_span (live, the 200-drop cap) | M:FEED-121 |
| B-b | An open card keeps its place scrolled away and back | T | S: any loot step | K:test_window_span ("the open detail card keeps its place") | M:FEED-121 |
| B-c | Compact cards overflow and band | T | S: any | K:test_window_span (compact at the cap) | M:FEED-121 |
| B-d | History *Expand all* over many groups draws the viewport alone | T (22 sample groups) | n/a (a session's log is short) | K:test_window_span (1,000 kept drops) | M:FEED-122 (live) |
| B-e | A list shorter than the viewport draws every row | T (test mode off: the player's short feed) / T (a filter narrowing the samples) | S: an early loot step | K:test_window_span ("with no height every Drops row draws") | — (no row needed: the pre-band look) |

## The caches

| # | Row | Test mode | Scenario | Suite | Smoke |
|---|---|---|---|---|---|
| C-a | History switches to the sample log on `/dw test` and back on off, kept entries let go | T | S: any (the session's log) | K:test_history:650-654; K:test_history (another log let go) | M:FEED-127 |
| C-b | Insights shows the sample on `/dw test` and the player's on off | T | S: any | K:test_window_insights:165, :203 | M:FEED-127 (History), — for Insights alone |
| C-c | The warm stops at the hide, the stand-down, pauses in combat | n/a (both modes end or refuse there) | n/a | K:test_history (the warm's stop case) | M:FEED-122 |

## The lazy sample History

| # | Row | Test mode | Scenario | Suite | Smoke |
|---|---|---|---|---|---|
| L-a | The sample History's groups and outcomes, read through the first read | T | n/a (the sim keeps its own log) | K:test_test_mode:203, K:test_test_mode_data:274, :759 | M:FEED-127 |
| L-b | `/dw test`'s start builds no History; the first read builds it once | T (no hitch at start) | n/a | **only `tests/perf_budgets.lua:59-62`**, a measurement runner outside the gate (testing-§7) | M:FEED-127 ("no hitch") |

## Labels and the fold

| # | Row | Test mode | Scenario | Suite | Smoke |
|---|---|---|---|---|---|
| T-a | The sim panel reads "Drop Watcher - SIM" | n/a | S: any | K:test_sim_panel:94, :172 | — (a label) |
| T-b | Compact and minimized in test mode, TEST beside the title, centered together | T | S: any (SIM) | the fold-marker cases (2026-12-16 TS-1) | M:RV138-2 |
| T-c | Every sample icon cropped 0.08; the compact zoom floored | T | S: any | the crop cases (`c68d669`) | the IR-R smoke rows |

## The announce

| # | Row | Test mode | Scenario | Suite | Smoke |
|---|---|---|---|---|---|
| A-a | The reload's *Indexing done* line, and none in test mode | n/a (off in test mode by design) | n/a (a session cannot cross a `/reload`) | K:test_load_notices:85, :137 | M:LN-DW-1 |

## The 2026-12-16 rows, re-checked

All 21 rows a client from 2026-12-16 stand: the fold's TEST MODE / SIM word (now placed by
`TB.MarkerPlace`, smoke RV138-2), the fade under test mode and the sim (FADE-12), the compact fit. The
cases are green in today's baseline. **Fidelity:** the test log's shape (`{ v, groups }`) is what
`NS.History` reads; no data set names a removed option; every scenario plays to its end (the
`test_sim_*` suites are green).

## Totals

| Class | Rows (14 new, the same on both clients) |
|---|---|
| Covered by `T`/`S`, pinned by a gate case | 12 |
| Covered by `T`, pinned only outside the gate | 1 (L-b) |
| `n/a` in both modes, `K`+`M` | 1 (A-a; C-c is `K`+`M` with n/a modes too) |
| Gap (`—`) | 0 |

## Event-driven features with no scenario step

- **The reload's announce (LN-AD).** No step: a session cannot cross a `/reload`. `docs/slash-dispatch.md`
  already lists *the reload restore* among what no scenario plays and why, and the announce is that
  restore's own line, so the existing *why not* covers it.
- **The stepped gear re-judge and restore, the login prune.** Already listed there (your own gear
  changing, the reload restore, the login prune).

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, *Preview / test mode* (session-only, combat, the row, the launcher, the picker) | Compliant, unchanged; the sample History stays session-only (savedvariables). |
| preview-mode, the marker and *Where the strip sits* (#97, #118) | Compliant; the folded word is the fold's marker, placed by the host (RV138-2). |
| preview-mode, *A display fades in and out* (#134) | Compliant (2026-12-16). |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant: samples are pool items the client holds; C-1's curated fallback ships empty rather than invented. |
| preview-mode, *The in-game simulator* (Compat routing, `Unwrapped()`, refusals, nothing sent, no SavedVariables, clean stop, the step panel on every start, #112, #126) | Compliant, unchanged; Sim 9.3.13.8 host contract, nothing new. |
| preview-mode, *Sample characters* (#128) | Compliant. |
| preview-mode, *Kept current at every release*: Coverage | The band, the caches and the lazy build are all drawn by test mode's existing data (39 drops, 22 groups) and pinned; one lifecycle pin lives outside the gate (L-b, fix list TS-1). |
| Currency | Current by construction (the journal's newest tier on Retail, own gear on WoW Forever, read at run time). |
| Fidelity | Compliant. |
| testing-§7, §12 | L-b's only pin is a measurement runner, which the gate does not run; TS-1 moves the lifecycle half into a gate case. |
