Delta: LibKa0s v1.138.0 -> v1.139.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, item `FU-RV-DropWatcher`,
non-interactive. Payload taken from the local tag `v1.139.0`
(`git -C ../LibKa0s rev-parse v1.139.0^{commit}` = `d4f231622e6c4f66cb8ba96d8c0ac70913d048bb`),
unpushed at the time of this run.

## 3a. Claimed version, and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 828d066, the v1.138.0 re-vendor
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.138.0
```

The two agree. Base **v1.138.0**. `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` lists 9 commits
(FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3);
`git -C ../LibKa0s diff --stat v1.138.0 v1.139.0` reports 60 files changed.

Step 0 pre-flight for this addon: the newest single-tag bundle `2026-12-22-v1.138.0` states base
v1.137.0, and `git show 828d066^:CLAUDE.md` names v1.137.0. ok, no correction.

## 3b. Actual version

Before the copy, `diff -rq <v1.138.0 extract>/LibKa0s libs/LibKa0s` shows only `Only in <extract>`
lines (the undeclared icons, the sound packs and the Forever data files pruned by the declarations);
`diff -rq <v1.138.0 extract>/testkit tests/_kit` is empty. Line and bytes agree.

## 3c. Per-file minor delta (from the tag's `LibKa0s.xml` and `LibKa0sForever.xml`)

| File | v1.138.0 (vendored) | v1.139.0 |
|---|---|---|
| TooltipBlock.lua | 4 | 5 |
| TooltipBlockRoles.lua | 1 | 2 |
| WidgetsReorder.lua | 8 | 9 |
| WidgetsReorderPool.lua | 1 | 2 |
| WidgetsVirtualBand.lua | 1 | 2 |
| ExportWindow.lua | 3 | 4 |
| ExportChat.lua | (new) | 1 (`LibKa0s.xml`, after `ExportWindow.lua`) |
| OptionsTabbed.lua | 5 | 6 |

Every other file is unchanged, the Forever aggregate included. No new major. No cross-major skew (the
payload was whole v1.138.0).

## 3d. Diffs

After the copy, before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` against the tag:
empty for both payloads. After the prune: only `Only in <extract>` lines for the undeclared icons,
the sound packs and the seven Forever files.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' \
  --exclude-dir=libs --exclude-dir=tests --exclude-dir=docs . | grep -oE 'LibKa0s-[A-Za-z]+-1\.0' | sort | uniq -c
```

Twenty-four majors looked up, unchanged from v1.138.0: Bus, Charts, Compat, Core (2), DebugLog, Env,
Glow, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim (6), Skin (3), Slash,
Stepper (4), Toast, Tooltip, Verdict, Widgets. Unwired: IconBrowser, Callout, WaypointArrow, Feed,
Export, TooltipBlock.

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: vendored 81, tag 81 (`diff -rq` of the two kit trees is empty: the kit did not
move in this range). The two payloads still move together in one commit (the v1.9.0 pairing rule),
satisfied by the whole-folder copy.

## 3g. Contract delta (majors that moved AND are consumed)

Moved and consumed: Widgets (WidgetsVirtualBand 2, WidgetsReorder 9, WidgetsReorderPool 2) and Options
(OptionsTabbed 6). Read from the tag's `CHANGELOG.md` `## v1.139.0` block, "What a consumer owes"
under each section. No `__Attach*` call in this addon's own code
(`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` is empty).

- WidgetsVirtualBand 2: `Redraw` inside a pass answers nil and is drawn once after; no member moves.
  This addon's hosts (`modules/CompactGroup.lua:950`, `modules/WindowGroup.lua:1104`, through
  `NS.VirtualBand`, `core/WidgetsSetup.lua:415`) redraw from their own scroll size hook
  (`core/WidgetsSetup.lua:466`), the path the fix was written for. Nothing owed in code.
- WidgetsReorder 9 / WidgetsReorderPool 2: opt-in only; no `ReorderList`/`ReorderPool` site here.
- OptionsTabbed 6: a degraded stub checked by `Kit.assertSurfaceParity` adds `KeepOwn` and `KeepDefer`.
  No suite here pins a moved minor or a `MODULES` set.

## Blockers

1. **Degraded stub parity** (OptionsTabbed 6): red in the parity suite, "parity: the Options helpers
   stub carries the whole live surface" (`KeepDefer is missing (live: function); KeepOwn is missing
   (live: function)`). Fix: `settings/OptionsSetup.lua`'s library-absent stub gains `H.KeepOwn`
   (answers `false`, as the library does outside a recorded draw) and `H.KeepDefer` (answers a `part`
   that just runs `fn`, a no-op `done` and `false`, the library's no-body answer).

Moved but not consumed: TooltipBlock 5 / TooltipBlockRoles 2 (TooltipBlock unwired here), ExportWindow 4
/ ExportChat 1 (Export unwired).

## 3h. Tags vendored and never recorded

The audit walk (horizon 2026-10-14, payload commits plus provenance rolls) against the store's
recorded tags prints nothing. No span bundle.

## 3i. Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 50, the next non-blank line after the provenance line.
Kept as is (decided: this step draws no new art). `LibKa0s forever: no.` kept on line 51; the TOC lists
only `libs\LibKa0s\LibKa0s.xml` (`grep -n LibKa0s DropWatcher.toc`: line 36). No `LibKa0s sounds:`
line: no packs shipped. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`,
WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a forgotten
name.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`:
`tests/test_mine_cells.lua:153`, `tests/test_tip_marks.lua:42,547` open declared icons only;
`tests/prose_waivers.lua:15` is a comment. No blocker.
