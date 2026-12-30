Delta: LibKa0s v1.149.0 -> v1.150.0

Run by `/dev-copilot:wow-pre-release` (step `libka0s`), on `feat/2026-12-30-pre-release`.

## Base

- `grep -n '[Bb]undles' CLAUDE.md`: the provenance line named v1.149.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit`: `845ec3e`, whose own `CLAUDE.md` names v1.149.0. The two agree.
- The newest earlier bundle (`2026-12-29-v1.149.0`) states base v1.148.0, and `845ec3e^` named v1.148.0. No correction is
  owed.
- Vendored tags compared with recorded tags, from the first bundle (2026-10-14) on: none unrecorded, so no span bundle.

## Payload before the copy

`diff -rq` of the v1.149.0 tag (`git archive`) against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the
callout sounds and the ten Forever files are missing here. Nothing had forked.

## Per-file minors

Read from every file that the tag's `LibKa0s.xml` and `LibKa0sForever.xml` load. No file this addon ships moved.

| File | v1.149.0 | v1.150.0 | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |

`diff -rq` of the two tags' `LibKa0s/` folders names that one file and no other.

## Test kit

`Kit.VERSION` 83 -> 84 (`tests/_kit/framework.lua:20`). `degradation.lua:52` adds `RecipeTaught` to the ForeverDB members
whose stub answers nil. Both payloads moved in one commit, so the pairing rule holds. No suite here pins the kit revision
or keeps a ForeverDB stub.

## Contract changes under the majors this addon looks up

None. The one major that moved, ForeverDB, has no lookup in `core/`, `modules/` or `settings/`.

## Blockers

None. The suites that open a file under `media/icons` (`tests/test_mine_cells.lua:153`, `tests/test_tip_marks.lua:42`
and `:547`) open declared names only.

## Declarations

- **Icons:** the line is kept, 32 names. Each is drawn by the addon, or by a library window it opens (`eye` in
  `OptionsSkinPicker.lua`, `volume-high` in `OptionsMedia.lua`). No undeclared catalog name was found in `core/`,
  `modules/`, `settings/` or `defaults/`.
- **Sounds:** no line, so none ship.
- **Forever:** `no.` kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` finds comments and the "Recipes and patterns"
  label, no call. `DropWatcher.toc:36` loads `LibKa0s.xml`, and no TOC line names `LibKa0sForever.xml`.

## After the copy

Before the prune, both payloads matched the tag, in content and in bytes. `tools/prune-icons.lua` then kept 37 icon files
and removed 5805, removed the 362 callout sound files, and removed the ten Forever files: `ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`,
`GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua` and `RecipesForever.lua`. All of them came in with this copy; no
file the addon already shipped was removed. In git, `libs/LibKa0s/` is unchanged.
