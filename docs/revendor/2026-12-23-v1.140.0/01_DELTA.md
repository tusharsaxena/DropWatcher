Delta: LibKa0s v1.139.1 -> v1.140.0

Item LN-RV-DropWatcher of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: the re-vendor that carries
the load-time announcer (LN-LK-01) into Drop Watcher. A non-interactive run: no interview, no issue filed.
The announcer's adoption is the run's own item LN-AD-DropWatcher, a separate commit.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.1/01_DELTA.md` line 1 states `v1.139.0 -> v1.139.1`; the provenance line
before the v1.139.1 re-vendor (`ac53deb^`) named v1.139.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.1 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`) is `ac53deb` (FU-RV2-DropWatcher), whose
line names v1.139.1. `diff -rq --strip-trailing-cr` of both payloads against `git archive v1.139.1 LibKa0s
testkit` showed only the extract-side files the addon's declarations prune. Base: **v1.139.1**.

    git -C ../LibKa0s log --oneline v1.139.1..v1.140.0
    -> 2aebed8f LN-LK-REC: v1.140.0's release record (...)
       afe69995 LN-LK-REL: v1.140.0
       2025ef26 LN-LK-01: the load-time announcer (Stepper 2, ForeverDBLoad 3, ForeverDBCreatures 4, Recipes 4)
       72fe34e7 Merge branch 'feat/2026-12-22-ir-followups' (...)
       d82d0b14 SD-FU: sync docs with the IR follow-ups (...)
    git -C ../LibKa0s diff --stat v1.139.1 v1.140.0 -- LibKa0s testkit tools
    -> LibKa0s/ForeverDBCreatures.lua, LibKa0s/ForeverDBLoad.lua, LibKa0s/Recipes.lua, LibKa0s/Stepper.lua
       (4 files, +639 -13)

The tag is local only (`v1.140.0`, commit `2aebed8f`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.1's (Stepper 1). Line and bytes agreed.

## 3c. Per-file minor delta (files in the tag's LibKa0s.xml)

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 1` | `MINOR = 2` |

`ForeverDBLoad.lua` (LOAD_MINOR 2 -> 3), `ForeverDBCreatures.lua` (CREATURES_MINOR 3 -> 4) and
`Recipes.lua` (Recipes 3 -> 4) also moved; Drop Watcher declares `LibKa0s forever: no.`, so the prune keeps
none of them, before or after. No cross-major skew.

## 3d. Diffs

Before the copy: content clean against v1.139.1 apart from pruned extract-side files. After the copy (below,
05_SUMMARY.md) content clean against v1.140.0 before the prune.

## 3e. Consumption

`LibKa0s-Stepper-1.0` is looked up in `modules/FeedRestore.lua` (the "DropWatcher feed restore" stepper,
/reload only), `modules/FeedRejudge.lua` (the gear re-judge), `modules/WindowInsights.lua` and
`modules/WindowHistory.lua` (window warms). ForeverDB and Recipes: not consumed.

## 3f. Kit revision

81 at both tags (`grep -n Kit.VERSION`); the payloads move together.

## 3g. Contract delta

`docs/api/Stepper/version-1-docs.md` -> `version-2-docs.md`: every change is additive (`Announce`,
`ANNOUNCE_LINGER`, `ANNOUNCE_JOBS`, `ANNOUNCE_STRINGS`, the descriptor's optional `announce`/`host`,
`Stats().paused`). The one new raise, `New` on an `announce` or `host` that is not a non-empty string,
reaches only a descriptor that passes those fields; none of the addon's four steppers does before the
adoption. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (32 names) and `LibKa0s forever: no.` kept unchanged. The icon-reading suites
(`tests/test_mine_cells.lua`, `tests/test_tip_marks.lua`) open declared names only. No suite outside
`tests/_kit` pins Stepper's minor or MODULES, and `tests/test_surface_parity.lua` checks no Stepper stub
(`grep -rnE 'Stepper' tests --exclude-dir=_kit` finds no pin), so nothing needs re-pinning.
