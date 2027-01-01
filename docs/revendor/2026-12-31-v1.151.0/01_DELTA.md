Delta: LibKa0s v1.150.0 -> v1.151.0

Run by `/dev-copilot:wow-pre-release` (step `libka0s`), on `feat/2026-12-30-pre-release`. The tag is local in
`../LibKa0s` (commit `ac03634a`) and was not pushed on the day of this run.

## Base

- `grep -n '[Bb]undles' CLAUDE.md`: the provenance line named v1.150.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit`: `9419f98`, whose own `CLAUDE.md` names v1.150.0. The two agree.
- The newest earlier bundle (`2026-12-30-v1.150.0`) states base v1.149.0, and `9419f98^` named v1.149.0. No correction is
  owed.
- Vendored tags compared with recorded tags, from the first bundle (2026-10-14) on: none unrecorded, so no span bundle.

## Payload before the copy

`diff -rq` of the v1.150.0 tag (`git archive`) against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the
callout sounds and the ten Forever files are missing here. Nothing had forked.

## Per-file minors

Read from every file that the tag's `LibKa0s.xml` and `LibKa0sForever.xml` load.

| File | v1.150.0 | v1.151.0 |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | new | 1 |
| `WidgetsSaveBox.lua` | new | 1 |

`diff -rq` of the two tags' `LibKa0s/` folders names these four and `LibKa0s.xml`, and no other.

## Test kit

`Kit.VERSION` 84 on both sides, and the two `testkit/` folders are the same. No suite here pins `Options` or
`OptionsWidgets` by minor.

## Contract changes under the majors this addon looks up

Read from the two Options documents, `version-43.5.49…3.1.2-docs.md` and `version-44.5.50…3.1.2.1-docs.md`, section *What
changed at this version: a text row is a save box*.

- Every `dialogControl = "EditBox"` row is a save box. Here that is the rows of Messages › Templates
  (`settings/SchemaRows.lua:236`, `:478`-`:492`), and no other.
- A refresh keeps unsaved text, and so does the page being drawn again. It used to put the stored text back.
- Enter on unchanged text writes nothing, and a refused text stays in the box, unsaved.
- `O.RestoreDefaults` and `O.RestoreAllDefaults` forget the unsaved text of the rows they reset.

## Blockers

Both had one right fix, and both went in with the payload.

1. **The profile handler.** Unsaved text now outlives a refresh, so text typed under one profile could be saved into
   another. The library asks the host for `O.DropSaveDrafts()` where its profile is changed, copied or reset.
   `reloadProfile` (`core/DropWatcher.lua`), which all three events share, calls it before the refresh.
2. **The library-absent stub.** `tests/test_surface_parity.lua` went red on three missing members: `SaveBox`,
   `SaveBoxState` and `DropSaveDrafts`. `settings/OptionsSetup.lua` has them.

The suites that open a file under `media/icons` (`tests/test_mine_cells.lua:153`, `tests/test_tip_marks.lua:42` and
`:547`) open declared names only.

## Declarations

- **Icons:** the line is kept, 32 names. The save box draws `confirm`, which the line already has.
- **Sounds:** no line, so none ship.
- **Forever:** `no.` kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` finds comments and the "Recipes and patterns"
  label, no call. `DropWatcher.toc:36` loads `LibKa0s.xml`, and no TOC line names `LibKa0sForever.xml`.

## After the copy

Before the prune, both payloads matched the tag, in content and in bytes. `tools/prune-icons.lua` then removed what the
declarations leave out: the undeclared icons, the 362 callout sound files and the ten Forever files (`ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`,
`GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua` and `RecipesForever.lua`). All of them came in with this copy; no
file the addon already shipped was removed.
