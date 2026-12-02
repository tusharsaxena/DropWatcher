Delta: LibKa0s v1.120.0 -> v1.124.0

The payload is the LibKa0s tag `v1.124.0` (merge `d77d4858`, "v1.124.0, LibKa0s-Feed-1.0 key 3.5.4.1.2.1,
OptionsTabs 18"), taken with `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools`. This is item RV124-DW of
the collection run `Ka0sAddonsCommonTasks/docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/` (milestone M1). That run
settled candidates and adoptions upfront with the owner, so this bundle has no interview. M2 adds `02` to `04`.

This file was written before the copy.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.120.0 (MIT).`
- The last commit touching either payload is `161927d D1: re-vendor LibKa0s v1.120.0` (`git log -1 --format=%h
  -- libs/LibKa0s tests/_kit`), and its `CLAUDE.md` names v1.120.0. The two agree.
- The payload before the copy matches the v1.120.0 tag: `diff -rq --strip-trailing-cr` of `git archive v1.120.0`'s
  `LibKa0s/` against `libs/LibKa0s/` prints only `Only in <tag>/LibKa0s/media: sounds` (no `LibKa0s sounds:`
  line, so no sounds ship) and the undeclared icons. The same diff of `testkit/` against `tests/_kit/` is empty.
- Step 0 for this addon: the newest single-tag bundle, `2026-11-28-v1.120.0`, states base v1.119.0, and
  `git show 161927d^:CLAUDE.md` names v1.119.0. No base correction is owed.
- Range: `git -C ../LibKa0s log --oneline v1.120.0..v1.124.0` lists 44 commits, covering v1.121.0 (the Feed),
  v1.122.0 (Feed follow-ups), v1.123.0 (LibKa0s#112 to #120 and #123 to #125) and v1.124.0 (Loot History feedback
  round 2).

## Per-file minors that moved (3c)

From the loop over the tag's `LibKa0s.xml` (`local (MAJOR, )?[A-Z_]*MINOR` per file, old against new):

```
CorePixel.lua            PIXEL_MINOR    1 -> 2    (Core.PixelSize, LibKa0s#117)
Tooltip.lua              MINOR          1 -> 2    (PlaceOr, FollowGrowth, HideFor, ShowLines; #124 part 2)
TooltipBlock.lua         MINOR          new 1     (new major LibKa0s-TooltipBlock-1.0; #124 part 1, #116)
Feed.lua                 MINOR          new 3     (new major LibKa0s-Feed-1.0)
FeedModel.lua            MODEL_MINOR    new 5
FeedRow.lua              ROW_MINOR      new 4
FeedRowFit.lua           FIT_MINOR      new 1
FeedInput.lua            INPUT_MINOR    new 2
FeedPreview.lua          PREVIEW_MINOR  new 1
Widgets.lua              MINOR          30 -> 31  (dock = "anchor"; #120)
WidgetsDragHandle.lua    DRAG_MINOR     17 -> 18  (place spec, openSettings; #120)
WidgetsHeader.lua        HEADER_MINOR   2 -> 3    (badge, crop, shown flag; #114)
WidgetsDragPlace.lua     PLACE_MINOR    new 1     (#120)
DebugLogDiagnostics.lua  DIAG_MINOR     13 -> 15  (Feed, TooltipBlock in the running-majors line)
Options.lua              MINOR          38 -> 39  (attaches OptionsIconChooser; #123)
OptionsTabs.lua          TABS_MINOR     17 -> 18  (a fourth banner act)
OptionsSwitch.lua        SWITCH_MINOR   1 -> 2    (shownWhen { all = ... }; #125)
OptionsIconChooser.lua   CHOOSER_MINOR  new 1     (O.IconChooser and the lease; #123)
IconBrowser.lua          BROWSER_MINOR  2 -> 3    (IB.Resolve, IB.ValidFileId, fileIdOnly, IB.Lease)
```

`git -C ../LibKa0s diff --stat v1.120.0 v1.124.0 -- LibKa0s testkit`: 26 files, 6033 insertions, 175 deletions.
Nine payload files are new (the six Feed files, `TooltipBlock.lua`, `WidgetsDragPlace.lua` and
`OptionsIconChooser.lua`). None is removed, and nothing under `media/` changed. No file is behind, so there is no
cross-major skew. No `NEEDS_*` floor rises.

## Diffs (3d)

Before the copy, the content diffs against the new tag differ only in the files listed above. That is what the copy
fixes. Nothing has forked: both payloads match v1.120.0 byte for byte apart from the prune.

## Kit (3f)

`grep -n 'Kit.VERSION'`: tag `framework.lua:20: Kit.VERSION = 68`, addon `tests/_kit/framework.lua:20:
Kit.VERSION = 67`. Kit revision 68 brings `toc_paths.lua` and the kit suite `test_toc_paths.lua` (LibKa0s#112,
gate rule `toc-file-§5`), and `Kit.keybindThroughTab` takes an optional trailing mock (#115). Both payloads move in
the one commit, as the pairing rule requires.

## Consumption (3e)

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, outside `libs/` and `tests/`, finds
lookups of Bus, Charts, Compat, Role, Core, Skin, DebugLog, Env, Glow, Item, Launcher, Lifecycle, Media, Perf, Pool,
Sim, Toast, Verdict, Widgets, Tooltip (`modules/RowTooltip.lua`), Options (`settings/OptionsSetup.lua`), Schema and
Slash. Of the majors that moved, Drop Watcher consumes Core (CorePixel, through the library), Tooltip, Widgets
(`NS.HeaderButtons`, `core/WidgetsSetup.lua:77`, over `W.HeaderButtons`), DebugLog (diagnostics) and Options.
It looks up neither of the new majors Feed and TooltipBlock. It makes no `DragHandle` call (`grep -rnE
'DragHandle' core modules settings` is empty) and no `__Attach*` call (`grep -rn '__Attach[A-Za-z]*'` outside
`libs/` and `_kit` is empty).

## Contract notes (3g)

Every change in the range is additive (the library's CHANGELOG, v1.123.0 *Re-vendor notes (REL-01)*: "a host that
adopts nothing owes the copy, the kit suite entry and the re-pins").

- WidgetsHeader 3: a `HeaderButtons` extra that sets none of `badge`, `texCoord` and `shown` draws as before.
- Tooltip 2: four new members. Nothing existing moves.
- DebugLogDiagnostics 15: the `LibKa0s running:` line names Feed and TooltipBlock where they load. No member change.
- FeedModel's nudge change touches only a Feed host, and Drop Watcher is not one.
- Exact-minor pins: `tests/test_verdict_setup.lua:48-49` pins Verdict 3 and Sim 6, and neither moved. No suite pins
  a minor that moved.

## Blockers

1. **The kit suite entry.** Kit revision 68's inventory fails until the host declares the new kit suite. Add
   `{ name = "test_toc_paths", dir = "tests/_kit/" }` to `tests/run.lua`'s suite list (the kit block, about
   lines 442 to 453). The TOC needs no edit: discovery re-checked every `core\`, `modules\` and `settings\` path that
   a `DropWatcher.toc` comment names, and every one resolves. The new suite is the proof.
2. **The Options degraded stub.** Options 39 attaches `OptionsIconChooser.lua` to every instance, and that file
   adds five public members: `O.IconChooser`, `O.IconChooserLease`, `O.IconChooserStandDown`,
   `O.IconChooserStandUp` and `O.IconChooserIsStoodDown` (tag `LibKa0s/OptionsIconChooser.lua:215-231` and the
   chooser builder). `tests/run.lua:62` makes the live `Settings.Helpers` the parity source for
   `LibKa0s-Options-1.0`, so `tests/test_surface_parity.lua`'s Options case goes red against the library-absent stub
   in `settings/OptionsSetup.lua`. Fix: give the stub hollow members of the same shapes (`IconChooser` draws
   nothing, `IconChooserLease` answers nil, StandDown and StandUp do nothing, `IconChooserIsStoodDown` answers
   false), in the same way the stub already answers for `SkinPicker` and `KeybindingsTab`. `O.__iconChooserLease`
   is a `__` name, which the by-name parity form drops (`publicOnly`), so it needs no stub.
3. No host test lists library files or majors by name: `tests/loader.lua` reads `LibKa0s.xml`, so the new span
   files load in XML order with no edit.

## Span (3h)

The audit's walk (vendored against recorded) prints `vendored 36 recorded 36`, and nothing is unrecorded. No span
bundle is owed.

## Icons (3i, 3j)

The `LibKa0s icons:` line (`CLAUDE.md:49`, the next line under the provenance line) is kept as it is. Nothing in
this range adds an icon that Drop Watcher draws or that the library draws for it. The tests that open icon files
(`tests/test_mine_cells.lua:150`, `tests/test_tip_marks.lua:42,547`) open declared names only, so they are not a
3j blocker. The prune is expected to keep the same 32 icons, and the README credits do not change. Hand lists have
drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), so the owner's
in-client smoke remains the backstop for an undeclared name.
