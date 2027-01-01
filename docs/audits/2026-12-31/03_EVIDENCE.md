# Evidence: Ka0s Drop Watcher (standards audit, 2026-12-31)

All commands ran from the repo root at `274316c` on a clean tree. Unless a block says otherwise, a count
covers what `git ls-files` tracks. Every `file:line` was re-read before this file was written.

## M. Mechanical checks

`ka0s-bounded` is `~/.claude/dev-copilot/bin/ka0s-bounded`.

| Check | Command | Result |
|---|---|---|
| Suite, Retail | `ka0s-bounded lua tests/run.lua --jobs 4` | exit 0, `2862 passed, 0 failed, 6 skipped, 2868 total` |
| Suite, Forever | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | exit 0, `2749 passed, 0 failed, 114 skipped, 2863 total` |
| Lint | `ka0s-bounded luacheck .` | exit 0, `0 warnings / 0 errors in 286 files` |
| Seed tools | `ka0s-bounded python3 -m pytest -q tools/seeds` | 14 passed |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 81990 NLOC, 10023 functions, max CCN 15 |
| Performance | `ka0s-bounded lua tests/perf.lua` | exit 1, see §P |
| Line endings | the byte-counting check of line-endings-§7, over all 1826 tracked files, vendored included | 0 disagree with the pin |
| Cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, 286 files, then `wc -l` | 0 over 1500; largest 1385; 17 at 1000 or more |
| Vendored library | `diff -r --strip-trailing-cr` of LibKa0s at tag v1.152.0 against `libs/LibKa0s` | only the files the icon, sound and Forever declarations prune |
| Vendored kit | the same for `testkit/` against `tests/_kit` | empty |
| Quirks blocks | the vendored block of each quirks file against the standard's catalog | both identical, stamped v2.153.1 |

Complexity drift since the newest bundle (`20261226-120846`, commit `27a803b`, 69 commits back): NLOC
80415 to 81990, functions 9844 to 10023, maximum CCN unchanged at 15. Two files newly entered the
1000-1500 band: `tests/test_history.lua` (1012) and `tests/test_toast.lua` (1011). The next release run
lists them.

## P. Performance

**The five ceilings (DRW-31).** Three runs of this HEAD, two on the Retail kit profile and one on
Forever (`KA0S_KIT_CLIENT=forever`). To find the cause, three earlier commits were exported with
`git archive` into a scratch folder and run once each on the Retail profile: `0dfa0a4`, the direct
parent of the settings review; `a95aba9`, its first change; and `03cfb27`, its second.
These figures do not depend on the machine: both Retail runs of HEAD gave the same ones.

| Check | Ceiling | `0dfa0a4` | `a95aba9` | `03cfb27` | HEAD, Retail | HEAD, Forever |
|---|---|---|---|---|---|---|
| `page_general` bytes | 380400 | 375690 | 389082 | 389082 | 389082 | 389082 |
| `page_general` widgets | 26 | 25 | 28 | 28 | 28 | 28 |
| `page_general_Appearance` bytes | 498400 | 492308 | 517156 | 517156 | 517156 | 517156 |
| `page_feed` bytes | 1002700 | 982944 | 1030048 | 1044718 | 1044718 | 536433 (passes) |
| `page_alerts` bytes | 253500 | 250988 | 300308 | 302228 | 302228 | 301204 |
| `page_alerts` widgets | 21 | 20 | 25 | 25 | 25 | 25 |
| `reportList` bytes | 132500 | 131392 | 132992 | 132962 | 132962 | 103420 (passes) |
| `reportList` calls | 210 | 208 | 211 | 211 | 211 | 163 (passes) |
| `reportList` lines | 209 | 207 | 210 | 210 | 210 | 162 (passes) |

- Time on the same four pages and one report at HEAD: 0.9 to 3.0 ms. The limits are 100 ms for a page and
  32 ms for a tab or a report.
- `git show --stat a95aba9` touches no perf file, so the ceilings were never revisited.
- The first list of checks ends `budget: 61 checks, 5 over (factor 2)`; `0dfa0a4` ends `62 checks`.
- `docs/performance.md:144`: "`tests/perf.lua` ends with 62 checks from `tests/perf_budgets.lua`".
- `tests/perf_budgets.lua:125`: `page_general_Chat = { bytes = 66300, ... }`. No check of that name prints.

**Wall clock, reported and not filed.** Load average was 9 to 12.

| Check (limit 32 ms) | HEAD, Retail 1 | HEAD, Retail 2 | HEAD, Forever | `0dfa0a4` |
|---|---|---|---|---|
| `insights5000First` | 33.1 | 44.4 | 34.6 | 43.1 |
| `insights5000Pick` | 29.7 | 35.4 | 34.4 | 41.1 |
| `testModeOnFirst` | 28.2 | 38.2 | 31.7 | 34.5 |

The older commit misses the same checks, so nothing here points at a change since the last audit. That
audit traced the Insights growth to the heatmap (`1bd8cd1`).

## D. The disabled state (slash-commands-§7)

Scope: the 137 authored `.lua` files the TOC loads. Registration calls (`RegisterEvent(`,
`RegisterUnitEvent(`, `RegisterMessage(`, comments included) sit in 19 of them, as at the last audit.

- `core/DropWatcher.lua:146`: `for _, event in ipairs(NS.FeatureEventNames()) do DW:UnregisterEvent(event) end`
- `core/DropWatcher.lua:147`: `NS.Bus:StandDown()`
- `core/DropWatcher.lua:150`: `local failed = runAll(NS.STAND_DOWN, "stand-down step")`
- `core/LifecycleSetup.lua:70`: `NS.Lifecycle = lib:New({`, one latch with the holds `disabled` and `perf`.
- What stays up: AceDB's profile callbacks (`core/DropWatcher.lua:801-804`), which are setup, and the
  one-way hooks (`core/Compat.lua:414`, `hooksecurefunc("NotifyInspect", fn)`, and
  `core/CompatLoot.lua:329-330`, the roll popups' `OnShow` and `OnHide`), whose bodies return while stood
  down.
- Every `C_Timer.NewTimer` and `NewTicker` handle has a cancel in a stand-down step, and the addon sets no
  `OnUpdate` script.

The ten steps, in `tests/test_disabled.lua`:

| Step | Line |
|---|---|
| 1. baseline, non-empty | `:117`, frames `:163-168` |
| 2. through the write seam | the `DISABLES` table at `:112`, run from `:152` |
| 3. empty by count and by name, from the registry | `:179-180` |
| 4. no timer armed | `:183` |
| 5. every frame hidden | `:170-171`, surfaces `:175` |
| 6. every event fired anyway, reach asserted | `:194`, `:206`; one-way hooks `:226` |
| 7. live verbs answer, feature verbs refuse | `:263`, `:289` |
| 8. launcher and key binding | `:356` |
| 9. re-enable from current state | `:312`, `:328` |
| 10. both hold orders | `:468`, `:471` |

Steps 3, 6 and 10 each carry a `-- red under:` line (`:178`, `:204`, `:470`).

## R. The register's triggers (DRW-09)

Scope: `core/*.lua` and `modules/*.lua` of the sibling checkouts, read with `git grep`.

| Row | Trigger | Seen |
|---|---|---|
| chat sender | the send API is reshaped | it has not been |
| tooltip reader | a second roster addon reads lines with the same first-answer semantics | Better Who's `enchantIn` (`core/CompatModel.lua:118`, 2026-12-27) is a new reader with different semantics: one pass that takes a line by its words or its type, where this addon tries the typed lines first and then every line. Not fired |
| loot parser | a second addon reads every looter's loot | Loot History still reads the player's own; Pretty Chat only rewrites the strings |
| restriction tracker | two of three conditions | Aura Master, Consumable Master, MultiMeters and Quick Comms, as the row records |
| the two rows on English words | a non-enUS locale ships; the id table is filled | `locales/` holds enUS only; `C.TRACK_TIER_BY_STRING_ID = {}` (`libs/LibKa0s/VerdictConstants.lua:164`) |
| tooltip placement, side card | the rule or the card changes | neither has |
| color companion | options-ui-§17's placement sentence changes | same standard version as last time |
| DRW-30, the line band | a file passes 1400 lines, or gains a function over CCN 15 | largest 1385; none over 15 |

Issues read with `gh issue list --state all --limit 200`.

## F. The note for LibKa0s

`settings/PageEditors.lua:229`: `local say = lib and lib.__withDefault`. In `../LibKa0s`,
`grep -rln '__withDefault' . --include='*.lua' --include='*.md'` prints two ship files and four suites, and
no document.
