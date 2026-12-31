# Test and sim mode re-look 2027-01-01: 01 Inventory (Ka0s Drop Watcher)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run by the pre-release chain on
`feat/2026-12-30-pre-release` at `7843988`. It covers what changed in `core/ modules/ settings/ defaults/ locales/`
and the TOC since `docs/test-sim/2026-12-31-2/` (`d6f2706`). `docs/test-sim/2026-12-09/` remains the last
whole-addon inventory.

| Commit | What the player meets | Reaches test or sim data? |
|---|---|---|
| `0901554` | Nothing: one comment in `core/SkinSetup.lua` | No |
| `4262a82` | Nothing: five names that no code read are no longer published | **Checked**: one of them, `TestData.OFF_MAIN`, was in the sample data |

`modules/`, `settings/` and `core/` changed in nothing else. `defaults/`, `locales/`, the TOC and `libs/` did not change.

## The five names

`CompactGroup.FontString`, `SideCells.EXPLAINS`, `TestData.OFF_MAIN`, `Settings.ROLE_OF_CHOICE` and
`Settings.GLOW_KNOBS`. The local value behind each is still in its file and still used there. A search of the addon and
its suites finds no reader of a published one. The samples' off-spec is still judged against Protection, from the local
`OFF_MAIN` in `modules/TestData.lua`.

## Sources

- **Standard:** v2.154.0 (2026-12-31), from the sibling checkout (clean, HEAD `e0d5927` equal to
  `git ls-remote origin master`): the same commit the last bundle graded against, so no section was read again.
- **Library:** LibKa0s v1.152.0, unchanged since that bundle.
- **Clients:** `retail+forever`. TOC 120107 and 16001.
- **Earlier answers:** C-1 is answered `leave` in the attempt file.

## 1.1 What the changes draw

Nothing new. No surface, option, state or event-driven feature was added or removed.

## 1.2 The inventory

Groups A to H are as `docs/test-sim/2026-12-31/` lists them. No data set, scenario, step or sample person changed.
TOAST-11 still has a blank Result.

## 1.4 The client split and currency

No id was added or changed on either client.

## 1.5 Secret values and combat

No path changed.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 286 files |
| `lua tests/run.lua --jobs 4` (Retail) | 2864 passed, 0 failed, 6 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2751 passed, 0 failed, 114 skipped |
| `python3 -m pytest -q tools/seeds` | 14 passed |
