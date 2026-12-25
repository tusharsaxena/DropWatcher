Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of Ka0sAddonsCommonTasks' pre-release remediation round 2
(`feat/2026-12-25-pre-release-remediation-2`). A non-interactive run: the owner pre-approved taking the
pre-release check's remediations; no interview, no adoption, no GitHub issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`; the provenance line
before the v1.141.0 roll (`git show c1c04ba^:CLAUDE.md`) named v1.140.1. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`) is `94fd30d`, whose line names v1.140.1:
v1.141.0 reached Drop Watcher as a provenance-only roll (`c1c04ba` PRR-LK), because every file it moved is
Forever-only and pruned here. `diff -rq --strip-trailing-cr` of both payloads against
`git archive v1.141.0 LibKa0s testkit` shows only the extract-side files the declarations prune
(undeclared icons, `media/sounds/callout`, the 8 Forever-list files); the kit matched exactly
(`payload-matches`). Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, 6713e5fb (the v1.141.0 merge) .. 5c3c73b7 PIL-BLD-LK: v1.142.0 release gate line
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit tools
    -> Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17
       (8 files changed, 177 insertions(+), 26 deletions(-)); testkit and tools unchanged

## 3b. Actual version

Line and bytes agreed before the copy: every file in v1.141.0's `LibKa0s.xml` at its v1.141.0 minor.

## 3c. Per-file minor delta (files in the tag's LibKa0s.xml; unchanged rows omitted)

| File | Old | New |
|---|---|---|
| Toast.lua | `LibKa0s-Toast-1.0` 5 | 6 |
| Feed.lua | `LibKa0s-Feed-1.0` 5 | 6 |
| FeedModel.lua | `MODEL_MINOR` 9 | 10 |
| FeedInput.lua | `INPUT_MINOR` 3 | 4 |
| Callout.lua | `LibKa0s-Callout-1.0` 8 | 9 |
| CalloutSettings.lua | `SETTINGS_MINOR` 7 | 8 |
| WaypointArrow.lua | `LibKa0s-WaypointArrow-1.0` 5 | 6 |
| WaypointArrowSettings.lua | `SETTINGS_MINOR` 3 | 4 |

No new file and no new major. No cross-major skew after the copy.

## 3d. Diffs

After the copy, before the prune: `diff -r --strip-trailing-cr` empty for both payloads. After the prune:
only `Only in <extract>` lines for the undeclared icons, the undeclared `media/sounds/callout` pack and the
8 Forever-list files. `git status` after the prune: the 8 moved files above, nothing else under `libs/` or
`tests/_kit/`.

## 3e. Consumption

Of the majors that moved, Drop Watcher looks up only `LibKa0s-Toast-1.0` (`core/ToastSetup.lua:15`).
Callout, WaypointArrow and Feed have no lookup outside `libs/` (`grep -rnE 'Callout|WaypointArrow|LibKa0s-Feed'
--include='*.lua' . | grep -v libs/ | grep -v _kit/` finds none); they ship whole and stay unadopted, as
before.

## 3f. Kit revision

81 at both tags (`grep -n Kit.VERSION tests/_kit/framework.lua`); the payloads move together.

## 3g. Contract delta

Toast 5 -> 6 (`docs/api/Toast/version-6-docs.md`, lines 32-35 and 49-54) adds the instance member
`SetAlpha(a)` and the descriptor fields `alpha` and `channel`; without either field a toast draws and
sounds as at minor 5. Its *What a consumer owes* (line 52): "A degradation stub gains `SetAlpha`
(answering `1`)."

**Blockers: one.** Drop Watcher's `NS.ToastStub` (`core/ToastSetup.lua`) is held to the live instance by
`tests/test_surface_parity.lua`, which went red after the copy:

    parity: the Toast stub carries the whole LibKa0s-Toast-1.0 instance surface
    Toast instance vs stub: the degraded stub diverges from the live surface in 1 place(s) - SetAlpha is
    missing (live: function)

Fixed in the re-vendor commit: the stub gains `SetAlpha = function() return 1 end` and its comment names
version-6-docs.md. This is the stub mirroring the surface, not an adoption: no descriptor passes `alpha`
or `channel`, so every toast draws and sounds as before.

Callout 9, WaypointArrow 6 and Feed 6 add settings defaulting to today's draw; Drop Watcher consumes none
of them, so nothing it owes.

## 3h. Unrecorded tags

None: the store's tags (v1.140.1, v1.141.0) each have a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (32 names) kept unchanged; the tag adds no icon and nothing new draws one. The prune kept
the 32 declared icons and removed the 362 undeclared files (icons and the callout sound pack); no change
under `media/icons/` in `git status`. No suite outside `tests/_kit` assumes the whole icon folder beyond
what earlier bundles recorded.

## 3k. Forever declaration

`forever: no` (one line, `CLAUDE.md:51`). No Forever-only member is read by addon code, so `no` stays
right. The tag's `tools/prune-icons.lua` read the line and removed the 8 listed files (`ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`,
`LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). `DropWatcher.toc` names only
`libs\LibKa0s\LibKa0s.xml`; no TOC change.
