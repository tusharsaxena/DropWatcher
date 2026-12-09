# Test and sim mode re-look 2026-12-09: plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. `01_INVENTORY.md`, `02_COVERAGE.md` and
`03_FIX_LIST.md` are frozen from the approval below; only this file's ledger moves.

## Approval

The fix list in `03_FIX_LIST.md` was approved on 2026-12-09 by the run lead of the 2026-12-09 addon
polish run, acting on the owner's behalf (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`). The run lead also answered the open decisions by deferring them to
Claude's best judgment; the answers are recorded below as Claude's calls.

The work lands on `feat/2026-12-09-addon-polish`, the branch the run was started on, not a
`feat/<date>-test-sim` branch (the command's branch step lets an existing run branch take precedence).

## Approved rows

TS-1, TS-2, TS-3, TS-4, TS-5 and TS-6, all six. None is dropped: each is either a MUST finding (TS-1,
TS-2), a player-visible gap with a small data-only fix (TS-3), or a cheap case or doc line that
backs a claim the addon already makes to the player (TS-4, TS-5, TS-6).

## Answers to the open decisions (Claude's calls, on the run lead's delegation)

1. **TS-2's shape: (a), pin the panel with `close = false`.** It is the shape the library's Sim minor 7
   added for exactly this rule and the standard names; (b) would be host code the library does not
   describe, and a click that ends a session silently. An idle panel still closes through `/dw sim`,
   the Sim mode box and the launcher entry.
2. **TS-3: now, as test-mode data only.** `/dw sim drop` keeps its seven words: COLL-8 (signed off)
   expects `drop reagent` to print the usage, and the verb would have nothing of these kinds to draw
   until carry-over C-1's curated ids exist.
3. **TS-1's strip text: `SIM: a simulated drop. Nothing is sent; /dw sim stop ends it.`** The
   toast's TEST text in the simulation's words, the shape the Rolls panel's and the window's SIM
   lines already take.
4. **The P3 rows: take TS-4, TS-5 and TS-6 now.** Each is small; TS-4 is the only proof behind the
   started line's promise that saved history is not touched.

## Further calls made while executing

- **Smoke rows whose expectation TS-2 changes.** SIM-20 (signed off) closes the panel with its close
  button and with Escape; both are gone, so its steps move and its Result is cleared. SIM-27 (unsigned)
  is rewritten the same way. SKIN-37 (signed off) expects the Steps panel's close mark on its title
  band; its expectation moves to the settings mark, and its Result is cleared. SKIN-47 (unsigned) is
  amended to match. SIM-10 and SIM-16 press no close mark or Escape on the panel and keep their
  sign-offs; SIM-19 closes the panel only by unticking the box and keeps its sign-off.
- **TS-3's catch-all carries no `category` on its facts.** The fix list's test said each of the four
  samples' facts carry the category; a live item of no kind carries none (the library's
  `CO.Verdict` answers `verdict = "item"`, `category = "other"` on the verdict alone, and `other` is
  not one of its kind categories), so the sample does the same and the case asserts that. The other
  three carry theirs.
- **TS-4 went green, so no new P1.** Its first run failed on `global.history` gaining `groups = {}` and
  `v = 1`; the trace showed the account log's deferred login prune (`modules/HistoryRetention.lua`)
  normalizing the empty store, armed by the simulated join's PLAYER_ENTERING_WORLD because the
  headless session had heard no real one. In game the login's own PLAYER_ENTERING_WORLD arms and runs
  it long before any simulation (a second arm is a no-op while it is pending or done), and it writes
  no simulated data, so the case fires the login's event and lets the prune run before its first
  read. With that, a planted write (`H.LogFor` answering `H.Store()` for a simulated record) turns it
  red, so it is not a case that cannot fail.
- **TS-5 went red, and the defect is fixed under it.** `01_INVENTORY.md` read the reset as ending
  test mode "through the row's default"; the composed Test mode row has none. LibKa0s's
  `MasterControls` composer takes the row's default from the spec's `defaults` (the way it takes
  `debugConsole`'s), and `settings/Panel.lua` passed no `testMode`, so Reset all settings' walk skipped
  the row and test mode outlived the reset: options-ui's Test mode bullet ("ended by *Reset all
  settings* (the row declares `default = false`)") and preview-mode's lifetime rule, a MUST. The fix
  is one key, `testMode = false`, in that spec; the DW-LY guard's pinned default for `state.testMode`
  moves from `nil` to `false` with it. Not a library gap: PremadeGroupsFilterExtension, BankLedger and
  MultiMeters pass the same key. PANEL-3 never checked test mode, so the fix owes a new smoke row,
  STATE-14, where the fix list had none.
- **TS-3's stand-ins.** The sixth boss now draws ten items; a place with fewer unused items lends the
  last ones from the same content, else the pool, as THE ITEMS already allows for an item kind's
  stand-in. Two cases that pinned every sample to its boss's own loot (`each group is one real place`,
  `test mode: on fills the test feed`) now exempt feed-only stand-ins, as they already did for the
  categorized ones.

## Rows left for later

None of the six. Carry-over C-1 (the curated kind samples ship empty) stays deferred: it waits on
in-game ids (COLL-8), not on this command.

## Result

- **Gate after the last fix:** `luacheck` 0 warnings / 0 errors in 268 files; `lua tests/run.lua`
  2655 passed, 0 failed, 6 skipped on Retail and 2543 passed, 0 failed, 113 skipped under
  `KA0S_KIT_CLIENT=forever` (2649 and 2537 at the baseline); `pytest tools/seeds` 14 passed.
- **Matrix totals, 67 rows a client.** Retail before: 51 covered by test mode, a scenario or a preview,
  9 by headless cases only, 4 gaps, 3 not applicable; after: 54, 10, 0, 3. WoW Forever before: 46, 2,
  4, 15; after: 49, 3, 0, 15. F3 (TS-1) and E5 (TS-2) are now drawn by every scenario, A8 (TS-3) by
  test mode, and M10 (TS-5) is a headless case plus STATE-14, as a lifetime rule can only be.
- **Smoke rows owed (Results blank):** SIM-28, TOAST-10, STATE-13 and STATE-14, new; SIM-20 and SKIN-37,
  whose sign-offs TS-2 cleared; SIM-27, amended.
- **Upstream:** the Sim document's stale host contract (H7, H8), already in the run's gaps file. No new
  library or standard gap.
- **Side findings:** `docs/settings-rework/` is not named in `docs/ARCHITECTURE.md`'s Documentation
  map (the settings rework run's store, left to it), filed in the run's side-findings file as DW-TS-1.
- **Release:** the next `/dev-copilot:bump-version` asks Step 1b's preview and simulation question;
  this bundle and its six commits are the evidence for a *Refreshed* answer.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | a401f23 |
| TS-2 | done | f3edb47 |
| TS-3 | done | d98bc08 |
| TS-4 | done | 89f0c7b |
| TS-5 | done | c9e3046 |
| TS-6 | done | this commit (TS-6) |
| Upstream (GAPS G-02) | done: LibKa0s v1.130.0 corrected the Sim document's host contract (LG-01); data-flow's table reads it | 88331b6 |
| GAPS G-11 | done: the composed Test mode row's own `default = false` (OptionsComposeMaster 2) replaces the host default TS-5 relied on; TS-5's case stays green | 9e1cda5 |
| GAPS G-03 | nothing owed: v2.129.0 lets a simulator whose engine reads no group or instance state waive those refusals; Drop Watcher's engine reads both (the situation, the roster), so it keeps all three refusals | none |
| GAPS G-48 | nothing owed: the refusal change binds unlock-is-preview hosts; Drop Watcher has an explicit test mode, which its simulator still refuses | none |
| GAPS G-19 | nothing owed: the ruling allows the `TEST MODE` and `TEST` words Drop Watcher's markers already use | none |
