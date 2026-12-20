Delta: LibKa0s v1.135.0 -> v1.137.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, item `PL-RV-DropWatcher`
(`M4_REVENDOR_STEP.md`), non-interactive. Payload taken from the local tag `v1.137.0`
(`git -C ../LibKa0s rev-parse v1.137.0` = `19be9735f7b097aab58af2354c9547112a44b3f2`), unpushed at the
time of this run.

## 3a. Claimed version, and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # ca08a16 R8B-RV1: re-vendor LibKa0s v1.135.0, standard v2.134.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.135.0
```

The two agree. Base **v1.135.0**. `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` lists 41 commits;
`git -C ../LibKa0s diff --stat v1.135.0 v1.137.0` reports 207 files changed (most of it the kit's
fixtures and the library's own perf runner).

Step 0 pre-flight for this addon: the newest single-tag bundle `2026-12-16-v1.135.0` states base
v1.134.0, and `git show ca08a16^:CLAUDE.md` names v1.134.0. ok, no correction.

## 3b. Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua` before the copy matches the v1.135.0
payload: `diff -rq --strip-trailing-cr <v1.135.0 extract>/LibKa0s libs/LibKa0s` shows only the
undeclared icons and the undeclared `media/sounds/callout` packs (no `LibKa0s sounds:` line = none);
`tests/_kit` is identical. Line and bytes agree.

## 3c. Per-file minor delta (files whose constant moved, from the tag's `LibKa0s.xml`)

| File | v1.135.0 (vendored) | v1.137.0 |
|---|---|---|
| Stepper.lua | (new) | LibKa0s-Stepper-1.0, 1 |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | (new) | CREATURES_MINOR 2 |
| ForeverDBLoad.lua | (new) | LOAD_MINOR 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | (new) | SEARCH_MINOR 1 |
| WidgetsLoading.lua | (new) | LOADING_MINOR 1 |
| WidgetsVirtualList.lua | (new) | VLIST_MINOR 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | (new) | TIMING_MINOR 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua (IconBrowser major) | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

Every other file is unchanged. No cross-major skew before the copy (the payload was whole v1.135.0).

## 3d. Diffs

Before the copy, content and bytes against v1.135.0: clean (see 3b). After the copy against v1.137.0:
see `05_SUMMARY.md` (content empty before the prune; after it only the undeclared icons and sound
packs).

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' \
  --exclude-dir=libs --exclude-dir=tests --exclude-dir=docs . | grep -oE 'LibKa0s-[A-Za-z]+-1\.0' | sort | uniq -c
```

Twenty-three majors looked up: Bus, Charts, Compat, Core (2 sites), DebugLog, Env, Glow, Item,
Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim (6), Skin (3), Slash, Toast,
Tooltip, Verdict, Widgets. Unwired, as `docs/ARCHITECTURE.md` records: IconBrowser, Callout,
ForeverDB, WaypointArrow, Feed, Recipes, Export, TooltipBlock, and now the new `LibKa0s-Stepper-1.0`
(no lookup: an unadopted module, Step 5 class C).

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: vendored 76, tag 78. The two payloads move together in one commit (the
v1.9.0 pairing rule, kit revision >= 11), satisfied by the whole-folder copy.

## 3g. Contract delta (majors that moved AND are consumed)

Read from the tag's `CHANGELOG.md` `## v1.137.0` and `## v1.136.0` blocks ("What a consumer owes"):

## Blockers

Contract changes under unchanged signatures that reach this addon:

1. **`W.SearchBox` debounces `onChange`** (Widgets 34 / WidgetsSearchBox 1; CHANGELOG v1.137.0,
   *The search box's typing debounce*, and PL-LK-R2's note). Host site: `core/WidgetsSetup.lua`
   `NS.MakeSearchBox` -> `modules/WindowFilterBar.lua` filter-bar box. Production behaviour is the
   intended change (0.15 s after the last key; Enter, the clear mark, SetText and focus loss flush).
   Any suite that types then asserts at once flushes with `W.SearchFlush(box)` or advances the kit
   clock; `debounce = 0` is not used to keep a test green (run ruling).
2. **`Skin:Repaint` paints only shown frames** (Skin 20, *A skin change paints what is shown*). A suite
   reading a hidden frame's paint after a skin change fires its show watcher or calls
   `Skin:PaintPending`.
3. **`VerdictGear` keeps its scorer for `Gear.SCORER_TTL`** (VerdictGear 4, VerdictScore 3). A suite
   that changes a stand-in Pawn value for an item already judged on the same snapshot rebuilds the
   snapshot or moves the clock.
4. **Degraded stubs answering `Kit.assertSurfaceParity`** gain members: Options `ViewSwitch`,
   `ForgetTabs`; DebugLog console `CancelReport`; ForeverDB's new members.
5. **Kit suite inventory**: `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` joins
   `tests/run.lua`.
6. Re-pins of any suite pinning an old minor or `KIT_VERSION`.

Moved but not consumed, so their contract changes do not reach this addon: ForeverDB 8 (`vendorInfo`'s
`limited`, the load scheduler), FeedPreview 4, IconBrowser 6 / IconBrowserSources 2 (the browser's
search box). The ForeverDB load scheduler's frame (`__loadFrame`) is nonetheless made at file load
on every client and hears `PLAYER_ENTERING_WORLD` until it first fires: a registration survey after a
stand-down sees it (blocker 7).

7. **A library frame registered at file load** (ForeverDBLoad 1): the headless boot fires no client
   event, so this addon's stand-down surveys (`tests/test_disabled.lua` disabled 2, 7, 11) count the
   load scheduler's `PLAYER_ENTERING_WORLD`. Settled the way the boot already settles the Skin
   library's EllesmereUI retry frame: `tests/run.lua` `bootAddon` fires `PLAYER_ENTERING_WORLD` at
   ForeverDB's `__loadFrame` and Stepper's `__idleFrame`, as the client does at every login. No `__Attach*` call in this addon's own code
(`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` is empty).
Each blocker is fixed in the re-vendor commit only as far as the gate needs; the fixes are listed in
`05_SUMMARY.md`.

## 3h. Tags vendored and never recorded

The audit walk (horizon 2026-10-14, payload commits plus provenance rolls) against the store's
recorded tags prints nothing. No span bundle.

## 3i. Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 50, the next non-blank line after the provenance line.
Kept as is (decided: the run changes no drawn art in this step; adoption commits that draw a new name
declare it themselves). The library-drawn set (`close`, `copy`, `clear`, `info`) is already declared.
Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a forgotten name.
No `LibKa0s sounds:` line: no packs shipped (sounds are opt-in).

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

`tests/test_mine_cells.lua:153`, `tests/test_tip_marks.lua:42,547` open declared icons only;
`tests/prose_waivers.lua:15` is a comment. No blocker.
