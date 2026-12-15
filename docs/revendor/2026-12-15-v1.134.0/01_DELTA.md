Delta: LibKa0s v1.133.0 -> v1.134.0

# Delta (2026-12-15, fade and folded-marker rollout re-vendor)

Written for FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (calls C1 to C8).
Payload taken from the tag: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools | tar -x -C <scratch>/`.
The tag is newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.134.0`) and local only, cut on
the run branch (`git -C ../LibKa0s rev-parse --short v1.134.0^{commit}` prints `a7d4b3a8`). Nothing was fetched.

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-14-v1.133.0/`, states the base `v1.132.0` on line 1, which is
the line at the parent of the commit that rolled the provenance line to v1.133.0. `ok`; no base correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).
```

The last payload commit left the same line. **Base: v1.133.0.**

```
$ git -C ../LibKa0s log --oneline v1.133.0..v1.134.0
a7d4b3a8 LK-REL: v1.134.0's release record (bundle 20261215-105244, ANALYSIS, RESULTS row, release-notes lines)
c80e28ef LK-REL: v1.134.0's release gate, three functions split under CCN 15
fda63234 LK-REL: v1.134.0
c3d7a6a8 LK-REV: fader shows a frame whose fade-out someone else ended, and keeps an OnHide's new fade
0605e005 LK-FADE: the window fade (LibKa0s#98), its Options rows, every library window routed
dad7f028 LK-FOLD: the fold's mode marker (WidgetsHeader minor 6)
c0f12ea0 Merge feat/2026-12-13-issue-batch: 2026-12-13 issue batch and the minimize rollout
dae90103 LK-139: releasing.md lists minimise and expand as host-declared icons for the console's mark
$ git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit tools
 15 files changed, 932 insertions(+), 44 deletions(-)
```

No tag sits between the two.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` before the copy were the v1.133.0 minors (3c's `old:` column). Line and bytes
agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved:

| File | old | new |
|---|---|---|
| WidgetsFade.lua | (new) | `FADE_MINOR = 1` |
| WidgetsHeader.lua | `HEADER_MINOR = 5` | 6 |
| WidgetsCopyWindow.lua | `COPY_MINOR = 8` | 9 |
| OptionsAppearance.lua | `APPEARANCE_MINOR = 8` | 9 |
| OptionsSkinPicker.lua | `PICKER_MINOR = 13` | 14 |
| DebugLog.lua | `MINOR = 24` | 25 |
| ExportWindow.lua | `WINDOW_MINOR = 1` | 2 |
| PerfPanel.lua | `PANEL_MINOR = 14` | 15 |
| SimPanelRender.lua | `RENDER_MINOR = 7` | 8 |
| IconBrowser.lua | `BROWSER_MINOR = 4` | 5 |
| WaypointArrow.lua | `MINOR = 4` | 5 |

One payload file is added (`WidgetsFade.lua`), no major is new, no `NEEDS_*` floor rises (CHANGELOG block
v1.134.0). No cross-major skew.

## 3d. Both diffs

Before the copy, `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` listed the eleven moved files,
`LibKa0s.xml`, `WidgetsFade.lua` and the undeclared icons and sounds. After the copy and before the prune both
content diffs were empty. No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests . | wc -l`
prints 31. The moved majors Drop Watcher consumes: Widgets (`core/WidgetsSetup.lua`), Options
(`settings/OptionsSetup.lua`), DebugLog (`core/DebugLogSetup.lua`), Perf (`core/PerfSetup.lua`), Sim
(`core/SimSetup.lua`). Export, IconBrowser and WaypointArrow are not wired here.

## 3f. Kit revision, and the pairing rule

`Kit.VERSION` 75 -> 76 (`framework.lua:20`): `mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`. The kit is copied
whole in the one commit with the library.

## 3g. Contract delta

- **Library windows' shown state is logical** (DebugLog 25, PerfPanel 15, SimPanelRender 8): `D:IsShown()` and
  `IsPanelShown` answer false from the start of a fade-out. The host reads them at `core/DropWatcher.lua:236`
  (`NS.IsSimMode`, the panel shown or a sim running) and `core/PerfSetup.lua:63` (`showLog`, show the console unless
  shown). Both want the logical answer: a panel fading out is closing, and a console fading out is shown again by a
  `Show`, which reverses the fade. No change owed.
- **The Options instance gains `FadeRows`** (OptionsAppearance 9). Drop Watcher's library-absent stub in
  `settings/OptionsSetup.lua` must carry every live member (`tests/test_surface_parity.lua`, "the Options helpers
  stub carries the whole live surface", red after the copy: "FadeRows is missing"). **Blocker, fixed in the copy
  commit:** the stub gains `H.FadeRows = function() return {} end`.
- No suite here pins `MODULES.WidgetsHeader`, `WidgetsCopyWindow`, `DebugLog`, `PerfPanel` or `SimPanelRender`
  (`grep -rn 'MODULES\.' tests --include='*.lua' | grep -v _kit` names only Verdict and Sim, neither moved).
- `grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit .` finds
  no site.

**Blockers:** one, the Options stub's `FadeRows`, fixed in the copy commit.

## 3h. Unrecorded vendored tags

The audit's walk since the store's first bundle against the store's bundles prints nothing. No span bundle.

## 3i. The icon declaration

`CLAUDE.md:49` stays the next non-blank line under the provenance line, unchanged (33 names): the fader draws no art
and the fold's marker is a FontString. The prune kept the 33 declared icons and removed the rest and every sound.
Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the
owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

Same four lines as at v1.133.0, every name declared. Not a blocker. No `__releaseChrome` mirror. The README carries
no provenance line.

## Pins

Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
`docs/module-map.md:5`. They move to v1.134.0 in the copy commit.
