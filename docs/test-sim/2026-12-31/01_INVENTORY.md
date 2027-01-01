# Test and sim mode re-look 2026-12-31: 01 Inventory (Ka0s Drop Watcher)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), run by the pre-release chain on
`feat/2026-12-30-pre-release` at `7ce3897`. It covers what changed in `core/ modules/ settings/ defaults/ locales/`
and the TOC since the last re-look (`docs/test-sim/2026-12-30/`, `6e097df`), and re-checks what that bundle left
open. `docs/test-sim/2026-12-09/` remains the last whole-addon inventory.

| Commit | What the player meets | Reaches test or sim data? |
|---|---|---|
| `b2aeb6d`, `cf8dd61` (LibKa0s v1.151.0) | The save box on the Messages page | No: a settings control. The template preview reads the samples as before |
| `ece5749`, `305a314` | Nothing: unused readers removed, `Compat.LootHistoryEncounter` and its simulator twin among them | No reader is left in either |
| `c420990`, `2de36c6`, `23b6add` | Nothing: the sample History builder split, WoW Forever's sample lists moved to `modules/TestDataForever.lua`, the row actions to `modules/WindowActions.lua` | The data are the same (the fixes step compared the drops and History before and after, on both clients) |
| `a95aba9` | **Toast opacity**, Toast sound and Sound channel; Comparison's Defaults asks first; the Chat tab folded into Master controls | **Yes**: the toasts both modes bring up |
| `03cfb27`, `e1e5d40` | Reworded labels and tooltips | No: no sample, step or verb text names a renamed row |
| `18ecf7d` (DC-1 to DC-16) | Debug lines, a pending section in the diagnostics report | No: nothing drawn changes. The simulator's own lines lost only their `tostring` calls |

## Sources

- **Standard:** v2.153.1 (2026-12-30), from the sibling checkout (clean, HEAD `2a41941` equal to
  `git ls-remote origin master`). `preview-mode` is the text the 2026-12-30 bundle graded. `frame-layering` was
  searched for its opacity rules. The other neighbors were not read again; no finding below rests on one.
- **Library:** LibKa0s v1.151.0. No Sim, Toast or strip file changed since v1.150.0, so the host contract read for
  2026-12-30 (`docs/api/Sim/version-9.3.14.9-docs.md`) stands. Toast is at minor 6, whose `alpha` the addon now uses.
- **Clients:** `retail+forever`. TOC 120107 and 16001.
- **Earlier answers:** C-1 is answered `leave` in the attempt file.

## 1.1 What the changes draw

- **A toast at 10% to 100% opacity**, live on the ones on screen, the close mark always solid.
- **A toast with a picked sound**, or the epic loot sound, on one of three channels.
- **Event-driven features:** none new. The toast's trigger did not change.

## 1.2 The inventory

- **A. Test mode.** Switch, handler, endings and data sets unchanged: 40 session drops, one pending roll, 30 History
  groups. Its qualifying samples toast through the live path (`modules/Toast.lua`), sticky, with the amber strip.
- **B. Unlock preview.** None.
- **C. The simulator.** Scenarios, steps, refusals and host verbs unchanged. Its drops toast with the cyan strip.
- **D. One-shot previews.** Unchanged. The Toast sound list plays each sound from its own button.
- **E. Sample people.** Unchanged, all the library's.
- **F. Suites.** `test_settings_review` pins the opacity, sound and channel over invented drops. `test_toast` pins both
  strips, at full opacity only.
- **G. Smoke rows.** PANEL-16 and PANEL-17 use `/dw test`; both have a blank Result. Neither looks at the strip.
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, `docs/testing.md`.

## 1.4 The client split and currency

The three settings and the strips are the same on both clients. No id was added or changed.

## 1.5 Secret values and combat

No new path takes a secret value or runs in combat. Unchanged from 2026-12-16.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 287 files |
| `lua tests/run.lua --jobs 4` (Retail) | 2867 passed, 0 failed, 6 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2754 passed, 0 failed, 114 skipped |
| `python3 -m pytest -q tools/seeds` | 14 passed |
