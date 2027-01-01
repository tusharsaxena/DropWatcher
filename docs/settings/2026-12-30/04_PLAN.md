Status: closed
Lenses: coverage, layout, words

# 04 Plan: Ka0s Drop Watcher settings (2026-12-30)

## Rulings

| Decision | Question id | Ruling | Date |
|---|---|---|---|
| D-1 | `SETTINGS:move:general/Chat` | do it, as recommended | 2026-12-31 |
| D-2 | `SETTINGS:gap:modules/Toast.lua:opacity` | build, as recommended | 2026-12-31 |
| D-3 | `SETTINGS:gap:modules/Toast.lua:sound` | build, as recommended | 2026-12-31 |
| D-4 | `SETTINGS:gap:settings/Pages.lua:comparison-defaults` | build, as recommended | 2026-12-31 |
| D-5 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed (the table as drafted), as recommended | 2026-12-31 |
| D-6 | `SETTINGS:words:all/defaults` | fix, as recommended | 2026-12-31 |
| D-7 | `SETTINGS:words:general/Master controls` | fix, as recommended | 2026-12-31 |
| D-8 | `SETTINGS:words:feed/Rolls` | fix, as recommended | 2026-12-31 |
| D-9 | `SETTINGS:words:window/Columns` | fix, as recommended | 2026-12-31 |
| D-10 | `SETTINGS:words:messages/Auto-ask` | fix, as recommended | 2026-12-31 |
| D-11 | `SETTINGS:words:alerts/Toast` | fix, as recommended | 2026-12-31 |
| D-12 | `SETTINGS:words:alerts/Upgrade glow` | fix, as recommended | 2026-12-31 |
| D-13 | `SETTINGS:words:all/page-defaults` | fix, as recommended | 2026-12-31 |

The owner answered every question "yes, as recommended" on 2026-12-31 (`docs/pre-release-checklist/attempt.json`).

## Final layout

Every decision was taken as recommended, so the target panel of `03_PROPOSAL.md` stands. The tabs that change:

| Page | Tab | Rows, in order | Rows per section |
|---|---|---|---|
| General | Master controls | the canonical nine, then Announce load-time indexing in chat, then the two reset buttons | 10 |
| General | the strip | Master controls, Simulator, Window, Skin, Keybindings (no Chat) | |
| Alerts | Toast | Show a toast; Gain threshold, Toast duration; Show in combat, Play a sound; Toast sound, Sound channel; Maximum toasts, Growth direction; Toast scale, Toast opacity | 11 |

No other tab gains, loses or moves a row. Every section stays at 12 rows or fewer and every tab at 6 sections or fewer.

## Claude's calls

Settled here because each follows a written rule and no player would choose differently:

- The channel entries read Master, Sound effects and Dialog, the words the library uses for them; the stored values are Master, SFX and Dialog.
- A picked sound that no addon registers any more plays Epic loot.
- The new cases are in a suite of their own, `tests/test_settings_review.lua`, because the two settings suites are over 1000 lines.
- The default sentence is stamped with `defaultAfter`, so the library works it out and it follows a changed default.
- The roll popup card gets no scale setting; it goes on the fixed list, because it has to match the game's popup.
- The card layout editor of issue #24 is not part of this review.
- *Simulator* keeps its one-row tab, as ruled in the earlier rework.

## Ledger

Items are cut when the rulings are in. The items went in as two commits, D-1 to D-5 and D-6 to D-13, and the whole gate was green on each. The two glow swatches' sentence (*the skin's color*, D-6) followed in the commit that closes this bundle. Reviewed again in `docs/settings/2026-12-31/`.

| Item | From | What | State |
|---|---|---|---|
| SET-01 | D-1 | The Chat tab folded into Master controls (PANEL-15) | done, `a95aba9` |
| SET-02 | D-2 | Toast opacity (PANEL-16) | done, `a95aba9` |
| SET-03 | D-3 | Toast sound and channel (PANEL-17) | done, `a95aba9` |
| SET-04 | D-4 | A question before Comparison Defaults (PANEL-18) | done, `a95aba9` |
| SET-05 | D-5 | Fixed by design table | done, `a95aba9` |
| SET-06 | D-6 | Default sentences (PANEL-19) | done, `03cfb27` |
| SET-07 | D-7 | Reset question (PANEL-20) | done, `03cfb27` |
| SET-08 | D-8 | Labels on Drops (PANEL-20) | done, `03cfb27` |
| SET-09 | D-9 | Label and tooltip on Columns (PANEL-20) | done, `03cfb27` |
| SET-10 | D-10 | Labels on Messages (PANEL-20) | done, `03cfb27` |
| SET-11 | D-11 | Labels on Toast (PANEL-20) | done, `03cfb27` |
| SET-12 | D-12 | Words and one step on Upgrade glow (PANEL-20) | done, `03cfb27` |
| SET-13 | D-13 | Page Defaults tooltips and pointers (PANEL-20) | done, `03cfb27` |
