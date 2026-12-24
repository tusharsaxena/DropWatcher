Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks' pre-release remediation run (`feat/2026-12-24-pre-release-remediation`).
A non-interactive run: the owner pre-approved taking this command's own recommendations; no interview, no
issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance line
before the v1.140.1 re-vendor (`git show 94fd30d^:CLAUDE.md`) named v1.140.0. Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`) is `94fd30d` (LN-RV2-DropWatcher), whose
line names v1.140.1. `diff -rq` of both payloads against `git archive v1.140.1 LibKa0s testkit` showed only
the extract-side files the declarations prune (undeclared icons, `media/sounds/callout`, the Forever
files); the kit matched exactly. Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC: v1.141.0's release record (...)
       e26471e9 LK-TOY-REL: v1.141.0
       efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel (...)
       df4c0da9 Merge branch 'feat/2026-12-23-load-notices' (...)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit tools
    -> LibKa0s/ForeverDB.lua | 313 +--, LibKa0s/ForeverDBSpots.lua | 324 + (new),
       LibKa0s/LibKa0sForever.xml | 1 +

## 3b. Actual version

Line and bytes agreed: no file in the tag's `LibKa0s.xml` differs from v1.140.1.

## 3c. Per-file minor delta (files in the tag's LibKa0s.xml)

The loop over `LibKa0s.xml` prints no row: every file it loads keeps its minor. The movement is in the
Forever-only set (`LibKa0sForever.xml`): ForeverDB minor 10 -> 11, ForeverDBSpots minor 1 (new). Drop
Watcher declares `LibKa0s forever: no.`, so neither file ships. No cross-major skew.

## 3d. Diffs

After the copy, before the prune: `diff -r --strip-trailing-cr` empty for both payloads. After the prune:
only `Only in <extract>` lines for undeclared icons, the undeclared sound pack and the 8 Forever-list files.
`git status` after the prune shows no change under `libs/` or `tests/_kit/`: the shipped payload is
byte-identical to v1.140.1's.

## 3e. Consumption

Unchanged; no consumed major moved (ForeverDB is not looked up: `grep -rnE 'ForeverDB|Recipes|GatherNodes'
--include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds comments and locale strings only).

## 3f. Kit revision

81 at both tags (`grep -n Kit.VERSION tests/_kit/framework.lua`); the payloads move together.

## 3g. Contract delta

ForeverDB 10 -> 11 (`docs/api/ForeverDB/version-11.4.3.1-docs.md`) adds `IsToy` and peels `WorldToMap` /
`Spots` into `ForeverDBSpots.lua` with no answer changed. The changelog's *What a consumer owes* names
hosts that load library files by name, pin ForeverDB 10, or stub the ForeverDB table; Drop Watcher does
none of these (no ForeverDB lookup, no stub, its tests load through the kit). **Blockers: none.**

## 3h. Unrecorded tags

None: the last re-vendor (`94fd30d`, v1.140.1) has its bundle, and that bundle's 3h found the store
contiguous.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (32 names) kept unchanged; no candidate draws a new name. No suite outside `tests/_kit`
assumes the whole icon folder beyond what the v1.140.1 bundle already recorded (unchanged).

## 3k. Forever declaration

`forever: no` (one line, `CLAUDE.md`). No Forever-only member is read by addon code (3e's grep), so `no`
stays right. The tag's `tools/prune-icons.lua` reads the line and removed the 8 listed files
(`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`,
`LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). `DropWatcher.toc` names only
`libs\LibKa0s\LibKa0s.xml`; no TOC change.
