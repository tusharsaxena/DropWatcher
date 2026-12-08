Delta: LibKa0s v1.124.1 -> v1.129.0

# Delta (2026-12-08, RV-DropWatcher)

Written before the copy. Run: Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6, item
RV-DropWatcher; it also settles DW-16, which M5 deferred to this re-vendor).
Payload taken from the tag: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools | tar -x -C <scratch>/new`.
The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.129.0` prints `a47890cf…  refs/tags/v1.129.0`), and
it is the newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.129.0`).

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-02-v1.124.1/`, states the base `v1.124.0` on line 1. The commit
that rolled the provenance line to v1.124.1 is `fb73faf` (RV1241-DW), and the line at its parent names `v1.124.0`.
Verdict: ok. No base correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit); git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1        # c = fb73faf
$ git log --format='%h %s' "$c..HEAD" -- CLAUDE.md                          # empty: no roll since
```

The two agree. The payload today matches the library at v1.124.1 (`diff -rq` against `git archive v1.124.1`: only the
icons and sounds the declaration prunes, and the kit is identical). **Base: v1.124.1.**

`git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` lists 69 commits across the releases v1.125.0, v1.126.0,
v1.127.0, v1.128.0 and v1.129.0. Drop Watcher vendored none of the four middle tags; the range covers them.
`git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit` ends `56 files changed, 3727 insertions(+), 610
deletions(-)`.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` are the v1.124.1 minors (3c's `old:` column). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved or is new:

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR` 20 | 21 |
| `CorePixel.lua` | `PIXEL_MINOR` 2 | 3 |
| `TooltipBlock.lua` | `MINOR` 1 | 2 |
| `Lifecycle.lua` | `MINOR` 3 | 4 |
| `Bus.lua` | `MINOR` 2 | 3 |
| `Schema.lua` | `MINOR` 3 | 4 |
| `ForeverDB.lua` | `MINOR` 4 | 6 |
| `Recipes.lua` | (new) | `MINOR` 2 |
| `RecipesForever.lua` | (new) | `DATA_MINOR` 1 |
| `GatherNodes.lua` | (new) | `GATHER_MINOR` 1 |
| `Verdict.lua` | `MINOR` 3 | 4 |
| `VerdictSettings.lua` | `SETTINGS_MINOR` 2 | 3 |
| `Toast.lua` | `MINOR` 4 | 5 |
| `Feed.lua` | `MINOR` 4 | 5 |
| `FeedModel.lua` | `MODEL_MINOR` 6 | 8 |
| `FeedRow.lua` | `ROW_MINOR` 5 | 8 |
| `FeedRowFit.lua` | `FIT_MINOR` 2 | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 2 | 3 |
| `CalloutSettings.lua` | `SETTINGS_MINOR` 6 | 7 |
| `Charts.lua` | `MINOR` 3 | 4 |
| `Skin.lua` | `MINOR` 18 | 19 |
| `SkinAce.lua` | `ACE_MINOR` 9 | 10 |
| `Widgets.lua` | `MINOR` 31 | 32 |
| `WidgetsDragHandle.lua` | `DRAG_MINOR` 18 | 19 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` 7 | 8 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 3 | 4 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR` 2 | 3 |
| `Export.lua` | (new) | `MINOR` 1 |
| `ExportWindow.lua` | (new) | `WINDOW_MINOR` 1 |
| `DebugLog.lua` | `MINOR` 23 | 24 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR` 15 | 17 |
| `DebugLogGates.lua` | `GATES_MINOR` 1 | 2 |
| `Slash.lua` | `MINOR` 23 | 24 |
| `Launcher.lua` | `MINOR` 11 | 12 |
| `Options.lua` | `MINOR` 39 | 40 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR` 46 | 47 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` 7 | 8 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 1 | 2 |
| `OptionsMedia.lua` | `MEDIA_MINOR` 4 | 5 |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR` 1 | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR` 3 | 4 |
| `IconBrowserLease.lua` | (new) | `LEASE_MINOR` 1 |
| `Perf.lua` | `MINOR` 16 | 17 |
| `Sim.lua` | `MINOR` 6 | 7 |
| `SimPanel.lua` | `SIM_PANEL_MINOR` 11 | 12 |
| `SimPanelRender.lua` | `RENDER_MINOR` 4 | 5 |

Two majors are new to the payload: `LibKa0s-Recipes-1.0` (v1.127.0) and `LibKa0s-Export-1.0` (v1.129.0). Every file
with an empty `old:` column is one of theirs, or `IconBrowserLease.lua`, peeled out of `IconBrowser.lua` at v1.129.0
(ISS-LK128). No file is behind, so there is no cross-major skew. The CHANGELOG says no `NEEDS_*` floor rises in any of
the five releases.

## 3d. Both diffs, before the copy

```
$ diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s     # media/icons and media/sounds lines aside
```

It lists 42 `differ` lines, exactly 3c's moved files plus `LibKa0s.xml` (the new files' load lines) and
`media/fonts/FONTS.md` (LKA-13's "license" wording), and six `Only in <scratch>/new/LibKa0s` lines: `Export.lua`,
`ExportWindow.lua`, `GatherNodes.lua`, `IconBrowserLease.lua`, `Recipes.lua`, `RecipesForever.lua`. There is no
`Only in libs/LibKa0s` line, so nothing is deleted from the payload.

```
$ diff -rq <scratch>/new/testkit tests/_kit
Files …/README.md, framework.lua, mock_base.lua, mock_foreverdb.lua, mock_paint.lua, mock_record.lua differ
Only in <scratch>/new/testkit: flush_notes.lua
Only in <scratch>/new/testkit: mock_recipes.lua
```

Every `Only in <scratch>/new/LibKa0s/media/…` line is an icon or a sound pack the declaration leaves out.

## 3e. Consumption map

```
$ grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests .
```

Thirty sites over twenty-three majors: Bus 1, Charts 1, Compat 1, Core 2, DebugLog 1, Env 1, Glow 1, Item 1,
Launcher 1, Lifecycle 1, Media 1, Options 1, Perf 1, Pool 1, Role 1, Schema 1, Sim 5, Skin 3, Slash 1, Toast 1,
Tooltip 1, Verdict 1, Widgets 1. (`modules/RowTooltip.lua` reaches `Tooltip` and `core/Compat*.lua` reach `Role` as
`docs/ARCHITECTURE.md` says.) The majors that moved in this range and that Drop Watcher looks up: Core, Lifecycle,
Bus, Schema, Verdict, Toast, Charts, Skin, Widgets, DebugLog, Slash, Launcher, Options, Perf and Sim. Moved and not
looked up: TooltipBlock, ForeverDB, Feed, Callout and IconBrowser (each recorded as deliberately unwired). New and
not looked up: Recipes and Export, which feed Step 5 as whole-module candidates.

## 3f. Kit revision, and the pairing rule

`Kit.VERSION = 72` in `<scratch>/new/testkit/framework.lua:20`, `Kit.VERSION = 68` in `tests/_kit/framework.lua:20`.
Revisions 69 to 72 arrive together: 69/70 the ForeverDB and Recipes fakes, 71 `Kit.run{ afterSuite }`, 72 the
cheaper `M.__fire`, `M.__hooks()` / `M.__fireHooks()` (LIB-DW-18, this addon's DW-18) and `Kit.flushNotes`. Both
payloads are copied whole in one commit, which satisfies the pairing rule by construction.

## 3g. Contract delta

Read for the fifteen majors that moved and that this addon looks up, from the tag's CHANGELOG blocks v1.125.0 to
v1.129.0 and each block's *What a consumer owes* line:

- Core 21, Lifecycle 4, Bus 3, Schema 4, Verdict 4, Charts 4, Skin 19, SkinAce 10, WidgetsDragHandle 19,
  WidgetsCopyWindow 8, DebugLog 24, DebugLogDiagnostics 17, Slash 24, Launcher 12, Options 40 and Perf 17 (LKA-7):
  each unread receiver renamed `_`; "No member, argument, return value, string or floor moves", and colon calls land
  as before.
- CorePixel 3 / Widgets 32 (ISS-LK132): `Core.PixelStop`, `Core.RefreshPixels`, `Footer{ pixelStopAt }`. "With no stop
  anywhere the walk is byte-for-byte the old one." Opt-in.
- WidgetsDragPlace 3 (ISS-LK131): `place.width`. "Without `width`, plain geometry is unchanged." Drop Watcher sets no
  drag-handle `spec.place` (the only `place = {` outside `libs/` is `modules/TestData.lua`'s encounter data).
- OptionsWidgets 47 (ISS-LK127, ISS-LK133): `TextRow{ gapBelow }`, `Section{ gapAbove }`, a function row tooltip.
  Opt-in. A host test that insists `type(row.tooltip) == "string"` must accept a function; Drop Watcher's schema rows
  all carry strings, so none fires.
- OptionsSkinPickerQueue 2 (`O.SkinNoticeArm`), OptionsMedia 5 (`lib.CreateMediaPicker`), OptionsIconChooser 2,
  IconBrowser 4: opt-in, nothing owed.
- Slash 24 (`isPerfHeld`, `lib.PERF_HELD_LINE`, instance member `Sl:PerfHeldLine()`): opt-in for the field. The new
  instance member is the one thing a host's by-name parity check sees: `tests/test_surface_parity.lua`'s
  "the Slash stub carries the whole live surface" compares `settings/Slash.lua`'s library-absent stub against
  `LibKa0s-Slash-1.0` by name.
- Sim 7 / SimPanel 12 / SimPanelRender 5 (`panel.onShown`, `panel.close = false`): opt-in. The same parity file
  checks the Sim stub against the live instance surface; no instance member was added ("No member moves").
- DebugLogGates 2 (`unchangedSuffix`): opt-in, "No new instance member".
- VerdictSettings 3: each editor tab's note takes `gapBelow`, 8 px where 6 stood (two pixels, owner-visible on the
  verdict editor pages Drop Watcher mounts). Nothing owed.
- Toast 5 (LKA-25): number readers ask `issecretvalue` first. Nothing owed.

No sentence under a surface this addon already drives changed, and no MUST appeared.
`grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` finds no site.
ForeverDB's `Available() -> false, "combat"` (LKA-21) is the range's one changed answer, and Drop Watcher never calls
ForeverDB (its seam was retired with DropWatcher#19).

**Blockers:** none in the contract sense. Two re-pins are owed in the copy commit (below), and the library-absent
stubs that `tests/test_surface_parity.lua` checks by name against the live majors (Slash, Options, DebugLog, Schema,
Launcher, Sim) owe any new member as a stub or a listed exception, which the post-copy gate settles in the same
commit.

## 3h. Unrecorded vendored tags

The audit's walk (payload commits plus provenance rolls since the store's first bundle, `2026-10-14`) against the
store's bundles prints nothing. No span bundle is written.

## 3i. The icon declaration

`CLAUDE.md:49`, the next non-blank line under the provenance line, is kept unchanged (32 names). No release in the
range adds a library-drawn icon a Drop Watcher surface draws: the tag's `docs/releasing.md` section *Library-drawn
icons are the host's to declare* is byte-identical to v1.124.1's, and Export's `spreadsheet` mark is drawn only by an
`Export.Window`, which Drop Watcher does not build. No sounds line, so sounds stay at none. Hand lists have drifted
before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke
is the backstop.

## 3j. Tests that assume the whole icon folder

```
$ grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
tests/prose_waivers.lua:15     (a comment)
tests/test_mine_cells.lua:153  tests/test_tip_marks.lua:42,547
```

Every name they open is declared, and both suites were green at v1.124.1 against the same pruned folder. Not a
blocker.

## Pins

- `tests/test_verdict_setup.lua:48-49` pins `MODULES.Verdict` 3 and `MODULES.Sim` 6: re-pinned to 4 and 7 in the copy
  commit.
- No suite pins `KIT_VERSION` (`tests/run.lua:258` reads `Kit.VERSION` for its manifest). `tests/loader.lua` reads the
  library's file list from `LibKa0s.xml` (`Loader.xmlFiles`), so `IconBrowserLease.lua`, `Recipes*.lua`,
  `GatherNodes.lua` and `Export*.lua` load with no hand-typed list to extend.
- Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` (also its major
  count, twenty-nine to thirty-one, and the unwired list gaining Recipes and Export) and `docs/module-map.md:5`.

## After the copy

Both content diffs were empty against the whole copy before the prune, and both byte diffs too. The tag's
`tools/prune-icons.lua` then removed the 362 sound files and the undeclared icons the copy brought back, ending
`32 icon(s) declared; kept 37 file(s)` and `sounds none`; nothing under `libs/LibKa0s/media/` differs from v1.124.1's
pruned folder except `media/fonts/FONTS.md`.

The first gate run was red in three `tests/test_surface_parity.lua` cases, the stub half 3g named:

- `LibKa0s-Slash-1.0`: `PerfHeldLine is missing`. Drop Watcher sets no `isPerfHeld` (a capture is a reason to be
  inert, never to refuse a verb: `settings/Slash.lua`, `storedEnabled`), so the member joins that case's ignore set
  with the grep that proves no call site.
- `LibKa0s-Options-1.0`: `SkinNoticeArm is missing`. Drop Watcher arms no notice timer (a notice refused in combat
  waits for `PLAYER_REGEN_ENABLED`, `core/SkinSetup.lua` `noticeHeld`), so the member joins the ignore set likewise.
- The Skin facade: `Escape is missing`. That case is key for key with nothing ignored by design, so the degraded
  facade in `core/SkinSetup.lua` gains `S.Escape(token, text)`, the library's clamp-and-round over the Ka0s Default
  color, held to the library's resolved Ka0s Default by a new case on both clients.

All three are settled in the copy commit.
