# Evidence: Ka0s Drop Watcher (standards audit, 2026-12-30)

All commands ran from the repo root at `9419f98` on a clean tree. Unless a block says otherwise, a
count covers what `git ls-files` tracks. Every `file:line` was re-read before this file was written.

## M. Mechanical checks

| Check | Command | Result |
|---|---|---|
| Suite, Retail | `lua tests/run.lua` | exit 0, `2833 passed, 0 failed, 6 skipped, 2839 total` |
| Suite, Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua` | exit 0, `2721 passed, 0 failed, 113 skipped, 2834 total` |
| Lint | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | exit 0, `0 warnings / 0 errors in 281 files` |
| Seed tools | `pytest tools/seeds` | 14 passed |
| Complexity | `~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 80971 NLOC, 9904 functions, max CCN 15 |
| Line endings | the byte-counting check of line-endings-§7, over all 1763 tracked files, vendored included | 0 disagree with the pin |
| Cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, 281 files | 0 over 1500; largest 1385 |
| Vendored library | `diff -r --strip-trailing-cr` of LibKa0s at tag v1.150.0 against `libs/LibKa0s` | only the files the icon, sound and Forever declarations prune |
| Vendored kit | the same for `testkit/` against `tests/_kit` | empty |
| Quirks blocks | `docs/midnight-quirks.md:6-329` and `docs/forever-quirks.md:6-312` against the standard's two catalog files | both identical, stamped v2.153.1 |

Not run: the two `--jobs auto` suite runs.

Complexity drift since the newest bundle (`20261226-120846`, commit `27a803b`, 33 commits back):
NLOC +556, functions +60, maximum CCN unchanged at 15, no function crossed a threshold, no file newly
entered the band.

## P. Performance

`tests/perf.lua` prints `budget: 62 checks` and `budget: 21 checks`. Three runs in the repo each ended
exit 1, with 7 budgets over, every one on `ms`. Load average was 13 to 17 on 16 cores.

To tell the machine from the code, the 2.2.0 commit and this HEAD were exported with `git archive` into
a scratch folder and run in turn, three times each, under the same load:

| Budget (limit 32 ms) | 2.2.0, `27a803b` | HEAD, `9419f98` | Smallest, HEAD over 2.2.0 |
|---|---|---|---|
| `insights5000First` | 29.6, 31.1, 32.2 | 35.7, 53.5, 49.4 | 1.21 |
| `insights5000Pick` | 30.2, 34.0, 32.0 | 38.6, 40.9, 45.7 | 1.28 |
| `insights5000Reset` | 26.8, 29.8, 27.8 | 33.2, 36.1, 43.9 | 1.24 |
| `insights5000Changed` | 27.4, 27.8, 27.9 | 37.6, 35.2, 47.3 | 1.29 |
| `tabInsightsFirst` | 27.4, 28.0, 27.0 | 32.4, 42.2, 36.9 | 1.20 |
| `testModeOnFirst` | 41.3, 52.7, 43.7 | 57.1, 46.0, 51.0 | 1.11 |

Median over the 71 budgets above 1 ms: 1.07.

- The 2.2.0 commit also exits 1 here (1, 5 and 5 over), though its own release record passed 83 of 83.
  So the exit code says nothing about this HEAD on a quiet machine.
- The Insights frames did get slower. That is the heatmap added by `1bd8cd1` (*When items drop*), which
  re-pinned byte and call ceilings and moved no time budget. At 2.2.0 the slowest of them measured
  22.0 ms (`insights5000Pick`, `docs/automated-tests/20261226-120846/perf.txt`), so a quarter more would
  still be under 32. That is an estimate, not a measurement.

## D. The disabled state (slash-commands-§7)

Scope: the 134 authored `.lua` files the TOC loads. Registration calls (`RegisterEvent(`,
`RegisterUnitEvent(`, `RegisterMessage(`, comments included) sit in 19 of them. The stand-down:

- `core/DropWatcher.lua:146`: `for _, event in ipairs(NS.FeatureEventNames()) do DW:UnregisterEvent(event) end`
- `core/DropWatcher.lua:147`: `NS.Bus:StandDown()`
- `core/DropWatcher.lua:150`: `local failed = runAll(NS.STAND_DOWN, "stand-down step")`
- `core/LifecycleSetup.lua:70`: `NS.Lifecycle = lib:New({`, one latch with the holds `disabled` and `perf`.
- One-way hooks: `core/Compat.lua:414`, `hooksecurefunc("NotifyInspect", fn)`, and
  `core/CompatLoot.lua:343-344`, the roll popups' `OnShow` and `OnHide`. Their bodies return while stood
  down.

The ten steps, in `tests/test_disabled.lua`:

| Step | Line |
|---|---|
| 1. baseline, non-empty | `:117`, frames `:160-165` |
| 2. through the write seam | the `DISABLES` table each case runs |
| 3. empty by count and by name, from the registry | `:176-177` |
| 4. no timer armed | `:180` |
| 5. every frame hidden | `:167-172` |
| 6. every event fired anyway, reach asserted | `:191-208`; one-way hooks from `:209` |
| 7. live verbs answer, feature verbs refuse | `:260`, `:286` |
| 8. launcher | `:353` |
| 9. re-enable from current state | `:309` |
| 10. both hold orders | `:465` |

`:203` asserts reach for every event: `assertTrue(m.__fireUnconditional(NS.addon, event) >= 1, ...)`.
Steps 3, 6 and 10 each carry a `-- red under:` line.

## R. The register's triggers (DRW-09)

Scope: `core/*.lua` and `modules/*.lua` of the sibling checkouts, read with `git grep`.

| Row | Trigger | Seen |
|---|---|---|
| `:371` chat sender, tooltip reader | the send API is reshaped; a second reader with the same semantics | still three copies of the sender (Combat Trail, MultiMeters, here), as the row records |
| `:372` loot parser | a second addon reads every looter's loot | Loot History is still the only other receipt parser, and it reads the player's own |
| `:373` restriction tracker | two of three conditions | Aura Master, Consumable Master, MultiMeters and QuickComms, as the row records |
| `:374`, `:375` English words | a non-enUS locale ships; the id table is filled | `locales/` holds enUS only; `C.TRACK_TIER_BY_STRING_ID = {}` (`libs/LibKa0s/VerdictConstants.lua:164`) |
| `:376`, `:377` tooltip and side card | the rule or the card changes | neither has |
| `:378` color companion | options-ui-§17's placement sentence changes | it has not |

Issues read with `gh issue list --state all --limit 200`. #8 is the only `state:will-not-do`, a declined
feature.

## F. The findings

**DRW-27.** `docs/ARCHITECTURE.md:307-315` lists the stores: audits, reviews, automated-tests,
perf-analysis, revendor, seed-research, test-sim, settings-rework, superpowers and investigations.
`grep -c 'pre-release-checklist' docs/ARCHITECTURE.md` prints 0. `docs/pre-release-checklist/2026-12-26/`
is tracked. `:312`: "`docs/settings-rework/<date>/` (the settings panel re-looks of
`/dev-copilot:wow-settings-rework`, frozen".

**DRW-28.** `git grep -nE 'LibKa0s v1\.145\.0|revision 82, never' -- '*.md'`, leaving out the frozen
audits, reviews, re-vendor and test-run stores:

- `docs/ARCHITECTURE.md:14`: "LibKa0s v1.145.0 payload (thirty majors; media/icons pruned to the declared subset,"
- `docs/module-map.md:5`: "LibCustomGlow, LibKa0s v1.145.0 (its"
- `DEPENDENCIES.md:41`: "never called; LibKa0s-ForeverDB-1.0 is not shipped (`LibKa0s forever: no.`, LibKa0s v1.145.0)."
- `docs/testing.md:39`: "`tests/run.lua` on the vendored LibKa0s kit (`tests/_kit/`, revision 82, never edited)."
- `docs/smoke-tests.md:5254` is a dated section heading and is right as it stands.

Against `CLAUDE.md:49`, "Bundles [LibKa0s](...) v1.150.0 (MIT).", and commit `9419f98`, "Re-vendor
LibKa0s v1.150.0 (test kit 84)". Separately, `docs/performance.md:144`: "`tests/perf.lua` ends with 61
checks from `tests/perf_budgets.lua`", where the run prints `budget: 62 checks`.

**DRW-29.** `README.md:15`: "Sounds are opt-in, and nobody gets a whisper unless you click Ask or turn
on auto-ask." `README.md:119`: "No. Every whisper is a click, even with auto-ask on". Code,
`modules/AutoAsk.lua:222`: "DW-5); nothing is sent until the player clicks its Ask."

**DRW-30.** `docs/automated-tests/RESULTS.md:235-249`, with the line counts read from each release tag
by `git show <tag>:<file> | wc -l`, and from the tree today:

| File | Row | 1.1.0 | 2.0.0 | 2.1.0 | 2.2.0 | Now |
|---|---|---|---|---|---|---|
| `locales/enUS.lua` | `:235` | 1317 | 1070 | 1076 | 1079 | 1083 |
| `modules/History.lua` | `:237` | 757 | 1001 | 1001 | 1011 | 1013 |
| `modules/TestData.lua` | `:238` | 823 | 1246 | 1249 | 1249 | 1251 |
| `modules/WindowCells.lua` | `:240` | 1167 | 1194 | 1198 | 1198 | 1198 |
| `modules/WindowGroup.lua` | `:241` | 1118 | 1178 | 1209 | 1252 | 1252 |
| `tests/test_feed.lua` | `:243` | 896 | 1222 | 1222 | 1329 | 1385 |
| `tests/test_rolls_panel.lua` | `:244` | none | 1273 | 1303 | 1313 | 1313 |
| `tests/test_schema_rows.lua` | `:245` | 652 | 1034 | 1047 | 1049 | 1058 |
| `tests/test_settings_pages.lua` | `:246` | 850 | 1228 | 1231 | 1231 | 1258 |
| `tests/test_window_group.lua` | `:247` | 1040 | 1113 | 1113 | 1113 | 1113 |
| `tests/test_window_shell.lua` | `:248` | 1031 | 1298 | 1307 | 1358 | 1358 |
| `tests/wow_mock.lua` | `:249` | 979 | 1095 | 1095 | 1095 | 1095 |

`:241`: "past the 1250 line this disposition set". `:238`: "one line under the 1250 line this
disposition set". The other three band rows (`:236`, `:239`, `:242`) are at their second, second and
first release run.
