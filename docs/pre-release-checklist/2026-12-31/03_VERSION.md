# DropWatcher: version proposal, 2026-12-31

Base: 2.2.0. Level: minor. Proposed: **2.3.0**, the owner confirms it.

Set by:

- 6460567 "DW-26A: watch tradeable quest items as their own kind": a new kind and its switch.
- 1bd8cd1 "DW-169: Insights shows when items drop": a new chart. The helper read it as patch; raised, because it is new to a player.
- 8f94762 "RV-DW: re-vendor LibKa0s v1.148.0 and add Tool window scale": a new setting. The helper also counted a `fade` key here;
  that key was there before, and only its table was laid out again.

Nothing major: no default key, slash verb or option was removed, and schema step 20 moves a stored 30-day History to 90
(`proposal.flags` is empty). W4 does not hold: player files changed.

## Commits since 2.2.0-release

| Commit | Level | Subject | Reason |
|---|---|---|---|
| 4e8f520 | none | docs(tests): the 2.3.0 trial run, with 1 question for the owner | touches only paths .pkgmeta ignores |
| 387b10b | none | docs(readme): check the README, with 3 questions for the owner | touches only paths .pkgmeta ignores |
| 4ac65d5 | none | docs: sync the docs with the code, with 4 questions for the owner | touches only paths .pkgmeta ignores |
| 6e097df | patch | TS5: test mode shows weekly Insights strips, every kind word in History and the right quest item per client | player files changed, nothing new named |
| 44faddc | none | docs(debug): check the debug coverage, with 16 questions for the owner | touches only paths .pkgmeta ignores |
| d69ad06 | none | Seeds (forever): re-validated against 1.60.1.71619 (2026-12-30) | touches only paths .pkgmeta ignores |
| 3bb1bce | none | Seeds (retail): derived against 12.1.7.71586 (2026-12-30), one question open | touches only paths .pkgmeta ignores |
| bd578b3 | none | docs(settings): reword two recommendations that had no evidence | touches only paths .pkgmeta ignores |
| 4a08567 | none | docs(settings): review the settings panel, with 13 questions for the owner | touches only paths .pkgmeta ignores |
| da3fa5c | none | Docs: standards audit 2026-12-30 against v2.153.1 | touches only paths .pkgmeta ignores |
| 9419f98 | none | Re-vendor LibKa0s v1.150.0 (test kit 84) | touches only paths .pkgmeta ignores |
| 943db50 | none | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | touches only paths .pkgmeta ignores |
| 2c3e303 | none | Smoke: the owner passed the 90-day retention check | touches only paths .pkgmeta ignores |
| ab62e78 | patch | DW-01: The last two texts say 90 days, and a test reads the default itself | player files changed, nothing new named |
| f123c62 | patch | DW-01: keep the History for 90 days by default | player files changed, nothing new named |
| 845ec3e | patch | R2-DW: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | reads as a fix, re-vendor or wording change |
| 8210110 | patch | DW-28: the item tooltip says Kind: Reagent for a crafting reagent | player files changed, nothing new named |
| a7dacbc | none | Smoke: the owner passed the 9 checks of the 2026-12-28 issue batch | touches only paths .pkgmeta ignores |
| 1bd8cd1 | minor | DW-169: Insights shows when items drop | raised from patch: a new Insights chart is something new a player can use |
| 1b0e4a8 | patch | DW-26B: name the 32 Darkmoon cards | player files changed, nothing new named |
| 6460567 | minor | DW-26A: watch tradeable quest items as their own kind | adds default key(s) questItem |
| 8f94762 | minor | RV-DW: re-vendor LibKa0s v1.148.0 and add Tool window scale | adds default key(s) fade, toolScale |
| a823e80 | patch | Link the README's License, Standard and Tests badges (LibKa0s#174) | player files changed, nothing new named |
| ee71dac | patch | Re-vendor LibKa0s v1.145.0: the chart bars reach close to their names and numbers | reads as a fix, re-vendor or wording change |
| 411b74c | none | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | touches only paths .pkgmeta ignores |
| 6f9242f | patch | Showcase: publish to CurseForge | player files changed, nothing new named |
| d746ec6 | none | Showcase: render the deck | touches only paths .pkgmeta ignores |
| 9f817f4 | patch | Re-vendor LibKa0s v1.143.0: the Insights cards take the figure box look | reads as a fix, re-vendor or wording change |
| e0f88f5 | none | Docs for the figure boxes: skins, module map, SKIN-56 new and SKIN-2 re-opened | touches only paths .pkgmeta ignores |
| 06ee474 | patch | The detail cards' header chips are figure boxes: the skin's Card, a muted label, the value in the body color | player files changed, nothing new named |

## Release notes

This command's words, from the version step of the same run; the de-AI pass ran there. The owner has not changed them. If an accepted answer
adds something a player sees, such as the toast's opacity and sound, the notes have to be read again; the level stays minor.

- Added a Tradeable quest items kind, on by default: quest items that are not soulbound now show as Quest item, and the Darkmoon cards on WoW Forever as Darkmoon card<br>- Added When items drop to the Insights tab, a chart of the drops in your history by day of the week and hour<br>- Changed how long History is kept by default from 30 days to 90. If yours was set to 30 days it moves to 90 too; any other choice stays as it was<br>- Added Tool window scale under Settings › General › Window, which resizes the skin picker, the simulation panel and the debug windows

Perf sentence: none yet. It depends on the 2.3.0 battery, and `perf` ran in the trial (83 of 83 budgets within).
