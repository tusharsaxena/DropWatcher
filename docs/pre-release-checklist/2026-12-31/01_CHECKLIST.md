# DropWatcher: checklist, 2026-12-31

Moment: check. Standard v2.153.1. HEAD `4e8f520` on `feat/2026-12-30-pre-release`. Last release: 2.2.0-release (2026-12-26), 30 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `branch.dirty` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. On `feat/2026-12-30-pre-release`, not pushed |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | `CLAUDE.md:49` v1.150.0 = newest remote tag v1.150.0; the payload identity suite passes in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | TOC `## X-Standard:` (`DropWatcher.toc:12`), README badge and `CLAUDE.md` section present; both quirks stamps 2.153.1 = current |
| releasing-§2.B4 | Four-suite battery | block | **Commit gate at HEAD: green** (see below). **Battery: none for 2.3.0**; `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0". It waits for `CCN:modules/TestData.lua:TD.History` (`modules/TestData.lua:1252`, CCN 18 where a release allows 15, from today's trial) and the six blocking debug questions (B18) |
| releasing-§2.B5 | Interface numbers current | pass | `DropWatcher.toc:1` 120107, 16001, shape fits `retail+forever`; Retail 120107 passed in by the pre-release run (`retail=120107`), Forever 16001 = clients-§1 table; README badges 12.1.7 and 1.60.1, `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, both expected, both stamped 2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | REL-LOAD-1 `docs/smoke-tests.md:5560`: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both dates are before the tag (2026-12-26), so this build's load is not recorded |
| releasing-§2.B8 | No smoke debt since the tag | block | 12 checks new since 2.2.0-release, 7 with a blank Result: STATE-13, COLL-12, COLL-13, SKIN-56, FADE-15, RV143-1, RV145-1 (below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/DropWatcher --state open --label bug` with `severity:critical`, then `severity:high`: both empty, exit 0 |
| releasing-§2.B10 | Changed schema has an upgrade test | pass | Schema 19 to 20 (`core/Database.lua:491`). `tests/test_database.lua:468` seeds a store stamped 19 with a stored 30 days, runs the login and asserts 90 at the same path; the next case keeps every other window. `tests/test_history_retention.lua:190` covers the prune. All pass in the gate |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | The item tooltip fill changed after the newest capture (`docs/perf-analysis/20261210-120439/`): `CC.KindRows` (`modules/CollectCells.lua:372`), run by `itemEnter` (`modules/WindowGroup.lua:478`), now judges and adds a Kind row for tradeable quest items and reagents (6460567, 1b0e4a8, 8210110). No OnUpdate or combat event handler changed. No waiver in the attempt file; the owner may give one |
| releasing-§2.B12 | Version named everywhere | owed | After the bump. Today the TOC, `core/Namespace.lua:8` and the README top row all say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | Unanswered findings DRW-27, DRW-28, three `DEAD:` and one `DOCS:` question, plus one new finding nobody was asked about: `docs/debug.md:101` (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | After the bump (`/dev-copilot:wow-update-curseforge-project apply`). Published (`DropWatcher.toc:13`), `docs/curseforge.json` present at HEAD |
| releasing-§2.B15 | Test and sim data re-looked at | block | Read from the release battery's `ANALYSIS.md`, and there is no 2.3.0 battery yet (B4). The re-look itself is done: `docs/test-sim/2026-12-30/03_FIX_LIST.md` has no P1 row, and its four gaps are closed in 6e097df |
| releasing-§2.B16 | README passes the README check | block | 174 lines; layout, badges, budgets (Usage 1343 of 1500) and links pass. Four unanswered findings: `README.md:15` (DRW-29), `:63`, `:73`, `:89` (three `README:` questions) |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | `docs/audits/2026-12-30/` against v2.153.1: High 0, Medium 0 |
| releasing-§2.B18 | The log can explain a bug; no unsafe line | block | `docs/debug-coverage/2026-12-30/` still covers the tree (`holds`); all six blocking rows, DC-1 to DC-6, are unanswered and unbuilt, read at HEAD (below) |
| releasing-§2.W1 | Older smoke debt | warn | 22 older checks open (below) |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | Bugs: medium 0, low 0. Enhancements: 8 (#29, #24, #6, #5, #4, #3, #2, #1). #29, filed 2026-12-30, is untriaged |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last changed 2026-12-27; since then: 1bd8cd1 (heatmap on Insights), 6460567 and 1b0e4a8 (Quest item and Darkmoon card), 8210110 (tooltip Kind row), 8f94762 (Tool window scale). Showcase: captured at 3463130 (2026-12-12), 50 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players: false`: 61 player files changed |
| releasing-§2.W5 | Seed lists against the current build | warn | `seeds.py status`: Retail CURRENT 12.1.7.71586, Forever CURRENT 1.60.1.71619. Forever is validated; the Retail bundle is derived but still has one unruled flag, so its check is not closed (`SEED:retail:shipped:enum:ITEM_CLASS:TRADEGOODS`) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 4: DRW-27 (documentation map), DRW-28 (stale versions and counts), DRW-29 (README auto-ask sentence), DRW-30 (twelve long files carried too long) |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | 10 open rows: 8 missing (DC-7 to DC-14), 2 noise (DC-15, DC-16) (below). Lines, Retail / Forever: normal session 138 / 116, steady state 515 / 515, report 113 / 114 |

### B4: the commit gate at HEAD

- `lua tests/run.lua`: 2836 passed, 0 failed, 6 skipped, 2842 total
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2724 passed, 0 failed, 113 skipped, 2837 total
- The same two with `--jobs auto`: 2836 passed, 0 failed, 6 skipped, 2842 total (16 shards); 2724 passed, 0 failed, 113 skipped, 2837 total (16 shards)
- `ka0s-bounded luacheck .`: Total: 0 warnings / 0 errors in 281 files
- `python3 -m pytest -q tools/seeds`: 14 passed in 0.28s

### B8: checks new since 2.2.0-release

Open, each with a blank Result:

- STATE-13, `docs/smoke-tests.md:644`: id line changed since the tag; the sample quest item reads Quest item on Retail, Darkmoon card on WoW Forever
- COLL-12, `docs/smoke-tests.md:2566`: new; the Darkmoon card sample, old History entries, Retail cards
- COLL-13, `docs/smoke-tests.md:2574`: new; WoW Forever: a tradeable quest item locked to classes
- SKIN-56, `docs/smoke-tests.md:4624`: new; the detail card chips beside the Farm Session boxes
- FADE-15, `docs/smoke-tests.md:5214`: new; Tool window scale names this addon's windows
- RV143-1, `docs/smoke-tests.md:5263`: new; the Insights cards beside the Farm Session boxes
- RV145-1, `docs/smoke-tests.md:5274`: new; the Insights bars reach close to names and numbers

Cleared: COLL-11, HIST-9, INSIGHT-10, FADE-13, FADE-14.

### B11: what changed since 2.2.0-release

59 Lua files, 30 of them vendored. The hot one is `modules/CollectCells.lua` (above); `modules/RowTooltip.lua` changed in comments
only. Judged not hot: no `OnUpdate` body changed in any file, own or vendored; the loot path (`libs/LibKa0s/VerdictFacts.lua`,
`VerdictCollect.lua`, `core/VerdictViews.lua`) runs on loot and roll events, which are not combat events; the Insights heatmap
(`libs/LibKa0s/ChartsHeatmap.lua`, `modules/InsightsRows.lua`) is drawn on an open tab, and its hover text is a chart's; settings,
skin and test-mode files run on a click. The full list is `hot_paths` in `facts.json`.

### B13: doc findings

- `DRW-27` (`docs/ARCHITECTURE.md:307`)
- `DRW-28` (`docs/ARCHITECTURE.md:14`)
- `DEAD:core/TextParse.lua:StatLine` (`core/TextParse.lua:138`)
- `DEAD:core/Constants.lua:SLOT_KIND` (`core/Constants.lua:439`)
- `DEAD:modules/CompactGroup.lua:MonoString` (`modules/CompactGroup.lua:218`)
- `DOCS:modules/InsightsStats.lua:PACKED` (`modules/InsightsStats.lua:137`)
- New, not asked yet: `docs/debug.md:101` says one line is written "per automatic ask sent with the messaging edge's answer". The
  code only prompts and logs `prompted, waiting for your click` (`modules/AutoAsk.lua:253`).

The full analysis ran today at 4ac65d5, and only the attempt file changed since (`git diff --stat 4ac65d5..HEAD`). This run
repeated the mechanical part: every file directly under `docs/` has a row in the documentation map, `docs/pre-release-checklist/` is the one
folder it leaves out (DRW-27), every path a comment cites resolves here or in the repo it names, and the test count (2836) agrees
in the gate, `docs/test-cases.md` and the README badge.

### B16: README findings

- `DRW-29` (`README.md:15`)
- `README:the filter bar and search box` (`README.md:73 (code: modules/WindowFilterBar.lua:102)`)
- `README:the message wording` (`README.md:89 (code: settings/SchemaRows.lua:454 and :483)`)
- `README:Tool window scale` (`README.md:63 (code: settings/Panel.lua:92)`)

The full check ran today at 387b10b and `README.md` has not changed since. This run repeated the word counter (longest sub-section
218 of 300), the numbered-list check and the placeholder check: nothing new.

### B18: rows that block

- `DEBUG:unsafe:modules/LootFeed.lua:add` (`modules/LootFeed.lua:313`)
- `DEBUG:missing:modules/Window.lua:UpdateVisibility` (`modules/Window.lua:859`)
- `DEBUG:missing:modules/Window.lua:maybeAutoOpen` (`modules/Window.lua:995`)
- `DEBUG:missing:modules/Pending.lua:linger` (`modules/Pending.lua:88`)
- `DEBUG:missing:modules/History.lua:Clear` (`modules/History.lua:832`)
- `DEBUG:missing:core/DropWatcher.lua:OnInitialize` (`core/DropWatcher.lua:779`)

### W1: older open checks (22)

- Settings panel: PANEL-9 to PANEL-12 (`docs/smoke-tests.md:407`, `:419`, `:429`, `:435`)
- State: STATE-7 to STATE-10, STATE-12 (`:555`, `:568`, `:581`, `:596`, `:629`)
- Feed: FEED-104 to FEED-107, FEED-113 to FEED-116 (`:2048`, `:2061`, `:2074`, `:2096`, `:2203`, `:2216`, `:2224`, `:2239`)
- Collectibles, asks, skins: COLL-10 (`:2542`), ASK-6 (`:2794`), SKIN-2 (`:4277`)
- Re-opened today by the test-mode work (6e097df): INSIGHT-5 (`:3238`), SIM-21 (`:3901`)

### W7: rows that do not block

- `DEBUG:missing:diagnostics:pending` (`modules/Diagnostics.lua:521`)
- `DEBUG:missing:core/DropWatcher.lua:PressAsk` (`core/DropWatcher.lua:204`)
- `DEBUG:missing:modules/Pending.lua:OnStartRoll` (`modules/Pending.lua:348`)
- `DEBUG:missing:modules/AutoAsk.lua:Consider` (`modules/AutoAsk.lua:175`)
- `DEBUG:missing:modules/TradeTimer.lua:sweep` (`modules/TradeTimer.lua:182`)
- `DEBUG:missing:modules/LootFeed.lua:add:trim` (`modules/LootFeed.lua:309`)
- `DEBUG:missing:modules/HistoryRetention.lua:LoginPrune` (`modules/HistoryRetention.lua:218`)
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (`core/SkinSetup.lua:600`)
- `DEBUG:noise:modules/Pending.lua:update` (`modules/Pending.lua:240`)
- `DEBUG:noise:core/DropWatcher.lua:OnSharedFeatureEvent` (`core/DropWatcher.lua:74`)

### Commits since 2.2.0-release

30, each with its level in `03_VERSION.md`.
