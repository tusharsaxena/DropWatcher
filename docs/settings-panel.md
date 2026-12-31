# Settings panel — Ka0s Drop Watcher

Built on LibKa0s-Options from the descriptor in `settings/OptionsSetup.lua`. The category registers
eagerly at `OnEnable`; each page's body builds on its first show (options-ui-§1/§5).

Every page after the landing page draws a tab strip, one tab per `group` of the rows whose `page` is
its key (`Settings.RowsForPage`, the descriptor's `rowsForPage`), in declaration order
(options-ui-§13). Each page's Defaults button resets that page's rows and no other page's; on
General it is the global reset instead. A row with nothing to do is drawn dimmed (its `disabledIf`
predicate, `settings/SchemaRows.lua`) and keeps its value. A row that belongs to a value a dropdown
picks is hidden while the dropdown picks another (`shownWhen`, options-ui-§22), and keeps its value too.
A switch with dependent knobs sits alone on its line (`solo`) and its knobs pair under it (feedback-24).

| Page | Covers |
|---|---|
| Ka0s Drop Watcher (landing) | The logo, the TOC notes line and the slash command list, drawn by the library's `BuildLandingPage` |
| General | `Master controls`, `Simulator`, `Window`, `Skin`, `Keybindings` |
| Drops (key `feed`) | `Situations`, `Quality`, `Items`, `Item lists`, `Retention`, `Rolls` |
| Comparison | `Scoring` (with `Role` last on WoW Forever), `Weights`, `Unwanted types` |
| Messages | `Sending`, `Auto-ask`, `Templates` |
| Window | `Layout`, `Columns`, `Starting view`, `Icons` |
| Alerts | `Toast`, `Upgrade glow` |
| Profiles | AceDBOptions: switch, copy, reset and delete profiles |

Until feedback-24 the pages were General (Master controls, When to show, Simulation), Feed (Quality,
Filters), Comparison, Trade (Rules, Timers), Messages (Templates first) and Window (Columns, Layout,
Toast, Upgrade glow, Icons). The regroup moved rows between pages and tabs and renamed some labels;
no stored path changed, so it needed no migration. It did move what each page's Defaults resets,
and `/dw list` groups rows by page, so its sections follow the new pages.

Item 020 (the 2026-10-24 settings-layout pass) folded the Situations page into Drops as its first
tab, moved and relabeled rows, and reworded tooltips. It too changed no stored path, default, range
or behavior (`tests/test_schema_rows.lua` pins every path and default). Two consequences of the
fold, both the owner's call: Drops' Defaults now also resets the situations table (Auto-open the
window, and every situation's tracking, auto-open, quality and loot rule), and `/dw list`'s
`situations` section is gone, its rows listed under `feed`.

The settings rework of 2026-12-09 (`docs/settings-rework/2026-12-09/`) changed no stored path
either. WoW Forever's `Role` row left its one-line General tab for Comparison › Scoring, beside the
Feral scale it picks between, so the General strip is the same on both clients and `/dw list` shows
`char.role` under `comparison`, no longer `general`. Comparison's Defaults keeps it, as no reset
reached it on General. Drops › Situations took two headings, *Opening and closing* and *Tracking*.
Three subsections stopped restating their tab: *Item kinds* is *Kinds*, *Shown columns* is *Drops
table* and *View* is *Show only*. *Item level* stays under Items: it is the game's own compound term,
which options-ui-§7 lets share the tab's word since v2.129.0. *Clear history* is *Purge history…*, and the compact-run row's
tooltip names the row it depends on.

`settings/Panel.lua` registers General, `settings/Pages.lua` the five after it (Item Search's page
went with Item Search, DropWatcher#19), `settings/Profiles.lua` the last. Window › Icons' Border block is composed by the library
(`settings/ComposedRows.lua`, options-ui-§16), like General's Master controls. Three tabs, two
closing lines, one opening note and one table have no row the flow engine can draw; they are host
tabs, `afterGroup` hooks and a page `chrome` handed to the library's tabbed renderer
(`settings/PageEditors.lua`, over the pure `settings/Editors.lua`; the Comparison page's two are the
verdict library's), and Drops › Retention's History subsection closes with an `afterSubgroup` hook: the
storage readout, then the Purge history… button on a line of its own.

## General → Master controls

Composed by `Helpers.MasterControls` from one declaration (`settings/Panel.lua`), canonical rows in
canonical order (options-ui-§15):

| Left | Right |
|---|---|
| Enable Ka0s Drop Watcher (`enabled`) | General visibility (`visibility`) |
| Master scale (`scale`) | Master opacity (`alpha`) |
| Lock frame (`locked`) | Debug console (`state.debugConsole`, session) |
| Minimap button (`global.minimap.shown`) | Test mode (`state.testMode`, session) |
| Sim mode (`state.sim`, session) | |
| Announce load-time indexing in chat (`announce.indexing`) | |
| Reset position (button) | Reset all settings (button, asks first) |

Every drawn row says its default at the end of its words and before any `Needs <row>.`
(options-ui-§32, D-6 of the settings review of 2026-12-30): `add()` in `settings/SchemaRows.lua` stamps
each row with `defaultAfter`, takes the tail from the row's `needs`, and the library reads the value from
the row's own `default` at the hover, so no tooltip types it. `defaultText` is for the few it cannot say
itself: a message (quoted), a word drawn at 0, a number finer than two decimals. The Situations table
draws its own cells, so `tipOf` (`settings/PageEditors.lua`) asks the library for the sentence.

Every row writes through the one seam (`NS.SchemaRuntime.Set`), and its reaction is the same one
the CLI, the launcher and the host verbs trigger (`Settings.REACTIONS` in `settings/Schema.lua`).
The header's Defaults button and Reset all settings both open the confirmation popup; the global
reset is a profile reset and never touches the minimap button (options-ui-§12, launcher-§3).
Comparison's Defaults asks first too (`DROPWATCHER_RESET_COMPARISON`, `settings/Pages.lua`; D-4 of the
settings review of 2026-12-30): its weights and unwanted types are typed by the player for each spec.
The other pages' Defaults act at once.
Every confirmation a page opens refuses in combat through the library's `O.RefuseInCombat`, on the
press and again on Yes (options-ui-§2, LibKa0s v1.130.0): Reset all settings, Comparison's Defaults,
Purge history… and Keep history for's shorter-window question print the library's gray notice once per combat and do
nothing (`Settings.RefusedInCombat`, `settings/Schema.lua`). `/dw resetall` opens the same reset
question as the slash surface, and its Yes keeps the addon's own rule: no refusal.

Sim mode (R6-SIM, LibKa0s OptionsCompose minor 19) is the library's row, drawn from the launcher's own
pair, `NS.IsSimMode` and `NS.ToggleSim` (`core/DropWatcher.lua`). Its get is the owner's round 7
rule (R7-SIM): ticked while the Simulation panel is shown or a simulation runs, unticked when neither.
Its set does what `/dw sim` does, so ticking it prints the sim's status and opens the Simulation panel,
where the player picks a scenario, and the box stays ticked. Unticking it stops a running sim and
closes the panel. Nothing is stored and a reload ends the sim. The box follows the live state:
`modules/Sim.lua`'s listener calls `RefreshScalars`, so a sim started or stopped from the slash verb,
the panel, the launcher or its own end shows on an open page at once, and so do the panel's own
`OnShow` and `OnHide` (hooked once the library builds the frame), so opening or closing the panel by
any route, its close button and Escape included, re-reads the box. Reset all settings
writes the row's default, which stops a running sim and never starts one. The sim and test mode
already refuse each other (`core/DropWatcher.lua`, `modules/Sim.lua`), so the boxes need no rule of
their own.

**Announce load-time indexing in chat** (LN-AD-DropWatcher, the owner's request of 2026-12-23; on by
default) is the host's own row after the canonical ones, through the composer's `extra` slot
(options-ui-§16), where Ka0s Search Master and TradeCraft have it. It had a one-row Chat tab of its own
until the settings review of 2026-12-30 (`docs/settings/2026-12-30/`, D-1); its path did not move. The
indexing a load runs prints one end line with its time (`Indexing done: drop feed 0.42 s (12 steps)`)
under the `[DW]` prefix, and no start line. Drop Watcher's one such job is the reload's feed restore
(`modules/FeedRestore.lua`, its stepper's `announce = "feedRestore"`), through LibKa0s-Stepper-1.0's
announcer, which `FR.HostAnnounce` registers at OnEnable with no shared job (this addon runs no
ForeverDB load and no recipe index). The switch is read at each announcement (`FR.AnnounceEnabled`,
which is also off while stood down, perf-held or in test mode), so it carries no reaction.

The launcher's right-click menu mirrors five of these: Enabled, Locked, Test mode, Sim mode and Show
window (launcher-§2). Lock frame has a third surface in the window itself: the title bar's lock
button (RX-08; at its top right, left of the layout toggle, since RX-14), which toggles `locked`
through the same seam. Show window also has a key binding (launcher-§6): Options → Keybindings →
Ka0s Drop Watcher → Toggle drop feed, or General → Keybindings in this addon's settings, with no
default key, on the same handler as the menu entry and `/dw toggle` (`NS.ToggleWindow`, through the
`DropWatcherToggleWindow` button in `core/LauncherSetup.lua`). The header's Defaults is the global
reset, so its tooltip is the very text Reset all settings carries, read from the library
(`O.ResetAllTooltip`, options-ui-§12; item 020 retired the addon's own "Reset every … setting"
lead), then `Key bindings are not changed.` (`O.KEYBINDS_UNCHANGED`): no reset reaches a key.

## General → Simulator

One slider (the tab was `Simulation` until feedback-24), `Simulation step delay (seconds)` (`sim.stepDelay`, feedback-2 spec §8, DW-A7;
the unit joined the label, and the tooltip opens `Paces /dw sim:`, in item 020): the
seconds the simulator waits between steps as it plays, 0.5
to 10 in steps of 0.5, 1 by default (2 until the owner's 2026-10-23 simulator feedback). `/dw set sim.stepDelay <n>` reaches it too (the slash parser
clamps a number outside the range to it). A change takes effect from the next step of a running
timeline. It is a one-row tab of its own, the placement options-ui-§13 and §21 allow since v2.129.0.

## General → Window

The library's three fade rows and its Tool window scale (LibKa0s#98 and #167;
`O.FadeRows{ base = "general", toolScale = { windows = {...}, masterScale = true } }`, OptionsWindowTab minor 2),
put in by `settings/Panel.lua` right after the last Simulator row, so the tab sits after Master controls
and Simulator (the schema-drawn tabs) and before Skin and Keybindings (options-ui v2.133.0):
**Fade windows and displays** (`general.fade`, on), **Fade-in duration (s)** (`general.fadeIn`) and
**Fade-out duration (s)** (`general.fadeOut`), each 0 to 1 in 0.05 steps, 0.2 by default, 0 no fade; both
sliders are disabled while the switch is off. `core/WidgetsSetup.lua` registers the profile's `general`
table as this addon's fade config (`W.RegisterFade`), read at every show and hide, so no row carries a
reaction and a profile switch needs nothing. What fades: the main window, the Offer panel, the Edit
message box, the Rolls panel, the roll popup's side cards and the simulator's and test mode's stand-in
popups, and the library's own windows (the debug console, the copy window, the Simulation step panel).
`/dw set general.fadeIn 0.5` reaches each row too.

| Row | Path | Range | What it does |
|---|---|---|---|
| Tool window scale | `general.toolScale` | 0.5 to 2, step 0.05, default 1 | Scales the debug console, copy, simulator, performance and skin picker windows; separate from Master scale. |

The tooltip is the library's, composed from the windows `settings/Panel.lua`'s `TOOL_SCALE` names (LibKa0s#179): "Scales
this addon's debug console, copy, simulator, performance and skin picker windows. Separate from Master scale." A change
resizes the open windows at once, each around its own center (the row's `onChange` is the library's), and
the fade switch does not dim the row.

## General → Skin

The library's own tab (skinning-§3), drawn by `O.AppearanceTab({ owner, get = NS.SkinChoice, set =
NS.WriteSkinChoice })` (`settings/Panel.lua`) as a host tab after Simulator and Window and before Keybindings.
Its key is `Appearance`, the group of the eight `skipRender` rows `skin.source`, `skin.skin`,
`skin.ignorePanel`, `skin.ignoreFonts`, `skin.font`, `skin.texture`, `skin.outline` and
`skin.pickerSeen` (the first-run picker's memory, which the tab does not draw); its label is
**Skin**. Its body is the library's (LibKa0s v1.84.0): **Skin source** (*Ka0s skins*, or
*EllesmereUI*, disabled with the failing conditions listed while EllesmereUI cannot skin this addon),
**Look** (the note first, then the nine skins three to a line with their swatches), **Font and
texture** (a **Font** and a **Texture** picker, each listing *Skin's default* first and every row
drawn in its face or with its bar; under them **Reset font** and **Reset texture**; under those the
**Font outline**, *HUD text only* by default, *All text* or *Off*, `skin.outline`, grayed while
Ignore fonts is on), the Scope (**Ignore
settings panel**, on for a new profile, and **Ignore fonts**) and, under **Other Ka0s addons**,
**Copy to every Ka0s addon…**, which carries the outline too. Picking another skin gives the Font and
Texture overrides back to that skin's default. The window, the cards and the toast are window text, so
*HUD text only* takes their outline. A pick calls `Skin:SetChoice`
first (the live repaint, no reload), then writes through the seam, so `/dw get|set skin.*` reaches the
same values and every reset puts them back on Ka0s Default. Leaving EllesmereUI after it painted this
session asks for a reload (the library's popup). In combat the tab refuses every change. Without the
library there is no tab.

**The first-run skin picker** (LibKa0s OptionsSkinPicker, the rollout's O3): a small window titled **Choose a
skin**, with **Ka0s Drop Watcher** on its own line above a dropdown of the skins, each row three swatches and the skin's name in its own face (the window widens
so the name is never cut off; LibKa0s v1.81.0, OptionsSkinPicker minor 2), an eye, a gear, and **Apply** (with **Apply
to all Ka0s addons** while another Ka0s addon that uses skins is loaded). `NS.MaybeShowSkinPicker`
(`core/SkinSetup.lua`) shows it while the profile's `skin.pickerSeen` is false: two seconds after
login, at a stand-up when the session started stood down, and after every profile switch, copy or
reset. Never while the addon stands down (disabled, or a perf capture), and a start in combat waits
for combat's end. A pick previews; **Apply** saves; the close control and Escape put the stored skin
back and save nothing. With the window hidden, the picker turns test mode on as it shows, so the skin
shows on this addon's own frames; the eye turns test mode off and on (lit while on), and every close
puts test mode and the window back as they were when the picker opened (a window already shown is
left alone); the gear saves the pending pick and opens this tab. Any close the player makes sets
`skin.pickerSeen`; a stand-down or a profile event takes it down without setting it. One picker is up
at a time across Ka0s addons; the others wait in the library's queue. `/dw skin` opens the same picker
whatever `skin.pickerSeen` says.

**The pages' own widgets wear the skin too** (DW-04): every AceGUI widget `settings/PageEditors.lua`
acquires goes through `acquire()`, which paints it for this owner (`NS.SkinPaintAce`, restored stock
on release); the Situations table's session-held check boxes and dropdowns repaint on a skin switch,
and the Profiles page paints the tree AceConfigDialog draws (`NS.SkinPaintAceTree`). Nothing in the
panel is painted while **Ignore settings panel** is on.

## General → Keybindings

The General page's last tab (options-ui-§20), drawn by LibKa0s's `O.KeybindingsTab` over
`NS.BINDINGS` (`core/LauncherSetup.lua`) as a host tab with no `before` (`settings/Panel.lua`). It
edits the same store as Options → Keybindings → Ka0s Drop Watcher, so a key set in either shows in
the other. The library's intro line, then one row, `Toggle drop feed` (tooltip `Shows or hides the
drop feed.`), with one key button and Clear (OptionsKeybinds minor 4). The button binds the first key
and shows it; when the game's page holds a second key for the action it reads `<key> +1`, and its
tooltip names every key and says where the others were set. Clear removes every key. Then which
binding set the key is saved to, and the outcome of the last change. Keys are saved by the game,
never in the profile: Defaults, Reset all settings and `/dw set` never touch them. In combat the tab refuses every change.

## Drops → Situations

Everything set per situation, on the Drops page's first tab (General › When to show and Trade ›
Rules until feedback-24; a page of its own from feedback-24 until item 020). Two subsections since
the settings rework of 2026-12-09 (options-ui-§7: two subjects on one tab). **Opening and closing:**
the master `autoOpen` row (Auto-open the window); on the line beneath it (`startsLine`), Auto-close the window
(`window.autoClose.enabled`) and Auto-close delay (seconds) (`window.autoClose.seconds`, a 5 to 120
slider), both dimmed while Auto-open the window is off and the seconds while Auto-close is off too,
each tooltip ending "Needs <row>." (options-ui-§21, rolls UX design §3.6, RX-10). **Loot
specialization** (Retail only, issue #7, DW-7; not registered on WoW Forever): Loot specialization
reminder (`lootSpecReminder`, off by default), which says so in chat on entering a run when the loot
specialization is set to a spec other than the one you play (`modules/LootSpec.lua`). **Tracking:** the
per-situation settings as one table (feedback-8 spec §0, DW-H0), a line per situation in
`K.SITUATIONS` order (design spec §6.1):

| Situation | Track | Auto-open | Quality | Loot rule |
|---|---|---|---|---|
| the situation's name (`WindowFooter.SituationLabel`) | checkbox, `situations.<key>.track` | checkbox, `situations.<key>.autoOpen` | dropdown, `situations.<key>.quality` (`Use global` or a mode of its own) | dropdown, `trade.rules.<key>` (Personal, Group or Legacy loot, design spec §7.2) |

It takes the look of Ka0s Loot History's Price sources table, without its drag handle, reorder list
and status column: gold, left-aligned column headers (`GameFontNormalSmall`) in a band above
fixed-height lines, every second line faintly striped, the cells' text in `GameFontHighlightSmall`,
the panel's own CheckBox and Dropdown widgets. The columns sit at fixed offsets, 8, 128, 188, 262
and 424, with both dropdowns 150 wide, so the table ends at 574, clear of the panel's scroll gutter
in every skin (DW-02, owner ruling D-18; it ended at 610 before, cutting Loot rule off). An
untracked situation's `Auto-open`, `Quality` and `Loot rule` are dimmed and its name grays; every
situation's `Auto-open` is dimmed while the master row is off. On WoW Forever the Open world group
line starts with Track and Auto-open both checked (RX-01, rolls UX ruling 7); on Retail both start
unchecked. Each cell dims exactly when its schema row's `disabledIf` says so
(`Editors.SituationRows`), so the rule has one home. Hovering a cell shows its row's label and
tooltip; hovering a name shows the situation.

The four per-situation rows stay schema rows (paths, defaults, checks, tooltips), marked
`skipRender` under the one subsection *Tracking* (the library draws a heading for a `skipRender`
row too, so the table sits under it; not *Rules*, which on Retail reads as the Loot rule column and
names nothing on WoW Forever), so `/dw get|set`, the Drops page's Defaults, profiles and their announce
reach them unchanged. The table is the Situations tab's `afterGroup` hook
(`Settings.PageEditors.SituationTable`), writes through `NS.SchemaRuntime.Set` and repaints every
value and state on each render and after every write (a toggle, the master row, Defaults, a profile
switch). Its host frame and slots are built once per session and re-hosted on a fresh placeholder
on each render. The placeholder's `OnRelease` parks it (`ParkSituationTable`), hidden on the panel,
whenever AceGUI takes the placeholder back (options-ui-§19); the Drops page's renderer
(`beforeClear` in `settings/Pages.lua`, and its `rerender`) also parks it before `ClearScroll` as
belt-and-braces. Until DW-H0 the tab drew one block per situation,
since LibKa0s has no grid composer for mixed controls;
[LibKa0s#50](https://github.com/tusharsaxena/LibKa0s/issues/50) was rejected at one consumer; the table stays the tab's own editor.

## Drops → Quality, Items, Retention and Rolls

The page key stays `feed` (a page key is no stored path, but it names the page's section in
`/dw list`, which holds the situation rows too since item 020). What the addon lists at all, and how
long it keeps it. Its Defaults resets every tab, Situations included, except Item lists, whose two
lists it keeps (plan #13, Q9).

**Quality:** `Minimum quality` (`feed.quality.mode`) beside `Always show upgrades for me`, then the
value each picked mode uses: `Fixed minimum` while the feed's mode or any situation's own Quality is
the fixed mode, `Quality floor` (`Floor` until feedback-24) while either is a matching mode. Both
are drawn when the two differ, and a value nothing picks is hidden (LibKa0s#67, options-ui-§22). A
situation's selector is a `skipRender` row the library does not watch: the Situations tab's change
shows on coming back here, and a `/dw set` on one with this tab open shows on the next render. Then
the closing line `In force now: Quality: Rare+` (`Uncommon+` at WoW Forever's default, RX-01): the
filter bar's label for where you stand, naming the situation when its own setting overrides the
feed's mode. It repaints with every write. Under it, a line points at the Situations tab's Quality
column, where a situation sets its own.

**Items:** two subsections. **Kinds** (*Item kinds* until the settings rework of 2026-12-09): one switch per watched kind, two to a line in
`C.CATEGORIES`' order: Equipment | Tier tokens, Mounts | Battle pets, Toys | Recipes and patterns,
Cosmetics (off by default) | Lockboxes (on), Containers (on: bags, and on WoW Forever quivers and
ammo pouches; RX-15) | Crafting reagents (on: the Trade Goods class, DW-RG1), and Tradeable quest
items (on: quest items that do not bind, read as Quest item or Darkmoon card, DW-26A) | Everything else that is rolled on (off by default,
the catch-all for an item of no kind a group rolls on, RX-04): twelve switches, a section's ceiling
(options-ui-§34) (DW-CAT2, issue #13; they replaced Gear only | Include tier
tokens, schema step 13). A change applies to drops from then on. **Item level:** Minimum item level
alone on its line, then the mode's own value: Absolute minimum in the absolute mode, Levels under my
average in the relative mode, and neither under Off (LibKa0s#67).

**Item lists** (DW-CAT5, issue #13): a host tab (`settings/ListEditors.lua`,
`Settings.ListEditors.ItemListsTab`) keyed by the `feed.whitelist` and `feed.blacklist` rows' group,
so it follows Items in the strip. A secondary strip, **Always watch | Never watch**, picks the list
shown; its selection is `ctx.activeSubTab["Item lists"]`, session state, healed to Always watch
when stale (options-ui-§13). Under it, the list's blurb (each closes with *Applies to drops from now
on. An item can be on one list only: remove it from the other first.*), then one LibKa0s `IdList`
(`kind = "item"`, `columns = 2`, `removeStyle = "icon"`): its add box takes an item ID, a
shift-clicked link or a name the client knows or the candidates hold (both lists' IDs, then the
live feed's items), and each entry is drawn with its icon and name. Its add and Remove call
`NS.ItemLists`, the lists' one writer that `/dw whitelist|blacklist` shares; a refusal (the ID is on
the other list, or already on this one) is raised again as its sentence, so the box keeps the typed
text and says why. The write repaints the scalar widgets only, and IdList redraws this page alone
through `ctx.rebuild`. The page's Defaults keeps both lists (the seam's `resetExempt`; plan #13, Q9),
which its tooltip says: *Restore
every Drops setting on this profile to its default: situations, quality, item kinds and item level, how long drops are kept, and rolls. The item lists are kept.*

**Retention:** two subsections. **History:** Keep history for (7 to 180 days or Never delete,
default 90; account-wide, which its tooltip opens by saying, `Account-wide: shared by every profile.`,
since item 020; a shorter time that would delete groups asks first, and No puts the
previous time back; the Insights tab names this window as the period it covers and its Date
ranges are the shorter ones, issue #12), then the storage readout, the History tab footer's own line
(`12 groups, 240 drops · kept for 90 days`, `NS.HistoryRetention.FooterText` over `NS.History.Stats`, so it
counts test mode's or a simulation's session-only log while one is on and refreshes on `HistoryChanged`),
then **Purge history…** last on a line of its own (options-ui-§21's data-lifetime order, the 2026-12-09 polish
run's GAPS G-24; beside Keep history for through `pairWith` until then; *Clear history* until the settings rework of
2026-12-09: the ellipsis says it asks first, options-ui-§21; feedback-15 spec §3, DW-Q3: an action, not a
setting, so no schema row). The readout and the button are the History subsection's `afterSubgroup` hook,
`Settings.PageEditors.HistoryTail`. The tab is *Retention*, not *History*, because it holds a second lifetime
subject, which options-ui-§21 names so since v2.129.0. Purge history…
asks first, `NS.History.AskClear`, *Purge the drop history on every character? This cannot be
undone.*, and Yes empties the log on every character, or test mode's or a
simulation's session-only log while one is on). Window › Layout's until feedback-24. **Session:**
Clear this session's drops on boss kill (`Clear on boss kill` until item 020). (Show my own loot in Group drops is retired: Drops always lists your own drops,
feedback-5 spec §2; schema step 6 removes the stored value.)

**Rolls** (Forever port design §5.3, DW-FP15; both clients), two subsections since RX-17
(options-ui-§7: two subjects on one tab). **Window, history and popup:** **Show rolls**
(`rolls.show`: the Drops tab's Rolling now section above the boss groups and a rolled drop's Rolls
box on its detail card; off hides both while the store still tracks every roll), **Keep rolls in
history** (`rolls.keep`: a rolled drop's History entry keeps its roll table, which the History card
shows) and **Mark the roll popup** (`rolls.popupMark`: your verdict, and the roll's count line while
it is open, every roll on hover, on a small side card beside the game's own roll popup,
`modules/RollPopup.lua`, DW-FP20), all on by default. A change to the first two repaints the shown
window; a change to the third repaints the marks on the popups shown now. The design (§7) placed
Mark the roll popup under Alerts › Roll popup; it stays here beside Show rolls and Keep rolls, the
plan's placement, as Claude's call (2026-11-13), because it is one of the three roll switches and
the Alerts page holds the toast's rows. The owner can move it at the merge gate. The lines (RX-30):
Show rolls | Keep rolls in history, then Mark the roll popup.

**Panel** (rolls panel design §3.5, RX-17; both clients): **Show the Rolls panel beside the window**
(`rolls.panel.enabled`, on), **Side** (`rolls.panel.side`, a Right / Left dropdown; its tooltip says
it flips when the screen has no room), **Panel
close delay (seconds, 0 = at once)** (`rolls.panel.linger`, a 0 to 60 slider, whole seconds, default 10; RX-21's panel-level
linger: finished rolls stay until every roll is over, then the panel stays that long and closes, a
new roll canceling the count) and **Fold Pass and Waiting in a raid** (`rolls.panel.foldInRaid`, on;
raid mode, a group of more than 5 or a roll of more than 5 players, RX-18, RX-19: each folded line
lists every name on hover and every player on a click). The three sub-rows dim while the panel is
off, each tooltip ending "Needs Show the Rolls panel beside the window." (options-ui-§21). The panel
lists Rolling now's rolls, so all four dim while **Show rolls** is off, the switch's tooltip ending
"Needs Show rolls." (RX-20); turning **Show rolls** off empties the panel at once. A change repaints
the panel. The design named the subsection `Rolls panel`; it is `Panel`, because a subsection never
restates its tab's name (options-ui-§7), and the location strings read `Drops > Rolls > Panel`. To
see the rows act without a group (RX-19): `/dw test` fills the panel with test mode's sample roll
(nine players, so raid mode), `/dw sim start dungeon` then `/dw sim roll` shows the dungeon layout,
and `/dw sim raid` a 40-player roll on six items in raid mode. The lines (RX-30): Show the Rolls
panel beside the window alone on its line (`solo`), then Side | Panel close delay, then Fold Pass
and Waiting in a raid.

## Comparison

The page is LibKa0s-Verdict-1.0's Comparison section since the Item Search split (owner ruling
R10): its six rows (`Settings.Rows`) and its two editors (`Settings.Tabs`, drawn on this addon's
Options instance through its owner proxy, every write through the schema seam). The words are
this addon's locale keys, read through `NS.L`.

**Scoring:** Score with, Sidegrade band, Compare against items in my bags, Protect heirlooms, then
on WoW Forever **Role**, the host's own row (General › Role until the settings rework of 2026-12-09).
It is declared after the library's rows with the library's own Scoring group string, so it joins the
tab last. One dropdown, `Role` (`char.role`, Forever port design §11.4): Automatic, Tank, Healer or
Damage, saved for this character in `db.char.role` through LibKa0s `Role.SetOverride`. Automatic is
`Role.Resolve`'s ladder: the role your group gave you, else your talents. On a Druid the role picks
the Feral Pawn scale (cat for Damage, bear for Tank), so a Feral tank in a group with no assigned
roles picks Tank here. The tooltip ends with what Automatic picks now and where from (`Automatic
now picks Damage: your talents (Feral Combat).`), read on each render of the page, a tab click's
included (the page's `beforeRender` in `settings/Pages.lua`). Neither the page's Defaults (the
seam's `resetExempt`) nor Reset all settings (it is not a profile setting) reaches it;
`/dw set char.role tank` and `/dw reset char.role` do. On WoW Forever the page's Defaults tooltip
ends *Your role is kept.* (options-ui-§14). Retail has no such row: Retail never reads the role. The
Item Search addon draws the same library section without it, so the two addons differ on WoW Forever.

**Weights** and **Unwanted types** edit the two per-spec maps (`comparison.weights`,
`comparison.undesired`). Each opens with a secondary strip of your class's specs (options-ui-§13:
session state in `ctx.activeSubTab`, keyed by the tab, never stored), on your own spec first. On
WoW Forever the strip is your class's talent trees instead, named by the client
(the library's `TalentTreeNames` read, else "Talent tree N") and keyed `"<classFile>:<tree>"`, on your top
tree first (Forever port design §4.3).
Weights draws a slider (-5 to 20, LibKa0s#107; a stored weight beyond that, such as an imported one, stretches its own slider's ends) per stat: the spec's primary stat, Stamina and the four secondaries,
keyed by `GetItemStats`' own stat keys; 0 leaves a stat out. Under the sliders, **Import a Pawn
scale** takes a Pawn scale string (`( Pawn: v1: "name": Key=value, ... )`): Enter replaces the
weights of the spec on screen, the chat says how many came in and which Pawn keys are not scored,
and a string that is not Pawn's writes nothing and says why. Unwanted types (Preferences until feedback-24) draws a checkbox per weapon
type your class's loot comes in, then Shields where a spec carries one; a ticked type is never
called an upgrade for that spec. Every change writes the whole map through the seam, a fresh table
each time.

## Messages

Messages opens on its switches, the template editors last (feedback-24).

**Sending:** the two per-send switches on one line, Ask once | Edit before sending, then Announce
channel | Offer transmog asks (`messages.transmogAsk`; the `Ask for transmog` checkbox until
feedback-24, the label its template's: on, also offer an ask, with the Ask for transmog template, on
a drop that is no gain for you but whose look you have not collected). Item 020 (DRO-L08) set this
order; until then it read Offer transmog asks | Ask once, then Edit before sending | Announce channel. **Auto-ask:** Ask automatically
alone on its line, then its Prompt delay | Gain threshold, live only while it is on, each tooltip ending `Needs Ask
automatically.` (options-ui-§21). Turning Ask automatically
on the first time prints auto-ask's one-time notice; turning it off cancels the asks waiting to go.
Since DW-5 (events-frames-taint-§11) a due auto-ask never whispers by itself: it shows the drop's
toast as a sticky prompt, `Auto-ask: click Ask to whisper`, even with Alerts › Toast off, and the
whisper goes only when the player clicks its Ask; the row's tooltip and the two knobs' say so.

**Templates** (board 08): the token chips (`{player}` … `{mygain}`, each with what it fills in);
clicking one puts it at the cursor of the message you last edited, as typed text (it stored the whole
message at once until LibKa0s v1.151.0). Then the five
editors, Ask, Ask for transmog, Ask for off-spec (feedback-19 spec §2), Offer and Announce. Each is the library's save box (options-ui-§36, LibKa0s v1.151.0): Enter or the
Save button inside its right end stores the text through the seam, and nothing else does. Its edge is
orange until then, and the button reads `Saved` after. Text not saved stays through a click elsewhere, a
tab switch and the panel closing, until Escape takes it back or the profile is changed, copied or reset.
The seam refuses an empty message, which then stays in the box, not saved. Each label counts the
template's bytes against 255 as you type. Then the
preview of the message being edited, written for a real drop when the feed has one that fits (an
upgrade for you for an ask, one whose look you have not collected for the transmog ask, an off-spec gain for the off-spec ask, your own
drop and its best candidate for an offer) and for a sample over your own
gear otherwise (since DW-84): who it goes to, the text as sent, its length, and a red note for a text past
the limit or an unknown token. Reset templates puts the five back, text not saved included.

## Window

**Layout:** three subsections: Mode and Tables since item 020 (DRO-L07; the row order unchanged), Cards between them since DW-9. **Mode:** Window
layout (`window.mode`, `Layout` until feedback-24, the tab's own name; Full or Compact, compact
spec §1: the window's layout, also switched by the title-bar toggle, `/dw compact` and `/dw full`) |
Compact view when it auto-opens in a run (`Open in compact view during a run` until item 020; on by
default: an auto-open inside a dungeon, raid, key or delve opens compact until the run ends, and the
title-bar toggle's tooltip names it while it holds; it acts only after an auto-open, so its tooltip
ends `Needs Auto-open the window (Drops > Situations).`, options-ui-§21, wording only) | Fit the compact
view to its drops (`window.compactFit`, DW-23, issue #23; on by default: the compact Drops tab's height
follows its cards from the top edge, a corner drag sets the tallest, Reset position forgets it; its own line
under the first two). WoW Forever's **Detail card** heading and its
Show where it comes from row (`window.itemSources`, SF-DW-01) are retired (IS-DW-07, schema step 15).
**Cards** (DW-9, issue #9; the owner's ruling of 2026-12-13): Card style (`window.cardStyle`: Detailed, the
default, Two lines, Three lines, Four lines, no numbers; the Drops and History compact cards, the detail card
and the tooltips unchanged), then the live preview (`Settings.PageEditors.CardPreview`, the page's
`afterSubgroup` hook): one line of explanation and two sample drops (`Settings.Editors.CardPreviewDrops`) drawn
as real compact cards in the stored style, at the tables' font and in the window's skin, repainted on a Card
style or font write, Defaults, a profile switch and a skin switch; a click on them does nothing. A layout
editor is not built here (the owner's ruling: a follow-up issue).
**Tables:** Row height (px) (18 by default, both tabs of
the full layout, a Drops row taller by its countdown bar's room while Trade window shows; the
compact layout's cards size from their text), then the tables' font: the library's composed font
block (`H.FontGroup`, `settings/ComposedRows.lua`; DW-01, the lead's ruling on D-07) — Font | Font
size (all the way left, 0, is Default: the template's own size, like Ka0s Loot History's table;
DW-A8; the compact cards follow it too, compact spec §5), Font color | Use class color (the tables'
plain text), Font flags (From skin, the default, or a picked flag) | Font shadow, then Use the skin's
font (on by default; Font is not read while it is), Use the skin's color (on by default; Font color is
not read while it is; the composer's own from LibKa0s v1.108.0, skinning-§9, R-2) and Use the skin's
shadow (on by default; Font shadow is dimmed and not read while it is; FS-DW-FLIP).

**Columns:** the tab opens with a note, drawn by the page's `chrome` on this tab only
(`PageEditors.ColumnsNote`): the checkboxes change the full layout's Drops table; History shows
every column and the compact cards every fact. **Drops table** (*Shown columns* until the settings
rework of 2026-12-09): a checkbox per optional Drops
column, generated from its column list (Ilvl, Slot, Type since DW-D3, feedback-4 spec §3, Looter,
Me, Them, Trade, Trade window since DW-E1, feedback-5 spec §1, and Actions; My eq and Their eq,
there since DW-83, went with DW-F1, feedback-6 spec §1, when Me and Them took the worn gear).
**Trade window:** Ending soon threshold (seconds, 0 = off) (`trade.warnAt`; Trade › Timers'
`Warn before a trade window closes` until feedback-24, `Mark a trade window ending within` until the
settings review of 2026-12-30): with this many seconds left on your own drop, its Trade window countdown
takes the warning color and one line is printed in chat (`modules/TradeTimer.lua`); 0 turns both off. The Trade window checkbox and this subsection are Retail's alone (DW-FP11,
DW-FP21): on WoW Forever the table has no Trade window column and the tab is Drops table alone.

**Starting view** (Feed › Filters until feedback-24): what a fresh Drops tab opens on. **Show only** (*View* until the settings rework of 2026-12-09):
Interesting, Likely tradeable, Usable by me, Upgrade for me and New to my collection
(`feed.view.<key>`, one checkbox per value; New to my collection, `feed.view.newCollect` since
issue #13, DW-CAT7, lists only the drops new to your collection; all unticked is View: All, the
default, DW-A1, and since item 020 each tooltip ends `With none ticked, a fresh tab lists every
drop.`). **Content and sort:** Content (the Drops
tab's, This instance or This session, This session by default; History always opens on All,
feedback-13 spec §0; All left the row in DW-Q1, feedback-15 spec §1, schema step 8) | Sort (what a
fresh tab starts with).

**Icons** (feedback-21 G11), Window's last tab: one look for every item icon the addon draws (the Drops rows and their
Me and Them gear icons, the compact cards, the detail card's header and Replaces rows, the toast,
History and the Offer panel). **Zoom:** Icon zoom (0.08 to 0.25, cropped off each side; 0.1 by default,
feedback-21 H6; it starts at Core's `ICON_CROP`, and a value stored under it draws at 0.08, R11). **Border:** the canonical border block (options-ui-§16), composed by LibKa0s-Options'
`BorderGroup`: Show border (on), then Border style (a LibSharedMedia border; Solid, the flat edge
`modules/IconStyle.lua` registers) |
Border thickness (px) (1 to 16; 2), then Border color (black, opaque) | **Use class color** (off;
the player's class color, the swatch's alpha kept, options-ui-§17), then the block's two extras, Use the skin's color and
**Color by item quality** (off: on, each border takes its item's quality color in place of the
swatch, its alpha kept; an item with no quality known keeps the swatch). The block's skin companion,
**Use the skin's border** (on; `icons.borderStyleFromSkin`, the composer's `fromSkin = "icon"`,
DW-03), draws the border in the skin's icon border style and thickness and dims Border style and
Border thickness while it is on. Style, thickness, Color by
item quality and Use the skin's border are dimmed while Show border is off; the color pair never is. **Use the skin's
color** (on; `icons.borderColorFromSkin`, FS-DW-FLIP) draws the border in the skin's `icon.outline` (the toast's in its `icon.border`, a HUD icon), behind Use class color
and Color by item quality. Every change
restyles every icon at once (`NS.IconStyle.Refresh`); the upgrade glow draws over the border.
Ranges and defaults: [`schema.md`](schema.md#window--icons-feedback-21-g11).

## Alerts

Window › Toast and Window › Upgrade glow until feedback-24: both say an upgrade dropped, and neither
is part of the window.

**Toast:** Show a toast alone on its line, then Gain threshold | Toast duration, Show in combat | Play a sound,
Maximum toasts | Growth direction (DW-T2, issue #14: a 1-5 slider by 1, default 3, 1 the
one-at-a-time toast; a Down | Up dropdown, default Down; both applied live to the toasts on screen,
`NS.Toast.ApplyStack`), and its Toast scale (feedback-21 G10: a 50-200 % slider by 5, `isPercent` on the
stored 0.5-2, applied live to a toast on screen about the place it was put) | Toast opacity (settings
review 2026-12-30, D-2: 10 to 100 %, live too), each live only while it
is on, and each tooltip ending `Needs Show a toast.` (options-ui-§21). Under Play a sound, **Toast sound**
(`Ka0sMedia_Sound`: Epic loot, the game's own sound and the default, then every LibSharedMedia sound) |
**Sound channel** (Master, Sound effects or Dialog; D-3), both live only while Play a sound is on too and
ending `Needs Play a sound.`

**Upgrade glow** (feedback-21; on the Window page until feedback-24): the glow on a drop's icon in the Drops table, the compact card and
the detail card's header (never the toast, History, the Offer panel or the Replaces rows), two glows
side by side, the main spec's in the left column and the off-spec's in the right on every line,
each knob a main | off-spec pair. **Effect:** Main spec glow and Off-spec glow (both on), each
glow's Style (Button (rotating rays), Proc (flipbook), Pixel border or Auto cast sparkles; both
Proc (flipbook) by default since DW-03, owner ruling D-18, Pixel border until then), then Main spec
color | Off-spec color (color swatches with alpha; `#19FF19` and `#3FC7EB`, opaque) and below them **Use class color (main spec)** | **Use
class color (off-spec)** (off; the player's class color in place of the swatch above, its alpha
kept). Each companion sits below its swatch, not immediately to its right: a documented
options-ui-§17 deviation, the owner's choice (main spec left, off-spec right on every row;
[`ARCHITECTURE.md`](ARCHITECTURE.md#documented-deviations)). Then **Offset** (X and Y, for Pixel, Proc and Auto cast: three of the four styles, so it comes
first), then one subsection per style, in the order and the words the Style dropdown lists them
(feedback-24): **Pixel border** (lines, speed, length in pixels with 0 Automatic, thickness in pixels, dark
border), **Auto cast sparkles** (particles, speed, scale), **Button (rotating rays)**
(speed), **Proc (flipbook)** (duration in seconds, start animation). A style's subsection is
drawn only while either glow's Style selects it (DW-04, owner ruling D-17: `shownWhen = { any = ... }`
on both rows of every pair, LibKa0s OptionsSwitch minor 1), so the defaults (both Proc) draw Effect,
Offset and Proc (flipbook) alone, and two styles chosen draw both their subsections; a Style change
re-renders the tab on the next frame. It follows the Style alone: a glow turned off still opens its
style's subsection. Offset serves three styles and is always drawn. A glow's Style is dimmed while it
is off, its tooltip ending `Needs Main spec glow.` or `Needs Off-spec glow.` (options-ui-§21), as every
knob's does since the settings review of 2026-12-30; a drawn knob is dimmed also while its glow is in a style the knob does not apply to (the other glow's
column of a shown subsection). A hidden row is still a schema row, which `/dw set` and Defaults reach. A color and its Use class color are never dimmed (anti-pattern #74). Every change restarts the glowing icons at once
(`NS.Glow.Refresh`). Ranges and defaults: [`schema.md`](schema.md#alerts--upgrade-glow-feedback-21). Under each glow's Use class color, **Use the skin's color** (on; `glow.<g>.colorFromSkin`, FS-DW-FLIP) draws it in the skin's color; the swatch is not read while it is on, and is never dimmed.

## Fixed by design

What a player might look for and will not find: each value below is fixed, with the reason and what
would reopen it (options-ui-§27). The owner ruled the list on 2026-12-31 (D-5 of the settings review
of 2026-12-30). A settings review reads it first and does not raise a row again unless its reason has
changed. The secondary stats' hues and the roll glyphs are in `Kit.skinValues` (`tests/run.lua`) and
are not repeated here.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Least window size | `core/Constants.lua:39` | 1080 by 260; compact 400 to 520 wide | Below it the columns or the cards do not fit | A column leaves the table for good | 2026-12-31, settings/2026-12-30 |
| Window layers | `core/Constants.lua:153` | medium, panels and alerts above | The window has to sit under the game's dialogs | A player reports it covered | 2026-12-31, settings/2026-12-30 |
| Detail card, message editor and Offer panel sizes | `core/Constants.lua:95` | 248 high, 380 and 440 wide | Laid out for their content; Master scale covers their size | Their content changes | 2026-12-31, settings/2026-12-30 |
| Rolls panel width | `modules/RollsPanel.lua:93` | 290 | It follows the window's scale and the table font | A player asks for a wider panel | 2026-12-31, settings/2026-12-30 |
| Roll popup card size | `modules/RollPopup.lua:86` | 150 wide at the least | It has to line up with the game's own popup | A player cannot read it | 2026-12-31, settings/2026-12-30 |
| Toast size and waiting line | `modules/Toast.lua:125` | laid for its rows, 5 waiting | Toast scale covers the size; more waiting toasts would be stale | The toast gains a row | 2026-12-31, settings/2026-12-30 |
| Which drops glow | `modules/Glow.lua:57` | trade estimate Yes or Likely | A glow means you can act on the drop | A player asks for a glow on every upgrade | 2026-12-31, settings/2026-12-30 |
| Lines in the row tooltip and detail card | `modules/RowTooltip.lua:41` | all that apply | They are the full account the table shortens | A player asks to hide some | 2026-12-31, settings/2026-12-30 |
| Insights cards, sections and top 10 | `modules/InsightsRows.lua:229` | fixed order, 10 rows | A report read as a whole; the period filter is its control | A player asks for a longer list | 2026-12-31, settings/2026-12-30 |
| Insights thresholds | `modules/InsightsStats.lua:43` | weeks after 62 days, 2 visits, 50% green | They keep the charts readable | The charts change | 2026-12-31, settings/2026-12-30 |
| Inspect pacing | `modules/Inspect.lua:70` | 2 seconds apart, 10 minutes fresh | The game limits inspects; Track turns them off | The game changes its limit | 2026-12-31, settings/2026-12-30 |
| Space between sends | `core/Constants.lua:676` | 1.5 seconds | The game drops messages sent faster | The game changes its limit | 2026-12-31, settings/2026-12-30 |
| Extra wait of an off-spec ask | `modules/AutoAsk.lua:62` | 5 seconds | Main spec players ask first | A player asks for it | 2026-12-31, settings/2026-12-30 |
| Time an all-passed roll stays | `modules/Pending.lua:58` | 60 seconds | Long enough to be read, then out of the way | A player misses one | 2026-12-31, settings/2026-12-30 |
| Time an unassigned master loot item is held | `modules/PendingML.lua:39` | 15 minutes | A forgotten item has to leave the list | Raids are seen to take longer | 2026-12-31, settings/2026-12-30 |
| Most drops kept | `modules/LootFeed.lua:92` | 200 in the feed, 50 in a History group, 5000 in History | They bound memory and drawing; Keep history for is the player's control | A player reaches a limit | 2026-12-31, settings/2026-12-30 |
| Length of the trade window | `core/Constants.lua:622` | four hours | The game's rule | The game changes it | 2026-12-31, settings/2026-12-30 |
| Clocks and small waits | `core/Constants.lua:66` | footer 5 seconds, countdown 1 second, skin picker 2 seconds after login | They mean nothing to a player | The performance budgets change | 2026-12-31, settings/2026-12-30 |
