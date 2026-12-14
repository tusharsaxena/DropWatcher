Delta: LibKa0s v1.132.0 -> v1.133.0

# Delta (2026-12-14, M6 minimize rollout re-vendor)

Written for RV133-DW of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/` (addendum `M6_MINIMIZE_ROLLOUT.md`).
Payload taken from the tag: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools | tar -x -C <scratch>/`.
The tag is newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.133.0`) and local only, cut on
the run branch (`git -C ../LibKa0s rev-parse v1.133.0^{commit}` prints `07813e50`). Nothing was fetched.

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-13-v1.132.0/`, states the base `v1.131.1` on line 1. The
commit that rolled the provenance line to v1.132.0 is `a495dcb` (RV-DW: re-vendor LibKa0s v1.132.0), and the line
at its parent names `v1.131.1`. `ok`; no base correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).
```

The last payload commit, `a495dcb`, left the same line. **Base: v1.132.0.**

```
$ git -C ../LibKa0s log --oneline v1.132.0..v1.133.0
07813e50 LK-139: v1.133.0's release record (bundle 20261214-102353, ANALYSIS, RESULTS row, release-notes lines)
39231f1e LK-139: v1.133.0
cd765532 LK-139: the debug console folds to its title bar (DebugLogWindow minor 6)
183b1cdf LK-139: characterization before the console fold (console body shown, no mark on copy or step panel)
$ git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit tools
 LibKa0s/DebugLogWindow.lua | 103 ++++++++++++++++++++++++++++++++++++++++-----
 1 file changed, 93 insertions(+), 10 deletions(-)
```

No tag sits between the two.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` were the v1.132.0 minors (3c's `old:` column). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved:

| File | old | new |
|---|---|---|
| DebugLogWindow.lua | `WINDOW_MINOR = 5` | 6 |

`LibKa0s-DebugLog-1.0` key 24.17.2.5 -> 24.17.2.6. No file is new, no major is new, no file is behind, no
`NEEDS_*` floor rises (CHANGELOG block v1.133.0). No cross-major skew.

## 3d. Both diffs

Before the copy, `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` listed `DebugLogWindow.lua`, the
`Only in <scratch>/LibKa0s/media/icons…` lines and the `…/media: sounds` line the declarations leave out; the
kit diff was empty. No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests . | wc -l`
prints 30, unchanged. The moved major, DebugLog, is wired in `core/DebugLogSetup.lua`.

## 3f. Kit revision, and the pairing rule

`Kit.VERSION = 75` on both sides (`framework.lua:20`). The kit is still copied whole in the one commit.

## 3g. Contract delta

DebugLogWindow 6 (`docs/api/DebugLog/version-24.17.2.6-docs.md` against `version-24.17.2.5-docs.md`): the console's
title bar passes `HeaderButtons` the stock `spec.minimize` and one `W.Fold`; the strip reads Copy, Clear,
minimize, settings, close, and Clear and Copy sit one slot further in. Nothing the host supplies moves: Drop
Watcher's DebugLog descriptor passes no member the library calls back differently. No Drop Watcher suite pins
`titleBarOffsets`, the console's title-bar order, its minimum width or `MODULES.DebugLogWindow`
(`grep -rn "titleBarOffsets\|DebugLogWindow" tests --include='*.lua' | grep -v _kit` prints nothing), so the
consumer re-pins the changelog names (Bank Ledger, Panel Master, Loot History) have no counterpart here.
`grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit .` finds
no site.

**Blockers:** none.

## 3h. Unrecorded vendored tags

The audit's walk since the store's first bundle (`2026-10-14`) against the store's bundles prints nothing. No span
bundle.

## 3i. The icon declaration

`CLAUDE.md:49` stays the next non-blank line under the provenance line and gains one name, `expand` (33 names):
from DebugLogWindow 6 the debug console draws the stock minimize mark's two faces, `minimise` (already declared,
the window's own minimize mark) and `expand` (its folded face), through `Media.Icon(<host>, …)` on the host's
behalf (`libs/LibKa0s/WidgetsHeader.lua`, `setMinimized` and `buildMinimize`). No sounds line, so sounds stay at
none. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints the same four lines
as at v1.132.0 (`tests/prose_waivers.lua:15`, a comment; `tests/test_mine_cells.lua:153`;
`tests/test_tip_marks.lua:42,547`), every name declared. Not a blocker. No `__releaseChrome` mirror. The README
carries no provenance line.

## Pins

Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
`docs/module-map.md:5`. They move to v1.133.0 in the copy commit.
