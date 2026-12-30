# Test and sim mode re-look 2026-12-30: 01 Inventory (Ka0s Drop Watcher)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), run by the pre-release chain
on `feat/2026-12-30-pre-release` at `44faddc`. It covers what changed in `core/ modules/ settings/ defaults/
locales/` and the TOC since the last re-look (`docs/test-sim/2026-12-26/`, `848c233`), and re-checks what the
earlier bundles left open. `docs/test-sim/2026-12-09/` remains the last whole-addon inventory.

| Commit | What the player meets | Reaches test or sim data? |
|---|---|---|
| `27a803b` | Nothing: History and Insights functions split | No |
| `06ee474` | The detail card's header chips are figure boxes, the label muted | Drawn by every sample's card |
| `8f94762`, `845ec3e` (LibKa0s v1.148.0, v1.149.0) | Tool window scale, which also scales the step panel | The step panel, on any scenario |
| `6460567` (DW-26A) | Tradeable quest items: a kind of their own, on by default, in gold | **Yes** |
| `1b0e4a8` (DW-26B) | 32 Darkmoon cards read `Darkmoon card`, on WoW Forever (Retail files them as Trade Goods: `Reagent`) | **Yes**: the fortieth sample drop |
| `1bd8cd1` (DW-169) | Insights' heatmap, When items drop | **Yes**: the sample History |
| `8210110` (DW-28) | The item tooltip says `Kind: Reagent`, `Kind: Quest item` | Read from the real item, not the sample |
| `f123c62`, `ab62e78` (DW-01) | Keep history for defaults to 90 days, was 30 | **Yes**: a log older than 62 days draws Insights' strips by week |

## Sources

- **Standard:** v2.153.1 (2026-12-30), from the sibling checkout (clean, HEAD `2a41941` equal to
  `git ls-remote origin master`). `preview-mode` was read again; it differs from the text the 2026-12-26 bundle
  graded (v2.142.0) only in *Kept current at every release*: the re-look comes before the bump, and
  pre-release runs it. The neighbors were not re-read in full; no finding below rests on one.
- **Library:** LibKa0s v1.150.0. Vendored Sim minors 9 / 3 / 14 / 9, `docs/api/Sim/version-9.3.14.9-docs.md`
  at that tag. Against 9.3.13.8 the only change is the step panel's tool window scale; the host owes nothing.
- **Clients:** `retail+forever`. TOC 120107 and 16001.
- **Earlier answers:** the 2026-12-26 bundle landed TS-1 and carried C-1 as deferred.

## 1.1 What the changes draw

- **The tradeable quest item.** Two words (`Quest item`, `Darkmoon card`), a gold tone, a chip, a Kind row, one
  Insights row for both. Client split: `Darkmoon card` cannot occur on Retail.
- **The strips.** Asks per day and Drops per day turn into Asks per week and Drops per week, with
  `Week of …` hovers, once the period passes 62 days (`modules/InsightsStats.lua:43`). With a 30-day default
  this took a changed setting; with 90 days every long-kept log reaches it.
- **The heatmap.** 168 cells, empty to busiest, filters and skins.
- **Event-driven, in the player's words:** *a Darkmoon card drops and the window says so.*

## 1.2 The inventory

- **A. Test mode.** Switch, handler, marker and endings unchanged. Data sets: 40 session drops
  (`modules/TestData.lua` SESSION_LISTS), one pending roll, 26 History groups from 1 to 27 days old
  (HISTORY_LISTS). Deterministic, session-only.
- **B. Unlock preview.** None.
- **C. The simulator.** Scenarios, steps, refusals and host verbs unchanged. `drop <kind>` names seven kinds, not
  the tradeable quest item (`settings/SimVerbs.lua:46`).
- **D. One-shot previews.** Card styles, message templates, skin picker: unchanged.
- **E. Sample people.** Unchanged, all the library's.
- **F. Suites.** `test_test_mode*`, `test_sim_*`, `test_window_insights`, `test_insights_*`, `test_collect_cells`.
  The five kind words, weekly strips and heatmap were pinned over invented rows, not over the samples.
- **G. Smoke rows.** STATE-13, COLL-11, COLL-12, INSIGHT-3 and INSIGHT-10 owner-passed 2026-12-29; INSIGHT-5 and
  SIM-21 owner-passed 2026-11-05.
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, `docs/known-limitations.md`, `docs/testing.md`, README.

## 1.4 The client split and currency

The samples name game content through the pool, read from the running client. The one id this run adds, 19276
(Ace of Portals), is on the addon's own Darkmoon list (`core/Constants.lua`), and COLL-11, passed by the owner on
WoW Forever on 2026-12-29, names that card. COLL-12, passed the same day, says a Darkmoon card is a reagent on
Retail, so the id is not listed there.

## 1.5 Secret values and combat

No new path takes a secret value or runs in combat. Unchanged from 2026-12-16.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 281 files |
| `lua tests/run.lua` (Retail) | 2833 passed, 0 failed, 6 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2721 passed, 0 failed, 113 skipped |
| `lua tests/perf.lua`, both clients (outside the gate) | 0 over budget |
