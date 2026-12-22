Delta: LibKa0s v1.137.0 -> v1.138.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, item `IR-RV-DropWatcher`,
non-interactive. Payload taken from the local tag `v1.138.0`
(`git -C ../LibKa0s rev-parse v1.138.0` = `7faae3b144d4ba16ee0d87f2b0777d3b6dd6caa9`), unpushed at the
time of this run.

## 3a. Claimed version, and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 74add50, the v1.137.0 re-vendor
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.137.0
```

The two agree. Base **v1.137.0**. `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` lists 22 commits;
`git -C ../LibKa0s diff --stat v1.137.0 v1.138.0` reports 188 files changed.

Step 0 pre-flight for this addon: the newest single-tag bundle `2026-12-20-v1.137.0` states base
v1.135.0, and `git show 74add50^:CLAUDE.md` names v1.135.0. ok, no correction.

## 3b. Actual version

Before the copy, `diff -rq <v1.137.0 extract>/LibKa0s libs/LibKa0s` shows only the undeclared icons
and the undeclared `media/sounds/callout` packs; `diff -rq <v1.137.0 extract>/testkit tests/_kit` is
empty. Line and bytes agree.

## 3c. Per-file minor delta (files whose constant moved, from the tag's `LibKa0s.xml` and `LibKa0sForever.xml`)

| File | v1.137.0 (vendored) | v1.138.0 |
|---|---|---|
| CoreIcon.lua | (new) | ICON_MINOR 1 |
| TooltipBlock.lua | 3 | 4 |
| TooltipBlockRoles.lua | (new) | ROLES_MINOR 1 |
| FeedModel.lua / FeedRow.lua | 8 / 8 | 9 / 9 |
| WaypointArrowProvider.lua | (new) | PROVIDER_MINOR 1 |
| SkinPaintExtras.lua | 19 | 20 |
| SkinPaintTitle.lua | (new) | TITLE_MINOR 1 |
| SkinPaintControls.lua | 21 | 22 |
| SkinEUI.lua | 5 | 6 |
| Widgets.lua | 34 | 35 |
| WidgetsReorder.lua | 7 | 8 |
| WidgetsAutocomplete.lua | 8 | 9 |
| WidgetsHeader.lua | 7 | 8 |
| WidgetsReorderPool.lua | (new) | POOL_MINOR 1 |
| WidgetsVirtualBand.lua | (new) | BAND_MINOR 1 |
| Export.lua / ExportWindow.lua | 1 / 2 | 2 / 3 |
| DebugLog.lua / DebugLogDiagnostics.lua | 26 / 18 | 27 / 19 |
| Options.lua | 42 | 43 |
| OptionsFlow / IdSuggest / IdList / Tabbed / Scroll / Nav / IconChooser | 4 / 2 / 9 / 4 / 14 / 7 / 2 | 5 / 3 / 10 / 5 / 15 / 8 / 3 |
| IconBrowserWindow.lua | 3 | 4 |
| ForeverDB / ForeverDBCreatures / ForeverDBLoad | 8 / 2 / 1 | 10 / 3 / 2 (now in `LibKa0sForever.xml`; pruned here) |
| Recipes / RecipesForever | 2 / 1 | 3 / 2 (now in `LibKa0sForever.xml`; pruned here) |

Every other file is unchanged. No cross-major skew (the payload was whole v1.137.0).

## 3d. Diffs

After the copy, before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` against the tag:
empty for both payloads. After the prune: only the undeclared icons, the sound packs and the seven
Forever files (see 3k).

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' \
  --exclude-dir=libs --exclude-dir=tests --exclude-dir=docs . | grep -oE 'LibKa0s-[A-Za-z]+-1\.0' | sort | uniq -c
```

Twenty-four majors looked up: Bus, Charts, Compat, Core (2), DebugLog, Env, Glow, Item, Launcher,
Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim (6), Skin (3), Slash, Stepper (4), Toast,
Tooltip, Verdict, Widgets. Unwired: IconBrowser, Callout, WaypointArrow, Feed, Export, TooltipBlock.
ForeverDB and Recipes no longer ship (3k): the payload carries thirty majors, down from thirty-two.

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: vendored 78, tag 81. The two payloads move together in one commit (the
v1.9.0 pairing rule), satisfied by the whole-folder copy.

## 3g. Contract delta (majors that moved AND are consumed)

Read from the tag's `CHANGELOG.md` `## v1.138.0` block ("What a consumer owes"). No `__Attach*` call in
this addon's own code (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit` is empty).

## Blockers

Contract changes under unchanged signatures that reach this addon, each fixed in the re-vendor
commit only as far as the gate needed:

1. **A placed title is laid again by the library** (SkinPaintExtras 20 / SkinPaintTitle 1, CHANGELOG
   v1.138.0 *A header title bounded against its controls*, LibKa0s#140). `S.TitleBar`'s `opts.place`
   now lays the title through `P.layTitle` (two anchors, bounded) on every call, a skin switch's
   replay included, and again on the bar's `OnSizeChanged`, reading the reserves copied at the last
   call. This window places its own title (`modules/CompactChrome.lua` `placeTitle`, RX-30), and that
   pass skipped itself when its cached `(align, x)` had not moved, so the library's lay stood: red in
   `tests/test_skin_host.lua` "rx30: a RIGHT-aligned title ..." and "rx30: minimized with new drops
   ...". Fix: the skip now also reads the title's own point (`placedAt`: one point, at `(align, x)` on
   the bar), so a library lay is put back on the next pass.
2. **The fold's mode word re-lays the title** (WidgetsHeader 8, same CHANGELOG section): a fold whose
   `spec.marker` has no host `place` calls `Skin:RelayTitle(title, tail)` from `RefreshMarker`, which
   centers the title on its own and undoes the compact layout's shift by half the word: red in
   `tests/test_compact_chrome.lua` "chrome: compact and minimized in test mode, TEST shows beside the
   title ...". Fix: `modules/Window.lua` `foldMarker` passes `place = TB.MarkerPlace(f)`
   (`modules/WindowTitleBar.lua`), which anchors the word exactly where the fold did (LEFT at the
   title's RIGHT, `TB.MODE_GAP` on) and, being a host place, tells the fold the host owns the title.
3. **Degraded stub parity** (OptionsTabbed 5): the Options instance gains `KeepProbe`;
   `settings/OptionsSetup.lua`'s library-absent stub gains `H.KeepProbe` (a no-op).
4. **Frame-budget ceilings** (`tests/perf_budgets.lua`, strict deterministic figures): `fold` api
   22 -> 24 (blocker 1's two point reads) and bytes 15300 -> 15600; `page_general_Simulator` bytes
   59500 -> 62000 (Options 43); `reportWhitelist` / `reportBlacklist` bytes 3800 -> 4000 (DebugLog
   27). Measured on both kit profiles, two runs each, plus about 2%, rounded up, as the file's header
   rules.

Moved but not consumed, so their contract changes do not reach this addon: TooltipBlock 4, Feed 9,
Export 2, IconBrowserWindow 4, ReorderList 8 (no `ReorderList` site), ForeverDB and Recipes (pruned).
`DebugLog` 27's stepped reports apply only to a host that sets `stepReports` (this addon does not).

## 3h. Tags vendored and never recorded

The audit walk (horizon 2026-10-14, payload commits plus provenance rolls) against the store's
recorded tags prints nothing. No span bundle.

## 3i. Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 50, the next non-blank line after the provenance line.
Kept as is (decided: this step draws no new art; IR-R-DropWatcher declares what its adoptions draw).
No `LibKa0s sounds:` line: no packs shipped. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke
is the backstop for a forgotten name.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`:
`tests/test_mine_cells.lua:153`, `tests/test_tip_marks.lua:42,547` open declared icons only;
`tests/prose_waivers.lua:15` is a comment. No blocker.

## 3k. The Forever data declaration (new in v1.138.0, kit revision 80)

From v1.138.0 `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`,
`RecipesForever.lua` and `GatherNodes.lua` load from a second aggregate, `LibKa0sForever.xml`, which
`LibKa0s.xml` no longer lists (LibKa0s#153). This addon reads neither `LibKa0s-ForeverDB-1.0` nor
`LibKa0s-Recipes-1.0` (3e; Item Search left with DropWatcher#19), so `CLAUDE.md` declares
`LibKa0s forever: no.` directly under the icons line (the run's plan: `yes` for TradeCraft and Item
Search only). The tag's `tools/prune-icons.lua` removed the aggregate and its six files; the TOC
lists only `libs\LibKa0s\LibKa0s.xml` (`grep -n LibKa0s DropWatcher.toc`: line 36), as the kit's
`vendor_sync` requires.
