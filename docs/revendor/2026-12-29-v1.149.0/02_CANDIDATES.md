# Candidates: LibKa0s v1.148.0 -> v1.149.0

Read from the library's `CHANGELOG.md` block v1.149.0.

## Delivered by the copy alone

- A tradeable quest item locked to classes is no tier token (DropWatcher#27).

## Candidates

| Surface | What it is | Files here | Kind |
|---|---|---|---|
| `FadeRows{ toolScale = { windows, masterScale } }` (LibKa0s#179) | The scale tooltip names this addon's own windows | `settings/Panel.lua` | Additive |
| Verdict host `debugEnabled` (LibKa0s#175) | No debug line is built while logging is off | `core/VerdictSetup.lua` | Additive |
| Charts `opts.valueW` (LibKa0s#178) | A wider value column on a bar section | none | Additive |
| `GatherNode(name, id)`, pooled `MergeNamedObjects` (LibKa0s#176, #177) | ForeverDB reads | none | No ForeverDB here |
