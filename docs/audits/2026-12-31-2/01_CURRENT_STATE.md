# Current state: Ka0s Drop Watcher (standards audit, 2026-12-31, second run)

**Standard:** v2.154.0 (2026-12-31). **Source:** the sibling checkout `../WowAddonStandards` at
`e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`. Its working tree was clean and its HEAD equalled the `origin`
master head that `git ls-remote` reported, so no network copy was fetched.

**Addon:** HEAD `1f1f258` on `feat/2026-12-30-pre-release`, clean tree, version 2.2.0. Kind: addon (it has a
`.toc`), so every section applies. Roster row: `Retail · Forever`; launcher entries Enabled, Locked, Test
mode, Sim mode and Show window.

**Why a second run today.** `docs/audits/2026-12-31/` used v2.153.1. Version 2.154.0 adds one rule, the save
box. Since that audit's HEAD (`274316c`) eight files outside `docs/` changed: five in the shipped addon,
the README and two suites. The mechanical checks and the disabled state were measured again. Where a
section's own code and rule text have not changed since this morning, its result there stands, and this
file says so.

## The new rule: save boxes (standalone-windows, options-ui-§36, anti-pattern #151)

Nothing is owed. The addon has three kinds of text box, and none is a stored one-line box in a window:

| Box | Where | Why it is not a save box |
|---|---|---|
| Edit message | `modules/DetailCard.lua:744` | multi-line, and a dialog with its own Send button; the text is sent, not stored |
| The filter bar's search | `modules/WindowFilterBar.lua:734` | a search box; nothing is stored |
| Settings text rows, such as the message templates | `settings/SchemaRows.lua:256` | on settings pages, which keep the client's own box |

No code calls `SaveBox`, `O.SaveBox` or `O.DropSaveDrafts`.

## Shape, TOC and packaging (layout, toc-file, packaging, line-endings)

- One `DropWatcher.toc`, `## Interface: 120107, 16001`, loading 137 authored Lua files. All 137 are in
  `docs/module-map.md`.
- 286 authored tracked Lua files. None is over 1500 lines; the largest is `tests/test_feed.lua` at 1385.
  Seventeen are in the 1000-1500 band, the same seventeen as this morning.
- Logo: 128 by 128, uncompressed, 32-bit. Every root dot-entry is accounted for in `.pkgmeta`.
- The canonical line-ending pin with both shebang lines. 0 tracked files disagree with it.

## Libraries (library-stack)

- `CLAUDE.md` names LibKa0s v1.152.0, the newest published tag. The ship folder matches it apart from what
  the icon, sound and Forever declarations prune. `tests/_kit/` (revision 84) matches it exactly.
- The declaration covers `close`, `copy`, `clear` and `info`.
- The debug console, options toolkit, slash dispatcher, launcher, lifecycle latch, performance harness,
  simulator and test framework are library modules, each wired in one setup file with a library-absent
  branch. None is missing, and none is hand-written here.
- No private copy of library art: `media/` holds the logos and the screenshots only. The letters `+` and `-`
  on the minimize mark (`modules/WindowTitleBar.lua:456`, `:461`) are fallbacks for a missing library. The
  roll table's dice, coin and cross (`modules/RollCells.lua:67-70`) are the game's own roll art and mark a
  state, not a control.
- Every re-vendored tag has its record under `docs/revendor/`.

## Disabled state (slash-commands-§7)

Compliant. It was read and run again, not carried over. One latch (`core/LifecycleSetup.lua:70`) has the two
holds `disabled` and `perf`. `NS.StandDown` (`core/DropWatcher.lua:145`) unregisters every feature event,
stands the message bus down, runs each module's own teardown, and ends test mode. Every timer the addon
arms has a cancel on that path. The reserved verbs, `config`, the bare command and the schema commands go
on answering. `tests/test_disabled.lua` covers all ten steps (`03_EVIDENCE.md` §D).

## Settings, slash and launcher (options-ui, slash-commands, launcher)

- Since this morning, the grayed boxes of the Situations table and *Color by item quality* say what they
  need, in options-ui-§21's words, after the default (`settings/SchemaRows.lua`, `settings/ComposedRows.lua`).
- The newest settings review (`docs/settings/2026-12-31-2/`) and debug-log check
  (`docs/debug-coverage/2026-12-31-2/`) are closed. `docs/debug.md` now has *Not traced on purpose*.
- *Fixed by design* has eighteen rows, and each *Where* line still points at the value it names.
- The launcher, the key binding, the Window tab and the title texts have not changed since this morning.

## Tests, lint, complexity, performance

- Retail 2864 passed, WoW Forever 2751 passed, 0 failed on both. `luacheck .`: 0 / 0 in 286 files. Seed tools: 14 passed.
- Complexity: pass, 0 functions over CCN 15, maximum 15.
- `tests/perf.lua`: exit 1 in all three runs. The five size ceilings of DRW-31 are still over. The owner ruled on them
  today, and the fixes step has not run yet. The time misses are reported in `03_EVIDENCE.md` §P.

## Documentation

- `docs/ARCHITECTURE.md` is 396 lines with every required section. Every Tier 1 file is present, every Tier 2 trigger is
  answered, and the documentation map matches the files.
- Both quirks files carry their own client's block, stamped v2.154.0 and identical to the standard's.
- README: the title, badges, links, Usage budget (1431 words, no sub-section over 248), Credits and *Reporting a
  bug* are in order. The Tests badge reads 2864, which matches the run.

## Register and issues

- `## Documented deviations` has nine rows. No re-check trigger has fired (DRW-09).
- Open issues: #1 to #6, #15, #24 and #29. #8 is `will-not-do`: a declined feature, not a declined rule.
