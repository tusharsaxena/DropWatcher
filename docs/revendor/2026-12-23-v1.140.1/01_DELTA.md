Delta: LibKa0s v1.140.0 -> v1.140.1

Item LN-RV2-DropWatcher of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: the re-vendor that carries
LN-LK-02 (the load-time notice is the end line alone, Stepper 3) into Drop Watcher. The owner's request of
2026-12-23: "change the indexing message to just the done message to reduce clutter and spam". A
non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.0/01_DELTA.md` line 1 states `v1.139.1 -> v1.140.0`; the provenance line
before the v1.140.0 re-vendor (`092d357^`) named v1.139.1. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.0 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`) is `092d357` (LN-RV-DropWatcher), whose
line names v1.140.0. `diff -rq --strip-trailing-cr` of both payloads against `git archive v1.140.0 LibKa0s
testkit` showed only the extract-side files the addon's declarations prune. Base: **v1.140.0**.

    git -C ../LibKa0s log --oneline v1.140.0..v1.140.1
    -> 7f201247 LN-LK-REC2: v1.140.1's release record (...)
       b5490300 LN-LK-REL2: v1.140.1
       3283712e LN-LK-02: the load-time notice is the end line alone (Stepper 3)
    git -C ../LibKa0s diff --stat v1.140.0 v1.140.1 -- LibKa0s testkit
    -> LibKa0s/Stepper.lua | 69 +++++----------- (1 file, +21 -48)

The tag is local only (`git -C ../LibKa0s ls-remote --tags origin v1.140.1` prints nothing; commit
`7f201247`). It is a new tag, not a moved one, so this is a new re-vendor with its own bundle.

## 3b. Actual version

The vendored minors before the copy were v1.140.0's (`Stepper.lua`: `local MAJOR, MINOR =
"LibKa0s-Stepper-1.0", 2`). Line and bytes agreed.

## 3c. Per-file minor delta (files in the tag's LibKa0s.xml)

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 2` | `MINOR = 3` |

Every other file is byte-identical between the two tags. No cross-major skew.

## 3d. Diffs

Before the copy: content clean against v1.140.0 apart from pruned extract-side files. After the copy,
before the prune: `diff -rq --strip-trailing-cr` empty for both payloads. After the prune: only `Only in
<extract>` lines for undeclared icons and the Forever files (`LibKa0s forever: no.`).

## 3e. Consumption

`LibKa0s-Stepper-1.0` is looked up in `modules/FeedRestore.lua` (the feed restore stepper and the
announcer host, `FR.HostAnnounce`), `modules/FeedRejudge.lua`, `modules/WindowInsights.lua` and
`modules/WindowHistory.lua`. Only the feed restore carries `announce`/`host`.

## 3f. Kit revision

81 at both tags (`grep -n Kit.VERSION tests/_kit/framework.lua`); the payloads move together.

## 3g. Contract delta

`docs/api/Stepper/version-2-docs.md` (now Superseded, with a *Moving to version 3* section) ->
`version-3-docs.md`: `ANNOUNCE_STRINGS.ANNOUNCE_START` is gone, and the private `__announceFlush`,
`armFlush` and `startLine` with it; `members-3.json` lists the same members as `members-2.json`. The host
passes `L = NS.L` to `Announce:Host`, and no Drop Watcher locale defines `ANNOUNCE_START`
(`grep -n 'Indexing' locales/*.lua` finds nothing), so nothing the host supplies reads the removed string.
The host's `print`, `enabled`, `label` and `L` members keep their call sites and shapes. **Blockers: none.**

What changed on screen is the behavior the owner asked for: the reload's feed restore prints one
`Indexing done: drop feed 0.42 s (12 steps)` line and no `Indexing: drop feed...` line. The one suite
that pinned the start line, `tests/test_load_notices.lua` (the reload restore case), is re-pinned in this
commit: one line, `Indexing done: drop feed %d+%.%d%d s` under `NS.PREFIX`.

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (32 names) and `LibKa0s forever: no.` kept unchanged. No suite outside `tests/_kit` pins
Stepper's minor or MODULES set, and no running-majors header names Stepper
(`grep -rnE 'Stepper[ "=:,]*2|Stepper 2' tests --exclude-dir=_kit` finds nothing), so nothing else needs
re-pinning.
