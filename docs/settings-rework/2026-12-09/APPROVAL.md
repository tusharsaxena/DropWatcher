# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.**

The run lead's delegate approved this on the owner's behalf, under the owner ruling of 2026-12-09 in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. The owner reviews the result through this bundle and the
smoke list before merge. I read [`01_INVENTORY.md`](01_INVENTORY.md) and [`02_PROPOSAL.md`](02_PROPOSAL.md), the settings
code (`settings/SchemaRows.lua`, `settings/Pages.lua`, `settings/Panel.lua`, `settings/ComposedRows.lua`,
`settings/PageEditors.lua`, `settings/Schema.lua`), `modules/History.lua`, and options-ui-§7, §13, §14, §16 and §21 of
standard v2.128.0, plus anti-pattern #106.

The diagnosis holds and the layout is right. Role belongs with the scale it chooses between, and the Situations tab needs
headings. The three restating subsections and the missing ellipsis are MUST failures. I am amending five things. The Role
tooltip refresh would go stale after the move. One new heading name collides with a column. The history act's rename has
to reach its own confirmation and comments. The S1 fix needs a boundary. And the move needs a strip test.

## Answers to the open decisions (proposal §6)

1. **Move Role (WoW Forever) to Comparison › Scoring, kept out of that page's Defaults? Yes.** Role on General is a
   one-line tab that is not the page's first (options-ui-§13, *A tab holds at least two lines*). Leaving it there keeps
   the one input to "why is this an upgrade?" a page away from the Feral scale it picks. Making it `resetExempt` keeps
   today's behavior, since no reset reaches the row now. options-ui-§14 lets a page draw a row its Defaults does not reset,
   as long as the drawing page's tooltip says so. *Your role is kept.* does that, and it follows the precedent of the
   item lists on Drops. The Item Search difference (T2) is intended and acceptable: Item Search has no Feral-scale question.
2. **Retention: relabel the act now and wait for P4 on the tab name and readout? Yes.** The ellipsis is a MUST and costs
   nothing. Renaming the tab *History* now would push *Clear this session's drops on boss kill* under Situations ›
   Opening and closing. That is the wrong subject, because the row governs the live feed's lifetime, not the window's
   opening. The tab would also still lack the readout. Both gaps are already rows in `plan-data/gaps/DropWatcher.md`
   (the library's missing readout and purge maker, and the standard's silence on a second lifetime row). P4 settles them.
3. **Fix side findings S1 to S4 in Phase 2b, one commit each? Yes for S1, S2 and S4. Yes for S3 on the toast, Auto-ask
   and glow Style rows only.**
   - **S1** is a MUST (anti-pattern #106, options-ui-§16), and confirmed: `DECORATE` and `FONT_DECORATE`
     (`settings/ComposedRows.lua:89-107`, `:137-163`) replace composed tooltips and labels on the returned rows. Amendment 4
     bounds the fix.
   - **S2** is a MUST (options-ui-§21, *Units*). I checked the risky one: `toast.scale` is an `isPercent` slider
     (`settings/SchemaRows.lua:555-557`), so *Scale (%)* is correct.
   - **S3**: the toast's seven knobs, Auto-ask's Delay and Least gain, and the two glow Style rows get `Needs <row>.`.
     Leave the shared glow knob tooltips alone. A per-column tail means splitting ten shared tooltips into twenty, which
     is a SHOULD-level wording edit that does not belong in a layout change. It is recorded as a side finding (DW-SR-1)
     in `plan-data/side-findings/DropWatcher.md`.
   - **S4** is plain doc drift: *Master alpha* becomes *Master opacity*.
   - **S5: no action and no row.** options-ui-§4 itself says no current Ka0s addon needs a load-on-demand options addon,
     and nothing here adds a page.

## Answers to the diagnosis (D1 to D5) and the calls Claude made

- **D1 (Role split from its weights):** approved as answer 1, with amendment 1.
- **D2 (Situations has two subjects and no headings):** approved, with one rename. *Opening and closing* is right.
  **Rules is rejected; use *Tracking*** (amendment 2). On Retail the table has a *Loot rule* column, and `trade.rules.*`
  are the paths under it, so a *Rules* heading reads as that one column. On WoW Forever the table has no rule column at
  all, so the heading would name something that is not there. *Track* is the column every other column is disabled
  behind, and *Tracking* does not restate *Situations*.
- **D3 (restating subsections):** approved: *Item kinds* to *Kinds*, *Shown columns* to *Drops table*, *View* to *Show
  only*. **Keep *Item level*.** It is the game's own term, and renaming it to *Level* would be less clear to a player
  than the restatement is. The question is already a standard gap row (options-ui-§7 does not say whether a game compound
  term counts as a stem). If P4 rules that it restates, the rename follows in P4, not here.
- **D4 (Clear history):** approved as *Purge history…*, with amendment 3.
- **D5 (compact-run row's dependency):** approved. The tail is `Needs Auto-open the window (Drops > Situations).` The
  location format makes the subsection optional, and the tab is enough. It is wording only, so no `disabledIf` is added.
- **Simulator one-line tab (T4):** keep it. General has no schema tab of its own to host a *Simulator* heading, and the
  gap is already recorded for P4. Inventing a host tab now would only be undone when P4 rules.
- **T5 (two headings on a scrolling tab):** accepted. options-ui-§7's MUST outranks two lines of height.
- **T6 and T7 (test churn, smoke):** accepted as listed, with amendment 5 added. LAYOUT-1 owes a new sign-off. Phase 2b
  fills no Result.

## Amendments (binding on Phase 2b)

1. **Move the Role tooltip refresh with the row.** `Settings.RefreshRoleTooltip()` runs only in `renderGeneral`
   (`settings/Panel.lua:96-97`). After the move it has to run on every Comparison page render, tab clicks included,
   through that page's builder in `settings/Pages.lua`. Remove the call from `renderGeneral`. Otherwise the
   *Automatic now picks …* sentence goes stale. Correct the comment at `settings/SchemaRows.lua:730` ("each time the
   General page draws") to match. Give the row the **exact** `group` string the library's `VS.Rows` uses for Scoring,
   read from the same `NS.L` key, and declare it after `VS.Rows`, so it joins the library's tab last instead of opening a
   second *Scoring* tab.
2. **Name the table's subsection *Tracking*, not *Rules*** (see D2). The locale key list in proposal §2 changes to
   match: add `Tracking`, not `Rules`.
3. **The history act's rename reaches everything that names it.**
   - The confirmation popup's text (`modules/History.lua:840`) becomes *Purge the drop history on every character? This
     cannot be undone.* One act gets one verb.
   - The button's tooltip title follows the button (`settings/PageEditors.lua:99`).
   - Rewrite the comments that still say *Clear history*: `modules/History.lua:80`, `:818` (which also names the stale
     *Window › Layout* location), `:829` and `:848`, `modules/CompactHistory.lua:36`, `modules/WindowHistory.lua:4` and
     `:47`, `settings/Pages.lua:11`, `settings/PageEditors.lua:15`, `:86` and `:88`, and `settings/SchemaRows.lua:374`.
   - Update the tests that find the button by its text (`tests/test_settings_pages.lua`, `tests/test_skin_settings.lua`,
     `tests/test_history.lua`, `tests/test_compact_history.lua`) in the same commit.
   - Leave the popup key `DROPWATCHER_CLEAR_HISTORY` and the `H.Clear`/`H.AskClear` names alone. They are not player
     words, and renaming them is churn.
4. **The S1 fix moves words only.** Every replaced tooltip goes through the composer's `tooltips = { <leaf> = "..." }`
   seam on `BorderGroup` and `FontGroup` (LibKa0s v1.77.0+, vendored v1.129.0). The two swatches (`icons.borderColor`,
   `window.tableFontColor`) then get the library's class-color sentence back (options-ui-§17). Drop the post-emission
   `label` overrides (`icons.borderStyleFromSkin`, `window.fontSize`). Where the composer's canonical label differs from
   the one patched in today, the canonical label wins, and any ` > ` string or smoke step quoting the old label is updated
   with it. Non-word fields (`validate`, `disabledIf`, `min`, `max`, `zeroText`, `onChange`) may still be set on the
   returned rows. They are not words, and the anti-pattern does not reach them.
5. **Pin the move with tests.** On WoW Forever, assert that the General strip is *Master controls, Simulator, Skin,
   Keybindings* and the Comparison strip is exactly *Scoring, Weights, Unwanted types*, with `char.role` the last row
   drawn on Scoring. Assert that Comparison's Defaults leaves `char.role` alone, while `/dw reset char.role` still resets
   it. On Retail, assert that neither strip changes. The `/dw list` section that shows `char.role` moves from `general`
   to `comparison`. Update any doc that names its section (`docs/settings-panel.md`, and `docs/slash-dispatch.md` if it
   lists it). Regenerate `docs/test-cases.md` and the badge in the same commit.

## Side findings recorded

- **DW-SR-1** (low): per-column `Needs <row>.` tails for the shared glow knob tooltips (S3 remainder). It is a row in
  `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/DropWatcher.md` under ruling (b). No GitHub
  issue.
- The four standard and library gaps this proposal defers (the data-lifetime readout and purge maker, the second lifetime
  row, the Simulator home, the *Item level* stem question) are already rows in `plan-data/gaps/DropWatcher.md`. No new
  gap rows.
