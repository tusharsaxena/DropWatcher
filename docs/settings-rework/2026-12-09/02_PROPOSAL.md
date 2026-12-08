# Settings rework 2026-12-09: proposal

This is Phase 2a, the proposal, checked against Ka0s WoW Addon Standard **v2.128.0** and vendored LibKa0s **v1.129.0**.
The inventory and the evidence for each point below are in [`01_INVENTORY.md`](01_INVENTORY.md). **No addon code has
changed.** Phase 2b runs only once the owner approves the proposal. When it does, it moves only `page`, `group`, `subgroup`,
`solo` and declaration order, plus the words named below. **No schema path moves**, so nothing migrates.

## 1. What is confusing now

| # | Row (path) | Tab today | Surface it actually changes | The problem |
|---|---|---|---|---|
| D1 | Role (`char.role`, WoW Forever) | General › Role | a decision: the verdict's role, and on a Druid the Feral Pawn scale | It picks between weights that Comparison › Weights edits on another page. It is also a one-line tab, and the only tab that makes the General strip differ between clients. |
| D2 | Auto-open the window, Auto-close the window, Close after (seconds) (`autoOpen`, `window.autoClose.*`), and the per-situation table | Drops › Situations | the window opening and closing by itself, and where loot is watched | Two subjects with no heading between them. Auto-open is not a master switch for Track, Quality or Loot rule. |
| D3 | `window.columns.*` / `feed.view.*` / `feed.categories.*` | Window › Columns › *Shown columns*; Window › Starting view › *View*; Drops › Items › *Item kinds* | (their tab's own surface) | Each subsection restates its tab's name or its stem (options-ui-§7, MUST). |
| D4 | Clear history (a button, no path) | Drops › Retention › History | the stored history, after a confirmation | A button that opens a confirmation has no "…" (options-ui-§21, MUST). The data-lifetime family name is *Purge history…* (options-ui-§21, SHOULD). |
| D5 | Compact view when it auto-opens in a run (`window.compactInRuns`) | Window › Layout › Mode | the window, only after an auto-open | It depends on a row on another page, and its tooltip does not say so (options-ui-§21, *Dependent rows*). |

## 2. The proposed layout

Rows marked **moves** or **renamed** change. Every other row stays as it is.

### General (strip on both clients: Master controls, Simulator, Skin, Keybindings)

- **Master controls:** stays. It is composed, in canonical order (options-ui-§15).
- **Role:** the tab is **removed** on WoW Forever. Its one row **moves** to Comparison › Scoring (below). Retail
  has no Role tab today, so its strip does not change.
- **Simulator:** stays. It is a one-line tab, and I recorded a gap for the standard (§4, trade-off T4).
- **Skin** (the `Appearance` host tab) and **Keybindings** (the last tab): both stay (skinning-§3, options-ui-§20).

### Drops (key `feed`; strip: Situations, Quality, Items, Item lists, Retention, Rolls)

- **Situations** gains two subsections. Its rows and their order stay the same:
  - **Opening and closing** (new `subgroup` on `autoOpen`, `window.autoClose.enabled` and
    `window.autoClose.seconds`). It reads Auto-open the window, then Auto-close the window | Close after (seconds).
  - **Rules** (new `subgroup` on the `skipRender` rows `situations.<key>.*` and `trade.rules.<key>`). The
    library draws a heading for a `skipRender` row (`OptionsFlow.lua:367-368`), and the `afterGroup` table
    still draws after the group's last row, so the table lands under this heading. The name avoids
    restating *Situations*.
- **Quality:** stays.
- **Items:** the subsection **Item kinds** is **renamed to Kinds**. *Item level* stays (judgment call, D3).
- **Item lists:** stays.
- **Retention:** stays as a tab, and its subsections History and Session stay. The button **Clear history is renamed
  to Purge history…**. It stays Keep history for's right half (`pairWith`) for now. The full data-lifetime
  family shape is a tab named *History*, a storage readout, and *Purge history…* last. It waits on two gaps recorded for P4:
  the library has no readout surface, and the standard does not say what a data-lifetime tab does with a second lifetime row.
- **Rolls:** stays.

### Comparison (key `comparison`; strip: Scoring, Weights, Unwanted types)

- **Scoring:** **gains Role** (`char.role`, WoW Forever only), declared after the library's four rows. Its `page`
  becomes `comparison` and its `group` becomes the Scoring group. Its path, its per-character storage and its
  "what Automatic picks now" tooltip stay. It joins the scale it chooses between, so every input to "why
  is this an upgrade?" is on one page.
- **Weights** and **Unwanted types:** stay. They are the library's tabs.

### Messages (strip: Sending, Auto-ask, Templates)

No change.

### Window (strip: Layout, Columns, Starting view, Icons)

- **Layout › Mode:** *Compact view when it auto-opens in a run* stays. Its tooltip gains the location tail
  `Needs Auto-open the window (Drops > Situations).` (options-ui-§21).
- **Columns:** the subsection **Shown columns** is **renamed to Drops table**. It is the table those checkboxes change,
  and the tab's own note already says so. *Trade window* stays.
- **Starting view:** the subsection **View** is **renamed to Show only**, which matches the rows' own "a fresh tab lists only …"
  wording. *Content and sort* stays.
- **Icons:** stays.

### Alerts (strip: Toast, Upgrade glow)

No change.

### Profiles

No change (options-ui-§3).

### Words that follow the moves

- **Defaults tooltips.**
  - Comparison's gains a sentence on WoW Forever, *Your role is kept.*, because `char.role` joins `resetExempt`, the
    seam's sweep veto (`libs/LibKa0s/Schema.lua:259`). A single `/dw reset char.role` still works. Today no reset reaches
    the row, since General's Defaults is the profile reset, which skips per-character rows, and this keeps that true
    (options-ui-§13, §14).
  - Drops' tooltip and Window's tooltip are unchanged: no row leaves or joins either page.
- **Location strings.** No ` > ` string names a renamed tab or subsection. These are rewritten:
  - The Item lists blurb and the Quality pointer still say "the Situations tab", which stays true.
  - `docs/settings-panel.md`.
  - The smoke steps naming Item kinds, Shown columns, View, Clear history and General › Role.
  - The stale comment in `modules/History.lua:818`, which still says "Settings › Window › Layout's Clear history".
- **Locale keys.** Added in file order: `Kinds`, `Opening and closing`, `Rules`, `Drops table`, `Show only`,
  `Purge history…`, the Comparison tooltip's Forever variant, and the compact-run tooltip with its tail.
  Removed if unused: `Item kinds`, `Shown columns`, `Clear history`, and `View` if no other reader remains (the
  filter bar reads `View` too, so it probably stays). The unused-key case catches leftovers.

## 3. Why it stays inside the standard

- **Landing page** (options-ui-§5): not touched.
- **General page** (options-ui-§15, anti-pattern #68): it still exists. `Master controls` stays first and composed,
  and the canonical set is untouched. Removing the Forever Role tab leaves the order *Master controls*, the addon's
  own tab(s), *Skin*, *Keybindings*.
- **Keybindings** (options-ui-§20, anti-pattern #98): still the General page's last tab, with the library's intro alone.
- **Profiles** (options-ui-§3): unchanged, and still excluded from the global reset.
- **Tab strip** (options-ui-§13, anti-pattern #69):
  - Every row keeps a `group`.
  - Tab counts stay at or under the ceiling: General 4, Drops 6, Comparison 3, Messages 3, Window 4, Alerts 2.
  - Each Defaults button stays page-wide, and the one tooltip whose set changes (Comparison) is rewritten in the
    same change.
  - The active tab stays unpersisted.
  - The change removes one one-line tab (Forever's Role) and adds none.
- **Subsection headings** (options-ui-§7, anti-pattern #71):
  - D2 adds the missing headings to a two-subject tab.
  - D3's renames end three restatements.
  - Every heading stays row-declared, through the library's `Section`.
  - Each subgroup's rows stay contiguous: the Situations rows are already declared in one run (`settings/SchemaRows.lua:268-303`).
- **Sub-page count** (options-ui-§4): seven including Profiles, unchanged. No page is added.
- **Labels** (options-ui-§21):
  - *Purge history…* takes the confirmation ellipsis and the family name.
  - The compact-run row takes the dependent tail.
  - New headings are sentence case and restate nothing.
- **Hidden sections** (options-ui-§22): no `shownWhen` changes.
- **Color swatches** (options-ui-§17): no swatch moves, and the ratified glow companion row is unaffected.
- **Reorder lists** (options-ui-§18): none on the panel.
- **Skin tab** (skinning-§3): unchanged, and still immediately before Keybindings.
- **Test mode switch** (`preview-mode`, options-ui-§15): unchanged.
- **Default keys** (launcher-§6): unchanged.
- **Defaults** (savedvariables-§2): no default or path moves. `resetExempt` gains one per-character row that no
  reset reaches today.
- **Case inventory and badge** (testing-§5): Phase 2b adds strip-order cases, so `docs/test-cases.md` and the README
  badge are regenerated in the same commit.
- **Doc homes** (documentation-§3): `docs/settings-panel.md` (Tier 1) is the page and tab register that moves with
  the change.

Nothing in the proposal deviates, so it asks for no register row.

## 4. Trade-offs

- **T1. Role on Comparison against Role on General.** General holds addon-wide controls, while Role is per-character and
  feeds exactly one decision, the verdict. **Choice:** Comparison › Scoring. It gathers the decision's inputs and
  ends a one-line tab. The cost is that Comparison's Defaults now draws a row it does not reset, and its tooltip has to
  say so. That is cheaper than Defaults silently resetting a per-character choice, which no reset reaches today.
  Weights are costly user data, but adding one per-character dropdown beside them is not the cheap-cosmetic-row hazard,
  because Role is itself a scoring input.
- **T2. Library-owned tab, host row.** Scoring's words and rows are LibKa0s-Verdict-1.0's. The proposal adds a host
  row to that group and changes none of the library's words. A sibling consuming the same drop-in (Item Search) will not
  show Role there, so the two addons differ on WoW Forever, and that is intended.
- **T3. Retention against History.**
  - Renaming the tab *History* now satisfies the family name. It then forces *Clear this session's drops on boss kill*
    off the tab (or under a heading that dodges "history"), and the readout would still be missing.
  - **Choice:** fix the MUST now (the ellipsis, as *Purge history…*), and leave the tab and the readout for P4's
    library and standard releases (gaps recorded).
- **T4. The one-line Simulator tab.** The standard asks for a tab or heading *Simulator* and for two lines per tab.
  General has no schema tab of its own to host the heading. **Choice:** leave it, and record the gap. Siblings
  diverge here: KickCD uses a tab of its own, MultiMeters a *Behavior › Simulator* subsection and LootHistory
  *Interface › Simulator*.
- **T5. Tabs against subsections on Situations.** Two headings add two lines of height to a tab that already scrolls.
  **Choice:** add them anyway, because the standard's MUST applies and they tell the auto-open block apart from the table.
- **T6. Test churn.** These move with the layout:
  - `tests/test_settings_pages.lua:18-21` (the Forever General strip).
  - `tests/test_role_override.lua:30` (page and group).
  - `tests/test_skin_setup.lua:320`.
  - Each suite naming Item kinds, Shown columns or View.

  No case exercises only the first tab of a page that changes. The Situations table's cases render the page's
  first tab, which stays first.
- **T7. Smoke records.** These rows keep their sign-off and get updated step paths: LAYOUT-1 (Items and Retention),
  PANEL-4 (Situations and Drops), HIST-2 and HIST-6 (Clear history), and the step in `docs/smoke-tests.md` around
  line 1874. The layout row LAYOUT-1 is rewritten and owes a new sign-off. Phase 2b never fills a Result.

## 5. Side findings (existing; reported, changed only if the owner says so)

- **S1. Composed rows' words are patched after emission** (anti-pattern #106, options-ui-§16).
  - `settings/ComposedRows.lua`'s `DECORATE` and `FONT_DECORATE` overwrite the `BorderGroup` and `FontGroup` rows'
    tooltips, and re-set labels, on the returned rows. options-ui-§16 allows only the composers' `tooltips = {}` seam.
    The re-set labels are the canonical ones anyway.
  - Replacing the swatch tooltips (`icons.borderColor`, `window.tableFontColor`) whole also drops the library's
    class-color sentence, which §17 keeps.
- **S2. Units missing from labels** (options-ui-§21, *Units*, MUST):
  - Toast *Scale* is a percent slider, so it should be *Scale (%)*.
  - *Row height* should be *(px)*.
  - The glow offsets (*Main spec X offset* and the rest), thickness and line length are pixels. They should read
    *(px)* and *(px, 0 = automatic)*.
- **S3. Missing `Needs <row>.` tails** (options-ui-§21, SHOULD):
  - The toast's seven knobs (*Needs Show a toast.*).
  - Auto-ask's Delay and Least gain (*Needs Ask automatically.*).
  - The two glow Style rows.
  - The glow knob tooltips are shared by both columns, so a tail needs per-column text. That is a larger edit.
- **S4. Doc drift.** `docs/settings-panel.md`'s Master controls table still says *Master alpha*. The label has been
  *Master opacity* since v2.88.0.
- **S5. Page count against options-ui-§4.** Seven sub-pages is past the SHOULD's five, but the section itself says no
  current Ka0s addon needs a load-on-demand options addon. Recorded only.

## 6. Open decisions (for the owner, each with a recommendation)

1. **Move Role (WoW Forever) to Comparison › Scoring, kept out of that page's Defaults?** *Recommended: yes.* The
   alternative is to leave it on General as a one-line tab.
2. **Retention: relabel the act now and wait for P4 on the tab name and readout?** *Recommended: yes.* The alternative
   is to rename the tab to *History* now and move *Clear this session's drops on boss kill* to Situations › Opening and closing.
3. **Fix side findings S1 to S4 in Phase 2b, one commit each?** *Recommended: yes for S1, S2 and S4; S3 for the toast,
   Auto-ask and Style rows only.*

Claude decided the rest: the Situations headings and their names, the three subsection renames, keeping *Item level*,
the compact-run tail, and keeping the Simulator tab.
