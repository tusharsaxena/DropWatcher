# 02 Findings: Ka0s Drop Watcher settings (2026-12-31)

Counts: no missing control, no misplaced row, 2 small gaps in wording. Nothing here stops a release.

## Coverage now

Every window, card, icon, message and sound the addon draws or plays can be turned off or shaped by a setting, takes its look from the skin, or is on the *Fixed by design* list in `docs/settings-panel.md` with its reason. The 13 decisions of `docs/settings/2026-12-30/` are built: the toast has an opacity, a sound and a channel, Comparison's Defaults asks first, and every drawn row says its default.

204 rows over both clients: 203 on Retail, 155 on WoW Forever.

## Missing (SC)

None. The Lua changed since the last inventory (the save boxes of LibKa0s v1.151.0, the two file splits, the removal of unused code, the test mode samples) draws nothing new.

## Misplaced (SL)

None. General is Master controls, Simulator, Window, Skin and Keybindings. The new Toast rows sit under the box they need.

## Badly worded (SR)

- **SR-1, Drops > Situations, the table.** Auto-open, Quality and Loot rule are grayed while *Track* is off (`settings/SchemaRows.lua:334`), and Auto-open also while *Auto-open the window* is off. None of their tooltips says so. options-ui-§21 asks for a closing *Needs* line. D-1.
- **SR-2, Window > Icons.** *Color by item quality* is grayed while *Show border* is off (`settings/ComposedRows.lua:117`) and its tooltip does not say so. D-2.

## Upstream items

- *Border style*, *Border thickness* and *Use the skin's border* are the library's rows and are grayed under *Show border* without saying so. LibKa0s issue #188 already asks for it, so nothing is asked here. The two fade durations on General > Window are in LibKa0s issue #187.

## Side findings

- The number box beside a slider shows two decimals, so *Main spec speed* for the sparkles reads 0.13 where its default is 0.125. The box is AceGUI's.

## Taste notes

- *Icon zoom* crops the icon's edges. KickCD calls the same thing *Icon crop (%)*.
- *Font size* says *Default: 0.* where the slider draws the word Default.

## For another part

None.

## Carried forward

- Issue #29 (its owner calls it a later feature) and issue #24 (a card layout of your own) stay open on their own.
- The register of 18 fixed values was ruled on 2026-12-31 and is not reopened.
- *Simulator* keeps its one-row tab, the item lists stay out of the Drops page's Defaults, and *Use class color* stays below its swatch, all as ruled earlier.
