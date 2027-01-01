# Drop Watcher (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1748054)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2864%2F2864_passing-green)](docs/automated-tests/RESULTS.md)

![Drop Watcher: Know which drops you can ask for](https://media.forgecdn.net/attachments/2505/176/dropwatcher-showcase-webp.webp)

When a piece of loot drops for somebody in your group, Drop Watcher tells you whether it beats yours, whether it beats theirs, and whether they could hand it over at all. If you want it, one click sends a polite whisper asking for it.

It watches what your party or raid receives and compares each item with your gear and with the looter's. Your own drops are listed with everyone else's, with the time left to trade each one and the people it would help. Out of the box it stays in its window, apart from a small popup when someone loots a big upgrade you could ask for. Sounds are opt-in, and nobody gets a whisper unless you click Ask.

Supports Retail and WoW Forever.

## Screenshots

**_Is that drop an upgrade?_**

![Is that drop an upgrade?](https://media.forgecdn.net/attachments/2505/177/dropwatcher-showcase-01-jpg.jpg)

**_Every drop, judged for you_**

![Every drop, judged for you](https://media.forgecdn.net/attachments/2505/178/dropwatcher-showcase-02-jpg.jpg)

**_Everyone's roll in one place_**

![Everyone's roll in one place](https://media.forgecdn.net/attachments/2505/179/dropwatcher-showcase-03-jpg.jpg)

**_Your verdict on every roll_**

![Your verdict on every roll](https://media.forgecdn.net/attachments/2505/180/dropwatcher-showcase-04-jpg.jpg)

**_See it as it drops_**

![See it as it drops](https://media.forgecdn.net/attachments/2505/181/dropwatcher-showcase-05-jpg.jpg)

**_Small enough for a run_**

![Small enough for a run](https://media.forgecdn.net/attachments/2505/182/dropwatcher-showcase-06-jpg.jpg)

**_What your history says_**

![What your history says](https://media.forgecdn.net/attachments/2505/183/dropwatcher-showcase-07-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/184/dropwatcher-showcase-08-jpg.jpg)

## Usage

### Getting started

Type `/dw show`, or pick Show window from the minimap button's right-click menu. Often you won't need to: wherever it watches (see below; Raid Finder only if you turn it on), it opens by itself when someone loots something it shows or a roll popup comes up for one. A window that opened by itself closes about 10 seconds after the last roll ends and the last drop comes in, never while your pointer is over it; one you opened yourself stays put. `/dw hide` closes it and `/dw toggle` flips it, and `/dw disable` switches the whole addon off until `/dw enable`. `/dw profile` lists your profiles, and `/dw profile Name` switches to one.

### The window

During a run it's a narrow column of cards (the compact view), and afterwards the full table. The button next to minimize switches between them, as do `/dw compact` and `/dw full`. On the Drops tab the compact view grows and shrinks with its cards, up to the height you drag its corner to. Settings › Window › Layout turns that off, and its **Card style** gives lighter cards; the tooltips keep every number.

The lock button on the title bar (or `/dw lock`, and `/dw unlock` to free it) pins the window and hides its resize grip, and the gear opens the settings. Minimize folds the window to its title bar, which stays folded across a reload and counts new drops (`2 new`). Click it again or double-click the title bar to unfold it. Options → Keybindings has a key for the window. Settings › General › Window sets how fast windows fade in and out, or turns the fade off. Tool window scale on the same tab resizes the skin picker, the simulation panel and the debug windows.

### The Drops tab

**Drops** lists every drop, yours included, under the boss or key it came from. `/dw mine` opens it, and `/dw clear` empties this session's drops from it.

- Me and Them say whether it's an upgrade for you and for the looter: green ▲ up, yellow ≈ about the same, red ▼ down, with the item-level difference. Rings, trinkets and one-handers get a mark per item you wear, so `321 ▼10 / 324 ▼23` means 10 under one ring and 23 under the other. If your spec can't use it but another of yours can, Me says so in cyan: `▲20 Holy` (Retail only).
- Trade is Yes, No or ? with a short reason, like `No Bonus roll` or `Yes Not their upgrade`. On Retail, Trade window shows the time they have left. On WoW Forever bind-on-pickup is soulbound on loot, so Trade reads `No Soulbound`, only bind-on-equip drops can change hands, and there's no Trade window column.
- **Ask** whispers the looter, once. In a boss fight it waits until the fight ends.

Upgrades you could actually get glow: green for your spec in the Ka0s Default skin (other skins use their own color), and blue for an off-spec (Retail only). Click a row for the full reasoning, or hover a cell for its basis. The bar above the list searches by item or looter, filters (Usable by me or Upgrade for me, say) and sorts; History has the same bar.

### Item kinds and lists

It isn't only gear. Mounts, battle pets, toys and recipes show as **New** or **Collected** (`Collected 1/3` for a pet), with no Ask and no toast. Tier tokens are judged like the piece they become and can be asked for. Lockboxes, bags (and on WoW Forever quivers and ammo pouches) and crafting reagents are held to gear's minimum quality, and so are quest items that can be traded, such as Zul'Gurub coins: they read **Quest item**, and on WoW Forever a Darkmoon card reads **Darkmoon card**. Cosmetics are off by default, and so is Everything else that is rolled on; Settings › Drops › Items › Kinds switches each kind. Drops › Item lists has **Always watch** and **Never watch**, which override the filters either way. `/dw whitelist add` and `/dw blacklist add` take an item ID or link (`remove` and `list` too).

### Rolling now and the Rolls panel

**Rolling now** sits above the bosses while a group-loot roll is open: the item, its verdict for you, a line of icons counting Need (dice), Greed (coin), Disenchant (Retail only), Pass and who has still to roll, and the time left. Hover it for every roll or click it for the roll table, which stays on the drop's card and in History once it's won. The game's roll popup gets a small card beside it with your verdict and the same counts. Under master loot, anything at or above the loot threshold in the corpse you opened waits here until it's handed out, and **Ask** whispers the master looter.

While a roll is on, the **Rolls panel** sits against the window and lists each watched item with everyone's roll, Need first, with the numbers and yours marked `[YOU]`. The winner's row turns gold, and the panel closes about ten seconds after the last roll ends. `/dw rolls` shows or hides it, and Settings › Drops › Rolls sets its side and timing or turns it, Rolling now or the popup card off. It only reads: you roll on the game's popup.

### Offer, toasts and auto-ask

Your own drops get **Offer** instead of Ask. It ranks the group by how much each person would gain, and you can whisper one of them or **Announce to group**. With no other player in the group (followers and delve companions don't count) the row reads No action. The bottom strip counts what you can trade, and **Post my tradeables** lists it in group chat. **Scan group** (or `/dw scan`) inspects everyone before the loot starts, and `/dw offer` with an item link opens Offer for something in your bags.

When someone loots a big upgrade you could ask for, a toast pops up. Settings › Alerts › Toast sets its size, opacity and sound, how many stack at once (three by default, up to five) and which way, or turns it off. Auto-ask is off until you turn it on under Settings › Messages › Auto-ask. Then a likely tradeable upgrade pops up as a prompt after the boss dies, and the whisper goes when you click its Ask. If a whisper can't go out, chat says why. The wording of every message is yours to change under Settings › Messages › Templates. Turn on Edit before sending under Sending to look each one over before it goes.

### History and Insights

**History** (`/dw history`) keeps 90 days of drops across logouts and alts, with what became of each; right-click a row to mark it declined. Settings › Drops › Retention sets how long (a week up to six months, or for good) and has **Purge history…**. **Insights** (`/dw insights`) turns that history into cards and charts: your upgrades, your asks and how often they worked, where upgrades came from, who hands loot over most, and when items drop, by weekday and hour, filtered by character, instance, date, quality and more. Trades recorded before 2.0.0 didn't note the ask, so the old success rate reads a bit high.

### Test mode, the simulator and skins

With no group around, `/dw test` (or Test mode under Settings › General › Master controls) fills the window with sample drops of every kind, a sample roll and ten weeks of made-up history. An amber TEST strip marks it and nothing is whispered; `/dw test` again, combat or Reset all settings ends it. The simulator plays a made-up group through a whole run, judged like real loot but sending nothing and saving nothing: `/dw sim start key` (`dungeon`, `raid` and `world` work on both clients, `key`, `lfr` and `delve` on Retail only). A cyan SIM strip marks it, and `/dw sim stop` ends it. While it runs, `/dw sim roll`, `raid` and `ml` add a group roll, a 40-player raid roll and a master-loot item, and `/dw sim drop mount` (or `token`, `pet` and the rest) one item of that kind.

Settings › General › Skin offers nine skins (or EllesmereUI's, when it's installed), and a small picker offers them the first time you log in. `/dw skin` opens the picker again. A skin previews as you hover it, **Apply** keeps it, and closing the picker any other way puts your old one back. The eye toggles test mode so there are sample drops to look at. The same tab sets the font, bar texture and outlines.

Everything else is in **Settings → AddOns → Ka0s Drop Watcher**, which `/dw` (or `/dw config`) opens, and `/dw help` (or `/dropwatcher help`) lists the commands.

## How the loot watching works

- Drop Watcher reads your group's loot lines as they come in, along with the boss-loot and loot-history events, and merges the reports of one item into one drop.
- Every item gets a kind (gear, tier token, mount, pet, toy, recipe, cosmetic, lockbox, container: a bag, and on WoW Forever a quiver or ammo pouch, crafting reagent, or tradeable quest item) and a kind you've turned off goes no further, nor does anything on Never watch. Soulbound quest items and the like aren't watched, unless a group rolls on one while Everything else that is rolled on is switched on, or you put it on Always watch.
- Drops you don't care about stop there. Where you are (dungeons, raids and solo play are watched by default, on Retail keys, follower dungeons, delves and scenarios too, and on WoW Forever open-world groups), the minimum quality (Rare on Retail and Uncommon on WoW Forever, out of the box) and the filters decide that before anyone is inspected.
- A drop still being rolled for, or waiting for the master looter, has no looter yet, so it waits in Rolling now and joins the list when it's won or handed out.
- Each drop is compared with what you wear in that slot, and with what the looter wears once their gear has been inspected. Inspects go one at a time and never in combat.
- The trade estimate looks at the bind type, the four-hour trade window and the game's rule that a looter can only trade an item that isn't an upgrade for them by item level. On WoW Forever only bind-on-equip items change hands.
- Your own drops get a list of who in the group would gain from them, and on Retail an exact countdown read from the item's tooltip.
- On WoW Forever a scorer's verdict comes first and item level breaks a tie, Pawn and your weights go by talent tree, and the ranged slot is compared on its own. Your role decides which Pawn scale a Feral druid gets, cat or bear: it follows your group role or talents, or you can set it under Settings › Comparison › Scoring › Role.
- An ask is one whisper per item. While Blizzard's encounter restrictions block addon chat, it waits in a queue and goes out when they lift.

## FAQ

| Question | Answer |
|---|---|
| Does it whisper people on its own? | No. Every whisper is a click, even with auto-ask on: it only pops up a prompt, and the whisper goes when you click its Ask. |
| Does it look at my other specs? | On Retail, yes, when your current spec can't use a drop. It compares the drop with the best item you own for each of your other specs, worn or in your bags, by item level only. For other players it can only see what they have on. |
| Can I tune what counts as an upgrade? | Yes, under Settings › Comparison. Scoring picks the scorer (automatic, Pawn, your weights or none), a sidegrade band, whether the items in your bags count, and whether a drop for a slot holding an heirloom can count as an upgrade. Unwanted types marks the item types each of your specs never wants. |
| Does it need Pawn? | No. With Pawn installed, its scale scores each drop next to the item level, with Pawn's own default settings and no setup. Without it you can enter your own stat weights, paste a Pawn scale string in Settings › Comparison › Weights, or go by item level alone. |
| Does it work in raids? | Yes. Dungeons, raids and solo play are watched out of the box, and on Retail keys, follower dungeons, delves and scenarios too. PvP is off until you turn it on under Settings › Drops › Situations › Tracking, and so are open-world groups on Retail; on WoW Forever open-world groups are watched out of the box too. |
| Can I change or turn off the glow on upgrades? | Yes, under Settings › Alerts › Upgrade glow. The main-spec and off-spec glows each have their own switch, style (rotating rays, a proc flash, a pixel border or sparkles), color (or your class color) and animation settings. |
| Can the item icons have a border? | Yes, a thin one-pixel edge in the skin's color by default. Settings › Window › Icons turns it off or sets its texture, thickness and color (your class color, or each item's quality color, too). Icon zoom there crops the dark edge most item icons have. Both apply to every item icon, from the table to the toast. |
| Does it say where a drop comes from? | No. On WoW Forever, [Ka0s Search Master](https://github.com/tusharsaxena/SearchMaster), a separate addon, does that. |
| Can it tell me whether I have the look? | On Retail, yes, the detail card says `New look` or `Look known`. CanIMogIt is used when it is installed. WoW Forever has no transmog. |
| Does it show other people's rolls? | Yes, on both clients: everyone's Need, Greed and Pass while the roll is open, counted on a line of icons with every roll in its tooltip, then the numbers and the winner, kept in History. Settings › Drops › Rolls has the switches. |
| Why does it show green items on WoW Forever? | The minimum quality starts at Uncommon there, because a green is still often worth a look. On Retail it starts at Rare. Change it under Settings › Drops › Quality. |
| Can I stop the window closing by itself? | Yes. Untick Auto-close the window under Settings › Drops › Situations › Opening and closing, or set Auto-close delay to anything from 5 to 120 seconds. Only a window that opened by itself ever closes, and never while your pointer is over it or after you've clicked inside it. |
| Can it remind me to check my loot specialization? | On Retail, yes. Turn on Loot specialization reminder under Settings › Drops › Situations › Loot specialization. When you enter a dungeon, raid, key or delve with your loot specialization set to a spec other than the one you play, it says so once in chat, after combat if you are fighting. It never changes your loot specialization. WoW Forever has no loot specialization. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| The window does not open | Check **General visibility** (Settings › General › Master controls) is not set to Never, and that the addon is enabled (`/dw enable`). |
| The window will not move | It is locked. Click the lock button at the top right of the title bar, untick **Lock frame** or type `/dw unlock`. |
| The window closed by itself | That's auto-close: a window that opened by itself closes once the rolls and drops stop. Click inside it to keep it open, or see the FAQ above to turn it off. |
| Test mode turned itself off | Combat ends test mode. Turn it back on after the fight. |
| A simulation will not start | It refuses in a group, inside an instance, in combat and while test mode is on, and says which. Leave the group or instance, turn test mode off, or wait out the fight. |
| The simulation panel won't close | It stays up while a simulation runs, so you always know one is going. Type `/dw sim stop`, then close it. |
| Purge history… or Reset all settings does nothing | Neither works in combat. Try again once the fight is over. |
| The window opens small in a key or raid | That's the compact view for runs. Click the button next to minimize for the full window, or untick **Compact view when it auto-opens in a run** under Settings › Window › Layout. |
| The Them column shows `?` | The looter's gear hasn't been read yet. Wait a moment, press **Scan group**, or use **Retry inspect** on the detail card. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/dw debug on` and reproduce the bug.
- Type `/dw diagnostics`.
- If the debug window isn't open, open it with `/dw debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, ideas and planned work all go in the GitHub issue tracker:
[https://github.com/tusharsaxena/DropWatcher/issues](https://github.com/tusharsaxena/DropWatcher/issues).
Please file reports there rather than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added a Tradeable quest items kind, on by default: quest items that aren't soulbound now show as Quest item, and on WoW Forever a Darkmoon card shows as Darkmoon card<br>- Added When items drop to the Insights tab, a chart of your history's drops by day of the week and hour<br>- History now keeps 90 days by default, up from 30. If yours was set to 30 days it moves to 90 too; any other choice stays as it was<br>- Added the toast's opacity, sound and sound channel under Settings › Alerts › Toast, and Tool window scale under Settings › General › Window for the skin picker, simulator and debug windows<br>- Changed the settings pages: tooltips now give each setting's default, several labels are renamed (Close after is now Auto-close delay), and Defaults on the Comparison page asks before it discards your stat weights |
| 2.2.0 | 2026-12-26 | - Added Announce load-time indexing in chat under Settings › General › Chat (on by default): after a reload, one line in chat says when your drops were restored and how long it took<br>- The window stays smooth with a long history: the Drops and History tables and the compact cards draw only the rows on screen, and the History and Insights tabs keep their work between redraws<br>- After a gear change, and after a reload, drops are judged again a few at a time instead of all in one frame, which matters most on WoW Forever with Pawn<br>- The login cleanup of old History waits until you are out of combat<br>- The search box has a clear mark, and the window's title bar reads "Drop Watcher" |
| 2.1.0 | 2026-12-17 | - Added a Card style setting under Settings › Window › Layout › Cards: Detailed (the cards as before), Two lines, Three lines or Four lines for the compact Drops and History cards, with a live preview<br>- On the Drops tab the compact view now grows and shrinks with its cards, up to the height you drag its corner to. **Fit the compact view to its drops** under Settings › Window › Layout turns it off<br>- Added a loot specialization reminder on Retail, off by default. Entering a dungeon, raid, key or delve with your loot spec set to another spec prints one chat line; it never changes the loot spec<br>- Added window fades. The window, the Offer and Rolls panels and the card beside the roll popup fade in and out, set on the new **Window** tab in the settings (on by default, 0.2 seconds each way)<br>- Test mode and the simulator show a sample name and realm instead of your character's |
| 2.0.0 | 2026-12-13 | - Added WoW Forever support alongside Retail, with its own trade rules (bind-on-pickup is soulbound, only bind-on-equip drops change hands) and Pawn and stat weights by talent tree<br>- Added everyone's rolls: Rolling on the Drops tab, a Rolls panel beside the window (`/dw rolls`), a card beside the game's roll popup and the roll table kept in History. Under master loot, Ask whispers the master looter<br>- Added mounts, battle pets, toys, recipes, cosmetics, tier tokens, lockboxes, bags and crafting reagents to what is watched, each with its own switch, plus Always watch and Never watch lists (`/dw whitelist`, `/dw blacklist`)<br>- Added an Insights tab (`/dw insights`) that turns your history into cards and charts, and nine skins (or EllesmereUI's) with a picker on first login (`/dw skin`)<br>- Changed the window to open for a loot-roll popup and close about 10 seconds after the loot stops. Up to five toasts stack, auto-ask asks before it whispers, and several settings were renamed or moved |
| 1.1.0 | 2026-10-25 | - An upgrade you could actually get now glows on its icon, and Settings › Window › Icons sets every item icon's zoom and border<br>- Rings, trinkets and one-handers get a mark for each item you wear, and Trade says Yes, No or ? with a short reason<br>- Pawn works with no setup, and the toast is on for a new profile, with a size you can set<br>- The compact view is narrower, with Trade above You and Them on every card<br>- The settings pages are regrouped, you can bind a key to show the window, and a started simulation plays through on its own |
| 1.0.0 | 2026-10-17 | - First release: the window's Drops and History tabs, with Me and Them verdicts, the trade estimate and a trade countdown on each drop<br>- Ask, Offer and Announce each send with one click, and wait while encounter restrictions block chat<br>- History keeps 30 days of drops across logouts and alts, and the Drops tab comes back after a `/reload`<br>- Pawn scores or your own stat weights, plus the opt-in toast and auto-ask<br>- The compact view for runs, the settings pages, the minimap button, `/dw test` and `/dw sim` |

## Credits

The window's icons, and the skin picker's preview and settings buttons, are drawn from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT), and the waiting hourglass from [Phosphor](https://phosphoricons.com) by Phosphor Icons (MIT). The ring drawn in place of an item icon that isn't known yet is `help` by Sbed from [Game-icons.net](https://game-icons.net) (CC BY 3.0, changed from the original: rasterized, its background removed and recolored white). Only the icons the addon draws are shipped, with their license text and credits beside them.
