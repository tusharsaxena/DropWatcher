# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Adopted now |
| Charts `valueW` | Not used here: no bar shows a long sum of gold |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:126` builds it, `settings/Slash.lua:254` toggles it (`/dw debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `simulator` | yes | `modules/Sim.lua:307` hands the step panel's fields to `LibKa0s-Sim-1.0`; `/dw sim` shows it |
| `performance` | yes | `core/PerfSetup.lua:50` builds it, `settings/Slash.lua:259` opens it (`/dw perf`) |
| `skinPicker` | yes | `core/SkinSetup.lua:657` (`/dw skin`), and the first run |
| `export` | no | No `LibKa0s-Export-1.0` in `core`, `modules` or `settings` |
| `icon` | no | No `LibKa0s-IconBrowser-1.0` in `core`, `modules` or `settings` |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `scale`), read from the running schema.
