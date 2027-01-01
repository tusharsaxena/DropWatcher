# DropWatcher: version proposal, 2027-01-01

Base: 2.2.0. Level: minor. Proposed: **2.3.0**, the owner confirms it.

Set by:

- a95aba9 "Settings review: the toast's opacity, sound and channel, ...": three new toast settings.
- 6460567 "DW-26A: watch tradeable quest items as their own kind": a new kind and its switch.
- 8f94762 "RV-DW: re-vendor LibKa0s v1.148.0 and add Tool window scale": a new setting. The helper also counted a `fade` key here; that key
  was there before, and only its table was laid out again.
- 1bd8cd1 "DW-169: Insights shows when items drop": a new chart. The helper read it as patch; raised, because it is new to a player.

Nothing major: `proposal.flags` is empty (no default key removed), no slash verb was removed, and schema step 20 moves a stored 30-day
History to 90. W4 does not hold: player files changed.

## Commits since 2.2.0-release

| Commit | Level | Subject | Reason |
|---|---|---|---|
| b25a634 | none | Record release checklist 2027-01-01 | touches only paths .pkgmeta ignores |
| 454bfc2 | none | Smoke tests: the open release checks passed, the owner's word 2027-01-01 | touches only paths .pkgmeta ignores |
| 514c4e3 | none | Pre-release: the owner waives the in-game capture for this release, 2027-01-01 | touches only paths .pkgmeta ignores |
| 7a7a80f | none | Record release checklist 2027-01-01 | touches only paths .pkgmeta ignores |
| 47c732b | none | BAND:third-release-run: track CompactGroup.lua and Window.lua as DRW-30 | touches only paths .pkgmeta ignores |
| 9d52fbf | none | Pre-release: the owner's answers to the last list, 2027-01-01 | touches only paths .pkgmeta ignores |
| 79d2b3c | none | Record release checklist 2027-01-01 | touches only paths .pkgmeta ignores |
| d748c86 | none | Record automated tests 20270101-032725 for 2.3.0 | touches only paths .pkgmeta ignores |
| c7e6e24 | none | docs: correct four stale lines about file sizes and the length of /dw list | touches only paths .pkgmeta ignores |
| 5a7d87e | none | docs(test-sim): look at the test and sim data after the dead-name cleanup, with nothing to fix | touches only paths .pkgmeta ignores |
| 7843988 | none | docs(debug): check the debug log after the dead-name cleanup, with nothing to fix | touches only paths .pkgmeta ignores |
| e5a66b8 | none | docs(settings): review the settings panel a third time after the dead-name cleanup, with nothing to ask | touches only paths .pkgmeta ignores |
| 4262a82 | patch | DEAD:modules/CompactGroup.lua:FontString: stop publishing five unused names | player files changed, nothing new named |
| 9f8e345 | none | DRW-31: raise the five size ceilings the settings review outgrew | touches only paths .pkgmeta ignores |
| 128a7e3 | none | Docs: second standards audit of 2026-12-31, against v2.154.0, with no question for the owner | touches only paths .pkgmeta ignores |
| 1f1f258 | none | Docs: quirks catalogs restamped to standard v2.154.0 | touches only paths .pkgmeta ignores |
| 4e93a7d | none | Pre-release: the owner's answers to the last list, 2026-12-31 | touches only paths .pkgmeta ignores |
| 0901554 | patch | docs: correct one stale comment and one module-map row, with 1 question for the owner | player files changed, nothing new named |
| d6f2706 | none | docs(test-sim): look at the test and sim data again before the release, with nothing to fix | touches only paths .pkgmeta ignores |
| 628be06 | none | docs(debug): check the debug log again, with nothing to fix, and close the bundle before it | touches only paths .pkgmeta ignores |
| dfb66e2 | patch | DC-17 + DC-18: An error in the trade estimate leaves its message, and the six quiet flows are written down | player files changed, nothing new named |
| 9a1c216 | none | docs(settings): review the settings panel again, with nothing to ask, and close the bundle before it | touches only paths .pkgmeta ignores |
| 4ac0e21 | patch | Settings review: the grayed boxes of the Situations table and Color by item quality say what they need | player files changed, nothing new named |
| a04d677 | none | Docs: standards audit 2026-12-31 against v2.153.1, with 1 question for the owner | touches only paths .pkgmeta ignores |
| 274316c | none | Pre-release: the owner's answers to the second list, 2026-12-31 | touches only paths .pkgmeta ignores |
| 6f70954 | patch | SB-SET: LibKa0s v1.152.0, and the message boxes are plain again | player files changed, nothing new named |
| d32599d | patch | docs(readme): name the filter bar, message wording and Tool window scale, and correct the glow colors | reads as a fix, re-vendor or wording change |
| 3c54591 | none | Docs: finish the pre-release docs sync | touches only paths .pkgmeta ignores |
| af9ebbf | patch | Docs: part of the sync after the 2026-12-31 settings, debug and sim work | player files changed, nothing new named |
| 91e7a19 | patch | TS6: a faint toast's TEST and SIM strips stay solid | player files changed, nothing new named |
| 7ce3897 | none | docs(debug): check the debug log again, with 2 questions for the owner | touches only paths .pkgmeta ignores |
| 18ecf7d | patch | DC-1 to DC-16: The debug log says why the window, the rolls and the asks do what they do | player files changed, nothing new named |
| c415a84 | none | Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30) | touches only paths .pkgmeta ignores |
| 396bfb0 | none | docs(settings): review the settings panel again, with 2 questions for the owner | touches only paths .pkgmeta ignores |
| e1e5d40 | patch | Settings review: the glow swatches say they start on the skin's color, and the 2026-12-30 bundle closes | player files changed, nothing new named |
| 03cfb27 | patch | Settings review: every row says its default, and the panel's labels and tooltips follow the glossary | player files changed, nothing new named |
| a95aba9 | minor | Settings review: the toast's opacity, sound and channel, a question before Comparison's Defaults, and one tab less | adds default key(s) opacity, soundChannel, soundFile |
| 0dfa0a4 | none | DRW-30: track the files still in the 1000-1500 line band | touches only paths .pkgmeta ignores |
| 23b6add | patch | DRW-30: move the Drops table's action buttons out of modules/WindowGroup.lua | player files changed, nothing new named |
| 2de36c6 | patch | DRW-30: move WoW Forever's sample lists out of modules/TestData.lua | player files changed, nothing new named |
| c420990 | patch | CCN:modules/TestData.lua:TD.History: split the History sample's builder | player files changed, nothing new named |
| 7040650 | none | DRW-28: five stale versions and counts in the docs | touches only paths .pkgmeta ignores |
| d636a6a | none | DRW-27: the documentation map names the pre-release record store | touches only paths .pkgmeta ignores |
| 36ad76c | patch | DRW-29: the README no longer says auto-ask sends whispers without a click | player files changed, nothing new named |
| 305a314 | patch | DEAD:modules/CompactGroup.lua:MonoString: stop publishing three unused names | player files changed, nothing new named |
| ece5749 | patch | DEAD:core/TextParse.lua:StatLine: remove four readers nothing calls | player files changed, nothing new named |
| cf8dd61 | patch | Message templates follow the save box | player files changed, nothing new named |
| b2aeb6d | patch | Re-vendor LibKa0s v1.151.0 (the save box) | reads as a fix, re-vendor or wording change |
| 53d6f1e | none | Pre-release: the owner's answers of 2026-12-31 | touches only paths .pkgmeta ignores |
| 016c969 | none | Record release checklist 2026-12-31 | touches only paths .pkgmeta ignores |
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

This chain's words, from the version step earlier today; the de-AI pass ran there. Nothing a player sees changed since, and the owner
has not changed them.

- Added a Tradeable quest items kind, on by default: quest items that aren't soulbound now show as Quest item, and on WoW Forever a Darkmoon card shows as Darkmoon card<br>- Added When items drop to the Insights tab, a chart of your history's drops by day of the week and hour<br>- History now keeps 90 days by default, up from 30. If yours was set to 30 days it moves to 90 too; any other choice stays as it was<br>- Added the toast's opacity, sound and sound channel under Settings › Alerts › Toast, and Tool window scale under Settings › General › Window for the skin picker, simulator and debug windows<br>- Changed the settings pages: tooltips now give each setting's default, several labels are renamed (Close after is now Auto-close delay), and Defaults on the Comparison page asks before it discards your stat weights

Perf sentence: none. `perf` ran in the 2.3.0 battery (82 of 82 budgets within).
