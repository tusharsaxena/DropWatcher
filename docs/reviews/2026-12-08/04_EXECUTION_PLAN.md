# Execution plan — Ka0s Drop Watcher review 2026-12-08

Implements `02_PROPOSED_CHANGES.md` (C-01…C-04) for findings F-001…F-007. F-008 is a re-vendor, handled
by the collection sweep, not by this plan's code tasks. Work lands on the owner's branch
(versioning-git); nothing is committed, merged or pushed without the owner's instruction.

Green gate after every task (CLAUDE.md): `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua`
(both 0 failed), `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0), `python3 -m pytest -q tools/seeds`.
Every task that adds or changes a case regenerates `docs/test-cases.md` (`lua tests/run.lua --list`) and
the README `[tests]` badge in the same commit (testing-§5).

## Milestone M1 — Isolate and report (F-001, F-003)

Done when: the four loops call `NS.RunIsolated`; the new loot-parser and stand-down cases are green and red
under their stated mutations; both clients green.

| Task | Role | Implements | Files |
|---|---|---|---|
| T1.1 | lua-refactorer | C-01 helper | `core/CoreSetup.lua` |
| T1.2 | lua-refactorer | C-01 sink sites (F-001) | `modules/LootParser.lua`, `modules/Roster.lua`, `modules/LootFeed.lua` |
| T1.3 | lua-refactorer | C-01 stand runner (F-003) | `core/DropWatcher.lua` |
| T1.4 | test-author | C-01 cases | `tests/test_loot_parser.lua`, `tests/test_disabled.lua`, `docs/test-cases.md`, `README.md` |

## Milestone M2 — Worded failures (F-004, F-007)

Done when: no tooltip or chat line can show a raw reason key or Lua path; Post my tradeables prints one
line and paces its sends; tests assert the words.

| Task | Role | Implements | Files |
|---|---|---|---|
| T2.1 | ux-cleanup | C-03 strings | `locales/enUS.lua`, `locales/enUS_Tooltips.lua` |
| T2.2 | ux-cleanup | C-03 `A.FailureText` | `modules/Asks.lua` |
| T2.3 | ux-cleanup | C-03 tooltip | `modules/WindowCells.lua` |
| T2.4 | ux-cleanup | C-03 Press* failed branch, Post my tradeables (F-007) | `core/DropWatcher.lua` |
| T2.5 | test-author | C-03 cases | `tests/test_mine_cells.lua`, `tests/test_window_group.lua`, `tests/test_asks.lua`, `docs/test-cases.md`, `README.md` |

## Milestone M3 — Insights settle (F-002)

Done when: a HistoryChanged burst costs one recompute (case green, red under the mutation); filter clicks
recompute at once; `tests/perf.lua` runs (orientation only).

| Task | Role | Implements | Files |
|---|---|---|---|
| T3.1 | perf-engineer | C-02 | `modules/WindowInsights.lua`, `core/Constants.lua` |
| T3.2 | test-author | C-02 cases (+ optional `insightsBurst` scenario) | a new or existing Insights suite (e.g. `tests/test_insights_sections.lua`), `tests/perf.lua`, `docs/test-cases.md`, `README.md`, `docs/performance.md` (scenario row, if added) |

## Milestone M4 — Inspect resilience (F-005, F-006)

Done when: the lingering-Combat-type and raising-NotifyInspect cases are green and falsifiable.

| Task | Role | Implements | Files |
|---|---|---|---|
| T4.1 | lua-refactorer | C-04 | `modules/Inspect.lua` |
| T4.2 | test-author | C-04 cases | `tests/test_inspect.lua`, `docs/test-cases.md`, `README.md` |

## Milestone M5 — Cross-addon (F-008), handed off

Exit criterion: Drop Watcher's re-vendor commit to the collection's LibKa0s tag (the class-2 loop then
prints one line for the roster). Owned by `/dev-copilot:wow-revendor-libka0s` in the collection sweep; it
is its own commit and never folded into M1-M4. No edit under `libs/` or `tests/_kit/` by hand.

## Critical path and concurrency

- `core/DropWatcher.lua`: T1.3 and T2.4 → **serialize** (T1.3 first).
- `docs/test-cases.md` and `README.md`: every test-author task (T1.4, T2.5, T3.2, T4.2) → **serialize**; each
  regenerates the inventory from the tree it commits.
- `modules/Asks.lua` (T2.2) is read by C-04's pattern only; no shared edit with M4.
- **Parallelizable:** T1.1/T1.2 with T2.1-T2.3 and T3.1 and T4.1 (disjoint files). M3 and M4 are independent
  of M1/M2 except through the inventory serialization above.
- M5 can happen at any point; if it lands first, re-run the full gate before M1.

## Checkpoints

1. After M1: owner confirms a planted raising sink produces one Lua error and the feed still fills
   (the headless case), before the helper is reused elsewhere.
2. After M2: owner reads the new sentences in `locales/` (wording is a UX decision).
3. After M3: one in-client capture with the Insights tab open during loot (`03_SMOKE_TESTS.md` C-02) before
   the settle constant is considered final.
4. Before merge: `03_SMOKE_TESTS.md` signed off on Retail; sections marked *(both)* on Forever too.

## Commit strategy (one commit per task group)

1. `fix(core): isolate-and-rethrow for sink fan-outs and stand-down steps (F-001, F-003)` — T1.1-T1.4.
2. `fix(ux): word every failed send in chat and tooltip; one Post my tradeables line, paced (F-004, F-007)` — T2.1-T2.5.
3. `perf(insights): settle HistoryChanged recomputes while loot arrives (F-002)` — T3.1-T3.2.
4. `fix(inspect): resume on restriction lift; restore the notifying flag on a raise (F-005, F-006)` — T4.1-T4.2.
5. (Sweep) `RV-DW: Re-vendor LibKa0s <tag>` — M5, separate.

Each message ends with the session's attribution lines when an agent commits on the owner's instruction.
