# Test and sim mode re-look 2026-12-31, second run: 01 Inventory (Ka0s Drop Watcher)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run by the pre-release chain on
`feat/2026-12-30-pre-release` at `628be06`. It covers what changed in `core/ modules/ settings/ defaults/ locales/`
and the TOC since the first run of the day (`docs/test-sim/2026-12-31/`, `91e7a19`), and re-checks what that bundle
left open. `docs/test-sim/2026-12-09/` remains the last whole-addon inventory.

| Commit | What the player meets | Reaches test or sim data? |
|---|---|---|
| `af9ebbf` | Nothing: comments moved in `modules/InsightsStats.lua` and `modules/WindowInsights.lua` | No |
| `6f70954` (LibKa0s v1.152.0) | The message boxes of Messages > Templates are plain again; a token chip stores at once | No: a settings page. Its preview still reads a real drop or the placeholder one |
| `4ac0e21` | Tooltips that say what a grayed box needs | No: no sample, step or verb text names one |
| `dfb66e2` (DC-17) | A debug line when the trade estimate raises | **Checked**: every sample drop is judged through that estimate |

`defaults/` and the TOC did not change.

## Sources

- **Standard:** v2.154.0 (2026-12-31), from the sibling checkout (clean, HEAD `e0d5927` equal to
  `git ls-remote origin master`). `preview-mode` has the same text as in v2.153.1, which the first run graded. What
  v2.154.0 adds is the save box (standalone-windows, options-ui-§36, anti-pattern #151), which touches neither mode.
  The other neighbors were not read again; no finding below rests on one.
- **Library:** LibKa0s v1.152.0. Between v1.151.0 and v1.152.0 only the save box, `Options.lua`,
  `OptionsWidgets.lua` and the load list changed, so the Sim host contract read earlier
  (`docs/api/Sim/version-9.3.14.9-docs.md`) stands.
- **Clients:** `retail+forever`. TOC 120107 and 16001.
- **Earlier answers:** C-1 is answered `leave` in the attempt file.

## 1.1 What the changes draw

Nothing new in a window, the toast, chat or a tooltip of the feed. No option, state or event-driven feature was added.

## 1.2 The inventory

Groups A to H are as the first run lists them. TOAST-11, the smoke row that run added, still has a blank Result.

## 1.4 The client split and currency

No id was added or changed on either client.

## 1.5 Secret values and combat

No new path takes a secret value or runs in combat. The new debug line passes its message through `NS.SafeToString`.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 286 files |
| `lua tests/run.lua --jobs 4` (Retail) | 2864 passed, 0 failed, 6 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2751 passed, 0 failed, 114 skipped |
| `python3 -m pytest -q tools/seeds` | 14 passed |
