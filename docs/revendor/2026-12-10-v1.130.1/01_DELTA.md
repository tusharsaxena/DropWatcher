Delta: LibKa0s v1.130.0 -> v1.130.1

# Delta (2026-12-10, SF re-vendor)

Written before the copy. Payload taken from the tag:
`git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools | tar -x -C <scratch>/new`. The tag is pushed
(`git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints `871239e8…  refs/tags/v1.130.1`; the commit is
`0fb3ee3e`), and it is the newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.130.1`).

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-09-v1.130.0/`, states the base `v1.129.0` on line 1. The commit
that rolled the provenance line to v1.130.0 is `ed092b9` (LG: re-vendor LibKa0s v1.130.0), and the line at its parent
names `v1.129.0`. Step 0's loop prints `base v1.129.0  vendored-before v1.129.0@ed092b9  ok`. No base correction is
owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).
$ c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit); git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0        # c = ed092b9
$ git log --format='%h %s' "$c..HEAD" -- CLAUDE.md                          # empty: no roll since
```

The two agree. The payload today matches the library at v1.130.0: `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s`
against `git archive v1.130.0` lists only the `Only in …/media/icons` and `…/media/sounds` lines the declaration
prunes, and `diff -rq <scratch>/claimed/testkit tests/_kit` is empty. **Base: v1.130.0.**

```
$ git -C ../LibKa0s log --oneline v1.130.0..v1.130.1
0fb3ee3e SF-LIB: v1.130.1's release record (bundle 20261210-011810, ANALYSIS, RESULTS row, release-notes lines)
8fbfb952 SF-LIB: v1.130.1
67f4cb8f SF-LIB: kit revision 74, the runner reads perf rows wider than five columns
$ git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s testkit
 3 files changed, 36 insertions(+), 14 deletions(-)      # testkit/README.md, framework.lua, run-automated-tests.sh
```

No tag sits between the two. Nothing under `LibKa0s/` changes.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` are the v1.130.0 minors, and the tag's are the same (3c). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), printing only the files whose constant moved, prints none:
`files=113 moved=0`. No file is new, no major is new, no file is behind, so there is no cross-major skew. The tag's
CHANGELOG block v1.130.1 says the same: "every file at its v1.130.0 minor … No payload file changes, no major is new,
and no `NEEDS_*` floor rises."

## 3d. Both diffs, before the copy

```
$ diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s     # media/icons and media/sounds lines aside
$ diff -rq                     <scratch>/new/LibKa0s libs/LibKa0s     # the same
```

Both empty apart from 5805 `Only in <scratch>/new/LibKa0s/media/icons…` lines and one `…/media: sounds` line, the
icons and sound packs the declaration leaves out. No `Only in libs/LibKa0s` line, so nothing is deleted.

```
$ diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit       # and without the flag: the same three
Files …/README.md and tests/_kit/README.md differ
Files …/framework.lua and tests/_kit/framework.lua differ
Files …/run-automated-tests.sh and tests/_kit/run-automated-tests.sh differ
```

Content and bytes agree, so there is no line-ending drift; the three files are exactly the range's kit change.

## 3e. Consumption map

```
$ grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests . | wc -l
30
```

Thirty sites, unchanged from v1.130.0 (that bundle's 3e lists them by major). No major moved, so no lookup is
affected.

## 3f. Kit revision, and the pairing rule

```
$ grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua
<scratch>/new/testkit/framework.lua:20:Kit.VERSION = 74
tests/_kit/framework.lua:20:Kit.VERSION = 73
```

Revision 74 carries KC-AT-1 alone: `run-automated-tests.sh`'s perf suite counts and tables a scenario row wider than
five columns when every field after the iteration count is a number. Both payloads are copied whole in one commit,
which satisfies the pairing rule by construction. No suite pins `KIT_VERSION`
(`grep -rn 'KIT_VERSION\|Kit.VERSION' tests --include='*.lua' | grep -v _kit/` prints only `tests/run.lua:258`, which
hands `Kit.VERSION` to the suites; nothing asserts it).

## 3g. Contract delta

No LibStub minor moved (3c), so no major's API document has a new version to read; the intersection of moved majors
and looked-up majors is empty. The kit's documents were read instead:
`git -C ../LibKa0s diff v1.130.0 v1.130.1 -- docs/api/testkit/` marks `version-73-docs.md` Superseded and adds
`version-74-docs.md`, whose *What changed* table keeps the five-field row "as through revision 73, whatever the other
fields hold" and states "A five-column table renders byte for byte as it did through revision 73."

Drop Watcher's `tests/perf.lua:305-307` prints a five-field header and five-field rows
(`scenario iters ms/iter notes/iter bytes/iter`), and `docs/automated-tests/RESULTS.md`'s `## Perf` table has those
five columns. Its runner output is unchanged by revision 74. Nothing is owed.

`grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit .` finds no
site.

**Blockers:** none.

## 3h. Unrecorded vendored tags

The audit's walk (payload commits plus provenance rolls since the store's first bundle, `2026-10-14`) against the
store's bundles prints nothing. No span bundle is written.

## 3i. The icon declaration

`CLAUDE.md:49`, the next non-blank line under the provenance line, is kept unchanged (32 names).
`git -C ../LibKa0s diff v1.130.0 v1.130.1 -- LibKa0s/media` is empty, and the tag's `docs/releasing.md` changes only
its semver example, its v1.130.1 release-notes line and its provenance example; the section *Library-drawn icons are
the host's to declare* does not move. No sounds line, so sounds stay at none. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the
backstop.

## 3j. Tests that assume the whole icon folder

```
$ grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
tests/prose_waivers.lua:15     (a comment)
tests/test_mine_cells.lua:153  tests/test_tip_marks.lua:42,547
```

Every name they open is declared, and both suites were green at v1.130.0 against the same pruned folder. Not a
blocker. No `__releaseChrome` mirror (`grep -rn '__releaseChrome' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit .` prints nothing). The README carries no provenance line.

## Pins

- No suite pins a LibStub minor that moves, or `KIT_VERSION`.
- Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
  `docs/module-map.md:5`. They move to v1.130.1 in the copy commit. Lines that date a change to the v1.130.0
  re-vendor (`docs/data-flow.md:1338`, `docs/module-map.md:129`, `docs/schema.md:491`, `docs/settings-panel.md:76`,
  `docs/testing.md:154,490`) stay: they are history, true as written.
