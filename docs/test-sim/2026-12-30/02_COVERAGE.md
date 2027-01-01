# Test and sim mode re-look 2026-12-30: 02 Coverage (Ka0s Drop Watcher)

Marks as in the 2026-12-26 bundle: `T` test mode, `S` a scenario step or host verb, `K` a headless case only,
`M` a smoke row, `—` not covered, `n/a` cannot apply. State before this run's fixes; the last column names the fix.

| # | Row | Retail | WoW Forever | Suite and smoke | Fix |
|---|---|---|---|---|---|
| Q-a | A drop reading `Darkmoon card`, in gold | **T, wrongly**: Retail never shows it | T | K:test_collect_cells; M:STATE-13, COLL-12 | TS-2 |
| Q-b | A drop reading `Quest item`, in gold | — | — | K:test_collect_cells; M:COLL-11 | TS-2 (Retail) |
| Q-c | A quest item dropping, through the real engine | — | — | K:test_feed; M:COLL-11 | TS-4 (WoW Forever) |
| Q-d | One locked to classes | K | K | K:test_feed; M:COLL-13 | none |
| H-a | History and Insights rows for a lockbox, container, reagent, quest item and catch-all item | — | — | K:test_history, test_insights_stats | TS-3 |
| H-b | History and Insights rows for gear, tokens and collectibles | T | T | K; M:INSIGHT-5 | none |
| W-a | Asks and Drops per week, `Week of …` | — | — | K:test_insights_stats | TS-1 |
| W-b | Asks and Drops per day | T | T | K; M:INSIGHT-5 | kept, under Last 30 days |
| W-c | The heatmap, quiet to busy | T | T | K:test_insights_sections; M:INSIGHT-10 | pinned over the samples in TS-1's case |
| F-a | The figure-box chips | T | T | K:the detail card cases | none |
| P-a | The step panel at another Tool window scale | S:any | S:any | the library's own suite; M:FADE-13 | none |
| D-a | A Darkmoon card's and a reagent's `Kind` tooltip row | n/a: read from the real item under the pointer | n/a | K:test_collect_cells; M:COLL-10 | none |

**Totals, 12 rows a client.** Retail: 6 covered by `T` or `S` (one of them wrongly, Q-a), 1 `K` only, 4 gaps, 1
n/a. WoW Forever: 6 covered, 1 `K` only, 4 gaps, 1 n/a. After the fixes: Retail 8 covered, 1 `K` only, 1 gap
(Q-c), 2 n/a (Q-a with them). WoW Forever 9 covered, 1 `K` only, 1 gap (Q-b), 1 n/a.

The rows of the earlier bundles stand: their cases are green in the baseline.

## Event-driven features with no scenario step

- **A tradeable quest item dropping.** A host verb rather than a step, like every other kind:
  `/dw sim drop questitem` (TS-4). Why kinds are verbs is in `docs/slash-dispatch.md`.
- **Retail's quest item.** No id has been checked in that client, so the verb says there is none (C-1).

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, test mode, marker and strip, simulator, sample characters | Compliant; no change since 2026-12-26 touches them |
| preview-mode, *Kept current at every release*: Coverage | Four gaps, TS-1 to TS-4 |
| Currency | Compliant: pool items from the client, and one id checked in the client |
| Fidelity | Q-a: a word Retail cannot show (TS-2). Otherwise compliant: every scenario plays to its end |
| anti-patterns #97, #112, #118, #126, #128, #134 | None found |
