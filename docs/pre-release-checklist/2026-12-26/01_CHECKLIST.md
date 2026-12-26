# DropWatcher: checklist, 2026-12-26

Standard v2.142.0 (WowAddonStandards master 10ff37b, clean sibling checkout at origin master). HEAD 083197d (REL: pre-release record after the bump and the CurseForge sync) on master, pushed. Last tag 2.1.0-release (2026-12-17), 50 commits since. Re-run of releasing-§4 step 7, after the bump (9511248), the push and the CurseForge sync; rewrites the earlier same-day record for the current HEAD.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | `master` = default; `branch.dirty` empty (the record folder left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | `CLAUDE.md:49` v1.142.0 = newest remote tag v1.142.0; byte-identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC `## X-Standard:` `DropWatcher.toc:12`, README badge, CLAUDE.md compliance section); quirks stamps 2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | **Bump:** `docs/automated-tests/20261226-120846/manifest.json` (committed in 9511248, measured 27a803b, `release: 2.2.0`): lint pass 0/0 over 281 files, tests pass 2809/0/6, perf pass 10 scenarios 83/83 budgets, complexity pass 0 warnings, max CCN 15, blindFiles 0, crashedFiles 0. **Check:** commit gate at HEAD 083197d (record files in place, CRLF), through `~/.claude/dev-copilot/bin/ka0s-bounded`: `lua tests/run.lua --jobs auto` 2809 passed, 0 failed, 6 skipped; `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` 2697 passed, 0 failed, 113 skipped; `luacheck .` 0 warnings / 0 errors in 281 files; `python3 -m pytest -q -p no:cacheprovider tools/seeds` 14 passed. The payload byte-identity suite `tests/test_vendor_sync.lua` (testing-§11) passes inside it (B2) |
| releasing-§2.B5 | Interface numbers current | pass | `DropWatcher.toc` `## Interface: 120107, 16001`, shape matches roster `retail+forever`; Retail 120107 confirmed by the owner (`interface=120107`, Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/00_PLAN.md` *Rulings*); Forever 16001 = clients-§1 table; README badges Midnight 12.1.7 / Forever 1.60.1, `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` both expected, present, stamped 2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | REL-LOAD-1 `docs/smoke-tests.md:5421`, its Result `:5425`: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`; both cleared, dated on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since tag | pass | 21 checks new since 2.1.0-release, `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/DropWatcher --state open --label bug --label severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `NS.SCHEMA_VERSION = NS.MIGRATIONS[#NS.MIGRATIONS].to` (`core/Database.lua:481`), 19 steps at tag and HEAD; `schema.changed: false`. The one defaults change, `announce.indexing = true` (7e1a09e), is an added key AceDB fills from defaults, no migration |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | diffs from 2.1.0-release read: no OnUpdate body, combat-event handler or tooltip fill changed in own files; 27a803b only splits `visibleDrops` (`modules/WindowHistory.lua:355`), `WI.WarmStep` (`modules/WindowInsights.lua:282`) and `factsOf` (`modules/InsightsStats.lua:161`), behavior unchanged, none a hot path; 9511248 and 083197d change version strings and docs only; vendored `DebugLogTiming` OnUpdate is debug-gated (`libs/LibKa0s/DebugLogTiming.lua:202-209`); TooltipBlock(Roles) changed but no host block; Stepper paused in combat |
| releasing-§2.B12 | Version named everywhere | pass | `DropWatcher.toc:5` `## Version: 2.2.0`; README Version History top row `README.md:166` 2.2.0, 2026-12-26; `core/Namespace.lua:8` `NS.version = "2.2.0"`; no version badge; `git grep '"2.1.0"'` over code, TOC and README: nothing |
| releasing-§2.B13 | No doc drift outside README | pass | report-only analysis: the same-day full pass at 8989bdb was clean; since then 27a803b (local helpers, comments cite no path), 9511248 (version 2.2.0 in `docs/scope.md`, `tests/test_slash.lua`, the battery bundle and its `docs/automated-tests/RESULTS.md` row) and 083197d (this record only, `git diff --stat 9511248 HEAD`: 5 files under `docs/pre-release-checklist/2026-12-26/`) keep every count in step (tests 2809 = Tests badge = `docs/test-cases.md` Total); `git grep '\b2\.1\.0\b'` over live docs names no current version |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (`DropWatcher.toc:13` `## X-Curse-Project-ID: 1748054`), `docs/curseforge.json` present at HEAD. After the 2.2.0 bump was on master and pushed, the lead ran `/dev-copilot:wow-update-curseforge-project apply`: the save PUT answered 200 with the new row, the public page shows 2.2.0 dated 2026-12-26, name, slug and summary match, and no other managed source changed since the 2026-12-24/25 sync (Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/CF_SYNC.md:25`; its *Second pass* section `:41` confirms DropWatcher's README unchanged since, only `docs/pre-release-checklist/` moved). No browser opened by this run |
| releasing-§2.B15 | Test and sim re-look | pass | `docs/automated-tests/20261226-120846/ANALYSIS.md:109` *Preview and simulation data*, `:127` refreshed by the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`, 848c233 TS-1) |
| releasing-§2.B16 | README passes wow-readme check | pass | 174 lines; README unchanged since 9511248, whose only README change after the same-day full pass is the 2.2.0 Version History row (`README.md:166`, bulleted with `<br>-`, no numbered list, no placeholder); `README.md:57` names `/dw profile`, `README.md:101` names `/dw` (or `/dw config`); Usage rows unchanged: Getting started 117, The window 162, The Drops tab 206, Item kinds and lists 116, Rolling now and the Rolls panel 191, Offer, toasts and auto-ask 176, History and Insights 99, Test mode, the simulator and skins 218, config line 27 |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks open: PANEL-9 to PANEL-12, STATE-7 to STATE-10, STATE-12, FEED-104 to FEED-107, FEED-113 to FEED-116, ASK-6 |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug severity:medium 0, severity:low 0; enhancement 7 (#24, #6, #5, #4, #3, #2, #1) |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last 2026-12-12; visual commits since: c68d669 (icon art cropped 0.08), 46bc1f7 (window titles), d0d411c/fabbcd1 (virtualized tables and compact views), d740445 (search boxes' clear mark), 828d066/c8ecfc1 (LibKa0s v1.138.0/v1.142.0 looks). Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players: false` (core/, modules/, settings/, defaults/, libs/LibKa0s/, README.md, TOC changed) |

### B8: checks new since 2.1.0-release (21, all cleared)

FEED-120 to FEED-127, WT-1, RV138-1, RV138-2, IR138-1 to IR138-7, FU-BAND-1, LN-DW-1, REL-LOAD-1 (`why`: new since tag).

### W1: older open checks (18), by theme

- Panel PANEL-9 to PANEL-12; State STATE-7 to STATE-10, STATE-12
- Feed FEED-104 to FEED-107, FEED-113 to FEED-116; Ask ASK-6

### B11: files changed since 2.1.0-release (89; 55 vendored)

Own files read: modules/Window*.lua, Compact*.lua (VirtualBand drawing, tab timers; 27a803b's helpers in WindowHistory and WindowInsights), modules/FeedJudge.lua, FeedRejudge.lua, FeedRestore.lua (stepped re-judge and restore, load notice), modules/History*.lua, Insights*.lua (caches, login prune that waits out combat on a timer; 27a803b's `mineFacts`/`theirsFacts`), modules/TestMode.lua (sample History on first read), core/*Setup.lua (icon crop, titles), defaults/Profile.lua (`announce.indexing`); none touches an OnUpdate body, a combat-event handler (loot and roll events are not combat events) or a tooltip fill. Vendored: DebugLogTiming gate :202-209, TooltipBlock unused by the host, Stepper paused in combat.

### Commits since 2.1.0-release

50 commits (63 with merges); see `03_VERSION.md`. The last three: 27a803b (complexity split), 9511248 (Release 2.2.0), 083197d (the earlier same-day record, rewritten here).
