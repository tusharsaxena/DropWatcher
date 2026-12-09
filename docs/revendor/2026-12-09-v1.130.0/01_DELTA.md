Delta: LibKa0s v1.129.0 -> v1.130.0

# Delta (2026-12-09, LG re-vendor)

Written before the copy. Run: Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (P4, the LibKa0s v1.130.0
re-vendor; its `GAPS.md` consumer lists name Drop Watcher in G-02, G-11, G-23 and G-37).
Payload taken from the tag: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools | tar -x -C <scratch>/new`.
The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints `aef8b29e…  refs/tags/v1.130.0`; the
commit is `b59690cd`), and it is the newest (`git -C ../LibKa0s tag --sort=-v:refname | head -1` prints `v1.130.0`).

## Step 0: pre-flight

The newest single-tag bundle, `docs/revendor/2026-12-08-v1.129.0/`, states the base `v1.124.1` on line 1. The commit
that rolled the provenance line to v1.129.0 is `9d4526d` (RV-DropWatcher), and the line at its parent names
`v1.124.1`. Step 0's loop prints `DropWatcher  2026-12-08-v1.129.0  base v1.124.1  vendored-before v1.124.1@9d4526d  ok`.
No base correction is owed.

## 3a. Claimed version, and the base

```
$ grep -n '[Bb]undles' CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).
$ c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit); git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0        # c = 9d4526d
$ git log --format='%h %s' "$c..HEAD" -- CLAUDE.md                          # empty: no roll since
```

The two agree. The payload today matches the library at v1.129.0: `diff -rq` against `git archive v1.129.0` lists only
the icons and sounds the declaration prunes, and the kit is identical. **Base: v1.129.0.**

`git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` lists 26 commits: the v1.129.0 sweep's tail (ISS-LK129,
LK-REL-129), the thirteen LG items (LG-01 to LG-13) and the release commits (LG-REL). No tag sits between the two.
`git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit` ends `18 files changed, 506 insertions(+), 82
deletions(-)`.

## 3b. Actual version

The minors in `libs/LibKa0s/*.lua` are the v1.129.0 minors (3c's `old:` column). Line and bytes agree.

## 3c. Per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, printing only the files whose constant moved:

| File | Old | New |
|---|---|---|
| `Callout.lua` | `MINOR` 7 | 8 |
| `WaypointArrow.lua` | `MINOR` 3 | 4 |
| `Options.lua` | `MINOR` 40 | 41 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR` 47 | 48 |
| `OptionsFlow.lua` | `FLOW_MINOR` 3 | 4 |
| `OptionsHeader.lua` | `HEADER_MINOR` 1 | 2 |
| `OptionsCompose.lua` | `COMPOSE_MINOR` 21 | 22 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 1 | 2 |
| `Sim.lua` | `MINOR` 7 | 8 |
| `SimPanel.lua` | `SIM_PANEL_MINOR` 12 | 13 |
| `SimPanelRender.lua` | `RENDER_MINOR` 5 | 6 |

`Schema.lua` and `SimTimeline.lua` change bytes with no minor (comments only: LG-03's `S.ApplyDefault` doc comment and
LG-01's two SimTimeline comments). No file is new, no major is new, no file is behind, so there is no cross-major
skew. The CHANGELOG says no `NEEDS_*` floor rises.

## 3d. Both diffs, before the copy

```
$ diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s     # media/icons and media/sounds lines aside
```

Thirteen `differ` lines, exactly 3c's eleven files plus `Schema.lua` and `SimTimeline.lua`. No `Only in libs/LibKa0s`
line, so nothing is deleted from the payload. The byte diff lists the same thirteen and nothing else.

```
$ diff -rq <scratch>/new/testkit tests/_kit
Files …/README.md, framework.lua, prose_lists.lua, prose_selftests.lua, secrets.lua differ
```

Every `Only in <scratch>/new/LibKa0s/media/…` line is an icon or a sound pack the declaration leaves out.

## 3e. Consumption map

```
$ grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --include='*.lua' --exclude-dir=libs --exclude-dir=tests .
```

Thirty sites over twenty-three majors, unchanged from v1.129.0: Bus 1, Charts 1, Compat 1, Core 2, DebugLog 1, Env 1,
Glow 1, Item 1, Launcher 1, Lifecycle 1, Media 1, Options 1, Perf 1, Pool 1, Role 1, Schema 1, Sim 5, Skin 3, Slash 1,
Toast 1, Tooltip 1, Verdict 1, Widgets 1. The majors that moved and that Drop Watcher looks up: Options
(`settings/OptionsSetup.lua:11`) and Sim (`core/SimSetup.lua:41`, `core/VerdictSetup.lua:43`, `modules/Sim.lua:287`,
`modules/SimRoster.lua:52`, `modules/TestData.lua:355`); Schema's change is a comment. Moved and not looked up: Callout
and WaypointArrow, both recorded as deliberately unwired (`docs/ARCHITECTURE.md:14-25`).

## 3f. Kit revision, and the pairing rule

`Kit.VERSION = 73` in `<scratch>/new/testkit/framework.lua:20`, `Kit.VERSION = 72` in `tests/_kit/framework.lua:20`.
Revision 73 carries LG-12 (`Kit.expose` publishes the secret simulator, `installSecretValue(env)`,
`installSecretType(env)`) and LG-13 (`SKIPPED_DIRS` adds `docs/seed-research/`, `docs/test-sim/` and
`docs/settings-rework/`). Both payloads are copied whole in one commit, which satisfies the pairing rule by
construction. No suite pins `KIT_VERSION` (`tests/run.lua:258` hands `Kit.VERSION` to the suites, and nothing asserts
it).

## 3g. Contract delta

Read for the two majors that moved and that this addon looks up, from the tag's CHANGELOG block v1.130.0 (each
entry's *What a consumer owes*) and the two API documents for each: Options
`docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` (v1.129.0) against
`version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (v1.130.0), and Sim `version-7.3.12.5-docs.md`
against `version-8.3.13.6-docs.md`.

- **OptionsFlow 4 (LG-09): a changed sentence under a surface Drop Watcher drives on every page.** The `subgroup` row of
  the field table, Options 40 doc line 4200, ends at "the same name under two groups draws twice"; at Options 41
  line 4277 it gains "From F4 … a row with no `subgroup` there still draws under the last heading, as before, and is
  reported through `geterrorhandler`". No signature moves; a page carrying such a row raises a Lua error report the
  moment it opens. This is the range's one contract change in 3g's sense. Checked before the copy in a scratch copy
  of the tree carrying the v1.130.0 payload: every page and every tab of its strip opened headless on both clients
  with a collecting `geterrorhandler` on the mock table, **zero reports**; the same walk with one planted stray row
  under *Window > Layout* (after its *Tables* subsection) reports it, so the walk is falsifiable. Not a blocker. The
  walk lands as a standing case in the copy commit, so a later row cannot bring the report back unseen.
- **OptionsComposeMaster 2 (LG-03):** the composed *Test mode* row declares `default = false` (Options 41 doc line 87).
  Drop Watcher already passes `defaults.testMode = false` (`settings/Panel.lua:58-63`, TS-5 of
  `docs/test-sim/2026-12-09/`), which still wins leaf by leaf, so the row is byte-identical. Nothing owed.
- **Options 41 (LG-07):** one new instance member, `O.RefuseInCombat` (Options 41 doc line 2752). Opt-in, but the
  library-absent Options stub that `tests/test_surface_parity.lua` ("the Options helpers stub carries the whole live
  surface") holds to the live surface by name owes it, as a stub, in the copy commit.
- **OptionsCompose 22 (LG-04, LG-05):** `needs` is opt-in and byte-identical without it. The Font flags *From skin*
  tooltip now names "the General page > Skin"; Drop Watcher's `settings/ComposedRows.lua` FontGroup passes no
  `tooltips.fontFlags`, so its flags row takes the new words. Its `fontFromSkin` tooltip is its own override, and no
  test or smoke row quotes the old library words (`grep -rn "Font outline setting\|this addon's Skin tab"` outside the
  vendored folders and the frozen stores prints nothing). Nothing owed.
- **OptionsHeader 2, OptionsWidgets 48:** `PageHeader{ layout }` and `Section{ parent }`, opt-in. Nothing owed.
- **Sim 8 / SimPanel 13 / SimPanelRender 6 (LG-02):** `d.panel.close` also takes `"session"`; any other string raises
  at `New`. Drop Watcher passes `false` (`modules/SimPanel.lua:143`), unchanged. No member moves. The Sim 7 pin in
  `tests/test_verdict_setup.lua:51` is owed a re-pin.
- **LG-01:** the Sim 7.3.12.5 document's host contract corrected in place, and carried into 8.3.13.6 (H5, H7, H8, the
  C.11 ruling narrowed, *What a consumer owes*). Docs only; it closes the one Upstream item of
  `docs/test-sim/2026-12-09/03_FIX_LIST.md` (that bundle is frozen; it is closed here, never there).
- **Kit 73:** `Kit.expose` now carries `secret` and `isSecret` itself, each only where the runner left the key nil.
  `tests/run.lua:259-261` passes both by hand under a comment saying `Kit.expose` "leaves out" the simulator; the
  lines still work, and the comment is now false (a Step 5 candidate).

`grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit .` finds no site.

**Blockers:** none in the contract sense. The copy commit owes the Options stub's `RefuseInCombat`, the Sim 8 re-pin
and the OptionsFlow 4 page walk.

## 3h. Unrecorded vendored tags

The audit's walk (payload commits plus provenance rolls since the store's first bundle, `2026-10-14`) against the
store's bundles prints nothing. No span bundle is written.

## 3i. The icon declaration

`CLAUDE.md:49`, the next non-blank line under the provenance line, is kept unchanged (32 names). No release in the
range adds a library-drawn icon a Drop Watcher surface draws: the tag's `docs/releasing.md` section *Library-drawn
icons are the host's to declare* is byte-identical to v1.129.0's, `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 --
LibKa0s/media` is empty, and WaypointArrow's new `sampleStrip` is drawn only by a WaypointArrow host. No sounds line,
so sounds stay at none. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

```
$ grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
tests/prose_waivers.lua:15     (a comment)
tests/test_mine_cells.lua:153  tests/test_tip_marks.lua:42,547
```

Every name they open is declared, and both suites were green at v1.129.0 against the same pruned folder. Not a
blocker. No `__releaseChrome` mirror (`grep -rn '__releaseChrome' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit .` prints nothing). The README carries no provenance line.

## Pins

- `tests/test_verdict_setup.lua:44-52` pins `MODULES.Sim` 7: re-pinned to 8 in the copy commit (its name moves with it).
- No suite pins an Options file minor or `KIT_VERSION`. `tests/loader.lua` reads the library's file list from
  `LibKa0s.xml`, and no file is added.
- Doc lines that state the bundled version as current: `CLAUDE.md:48`, `docs/ARCHITECTURE.md:14` and
  `docs/module-map.md:5`. The majors count (thirty-one) and the unwired list do not move.

## After the copy

Both content diffs and both byte diffs were empty against the whole copy before the prune. The tag's
`tools/prune-icons.lua` then removed the 362 sound files and the 5805 undeclared icon files the copy brought back,
ending `32 icon(s) declared; kept 37 file(s)` and `sounds none`; `git status` shows nothing under
`libs/LibKa0s/media/` changed against v1.129.0's pruned folder.

A first gate run in a scratch copy of the tree was red in two cases, both named above: the Options stub's
`RefuseInCombat is missing` (`tests/test_surface_parity.lua`) and the Sim 7 pin (`tests/test_verdict_setup.lua`). In
the copy commit the library-absent Options stub (`settings/OptionsSetup.lua`) gains `H.RefuseInCombat`, answering
false (no page, no lock), the pin moves to Sim 8, and `tests/test_settings_pages.lua` gains the OptionsFlow 4 page
walk and its falsifiable twin. Kit 73's prose self-test adds one case. Retail total 2655 -> 2658.
