# 02 Findings: Ka0s Drop Watcher settings (2026-12-30)

Counts: 3 missing controls, 1 misplaced row, 8 groups of wording. Nothing here stops a release.

## Coverage now

Every window, card, icon and message the addon draws can be turned off or shaped by a setting, or takes its look from the skin. The gaps are the toast's opacity and sound, and a missing warning on one Defaults button.

## Missing (SC)

- **SC-1, toast opacity.** Master opacity reaches the window and what is docked to it (`modules/Window.lua:308`), not the toast (`modules/Toast.lua:560`). The library offers it (`d.alpha`, `SetAlpha`). D-2.
- **SC-2, toast sound.** *Play a sound* is on or off. The sound is the game's epic loot toast on the Master channel (`modules/Toast.lua:105`). The library takes a file and a channel (`d.soundFile`, `d.channel`). D-3.
- **SC-3, no question before Comparison's Defaults.** One click on that page's Defaults button clears every spec's stat weights and unwanted types (`settings/Pages.lua:85`). options-ui-§13 asks for a confirmation when Defaults reaches data a player built entry by entry. D-4.
- **SC-4, no `## Fixed by design` list.** `docs/settings-panel.md` has none, so nothing records what is fixed on purpose. D-5.

## Misplaced (SL)

- **SL-1, the Chat tab.** *Announce load-time indexing in chat* stands alone on its own General tab, declared at `settings/SchemaRows.lua:836`, after *Window*. Search Master and TradeCraft keep the same row at the end of *Master controls*, through the composer's `extra` slot (options-ui-§16). D-1.

*Simulator* also holds one row. The earlier rework accepted that, and D-1 brings General back to the shape it was accepted in.

## Badly worded (SR)

- **SR-1, defaults not stated.** About 150 host-worded rows on Retail and about 105 on WoW Forever, the drawn tables included, do not say their default. The library works the sentence out when a row carries `defaultAfter` (`libs/LibKa0s/OptionsDefaultLine.lua:12`). D-6.
- **SR-2, the reset question.** `settings/Schema.lua:370` says "Everything you have configured in it is discarded" and leaves out "or added", which options-ui-§12 fixes word for word. Weights, item lists and templates are things a player adds. D-7.
- **SR-3, Drops.** *Keep the panel open after the last roll (seconds, 0 = at once)* is 62 characters, over the limit of 40. *Close after (seconds)* is not in the glossary's form. D-8.
- **SR-4, Window > Columns.** *Mark a trade window ending within (seconds)* is 43 characters, and its tooltip does not say that a chat line is printed too (`modules/TradeTimer.lua:171`). `docs/settings-panel.md` and a comment at `settings/SchemaRows.lua:537` also say it does nothing else. D-9.
- **SR-5, Messages.** *Delay (seconds)* and *Least gain (item levels)* do not name their thing. The *Ask for transmog* template does nothing until *Offer transmog asks* is on, and does not say so. D-10.
- **SR-6, Alerts > Toast.** *Duration (seconds)*, *Scale (%)*, *Toasts at once*, *Stack direction* and *Least gain (item levels)* each have a glossary form. D-11.
- **SR-7, Alerts > Upgrade glow.** *Off-spec line length (px, 0 = automatic)* is 40 characters and *Main spec line length (px, 0 = automatic)* is 41, over the limit. *Frequency* is a word the glossary rules out. The knobs do not say they need their glow on (the earlier DW-SR-1). The two glow switches do not say that only drops with a Yes or Likely trade estimate glow (`modules/Glow.lua:57`). The sparkle frequency starts at 0.125, which its 0.05 steps cannot reach again (`settings/SchemaRows.lua:644`). D-12.
- **SR-8, page Defaults and pointers.** The five page Defaults tooltips do not follow the glossary's pattern. Two texts say "Settings > Page > Tab" (`modules/AutoAsk.lua:275`, `modules/WindowFooter.lua:119`) where the form is "Page > Tab". D-13.

## Upstream items

None.

## Side findings

- `docs/settings-panel.md:113` says the Simulator tab is alone because General holds nothing else drawn from the schema. That stopped being true when the Chat tab came in; it is true again after D-1.

## Taste notes

- *Icon zoom* crops the icon's edges. KickCD calls the same thing *Icon crop (%)*. The two could share a name one day.
- The column names Me, Them and Ilvl are short because the table's headers are.
- Master scale and Master opacity use the library's words, "the whole addon's display", though the toast is not reached. D-2 closes the opacity half and *Toast scale* covers the other.

## For another part

- Documentation: the documentation map's missing pre-release records folder is DRW-27, already asked by the audit.
- Seeds, test data and performance: nothing found.

## Carried forward

- Issue #24 (a card layout of your own) stays open on its own. *Card style* covers what players use today, and nothing is asked here.
- The item lists are left out of the Drops page's Defaults, and both the tooltip and the docs say so. Ruled earlier, not reopened.
- *Use class color* sits below its swatch on Upgrade glow. It is a documented deviation, not reopened.
- *Item level* and *Tracking* keep their names, and the seven pages stay, as the earlier rework ruled.
