# Drop Watcher (Retail and Forever)

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.7_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1748054)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-2669%2F2669_passing-green)

When a piece of loot drops for somebody in your group, Drop Watcher tells you whether it beats yours, whether it beats theirs, and whether they could hand it over at all. If you want it, one click sends a polite whisper asking for it.

It watches what your party or raid receives and compares each item with your gear and with the looter's. Your own drops are listed with everyone else's, with the time left to trade each one and the people it would help. Out of the box it stays in its window, apart from a small popup when someone loots a big upgrade you could ask for. Sounds are opt-in, and nobody gets a whisper unless you click Ask or turn on auto-ask.

Supports Retail and WoW Forever.

## Screenshots

**_Drops (compact view)_**

![Drops (compact view)](https://media.forgecdn.net/attachments/2103/61/dropwatcher-screenshot-01-png.png)

**_Drop details (compact view)_**

![Drop details (compact view)](https://media.forgecdn.net/attachments/2103/62/dropwatcher-screenshot-02-png.png)

**_History (compact view)_**

![History (compact view)](https://media.forgecdn.net/attachments/2103/63/dropwatcher-screenshot-03-png.png)

**_Drops (full view)_**

![Drops (full view)](https://media.forgecdn.net/attachments/2103/64/dropwatcher-screenshot-04-png.png)

**_Drop details (full view)_**

![Drop details (full view)](https://media.forgecdn.net/attachments/2103/65/dropwatcher-screenshot-05-png.png)

**_History (full view)_**

![History (full view)](https://media.forgecdn.net/attachments/2103/70/dropwatcher-screenshot-06-png.png)

**_Offer window_**

![Offer window](https://media.forgecdn.net/attachments/2103/67/dropwatcher-screenshot-07-png.png)

**_Toast_**

![Toast](https://media.forgecdn.net/attachments/2103/68/dropwatcher-screenshot-08-png.png)

## Usage

Type `/dw show`, or right-click the minimap button. You often won't need to: in a dungeon or raid, in a key, delve or scenario (those three are Retail only), or playing solo, the window opens by itself when someone loots something it shows, or when a loot-roll popup comes up for an item it would show (on WoW Forever a group in the open world does too). A window that opened by itself closes again about 10 seconds after the last roll ends and the last drop comes in, though never while your pointer is over it, and one you opened yourself stays put. During a run it's a narrow column of cards (the compact view), and afterwards it goes back to the full table. The button next to minimize switches between them, as do `/dw compact` and `/dw full`. Bind a key under Options → Keybindings → Ka0s Drop Watcher, or Settings › General › Keybindings, if you like, and the lock button at the top right of the title bar, next to the layout toggle (or `/dw lock`) pins the window in place and hides its resize grip. The gear beside the close button opens the settings.

**Drops** lists every drop, yours included, under the boss or key it came from.

- Me and Them tell you whether it's an upgrade for you and for the looter: green ▲ up, yellow ≈ about the same, red ▼ down, with the item-level difference. Rings, trinkets and one-handers get a mark for each item you wear, so `321 ▼10 / 324 ▼23` means 10 levels under one ring and 23 under the other. If your spec can't use it but another of yours can, Me says so in cyan: `▲20 Holy` (Retail only: WoW Forever has one spec per class).
- Trade is Yes, No or ?, plus a short reason like `No Bonus roll` or `Yes Not their upgrade`. On Retail, Trade window is how long they have left. On WoW Forever a bind-on-pickup item is soulbound the moment it's looted, so Trade reads `No Soulbound`, only bind-on-equip drops can change hands, and there's no Trade window column.
- **Ask** whispers the looter, once. In a boss fight it waits until the fight ends.

It isn't only gear. Mounts, battle pets, toys and recipes are watched too, and Me says whether each one is **New** to your collection or already **Collected** (a pet shows how many you have, `Collected 1/3`; a recipe for a profession you don't have reads Can't use). They're there to see, not to ask for: no Ask, no toast. Tier tokens are judged like the piece they turn into, against what you wear in that slot, and can be asked for like gear. Lockboxes, bags (and on WoW Forever quivers and ammo pouches) and crafting reagents such as Jade, cloth, herbs and ore show as Lockbox, Container and Reagent, held to the same minimum quality as gear. Cosmetics are off by default, and so is Everything else that is rolled on, which lists any other item a group rolls on. Settings › Drops › Items › Kinds has a switch for each kind. Drops › Item lists keeps two lists of items, by ID or shift-clicked link: **Always watch** shows an item whatever the other filters say, and **Never watch** hides it, gear included. `/dw whitelist add` and `/dw blacklist add`, followed by an item ID or link, do the same from chat (`remove` too, and `list`, which writes the list to the debug window and says so in one chat line).

**Rolling now** sits above the bosses while a group-loot roll is open: the item, what it means for you, a line of icons counting who has picked Need (the dice), Greed (the coin), Disenchant (Retail only) or Pass and who has still to roll, and the time left. Hover it to see every roll, highest first; click it for the roll table, and once it's won the drop joins its boss's list with the whole roll table on its card and in History. The game's own roll popup gets a small card beside it, in the window's skin and headed Drop Watcher, with your verdict and the same icon counts, and every roll when you hover it. The card sits on the popup's right, or on its left when the popup is near the right edge of the screen. On WoW Forever a bind-on-pickup upgrade reads `Need: upgrade` there, and one you can't use `Greed / Pass: you can't use it`. Under master loot, anything at or above the group's loot threshold in the corpse you opened waits in the same section until the master looter hands it out, and **Ask** whispers the master looter for it. Settings › Drops › Rolls turns each of these off.

While a roll is on, the **Rolls panel** sits flush against the window (on its right, or its left when there's no room) and lists every watched item being rolled with everyone's roll on it, Need first, each roll's number beside it, yours marked `[YOU]`. Each item has a header you can click to fold it away, and the Expand all / Collapse all button on the title bar does every item at once. When a roll ends the winner's row turns gold with a `Won by` line and stays there; once every roll is over the panel stays about ten seconds longer, or as long as your pointer rests on it, then closes. In a group of more than five, Pass and Waiting fold to one line each that you can hover or click. Hover an item for its tooltip and every roll, or a player for their choice, roll and class. Its close button hides it until the next roll, `/dw rolls` shows or hides it by hand, and Settings › Drops › Rolls › Panel picks the side, how long it stays open and the fold, or turns it off. It only reads: you roll on the game's own popup.

Upgrades you could actually get glow, green for your spec and blue for an off-spec (Retail only). Click a row for the full reasoning, or hover any cell to see what it's based on.

Your own drops get **Offer** instead. It ranks the group by how much each person would gain, and you can whisper one of them or **Announce to group**. It needs another player in your group, so solo, or with only followers or a delve companion, the row reads No action. While you have something tradeable the strip at the bottom counts it, and **Post my tradeables** lists it all in group chat. **Scan group** sits there too: use it before the loot starts and you won't be waiting on inspects later. The same line at the bottom says how fresh the group's inspects are, when loot was last seen, where you are and whether Pawn is on. Hover it for the details.

**History** keeps 30 days of drops across logouts and alts, along with what became of each. Right-click a row to mark it declined. Settings › Drops › Retention sets how long it keeps them (a week up to six months, or for good), says how much is stored, and has **Purge history…** to empty it.

**Insights** turns that history into numbers. Cards along the top count the drops you saw, the upgrades for you among them, the asks you sent, the items people actually traded you and how often an ask worked. Below them are charts: which instances and bosses gave you upgrades, who hands loot over most, how many item levels those trades got you, and what dropped day by day. The dropdowns above narrow it to one character, instance, difficulty, situation, date range, quality or item kind, and each one only lists what's actually in your history, with a count. The line at the bottom says which days it covers, which is however long History keeps them. `/dw insights` opens it. Trades recorded before this version didn't note the ask itself, so Insights counts every item you received back then as one you asked for, and the old success rate reads a bit high.

When someone loots a big upgrade you could ask for, a toast pops up. It's on by default, and Settings › Alerts › Toast turns it off or resizes it. When several drops qualify at once, up to three toasts stack on screen, each with its own Ask and close; the same tab sets how many (one to five) and whether they stack down or up. Auto-ask is the other way round: off until you turn it on under Settings › Messages › Auto-ask. Then, a few seconds after the boss dies, a likely tradeable upgrade pops up as a prompt (main-spec ones first), and the whisper goes when you click its Ask. If a whisper can't go out, chat tells you why.

The look is yours to pick: Settings → General → Skin offers nine skins (or EllesmereUI's, when it's installed), and a small picker offers them the first time you log in. `/dw skin` brings it back. In the picker, hovering or selecting a skin previews it on the addon and **Apply** keeps it; close it any other way and your old skin comes back. The eye turns test mode on or off, so there are sample drops in the window to look at, and if the window is hidden when the picker opens, test mode comes on by itself and goes off again when you close it. The same tab sets the font, the bar texture and where text gets an outline, and those lists show each option as it will look. The tables have their own font settings under Settings › Window › Layout.

Test mode lets you look around without a group. `/dw test`, or the Test mode box under Settings › General › Master controls, fills the window with sample drops (a mount, a pet, a toy, a recipe, a cosmetic, a tier token, a lockbox, a bag, a reagent and an item of no kind among them), a sample roll in Rolling now and the Rolls panel, and four weeks of made-up history for History and Insights. An amber TEST strip marks it and nothing is whispered. `/dw test` again, combat or Reset all settings ends it. The simulator goes further: `/dw sim start key` plays a made-up group through a whole key, judged just like real loot (on WoW Forever, which has no keys, `/dw sim start dungeon`; `dungeon`, `raid` and `world` work on both clients, `lfr` and `delve` on Retail only). It sends nothing and leaves your history alone. A cyan SIM strip marks the window and any toast it raises, and its step panel stays on screen until you end it with `/dw sim stop`. While it runs, `/dw sim roll` adds a group-loot roll, `/dw sim raid` a 40-player roll on six items (to see the Rolls panel as a raid shows it), `/dw sim ml` an Epic waiting for a master looter, and `/dw sim drop mount` (or `token`, `pet`, `toy`, `recipe`, `cosmetic`, `equipment`) one item of that kind. Settings › General › Simulator sets how fast it plays.

Everything else is in **Settings → AddOns → Ka0s Drop Watcher**, and `/dw help` (or `/dropwatcher help`) lists the commands.

## How the loot watching works

- Drop Watcher reads your group's loot lines as they come in, along with the boss-loot and loot-history events, and merges the reports of one item into one drop.
- Every item gets a kind (gear, tier token, mount, pet, toy, recipe, cosmetic, lockbox, container: a bag, and on WoW Forever a quiver or ammo pouch, or crafting reagent) and a kind you've turned off goes no further, nor does anything on Never watch. Quest items and the like aren't watched, unless a group rolls on one while Everything else that is rolled on is switched on, or you put it on Always watch.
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
| Does it whisper people on its own? | No. Every whisper is a click. With auto-ask on (Settings › Messages › Auto-ask), a few seconds after the boss kill or the drop a prompt pops up for a likely tradeable upgrade, and the whisper goes when you click its Ask. |
| Does it look at my other specs? | On Retail, yes, when your current spec can't use a drop. It compares the drop with the best item you own for each of your other specs, worn or in your bags, by item level only. For other players it can only see what they have on. |
| Does it need Pawn? | No. With Pawn installed, its scale scores each drop next to the item level, with Pawn's own default settings and no setup. Without it you can enter your own stat weights, paste a Pawn scale string in Settings › Comparison › Weights, or go by item level alone. |
| Does it work in raids? | Yes. Dungeons, raids and solo play are watched out of the box, and on Retail keys, follower dungeons, delves and scenarios too. PvP is off until you turn it on under Settings › Drops › Situations › Tracking, and so are open-world groups on Retail; on WoW Forever open-world groups are watched out of the box too. |
| Can I change or turn off the glow on upgrades? | Yes, under Settings › Alerts › Upgrade glow. The main-spec and off-spec glows each have their own switch, style (rotating rays, a proc flash, a pixel border or sparkles), color (or your class color) and animation settings. |
| Can the item icons have a border? | Yes, they have a thin one-pixel edge by default, in the skin's color: a gray outline in the window, black on the toast. Under Settings › Window › Icons you can turn Show border off, or pick its texture, thickness and color (or your class color), or tick Color by item quality to draw each border in its item's quality color. Icon zoom on the same tab crops the dark edge most item icons have. Both apply to every item icon, from the table to the toast. |
| Does it say where a drop comes from? | No. On WoW Forever, [Ka0s Item Search](https://github.com/tusharsaxena/ItemSearch), a separate addon, does that. |
| Can it tell me whether I have the look? | On Retail, yes, the detail card says `New look` or `Look known`. CanIMogIt is used when it is installed. WoW Forever has no transmog. |
| Does it show other people's rolls? | Yes, on both clients: everyone's Need, Greed and Pass while the roll is open, counted on a line of icons with every roll in its tooltip, then the numbers and the winner, kept in History. Settings › Drops › Rolls has the switches. |
| Why does it show green items on WoW Forever? | The minimum quality starts at Uncommon there, because a green is still often worth a look. On Retail it starts at Rare. Change it under Settings › Drops › Quality. |
| Can I stop the window closing by itself? | Yes. Untick Auto-close the window under Settings › Drops › Situations › Opening and closing, or set Close after to anything from 5 to 120 seconds. Only a window that opened by itself ever closes, and never while your pointer is over it or after you've clicked inside it. |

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
| Unreleased | Unreleased | - WoW Forever is supported alongside Retail, with its own trade rules (bind-on-pickup is soulbound, only bind-on-equip drops change hands) and Pawn and stat weights by talent tree<br>- Everyone's rolls: Rolling now on the Drops tab, the Rolls panel beside the window (`/dw rolls`), a card beside the game's roll popup and the roll table kept in History; under master loot, Ask whispers the master looter<br>- Mounts, battle pets, toys, recipes, cosmetics, tier tokens, lockboxes, bags and crafting reagents are watched too, each with its own switch, plus Always watch and Never watch lists (`/dw whitelist`, `/dw blacklist`)<br>- A new Insights tab (`/dw insights`) turns your history into cards and charts<br>- Nine skins (or EllesmereUI's), with a font, texture and outline of your own; a picker offers them on first login and `/dw skin` brings it back<br>- The window opens for a loot-roll popup too, closes itself about 10 seconds after the loot stops, and has a lock button on its title bar. Follower dungeons, delves, scenarios and solo play are watched out of the box<br>- Up to five toasts stack at once. Auto-ask now pops up a prompt and only whispers when you click its Ask, and a whisper that can't go out says why in chat<br>- Upgrade glows default to a green flash for your spec (they were a yellow border), and Offer needs another player in your group<br>- Settings moved: on WoW Forever, Role is now under Comparison › Scoring; Drops › Situations splits into Opening and closing and Tracking; Item kinds is now Kinds, Shown columns is Drops table, View is Show only and Clear history is Purge history…, which sits under a line saying how much history is stored. Sliders show their units<br>- Settings › Comparison › Weights sliders run from -5 to 20 (they ran from 0 to 5), and an imported weight outside that range shows its own value instead of sitting at the slider's end<br>- Test mode's samples include a lockbox, a bag, a reagent and an uncategorized item, and Reset all settings ends test mode. A simulation marks its toasts SIM and keeps its step panel up until you stop it; `/dw sim roll`, `raid`, `ml` and `drop` add rolls, master loot and items of a chosen kind |
| 1.1.0 | 2026-10-25 | - An upgrade you could actually get now glows on its icon, and Settings › Window › Icons sets every item icon's zoom and border<br>- Rings, trinkets and one-handers get a mark for each item you wear, and Trade says Yes, No or ? with a short reason<br>- Pawn works with no setup, and the toast is on for a new profile, with a size you can set<br>- The compact view is narrower, with Trade above You and Them on every card<br>- The settings pages are regrouped, you can bind a key to show the window, and a started simulation plays through on its own |
| 1.0.0 | 2026-10-17 | - First release: the window's Drops and History tabs, with Me and Them verdicts, the trade estimate and a trade countdown on each drop<br>- Ask, Offer and Announce each send with one click, and wait while encounter restrictions block chat<br>- History keeps 30 days of drops across logouts and alts, and the Drops tab comes back after a `/reload`<br>- Pawn scores or your own stat weights, plus the opt-in toast and auto-ask<br>- The compact view for runs, the settings pages, the minimap button, `/dw test` and `/dw sim` |

## Credits

The window's icons, and the skin picker's preview and settings buttons, are drawn from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT), and the waiting hourglass from [Phosphor](https://phosphoricons.com) by Phosphor Icons (MIT). The ring drawn in place of an item icon that isn't known yet is `help` by Sbed from [Game-icons.net](https://game-icons.net) (CC BY 3.0, changed from the original: rasterized, its background removed and recolored white). Only the icons the addon draws are shipped, with their license text and credits beside them.
