Delta: LibKa0s v1.131.1 -> v1.132.0

# Delta (2026-12-13, issue-batch re-vendor)

Written for RV-DW of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`. Payload taken from the tag:
`git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. The tag is newest
(`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.132.0`) and local only: it is cut on the run branch
and pushed at the run's finalize (`git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing;
`git -C ../LibKa0s rev-parse v1.132.0^{commit}` prints `0c70eaf4`). The tag carries the run's independent review
fixes (`git -C ../LibKa0s merge-base --is-ancestor af5e44a2 v1.132.0` succeeds). Nothing was fetched.

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-10-v1.131.0/`, states the base `v1.130.1` on line 1. The commit
that rolled the provenance line to v1.131.0 is `ee9d0be` (PF-RV-DW: re-vendor LibKa0s v1.131.0), and the line at its
parent names `v1.130.1`. `ok`; no base correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).
$ c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit); git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1        # c = a2bc024
```

The two agree. Against `git archive v1.131.1`, `diff -rq <scratch>/old/LibKa0s libs/LibKa0s` lists only the
`Only in …/media/icons` lines and one `Only in …/media/sounds: callout` line the declarations prune, and
`diff -rq <scratch>/old/testkit tests/_kit` is empty. **Base: v1.131.1.**

```
$ git -C ../LibKa0s log --oneline v1.131.1..v1.132.0
0c70eaf4 LK-TAG: v1.132.0's release record (bundle 20261213-225640, ANALYSIS, RESULTS row, release-notes line)
9371f3da LK-TAG: v1.132.0
af5e44a2 LK-REV: a frame pick always hands the keyboard on; the real-name recorder reaches metatable methods
05ef2fc2 LK-EUI: an EllesmereUI-painted checkbox keeps its inset and hover (SkinEUI minor 5)
534096c5 LK-TABS: a muted tab, a grayed label for a switched-off section (OptionsTabs minor 19)
8a432870 LK-FP: a frame picker peeled from Aura Master (WidgetsFramePick minor 1)
3f6c5604 LK-135: the Lock frame preview sentence names the player's own content (OptionsComposeMaster minor 3)
b517dfd6 LK-136: a perf capture names its client, and on Forever its whole player (Perf minor 19)
a5e713a3 LK-137: a stock minimize mark and a fold helper (WidgetsHeader minor 5)
173ca1e1 LK-138: the sample "you" (Sim minor 9) and the kit's real-name check (revision 75)
$ git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit
 LibKa0s/LibKa0s.xml | 1 +, OptionsComposeMaster.lua | 9, OptionsTabs.lua | 34, Perf.lua | 69, Sim.lua | 53,
 SkinEUI.lua | 25, WidgetsFramePick.lua | 368 (new), WidgetsHeader.lua | 255, testkit/README.md | 27,
 testkit/framework.lua | 6, testkit/real_name.lua | 229 (new); 11 files, 1047 insertions, 29 deletions
```

No tag sits between the two.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` are the v1.131.1 minors (3c's `old:` column). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved:

| File | old | new |
|---|---|---|
| SkinEUI.lua | `EUI_MINOR = 4` | 5 |
| WidgetsHeader.lua | `HEADER_MINOR = 4` | 5 |
| WidgetsFramePick.lua | (new file) | `FRAMEPICK_MINOR = 1` |
| OptionsTabs.lua | `TABS_MINOR = 18` | 19 |
| OptionsComposeMaster.lua | `MASTER_MINOR = 2` | 3 |
| Perf.lua | `LibKa0s-Perf-1.0`, 18 | 19 |
| Sim.lua | `LibKa0s-Sim-1.0`, 8 | 9 |

One file is new (`WidgetsFramePick.lua`, loaded by `LibKa0s.xml` after `WidgetsDragPlace.lua`), no major is new, no
file is behind, no `NEEDS_*` floor rises (CHANGELOG block v1.132.0). No cross-major skew. Drop Watcher's tests load
the library through `LibKa0s.xml`, not by file name (`grep -rn 'WidgetsDragPlace' tests --include='*.lua' | grep -v
_kit` prints nothing), so the new file needs no runner edit.

## 3d. Both diffs, before the copy

`diff -rq <scratch>/new/LibKa0s libs/LibKa0s`: the seven files of 3c differ or are new, plus `LibKa0s.xml`, the
`Only in <scratch>/new/LibKa0s/media/icons…` lines and the `…/media/sounds: callout` line the declarations leave out.
No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e. Consumption map

```
$ grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests . | wc -l
30
```

Thirty sites over 23 majors, unchanged. Of the moved majors Drop Watcher looks up Options (settings, the skin
picker), Widgets (`core/WidgetsSetup.lua`), Skin (`core/SkinSetup.lua`), Sim (`core/SimSetup.lua`,
`core/VerdictSetup.lua`, `modules/Sim.lua`, `modules/TestData.lua`, `modules/SimRoster.lua`) and Perf
(`core/PerfSetup.lua`).

## 3f. Kit revision, and the pairing rule

`Kit.VERSION = 75` in `<scratch>/new/testkit/framework.lua:20`, 74 in `tests/_kit/framework.lua:20` before the copy.
The kit moves with the library in the one copy commit, both payloads whole (the pairing rule since v1.9.0). No suite
pins `KIT_VERSION` (`tests/run.lua:258` publishes it, nothing compares it).

## 3g. Contract delta

Moved majors Drop Watcher consumes: Options (OptionsTabs 19, OptionsComposeMaster 3), Widgets (WidgetsHeader 5,
WidgetsFramePick 1), Skin (SkinEUI 5), Sim 9 and Perf 19. Read against the API documents
`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`,
`docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`,
`docs/api/Sim/version-9.3.13.7-docs.md` and `docs/api/Perf/version-19.1.1.14-docs.md`, each against its predecessor:

- **OptionsTabs 19:** an opt-in `muted` tab field; nothing moves for a host that passes none.
- **OptionsComposeMaster 3:** the `lockIsPreview` Lock frame tooltip sentence. Drop Watcher composes no Lock frame
  row with `lockIsPreview` (`grep -rn lockIsPreview --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`
  prints nothing), and no suite or smoke row quotes the sentence.
- **WidgetsHeader 5:** `HeaderButtons`' opt-in `spec.minimize` and `W.Fold`; no window carries the mark until its
  host passes `spec.minimize`. Drop Watcher's title-bar strip passes none, so it draws as before.
- **WidgetsFramePick 1:** new surface, nothing reaches it uncalled.
- **SkinEUI 5:** `S.Checkbox`'s `borderInset` under EllesmereUI; Drop Watcher passes none.
- **Sim 9:** lib-level `SAMPLE_YOU`, `SampleYou`, `SampleYouAs`; no session, seam, panel or verb member moves. The
  one suite that pins `MODULES.Sim` (`tests/test_verdict_setup.lua:53`) re-pins 9 in the copy commit.
- **Perf 19:** a report and the start ack gain a `client:` line. No Drop Watcher suite counts a report's context
  lines or matches a Forever `who:` line (`grep -rln "FormatReport\|who:" tests --include='*.lua' | grep -v _kit`
  prints nothing).

`grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit .` finds no
site.

**Blockers:** none.

## 3h. Unrecorded vendored tags

The audit's walk since the store's first bundle (`2026-10-14`) against the store's bundles prints `v1.131.1`: the
hotfix re-vendor `a2bc024` (RV-1311) wrote no bundle. One consolidated span bundle,
`../2026-12-13-v1.131.1-v1.131.1/`, records it.

## 3i. The icon declaration

`CLAUDE.md:49`, the next non-blank line under the provenance line, is kept unchanged (32 names). The range adds no
library-drawn icon this addon wires: the new `minimise`/`expand` faces belong to `spec.minimize`, which Drop Watcher
does not pass (3g). No sounds line, so sounds stay at none. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the
backstop.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints the same four lines
as at v1.131.0 (`tests/prose_waivers.lua:15`, a comment; `tests/test_mine_cells.lua:153`;
`tests/test_tip_marks.lua:42,547`), every name declared. Not a blocker. No `__releaseChrome` mirror. The README
carries no provenance line.

## Pins

- Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
  `docs/module-map.md:5`. They move to v1.132.0 in the copy commit.
- `tests/test_verdict_setup.lua`'s `MODULES.Sim` pin, 8 -> 9.
