Status: awaiting rulings
Lenses: coverage, layout, words

# 04 Plan: Ka0s Drop Watcher settings (2026-12-30)

## Rulings

| Decision | Question id | Ruling | Date |
|---|---|---|---|
| D-1 | `SETTINGS:move:general/Chat` | pending | |
| D-2 | `SETTINGS:gap:modules/Toast.lua:opacity` | pending | |
| D-3 | `SETTINGS:gap:modules/Toast.lua:sound` | pending | |
| D-4 | `SETTINGS:gap:settings/Pages.lua:comparison-defaults` | pending | |
| D-5 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | pending | |
| D-6 | `SETTINGS:words:all/defaults` | pending | |
| D-7 | `SETTINGS:words:general/Master controls` | pending | |
| D-8 | `SETTINGS:words:feed/Rolls` | pending | |
| D-9 | `SETTINGS:words:window/Columns` | pending | |
| D-10 | `SETTINGS:words:messages/Auto-ask` | pending | |
| D-11 | `SETTINGS:words:alerts/Toast` | pending | |
| D-12 | `SETTINGS:words:alerts/Upgrade glow` | pending | |
| D-13 | `SETTINGS:words:all/page-defaults` | pending | |

## Final layout

Written from the rulings, starting from the target panel in `03_PROPOSAL.md`.

## Claude's calls

Settled here because each follows a written rule and no player would choose differently:

- The default sentence is stamped with `defaultAfter`, so the library works it out and it follows a changed default.
- The roll popup card gets no scale setting; it goes on the fixed list, because it has to match the game's popup.
- The card layout editor of issue #24 is not part of this review.
- *Simulator* keeps its one-row tab, as ruled in the earlier rework.

## Ledger

Items are cut when the rulings are in. One item is one commit, and each commit keeps the gate green.

| Item | From | What | State |
|---|---|---|---|
| SET-01 | D-1 | The Chat tab folded into Master controls | waiting |
| SET-02 | D-2 | Toast opacity | waiting |
| SET-03 | D-3 | Toast sound and channel | waiting |
| SET-04 | D-4 | A question before Comparison Defaults | waiting |
| SET-05 | D-5 | Fixed by design table | waiting |
| SET-06 | D-6 | Default sentences | waiting |
| SET-07 | D-7 | Reset question | waiting |
| SET-08 | D-8 | Labels on Drops | waiting |
| SET-09 | D-9 | Label and tooltip on Columns | waiting |
| SET-10 | D-10 | Labels on Messages | waiting |
| SET-11 | D-11 | Labels on Toast | waiting |
| SET-12 | D-12 | Words and one step on Upgrade glow | waiting |
| SET-13 | D-13 | Page Defaults tooltips and pointers | waiting |
