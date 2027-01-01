# Technical design: Ka0s Drop Watcher (standards audit, 2026-12-30)

Three of the four fixes are wording. Only DRW-30 touches code, and it moves code without changing it.

## DRW-27: name the store

`docs/ARCHITECTURE.md`, the paragraph under `## Documentation map`.

- Before: ten stores, without the pre-release records; the settings store is described by the command
  that used to write it.
- After: `docs/pre-release-checklist/` is named once as a directory (the release records, and the living
  `attempt.json` beside them). `docs/settings-rework/<date>/` reads "older settings re-looks, kept as
  history".

## DRW-28: correct the five lines

| Line | Before | After |
|---|---|---|
| `docs/ARCHITECTURE.md:14` | "LibKa0s v1.145.0 payload (thirty majors; ..." | "LibKa0s payload (its tag is in `CLAUDE.md`; thirty majors; ..." |
| `docs/module-map.md:5` | "LibKa0s v1.145.0 (its ..." | "LibKa0s (its tag is in `CLAUDE.md`; its ..." |
| `DEPENDENCIES.md:41` | "`LibKa0s forever: no.`, LibKa0s v1.145.0" | "`LibKa0s forever: no.` in `CLAUDE.md`" |
| `docs/testing.md:39` | "revision 82" | "revision 84" |
| `docs/performance.md:144` | "61 checks" | "62 checks" |

`CLAUDE.md:49` stays the one place the tag is written, because the vendoring gate reads it there.

## DRW-29: the README sentence

`README.md:15`.

- Before: "Sounds are opt-in, and nobody gets a whisper unless you click Ask or turn on auto-ask."
- After: "Sounds are opt-in, and nobody gets a whisper unless you click Ask."

Auto-ask keeps its explanation at `README.md:89` and `:119`. The CurseForge description is built from
the README, so it needs its usual sync at the next release.

## DRW-30: split two files, track ten

- **Split `modules/WindowGroup.lua` (1252).** Move the action buttons' tones and painting, the seam its
  own row names, into a sibling file loaded straight after it.
- **Split `modules/TestData.lua` (1251).** Move the Forever sample tables into their own data file, the
  seam its row names.
- Both are moves. Function bodies and `NS` names stay as they are, the existing suites pin the
  behavior, and each new file gets its TOC line and its row in `docs/module-map.md`.
- **Track the other ten.** One row in `## Documented deviations` for DRW-30: the ten files, the owner,
  the reason (flat tables, suites that grow with their cases, no function over CCN 15) and the trigger:
  any of them passing 1400 lines, or gaining a function over CCN 15. `tests/test_feed.lua` is the nearest
  at 1385. Each file's disposition in `RESULTS.md` then reads "tracked as DRW-30". That column is the
  authored one, and the runner carries it forward.
- **Cheaper alternative:** split nothing and track all twelve. It meets the rule too, but it leaves
  `WindowGroup.lua` and `TestData.lua` past the line their own dispositions set.
