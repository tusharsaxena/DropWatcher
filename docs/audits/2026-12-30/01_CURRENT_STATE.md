# Current state: Ka0s Drop Watcher (standards audit, 2026-12-30)

**Standard:** v2.153.1 (2026-12-30). **Source:** the sibling checkout `../WowAddonStandards` at
`2a41941c8c3a2b9353ee26bb52b428234448a5c8`. Its working tree was clean and its HEAD equalled the
`origin` master head that `git ls-remote` reported, so no network copy was fetched and no `diff -rq`
between copies applied. The previous audit, `docs/audits/2026-12-08/`, was measured against v2.127.0.

**Addon:** HEAD `9419f98` on `feat/2026-12-30-pre-release`, clean tree, version 2.2.0, 179 commits
after the previous audit's base `9925329`. Kind: addon. Roster row: `Retail · Forever`, prefix DW,
launcher entries Enabled, Locked, Test mode, Sim mode and Show window.

Every measurement below was run for this audit. Commands, output and scope are in `03_EVIDENCE.md`.

## Shape and TOC (layout, toc-file)

- One unsuffixed `DropWatcher.toc`, `## Interface: 120107, 16001`, `## Version: 2.2.0`. The TOC loads
  134 authored Lua files. The kit's `test_toc_paths` is declared and green.
- 281 authored tracked Lua files (`libs/` and `tests/_kit/` out). None is over the 1500-line cap. The
  largest is `tests/test_feed.lua` at 1385. Fifteen sit in the 1000-1500 band.
- Packaging: every shipped top-level path is accounted for in `.pkgmeta`.
- Line endings: the canonical `* text=auto eol=crlf` body with both shebang carve-outs. 0 tracked
  files disagree with the pin.

## Libraries (library-stack)

- `CLAUDE.md:49` names LibKa0s v1.150.0. The ship folder and `tests/_kit/` match that tag, apart from
  what the declarations prune: undeclared icons, the voice packs and the WoW Forever data files.
- The icon declaration (`CLAUDE.md:50`) covers `close`, `copy`, `clear` and `info`.
- Debug console, options toolkit, slash dispatcher, launcher, lifecycle, perf harness, simulator and
  test framework are all library modules, each wired by one setup file with a library-absent branch.
  None is missing and none is hand-written here.
- No private copy of library art: `media/` holds only the logos and the screenshots.
- No re-vendor tag is unrecorded under `docs/revendor/`.

## Settings, slash and launcher (options-ui, slash-commands, launcher)

- 35 commands in `settings/Slash.lua`. The live-verb list is the library's plus `profile`.
- The panel uses the library's landing page, Master controls, Window (fade and tool scale), Skin and
  Keybindings entries.
- Settings added since v2.138.0 (`feed` kind *Tradeable quest items*, *Tool window scale*, the
  90-day History default) each have a default, a tooltip, a `docs/schema.md` record, a test and a
  smoke row. The two that change behavior are owner rulings made as their own change
  (DropWatcher#26; the ruling of 2026-12-30), so options-ui-§26 is met.
- No setting is read on an `OnUpdate`: the addon's own code sets no `OnUpdate` script.
- There is no `docs/settings/` or `docs/debug-coverage/` bundle yet. The words, cost and coverage
  lenses of options-ui-§35 and debug-logging-§8 belong to those commands' own runs, so this audit
  files nothing about them.

## Disabled state (slash-commands-§7)

Compliant. One latch (`core/LifecycleSetup.lua:70`) with two holds, `disabled` and `perf`.
`NS.StandDown` (`core/DropWatcher.lua:145`) does the following:

- unregisters every feature event;
- stands the message bus down;
- runs each module's own stand-down step, which cancels its timers and hides its frames;
- takes the skin picker down.

The one-way hooks (`core/Compat.lua:414`, `core/CompatLoot.lua:343-344`) gate on the latch.
No SavedVariables write is reachable from a game event while stood down. `tests/test_disabled.lua`
covers all ten steps of the conformance test; the line for each is in `03_EVIDENCE.md` §D.

## Chat, taint, messages (events-frames-taint)

- One sender, `modules/Asks.lua`, through `Compat.ChatSender`. Every whisper follows a click:
  `AA.Fire` (`modules/AutoAsk.lua:226`) queues a prompt and sends nothing.
- A message built from a secret value is refused with a printed reason (`tests/test_asks.lua:198`).
- *Post my tradeables* sends one line now and paces the rest (`core/DropWatcher.lua:610-611`).

## Tests, lint, complexity, performance

- `lua tests/run.lua`: 2833 passed, 0 failed, 6 skipped. Forever profile: 2721 passed, 0 failed, 113
  skipped. `luacheck .`: 0 / 0 in 281 files. Seed tools: 14 passed.
- Complexity: pass, 0 functions over CCN 15, maximum 15. The newest bundle, `20261226-120846`, is 33
  commits behind HEAD; NLOC went 80415 to 80971 and functions 9844 to 9904.
- `tests/perf.lua`: **not conclusive on wall clock.** Exit 1 in every run, on millisecond budgets
  alone, with a load average of 13 to 27 from other work on the machine. The 2.2.0 commit fails the
  same way under the same load, so the red is mostly the machine. The Insights tab is the exception
  worth watching: its frames cost about 1.2 to 1.3 times what they did at 2.2.0, where the median
  budget moved 1.07. Every byte, call, frame and row ceiling passed. A quiet re-run is owed before a
  tag (`03_EVIDENCE.md` §P).
- The two `--jobs auto` suite runs were not made.

## Documentation

- `docs/ARCHITECTURE.md` is 389 lines with all ten sections; no section is over the spill line. Every
  Tier 1 file is present under its own name, and every Tier 2 trigger is answered.
- Both quirks files carry their own client's vendored block at v2.153.1, identical to the standard's.
- The documentation map matches the files, but its list of record stores leaves one out (DRW-27).
- README: the H1, badges, links, Credits, *Reporting a bug* and the skin command are in order. Usage
  is 1343 words. One sentence describes auto-ask as it was before 2026-12-08 (DRW-29).

## Register and issues

- `## Documented deviations` has eight rows. None of their re-check triggers has fired (DRW-09).
- Open issues: #1 to #6, #15 and #24. #8 is `will-not-do`: a declined feature, not a declined rule,
  so it owes no register row.
