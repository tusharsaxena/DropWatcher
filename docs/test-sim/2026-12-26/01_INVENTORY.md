# Test and sim mode re-look 2026-12-26 — 01 Inventory (Ka0s Drop Watcher)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0). It is read-only on addon code
and was run on branch `feat/2026-12-26-release` at `97f4716`, with the release's uncommitted quirks
restamps and the untracked `docs/pre-release-checklist/2026-12-26/` left as they were.

**Why now.** The owner asked on 2026-12-26 to "regenerate test/sim mode data for all addons in the
roster", ahead of a release of every addon. The last deep re-look was `docs/test-sim/2026-12-16/`
(TS2, landed and released in `2.1.0-release`). This bundle re-reads what landed since that tag over
`core/ modules/ settings/ locales/` and the TOC, the surfaces those changes reach, and what the earlier
bundles left open. The 2026-12-09 bundle remains the last whole-addon inventory.

| Commit(s) | What the player meets | Reaches test or sim data? |
|---|---|---|
| `d0d411c`, `fabbcd1` (PL-R VIRT, IR-R #162) | The Drops and History tables and both compact views lay out every entry but give frames only to the viewport's rows (`W.VirtualBand` through `NS.VirtualBand`, `core/WidgetsSetup.lua:401`; `NS.WatchBand`, `:450`) | **Yes**: test mode's 39 sample drops overflow the Drops table, and its History's 22 groups overflow on *Expand all* |
| `670c342` (CACHE) | The History tab keeps its entries per group, warmed a step at a time when the window opens | **Yes**: the test-mode log is a separate log; the cache lets go of it on a swap |
| `3487387` (CACHE+GC+IDLE) | Insights keeps its rows and their reads, keyed on the log and its groups | **Yes**: same swap |
| `8c8c67a` (review) | Test mode's sample History is built on the log's first read, not in the start frame (`modules/TestMode.lua:177-188`, `:239`) | **Yes**: the sample History's build moved |
| `981931a`, `e95c3de` (STEP, COMBAT) | The gear re-judge and the reload's feed restore run a step a frame; the login prune waits out combat | No: each runs on the real character or across a `/reload`, outside both modes (the sim's *why not* list already names them) |
| `7e1a09e` (LN-AD) | A reload's feed restore prints one *Indexing done* line under General › Chat › *Announce load-time indexing in chat* | Off in test mode by design (`FR.AnnounceEnabled`); the sim cannot reload |
| `c68d669` (IR-R) | Every game icon cropped 0.08; the compact icon zoom floored at the crop (`modules/IconStyle.lua`) | Drawn by the existing samples |
| `46bc1f7` (WT-DW) | Window titles read "Drop Watcher"; the sim panel's title "Drop Watcher - SIM" (`modules/SimPanel.lua:132`) | Yes, a label: pinned (`tests/test_sim_panel.lua:94`, `:172`) |
| `828d066` (re-vendor v1.138.0) | The folded TEST word placed by the host beside the title (`TB.MarkerPlace`), the title's point re-checked on each pass | Yes: test mode folded; smoke RV138-2 |
| `c9e0a5c` (MEASURE) | Open timers and a `timing` section in diagnostics | No |
| `74add50`, `828d066`, `d3e0ef3`, `94fd30d`, `c8ecfc1` | Re-vendors to LibKa0s v1.137.0 through v1.142.0 | Checked against the Sim document below |

## Sources

- **Standard:** v2.142.0 (2026-12-26), from the sibling `../WowAddonStandards` checkout (clean, HEAD
  `10ff37b` equal to `git ls-remote origin master`), sections found through `standards/STANDARDS.md`'s
  Sections list. `preview-mode` read whole; neighbors as the rows need: `options-ui` (§15),
  `slash-commands` (§7), `standalone-windows`, `frame-layering` (§2), `compat`, `clients`,
  `client-quirks`, `forever-quirks`, `events-frames-taint` (§11), `localization`, `savedvariables`,
  `library-stack` (§7), `testing` (§12), `automated-tests` (§5), `documentation`, `anti-patterns`
  (#97, #112, #118, #126, #128, #134).
- **Library:** LibKa0s v1.142.0. Vendored Sim minors 9 / Timeline 3 / Panel 13 / Render 8, so the Sim
  document is `git -C ../LibKa0s show v1.142.0:docs/api/Sim/version-9.3.13.8-docs.md`, the same as the
  2026-12-16 re-look. No host-contract obligation is new.
- **Clients:** `retail+forever` (`scripts/roster_clients.py DropWatcher`). TOC Retail 12.1.7, WoW
  Forever 1.60.1.
- **Documented deviations:** the edits to `docs/ARCHITECTURE.md` since the tag are module-map rows
  (the icon crop, the band); no deviation row touches test mode or the sim.
- **Earlier answers:** `docs/automated-tests/20261217-223427/ANALYSIS.md` (2.1.0) answers *Refreshed*,
  citing TS2. The 2026-12-16 bundle carried **C-1** (the curated item-kind samples ship empty) as
  Deferred.

## 1.1 What the changes draw

### The band (VIRT, #162)

Every Drops row, History row and compact card is laid out; only those crossing the viewport and its
overscan take a pooled frame, and a scroll or resize draws the ones that come into view
(`modules/CompactGroup.lua`'s `makeBand`; `modules/WindowGroup.lua`, `modules/WindowHistory.lua`).
The open card's detail card is a `measured` item placed under its row wherever the band is.
**States:** a list shorter than the viewport (every row drawn), one that overflows (the band), a scroll
inside the band (nothing redrawn) and past it, an open card scrolled away and back, a taller window,
full and compact layouts, the 200-drop cap.

### The History and Insights caches

History entries are kept per group and warmed a step at a time when the window opens on another tab;
another log (test mode's, the sim's) drops the kept entries. Insights keeps its rows keyed on the log
and its groups (`modules/WindowInsights.lua:189-269`). **States:** test mode turned on and off with
History or Insights shown or hidden, a warm cut by the hide, the stand-down or combat.

### The lazy sample History

`fill` (`modules/TestMode.lua:233`) stores `{ now, you, pool }` on the test log (`:239`);
`TM.HistoryLog` (`:177`) builds `TD.History` on the log's first read and clears the marker. The one
reader is `NS.History.Log` (`modules/History.lua:633-634`). **States:** the History tab shown first in test
mode, the window opened on Drops (the warm builds it), test mode off before any read (the log goes
unbuilt).

### Event-driven, in the player's words

1. *I scroll a long Drops list in test mode and every row is there, none blank or doubled.*
2. *I switch to History in test mode and the sample groups are there, with no hitch at the start.*
3. *After a `/reload`, chat says the drop feed's indexing is done* (live only; never in test mode).

## 1.2 The inventory

Both discovery commands re-run; the name list is unchanged since 2026-12-16 (`modules/TestMode.lua`,
`modules/TestData.lua`, `modules/Sim*.lua`, `core/SimSetup.lua`, `settings/SimVerbs.lua` and the
suites). Groups record what changed.

- **A. Test mode:** switch and handler unchanged (`NS.SetTestMode`; `/dw test`, the Master-controls
  row, the launcher, the skin picker's eye). Data sets unchanged in content: 39 sample drops over real
  pool items (`modules/TestData.lua:20-29`), the pending samples, and the 22-group History log, now
  built on first read. Session-only (`State.testHistory`, never SavedVariables).
- **B. The unlock preview:** none (explicit test mode).
- **C. The simulator:** unchanged scenarios, steps and verbs (`modules/SimScenario.lua`; host verbs
  `trade`, `roll`, `raid`, `ml`, `drop`). Its pool is the Encounter Journal's newest tier at run time
  on Retail (`modules/SimPool.lua:5-13`) and the player's own gear on WoW Forever, so the season's
  content is read live, not stored. The panel's title now reads "Drop Watcher - SIM".
- **D. One-shot previews:** the card-style previews and the skin picker's sample, unchanged.
- **E. Sample people:** unchanged; every person from `Sim.Sample`/`Sim.SampleCrowd`
  (`tests/test_sample_names.lua`, `tests/test_real_name.lua`).
- **F. Suites:** the band, `tests/test_window_span.lua` and the band cases (`fabbcd1`): the 200-drop
  cap, a scroll past and inside the band, the open card's place, *Expand all* over 1,000 kept drops,
  the compact cards (all on live data); the caches, `tests/test_history.lua` (the warm, the cache
  letting go of another log, test mode's sample log drawn and released at `:650-654`) and
  `tests/test_window_insights.lua:165`, `:203` (test mode on and off over Insights); the lazy build,
  `tests/test_test_mode.lua:203`, `:243` and `tests/test_test_mode_data.lua:274`, `:759` (the sample
  History's groups and outcomes, read through `TM.HistoryLog`) and `tests/perf_budgets.lua:59-62`
  (`testModeOnFirst`, `testModeOn`); the announce, `tests/test_load_notices.lua:85` (off in test mode).
- **G. Smoke rows:** FEED-121 (`/dw test` then a sim: scroll Drops and the compact cards, an open card
  scrolled away and back, a taller window), FEED-122 (History at a large log), FEED-127 (test mode's
  start, History's first switch and first card in test mode), RV138-2 (compact and minimized in test
  mode, TEST beside the title), LN-DW-1 (the reload's announce): each owner reported pass
  (2026-12-25) except as the sign-off table says.
- **H. Docs:** `docs/slash-dispatch.md:88-130` (what the scenarios play, the host verbs, what no
  scenario plays: the ten-minute trade warning, gear or spec changing, the reload restore and the
  login prune), `docs/scope.md:107`, `docs/known-limitations.md` (C-1), `docs/performance.md` (test
  mode's start).

## 1.4 The client split

Both clients for the band, the caches and the lazy build. WoW Forever's sample pool is the player's own
gear (no Encounter Journal there), so the same 39-drop shape draws over those items. **Currency:** the
samples name game content only through the pool, read from the running client (the journal's newest
tier on Retail at 12.1.7, own gear on WoW Forever), so they are current by construction; the curated
`COLLECTIBLE_SAMPLES` fallback (`modules/SimPool.lua:144`) still ships empty (C-1).

## 1.5 Secret values and combat

Unchanged. The History warm and the stepped restore pause in combat (`tests/test_history.lua`, the
warm's combat case; `tests/test_feed_restore.lua`); neither mode reaches combat. No new path takes a
secret value.

## 1.7 The baseline

Run on 2026-12-26 at `97f4716`, output in the session scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 281 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 2808 passed, 0 failed, 6 skipped (2814) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 2696 passed, 0 failed, 113 skipped (2809) |

Green under both profiles (the 113 WoW Forever skips are the Retail-only cases, as at 2026-12-16).
