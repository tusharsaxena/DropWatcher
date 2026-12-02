Delta: LibKa0s v1.124.0 -> v1.124.1

# Delta (2026-12-02, RV1241-DW)

Written before the copy. Run: Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/` (item RV1241-DW).
Payload taken from the tag: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools | tar -x -C <scratch>/new`.
The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.124.1` prints `4b3d69b…  refs/tags/v1.124.1`).

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-01-v1.124.0/`, states the base `v1.120.0` on line 1. The commit
that rolled the provenance line to v1.124.0 is `c3ff0f2`, and the line at its parent names `v1.120.0`. Verdict: ok.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).
$ c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit); git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0        # c = c3ff0f2
```

The two agree, and the payload today matches the library at v1.124.0 (`diff -rq` against `git archive v1.124.0`: only
the icons and sounds the declaration prunes). **Base: v1.124.0.**

```
$ git -C ../LibKa0s log --oneline v1.124.0..v1.124.1
2189d2e0 Merge fix/2026-12-02-dragplace-secret-compare: v1.124.1, secret-safe number readers
b295f4e9 v1.124.1: Address review findings
e9592d61 v1.124.1: Every payload number reader asks issecretvalue first
19b18d98 WidgetsDragPlace 2: Ask issecretvalue before comparing a placed number
80dcfc93 Merge feat/2026-12-01-revendor-libka0s-v1-124: sync docs for the v1.124.0 re-vendor (SD124-LK)
a6e79c76 SD124-LK: Sync docs for the v1.124.0 re-vendor
```

`git -C ../LibKa0s diff --stat v1.124.0 v1.124.1` touches eight payload files (`Callout.lua`, `Feed.lua`,
`FeedInput.lua`, `FeedModel.lua`, `FeedPreview.lua`, `FeedRow.lua`, `FeedRowFit.lua`, `WidgetsDragPlace.lua`), plus the
library's own docs and tests. Nothing under `testkit/` and no file added to or removed from the payload.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` are the v1.124.0 minors (3c's `old:` column). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved:

| File | Old | New |
|---|---|---|
| `Feed.lua` | `MINOR` 3 | 4 |
| `FeedModel.lua` | `MODEL_MINOR` 5 | 6 |
| `FeedRow.lua` | `ROW_MINOR` 4 | 5 |
| `FeedRowFit.lua` | `FIT_MINOR` 1 | 2 |
| `FeedInput.lua` | `INPUT_MINOR` 2 | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 1 | 2 |
| `Callout.lua` | `MINOR` 6 | 7 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR` 1 | 2 |

Version keys: Widgets `31.4.7.18.3.8.8.7.3.2.2`, Feed `4.6.5.2.3.2`, Callout `7.1.1.6`. No file is new and no file is
behind, so there is no cross-major skew. No `NEEDS_*` floor rises.

## 3d. Both diffs, before the copy

```
$ diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s     # media/icons and media/sounds lines aside
Files …/Callout.lua and libs/LibKa0s/Callout.lua differ
Files …/Feed.lua … FeedInput.lua … FeedModel.lua … FeedPreview.lua … FeedRow.lua … FeedRowFit.lua differ
Files …/WidgetsDragPlace.lua and libs/LibKa0s/WidgetsDragPlace.lua differ
$ diff -rq <scratch>/new/testkit tests/_kit                          # empty
```

The eight differing files are exactly 3c's. Every `Only in <scratch>/new/LibKa0s/media/…` line is an icon or a sound
pack the declaration leaves out. There is no `Only in libs/LibKa0s` line.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/` finds 28 majors looked up. Among
the three that moved, Drop Watcher looks up `Widgets` (25 sites), `Feed` (5) and `Callout` (3). It sets no
`spec.place` on any drag handle (the only `place = {` in its source is `modules/TestData.lua`'s encounter data), so
WidgetsDragPlace's change reaches it only as a library-internal path it does not drive.

## 3f. Kit revision, and the pairing rule

`Kit.VERSION = 68` in both `<scratch>/new/testkit/framework.lua` and `tests/_kit/framework.lua`. The kit does not move.
Both payloads are still copied whole in one commit, which satisfies the pairing rule by construction.

## 3g. Contract delta

Read for the three majors that moved and that this addon looks up, from the tag's own documents:

- Widgets `docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.2-docs.md`, "What changed at this version": the place
  spec's private number reader asks `issecretvalue` first. "No member, field or default changes." What a consumer
  owes: "nothing in code"; the six place-spec hosts re-run their unlock smoke. Drop Watcher is not one of them.
- Feed `docs/api/Feed/version-4.6.5.2.3.2-docs.md`, same section: every file's private `finite` asks first. "What a
  consumer owes at its re-vendor: nothing."
- Callout `docs/api/Callout/version-7.1.1.6-docs.md`, same section: the same, "What a consumer owes at its re-vendor:
  nothing."

No sentence under an existing surface changed and no MUST appeared. `grep -rn '__Attach[A-Za-z]*'` outside the
vendored folders finds no site. **Blockers: none.**

## 3h. Unrecorded vendored tags

The audit's walk (payload commits plus provenance rolls since the store's first bundle) against the store's bundles
prints nothing. No span bundle is written.

## 3i. The icon declaration

`CLAUDE.md:49`, the next non-blank line under the provenance line, is kept unchanged (32 names). The release adds no
library-drawn icon. No sounds line, so sounds stay at none. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

`tests/test_mine_cells.lua:150` and `tests/test_tip_marks.lua:42,547` open icon files by name. Every name they open is
declared, and both suites were green at v1.124.0 against the same pruned folder. Not a blocker.

## Pins

No suite outside `tests/_kit/` pins a Widgets, WidgetsDragPlace, Feed or Callout minor or version key (grep for
`WidgetsDragPlace`, the old keys and `MODULES.(Feed|Callout|Widgets)` in `tests/`). Doc lines that state the bundled
version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and `docs/module-map.md:4`, rolled in the re-vendor
commit. Dated smoke-check headings that name v1.124.0 record when those checks arrived and stay.
