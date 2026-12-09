# Settings rework 2026-12-09: Phase 2b plan

Phase 2b of `/dev-copilot:wow-settings-rework`, run from [`APPROVAL.md`](APPROVAL.md) (decision
**approve-amended**). [`01_INVENTORY.md`](01_INVENTORY.md), [`02_PROPOSAL.md`](02_PROPOSAL.md) and
`APPROVAL.md` are frozen from approval on; only the ledger at the end of this file moves. Checked
against Ka0s WoW Addon Standard v2.128.0 and vendored LibKa0s v1.129.0.

The run works on `feat/2026-12-09-addon-polish`, the collection run's branch, as the run lead directs,
instead of the command's own `feat/<date>-settings-rework`. No schema path moves, so nothing
migrates, and the version is not bumped.

## The approved layout

The proposal's §2 layout, with the five amendments applied:

- **General:** Master controls, Simulator, Skin, Keybindings on both clients. WoW Forever's Role tab
  is removed.
- **Drops** (key `feed`): Situations, Quality, Items, Item lists, Retention, Rolls.
  - Situations gets two headings: *Opening and closing* (`autoOpen`, `window.autoClose.enabled`,
    `window.autoClose.seconds`) and *Tracking* (the `skipRender` table rows; amendment 2 replaces
    *Rules*).
  - Items › *Item kinds* is renamed *Kinds*. *Item level* stays.
  - Retention › *Clear history* is renamed *Purge history…*, and the rename reaches the popup text,
    the tooltip title, the comments and the tests (amendment 3). The popup key and `H.Clear`/`H.AskClear`
    keep their names.
- **Comparison:** Scoring, Weights, Unwanted types. On WoW Forever, Scoring ends with Role
  (`char.role`). Its group is `L["Scoring"]`, the key `VS.Rows` reads, and it is declared after
  `comparison()`, so it joins the library's tab last. It is `resetExempt`. The page's Defaults tooltip
  ends *Your role is kept.* on WoW Forever. `Settings.RefreshRoleTooltip()` moves from `renderGeneral`
  to the Comparison page's `beforeRender`, which runs on every render and tab click (amendment 1).
- **Messages, Alerts, Profiles:** no change.
- **Window:** Layout, Columns, Starting view, Icons.
  - The compact-run row's tooltip gains `Needs Auto-open the window (Drops > Situations).`
  - Columns › *Shown columns* is renamed *Drops table*.
  - Starting view › *View* is renamed *Show only*.

## The owner's answers (by the lead, on the owner's behalf)

- Q1: move Role to Comparison › Scoring and keep it out of that page's Defaults: **yes**.
- Q2: relabel the act now, and wait for P4 on the tab name and readout: **yes**.
- Q3: S1, S2 and S4 **yes**. S3 only for the toast's seven knobs, Auto-ask's Delay and Least gain, and
  the two glow Style rows. S5: no action and no row.
- D1 to D5, T4 to T7: as `APPROVAL.md` records them. Amendments 1 to 5 bind this phase.

## Claude's calls

- A page-level `beforeRender` hook in `settings/Pages.lua`, beside `beforeClear`. A page that has
  either one sets `opts.rerender`, so a tab click runs the whole render.
- The amendment 5 cases go in `tests/test_role_override.lua`, which owns the row. The heading
  assertions for Situations, Items, Columns and Starting view, and the compact-run tail, go in
  `tests/test_settings_pages.lua`.
- `L["Purge history…"]` and its popup sentence replace the old keys in place in `locales/enUS.lua`,
  so the file's own key order holds.
- LAYOUT-1 is rewritten for the new layout (Client: both, with the WoW Forever Role steps) and its
  `Result:` is left blank. It owes a new sign-off. The other rows (PANEL-4, FEED-99, HIST-2, HIST-6,
  LAYOUT-3, COLL and FOREVER steps) keep their sign-off and get updated step paths. No `Result:` is
  filled.

## Side findings left alone

- **DW-SR-1** (low): per-column `Needs <row>.` tails for the shared glow knob tooltips (the S3
  remainder). It is a row in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/DropWatcher.md`.
- **S5:** seven sub-pages, against options-ui-§4's SHOULD. No action and no row.
- The four deferred gaps (the data-lifetime readout and purge maker, the second lifetime row, the
  Simulator home, the *Item level* stem question) are already rows in `plan-data/gaps/DropWatcher.md`.
  P4 handles them.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | Done | with step 2 |
| 2 | The rework: rows, hooks, words, tests (amendment 5 included), docs, smoke rows, test-cases.md and badge | Done | 3582b57 |
| 3 | S1: composed rows' words through the composer's `tooltips = {}` seam (amendment 4) | Done | e90eaff |
| 4 | S2: units in labels (`Scale (%)`, `Row height (px)`, the glow pixel knobs) | Done | b3be757 |
| 5 | S3: `Needs <row>.` tails on the toast's seven knobs, Auto-ask's two and the two glow Style rows | Done | a54bc30 |
| 6 | S4: `Master alpha` becomes `Master opacity` in the docs | Done | bdfe43a |

Smoke owed in the client: LAYOUT-1 (rewritten, `Result:` blank). Every other row touched keeps its sign-off.
The gate at each commit: luacheck 0/0, `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` 0
failed (2649 and 2537 passed at the last), `pytest tools/seeds` green.
