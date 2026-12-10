Delta: LibKa0s v1.130.1 -> v1.131.0

# Delta (2026-12-10, PF re-vendor)

Written before the copy, for PF-RV-DW of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`.
Payload taken from the tag: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools | tar -x -C <scratch>/new`.
The tag is newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.131.0`) and local only: it is cut
on the run branch and pushed at the run's finalize (`git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints
nothing; `git -C ../LibKa0s rev-parse v1.131.0^{commit}` prints `1eb4f011`). Nothing was fetched.

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-10-v1.130.1/`, states the base `v1.130.0` on line 1. The commit
that rolled the provenance line to v1.130.1 is `9925329` (SF-RV: re-vendor LibKa0s v1.130.1), and the line at its
parent names `v1.130.0`. `ok`; no base correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).
$ c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit); git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1        # c = 9925329
$ git log --format='%h %s' "$c..HEAD" -- CLAUDE.md                          # empty: no roll since
```

The two agree. Against `git archive v1.130.1`, `diff -rq <scratch>/old/LibKa0s libs/LibKa0s` lists only the
`Only in …/media/icons` lines and one `Only in …/media: sounds` line the declarations prune, and
`diff -rq <scratch>/old/testkit tests/_kit` is empty. **Base: v1.130.1.**

```
$ git -C ../LibKa0s log --oneline v1.130.1..v1.131.0
1eb4f011 PF-LK-03: v1.131.0's release record (bundle 20261210-150428, ANALYSIS, RESULTS row, release-notes line)
034cfdcb PF-LK-03: v1.131.0
7b1687f1 PF-LK-02: review fix, say plainly that the perfParent default is a claim a host must correct
889da520 PF-LK-04: review fix, a skin picker closed in combat settles the default only after combat
75db4188 PF-LK-04: a skin picker closed with no choice leaves the client's default skin
075790de PF-LK-02: TooltipBlock Guard passes perf.Note a parent so placement is observed
247cee3e PF-LK-01: Perf report says (no bucket fired) for an empty bucket table
86dfe54f Merge feat/2026-12-10-side-findings: LibKa0s v1.130.1
$ git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit
 LibKa0s/OptionsSkinPicker.lua      | 40 ++++++++++-----------
 LibKa0s/OptionsSkinPickerQueue.lua | 74 +++++++++++++++++++++++++++++++++++---
 LibKa0s/Perf.lua                   | 12 +++----
 LibKa0s/TooltipBlock.lua           | 25 +++++++++----
 4 files changed, 113 insertions(+), 38 deletions(-)
```

No tag sits between the two. Nothing under `testkit/` changes.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` are the v1.130.1 minors (3c's `old:` column). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved:

| File | old | new |
|---|---|---|
| TooltipBlock.lua | `LibKa0s-TooltipBlock-1.0`, 2 | 3 |
| OptionsSkinPicker.lua | `PICKER_MINOR = 12` | 13 |
| OptionsSkinPickerQueue.lua | `QUEUE_MINOR = 2` | 3 |
| Perf.lua | `LibKa0s-Perf-1.0`, 17 | 18 |

No file is new, no major is new, no file is behind, no `NEEDS_*` floor rises (CHANGELOG block v1.131.0). No
cross-major skew.

## 3d. Both diffs, before the copy

`diff -rq [--strip-trailing-cr] <scratch>/new/LibKa0s libs/LibKa0s`: the four files of 3c differ, plus the
`Only in <scratch>/new/LibKa0s/media/icons…` and `…/media: sounds` lines the declarations leave out. No
`Only in libs/LibKa0s` line, so nothing is deleted. `diff -rq <scratch>/new/testkit tests/_kit` is empty with and
without the flag: no line-ending drift.

## 3e. Consumption map

```
$ grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests . | wc -l
30
```

Thirty sites over 23 majors, unchanged. Of the moved majors, Drop Watcher looks up `LibKa0s-Options-1.0` (the skin
picker, `core/SkinSetup.lua:584-597`) and `LibKa0s-Perf-1.0` (its perf harness). It does not look up
`LibKa0s-TooltipBlock-1.0` (`grep -rn TooltipBlock --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` prints
nothing), so PF-LK-02 does not reach it.

## 3f. Kit revision, and the pairing rule

`Kit.VERSION = 74` in both `<scratch>/new/testkit/framework.lua:20` and `tests/_kit/framework.lua:20`. The kit does
not move. Both payloads are still copied whole in one commit.

## 3g. Contract delta

Moved majors that Drop Watcher consumes: Options (OptionsSkinPicker 13, OptionsSkinPickerQueue 3) and Perf 18.

- **Perf 18** (`docs/api/Perf/version-18.1.1.14-docs.md`): `P.FormatReport` prints `(no bucket fired)` under the
  bucket header of a record with no bucket. No member, argument or record field moves. No Drop Watcher suite pins a
  report's line count (`grep -rln "FormatReport" tests --include='*.lua' | grep -v _kit` prints nothing).
- **OptionsSkinPicker 13 / Queue 3** (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`;
  `LibKa0s/OptionsSkinPickerQueue.lua`, *THE CLIENT DEFAULT ON A CLOSE*): every player close settles a store whose
  `spec.get` answers no skin on `Skin:DefaultSkin()`, through `spec.set`. Drop Watcher's `get` is `NS.SkinChoice`
  (`core/SkinSetup.lua:427-429`), which answers `stored(skin.skin) or DEFAULT`, and `DEFAULT` is `NS.DEFAULT_SKIN`,
  itself `Skin:DefaultSkin()` (`core/SkinSetup.lua:105`; the profile default, `defaults/Profile.lua:297`). So `get`
  always answers a skin, the settle never fires, and the close's put-back already leaves the client default worn on
  a new profile. The tightened half asks nothing of a host whose `get` answers a skin.

`grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit .` finds no
site. No suite pins `MODULES.OptionsSkinPicker`, `MODULES.OptionsSkinPickerQueue`, `MODULES.Perf` or
`MODULES.TooltipBlock` (`grep -rnE "PICKER_MINOR|QUEUE_MINOR|MODULES\." tests --include='*.lua' | grep -v _kit`
prints only `tests/test_verdict_setup.lua:51-52`, Verdict and Sim, which do not move).

**Blockers:** none.

## 3h. Unrecorded vendored tags

The audit's walk since the store's first bundle (`2026-10-14`) against the store's bundles prints nothing: every
vendored tag through v1.130.1 has its bundle. No span bundle is written.

## 3i. The icon declaration

`CLAUDE.md:49`, the next non-blank line under the provenance line, is kept unchanged (32 names).
`git -C ../LibKa0s diff v1.130.1 v1.131.0 -- LibKa0s/media` is empty, and the range adds no library-drawn icon. No
sounds line, so sounds stay at none. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints the same four lines
as at v1.130.1 (`tests/prose_waivers.lua:15`, a comment; `tests/test_mine_cells.lua:153`;
`tests/test_tip_marks.lua:42,547`), every name declared. Not a blocker. No `__releaseChrome` mirror. The README
carries no provenance line.

## Pins

- Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
  `docs/module-map.md:5`. They move to v1.131.0 in the copy commit. Lines dating a change to an earlier re-vendor stay.
