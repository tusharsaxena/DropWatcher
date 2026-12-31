# 02 Findings: Ka0s Drop Watcher settings (2026-12-31, second review)

Counts: no missing control, no misplaced row, no wording to fix in the addon. Nothing here stops a release.

## Coverage now

Every window, card, icon, message and sound the addon draws or plays can be turned off or shaped by a setting, takes its look from the skin, or is on the *Fixed by design* list in `docs/settings-panel.md` with its reason.

204 rows over both clients: 203 on Retail, 155 on WoW Forever.

## Missing (SC)

None. The rolls and drops listed by `/dw diagnostics` stop at 20 lines each (`modules/Diagnostics.lua`). That bounds a debug report, so it is no player setting.

## Misplaced (SL)

None. No section passes 12 rows and no tab passes 6 sections.

## Badly worded (SR)

None in the addon's own rows. Every host row that is grayed under another row now says which one, or says when it is not read. No drawn label passes 40 characters.

## The new rule on text boxes

options-ui-§36 (standard v2.154.0) keeps the save box off a settings page. No file under `settings/` builds one: the five Messages boxes are AceGUI's own, stored on Enter or their Okay button, and the item lists are the library's own list editor.

## Upstream items

- *Border style*, *Border thickness* and *Use the skin's border* are the library's rows and are grayed under *Show border* without saying so. LibKa0s issue #188 already asks for it. The two fade durations on General > Window are in LibKa0s issue #187. Nothing new is asked.

## Side findings

- The number box beside a slider shows two decimals, so *Main spec speed* for the sparkles reads 0.13 where its default is 0.125. The box is AceGUI's.
- `tests/perf.lua` is over on five size ceilings. The newest audit lists it (`docs/audits/2026-12-31/`, DRW-31), so it is not asked again here.

## Taste notes

- *Icon zoom* crops the icon's edges. KickCD calls the same thing *Icon crop (%)*.
- *Font size* says *Default: 0.* where the slider draws the word Default.

## For another part

None.

## Carried forward

- No open decision: D-1 and D-2 of `docs/settings/2026-12-31/` are ruled and built.
- Issue #29 (its owner calls it a later feature) and issue #24 (a card layout of your own) stay open on their own.
- The register of 18 fixed values was ruled on 2026-12-31 and is not reopened.
- *Simulator* keeps its one-row tab, the item lists stay out of the Drops page's Defaults, and *Use class color* stays below its swatch, all as ruled earlier.
