# 03 Proposal: Ka0s Drop Watcher settings (2026-12-31)

Nothing here is built. Each decision waits for the owner's ruling, saved as a question in `docs/pre-release-checklist/attempt.json` under the id beside it.

## Target panel

The panel stays as it is: seven pages, the same tabs, sections and rows. Four tooltips gain a closing line.

- **Drops** > Situations, the table: Auto-open, Quality and Loot rule (reworded).
- **Window** > Icons: Color by item quality (reworded).
- Every other page and tab: unchanged.

## Decisions

### D-1 (`SETTINGS:words:feed/Situations`)

Should the grayed boxes of the Situations table say what they need?

- **Today:** With Track off in a situation, its Auto-open, Quality and Loot rule are grayed and their tooltips do not say why. Auto-open is also grayed while Auto-open the window is off.
- **After:** Quality and Loot rule end with "Needs Track." Auto-open ends with "Needs Track. Needs Auto-open the window."
- **Recommendation:** Yes: tooltip text only, as every other grayed setting has it.
- **Evidence:** `settings/SchemaRows.lua:334`

### D-2 (`SETTINGS:words:window/Icons`)

Should Color by item quality say that it needs Show border?

- **Today:** It is grayed while Show border is off, and its tooltip does not say why.
- **After:** Its tooltip ends with "Needs Show border."
- **Recommendation:** Yes: tooltip text only. The three rows beside it are the shared library's and wait for its issue #188.
- **Evidence:** `settings/ComposedRows.lua:117`

## Words, today and proposed

| Where | Ends today | Would end |
|---|---|---|
| Drops > Situations, Auto-open | Default: on. | Default: on. Needs Track. Needs Auto-open the window. |
| Drops > Situations, Quality | Default: Use global. | Default: Use global. Needs Track. |
| Drops > Situations, Loot rule | Default: Personal loot. | Default: Personal loot. Needs Track. |
| Window > Icons, Color by item quality | Default: off. | Default: off. Needs Show border. |

## Fixed by design, draft

No new row. The ruled list is in `docs/settings-panel.md`.

## Standards check

- options-ui-§21 and §32: both decisions add the fixed tail, after the default.
- options-ui-§27: every fixed value is on the register, with its ruling.
- options-ui-§33: no drawn label passes 40 characters.
- options-ui-§34: the longest section holds 12 rows (Drops > Items > Kinds) and no tab passes 6 sections.

## Trade-offs

- Until D-2's three neighbors change in the library, only one of the four grayed rows says what it needs.
- Leaving both costs a player a moment of clarity and nothing else.
