# DropWatcher: owed before the release, 2026-12-31

## The owner, in game

- **B7, the load check on each client.** REL-LOAD-1 (`docs/smoke-tests.md:5560`): log in and `/reload` with this build on Retail
  and on WoW Forever. The recorded passes are from 2026-12-25, before 2.2.0.
- **B8, seven checks new since 2.2.0, each with a blank Result:**
  - STATE-13 (`docs/smoke-tests.md:644`): the sample quest item reads Quest item on Retail, Darkmoon card on WoW Forever
  - COLL-12 (`docs/smoke-tests.md:2566`): the Darkmoon card sample, old History entries, Retail cards
  - COLL-13 (`docs/smoke-tests.md:2574`): WoW Forever: a tradeable quest item locked to classes
  - SKIN-56 (`docs/smoke-tests.md:4624`): the detail card chips beside the Farm Session boxes
  - FADE-15 (`docs/smoke-tests.md:5214`): Tool window scale names this addon's windows
  - RV143-1 (`docs/smoke-tests.md:5263`): the Insights cards beside the Farm Session boxes
  - RV145-1 (`docs/smoke-tests.md:5274`): the Insights bars reach close to names and numbers
- **B11, a perf capture that hovers item icons.** The item tooltip now adds a Kind row for tradeable quest items and crafting
  reagents (`modules/CollectCells.lua:372`, run from `modules/WindowGroup.lua:478`). Record it with
  `/dev-copilot:wow-perf-analysis`. The owner may waive this one, with a reason: it is one more row on a tooltip that shows when
  you hover an icon in this addon's own window.

Run these after the accepted changes are built, or the changes may ask for some of them again.

## The owner, a decision

### Blocks the release on its own (7)

- `DEBUG:unsafe:modules/LootFeed.lua:add` (`modules/LootFeed.lua:313`): Should Drop Watcher stop preparing debug text while debug logging is off? Recommendation: Yes: the standard rules this out, and the lines do not change.
- `DEBUG:missing:modules/Window.lua:UpdateVisibility` (`modules/Window.lua:859`): Should the debug log say when the window or the Rolls panel is shown or hidden, and why? Recommendation: Yes: "my window vanished" cannot be answered from the log today.
- `DEBUG:missing:modules/Window.lua:maybeAutoOpen` (`modules/Window.lua:995`): Should the debug log say why a drop did not open the window? Recommendation: Yes: it answers "the window did not open" with one line.
- `DEBUG:missing:modules/Pending.lua:linger` (`modules/Pending.lua:88`): Should the debug log name the item in a group roll and say how the roll ended? Recommendation: Yes: a roll that ends with nobody getting the item cannot be explained today.
- `DEBUG:missing:modules/History.lua:Clear` (`modules/History.lua:832`): Should Purge history leave a line in the debug log? Recommendation: Yes: it is the largest deletion the addon does.
- `DEBUG:missing:core/DropWatcher.lua:OnInitialize` (`core/DropWatcher.lua:779`): Should deleting a profile leave a line in the debug log? Recommendation: Yes: it completes a set that is already there.
- `CCN:modules/TestData.lua:TD.History` (`modules/TestData.lua:1252`): Shall the function that builds test mode's sample History be split, so that it passes the release's complexity limit? Recommendation: Yes: it moves code without changing it, and the existing History tests cover it. If you also accept DRW-30, do it with that split of the same file.

### Changes files, so it holds the release until answered (36)

- `DRW-27` (`docs/ARCHITECTURE.md:307`): Shall the documentation map in docs/ARCHITECTURE.md name the pre-release records folder, which it leaves out today (05_EXECUTION_PLAN.md row 1.2, documentation-§3, Low)? Recommendation: Yes: a wording fix in one paragraph.
- `DRW-28` (`docs/ARCHITECTURE.md:14`): Shall five stale lines in the docs be corrected: three that name LibKa0s v1.145.0 (it is v1.150.0), one test kit revision and one budget count (05_EXECUTION_PLAN.md row 1.3, documentation-§7 and documentation-§3, Low)? Recommendation: Yes.
- `DRW-29` (`README.md:15`): Shall the README stop saying that turning on auto-ask sends whispers without a click (05_EXECUTION_PLAN.md row 1.1, documentation-§1, Low)? Recommendation: Yes: since 2026-12-08 auto-ask only shows a prompt, and the README's own FAQ already says every whisper is a click.
- `DRW-30` (`docs/automated-tests/RESULTS.md:241`): Twelve files between 1000 and 1500 lines have been waved through three or more releases, which the standard does not allow: shall the two that passed their own 1250-line mark be split, and the other ten recorded as a tracked deviation (05_EXECUTION_PLAN.md rows 2.1 and 2.2, automated-tests-§4, Low)? Recommendation: Yes. If you want no code moved before this release, track all twelve instead; that meets the rule too.
- `SETTINGS:move:general/Chat` (`settings/SchemaRows.lua:836`): Should the indexing notice move from its own Chat tab to the end of General > Master controls? Recommendation: Yes: one less tab, and the same place in every addon.
- `SETTINGS:gap:modules/Toast.lua:opacity` (`modules/Toast.lua:560`): Should the upgrade toast get an opacity setting? Recommendation: Yes: the toast appears over play, and the window already has this.
- `SETTINGS:gap:modules/Toast.lua:sound` (`modules/Toast.lua:105`): Should you be able to pick the toast's sound and its volume channel? Recommendation: Yes: today the only way to change or quiet the sound is to turn it off.
- `SETTINGS:gap:settings/Pages.lua:comparison-defaults` (`settings/Pages.lua:85`): Should the Defaults button on the Comparison page ask before it clears your stat weights? Recommendation: Yes: typed weights cannot be brought back, and the standard asks for this question.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (`docs/settings-panel.md:1`): Do you agree with the list of things that stay fixed on purpose, and should it go into the settings doc? Recommendation: Yes: documentation only.
- `SETTINGS:words:all/defaults` (`libs/LibKa0s/OptionsDefaultLine.lua:12`): Should every setting's tooltip say its default value? Recommendation: Yes: tooltip text only.
- `SETTINGS:words:general/Master controls` (`settings/Schema.lua:370`): Should the Reset all settings question warn that things you added are discarded too? Recommendation: Yes: it is the wording every Ka0s addon must use.
- `SETTINGS:words:feed/Rolls` (`settings/SchemaRows.lua:292`): Rename two delay settings on the Drops page? Recommendation: Yes: names only.
- `SETTINGS:words:window/Columns` (`modules/TradeTimer.lua:171`): Rename the trade window warning, and say that it also prints a chat line? Recommendation: Yes: the chat line is a surprise today.
- `SETTINGS:words:messages/Auto-ask` (`settings/SchemaRows.lua:472`): Reword two auto-ask settings and one template tooltip on the Messages page? Recommendation: Yes: names and tooltip text only.
- `SETTINGS:words:alerts/Toast` (`settings/SchemaRows.lua:566`): Rename five toast settings to the names the other Ka0s addons use? Recommendation: Yes: names only.
- `SETTINGS:words:alerts/Upgrade glow` (`settings/SchemaRows.lua:644`): Reword the Upgrade glow settings, and make the sparkle speed slider finer? Recommendation: Yes: nothing on the page explains today why some upgrades do not glow.
- `SETTINGS:words:all/page-defaults` (`settings/Pages.lua:43`): Should the tooltips of the pages' Defaults buttons follow the shared pattern, and two pointers drop "Settings >"? Recommendation: Yes: text only, the same form in every Ka0s addon.
- `SEED:retail:shipped:enum:ITEM_CLASS:TRADEGOODS` (`core/Constants.lua:255`): Retail's data calls item class 7 "Tradeskill" where Drop Watcher's fallback calls it "Tradegoods": may the row stay as it is? Recommendation: Keep: the number, 7, is the same on both clients, and only the display name differs (Forever's 1.60.1.70938 data says Trade Goods). None of Drop Watcher's own code reads this row today. The name was already Tradeskill on 12.1.5, so nothing moved. It resembles the kept Forever ruling for Companion Pets, which the build names Pet.
- `DEBUG:missing:diagnostics:pending` (`modules/Diagnostics.lua:521`): Should the diagnostics report list the group rolls and master-loot items that are still open? Recommendation: Yes: a player can then send the report while the roll is still up.
- `DEBUG:missing:core/DropWatcher.lua:PressAsk` (`core/DropWatcher.lua:204`): Should presses that Drop Watcher refuses in chat also be written to the debug log? Recommendation: Yes: a copied log then holds the reason, without the chat window.
- `DEBUG:missing:modules/Pending.lua:OnStartRoll` (`modules/Pending.lua:348`): Should the debug log say when your roll popup was not matched to a roll in the list? Recommendation: Yes: it explains a roll that is missing from Rolling now.
- `DEBUG:missing:modules/AutoAsk.lua:Consider` (`modules/AutoAsk.lua:175`): Should the debug log say why Auto-ask skipped a drop that was good enough to ask for? Recommendation: Yes: it fires at most once per drop.
- `DEBUG:missing:modules/TradeTimer.lua:sweep` (`modules/TradeTimer.lua:182`): Should the debug log say when the time to trade one of your drops runs out? Recommendation: Yes: once per drop at most.
- `DEBUG:missing:modules/LootFeed.lua:add:trim` (`modules/LootFeed.lua:309`): Should the debug log say when the drop list is full and the oldest drops start to leave it? Recommendation: Yes: it is the only way a drop leaves the list without a reason in the log.
- `DEBUG:missing:modules/HistoryRetention.lua:LoginPrune` (`modules/HistoryRetention.lua:218`): Should the debug log say when the history clean-up at login is waiting for combat to end? Recommendation: Yes: once per login at most.
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (`core/SkinSetup.lua:600`): Should the debug log say when the first-run skin picker is waiting for combat to end? Recommendation: Yes: small, and once per hold.
- `DEBUG:noise:modules/Pending.lua:update` (`modules/Pending.lua:240`): Should the debug log stop writing one line for every member who rolls or passes? Recommendation: Yes: the repeated line carries no detail.
- `DEBUG:noise:core/DropWatcher.lua:OnSharedFeatureEvent` (`core/DropWatcher.lua:74`): Should a repeated internal error be written to the debug log once, not every time? Recommendation: Yes: the log stays readable when something is broken.
- `SIM:2026-12-09:C-1` (`docs/test-sim/2026-12-30/03_FIX_LIST.md:42`): Can you give an item id, seen in game, for each item kind the simulator and test mode have no real sample of? Recommendation: Leave it for this release: it needs you in the game, and nothing is wrong without it.
- `DEAD:core/TextParse.lua:StatLine` (`core/TextParse.lua:138`): Shall four readers that nothing in the shipped addon calls any more be removed: TextParse.StatLine, UpgradeLine and ClassSet, and Compat.LootHistoryEncounter? Recommendation: Yes: docs/testing.md says a member with no shipped caller is removed.
- `DEAD:core/Constants.lua:SLOT_KIND` (`core/Constants.lua:439`): Shall four tables in core/Constants.lua that only the tests and the seed check read be removed: SLOT_KIND, UNIVERSAL_EQUIPLOC, WEAPON_SUBCLASS and MISC_SUBCLASS? Recommendation: Leave it for this release: both clients' seeds were checked today with these tables in, and removing them means checking again. They do no harm.
- `DEAD:modules/CompactGroup.lua:MonoString` (`modules/CompactGroup.lua:218`): Shall three names that nothing reads, not even a test, stop being published: CompactGroup.MonoString, TipMarks.Byte and PageEditors.SIT_RULE_COLUMN? Recommendation: Yes: three lines, no change in game.
- `DOCS:modules/InsightsStats.lua:PACKED` (`modules/InsightsStats.lua:137`): Shall two code comments that ended up above the wrong function be moved back above the one they describe? Recommendation: Yes.
- `README:the filter bar and search box` (`README.md:73 (code: modules/WindowFilterBar.lua:102)`): Should the README say that you can search and filter the Drops and History tabs? Recommendation: Yes: it is on screen all the time, and only the Version History mentions the search box today.
- `README:the message wording` (`README.md:89 (code: settings/SchemaRows.lua:454 and :483)`): Should the README say that you can change the whispers Drop Watcher sends? Recommendation: Yes: people care what gets sent in their name.
- `README:Tool window scale` (`README.md:63 (code: settings/Panel.lua:92)`): Should the README mention the Tool window scale setting, which is new since 2.2.0? Recommendation: Yes: one short sentence, and Usage stays within its word limits.

### Also for the owner

- The version: confirm 2.3.0 (`03_VERSION.md`).
- W1: 22 older smoke checks still open (`01_CHECKLIST.md`).
- W2: eight open enhancements: #29, #24, #6, #5, #4, #3, #2, #1. #29 (watch every drop above the minimum quality) was filed on
  2026-12-30 and is untriaged. If it is to be in this release, it changes the notes.
- W3: the screenshots do not show the heatmap or the quest item kind.
- W5 to W7: closed by answering the seed, DRW and `DEBUG:` questions above.

## A command

- `/dev-copilot:wow-pre-release DropWatcher`, after the answers. It builds the accepted code changes (the TD.History split among them), the
  settings, debug and docs items, then runs the 2.3.0 battery (B4, B15) and this checklist again.
- B13, not asked by any step: `docs/debug.md:101` still says an automatic ask is sent; it is only prompted
  (`modules/AutoAsk.lua:253`). Fix: `/dev-copilot:sync-docs`, which that run includes.
- B16: `README.md:15`, `:63`, `:73` and `:89`, as answered. Fix: `/dev-copilot:wow-readme apply`, also part of that run.
- W3: `/dev-copilot:wow-screenshot-showcase`, if the owner wants new screenshots.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
