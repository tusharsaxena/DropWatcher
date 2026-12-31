# Current state: Ka0s Drop Watcher (standards audit, 2026-12-31)

**Standard:** v2.153.1 (2026-12-30). **Source:** the sibling checkout `../WowAddonStandards` at
`2a41941c8c3a2b9353ee26bb52b428234448a5c8`. Its working tree was clean and its HEAD equalled the
`origin` master head that `git ls-remote` reported, so no network copy was fetched. The previous audit,
`docs/audits/2026-12-30/`, used the same version and commit.

**Addon:** HEAD `274316c` on `feat/2026-12-30-pre-release`, clean tree, version 2.2.0. Kind: addon.
Roster row: `Retail · Forever`; launcher entries Enabled, Locked, Test mode, Sim mode and Show window.

The code changed after the last audit, so the audit was due: 60 files in `core/`, `defaults/`,
`locales/`, `modules/` and `settings/`. The changes are the settings review, the debug-log lines, the
peels that closed DRW-30, and LibKa0s v1.151.0 then v1.152.0. Every measurement below was run for this
audit. Commands, output and scope are in `03_EVIDENCE.md`.

## Shape and TOC (layout, toc-file)

- One unsuffixed `DropWatcher.toc`, `## Interface: 120107, 16001`, `## Version: 2.2.0`, loading 137
  authored Lua files.
- 286 authored tracked Lua files (`libs/` and `tests/_kit/` out). None is over the 1500-line cap. The
  largest is `tests/test_feed.lua` at 1385. Seventeen sit in the 1000-1500 band.
- Packaging: every shipped top-level path is accounted for in `.pkgmeta`.
- Line endings: the canonical `* text=auto eol=crlf` body with both shebang carve-outs. 0 tracked files
  disagree with the pin.

## Libraries (library-stack)

- `CLAUDE.md` names LibKa0s v1.152.0. The ship folder and `tests/_kit/` match that tag, apart from what
  the declarations prune: undeclared icons, the voice packs and the WoW Forever data files.
- The icon declaration covers `close`, `copy`, `clear` and `info`.
- Debug console, options toolkit, slash dispatcher, launcher, lifecycle, perf harness, simulator and
  test framework are all library modules, each wired by one setup file with a library-absent branch.
  None is missing and none is hand-written here.
- No private copy of library art: `media/` holds only the logos and the screenshots. No control in the
  addon's windows draws a letter or a game atlas where the library has a mark.
- No re-vendor tag is unrecorded under `docs/revendor/`.

## Settings, slash and launcher (options-ui, slash-commands, launcher)

- Settings added since the last audit: Toast opacity, Toast sound and Sound channel
  (`settings/SchemaRows.lua:610-629`). Each has a default, a tooltip, a `docs/schema.md` record, a test
  and a smoke row, and each starts on what a toast did before.
- The sound picker is the library's (`Ka0sMedia_Sound`).
- Comparison's Defaults now asks first. It refuses in combat on the press and again on Yes.
- `docs/settings-panel.md` ends with *Fixed by design*: eighteen rows, no empty cell, and every *Where*
  line still points at the value it names.
- `docs/settings/2026-12-31/` and `docs/debug-coverage/2026-12-31/` wait for the owner's answers. Those
  questions belong to those steps, so this audit files nothing about them.

## Disabled state (slash-commands-§7)

Compliant, measured again rather than carried over. One latch (`core/LifecycleSetup.lua:70`) has two
holds, `disabled` and `perf`. `NS.StandDown` (`core/DropWatcher.lua:145`) unregisters every feature
event, stands the message bus down, runs each module's own step (which cancels its timers and hides its
frames) and ends test mode. The code added since the last audit registers no new event, message or
timer. `tests/test_disabled.lua` covers all ten steps; the line for each is in `03_EVIDENCE.md` §D.

## Tests, lint, complexity, performance

- `lua tests/run.lua`: 2862 passed, 0 failed, 6 skipped. Forever profile: 2749 passed, 0 failed, 114
  skipped. `luacheck .`: 0 / 0 in 286 files. Seed tools: 14 passed.
- Complexity: pass, 0 functions over CCN 15, maximum 15.
- `tests/perf.lua`: **exit 1, and this time not only on time.** Five settings and report checks are over
  their byte, widget, call or line ceilings in every run (DRW-31). The wall-clock misses are the ones the
  last audit saw, on a machine that was again loaded (`03_EVIDENCE.md` §P).

## Documentation

- `docs/ARCHITECTURE.md` is 396 lines with every required section, four short of the length where it has
  to spill. Every Tier 1 file is present and every Tier 2 trigger is answered. The documentation map
  matches the files.
- Both quirks files carry their own client's vendored block at v2.153.1, identical to the standard's.
- README: the H1, badges, links, Credits and *Reporting a bug* are in order. The Tests badge reads 2862,
  which matches the run.
- One count is stale: `docs/performance.md:144` (under DRW-31).

## Register and issues

- `## Documented deviations` has nine rows, one more than last time (DRW-30). No re-check trigger has
  fired (DRW-09).
- Open issues: #1 to #6, #15, #24 and #29. #8 is `will-not-do`: a declined feature, not a declined rule,
  so it owes no register row.
