# DropWatcher: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in c1836467. The owner confirmed it on 2027-01-02.
- Set by:
  - a95aba9b45 Settings review: the toast's opacity, sound and channel, a question before Comparison's Defaults, and one tab less
  - 64605671cd DW-26A: watch tradeable quest items as their own kind
  - 8f94762380 RV-DW: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - 1bd8cd1ace DW-169: Insights shows when items drop

The whole proposal is in the ready record: `git show c1836467^:docs/pre-release-checklist/2027-01-01/03_VERSION.md`.

## Release notes, as they stand in the README

- Added a Tradeable quest items kind, on by default: quest items that aren't soulbound now show as Quest item, and on WoW Forever a Darkmoon card shows as Darkmoon card
- Added When items drop to the Insights tab, a chart of your history's drops by day of the week and hour
- History now keeps 90 days by default, up from 30. If yours was set to 30 days it moves to 90 too; any other choice stays as it was
- Added the toast's opacity, sound and sound channel under Settings › Alerts › Toast, and Tool window scale under Settings › General › Window for the skin picker, simulator and debug windows
- Changed the settings pages: tooltips now give each setting's default, several labels are renamed (Close after is now Auto-close delay), and Defaults on the Comparison page asks before it discards your stat weights
