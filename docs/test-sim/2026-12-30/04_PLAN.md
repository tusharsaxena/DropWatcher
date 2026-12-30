# Test and sim mode re-look 2026-12-30: plan and ledger (Ka0s Drop Watcher)

Phase 2b. Files 01 to 03 are frozen; only the ledger below moves.

## Approval

`release`, the owner's standing ruling of 2026-12-28: every row the data, the scenarios, the suites, the smoke rows and
the docs can close is taken without a question. The work is on `feat/2026-12-30-pre-release`.

## Claude's calls

- **The weekly view is test mode's default, the daily one a pick away.** Under 90 days a long-kept log opens by
  week, so the sample does too. Last 30 days shows days. The other way, a second state word, would have hidden the
  view most players will have.
- **A shorter window hides the old samples.** Someone who keeps 30 days never sees weeks live, so test mode does not
  show them either. The last thirty days always show, so shortening the window in test mode still has groups to
  delete (HIST-3).
- **One quest item in Drops, by client.** Retail: `Quest item`. WoW Forever: `Darkmoon card`.
- **Ace of Portals is the curated id, on WoW Forever only.** The rule asks for an id seen in the client; COLL-11 is
  that check. The pool's build asks the client to load it, so the first `/dw sim drop questitem` finds it.
- **Test churn.** The case that held every sample inside 28 days now holds them inside 90. The stand-down case
  silences the mock's item-load timer, which is the client's side and not the addon's.
- **Ceilings.** Four more History groups raised the byte, call and frame ceilings of the History rows and two Insights
  rows in `tests/perf_budgets.lua`; three settings-page rows took a string-table growth that landed elsewhere before.
  No millisecond budget moved. On Retail `insights5000Pick` read over its milliseconds in two early runs
  (33 and 36 of 32); the following runs read 20 to 22, as the untouched tree does, with the same bytes and calls.

## Left for later

C-1, with its reason in `03_FIX_LIST.md`.

## Smoke rows owed

STATE-13 and COLL-12 (TS-2), INSIGHT-5 (TS-1, TS-3), SIM-21 (TS-4): steps or expectations changed, so their pass marks
were cleared.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the `TS5:` commit on `feat/2026-12-30-pre-release` |
| TS-2 | Done | the same |
| TS-3 | Done | the same |
| TS-4 | Done | the same |

Gate at the commit: luacheck 0/0; Retail 2836 passed, 0 failed; WoW Forever 2724 passed, 0 failed; the same with
`--jobs auto`; the seed tests pass; `lua tests/perf.lua` 0 over on both clients.
