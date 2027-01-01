# Evidence: Ka0s Drop Watcher (standards audit, 2026-12-31, second run)

All commands ran from the repo root at `1f1f258` on a clean tree. Unless a block says otherwise, a count covers
what `git ls-files` tracks. Every `file:line` was re-read before this file was written.

## M. Mechanical checks

`ka0s-bounded` is `~/.claude/dev-copilot/bin/ka0s-bounded`.

| Check | Command | Result |
|---|---|---|
| Suite, Retail | `ka0s-bounded lua tests/run.lua --jobs 4` | exit 0, `2864 passed, 0 failed, 6 skipped, 2870 total` |
| Suite, Forever | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | exit 0, `2751 passed, 0 failed, 114 skipped, 2865 total` |
| Lint | `ka0s-bounded luacheck .` | exit 0, `0 warnings / 0 errors in 286 files` |
| Seed tools | `ka0s-bounded python3 -m pytest -q tools/seeds` | 14 passed |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 82037 NLOC, 10028 functions, max CCN 15 |
| Performance | `ka0s-bounded lua tests/perf.lua` | exit 1, see §P |
| Line endings | the byte-counting check of line-endings-§7, over all 1842 tracked files, vendored included | 0 disagree with the pin |
| Cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, 286 files, then `wc -l` | 0 over 1500; largest 1385; 17 at 1000 or more |
| Vendored library | `diff -r --strip-trailing-cr` of LibKa0s at tag v1.152.0 against `libs/LibKa0s` | only the undeclared icons, the ten Forever data files and the voice packs |
| Vendored kit | the same for `testkit/` against `tests/_kit` | empty |
| Re-vendor records | the two listings of audit-review-history | 62 tags vendored, none unrecorded |
| Quirks blocks | each vendored block looked up in the standard's catalog file | both identical, stamped v2.154.0 |
| Documentation counts | the greps in the map's own rows | shims 101, messages 11, commands 35, open probes 34: all as stated |

Complexity drift since the newest bundle (`20261226-120846`, commit `27a803b`, 78 commits back): NLOC 80415 to 82037,
functions 9844 to 10028, maximum CCN unchanged at 15. Two files newly in the 1000-1500 band:
`tests/test_history.lua` (1012) and `tests/test_toast.lua` (1011). The next release run lists them.

## S. Save boxes

Scope: every tracked `.lua` outside `libs/` and `tests/_kit/`.
`git grep -nE '"EditBox"|InputBoxTemplate|OnEditFocusLost|OnEnterPressed|SaveBox|DropSaveDrafts|SearchBox|MultiLineEditBox'`
gives these sites in shipped code:

- `modules/DetailCard.lua:744`: `e.box = CreateFrame("EditBox", nil, frame)`, followed at `:747` by
  `e.box:SetMultiLine(true)`. Its button at `:726` is `L["Send"]`.
- `modules/DetailCard.lua:756`: `e.box:SetScript("OnEnterPressed", function() sendEditor(e) end)`. `sendEditor` sends
  the text and stores nothing.
- `modules/WindowFilterBar.lua:734`: `local eb = NS.MakeSearchBox(host, 180, {`. Its focus-lost hook at `:739` writes a debug line.
- `settings/SchemaRows.lua:256`: `dialogControl = "EditBox"`, on the Messages page.
- `core/SkinSetup.lua:715` names `"EditBox"` in a list of skin members, and `core/WidgetsSetup.lua` wraps the search box.

No hit for `SaveBox` or `DropSaveDrafts`.

## P. Performance

Three runs: Retail twice and Forever once. Load average was 14 to 17.

| Check | Ceiling (bytes, widgets, calls, lines) | Retail, both runs | Forever |
|---|---|---|---|
| `page_general` | 380400, 26 widgets | 389082, 28 | 389082, 28 |
| `page_general_Appearance` | 498400 | 517156 | 517156 |
| `page_feed` | 1002700 | 1044947 | passes |
| `page_alerts` | 253500, 21 widgets | 302228, 25 | 301204, 25 |
| `reportList` | 132500, 210 calls, 209 lines | 132962, 211, 210 | passes |

- The first list ends `budget: 61 checks`; `docs/performance.md:144` says "ends with 62 checks".
- `tests/perf_budgets.lua:125`: `page_general_Chat = { bytes = 66300, ... }`. No check of that name prints.

**Wall clock, reported and not filed.** The limit is 32 ms for each.

| Check | Retail 1 | Forever | Retail 2 |
|---|---|---|---|
| `testModeOnFirst` | 40.7 | 48.3 | 33.2 |
| `tabInsightsFirst` | 37.6 | 46.4 | 37.2 |
| `insights5000First` | 34.4 | 41.8 | 37.4 |
| `insights5000Pick` | under | 35.8 | 35.4 |
| `insights5000Reset` | under | 32.2 | under |
| `insights5000Changed` | under | 42.3 | under |

Their bytes, frames and calls are all under their ceilings. Shipped code changed in five files since the last
audit (tooltip words, one string table, one comment, one error line), and none is on these paths. A quiet re-run should read
`tabInsightsFirst` and `insights5000First` first.

## F. DRW-33

- `core/WidgetsSetup.lua:274`: `if W and W.RegisterFade then`, and `:275`: `W.RegisterFade(addonName, function()`, at
  the file's top level.
- standalone-windows, *Fading in and out*: "The addon registers its config once, in `OnInitialize`".
- `:276-277` read `NS.addon.db.profile.general` at each call, so nothing is captured before the store exists.

## G. DRW-34

- `docs/ARCHITECTURE.md:394`: "...(feedback-21), and it left the", continued at `:395` "1000-line band when the tooltips' rows moved".
- `wc -l locales/enUS.lua`: 1084. It was 1079 at `2.2.0-release`.

## D. The disabled state (slash-commands-§7)

Scope: the 137 authored `.lua` files the TOC loads. Registration, timer and cancel calls were listed with `grep -nE` and each read.

- `core/DropWatcher.lua:146`: `for _, event in ipairs(NS.FeatureEventNames()) do DW:UnregisterEvent(event) end`
- `core/DropWatcher.lua:147`: `NS.Bus:StandDown()`
- `core/DropWatcher.lua:150`: `local failed = runAll(NS.STAND_DOWN, "stand-down step")`
- `core/LifecycleSetup.lua:70`: `NS.Lifecycle = lib:New({`
- What stays up: AceDB's profile callbacks (`core/DropWatcher.lua:801-804`), which are setup, and the one-way hooks
  (`core/Compat.lua:414` and `core/CompatLoot.lua:329-330`), whose bodies return while stood down.
- Each `C_Timer.NewTimer` and `NewTicker` handle has a cancel that the stand-down reaches, the skin picker's fuse included
  (`core/SkinSetup.lua:681`). The one `C_Timer.After` (`core/ItemSetup.lua:51`) is in the library-absent stub and
  arms only when a callback is passed; the one caller (`modules/SimPool.lua:206`) passes none. No `OnUpdate` script is set.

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

Scope: `core/*.lua` and `modules/*.lua` of every roster addon's sibling checkout, read with `git grep -lE`.

| Row | Seen |
|---|---|
| chat sender | the same three copies as recorded (Combat Trail, MultiMeters, here); the send API has not moved |
| tooltip reader | Better Who's reader is still the only other one, and its semantics differ |
| loot parser | Loot History still reads the player's own loot; Pretty Chat only rewrites the strings |
| restriction tracker | Aura Master, Consumable Master, MultiMeters and Quick Comms, as the row records |
| the two rows on English words | `locales/` holds enUS files only; `C.TRACK_TIER_BY_STRING_ID = {}` (`libs/LibKa0s/VerdictConstants.lua:164`) |
| tooltip placement, side card, color companion | neither the rules nor the surfaces changed in v2.154.0 |
| DRW-30, the line band | largest file 1385, under the 1400 trigger; no function over CCN 15 |

Issues read with `gh issue list --state all --limit 200`.
