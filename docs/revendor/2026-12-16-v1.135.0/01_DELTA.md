Delta: LibKa0s v1.134.0 -> v1.135.0

# Delta (2026-12-16, owner feedback round 8b re-vendor)

Written for R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (the grip brief,
`plan-data/grip-brief.md`). Payload taken from the tag: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools | tar -x -C <scratch>/`.
The tag is newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.135.0`) and local only, cut on
`feat/2026-12-16-owner-feedback-r8b` (`git -C ../LibKa0s rev-parse --short v1.135.0^{commit}` prints `ec4c6d03`).
Nothing was fetched.

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-15-v1.134.0/`, states the base `v1.133.0` on line 1, which is
the line at the parent of the commit that rolled the provenance line to v1.134.0 (`2a9a2df`). `ok`; no base
correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).
```

The last payload commit (`2a9a2df FF-1`) left the same line. **Base: v1.134.0.**

```
$ git -C ../LibKa0s log --oneline v1.134.0..v1.135.0
ec4c6d03 R8B-LK2: v1.135.0's release record (bundle 20261216-015148, ANALYSIS, RESULTS row, release-notes lines)
07386942 R8B-LK2: v1.135.0
c6f27cd2 R8B-LK1: a locked window hides its resize grip (Core 22, WidgetsHeader 7, Widgets 33, OptionsComposeMaster 4)
a4124ae9 Merge feat/2026-12-15-fade-fold-marker: window and display fade (LibKa0s#98) and the folded test/sim marker
$ git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit tools
 4 files changed, 103 insertions(+), 41 deletions(-)
```

No tag sits between the two.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` before the copy were the v1.134.0 minors (3c's `old:` column). Line and bytes
agree.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| Core.lua | 21 | 22 |
| Widgets.lua | 32 | 33 |
| WidgetsHeader.lua | `HEADER_MINOR = 6` | 7 |
| OptionsComposeMaster.lua | `MASTER_MINOR = 3` | 4 |

No payload file is added, no major is new, no `NEEDS_*` floor rises (CHANGELOG block v1.135.0). No cross-major
skew.

## 3d. Both diffs

Before the copy, `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` listed the four moved files and the
undeclared icons and sounds; `<scratch>/testkit` against `tests/_kit` was clean. After the copy and before the prune
both content diffs were empty. No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e. Consumption map

The moved majors Drop Watcher consumes: Core (`core/CoreSetup.lua:58`, `modules/IconStyle.lua:148`; `NS.MakeResizable`
builds the main window's grip, `modules/Window.lua:442`), Widgets (`core/WidgetsSetup.lua:42`; `NS.Fold`, `NS.MakeFooter`)
and Options (`settings/OptionsSetup.lua:11`; the composed Master controls, `settings/Panel.lua`).

## 3f. Kit revision, and the pairing rule

`Kit.VERSION` stays 76. The kit is copied whole in the one commit with the library regardless.

## 3g. Contract delta

- **Core 22**: a grip built without `isLocked` is minor 21's (shown at build, never hidden by the library). The main
  window passes none at the copy, so nothing moves until R8B-GRIP adopts it.
- **WidgetsHeader 7**: a host `gripShown` still decides; the main window's fold passes one at the copy
  (`modules/Window.lua:793`), so the lay is unchanged.
- **Widgets 33**: the footer's inset follows only an `opts.resize` grip (`foot.grip`). The main window's footer is
  built with `grip = true` and the grip is made separately on it (`gripParent`), so `foot.grip` is nil and the host's
  `foot:SetGrip` still decides the inset.
- **OptionsComposeMaster 4**: the composed *Lock frame* row's tooltip now reads "Stop the frame being dragged or
  resized." No suite here pins the sentence (`grep -rn 'Stop the frame being dragged' tests --include='*.lua' | grep -v _kit`
  prints nothing).
- No suite pins `MODULES.Core`, `Widgets`, `WidgetsHeader` or `OptionsComposeMaster` (`grep -rn 'MODULES\.' tests
  --include='*.lua' | grep -v _kit` names only Verdict and Sim). No host stub of the Core library table answers
  `Kit.assertSurfaceParity`: the degraded Core path stubs `NS.MakeResizable` alone (`core/CoreSetup.lua:89`), so no
  `SyncResizeGrips` stub is owed.

**Blockers:** none.

## 3h. Unrecorded vendored tags

Every re-vendor since the store's first bundle has its bundle (v1.131.0, v1.131.1, v1.132.0, v1.133.0, v1.134.0). No
span bundle.

## 3i. The icon declaration

`CLAUDE.md:49` stays the next non-blank line under the provenance line, unchanged (32 names): the release draws no
new art. The tag's prune kept the declared icons and removed the rest and every sound. Hand lists have drifted
before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke
is the backstop.

## 3j. Tests that assume the whole icon folder

Unchanged since v1.134.0; every name declared. Not a blocker. The README carries no provenance line.

## Pins

Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
`docs/module-map.md:5`. They move to v1.135.0 in the copy commit. The vendored quirks blocks restamp to v2.134.0
(content unchanged: `git -C ../WowAddonStandards diff --stat v2.133.0 v2.134.0 -- standards/standards/client-quirks.md standards/standards/forever-quirks.md` prints nothing).
