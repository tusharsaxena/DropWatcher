# DropWatcher: checklist, 2026-12-26

Standard v2.142.0 (WowAddonStandards master 10ff37b, clean sibling checkout at origin master). HEAD 8989bdb on master when checked; the bump's Step 2 then added 27a803b (REL: complexity: split visibleDrops, WI.WarmStep and factsOf under CCN 15), the commit the release battery measured. Last tag 2.1.0-release (2026-12-17), 47 commits since. Run as `/dev-copilot:bump-version`'s Step 0b.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | `master` = default; `branch.dirty` empty (the untracked `docs/pre-release-checklist/` record left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | `CLAUDE.md:49` v1.142.0 = newest remote tag v1.142.0 (byte-identity half rides B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC `## X-Standard:` `DropWatcher.toc:12`, README badge, CLAUDE.md compliance section); quirks stamps 2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | owed | owed — Step 2 (bump-version's battery decides both halves; commit gate not run here) |
| releasing-§2.B5 | Interface numbers current | pass | `DropWatcher.toc` `## Interface: 120107, 16001`, shape matches roster `retail+forever`; Retail 120107 confirmed by the owner (`interface=120107`, 00_PLAN ruling 2026-12-26); Forever 16001 = clients-§1 table; README badges Midnight 12.1.7 / Forever 1.60.1, `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` both expected, present, stamped 2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | REL-LOAD-1 `docs/smoke-tests.md:5425`: `Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`; both cleared, dated on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since tag | pass | 21 checks new since 2.1.0-release, `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/DropWatcher --state open --label bug --label severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `NS.SCHEMA_VERSION = NS.MIGRATIONS[#NS.MIGRATIONS].to` (`core/Database.lua:481`), 19 steps at tag and HEAD; `schema.changed: false`. The one defaults change, `announce.indexing = true` (7e1a09e), is an added key AceDB fills from defaults, no migration |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | diffs from 2.1.0-release read: no OnUpdate body, combat-event handler or tooltip fill changed in own files (window and table virtualization, History/Insights caches, stepped gear re-judge and restore, the login prune waiting out combat on a timer, tab timers, icon crop, the sample History built on first read); vendored `DebugLogTiming` OnUpdate is debug-gated (`libs/LibKa0s/DebugLogTiming.lua:202-209`); TooltipBlock(Roles) changed but no host block; Stepper paused in combat |
| releasing-§2.B12 | Version named everywhere | owed | owed — Step 4 (TOC 2.1.0 = tag version) |
| releasing-§2.B13 | No doc drift outside README | pass | report-only analysis: the earlier same-day pass at ecfc8df was clean; the commits since (97f4716 README only, 1d468ec quirks stamps, 848c233 one case plus its `docs/testing.md` sentence and `docs/test-cases.md` Total 2809, the frozen `docs/test-sim/2026-12-26/` bundle, merge 8989bdb) keep every count in step and add no slash row, export or citation |
| releasing-§2.B14 | CurseForge page matches repo | owed | owed — after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (`## X-Curse-Project-ID: 1748054`), `docs/curseforge.json` present at HEAD |
| releasing-§2.B15 | Test and sim re-look | owed | owed — Step 1b |
| releasing-§2.B16 | README passes wow-readme check | pass | 173 lines; the earlier findings fixed by 97f4716: README.md:57 names `/dw profile`, README.md:101 names `/dw` (or `/dw config`); Tests badge 2809/2809 = `docs/test-cases.md` Total; Usage rows Getting started 117, The window 162, The Drops tab 206, Item kinds and lists 116, Rolling now and the Rolls panel 191, Offer, toasts and auto-ask 176, History and Insights 99, Test mode, the simulator and skins 218, config line 27, all inside documentation-§1's budgets |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks open: PANEL-9 to PANEL-12, STATE-7 to STATE-10, STATE-12, FEED-104 to FEED-107, FEED-113 to FEED-116, ASK-6 |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug severity:medium 0, severity:low 0; enhancement 7 (#24 compact card layout editor, #6 Droptimizer/SimC import, #5 PLH/PLR interop, #4 addon comms, #3 Void Core/bonus roll, #2 tier/catalyst flags, #1 wishlist) |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last 2026-12-12; visual commits since: c68d669 (icon art cropped 0.08), 46bc1f7 (window titles), d0d411c/fabbcd1 (virtualized tables and compact views), d7404452 (search boxes' clear mark), 828d066/c8ecfc1 (LibKa0s v1.138.0/v1.142.0 looks). Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players: false` (core/, modules/, settings/, defaults/, libs/LibKa0s/, README.md, TOC changed) |

### B8: checks new since 2.1.0-release (21, all cleared)

FEED-120 to FEED-127, WT-1, RV138-1, RV138-2, IR138-1 to IR138-7, FU-BAND-1, LN-DW-1, REL-LOAD-1 (`why`: new since tag).

### W1: older open checks (18), by theme

- Panel PANEL-9 to PANEL-12; State STATE-7 to STATE-10, STATE-12
- Feed FEED-104 to FEED-107, FEED-113 to FEED-116; Ask ASK-6

### B11: files changed since 2.1.0-release (89; 55 vendored)

Own files read: modules/Window*.lua, Compact*.lua (VirtualBand drawing, tab timers), modules/FeedJudge.lua, FeedRejudge.lua, FeedRestore.lua (stepped re-judge and restore, load notice), modules/History*.lua, Insights*.lua (caches, login prune that waits out combat on a timer), modules/TestMode.lua (sample History on first read), core/*Setup.lua (icon crop, titles), defaults/Profile.lua (`announce.indexing`); none touches an OnUpdate body, a combat-event handler (loot and roll events are not combat events) or a tooltip fill. Vendored: DebugLogTiming gate :202-209, TooltipBlock unused by the host, Stepper paused in combat.

### Commits since 2.1.0-release

47 commits; see `03_VERSION.md`.
