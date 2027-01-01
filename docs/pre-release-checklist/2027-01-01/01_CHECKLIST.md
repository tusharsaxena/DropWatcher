# DropWatcher: checklist, 2027-01-01

Moment: check. Standard v2.154.0. HEAD `47c732b` on `feat/2026-12-30-pre-release`. Last release: 2.2.0-release (2026-12-26), 76 commits since
(86 with merges).

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `branch.dirty` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. On `feat/2026-12-30-pre-release` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | `CLAUDE.md:49` v1.152.0 = newest remote tag v1.152.0; the payload identity suite passes in the commit gate |
| releasing-§2.B3 | Standard reference current | pass | TOC `## X-Standard:`, README badge and `CLAUDE.md` section present; both quirks stamps 2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | Commit gate at HEAD green (below). Battery `docs/automated-tests/20270101-032725/manifest.json`, release 2.3.0 at c7e6e24: lint, tests, perf and complexity `pass`, tests failed 0, complexity warnings 0, `blindFiles` 0, `crashedFiles` 0. Only files under `docs/` changed since, and `holds --step tests --version 2.3.0` prints `holds`. Its `ANALYSIS.md` records the Forever pass: 2751 passed, 0 failed |
| releasing-§2.B5 | Interface numbers current | pass | `DropWatcher.toc` 120107, 16001, the shape for `retail+forever`; Retail 120107 and Forever 16001 passed in by the pre-release run; README badges 12.1.7 and 1.60.1, `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, both expected, both stamped 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | REL-LOAD-1, `docs/smoke-tests.md:5651`: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both dates are before the tag (2026-12-26) |
| releasing-§2.B8 | No smoke debt since the tag | block | 21 checks new since 2.2.0-release, 16 with a blank Result (below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/DropWatcher --state open --label bug` with `severity:critical`, then `severity:high`: both empty, exit 0 |
| releasing-§2.B10 | Changed schema has an upgrade test | pass | Schema 19 to 20 (`core/Database.lua:491`). `tests/test_database.lua:468` seeds a store stamped 19 with a stored 30 days, runs the login and asserts 90 at the same path; `:482` keeps every other window. Both pass in the gate |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | The item tooltip fill changed after the newest capture (`docs/perf-analysis/20261210-120439/`): `CC.KindRows` (`modules/CollectCells.lua:372`), called through `RT.AddKindRows` (`modules/RowTooltip.lua:271`) from the item icon (`modules/WindowGroup.lua:459`), adds a Kind row for tradeable quest items and reagents (6460567, 1b0e4a8, 8210110). No waiver in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | After the bump. The TOC and the README top row say 2.2.0 today |
| releasing-§2.B13 | No doc drift outside the README | pass | No finding. The docs step synced at c7e6e24. `holds --step docs` names one file changed since, `docs/ARCHITECTURE.md`: the DRW-30 row the owner approved (47c732b), read here against the tree (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | After the bump (`/dev-copilot:wow-update-curseforge-project apply`). Published (`X-Curse-Project-ID` 1748054), `docs/curseforge.json` present at HEAD |
| releasing-§2.B15 | Test and sim data re-looked at | pass | The battery's `ANALYSIS.md`, `## Preview and simulation data`: Current, from `docs/test-sim/2027-01-01/`. No P1 row open in its `03_FIX_LIST.md`; one P3 (C-1) the owner answered `leave` |
| releasing-§2.B16 | README passes the README check | pass | `README.md` is unchanged since the check earlier today: 174 lines, no finding. Counter: 115, 180, 243, 143, 191, 209, 106, 218 (cap 300), configuration line 26 (`README.md:101`), total 1431 of 1500, no lead, no table. No numbered list, no placeholder; Tests badge 2864 = `docs/test-cases.md:3478`; every relative link tracked |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | `docs/audits/2026-12-31-2/02_DEVIATIONS.md` against v2.154.0: High 0, Medium 0 |
| releasing-§2.B18 | The log can explain a bug; no unsafe line | pass | `docs/debug-coverage/2027-01-01/` has no open row (`03_FIX_LIST.md`: nothing to fix; `04_PLAN.md`: closed); `holds --step debug` prints `holds`. The flows ruled out are in `docs/debug.md:134` |
| releasing-§2.W1 | Older smoke debt | warn | 22 older checks open (below) |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | Bugs: medium 0, low 0. Enhancements: 8 (below) |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last changed 2026-12-27; since then 1bd8cd1 (chart on Insights), 6460567 and 1b0e4a8 (quest item kinds), 8f94762 (Tool window scale), a95aba9 and 03cfb27 (toast rows and settings labels). Showcase: captured at 3463130 (2026-12-12), 68 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players: false`: 108 player files changed |
| releasing-§2.W5 | Seed lists against the current build | pass | `seeds.py status`: Retail `CURRENT 12.1.7.71586 (2026-12-30-retail)`, Forever `CURRENT 1.60.1.71619 (2026-12-30-forever)` |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 3 rows of the newest audit no commit names: DRW-33 still broken at HEAD (`core/WidgetsSetup.lua:274`, the fade is registered while the file loads), DRW-32 and DRW-34 already right at HEAD (below). DRW-31 closed by 9f8e345 |
| releasing-§2.W7 | Noisy debug output and small gaps | pass | No open row. Lines, Retail / Forever: normal session 162 / 140, steady state 415 / 415, report 116 / 117 |

### B4: the commit gate at HEAD

Run through `ka0s-bounded`. The two `--jobs` runs used 4 jobs, not `auto`, because this run was capped at 4.

- `lua tests/run.lua`: 2864 passed, 0 failed, 6 skipped, 2870 total
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2751 passed, 0 failed, 114 skipped, 2865 total
- `lua tests/run.lua --jobs 4`: 2864 passed, 0 failed, 6 skipped, 2870 total (4 shards)
- `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4`: 2751 passed, 0 failed, 114 skipped, 2865 total (4 shards)
- `luacheck .`: 0 warnings / 0 errors in 286 files
- `python3 -m pytest -q tools/seeds`: 14 passed

### B8: checks new since 2.2.0-release

Open:

- PANEL-15 (`docs/smoke-tests.md:456`, blank, new since tag): the indexing notice is on Master controls
- PANEL-16 (`docs/smoke-tests.md:464`, blank, new since tag): Toast opacity
- PANEL-17 (`docs/smoke-tests.md:472`, blank, new since tag): Toast sound and Sound channel
- PANEL-18 (`docs/smoke-tests.md:481`, blank, new since tag): Comparison's Defaults asks first
- PANEL-19 (`docs/smoke-tests.md:489`, blank, new since tag): every tooltip says its default
- PANEL-20 (`docs/smoke-tests.md:499`, blank, new since tag): the renamed rows and questions
- PANEL-21 (`docs/smoke-tests.md:511`, blank, new since tag): the grayed boxes say what they need
- STATE-13 (`docs/smoke-tests.md:706`, blank, id line changed since tag): test mode's sixth boss drops the sample quest item: Quest item on Retail, Darkmoon card on WoW Forever
- DIAG-6 (`docs/smoke-tests.md:859`, blank, new since tag): the debug log over a real dungeon
- COLL-12 (`docs/smoke-tests.md:2639`, blank, new since tag): the Darkmoon card sample, old History entries, Retail cards
- COLL-13 (`docs/smoke-tests.md:2647`, blank, new since tag): WoW Forever only: a tradeable quest item locked to classes
- TOAST-11 (`docs/smoke-tests.md:3516`, blank, new since tag): the TEST and SIM strips stay solid on a faint toast
- SKIN-56 (`docs/smoke-tests.md:4706`, blank, new since tag): the detail card's chips beside the Farm Session boxes
- FADE-15 (`docs/smoke-tests.md:5296`, blank, new since tag): Tool window scale names this addon's windows
- RV143-1 (`docs/smoke-tests.md:5345`, blank, new since tag): the Insights cards beside the Farm Session boxes
- RV145-1 (`docs/smoke-tests.md:5356`, blank, new since tag): the Insights bars reach close to names and numbers

Cleared: COLL-11, HIST-9, INSIGHT-10, FADE-13, FADE-14.

### B11: what changed since 2.2.0-release

105 Lua files, 32 of them vendored. The hot one is `modules/CollectCells.lua` (above); it has not changed since 8210110.
Judged not hot: the addon's own code sets no `OnUpdate` and listens to no combat log, `UNIT_AURA` or `UNIT_SPELLCAST_*` event;
`libs/LibKa0s/OptionsSkinPicker.lua` has an `OnUpdate`, but its change is the window's scale and placement;
`libs/LibKa0s/TooltipBlockRoles.lua` changed, and nothing in this addon calls that block. The toast's opacity and sound are read
as a toast shows. The full list is `hot_paths` in `facts.json`.

### B13: what was read here

No Lua file, no README and no smoke check changed since this morning's check at d748c86, which found nothing. Since then:

- `docs/ARCHITECTURE.md:385`: the DRW-30 row names fourteen files. All fourteen exist and are between 1000 and 1500 lines, and
  they are the fourteen `docs/automated-tests/RESULTS.md` marks as tracked under DRW-30. The other three files in the band
  (`modules/WindowHistory.lua`, `tests/test_history.lua`, `tests/test_toast.lua`) have not reached a third release run.
- `docs/automated-tests/RESULTS.md:236` and `:239`: the line counts, 1052 and 1099, match the files.

### W1: older open checks (22)

None is cleared. Each has a blank Result; ASK-6 has a pass on its first Result and a blank second one.

- PANEL-9 (`docs/smoke-tests.md:406`)
- PANEL-10 (`docs/smoke-tests.md:418`)
- PANEL-11 (`docs/smoke-tests.md:428`)
- PANEL-12 (`docs/smoke-tests.md:434`)
- STATE-7 (`docs/smoke-tests.md:617`)
- STATE-8 (`docs/smoke-tests.md:630`)
- STATE-9 (`docs/smoke-tests.md:643`)
- STATE-10 (`docs/smoke-tests.md:658`)
- STATE-12 (`docs/smoke-tests.md:691`)
- FEED-104 (`docs/smoke-tests.md:2121`)
- FEED-105 (`docs/smoke-tests.md:2134`)
- FEED-106 (`docs/smoke-tests.md:2147`)
- FEED-107 (`docs/smoke-tests.md:2169`)
- FEED-113 (`docs/smoke-tests.md:2276`)
- FEED-114 (`docs/smoke-tests.md:2289`)
- FEED-115 (`docs/smoke-tests.md:2297`)
- FEED-116 (`docs/smoke-tests.md:2312`)
- COLL-10 (`docs/smoke-tests.md:2615`)
- ASK-6 (`docs/smoke-tests.md:2867`)
- INSIGHT-5 (`docs/smoke-tests.md:3311`)
- SIM-21 (`docs/smoke-tests.md:3983`)
- SKIN-2 (`docs/smoke-tests.md:4359`)

### W2: open enhancements (8)

- #29 Watch every drop above the minimum quality, whatever its kind (untriaged)
- #24 Compact cards: an editor for a custom card layout (untriaged)
- #6 Droptimizer or SimC import for a "% DPS" column
- #5 Read-only interop with the PLH and PLR loot protocols
- #4 Addon comms between Drop Watcher users
- #3 Void Core and bonus-roll awareness
- #2 Tier-set and catalyst flags, and a verdict for tier tokens
- #1 Wishlist with tiers and a groupmate-looted alert

### W6: the audit's Low rows

- DRW-31, closed: 9f8e345 raised the five ceilings (`tests/perf_budgets.lua:125`, `:130`, `:132`, `:156`, `:162`), and the battery's
  perf suite is within all 82.
- DRW-32, right at HEAD: `docs/performance.md:144` says 61, and the unused ceiling is gone. No commit subject carries its id.
- DRW-34, right at HEAD: `docs/ARCHITECTURE.md:393` now says the file grew back into the band (c7e6e24). No commit subject carries its id.
- DRW-33, open: `core/WidgetsSetup.lua:274` registers the fade at load, not in `OnInitialize`. No player would notice.

### Commits since 2.2.0-release

76, each with its level in `03_VERSION.md`.
