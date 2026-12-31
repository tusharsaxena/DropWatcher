# Smoke tests — Ka0s Drop Watcher

The in-client checks the headless suite cannot make: what the real client draws, what its events
really carry, and what Blizzard's restrictions really allow. Run them on a clean `/reload`, with
debug logging off unless a check says to turn it on (`/dw debug on`). Record each result on its
`Result:` line with the date, the client build and pass or fail (and what was seen when it failed).
IDs are `<THEME>-<n>`: a new check takes the next free number in its theme, and a retired number is
never reused. A number marked *reserved* is promised to the plan item named beside it, which writes
the check when its feature lands. These checks are the owner's to run; an agent never marks one
passed.

Each check names its client after its title: `Client: Retail.`, `Client: WoW Forever.` or `Client:
both.` (run it on each, and record each client's result on its own `Result:` line). The checks
written before the Forever port were run on Retail; DW-FP22 reviewed them by theme and tagged
`both` every one whose feature exists on WoW Forever too, keeping `Retail` for the Retail-only
features (Forever port design §4.4) and the checks that lean on one throughout. On WoW Forever a
`both` check skips its Retail-only steps as FOREVER-16 says. The FOREVER theme holds the WoW
Forever checks. The in-game probes the port's design leaves open, each a line to type and what to
read, are [`forever-probes.md`](forever-probes.md).

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1..6 | Install | Load, reload, first run, the logo; the re-vendored LibKa0s (INSTALL-4, DW-P22); LibKa0s v1.75.0 and its icon subset (INSTALL-5, DW-RV); LibKa0s-Toast-1.0 vendored alone (INSTALL-6, AT-A1) |
| SLASH-1..10 | Slash | `/dw` and `/dropwatcher`, help, the window verbs (SLASH-1..3); the feature verbs of design spec §12.3 (SLASH-4..6, DW-42); each root reaching its own addon with the collection loaded (SLASH-7, review 2026-10-14); the Show window key binding and its refusal by hold (SLASH-8, DW-09); `/dw whitelist` and `/dw blacklist` in help and refused while disabled (SLASH-9, DW-CAT5, issue #13); the reports in the debug console with one chat pointer (SLASH-10, AD-79-DW) |
| KEYBIND-1..3 | Keybindings | Item 015 (DW-KB): Options → Keybindings's own Ka0s Drop Watcher section with the new label (KEYBIND-1, SM-DW-KB1); General → Keybindings and Options → Keybindings in step, both binding sets (KEYBIND-2, SM-DW-KB2); the bound key, Escape during capture and the combat refusal (KEYBIND-3, SM-DW-KB3) |
| LAYER-1..4 | Frame layering | Item 030 (DW-ZS): the main window raised on click (LAYER-1, SM-DW-ZS); the floating Offer panel over the window's rows and under the toast (LAYER-2); the compact Filters panel and a dropdown opened from it (LAYER-3; superseded by COMPACT-11); the Edit message box over the floating Offer panel (LAYER-4) |
| LAYOUT-1..4 | [Settings layout](#settings-layout) | Item 020 (DW-LY): Drops opening on its Situations tab, the pointer and the Defaults that now reaches the situations, and the Items and Retention relabels, rewritten by the settings rework of 2026-12-09 for Situations' two headings, the three renamed subsections, Purge history…, the compact-run tail and WoW Forever's Role on Comparison › Scoring (LAYOUT-1, owed); General's Defaults tooltip and the Simulator row (LAYOUT-2); Window › Layout's Mode and Tables, the run label and the View tooltips (LAYOUT-3); Messages › Sending's order (LAYOUT-4); all SM-DW-LY, every setting kept across a `/reload` |
| PANEL-1..20 | Settings panel | Landing page, General → Master controls, the Defaults button (PANEL-1..3); the pages of design spec §12.2 (regrouped by feedback-24): Situations and Drops (PANEL-4), Comparison (PANEL-5), Messages (PANEL-6), DW-41; the rows that act on the feed, the verdict, the sends and the table (PANEL-7); the situation table never riding a released frame (PANEL-8, DW-P21); a mode drawing its own value (PANEL-9); a font and a border row on the only media picker (PANEL-10); LibKa0s v1.85.0's sim checkbox re-cut, the panel unchanged (PANEL-11, R6-RV2); a note's row gap above its control (PANEL-12, ISS-LK127); the confirmations refused in combat (PANEL-13, LibKa0s v1.130.0); the message boxes that show whether their text is saved (PANEL-14, LibKa0s v1.151.0); the indexing notice on Master controls (PANEL-15, the settings review of 2026-12-30), and from the same review the toast's opacity (PANEL-16) its sound (PANEL-17) and Comparison's Defaults asking first (PANEL-18), the default in every tooltip (PANEL-19) and the renamed rows (PANEL-20) |
| PROFILE-1..3 | Profiles | The Profiles page, the `profile` verb, and the settings rows kept per profile (PROFILE-3, DW-40) |
| STATE-1..16 | State | Enable/disable, lock, test mode (STATE-3); test mode with real items, History test data and no trailing ellipses (STATE-4, DW-84); one refusal line while disabled, inert across combat and zones (STATE-5, DW-P16); test mode's data looks like real play (STATE-6, feedback-17); test mode's sample roll in Rolling now and its History roll table, Rolling now following the feed the window shows (STATE-7, DW-FP17); the title bar's lock button at the top right and the grip it hides (STATE-8, RX-08, RX-14); auto-close (STATE-9, RX-10); a roll popup for a watched item opening the window (STATE-10, RX-16); test mode's people named by the collection's sample-character convention (STATE-11, AD-87-DW); its others and the alt from the library's sample crowd (STATE-12, FB2-DW-01); the sixth boss's lockbox, container, reagent and catch-all item (STATE-13, TS-3); Reset all settings ending test mode (STATE-14, TS-5); test mode naming you by the sample "you", your real class kept (STATE-15, RV-DW, LibKa0s#138); a locked window's grip hidden through the library on every lock route, a fold and expand and a show (STATE-16, R8B-GRIP) |
| COMPAT-1..4 | Compat | The client facts `core/Compat.lua` relies on (DW-20); the optional-addon probe (COMPAT-4, DW-P20) |
| COMBAT-1..4 | Combat | Loot reads mid-encounter, restrictions, test mode ended by combat; both combat edges announced under the Combat restriction (COMBAT-4, DW-I11) |
| DIAG-1..6 | Diagnostics | The debug console, the report, perf and the perf-hold refusal (DIAG-1..2); the State and Scoring sections of design spec §13 (DIAG-3, DW-43); the perf nesting confirmed by a capture (DIAG-4, DW-P24); the debug console's minimize mark and fold (DIAG-5, RV133-DW, LibKa0s v1.133.0); what the log says over a real dungeon (DIAG-6, debug coverage 2026-12-30) |
| DEGRADED-1..4 | Degraded | The install with LibKa0s missing; the toast's close degrading to nothing (DEGRADED-2, DW-P21; superseded by AT-A2); no toast at all without LibKa0s, the toast's shell being LibKa0s-Toast-1.0 (DEGRADED-3, SM-DW-AT8, AT-A2); the Insights tab without LibKa0s-Charts-1.0 (DEGRADED-4, DW-N2, issue #12) |
| FEED-1..127 | Feed | The loot parser (FEED-1, DW-25), the feed (FEED-2..6, DW-27), a Devourer looter (FEED-7, DW-10/DW-11), the window's shell (FEED-8..9, DW-30), the Drops table (the Group drops table until DW-E3; FEED-10..12, DW-31), the detail card (FEED-13..15, DW-32), the header beside Loot History (FEED-16, DW-81), the filter bar beside it (FEED-17, DW-82) and the equipment columns, the two new filters and auto-open on every drop (FEED-18, DW-83); the two-Yoke regression, nothing hidden or refused silently and `n drops · m shown` (FEED-19, DW-A0); View: All by default, the checkboxes as multi-select View values, the bullet tooltip and the settings migration (FEED-20, DW-A1); item tooltips beside the window (FEED-21, DW-A2); group headers naming the party, class-colored, on Drops and History (FEED-22, DW-A3); the Character dropdown, Current by default, filtering History by who saw each drop (FEED-23, DW-A4); the tables' font and row height beside Loot History's, on both tabs (FEED-24, DW-A8); your own drops under the same group headers, and a tooltip that never covers the docked Offer panel (FEED-25, DW-A9) every row tooltip at the row's top right (FEED-26, DW-B2) and the filter bar's tooltips above their controls (FEED-27, DW-B1); group headers naming the instance, the boss, the difficulty and only your character (FEED-28, DW-B4); the filter bar's tooltips below their controls near the top of the screen (FEED-29, DW-B5; its tab counts retired by DW-E3); what a delve's header names, and whether the client gives its tier (FEED-30, DW-B4); one tone per verdict in Me and Them, the arrow before the number (FEED-31, DW-D0); the action buttons colored by whose move it is, full and compact, your own drops' Offer and the Offer panel (FEED-32, DW-D1); nothing dismisses or hides a drop (FEED-33, DW-D2); the Type column's values (FEED-34, DW-D3); gold column labels, the search box spanning to the window's edge and the least width equal to the default in both layouts (FEED-35..37, DW-D4); the gold header chevron (FEED-38, DW-E0), the row chevron and indent (FEED-39, DW-E0), the Actions width (FEED-40, DW-E0), the Trade window column on every drop, ticking each second (FEED-41, DW-E1), your own drop's Trade count (FEED-42, DW-E2), `(Details)` (`(Multiple)` until DW-F3) and the keep? rule (FEED-43, DW-E2), Offer and its tones (FEED-44, DW-E2), the strip and Post (FEED-45, DW-E3), the tabs Drops and History (FEED-46, DW-E3), the least width and the compact card's line 2 (FEED-47, DW-E4); the Trade window column fitted to its widest answer (FEED-48, DW-F0), My eq merged into Me and Their eq into Them, on Drops, History and compact line 3 (FEED-49, DW-F1), the retired My eq and Their eq toggles (FEED-50, DW-F1), Offer in cyan everywhere (FEED-51, DW-F2), the (Details) tooltip's lines and fit (FEED-52, DW-F3), no glyph boxes in any tooltip (FEED-53, DW-F3), the least width 1038 (FEED-54, DW-F1), no glyph boxes outside tooltips: the toast, the detail card and the Offer panel (FEED-55, DW-F5); the Offer panel's Their eq column and no Trade button (FEED-56, DW-G0), its rows without the class bar and striped (FEED-57, DW-G0), an icon on every action button (FEED-58, DW-G1), Trade `No` in red (FEED-59, DW-G2), `Name [YOU]` (FEED-60, DW-G2), `Upgrade for N` and Trade without its count (FEED-61, DW-G2), columnar gear tooltips with the table's arrows (FEED-62, DW-G3), Post above Sort and Scan group beside it (FEED-63, DW-G4), the empty state's buttons centered (FEED-64, DW-G4); Situations as one table, a line per situation (FEED-65, DW-H0); the toast as four rows beside a four-row icon, its colors, verdicts, trade reason and right-click close (FEED-66, DW-I0); the filled downgrade glyph `▼` (FEED-67, DW-J0), Offer's `external-link` icon (FEED-68, DW-J1), the compact cards' new lines with no countdown (FEED-69, DW-J2), Sort on the tab's strip beside Scan group, Post and Clear history (FEED-70, DW-J3); no `(…)` after a compact card's name while Them reads `…`, Them cut at the card's right inset (FEED-71, DW-K0), the gray `No action` button wherever a drop has no action (FEED-72, DW-K1); History's outcomes in the action buttons' colors (FEED-73, DW-L0); no `0 shown` header where Character or Content left a group empty (FEED-74, DW-L1); each tab's default filters (FEED-75, DW-M0); no Lua error from a gear tooltip in combat (FEED-76, DW-N0); Content per tab (FEED-77, DW-Q1); one footer button kind and Expand all / Collapse all on both tabs and layouts (FEED-78, DW-Q2); a group's tooltip as rows (FEED-79, feedback-17); an off-spec upgrade cyan with the spec's name and its detail card's chip and Spec row (FEED-80, DW-O1), an off-spec groupmate below main-spec upgrades in the Offer panel (FEED-81, DW-O3); the compact card's `Trade <word>` on line 3 and no ⊕ after a cross-realm looter, the gray `No action`'s tooltip while disabled and your own upgrade's trade reason, no Looter row on your own drop's detail card (FEED-82..84, feedback-20); Trade muted green beside Can't use and auto-open on Drops (FEED-85); a late bonus roll in the same dungeon joins the key's group (FEED-86); Can't use in dim red on every surface, Not wanted still gray (FEED-87, feedback-21), Trade's `Can't use` on a drop none of your specs can use and Yes or Likely kept beside an off-spec use (FEED-88, feedback-21), every tooltip as bulleted rows, one per fact (FEED-89, feedback-21), a gear grid under the title, muted gold labels and an arrow on every worn item (FEED-90, feedback-21 H3), the detail card's glyphs, titles, stat colors and Replaces row (FEED-91, feedback-21 H5), a mark per worn item on a two-item slot wherever a verdict mark is drawn (FEED-92, feedback-21 H7), one mark where the drop was judged against one item or a bag item, or a larger Font size leaves no room (FEED-93, feedback-21 R5); both rings on a unique-equipped ring drop (FEED-94), Trade as Yes, No or ? and a short reason, on its own compact line 4, the taller compact card and the wider Trade column (FEED-95), the glow only on a tradeable upgrade (FEED-96), the trade box above the comparisons on the detail card (FEED-97; feedback-22); the compact action button on lines 2 and 3, Them on line 4 when it does not fit beside You, and the 400 compact width (FEED-98, feedback-23); the settings pages regrouped (FEED-99, feedback-24); the test-mode banner as LibKa0s-Widgets' strip (FEED-100, DW-06); the filter bar's search box as LibKa0s-Widgets' SearchBox (FEED-101, DW-07); the cyan simulation strip, and the title words only while minimized (FEED-102, DW-10); Trade on the compact card's line 3 beside the button, You and Them on line 4 to the card's edge (FEED-103, feedback-25); line 2's caps with `[YOU]` whole and the action button on top (FEED-104, RX-05); one footer line, the status after the strip's words and the grip in its corner (FEED-105, RX-09); the strip under the title bar and the library's footer, both layouts and the Rolls panel (FEED-106, UC-DW); the footer's words on its own line, its controls icon marks with tooltips, Sort on the filter bar, both layouts and the Offer panel's Announce (FEED-107, RX-24); every window's title-bar marks on one strip, extras · settings · close, with a settings mark (FEED-108, AD-86-DW); every content tooltip beside the window group, level with the hovered row (FEED-109, AD-92-DW), every chrome tooltip centered above its control (FEED-110, AD-92-DW), the Insights charts' tooltips beside the window (FEED-111, AD-92-DW); the footer's words up to the first icon shown, no slot for a hidden one (FEED-112, SD-DW-94, LibKa0s#94); the Rolls panel, the Offer panel and the Edit message box as companions with no gear, the feed window keeping its own (FEED-113, FB-DW-01); the detail card's bare `Ask` (FEED-114, FB-DW-02); a dropdown's selected rows apart from the others in every skin (FEED-115, FB2-DW-01); an item tooltip the client fills in after Show placed again beside the window group (FEED-116, RV124A-DW); the window's minimize on the library's stock mark and fold, its faces and words (FEED-117, MIN-DW), and the folded state kept in the profile with the saved size and position untouched (FEED-118, MIN-DW); the fold through the stock mark in test mode and in a simulation (FEED-119, docs/test-sim/2026-12-14); the search box's clear mark and typing debounce (FEED-120, PL-R-DropWatcher); the frame-budget fixes at the ceilings: the viewport's rows alone (FEED-121), History's cache (FEED-122), Insights' (FEED-123), the stepped gear re-judge (FEED-124) and reload restore (FEED-125), the combat-gated prune and the timing section (FEED-126; PL-R-DropWatcher); test mode's start and a History entry's first card (FEED-127, the PL-R-DropWatcher review) |
| ROSTER-1..3 | Roster | The group's members and the name resolver (DW-22); the roster kept current when another handler on its shared event raises (ROSTER-3, DW-P18) |
| ITEM-1..7 | Item facts | The item readers' shapes and the track ids (ITEM-1..2, DW-23); a real drop read at its real level and quality, and the `drops` diagnostics line (ITEM-3, DW-80, BUG-1); the real game tooltip on every item (ITEM-4, DW-80, BUG-2); a multi-stat item judged for every primary stat (ITEM-5, the Fireproof Drape fix); a tier token's slot read from its own text: its Use text, a slot line or its name, the wait on a use spell not loaded yet, and an omni Curio by its name (ITEM-6, TT-1); a token judged against your worn piece, a Curio's best slot (ITEM-7; DW-CAT4, issue #13) |
| COLL-1..13 | [Collectibles](#collectibles) | Issue #13 (DW-CAT1..DW-CAT7): the collection APIs' `/dump` shapes (COLL-1); a mount new to you that turns Collected once learned (COLL-2); a pet's count (COLL-3); a toy (COLL-4); a recipe known, and one for a profession you lack (COLL-5); a bound collectible's trade, yours and someone else's (COLL-6); Always watch and Never watch from the panel and the CLI, the refusals, Never watch hiding gear and the Drops Defaults keeping both lists (COLL-7); each `/dw sim drop <kind>` and test mode's item-kind samples (COLL-8); the View's New to my collection and a collectible's Slot, Type, detail card, History, item tooltip, Drops strip and diagnostics (COLL-9); crafting reagents, the owner's Jade report (COLL-10, DW-RG1); tradeable quest items and the Darkmoon cards on WoW Forever (COLL-11, DW-26A, DW-26B), in test mode, in an old History and on Retail (COLL-12); a tradeable quest item locked to classes, a Quest item and no tier token (COLL-13, LK-27) |
| GEAR-1..2 | Gear | Your gear snapshot, the owned best and the rebuild events (DW-24) |
| INSPECT-1..6 | Inspect | The inspect broker: warm-up and spacing, the waits and the cache, courtesy and combat, the item level (DW-26); a looter who left keeps their read (feedback-21 H2); the queue resuming when the Combat restriction lifts after the combat (INSPECT-6, DW-14) |
| TRADE-1..6 | Trade | Trade estimates and the raid rule (TRADE-1..4, DW-14), timers (TRADE-5, DW-28), the trade helper (TRADE-6, DW-29) |
| ASK-1..16 | Ask | Sending and its confirmation, the queue and its flush, cancel, a whisper during an encounter (ASK-1..4, DW-2A); your own drops, the Offer panel and Post my tradeables (ASK-5..7, DW-33; on Drops since DW-E2/DW-E3); auto-ask (ASK-8, DW-54); auto-ask after leaving an encounter (ASK-9, DW-62); a stored announce channel refused without its group (ASK-10, DW-P17); Ask on an off-spec drop sends the off-spec whisper (ASK-11, DW-O2); the Offer button toggles the Offer panel (ASK-12, feedback-21 H4); no Offer without another player in your group: solo, a delve's companion, a follower dungeon (ASK-13, DW-07); a failed send said in words (ASK-14, DW-1); auto-ask's one-click prompt (ASK-15, DW-5); Post my tradeables paced (ASK-16, DW-6) |
| SIT-1..10 | Situations | Where the addon is active (DW-13); the Situations table's Loot rule column fits in every skin (SIT-6, DW-02); a fresh profile's Situations defaults (SIT-7, DW-06); the loot-spec reminder (SIT-8..9, DW-7, issue #7), and in a simulation (SIT-10, docs/test-sim/2026-12-14) |
| QUAL-1..4 | Quality | The minimum-quality gate (DW-12) |
| SCORE-1..5 | Scoring | The Pawn adapter (SCORE-1), your weights and the Pawn scale import (SCORE-2), DW-50; Pawn counts only once initialized (SCORE-3), DW-62; Pawn with its default settings, no setup (SCORE-4), feedback-21 H1; the scale you show in Pawn (SCORE-5), feedback-21 R4 |
| HIST-1..9 | [History](#history) | A completed trade recorded (HIST-1), the History tab across a reload, its row menu and Purge history… (HIST-2), DW-51, and the Drops tab across a reload (HIST-2, DW-Q0); Keep history for, its confirmation, the login prune and step 4 (HIST-3), DW-A5; the prune after a disabled start and a stale confirmation (HIST-4), DW-A9; the undone Expired and This instance across a reload (HIST-5), DW-Q0; Clear history in Settings, off the footers (HIST-6), DW-Q3, with the storage readout above it since the 2026-12-09 polish run (HIST-6, owed); the History tab's detail card (HIST-7), DW-Q4; the row menu as the skinned Ka0s menu (HIST-8), V89A-DWH |
| INSIGHT-1..10 | [Insights](#insights) | Issue #12 (DW-N1..DW-N4): the tab, its tooltip and the period caption following the retention, `/dw insights` (INSIGHT-1); the seven data-driven filters and their fallback to All (INSIGHT-2); the cards and every section on real history, the empty lines, no Sort and no shared bar (INSIGHT-3); an ask that ends in a trade and the gain kept after equipping the item (INSIGHT-4); test mode filling every section, the strip under the tabs (INSIGHT-5); a simulation's drops and trade alone, and the restore (INSIGHT-6); compact, a skin switch and a resize (INSIGHT-7); the slot the client gives an item you cannot equip, and an Always watch item of no kind as Watched item (INSIGHT-8); a HistoryChanged burst settling into one recompute, with a capture (INSIGHT-9, DW-4); the heatmap When items drop (INSIGHT-10, DW-169) |
| TOAST-1..11 | [Toast](#toast) | The upgrade toast (on for a new profile since 2026-10-25): shown, paused, held in combat, placed in test mode and its sound (TOAST-1), DW-52; it leaves with its drop and with its switch (TOAST-2) and fires for an empty slot (TOAST-3), DW-62; its close mark with the library present (TOAST-4, DW-P21); the off-spec toast's title, and auto-ask sending main spec first (TOAST-5, DW-O2); its Scale, 50 to 200 %, live and about the place you put it (TOAST-6, feedback-21 G10); the toast on the LibKa0s-Toast-1.0 shell, everything the player saw before kept: place, look, lifetime, closes, combat hold, test mode, sound and diagnostics (TOAST-7, SM-DW-AT2..AT7, AT-A2); the toast as tall as DpsRace's new-best toast, every element scaled (TOAST-8, DW-05); three upgrades at once, stacked (TOAST-9, DW-T2, issue #14); a simulated drop's toast carrying the cyan SIM strip (TOAST-10, TS-1); the TEST and SIM strips solid on a faint toast (TOAST-11, TS-1 of docs/test-sim/2026-12-31) |
| GLOW-1..13 | [Upgrade glow](#upgrade-glow) | The glow on an upgrade's icon (feedback-21): the main-spec glow on each of the three surfaces and nowhere else, the toast's icon never (GLOW-1, G9), the off-spec glow (GLOW-2), each style: Button (GLOW-3), Proc (GLOW-4), Pixel border (GLOW-5), Auto cast (GLOW-6), each glow turned off (GLOW-7), a style's knobs dimmed for another style (GLOW-8), Use class color (GLOW-9), the H6 defaults and the color rows main left, off-spec right (GLOW-10), every style on the LibKa0s-Glow-1.0 driver (GLOW-11, SM-DW-15); the Proc defaults, #19FF19 and #3FC7EB (GLOW-12, DW-03); only the chosen styles' sections drawn (GLOW-13, DW-04) |
| ICON-1..6 | [Item icons](#item-icons) | Every item icon's look, Settings › Window › Icons (feedback-21 G11): the default look (H6: zoom 0.1, a Solid border, the skin's color since R5-ICON) and the tab's rows (ICON-1), Icon zoom on every surface (ICON-2), the border block with its Use class color and the glow over it (ICON-3), Color by item quality (ICON-4), Solid in the Border style list and a stored profile keeping its values (ICON-5); the one-pixel edge unchanged on LibKa0s-Core-1.0's PixelSize (ICON-6, RV124A-DW) |
| TMOG-1 | [Transmog](#transmog) | The look chip and the opt-in For transmog ask, with and without CanIMogIt (TMOG-1), DW-53 |
| SIM-1..29 | [Simulator](#simulator) | Start and stop, the refusals, the automatic stop, nothing sent and saved history untouched (SIM-1, DW-70); a full `key` run and a `raid` run with a large roster, with the `SIM` title text, the footer and the `sim` diagnostics section (SIM-2..3, DW-73), the inspect replies, the lockdown queue and its flush (SIM-4, DW-72), your own drops' trade windows and a simulated trade into History (SIM-5, DW-72), the item pool from the Encounter Journal and its own-gear fallback (SIM-6, DW-71), the verbs' refusals and the automatic stop end to end (SIM-7, DW-73), real loot during a simulation kept and saved (SIM-8), a sim run that fills the window under the default filters, every step in chat, Raid Finder's instance chat and you online in a raid (SIM-9, DW-90), the step panel: its highlight following the run, a click ahead running the steps in between, Pause and Resume, Restart and Stop, the picker (SIM-10, DW-91), the step delay (SIM-11, DW-A7), the loot step saying where its drops went and the window reconciling with it (SIM-12, DW-B0), the loot step honoring test mode's feed (SIM-13, DW-B5; `feed.showOwn` retired by DW-E2); the session on LibKa0s-Sim-1.0 and its Restart stop line (SIM-14, DW-02), `/dw sim` through the library's grammar and its unknown-scenario line (SIM-15, DW-03), the library's step panel and its session-only position (SIM-16, DW-04); SIM-1..13 owed again on the library (DW-05); a started simulation playing on its own, Run all gone (SIM-17, DW-01); Master controls' Sim mode box beside Test mode (SIM-19, R6-SIM); the box and the launcher entry ticked while the panel is open or a sim runs (SIM-20, R7-SIM); `/dw sim drop <kind>` and the item kinds in a burst (SIM-21, DW-CAT6); `/dw sim roll` (SIM-22, DW-FP17); `/dw sim ml` and the master-loot ask (SIM-23, DW-FP18, DW-FP19); `/dw sim raid` (SIM-24, RX-19); every start showing the step panel (SIM-25, FB2-DW-01); the group and raiders from the library's sample crowd (SIM-26, FB2-DW-01); the box hearing the panel through the library's onShown (SIM-27, RV-DropWatcher); the step panel pinned, with no close mark and no Escape (SIM-28, TS-2); a run naming you by the sample "you", `[YOU]` kept (SIM-29, RV-DW, LibKa0s#138) |
| COMPACT-1..17 | [Compact](#compact) | Compact mode (compact spec, M12): the title-bar toggle, `/dw compact` and `/dw full` swap the layouts, each remembering its own size and position, and the old preset migrates (COMPACT-1, DW-C0); the Drops cards in every state from test mode and `/dw sim`, the stacked detail card and the same drops in both layouts (COMPACT-2, DW-C2, DW-C5); your own cards, the countdown, Offer and the strip, the Offer panel docked beside (COMPACT-3, DW-C3, on Drops since DW-E3); History cards and their outcomes (COMPACT-4, DW-C3); the compact chrome and the Filters ▾ menu matching the full bar's choices (COMPACT-5, DW-C4); Open in compact view during a run opens an auto-open inside a key compact and the stored layout after it ends (COMPACT-6, DW-C0); the card tooltips at the card's top right, outside the window (COMPACT-7, DW-C2); the headers left aligned, LFR, each piece cut to its own limit (COMPACT-8, feedback-15); the strips as icons with Scan group, the chevron toggle and the bare empty state (COMPACT-9, feedback-16); the Filters menu closing on a press outside it (COMPACT-10, R5-DD); the Filters ▾ cascade of the full bar's own dropdowns (COMPACT-11, V89A-DW); the Card style's four styles on both tabs (COMPACT-12, DW-9, issue #9) and its live preview on the settings page (COMPACT-13, DW-9); the Drops tab fitted to its cards (COMPACT-14, DW-23, issue #23); the card preview's sample items, which name no item to the client (COMPACT-15, docs/test-sim/2026-12-14); the fit under test mode and a simulation (COMPACT-16); the fit capped by the window's own height (COMPACT-17, 2026-12-15) |
| LOC-1..2 | [Non-English client](#non-english-client) | What a deDE or frFR client changes: the loot lines, the trade-time decode, the track names (spec §15); the completed enUS catalog reading the same (LOC-2, DW-P19) |
| SKIN-1..24 | [Skins](#skins) | The skinning rollout (DW-RV to DW-05, LibKa0s v1.80.0), re-vendored to LibKa0s v1.81.0 by the library follow-ups (DW-RV to DW-02, 2026-10-30): the load (SKIN-1); Ka0s Default's colors kept with its three visible changes, Oxanium, the title band and the scroll bars (SKIN-2); the icon border's one-time reset (SKIN-3, O2); the Skin tab (SKIN-4); each skin live on the window, the detail card, the Offer panel, History, compact, the toast, the tooltip lines, the verdict glyphs, the strips and the tool windows (SKIN-5..12); the settings panel and Ignore settings panel (SKIN-13); the icon border per skin (SKIN-14); fonts, overrides and Ignore fonts (SKIN-15..16); EllesmereUI on and off (SKIN-17..18); the first-run picker and its waits (SKIN-19..20); Copy to every Ka0s addon, profiles, combat, and what stays stock (SKIN-21..24) |
| SKIN-25..30 | [Skins](#skins) | LibKa0s v1.82.0 (DW-01, 2026-10-30): the Font outline (SKIN-25), From skin flags at any Font size (SKIN-26), `/dw skin` (SKIN-27), the windows' width parity in every skin (SKIN-28), the new faces, characters and Skin tab (SKIN-29), the tables' whole font setting (SKIN-30, the lead's ruling on D-07) |
| SKIN-31..33 | [Skins](#skins) | LibKa0s v1.83.0 (DW-F01, 2026-10-31): the window fits the new faces under both outline modes (SKIN-31), WoW Default differs from Ka0s Default (SKIN-32), the media pickers preview (SKIN-33); SKIN-4, SKIN-15 and SKIN-16 reopened |
| SKIN-37..43 | [Skins](#skins) | The full skinning run (LibKa0s v1.85.0, FS-DW-FLIP, FS-DW-FIX): Ka0s Default's pixels, the shadow, the border and glow colors, the companions, the one step, the record through Defaults, and the look changes |
| SKIN-44 | [Skins](#skins) | The owner's third smoke round (R3-FRIZ): a stored pick of the deleted Ka0s Friz Quadrata TT lands on Ka0s Ubuntu; SKIN-15 and SKIN-32 reopened |
| SKIN-45 | [Skins](#skins) | Item icon borders are 1 pixel in every skin (R3-FIX) |
| SKIN-46 | [Skins](#skins) | The owner's fourth smoke round (R4-SEP): no line under any window's title, the debug, copy and skin windows included |
| SKIN-47..49 | [Skins](#skins) | The owner's fifth smoke round: LibKa0s re-cut (SKIN-47, R5-RV): Ka0s Default's darker band, the skin list closing on an outside press, the library windows' band and centered header; every window's header on the band like Ka0s Loot History's, the Offer panel and Edit message box included (SKIN-48, R5-WIN); item icons edged in the window's gray outline, the toast's black, one pixel (SKIN-49, R5-ICON) |
| SKIN-50 | [Skins](#skins) | The owner's sixth smoke round, LibKa0s re-cut (R6-RV): the skin selector at picker minor 11 opens, previews, applies and closes as before |
| SKIN-51 | [Skins](#skins) | The owner's sixth smoke round, the skin selector's preview (R6-PV): with the window closed the selector turns test mode on, the eye toggles it, every close puts it back |
| SKIN-52 | [Skins](#skins) | LibKa0s v1.105.0's row floors (AD-82-DW): an expanded row's gold wash stands apart from a striped row under Ka0s Default |
| SKIN-53 | [Skins](#skins) | LibKa0s v1.108.0's composer (SD-RV-DW): the tables' Font color gains Use the skin's color, on by default; a pick stored before keeps drawing (step 14) |
| SKIN-54..55 | [Skins](#skins) | The skin-defaults audit (SD-SK-DW, LibKa0s#97): an expanded row's wash is the skin's selection (SKIN-54, U-18); the Edit message box's text is skinned (SKIN-55, U-19) |
| SKIN-56 | [Skins](#skins) | The figure boxes (the owner's ruling of 2026-12-26): the detail and History cards' header chips look like Loot History's Farm Session boxes |
| ROLLS-1..22 | [Rolls](#rolls) | Everyone's loot rolls on Retail (Forever port design §5 to §7, DW-FP13 to DW-FP20): the Rolling now section live (ROLLS-1), the resolved drop's Rolls box and its History roll table (ROLLS-2), Drops › Rolls' three rows (ROLLS-3), the roll popup mark (ROLLS-4), two copies of one item (ROLLS-5), a `/reload` mid-roll (ROLLS-6), Guild Master Loot's awaiting item and Ask master looter (ROLLS-7); the rolls UX round on both clients: the icon count line and its tooltip (ROLLS-8, RX-06), the popup's side card and its flip (ROLLS-9, RX-07), the roll's time left (ROLLS-10, RX-02), lockboxes, containers and the catch-all (ROLLS-11, RX-04, RX-15); the Rolls panel (RX-17 to RX-19): the dungeon layout (ROLLS-12), the side and its flip (ROLLS-13), the linger and the hover (ROLLS-14), raid mode and the collapsers (ROLLS-15), the compact layout (ROLLS-16), a minimized or closed window, the close button and `/dw rolls` (ROLLS-17), test mode's sample in it (ROLLS-18); test mode's roll popup (ROLLS-19, RX-22); a Drops row's tooltip flush to the window unless it would cover the Rolls panel (ROLLS-20, AF-DW-TIP); the side card's Drop Watcher header (ROLLS-21, AF-DW-ROLLHDR); the countdown bar, winner wash and `[YOU]` in the skin's accent (ROLLS-22, SD-SK-DW) |
| FOREVER-1..21 | [WoW Forever](#wow-forever) | The Forever port (DW-FP01 to DW-FP21) on the WoW Forever client: the install through the `_forever_` folder (FOREVER-1); the Retail-only features absent (FOREVER-2); two-word names (FOREVER-3); the class data and armor by level (FOREVER-4); Pawn by talent tree and the weights strip (FOREVER-5); score-first verdicts (FOREVER-6); the ranged slot (FOREVER-7); BoE and BoP trade (FOREVER-8); the situations (FOREVER-9); rolls live and final (FOREVER-10, FOREVER-11); master-loot pending and Ask master looter (FOREVER-12); the roll popup mark and its BoP wording (FOREVER-13); the simulator (FOREVER-14); test mode (FOREVER-15); running the `both` checks on Forever (FOREVER-16); Forever's defaults, the open-world group and Fixed Uncommon (FOREVER-17, RX-01); the detail card's Sources chip with ForeverDB, without it, and absent on Retail (FOREVER-18..20, SF-DW-01; 18 and 19 superseded by Item Search, IS-DW-07); no Item Search left after it moved to Ka0s Item Search (FOREVER-21, DropWatcher#19) |
| SKIN-34..36 | [Skins](#skins) | The findings remediation (2026-10-31): the tabs' labels (SKIN-34) and the tables' plain color (SKIN-35) after the repaint allocation fix, the tooltips after the locale split (SKIN-36); SIM-18 is the journal shims' move |
| RV138-1..2 | [LibKa0s v1.138.0 re-vendor](#libka0s-v11380-re-vendor) | The window's title through a skin switch and a resize (RV138-1), and beside `TEST` compact and minimized (RV138-2) |
| RV143-1 | [LibKa0s v1.143.0 re-vendor](#libka0s-v11430-re-vendor) | The Insights cards drawn as figure boxes, like Loot History's Farm Session panel |
| RV145-1 | [LibKa0s v1.145.0 re-vendor](#libka0s-v11450-re-vendor) | The Insights bars reach close to their names and numbers |
| IR138-1..7 | [Icon crop and the virtual band](#icon-crop-and-the-virtual-band-ir-r-dropwatcher) | Item icons cropped (IR138-1), the Icon zoom slider's least value (IR138-2), glyphs drawn whole (IR138-3), the band's rows on scroll (IR138-4), the settings pages through every switch (IR138-5), no clipped title (IR138-6) and the compact title through a resize drag (IR138-7) |
| WT-1 | [Window titles](#window-titles) | The owner's window-title ruling of 2026-12-18 (WT-DW): the main window, the sim panel, the debug console and the perf panel read `Drop Watcher`, without `Ka0s` |
| FADE-1..15 | [Fade](#fade) | LibKa0s#98 (FF-2, LibKa0s v1.134.0): General › Window's three rows (FADE-1); the main window's fade in and out at the Master opacity, a reversal by a second toggle and 0 s or the switch off at once (FADE-2..4); the Offer panel and the Edit message box (FADE-5), the Rolls panel (FADE-6), the roll popup's side card and the stand-ins (FADE-7), the library's windows (FADE-8) and the combat ladder (FADE-9); the folded window's mode word, the fold's marker (FADE-10, FF-3), in the title's own size (FADE-11, R8-DW1); what test mode and a simulation open (FADE-12, TS2-2, TS2-3); Tool window scale, the tab's fourth row (FADE-13, RV-DW, LibKa0s v1.148.0), and the default a composed row's tooltip says (FADE-14, RV-DW); the windows Tool window scale's tooltip names (FADE-15, R2-DW, LibKa0s v1.149.0) |

## Before you start

- Install the addon folder as `Interface\AddOns\DropWatcher` and `/reload`. For WoW Forever the same
  folder is linked into the Forever client's own `_forever_\Interface\AddOns\DropWatcher` (FOREVER-1).
- Have a second character or a friend available for the trade, ask and offer checks.
- Keep the debug console closed unless a check opens it; `/dw debug` opens it.

## Install

**INSTALL-1. Loads clean.** Client: both. `/reload` with only Drop Watcher enabled → no Lua error, no chat line at
login, the addon listed in the AddOns list with the gem logo. Result: passed in the client, 2026-10-23 (the owner).

**INSTALL-2. Minimap button and broker.** Client: both. Look at the minimap → the gem button is there; hover it →
the tooltip reads `Ka0s Drop Watcher  v1.0.0`, `Enabled: Yes`, `Locked`, `Test mode`, then the two
click hints. A missing icon (a blank or green square) is the failure. Result: passed in the client, 2026-10-23 (the owner).

**INSTALL-3. Reload keeps settings.** Client: both. Set Master scale to 1.25 and lock the window, `/reload` →
both are kept; the debug flag and test mode are not (session-only). Result: passed in the client, 2026-10-23 (the owner).

**INSTALL-4. The re-vendored LibKa0s (DW-P22).** Client: Retail. The DW-P22 re-vendor has landed (`ff567d3`). `/reload`
→ no Lua error and no new chat line; `/dump LibStub.minors["LibKa0s-Perf-1.0"]` → `15`. `/dw diagnostics`
and `/dw perf` open as DIAG-1 and DIAG-2 describe. A lower minor means an older copy of the library
loaded first from another addon; record which addons were enabled. Result: passed in the client, 2026-10-23 (the owner).

**INSTALL-5. The re-vendored LibKa0s v1.75.0 and its icon subset.** Client: Retail. (DW-RV) The copy now ships only
the 28 icons the `LibKa0s icons:` line in `CLAUDE.md` declares, and a pruned icon draws blank rather
than falling back to text, so this pass is the backstop the headless gate cannot be.

- SM-DW-1: `/reload` with Drop Watcher alone → no Lua error and no new chat line;
  `/dump LibStub.minors["LibKa0s-Widgets-1.0"]` → `13`, and
  `/dump LibStub.minors["LibKa0s-Options-1.0"]` → `29` (the v1.75.0 Options key is
  29.2.34.2.5.9.1.7.4.2.1). A lower minor means an older copy loaded first from another addon; record
  which addons were enabled.
- SM-DW-2: every declared icon draws, none blank: the title bar's minimize and add marks (add retired by
  MIN-DW, 2026-12-14: the minimize mark's expand face is the library's `expand`, FEED-117),
  fullscreen-enter and fullscreen-exit; the lock badge; the group-header and footer chevrons (down,
  right, up); the dropdown's chevron and tick; the action buttons (chat, confirm, the Phosphor
  hourglass, reset, ban, external-link, speech-bubble, people, link-intact, edit, transfer, cancel);
  the tooltip marks (arrow-up, arrow-down, arrow-right, transfer); the item cell's help fallback;
  and the `/dw test` banner's info mark.
- SM-DW-3: the library-drawn set draws: the debug console's close, copy and clear (`/dw debug`), the
  perf panel's close (`/dw perf`), and the main window's close mark.

Result: passed in the client, 2026-10-23 (the owner).

**INSTALL-6. LibKa0s-Toast-1.0, vendored alone.** Client: Retail. (AT-A1) `libs/LibKa0s/Toast.lua` is copied ahead of
the rest of LibKa0s and named on its own TOC line after `LibKa0s.xml` (a documented deviation). This
step only loads it; the upgrade toast is still the addon's own (since AT-A2 the toast runs on it:
TOAST-7).

- SM-DW-AT1: `/reload` with Drop Watcher alone → no Lua error and no new chat line;
  `/dump LibStub.minors["LibKa0s-Toast-1.0"]` → `1`. A nil answer means the TOC line did not load;
  a higher minor means a newer copy loaded first from another addon; record which addons were enabled.
  `/dw test` → the upgrade toast still shows as TOAST-1 describes.

Result: passed in the client, 2026-10-30 (the owner).

## Slash

**SLASH-1. Help.** Client: both. `/dw help` and `/dropwatcher help` → the same index, gold commands, white
descriptions, every row present; `/dw` alone opens the settings panel. Result: passed in the client, 2026-10-23 (the owner).

**SLASH-2. Window verbs.** Client: both. `/dw show`, `/dw hide`, `/dw toggle` → the window opens, closes and
toggles; Escape closes it too. Result: passed in the client, 2026-10-23 (the owner).

**SLASH-3. Lock verbs.** Client: both. `/dw lock` → the window cannot be dragged by its title bar or resized from
its corner; `/dw unlock` → both work again; the Lock frame box follows. Result: passed in the client, 2026-10-23 (the owner).

**SLASH-4. Feed verbs.** Client: both. In a group, `/dw scan` → `Inspecting n group members, one at a time.` and
the footer's inspect freshness moves as they are read. `/dw add <shift-click an item>` → `Added
[item] for you (drop n).` and the drop is on Drops with Offer in its Actions; `/dw add <item> <a
member's name>` → the drop is on Drops under that member; `/dw add <item> Nobody` → it shows, with no inspect asked.
`/dw clear` → `Cleared this session's drops.`, both tabs empty; with test mode on, its sample drops
stay. Result: passed in the client, 2026-10-23 (the owner).

**SLASH-5. View verbs.** Client: both. `/dw history` → the window opens on History, expanded even when it was
minimized; `/dw mine` → it opens on Drops (where your own drops are, since DW-E3 retired My drops),
the same way. `/dw compact` → `Compact view.` and the window narrows to its compact layout
(COMPACT-1); again → `Full view.`; `/dw full` → `Full view.` and stays full; the Window page's
Window layout choice follows. `/dw situation` in a Heroic dungeon → (in the debug console since
AD-79-DW, SLASH-10) three lines: `Situation: Dungeon (dungeon) · Track yes · …`, then the inputs (in instance yes, type
party, difficulty 2); outdoors alone → `Solo (solo)`. Result: passed in the client, 2026-10-23 (the owner). Again 2026-11-19 (the owner).

**SLASH-6. Offer verb.** Client: both. `/dw offer <one of your drops>` → the window opens on Drops with the
Offer panel docked for that drop. `/dw offer <a tradeable bag item the feed never saw>` → it is added
as your drop and the panel opens for it. `/dw offer <an item not in your bags>` → `[item] is not in
your bags.`; `/dw offer` alone → the usage line. While disabled, every one of these verbs answers
the one disabled line. Result: passed in the client, 2026-10-23 (the owner).

**SLASH-7. Each root reaches its own addon (cross-addon census, review 2026-10-14).** Client: Retail. Enable Drop
Watcher with as many other Ka0s addons as you have (QuickComms, and any others), `/reload`. Type each
root with `help`: `/dw`, `/dropwatcher`, then each other addon's own roots (`/qc`, `/quickcomms`, …)
→ each prints its own addon's help, under its own brand, and none is answered by another addon or by
the client's `Type /help for a listing`. Then Settings → AddOns → each addon is listed once, and each
multi-page addon's pages appear once each under it. Result: passed in the client, 2026-10-23 (the owner).

**SLASH-8. The Show window key binding (launcher-§6, LibKa0s#58, DW-09).** Client: both. Key Bindings → AddOns →
Ka0s Drop Watcher lists `Toggle Drop Watcher window` with no default key. Bind one; a press opens the
window and a second press closes it (one toggle per press), in and out of combat. Then `/dw disable`
and press the key → exactly one disabled refusal line and no window. `/dw enable`, start a
`/dw perf` capture and press → exactly `Not available during a performance capture.` and no toggle.
Result: passed in the client, 2026-10-23 (the owner).

**SLASH-9. The item-list verbs (DW-CAT5, issue #13).** Client: both. `/dw help` → it lists `whitelist` (*Always
watch an item*) and `blacklist` (*Never watch an item*), each with its `add|remove <id or link>`, or
`list` form. `/dw whitelist` alone and `/dw blacklist list` each print the list (in the debug console since AD-79-DW, SLASH-10), one `12345 [Name]`
line per entry, or `(none)`. `/dw disable`, then `/dw whitelist list` → exactly the one disabled
refusal line and no list; `/dw enable`. `/dw get feed.whitelist` prints the list as `{n}`, its entry
count. Fail: a verb missing from help, a list printed while disabled, or a Lua error. Result: Passed (owner, 2026-11-05)

**SLASH-10. Reports go to the debug console, with one chat line (AD-79-DW, LibKa0s#79, debug-logging-§15).**
Client: both. With debug logging off (`/dw debug off`) and the debug window closed: `/dw situation` →
the debug window opens and shows `[Report] /dw situation` and the three situation lines under it;
chat shows exactly one line, `situation: 4 lines written to the debug console. Use Copy to share
it.`, and nothing else. `/dw whitelist add <an item>`, then `/dw whitelist list` → the window shows
`/dw whitelist list`, `Always watch (1)` and the item; chat shows the one pointer line. `/dw
blacklist` alone → the same for Never watch, `(none)` when empty. Press Copy → the report lines paste
as plain text. `/dw debug` still reads logging off. `/dw blacklist drop 1` → the usage line in chat,
nothing written to the window. `/dw scan` and `/dw list` still answer in chat, with no pointer. Fail:
a report printed to chat, more than one chat line, the window left closed, logging turned on, or a
Lua error. Result: passed in the client, 2026-11-19 (the owner).

## Keybindings

Item 015 (DW-KB, the 2026-10-24 keybindings, layout and strata run; launcher-§6 and options-ui-§20
at standard v2.88.0, LibKa0s v1.77.0's `O.KeybindingsTab`). SLASH-8 above was run on the earlier
shape (Key Bindings → AddOns), and these three replace its path.

**KEYBIND-1. Its own section in Options → Keybindings (SM-DW-KB1).** Client: both. Options → Keybindings → scroll
to the addon sections → a section titled `Ka0s Drop Watcher` holds one row, `Toggle drop feed`, with
no default key, and there is no blank spacer row above or in it. Drop Watcher no longer appears
under the shared *AddOns* section. A key bound before this change is still bound.
Result: passed in the client, 2026-10-24 (the owner).

**KEYBIND-2. The tab and the client's page in step (SM-DW-KB2, SM-DW-RV3).** Client: both. Settings → Ka0s Drop
Watcher → General → the strip ends with `Keybindings`. It shows the intro line, one row `Toggle drop
feed` (hover: `Shows or hides the drop feed.`) with one key button and Clear (no second key box;
LibKa0s OptionsKeybinds minor 4, DW-RV3), and `Saved for: all characters (Options -> Keybindings ->
Character Specific Keybindings)`. Bind a key on the key button → the outcome line reads `Key
bound.`, and pressing that key toggles the window; open Options → Keybindings → the same key shows
on Toggle drop feed. Bind a second key there → back on the General tab the button reads
`<first key> +1` without a `/reload`, and hovering it names both keys and says the other was set on
the game's Key Bindings page. Clear on the tab → both keys gone in Options → Keybindings. Repeat
with Character Specific Keybindings ticked → the set line reads `Saved for: this character only`,
and the same round trips hold.
Result: passed in the client, 2026-10-24 (the owner).

**KEYBIND-3. The key, Escape and combat (SM-DW-KB3).** Client: both. With a key bound, press it → the window
opens; press again → it closes. On the tab, click the key button (it reads `Press a key...`), press Escape →
the capture cancels, the old key is shown again and the Settings window stays open. Pull a training
dummy, then click the key button or Clear → nothing changes and the outcome line reads `Key bindings
can be changed after combat.`; a capture already listening when combat starts is canceled.
Result: passed in the client, 2026-10-24 (the owner).

## Frame layering

Item 030 (DW-ZS, the 2026-10-24 keybindings, layout and strata run; frame-layering at standard
v2.88.0). Every strata and level now reads `NS.Constants.LAYERS`; these are the changes a player can
see. The headless `test_layers` pins each frame's strata, level and toplevel. All four make up
SM-DW-ZS.

**LAYER-1. The window comes forward on click.** Client: both. Open another addon's or Blizzard's `MEDIUM` window
(the Group Finder, for one), then `/dw show` and drag Drop Watcher's window so it overlaps it. Click
the other window → it covers Drop Watcher's. Click anywhere on Drop Watcher's window → it comes to
the front, whole. Drag it, resize it by the grip and open a detail card → nothing has moved under
or over anything else; the grip still works.
Result: passed in the client, 2026-10-24 (the owner).

**LAYER-2. The floating Offer panel over the window's rows, under the toast.** Client: both. Make the Offer panel
float: put the window where neither side has room for it (a full-width window, or the compact window
with the screen's edges close on both sides), then press Offer on a drop of yours → the panel floats
over the window's right side, over its rows, its rows' tooltips over the panel. With `toast.enabled`
on, bring up a toast as TOAST-1 does and drag it over the floating panel → the toast draws **over**
the panel (before this change the panel covered it). Dock the panel again (move the window back) →
it sits beside the window as before.
Result: passed in the client, 2026-10-24 (the owner).

**LAYER-3. The compact Filters panel and its dropdowns.** Client: both. `/dw compact`, press Filters ▾ → the panel
opens over the window's cards. Open each of its four dropdowns → each menu opens over the panel, and
a pick filters. With the window short, so the panel reaches past its bottom edge, the part outside
the window still shows and its dropdowns still open over everything. With the Offer panel floating
(LAYER-2), open Filters → the Filters panel draws over the Offer panel.
Result: passed in the client, 2026-10-24 (the owner).
Superseded by COMPACT-11 (V89A-DW, 2026-11-06): the panel is gone; the Filters menu is the library's shared menu,
at `FULLSCREEN_DIALOG` over every tier, so it draws over the floating Offer panel and past the window's edge.

**LAYER-4. The Edit message box over the floating Offer panel.** Client: both. Tick Edit before sending
(Messages › Sending), float the Offer panel (LAYER-2), then press a member's Offer → the Edit
message box opens centered over the window and draws **over** the Offer panel, whole and clickable;
its Send and close work. Click the window behind it → the box stays over the window. Escape or close
→ it goes, the Offer panel is unchanged.
Result: passed in the client, 2026-10-24 (the owner).

## Settings layout

Item 020 (DW-LY, the 2026-10-24 keybindings, layout and strata run; options-ui-§7, §12-§16 and §21
at standard v2.88.0). Rows moved between pages and tabs and were relabeled; no stored path, default,
range or behavior changed (the headless `test_schema_rows` guard pins every path and default).
PANEL-4 and PANEL-8 above were run on the pre-020 shape (a Situations page of its own). Every check
here makes up SM-DW-LY; before starting, change a handful of settings on each page touched and note
them, and after each check `/reload` and confirm they read the same.

**LAYOUT-1. Drops, and the 2026-12-09 settings rework (DRO-L01..L03, DRO-L10, DRO-L11, DRO-L-new3; the
settings rework of 2026-12-09, `docs/settings-rework/2026-12-09/`).** Client: both. Rewritten by the settings
rework, so its earlier pass (owner, 2026-11-05) no longer stands; it owes a new sign-off. The settings list
reads General, Drops, Comparison, Messages, Window, Alerts, Profiles: no Situations page. General's strip
reads Master controls, Simulator, Skin, Keybindings on both clients (no Role tab on WoW Forever). Drops'
strip reads Situations, Quality, Items, Item lists, Retention, Rolls, and the page opens on Situations: an
`Opening and closing` heading over Auto-open the window, then Auto-close the window | Auto-close delay
(seconds); then a `Tracking` heading over the per-situation table (Situation, Track, Auto-open, Quality,
and on Retail Loot rule) with every value you had set before the update. Click Quality → the table is
gone and the In force now line is drawn, with `A situation can set a quality of its own: the Quality
column on the Situations tab.` under it. Click Items, Retention, then Situations again → the table is
there once, under Tracking, never on another tab. Hover the page's Defaults → `Restore
every Drops setting on this profile to its default: situations, quality, item kinds and item level, how long drops are kept, and rolls. The item lists are kept.` Tick Delve's Track, set Mythic+'s Loot rule to Group loot (Retail),
put an item on Always watch, press Defaults → both go back, with the Quality tab's rows; the Always
watch entry and a Window value stay. `/dw list` → the situation rows are listed in the `feed` section,
and there is no `situations` section. Untick Solo's Track, then, solo with the window open, hover the
footer's situation segment (since RX-09 the status after the strip's words, one tooltip holding every
segment's rows: FEED-105) → its Turned on in row reads `Drops > Situations`. Items: a `Kinds`
heading (not `Item kinds`) over the item kinds two to a line, `Equipment` | `Tier tokens` first, then an
`Item level` heading. Retention: the tab is still Retention; hover Keep history for → its tooltip opens
`Account-wide: shared by every profile.`; under it a line reads `N groups, M drops · kept for 90 days`, and
under that, on a line of its own, the button reads `Purge history…` (not `Clear history`), and clicking it asks `Purge the drop history on every character? This cannot be undone.`
(press No); under Session the checkbox reads `Clear this session's drops on boss kill`, ticked or not as
before. Window › Layout: hover Compact view when it auto-opens in a run → its tooltip ends `Needs
Auto-open the window (Drops > Situations).` Window › Columns: the checkboxes sit under a `Drops table`
heading (not `Shown columns`). Window › Starting view: the five checkboxes sit under a `Show only`
heading (not `View`). On WoW Forever, Comparison's strip still reads Scoring, Weights, Unwanted types,
and Scoring ends with `Role`, at the value it had on General; its tooltip ends with what Automatic picks
now. Change your group role (or leave the group), click Weights, then Scoring → the sentence follows.
Pick Tank, press Comparison's Defaults (its tooltip ends `Your role is kept.`) → Scoring's other rows
go back and Role stays Tank; `/dw list` shows `char.role` in the `comparison` section; `/dw reset
char.role` → Automatic. On Retail, Comparison's Scoring has no Role row and its Defaults tooltip has no
role sentence. `/reload` → every value you set before the check (other than the ones Defaults reset) is
unchanged.
Result: pass (owner-marked 2026-12-10)

**LAYOUT-2. General (DRO-L05, DRO-L-new1, DRO-L-new4).** Client: both. General's strip still reads Master
controls, Simulator, Keybindings. Hover the header's Defaults → `Reset the current profile to its
defaults — the same thing Profiles -> Reset Profile does. Your other profiles are not affected. Key
bindings are not changed.`; hover Master controls' Reset all settings → the same text without the
last sentence. Neither mentions `Reset every Ka0s Drop Watcher setting`. Simulator: the slider reads
`Simulation step delay (seconds)`, still 0.5 to 10 at the value you had, and its tooltip reads
`Paces /dw sim: how many seconds the simulator waits between steps as it plays. A change takes
effect from the next step.` `/reload` → the step delay and every Master controls value unchanged.
Result: passed in the client, 2026-10-24 (the owner).

**LAYOUT-3. Window (DRO-L06, DRO-L07, DRO-L15).** Client: both. Window's strip still reads Layout, Columns,
Starting view, Icons. Layout: a `Mode` heading over `Window layout` | `Compact view when it
auto-opens in a run`, then a `Tables` heading over `Row height (px)` (`Row height` until 2026-12-09) | `Font size`; every value is
what it was. With the checkbox ticked, enter a dungeon and loot so the window auto-opens → it opens
compact; hover the title bar's layout toggle → the hold line reads `until this run ends (Compact
view when it auto-opens in a run)`. Starting view: hover each of the four Show only checkboxes (View until 2026-12-09) → each
tooltip ends `With none ticked, a fresh tab lists every drop.` `/reload` → every Window value
unchanged.
Result: passed in the client, 2026-10-24 (the owner).

**LAYOUT-4. Messages (DRO-L08).** Client: Retail. Messages opens on Sending, which reads `Ask once` | `Edit before
sending` on its first line, then `Announce channel` | `Offer transmog asks`; each is ticked or set
as before. Tick Edit before sending, press a row's Ask → the Edit message box opens, as PANEL-7
describes. Auto-ask and Templates are unchanged. `/reload` → every Messages value unchanged.
Result: passed in the client, 2026-10-24 (the owner).

## Settings panel

**PANEL-1. Landing page.** Client: both. Settings → AddOns → Ka0s Drop Watcher → the logo once (not twice after
switching pages back and forth), the notes line, and the slash command list. Result: passed in the client, 2026-10-23 (the owner).

**PANEL-2. Master controls.** Client: both. General → the `Master controls` tab: Enable, General visibility,
Master scale, Master opacity (Master alpha before LibKa0s OptionsCompose minor 9), Lock frame, Debug console, Minimap button, Test mode, then Reset position
and Reset all settings. Each control changes the window at once. Result: passed in the client, 2026-10-23 (the owner).

**PANEL-3. Defaults and Reset all.** Client: both. Hide the minimap button, change the scale, press the header's
Defaults button and accept → the scale is back to 1.0 and the minimap button stays hidden. Result: passed in the client, 2026-10-23 (the owner).

**PANEL-4. Situations and Drops.** Client: Retail. The settings list shows General, Situations, Drops, Comparison,
Messages, Window, Alerts and Profiles, in that order (feedback-24; FEED-99), and every page has a tab
strip. Situations: Auto-open the window (under Opening and closing since the settings rework of 2026-12-09),
then one table (under Tracking since then), a line per situation (Situation, Track,
Auto-open, Quality, Loot rule; FEED-65); untick Delve's Track → its Auto-open, Quality and Loot rule
dim, tick it → they light; untick the master row → every Auto-open dims. Drops › Quality: switch
Minimum quality to `Match each slot` → the closing line reads `In force now: Quality: Match slot`, as the window's
filter bar does, with a line under it pointing at the Situations page's Quality column. In a dungeon
whose Quality is set on Situations, the line names it (`(Dungeon's own setting)`). Press the Drops
page's Defaults → only its rows go back (a Window value you changed stays). Result: passed in the client,
2026-10-23 (the owner), when the rows PANEL-9 now covers were dimmed rather than hidden.

**PANEL-5. Comparison.** Client: Retail. Comparison › Weights opens on your current spec in a strip of your class's
specs (no other class's), with a slider for your primary stat (no other primary), Stamina and the
four secondaries; set Haste to 1.5, switch spec in the strip, set it to 0.75, switch back → 1.5 is
kept, and `/dw get comparison.weights` reads `{2}`. Unwanted types: one checkbox per weapon type your
class uses (Shields only for a class with a shield spec); tick Daggers → `/dw get comparison.undesired`
reads `{1}`, and a dagger that drops afterwards reads `Doesn't want` for you, with the reason "You marked this item
type as not wanted for your spec." Comparison's Defaults clears both. The tabs, the strip and the
sliders cannot be used in combat (the page is covered). Result: passed in the client, 2026-10-23 (the owner).

**PANEL-6. Messages.** Client: both. Messages opens on Sending (feedback-24). Messages › Templates (board 08): the seven token chips, each with its tooltip;
the three editors with `n / 255` in their labels, counting as you type; the preview below names who
it goes to (a real drop's looter when the feed has one, else a placeholder) and follows the editor
you type in. Type `{bogus}` into Ask → the preview's status line shows it in red. (Storing, refusing
and the token chips changed with LibKa0s v1.151.0 and moved to PANEL-14.) Reset templates →
all three back to the shipped wording. With test mode on, Ask in the window sends the text you
stored (printed). Sending and Auto-ask: Auto-ask's delay and least gain are dimmed until Ask
automatically is ticked. Alerts › Toast: its rows dim until Show a toast is ticked. Result: passed in the client, 2026-10-23 (the owner).

**PANEL-7. Rows that act.** Client: both. Drops › Retention: tick Clear on boss kill, loot some trash in a dungeon,
then kill a boss → the trash drops leave the table at the kill and the boss's loot fills its own
group; a wipe clears nothing. Comparison › Scoring: wearing an heirloom in a slot, a higher drop for
that slot reads `≈` for you, its reason "The slot holds an heirloom you protect, so it is a
sidegrade."; untick Protect heirlooms → it reads `▲`. Messages › Sending: tick Edit before sending,
press a row's Ask → the Edit message box opens with the ask filled in and nothing is sent until you
press Send; an Offer panel's Offer and Announce to group open the box with the offer's and the
announcement's text; Post my tradeables still posts at once. Window › Layout: drag Row height to 32
and Font size to 15 → the rows grow and their text with them, at once, on Drops and History.
Result: passed in the client, 2026-10-23 (the owner).

**PANEL-8. The situation table never rides a released frame (DW-P21).** Client: both. Open Situations
→ the table, a line per situation. Without changing anything: close the Settings window, reopen it on
Drops → no situation table anywhere on Drops. Back to Situations → the table is there once.
Switch to General's Master controls and back three times, then open Comparison, Messages and Alerts in
turn → the table shows only on Situations, never on another tab or page, never twice, never empty;
toggle one cell → it writes, and Defaults repaints it. No Lua error throughout. Result: passed in the client, 2026-10-23 (the owner).

**PANEL-9. A mode draws its own value (LibKa0s#67, options-ui-§22).** Client: both. Drops › Quality: Minimum quality
`Fixed minimum` → Fixed minimum is drawn, live, and there is no Quality floor row. Switch to
`Match each slot` → the page redraws at once, Fixed minimum is gone and Quality floor is there, live;
`Match my gear` keeps it. Back to `Fixed minimum` → it returns with the value you left. Drops › Items:
Minimum item level `Off` → neither value row; `Absolute` → Absolute minimum alone; `Relative to my gear`
→ Levels under my average alone. `/dw set feed.minIlvl 500` under `Off` still reads back with `/dw get`.
A situation's own Quality picks them too: with Minimum quality `Fixed minimum`, set Situations › Dungeon
to `Match each slot` and come back to Quality → both Fixed minimum and Quality floor are drawn, live.
Back to `Use global` → Quality floor is gone. With Minimum quality `Match my gear` and Situations › Raid
on `Fixed minimum` → both are drawn.
Result:

**PANEL-10. A font row and a border row on the Ka0sMedia picker (the owner's ruling, 2026-11-01).** Client: both. Keep
another addon that ships AceGUI-3.0-SharedMediaWidgets enabled if you have one. Window › Layout › Tables:
untick Use the skin's font, open **Font** → the closed row sits in line with the rows around it, and the
pull-out lists every LibSharedMedia font, each in its own face. Pick one → the tables take it. Window ›
Icons: untick the skin companion, open **Border style** → the same bar, no 42-pixel tile pushing it to
the right, each pull-out row showing its swatch, and Solid listed. Pick one → the icons take it. `/reload`
→ both picks kept. With a skin that restyles the panel on, both rows wear it like the dropdowns beside
them. Fail: a plain-name list, a row out of line, or a Lua error.
Result:

**PANEL-11. LibKa0s v1.85.0, the sim checkbox re-cut (R6-RV2).** Client: Retail. Only the settings composer moved
(OptionsCompose minor 19). `/dw config` → General → Master controls draws its rows in their places, and
every other page and tab opens as before; tick and untick Test mode → it writes as before. `/dw debug` → no
Lua error at login or on any of those steps. Fail: a Lua error, or a row missing or out of place.
Result:

**PANEL-12. A note sits the row gap above what it explains (LibKa0s#127, v1.129.0, ISS-LK127).** Client: both.
`/dw config` → Messages › Templates: the line "Click a token …" has a clear gap (about one row gap, 8 px) above the
token chips, and the preview's status line (the `n / 255` count) the same gap above Reset templates, where both
sat flush. Window › Columns: the note's gap above the first checkbox is 8 px, two more than before. Drops › Item
lists: the list's description sits 8 px (was 6) above the add box. Drops › Situations: the situation table sits
8 px (was 4) under the rows above it. Nothing else moves, and no Lua error. Fail: a note touching the control under
it, a doubled gap, or a Lua error.
Result:

**PANEL-13. The settings confirmations refuse in combat (LibKa0s v1.130.0, Options minor 41, options-ui-§2).** Client:
both. `/dw config` → General, then pull a target dummy and, in combat, press Reset all settings and the page's
Defaults → no popup opens, and one gray line says settings are locked during combat. Out of combat open the Reset
all settings question, leave it up and pull again; press Yes in combat → nothing resets (the scale you set stays) and
no second gray line. Same on Drops › Retention: Purge history… in combat opens nothing, and a Purge question left open
into combat purges nothing on Yes; with History older than 14 days, set Keep history for to 14 days, pull, press Yes
→ nothing is deleted and the row reads the old window. Out of combat every one acts as before. `/dw resetall` in
combat still resets on Yes (the slash surface's own rule). `/dw debug` → `reset all settings refused (in combat)`,
`purge history refused (in combat)` and `prune history refused (in combat)` once each per combat. Fail: a popup in
combat from a settings press, anything reset, purged or deleted by a Yes in combat, our own combat sentence, or a
Lua error.
Result: pass (owner-marked 2026-12-10)

**PANEL-14. The message boxes show whether their text is saved (LibKa0s v1.151.0, options-ui-§36).** Client: both.
`/dw config` → Messages › Templates.
1. Each box has a button inside its right end that reads a check mark and `Saved`. Type in Ask → the edge turns
   orange and the button lights and reads `Save`. Click elsewhere, open another tab and come back, then close and
   open the settings → the text is there, still orange.
2. Press Enter → the edge is green for about two seconds, then plain, and the button reads `Saved`. Type again and
   press the Save button → the same. `/reload` → the saved text is there.
3. Type once more and press Escape → the saved text is back, and the `n / 255` in the label and the preview follow it.
4. Clear Ask and press Enter → it stays empty and orange, and `/dw get messages.templates.ask` still reads the saved
   text. Escape brings it back.
5. Click into Offer, then the `{item}` chip → it lands at the cursor and the box is orange; Save stores it.
6. Leave text unsaved in Ask and press Reset templates → every box reads the shipped wording, none orange.
7. Leave text unsaved in Ask, then on Profiles change to another profile and back. Again with a copy, and with a
   reset. Each time the box reads the current profile's own text.
8. With text unsaved in Ask, change the skin on General › Skin → the box, its button and its edge follow the skin and
   the text stays. On Drops › Item lists the add box has no Save button left over from Messages.
Fail: text stored without Enter or Save, unsaved text lost or shown under another profile, a state told by color
alone, a stale count after Escape, or a Lua error.
Result:

**PANEL-15. The indexing notice is on Master controls (settings review 2026-12-30, D-1).** Client: both. Before the
update, untick Announce load-time indexing in chat. After it: `/dw config` → General's strip reads Master controls,
Simulator, Window, Skin, Keybindings, with no Chat tab. Master controls' last checkbox, above Reset position and Reset
all settings, is Announce load-time indexing in chat, on a line of its own and still unticked. Hover it → the tooltip
ends `Default: on.` Tick it, get a few drops and `/reload` → one `Indexing done: drop feed ...` line in chat.
Fail: a Chat tab, the switch in two places or in none, your choice lost, or a Lua error.
Result:

**PANEL-16. Toast opacity (settings review 2026-12-30, D-2).** Client: both. `/dw test` with Show a toast on, so a
sample toast stays up. Settings › Alerts › Toast: Toast opacity is beside the toast's scale and reads 100% → the toast
looks as it did before the update. Drag it to 50% → the toast on screen turns half see-through at once, its close mark
still solid. Drag it to its left end → 10%, still visible. Untick Show a toast → the slider is dimmed. Put it back with
the page's Defaults → solid. Master opacity (General) still changes the window and not the toast.
Fail: a toast fainter than before at 100%, no change until the next toast, or a Lua error.
Result:

**PANEL-17. Toast sound and Sound channel (settings review 2026-12-30, D-3).** Client: both. Settings › Alerts ›
Toast: Toast sound and Sound channel sit under Play a sound and are dimmed until it is ticked. Tick it, leave both as
they are (Epic loot, Master), `/dw test` → the sound you always had. Open Toast sound → Epic loot first, then the shared
sounds, each with a button that plays it. Pick one, set Sound channel to Sound effects, turn test mode off and on → the
picked sound, and the game's Effects volume slider changes how loud it is. Pick Epic loot → the old sound, on the picked
channel.
Fail: another sound or volume with nothing changed, silence, a channel that does not follow its slider, or a Lua error.
Result:

**PANEL-18. Comparison's Defaults asks first (settings review 2026-12-30, D-4).** Client: both. Settings › Comparison
› Weights: change one weight. Press the page's Defaults → a question, `Reset the Comparison page to its defaults? Every
spec's stat weights and unwanted types are discarded, with the scoring settings.` No, then again and Escape → the
weight is as you set it. Defaults, then Yes → the weight is back and Scoring reads its defaults; on WoW Forever your
Role stays. In combat, press Defaults → no question, one gray line in chat. Drops' Defaults still resets at once.
Fail: a reset with no question, a weight lost on No, a question in combat, or a Lua error.
Result:

**PANEL-19. Every tooltip says its default (settings review 2026-12-30, D-6).** Client: both. Hover rows on each page
→ each one's words are followed by its default, read as the panel draws it, and then by any `Needs` line: Drops ›
Situations, Auto-close delay `Default: 10 seconds. Needs Auto-close the window.`; the table's Track box `Default:
on.`; Drops › Rolls, Side `Default: Right.`; Messages › Templates, a box shows its shipped message in quotes; Alerts ›
Upgrade glow with a style of Auto cast sparkles, Main spec speed `Default: 0.125. Needs Main spec glow.`; Alerts ›
Toast, Toast scale `Default: 100%.` On WoW Forever, Comparison › Scoring's Role says `Default: Automatic.` above what
Automatic picks now.
Fail: a row with no default, one said twice, one after its `Needs` line, or a Lua error.
Result:

**PANEL-20. The renamed rows and questions (settings review 2026-12-30, D-7 to D-13).** Client: both. None is cut off
in the panel, and each keeps the value you had: Drops › Situations, Auto-close delay (seconds); Drops › Rolls, Panel
close delay (seconds, 0 = at once); Messages › Auto-ask, Prompt delay (seconds) and Gain threshold (item levels);
Alerts › Toast, Gain threshold (item levels), Toast duration (seconds), Maximum toasts, Growth direction and Toast
scale; Alerts › Upgrade glow, Main spec speed and Main spec length (px, 0 = automatic), with the off-spec pair on
Retail; Window › Columns on Retail, Ending soon threshold (seconds, 0 = off). Hover each page's Defaults → `Restore
every <page> setting on this profile to its default: ...`. Reset all settings asks with `Everything you have configured
or added in it is discarded`; press No. With Solo's Track off, the footer's situation tooltip points at `Drops >
Situations`.
Fail: an old name, a label cut off, a value lost, or a Lua error.
Result:

## Profiles

**PROFILE-1. The Profiles page.** Client: both. Settings → Ka0s Drop Watcher → Profiles → AceDB's page draws;
create a profile, change the scale, switch back → each profile keeps its own scale. Result: passed in the client, 2026-10-23 (the owner).

**PROFILE-2. The profile verb.** Client: both. `/dw profile` lists the profiles; `/dw profile <name>` switches,
and works while the addon is disabled. Result: passed in the client, 2026-10-23 (the owner).

**PROFILE-3. The settings rows.** Client: both. `/dw list` → every setting of design spec §12.1 listed under its
page (general, feed, comparison, trade, messages, window), the two Comparison maps as `{0}`.
`/dw set feed.quality.fixed 4` → the filter bar reads `Quality: Epic+`; `/dw set feed.quality.mode
bogus` and `/dw set messages.announceChannel SAY` are refused and change nothing. `/reload` →
`/dw get feed.quality.fixed` still reads 4. Switch to a new profile → it reads 3; switch back → 4.
`/dw set global.history.retentionDays 60`, switch profile → still 60 (it is account-wide). On the
first login on this build, `/dw debug on` → one held `[Migrate] v1 -> v2` line. Result: passed in the client, 2026-10-23 (the owner).

## State

**STATE-1. Disable stands everything down.** Client: both. Open the window and turn test mode on, then
`/dw disable` → the window closes, test mode ends, `/dw show` and `/dw test` answer `Ka0s Drop Watcher
is disabled — enable it with /dw enable`; the minimap menu grays every entry but Enabled;
`/dw enable` → the window comes back. Result: passed in the client, 2026-10-23 (the owner).

**STATE-2. Launcher menu.** Client: both. Right-click the minimap button → Enabled, Locked, Test mode, Show window,
each ticking the state it shows and toggling it. Result: passed in the client, 2026-10-23 (the owner).

**STATE-3. Test mode populates every drop state.** Client: both. Solo, outside an instance and out of combat, open the
window with no drop yet → the Drops tab shows `No drops yet`,
`Loot your group receives appears here, grouped by boss.` (no button since feedback-16). Type `/dw test`
→ test mode turns on, bright-red `TEST MODE` text sits beside
the title and an amber banner (`Nothing is whispered. Combat ends it.`) above the table, both with the same
tooltip; View reads All. Two groups show, `Placeholder boss` open and `Placeholder key run` collapsed
(superseded by feedback-17, 2026-10-16: a key run and three Heroic raid bosses, each named for the real
boss or dungeon; STATE-6);
expand it (since DW-84 the items are real: see STATE-4). Across the rows: Me shows ▲ ≈ ▼, Can't use, Not
wanted and `?`, and (since feedback-19) the off-spec verdict, ▲ ≈ ▼ in cyan with the spec's name
(`▲20 Holy`, `empty ▲ Holy`; FEED-80); Them shows ▲ ≈ ▼, Can't use and `?`; Trade shows Yes, Likely, Unknown and No; Them's gear part (Their eq until DW-F1)
shows worn item levels, `empty`, `…`, `range`, `combat`, `!` and `–`, the read's age on hover; Actions shows Ask, Queued,
Asked, Retry and a dash (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72). Hover a dozen cells → each has a reason, none is blank, and the text fits its
column at the default size, which is also the least (DW-D4). Expand the head-slot row Seta looted → the
detail card names the looter's spec and `inspected 40s ago`. Click Ask on a ready row → chat prints
`Test mode, not sent: …` and the button reads Asked; nothing is whispered. Your own four samples are
Drops rows too (since DW-E2; My drops is retired): their Trade window countdowns move each second (one in
bold amber, ending soon, one estimated with `~`, one `No limit (BoE)`, one not tradeable), and Offer on the
trinket opens the panel with `+14 UPGRADE`, `+6 UPGRADE`, `EQUAL`, `NO UPGRADE`, `CAN'T USE`, `CHECKING` and
`UNAVAILABLE`; Offer and the strip's Post my tradeables print and send nothing. Drag the window and minimize it: the `TEST MODE` text stays on the title bar.
`/dw test` → the text, the banner and the rows go, View is back to Interesting and the empty state returns.
(Since DW-06 the banner is LibKa0s-Widgets' test-mode strip, anchored and tipped by Drop Watcher: FEED-100.
Since DW-10, 2026-10-23, the `TEST MODE` text shows only while the window is minimized: FEED-102.)
Result: passed in the client, 2026-10-23 (the owner).

**STATE-4. Test mode shows real items, History test data and no trailing ellipsis (DW-84).** Client: both. Solo, outside
an instance and out of combat, `/dw test` → for a moment the Drops tab may read
`Gathering real items for test mode.`, then the rows fill. Every row's icon is a real item's (no red
question mark anywhere: Item, the Me and Them icons (My eq and Their eq until DW-F1), the detail card, the Offer panel), the names are
real items of the current season's dungeons (or your own gear, with the chat line
`The Encounter Journal gave no items, so test mode shows your own gear instead.`), each in its slot (the
head row a helm, the ring rows rings), and the Ilvl column shows each item's real level: hover an item → the
game's own tooltip agrees with it. Them shows a real worn item and its level for the inspected looters.
The looter names stay invented (Seta, Butterz, …; Samplemender, Mockaxe, … since AD-87-DW, STATE-11). Every state of STATE-3 is still there. Open History → two
groups, `Placeholder key run` (a day ago) and `Placeholder boss` (two hours ago) (superseded by feedback-17,
2026-10-16: twenty-two groups over four weeks; STATE-6; thirty over ten since docs/test-sim/2026-12-30, INSIGHT-5), whose rows read Seen,
Asked, Offered, Received, Traded away, Expired and Declined, over real items. `/dw test` off → the History
tab shows your own kept groups again, untouched (none of the samples among them, after a `/reload` too). On
Drops your own sample's button reads `Offer`, with no ellipsis; an expired row's Trade window reads `Window
passed` in full (its tooltip still says `Not tradeable` and why); a `(Details)` tooltip still being read
says `1 checking`, the Offer panel's pill `CHECKING`. Look over every button and cell at the default width (also the least,
since DW-D4) → none ends in an ellipsis or is cut short. Then in a Heroic dungeon (an auto-open situation),
out of combat, with the window closed: `/dw test` → the window opens with the test rows; `/dw test` again →
the window closes (test mode opened it, even though its drops arrived first). Result: passed in the client, 2026-10-23 (the owner).

**STATE-5. One refusal line while disabled (DW-P16).** Client: both. `/dw disable` (the refusal comes before any
other check, so no drop is needed). Run
`/run LibStub("AceAddon-3.0"):GetAddon("DropWatcher").PressAsk(1)` and then `/dw scan` → each prints
exactly `Ka0s Drop Watcher is disabled — enable it with /dw enable`, byte for byte the same, never
inside `Not asked: …` and never `The addon is disabled.`. Then enter and leave combat with a training
dummy and travel to another zone without reloading → no `[DW]` chat line and no window, and nothing
in the feed changes (review C-01's in-client half). `/dw enable` after. Result: passed in the client, 2026-10-23 (the owner).

**STATE-6. Test mode's data looks like real play (feedback-17).** Client: Retail. The headless `test_test_mode_data`,
`test_sim_pool` and `test_group_place` cover the shape. Solo, outside an instance and out of combat, close
the Adventure Guide and `/dw test` → Drops shows four groups: a key run named for one of the season's
dungeons at `Mythic+ 10`, and three Heroic raid bosses, each named for a real boss of a current raid (never
`Placeholder boss`). Expand all → the key run holds two drops and each boss four or five; every drop under
a boss is that boss's own loot (open the Adventure Guide on that boss at Heroic: the items are listed
there), and the key run's are the dungeon's. Ilvl → the key run's drops read the item level a +10's
end-of-run loot has this season, and the bosses' the Heroic raid's (if the key run's drops read the base
Mythic Keystone level instead, the client ignores the journal's preview level: report it). Open the
Adventure Guide → it is where you left it (tier, instance, difficulty, filters), and the Mythic+ level the
Great Vault preview shows is unchanged. Open History → about twenty-two groups from yesterday back to four
weeks ago: Mythic+ 10 runs, Heroic dungeon bosses (one or two drops each, five people), Heroic, Mythic and
LFR raid bosses (four or five drops, twenty or twenty-five people) and world bosses with no instance and
no difficulty, the situation word `Open world group` instead. On Drops, expand any row whose Me has a
level → the detail card's `Replaces … · N` is the row's first `You` level (a ring or trinket row reads
`N/M`, M at least N), never your own equipped item's level, in both layouts (feedback-18). `/dw test` off →
your own History is back. (Since docs/test-sim/2026-12-30 the sample History has thirty groups and reaches
ten weeks back: INSIGHT-5.) Result: passed in the client, 2026-10-16 (the owner).

**STATE-7. Test mode's sample roll, and Rolling now following the feed (DW-FP17).** Client: both.
The headless `test_test_mode` and `test_window_pending` cover the shape. Solo, out of combat, `/dw
test` → above the boss groups on Drops a `Rolling now (1)` header holds one open roll on a drop of
the last sample boss: Me reads an upgrade, the count line reads three by the dice, two by the coin,
one by the pass and the rest by the hourglass (RX-06, RX-13), and the time left does not move (a
sample is never ticked). Click the row → its ROLLS box opens under it: you and eight members, each
in class color with the choice word and no number; click again → it closes. `/dw compact` → the same
roll is a card above the groups; `/dw full`. Open History → one sample group's drop keeps a roll
table: expand it → its ROLLS box lists the final numbers with the winner marked `Won`. While test
mode is on, a real roll in your group does not join the sample (Rolling now reads test mode's own
store, as Drops reads test mode's feed); `/dw test` off → the sample roll is gone and Rolling now
shows only the live rolls, none when there are none. Result:

**STATE-8. The title bar's lock button (RX-08, rolls UX ruling 8; at the top right since RX-14).**
Client: both. The headless `test_window_shell` and `test_compact_chrome` cover the toggle and its
place. Open the window → at the title bar's top right, the first of the cluster (lock, layout
toggle, minimize, close), a lock mark, dimmed while the window is unlocked; the bar's left is empty;
hover → `Lock the window`, its rows naming `/dw lock` and `Lock frame on General > Master controls`.
Click it → the mark is at full strength, the tooltip reads `Unlock the window`, the window can't be
dragged or resized, and the resize grip in the footer's corner is gone; General > Master controls'
Lock frame is ticked, and so is the minimap menu's Locked. Click again → unlocked, the grip back.
`/dw lock` and `/dw unlock` → the button follows at once. `/dw compact` → the same button in the
same place, immediately left of the layout toggle, the restriction badge (when one shows) at the
bar's left, the title clear of both, the window at its narrowest too. Minimized → no grip, locked or
not. Result:

**STATE-9. Auto-close (RX-10, rolls UX ruling 4; Review Focus 4).** Client: both. The headless
`test_window_autoclose` covers the timer. Settings › Drops › Situations → on the line beneath
Auto-open the window, Auto-close the window (ticked) and Auto-close delay (seconds) at 10, on both
clients; untick Auto-open the window → both dim; tick it again. Close the window. In a tracked
situation (a dungeon, or `/dw sim start dungeon`), let a drop open the window by itself → with
nothing rolling and no new drop, it closes about 10 seconds later. Again, and before the count runs
out another drop lands → the count starts over from it. With a roll open → the window stays while
Rolling now has the roll, and closes about 10 seconds after it ends. Auto-opened, rest the pointer
on the window → it does not close while the pointer is over it; move off → it closes about 10
seconds later. Auto-opened, click a tab, a row's button or the title bar, or drag the window → it
stays open for that show. Open the window yourself (`/dw show`, the minimap button, the key binding)
→ it never closes by itself, whatever drops then arrive. Set Auto-close delay to 30 → the next
auto-opened window waits about 30 seconds. Untick Auto-close the window → an auto-opened window
stays. In combat it closes too, with no Lua error. Result:

**STATE-10. A roll popup for a watched item opens the window (RX-16).** Client: both. The headless
`test_window_autoclose` covers the rules (its `roll open:` cases). Close the window. In a tracked
situation with Auto-open on (a dungeon in a group, or `/dw sim start dungeon` then `/dw sim roll`),
let a group-loot roll start for an item the window would show → as the Blizzard roll popup comes up,
the window opens by itself on Drops with the item in Rolling now, compact during a run as an
auto-open is; it stays while the roll runs and closes about 10 seconds after it ends (STATE-9).
With the window open on History, another roll → it keeps History. A roll for an item the feed
refuses (under the minimum quality, or a kind switched off under Drops › Items) → it opens nothing.
Untick the situation's Auto-open, or Auto-open the window → a roll opens nothing. `/reload` while a
roll is up, with the window closed → it stays closed. On WoW Forever, a master-loot corpse (you are
not the master looter) → its items wait in Rolling now with no popup and the window does not open.
On Retail, in a raid, a boss drop you are not eligible for (no popup comes up for you) that the
feed still lists → it waits in Rolling now and the window does not open (RX-20).
No Lua error throughout. Result:

**STATE-11. Test mode's people are the collection's sample characters (AD-87-DW, LibKa0s#87).** Client:
both. The headless `test_test_mode_data` covers the data (its `sample` cases). `/dw test` → every looter on
Drops and History, every name in a roster tooltip, the Offer panel's candidates, the Rolls box and the
toast is a `Sample…` or `Mock…` name: on Retail one word (`Samplemender`, `Sampleblade`, `Mockflame`,
`Samplehunter`, `Mockshield`, then the others such as `Mockaxe` or `Mockstorm`), on WoW Forever
`First Surname` (`Samplemender Mockbrook`, `Sampleblade Mockvale`, …). No name from before
(`Seta`, `Butterz`, `Kaelith`, `Littlewolf`, …) and no real realm appears. History's Character dropdown
lists you and `Samplealt`. Each class color matches the class the name had before. The older checks
above still name the samples by their old names; read them through this map: Seta → Samplemender,
Kaelith → Sampleblade, Ashveil → Mockflame, Emberclaw → Samplehunter, Rookfang → Mockshield,
Littlewolf → Mockgrove, Uniquerogue → Sampledagger, Butterz → Mockaxe, Mistveil → Samplemist,
Dawnfeather → Mockwing, Thornbrew → Samplebrew, Solenne → Samplelight, Kragmar → Mockstorm, Vexxa →
Mockveil, Brightmane → Mockdawn, Emberwick → Samplealt. On WoW Forever the five protagonists now take
the library's talent trees: Samplemender Holy (Shadow before), Mockflame Fire (Frost before),
Mockshield Protection (Arms before), Samplehunter Beast Mastery (Survival before); their Spec rows on
the detail card say so. Fail: an old or real-looking name, a name with a realm on Forever, a Lua error.
Result: passed in the client, 2026-11-19 (the owner).

**STATE-12. Test mode's others and the alt are the library's sample crowd (FB2-DW-01, LibKa0s#104).**
Client: both. The headless `test_test_mode_data` and `test_sample_names` cover the data. The five
protagonists are unchanged (STATE-11); every other name is now the library's seeded crowd
(`Sim.SampleCrowd`), so the same people turn up in the other Ka0s addons' test and sim modes. `/dw test`
→ the five as before; the others read, on Retail, `Mockrune`, `Mockcopper`, `Samplefrost`, `Mockbloom`,
`Sampleiron`, `Samplebrew`, `Mockfrost`, `Samplemarsh`, `Samplecliff` (who traded you twice, Insights'
Most generous), `Samplepalm`, `Mockelk`, `Samplealt`, `Samplecoal`, `Mocklynx`, `Mocktide`,
`Samplestep`, `Samplelight`, `Mockdawn` and `Mockscale`; on WoW Forever `First Surname` pairs such as
`Samplemarsh Mockbog`, `Mockcopper Samplecoin` and `Sampleiron Mockanvil` (the giver). Each keeps the
class color of its slot (a Monk's shoulders still read Can't use on Retail). History's Character
dropdown lists you and the alt, `Mockarrow` on Retail and `Sampleglaive` on WoW Forever. STATE-11's
names past the five (`Mockaxe`, `Mockstorm`, `Samplealt` as the alt) are retired by this check. Fail:
a name outside the `Sample…`/`Mock…` shape, two people with one name, a class color that changed for
a slot, or a Lua error. Result:

**STATE-13. Test mode's sixth boss drops a lockbox, a container, a reagent, a tradeable quest item and a catch-all item (TS-3,
docs/test-sim/2026-12-09/; DW-26B; TS-2, docs/test-sim/2026-12-30/).** Client: both. The headless `test_test_mode_data` (`the sixth boss drops a lockbox,
a container, a reagent, a tradeable quest item and a catch-all item, each feed-only with its kind word`) covers the data. `/dw test` →
Drops holds 40 drops; the sixth boss (the one with the mount, the pet and the tier token) also shows five rows
whose Me reads `Lockbox`, `Container`, `Reagent` and `Item`, in the plain tone, and in gold `Darkmoon card` on WoW Forever or `Quest item` on Retail, each someone else's, each with
the gray `No action` and no glow, and none of them toasts. Open each one's detail card → its Kind row reads
`Lockbox`, `Container`, `Reagent`, `Darkmoon card` (Retail: `Quest item`) or `Other loot`, with no Collection row. A kind the pool lacks is drawn on
another item and named for its kind (on WoW Forever, whose pool is your own gear, all but the Darkmoon card,
which is Ace of Portals once the client has loaded it). Fail: `Darkmoon card` on Retail, a
verdict or gain on one of the five, an Ask or Offer on one, a toast for one, or a Lua error. Result:

**STATE-14. Reset all settings ends test mode (TS-5, docs/test-sim/2026-12-09/).** Client: both. The headless
`test_test_mode` (`Reset all settings ends it; the picker's preview is the only test mode after`) covers it.
`/dw test` → the window fills with the samples and General › Master controls' Test mode box is ticked. Press
Reset all settings and accept the popup → test mode ends: the samples and the TEST strip go, the box unticks,
and a window test mode opened closes. If the first-run skin picker comes back (the reset makes it due again)
and turns test mode on as its preview, close the picker → test mode is off again. Fail: test mode or its
samples still on after the reset, the box ticked, or a Lua error. Result: pass (owner-marked 2026-12-10)

**STATE-15. Test mode names you by the sample "you", never your character (RV-DW, LibKa0s#138).** Client: both.
The headless `test_real_name` (the kit's real-name guard over test mode's tabs) covers it. `/dw test` → on the
Drops tab, full and compact (`/dw compact`), every drop of yours reads `Sampleself [YOU]` on Retail
(`Sampleself Mockmirror [YOU]` on WoW Forever) in your real class color, and every group header names
`Sampleself` where it named your character. History tab → the headers and a drop's detail card's Seen by read
the sample name too; open the Character dropdown → your row reads `Sampleself-Samplerealm` on Retail
(`Sampleself Mockmirror` on Forever) with your class icon, the alt reads `<alt>-Samplerealm` on Retail, and
Character: Current still keeps your groups and hides the alt's. Insights tab → the Character filter's rows read
the same. Settings › Messages → a template preview's looter is the sample name when no drop is in the feed.
`/dw test` again to end it → your real character's name is back on the Character dropdown. Fail: your
character's name or realm anywhere while test mode is on, `[YOU]` missing from your own drops, the wrong class
color, or a Lua error.
Result: pass (owner-marked 2026-12-16)

**STATE-16. A locked window hides its resize grip, through the library (R8B-GRIP, LibKa0s v1.135.0).** Client:
both. The main window is the addon's one lockable resizable window. `/dw show`, full layout, unlocked → the grip
in the footer's bottom-right corner. (1) Lock it with the title bar's lock mark → the grip is gone at once, the
footer's corner mark moves into the corner, and a press and drag on that corner does not resize the window.
Unlock with `/dw unlock` → the grip is back and the corner resizes again; lock with Settings → General → Master
controls → Lock frame and with the minimap menu's Locked → the same each time. (2) Locked, minimize the window
→ no grip; expand it → still no grip while locked; unlock → the grip is back. (3) `/dw hide`, `/dw lock`, `/dw
show` → the window opens with no grip. (4) Unlocked, hover Lock frame → its tooltip reads "Stop the frame being
dragged or resized." `/dw compact` and repeat (1) → the same. Fail: a grip drawn on a locked window, a corner that
resizes while locked, a grip back on an expand while locked, the footer's corner left empty with the grip
shown, or a Lua error.
Result: pass (owner-marked 2026-12-16)

## Compat

The seam's decisions are headless-tested (`test_compat`), on the mock's idea of the client. These
checks confirm the client facts behind them, with `/dump` in the chat box; nothing in them needs the
addon's window. Record what the client printed on each `Result:` line.

**COMPAT-1. Enum names.** Client: Retail. `/dump Enum.TooltipDataLineType.TradeTimeRemaining,
Enum.TooltipDataLineType.ItemLevel, Enum.TooltipDataLineType.ItemUpgradeLevel` → three numbers;
`/dump Enum.AddOnRestrictionState` → a table with `Inactive`, `Activating` and `Active`;
`/dump C_RestrictedActions.IsAddOnRestrictionActive ~= nil` → `true`. A nil anywhere is the
failure: name the member that is missing. Result: passed in the client, 2026-10-23 (the owner).

**COMPAT-2. The tooltip lines.** Client: Retail. Loot a tradeable BoP item in a dungeon and note its bag and slot,
then `/dump C_TooltipInfo.GetBagItem(<bag>, <slot>)` → one line whose `type` is the
`TradeTimeRemaining` number from COMPAT-1 and whose `leftText` is the trade sentence ending in a
duration such as `1 hour 59 min`. Then `/dump C_TooltipInfo.GetInventoryItem("player", 1)` → an
`ItemLevel` line; record whether it carries a numeric `itemLevel` field. And
`/dump C_Item.GetItemUpgradeInfo(GetInventoryItemLink("player", 1))` → a table with
`trackString`, `currentLevel` and `maxLevel` for a tracked helm. Result: passed in the client, 2026-10-23 (the owner).

**COMPAT-3. Pawn.** Client: Retail. With Pawn installed and loaded, `/dump PawnIsReady()` → `true` once the UI has
loaded, and `/dump PawnIsInitialized` → `nil` (Pawn keeps that flag local; the seam asks
`PawnIsReady()`). `/dump PawnFindScaleForSpec(select(3, UnitClass("player")), GetSpecialization())`
→ your spec's scale name (Pawn numbers a spec by its place in the class, not by specID). Without
Pawn, `/dump PawnIsReady` → `nil`. Result: passed in the client, 2026-10-23 (the owner).

**COMPAT-4. The optional-addon probe (DW-P20).** Client: Retail. Pawn installed and enabled, CanIMogIt not (or the
other way round). `/reload`, then `/dw debug on` (the line is said once, as logging turns on) → the
console's `[Init]` line reads `optional: Pawn loaded, CanIMogIt absent`; `/dw diagnostics` → its
`integrations` section reads `optional: Pawn=true CanIMogIt=false`. Both agree with the AddOns list; swap which addon is enabled and they follow. A
line that names neither, or one reading `unavailable` or `unreadable`, is the failure. Result: passed in the client, 2026-10-23 (the owner).

## Combat

**COMBAT-1. Loot lines mid-encounter.** Client: Retail. The question the design leaves open (spec §15): is
`CHAT_MSG_LOOT` readable during an encounter, or does it arrive secret? `/dw debug on`, then kill a
boss in a dungeon or raid with personal loot, and have a trash mob drop something mid-pull if one
will. → each loot line someone receives shows a `[PARSE]` line naming the kind (`loot`, `bonus`
or `pushed`), the link, the quantity and the looter, the boss's loot included. Then
`/dw diagnostics` → the `feed: parser hits=… ignored=… rejected=… secret=…` line. Record whether
`secret` is above 0, and if so whether the secret lines came during the pull (between the pull and
the kill) or after it: a `[PARSE] loot line skipped: secret` line marks each. A Mythic+ key run
(trash loot mid-key, the chest at the end) is the second place to record it. Result: passed in the client, 2026-10-23 (the owner).

**COMBAT-2. What the restrictions stop.** Client: Retail. `/dw debug on`, then pull a boss in a normal dungeon →
the console shows a `RES` line naming `encounter` and `canSendChat` false at the pull, and one back
to `none` when the boss dies; `/dw diagnostics` mid-fight → `restrictions: reason=encounter
canSendChat=false canInspect=false canTrade=false`. Outside any encounter but in combat →
`reason=combat canSendChat=true`. Record which `active` reasons the report lists in a dungeon out of
combat (the design expects `map` alone), and in a Mythic+ key between pulls (is `challengeMode`
there, and does `/dump C_ChatInfo.InChatMessagingLockdown()` say true?). With the window open
(`/dw show`) through the same pull → the title bar shows the orange lock badge reading `Encounter`
from the pull until the boss dies, `Combat` while fighting trash, and no badge out of combat; hovering it says which restriction is
active, and once an ask is queued (ASK-2) it reads `Encounter · 1 queued` and its tooltip lists the
ask. Result: passed in the client, 2026-10-23 (the owner).

**COMBAT-3. Combat ends test mode.** Client: both. Turn test mode on, pull a training dummy → test mode ends with
the chat line `Test mode ended: you entered combat.`; `/dw test` in combat is refused. With General
visibility `Only in combat`, the open window shows on the pull and hides when combat ends. Result: passed in the client, 2026-10-23 (the owner).

**COMBAT-4. Both combat edges announced under the Combat restriction (DW-I11).** Client: Retail. `/dw debug on`,
then pull a mob outside any encounter (a training dummy will do) so the Combat restriction type is
active → the console shows a `RES` line `restrictions <prev> -> combat/true/false/false/true
(PLAYER_REGEN_DISABLED)` as combat starts, its last field the combat flag; leave combat → a
second `RES` line ending `(PLAYER_REGEN_ENABLED)` whose signature's last field is `false`, even if
the Combat type has not lifted yet (the reason may still read `combat`). Record whether each edge
gave its own `RES` line, and whether the Combat type's own event came before or after the edge.
Result: Passed (owner, 2026-11-05)

## Diagnostics

**DIAG-1. The report.** Client: both. `/dw diagnostics` → the console opens with both markers naming Ka0s Drop
Watcher and the `identity`, `settings`, `window`, `registration` and `integrations` sections; logging
is on afterwards. `/dw debug diagnostics` writes the same report again below the first. Result: passed in the client, 2026-10-23 (the owner).

**DIAG-2. Perf.** Client: both. `/dw perf` → the step panel opens with its own close mark; run A, B and finish →
the report lists `window.refresh`, and `parse` when a loot line arrived during the run. During a
suspended run (the addon stood down by the `perf` hold, `enabled` still on), `/dw scan`, `/dw test` and
`/dw sim start dungeon` each answer `Not available during a performance capture.` and never `is
disabled — enable it with /dw enable`. Result: passed in the client, 2026-10-23 (the owner).

**DIAG-3. State and Scoring.** Client: both. In a dungeon, `/dw diagnostics` → `state: enabled=true
situation=dungeon testMode=false restriction=none queuedSends=0`; pull a boss and run it again →
`restriction=encounter`. The `scoring:` lines name the scorer setting, `pawn ready=true scale=<your
spec's Pawn scale>` with Pawn installed (`ready=false scale=none` without it), and `retries pending=0
spent=0 timer=off` out of loot. Result: passed in the client, 2026-10-23 (the owner).

**DIAG-4. Perf nesting confirmed by a capture (DW-P24, review C-04).** Client: both. DW-P22 (LibKa0s Perf 15,
`ff567d3`) and DW-P24 (`evaluate` and `quality.gate` declared within `feed.add`, `917449f`) have landed. In a
dungeon, in a group: the standard two-arm `/dw perf` protocol, the clean arm first and the suspended
arm second, no `/reload` between the arms, with at least one boss kill and its loot in the clean arm.
→ the report's nesting lines read `evaluate observed inside feed.add and at top level` and
`quality.gate observed inside feed.add and at top level` (top level is an item judged later, once it
loads). The failure is any `declares itself within feed.add — not observed` or `… but was observed
at top level` line. Read the bucket figures, not the frame-time delta. Hand the report and the JSON
dump to `/dev-copilot:wow-perf-analysis`, which records the capture as
`docs/perf-analysis/<YYYYMMDD-HHMMSS>/`; record that folder here. Result: passed in the client, 2026-10-23 (the owner).

**DIAG-5. The debug console folds to its title bar (RV133-DW; LibKa0s v1.133.0, DebugLogWindow minor
6, LibKa0s#139).** Client: both. `/dw debug on`, then `/dw debug` → the console's title bar reads, left
to right, Copy, Clear, a minimize mark, settings and close, and the minimize mark draws (never blank:
its art is on the icon line). Hover it → "Minimize window". Click it → the console shrinks to its
title bar where it stood: the log, the scroll bar, the footer and the resize grip go, the bar still
drags it. The mark now draws the expand face (never blank: `expand` is on the icon line) and hovers
"Expand window". Click it again → the log comes back at the height it had, a size you set with the grip
first included. Fail: a blank mark, a console that moves or loses its size, or a Lua error. Result: pass (owner-marked 2026-12-16)

**DIAG-6. The log over a real dungeon (debug coverage 2026-12-30, DC-1 to DC-16).** Client: both. `/dw debug on`, then
a dungeon in a group, General › Visibility on Out of combat. Pull with the window open → `window hidden: in combat
(visibility outOfCombat)`, and `window shown` after the fight, one line each. On a group roll → one `item N [link]:
open`, nothing as members roll, and one last line: `closed (won by <name>, n changes)`, `everyone passed` or `time ran
out`. While a roll is up, `/dw diagnostics` → a `pending:` line names it, its leader and `popup=yes`. Turn Auto-open
off and loot → one `no auto-open in dungeon: Auto-open is off`, not one per drop. Create a profile, switch back and
delete it → `deleted '<name>'`. Stand still for a minute → no new line.
Fail: a line per member or per drop where one is written above, a hide with no reason, a `<secret>` where a name
should be, or a Lua error.
Result:

## Degraded

**DEGRADED-1. LibKa0s missing.** Client: both. Rename `libs\LibKa0s` and `/reload` → no Lua error; one chat line
says the library is missing; `/dw show` opens the window without the skin; `/dw disable` and
`/dw enable` still work; `/dw list` says the settings CLI is unavailable. Restore the folder after.
Result: passed in the client, 2026-10-23 (the owner).

**DEGRADED-2. The toast's close degrades to nothing (DW-P21).** Client: both. With the library present, turn
Settings › Alerts › Toast › Show a toast on (it is saved). Rename `libs\LibKa0s` as in DEGRADED-1,
`/reload`, then `/dw test` → the test toast shows with Ask in its top-right corner and no close control at all:
no `×` text button. Right-click the toast → it closes. With the library restored and `/reload` → the
skinned close mark is back at the corner and Ask sits to its left. Restore the folder after. Result: passed in the client, 2026-10-23 (the owner).
**Superseded by AT-A2 (2026-10-28):** the toast's shell is LibKa0s-Toast-1.0, so without the library no
toast shows at all (DEGRADED-3). The close mark's own degradation (a Core with no close mark: Ask in
the corner, a right-click still closes) is held headless by `test_toast`.

**DEGRADED-3. No toast without LibKa0s (AT-A2).** Client: both. The headless `test_toast` (`without LibKa0s the
seam's stub answers`) and `test_surface_parity` (`the Toast stub`) cover it.

- SM-DW-AT8: with Show a toast on (saved), rename `libs\LibKa0s` as in DEGRADED-1, `/reload`, then
  `/dw test` → no toast and no Lua error; the window still shows the test drops. Restore the folder and
  `/reload`, `/dw test` → the toast is back.

Result: passed in the client, 2026-10-30 (the owner).

**DEGRADED-4. The Insights tab without LibKa0s-Charts-1.0 (DW-N2, issue #12).** Client: both. The headless
`test_window_insights` (`without LibKa0s-Charts-1.0 the bar and the strip draw and one line says
why`) and `test_surface_parity` cover it. In the client: move `libs\LibKa0s\Charts.lua` and
`libs\LibKa0s\ChartsRender.lua` out of the folder, `/reload`, `/dw debug on`, then `/dw insights` →
no Lua error; the tab shows its seven dropdowns and the strip with the period caption, and one line
reads `The charts need LibKa0s-Charts-1.0, which did not load.` The console has one line saying the
library is absent. The Drops and History tabs work as before. Restore both files and `/reload` → the
cards and charts are back. Result: Passed (owner, 2026-11-05)

## Feed

The parser's patterns, the rebuild and the secret guards are headless-tested (`test_loot_parser`),
and the feed's dedupe, grouping and gate order are too (`test_feed`); FEED-1 confirms the client's
real lines and FEED-2..6 what the feed makes of the client's real events, read through `/dw debug on`
and the `feed:` lines of `/dw diagnostics`, FEED-10..12 how the Drops table draws them
(DW-31), FEED-13..15 the detail card a row expands into (DW-32), FEED-16 the title bar side by side with Ka0s Loot History's (DW-81), FEED-17 the filter bar beside Loot History's (DW-82), FEED-18 My eq, Their eq, Usable by me, Upgrade for me and auto-open on every drop (DW-83), FEED-19 the two-Yoke regression (DW-A0), FEED-20 the multi-select View (DW-A1), FEED-21 item tooltips beside the window (DW-A2), FEED-22 the party named in every group header (DW-A3), FEED-23 the Character dropdown (DW-A4), FEED-24 the tables' font and row height beside Loot History's (DW-A8), and FEED-25 your own drops' group headers and the tooltip beside the docked Offer panel (DW-A9), FEED-26 every row tooltip at the row's top right (DW-B2), FEED-27 the filter bar's tooltips above their controls (DW-B1), FEED-28 the group headers' instance, boss, difficulty and recorder (DW-B4), FEED-29 the filter bar's tooltips near the top of the screen (DW-B5), FEED-30 a delve's header and its tier (DW-B4), FEED-31..37 feedback-4's tones, colors, Type column, labels, search box and least width (DW-D0..DW-D4), and FEED-38..47 feedback-5's chevrons and indent, Actions width, Trade window column, your own drops on Drops, the strip, the two tabs and the least width (DW-E0..DW-E4), and FEED-48..54 feedback-6's narrower Trade window, the merged Me and Them cells, the retired toggles, Offer in cyan, the (Details) tooltip, tooltips without glyph boxes and the least width 1038 (DW-F0..DW-F3). FEED-7 checks the class data (DW-10, judged by DW-11) for the one spec the client data could not
settle.

**FEED-1. The parser on real loot.** Client: both. `/dw debug on`, in a party with at least one player from
another realm, and run a dungeon. → For every loot line chat shows, the console shows one `[PARSE]`
line: your own loot as `loot <link> x1 by <You>-<YourRealm> (Player-…)`, a stack you loot as `x<n>`
with the link stopping before the count, a member's loot as `by <Name>-<Realm> (Player-…)` with the
realm spelled as the `roster:` lines spell it, a bonus roll as `bonus`, an item handed to you by a
quest or a container as `pushed`. Upgrading an item at the upgrade vendor shows `loot line skipped:
rejected` and no loot line; so does crafting an item. Roll lines (`… has selected Need for …`, `…
won …`) show nothing. `/dw diagnostics` → `feed: parser hits=<n>` matches the receipts seen and
`feed: last loot <s>s ago (chat, <kind>) by <looter>` names the last one. Then `/etrace`, filter on
`CHAT_MSG_LOOT`, and let a member loot something → the event's twelfth argument equals
`/dump UnitGUID("party1")` for that member: the parser takes it as the GUID of a looter the roster
cannot place. Record any line chat showed with no `[PARSE]` line, any
looter shown without a realm, and any quantity wrong. Result: passed in the client, 2026-10-23 (the owner).

**FEED-2. One drop per item, whatever reports it.** Client: both. `/dw debug on`, in a Normal or Heroic dungeon
with four others, and kill a boss. → Each item chat shows as looted produces one `[FEED] drop <n>:
<link> by <Name-Realm> (chat) in <boss name>` line (or `(encounter)` when the encounter's report
came first), and, when the other report arrives, one `[FEED] drop <n>: <link> also reported by
encounter` line with the same `<n>`: no item gets two `drop` numbers. `/dw diagnostics` →
`feed: drops group=<members' drops> mine=<yours>` match what chat showed, and `merged=` counts the
second reports. In a group-loot (Need/Greed) run, each won item also shows `also reported by
history` once the roll ends, never before. Record any item with two numbers, or a `merged=` of 0
after a boss whose loot chat showed. Result: passed in the client, 2026-10-23 (the owner).

**FEED-3. Groups by encounter and area.** Client: both. Same dungeon, `/dw debug on`. → Trash loot before the
first boss reads `in <dungeon name>`; the boss's loot reads `in <boss name>`, including loot that
arrives up to two minutes after the kill; trash after that reads `in <dungeon name>` again. Wipe on
a boss once → loot that follows is not filed under the boss. While a boss is up (or within two
minutes of its kill), `/dw diagnostics` shows `feed: encounter=<boss name>`; afterwards
`encounter=none`. Record any drop filed under the wrong name. Result: passed in the client, 2026-10-23 (the owner).

**FEED-4. The gates, in order, and your own drops.** Client: both. Same dungeon, Feed quality at its default
(Rare+). → An Uncommon or lower item a member loots that is not an upgrade for you shows a
`[QUAL] hidden <link>: quality <q> below 3 (fixed, belowThreshold)` line and **no** `[INSPECT]`
line for that member right after it; an Epic shows `[FEED] drop`, then an `[INSPECT] inspect
<Name-Realm>: cached` or `fresh` line within a few seconds (out of combat), then `[EVAL] re-judged
1 drops after an inspect`. A potion or a reagent shows `[FEED] hidden <link> by <name>: notWatched` (`notGear` before DW-CAT2).
An item you loot yourself shows `them=-` and a trade state judged by your own verdict (`no` when it
is an upgrade for you). Then leave the instance and, alone in the open world, loot a few items:
no `[FEED] drop` line appears outside a tracked situation (`/dw diagnostics` →
`feed: hidden ... notTracking=<n>` counts any loot seen there). Result: Passed (owner, 2026-11-05)

**FEED-5. The upgrade track on someone else's link.** Client: Retail. After FEED-2, shift-click a member's drop
(a piece with an upgrade track, from the loot window or chat) into `/dump
C_Item.GetItemUpgradeInfo(<link>)`. → A table with `trackString`, `currentLevel`, `maxLevel` and a
`trackStringID` answers for a link that is not yours; record the `trackStringID` per track name, so
`C.TRACK_TIER_BY_STRING_ID` can be filled (ITEM-2). If it answers nil, record that: the feed then
reads the track from the hyperlink tooltip's `ItemUpgradeLevel` line. Result: passed in the client, 2026-10-23 (the owner).

**FEED-6. The Mythic+ chest.** Client: Retail. `/dw debug on` and `/etrace` filtered on `ENCOUNTER_LOOT_RECEIVED`,
then time a keystone. → `/dw diagnostics` during the run shows `feed: run=<keystone dungeon
name>`. At the chest, each item shows `[FEED] drop <n>: ... in <keystone dungeon name>` (the run's
group, bosses included), and `/etrace` shows one `ENCOUNTER_LOOT_RECEIVED` per chest item: record
the first argument (the encounter id) it carries, and whether the chat line and the event both
arrive (`also reported by encounter`). Loot two minutes after completion falls back to the
dungeon's name. Result: passed in the client, 2026-10-23 (the owner).

**FEED-7. A Devourer looter.** Client: Retail. In a group with a Devourer Demon Hunter, once they are inspected
(`/dw diagnostics`'s `inspect` lines show them with `spec=1480`), `/dw add` a warglaive or a
one-handed Intellect weapon with their name, then an Intellect held-in-off-hand item. → The Them
column reads the weapon as usable (an upgrade, sidegrade or downgrade, never `Can't use`) and the
off-hand item as `Can't use`. Before the inspect, the same Intellect weapon reads `?` (the spec is
not known and Intellect suits only one Demon Hunter spec). If the item's own spec list disagrees,
the item wins: record the item and both verdicts. Result: passed in the client, 2026-10-23 (the owner).

**FEED-8. The window's shell.** Client: both. `/dw show` on a clean `/reload` → a window about 1038 × 600 (since DW-F1; 1132 from DW-E4)
with the Ka0s edge (a hard black line with a gray line inside it), the gold `Drop Watcher` title (WT-DW, 2026-12-18; WT-1)
centered on the title bar (no logo), a `Scan group` button with a people mark (since DW-G4 on the Drops
strip in both layouts: FEED-63; no Scan group in the title bar since feedback-16), a minimize mark and the close
mark; the `Drops` tab gold with a gold underline, `History` gray (two tabs since DW-E3); the filter bar reads
`View: All`, `Quality: Rare+`, `Content: This session` (`This instance` until feedback-13, FEED-75) and the `Filter looter or item…` box (no checkbox:
DW-A1 made them View values, FEED-20); the footer reads `Inspect: no group`, `No loot seen yet` (or
`Last loot …`), `Not tracking in Solo · change in settings`, `Pawn: on` or `off`, and `Sort: Newest` beside
the corner grip (superseded by feedback-10, 2026-10-14: Sort sits at the right edge of the tab's strip, the footer
keeps only its health segments; FEED-70). Hover each control → every one shows a tooltip with a reason. Click `History` → Quality
grays out (its tooltip says the tab does not use it); set Sort to Oldest there, go back to Drops → Sort
reads Newest again. Open each dropdown and press Escape → the window and the open menu both
close. Drag by the title bar and resize from the corner, `/reload` → the same place and size (the corner
will not take it narrower than 1038: FEED-37, FEED-54). In a party, `Scan group` → the chat line
`Inspecting <n> group members, one at a time.`, and within a minute the footer reads
`Inspect <n>/<n> fresh`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-9. Minimize and auto-open.** Client: both. With the window open, the minimize mark → the window shrinks
to its title bar where it stood, the mark becomes a plus; `/reload` → it comes back minimized. In a
Drag the window to the middle of the screen and minimize it again → the title bar stays exactly
where it was, and the expand grows the window downward from it. Press Alt-Z twice → the window
comes back with the UI; enter and leave combat → it stays open. On Drops open your own drop's `Offer`,
expand another row and click `Edit message`; then minimize → both close with the body. In a
Heroic dungeon with the window minimized, let a member loot an item → a `1 new` chip
appears beside the title and the window stays minimized; a double-click on the title bar expands it
and the chip goes. Superseded in part by FEED-18 (DW-83): every drop now opens it, not only the
first upgrade. In the open world solo nothing opens it. The mark's faces and words are superseded by FEED-117
(MIN-DW, 2026-12-14: the library's stock minimize mark). Result: passed in the client, 2026-10-23 (the owner).

**FEED-10. The Drops table.** Client: both. In a Heroic dungeon with the window open, let the group loot a boss →
under the filter bar a row of gold column labels (`Item`, `Ilvl`, `Slot`, `Type`, `Looter`, `Me`,
`Them`, `Trade`, `Trade window`, `Actions`; gold and Type since DW-D4 and DW-D3, Trade window since DW-E1;
`My eq` and `Their eq` merged into Me and Them since DW-F1: FEED-49), then a gold header `<boss> · Dungeon · <age> ago · <n> drops` with a gold down chevron
(DW-E0), then one row per drop, indented under the header with a muted-white chevron at its left (DW-E0:
FEED-39): the item's own icon
and its name in its quality color, its item level, its slot, its type (FEED-34), the looter's short name in
their class color, then Me and Them, each the worn item (yours, the looter's; two for a ring, trinket or
weapon) as icons with item levels, or `empty`, `…`, `range`, `combat`, `!`, then `▲`, `≈` or `▼` before
the unsigned difference (`321/308 ▼8`, a mark per worn item since FEED-92; the glyphs drawn, not boxes; FEED-49), Trade as `Yes`, `Likely`, `Unknown` or `No`, Trade window as a countdown over a
thin bar (FEED-41), and an `Ask` button or a dash (no `×` since DW-D2; superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72). An upgrade is green, a sidegrade yellow and a downgrade red, in Me and Them alike (since
DW-D0: FEED-31). With View: Interesting the rows are your upgrades plus the drops their looter has no use
for that read Yes or Likely; View: All (the default since DW-A1) lists every drop. Your own loot is
listed here too, with Offer in its Actions (since DW-E2; `feed.showOwn` is retired: FEED-42..44). Resize the
window to its narrowest (1038 since DW-F1) → no column goes, and the Ask and Offer buttons stay inside the
window. (Before DW-D4
the narrowest width shed Slot, Looter, My eq, Their eq and Ilvl in turn; the headless `test_side_cells`
pins today's order, Type, Slot, Looter, Trade window, Ilvl, Them, Trade, Me, for a row narrower than the
least.) Hover every cell, every column label
and the header → each one shows a tooltip with a reason (Trade's reads like
`Personal loot: 311 is not an upgrade over the 324 <name> wears, so they may trade it.`); no cell is blank.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-11. Headers, item buttons, compact.** Client: both. After FEED-10, kill a second boss → its group is on top and
open, the first one collapsed with a right chevron and `(collapsed)`; click each header → it opens or
collapses. Hover an item icon → the game's item tooltip with a
`Shift-click to link it in chat; ctrl-click to try it on.` line; shift-click it with the chat box open → the
link is inserted; ctrl-click it → the dressing room shows it. No row has an `×` (DW-D2 removed the dismiss:
FEED-33). Switch to the compact layout (`/dw compact`) → the table gives way to cards (COMPACT-2); set it
back. Resize the window → the Item column takes the width. Scroll with the mouse wheel when the rows pass
the bottom. Result: passed in the client, 2026-10-23 (the owner).

**FEED-12. The table's Ask button.** Client: both. In a party, on a drop that is an upgrade for you and Likely tradeable,
click `Ask` (red: your move, DW-D1) → the looter is whispered your ask template and the chat line
`Whispered <name>: [item]` appears; the button reads `Asked` with a check mark, yellow and grayed; its
tooltip says it cannot be sent twice. In a boss fight, click `Ask` on another such drop → it reads `Queued`
with an hourglass mark and the title bar's badge counts it; click it again → it is canceled and reads `Ask`;
click once more and let the fight end → it is sent and reads `Asked`. A drop with Trade `No`, or one
that is not an upgrade for you, shows a dash whose tooltip says why (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72); a drop of your own shows `Offer`
instead (since DW-E2: FEED-44). Result: passed in the client, 2026-10-23 (the owner).

**FEED-13. The detail card opens inline.** Client: both. After FEED-10, click a drop's row (anywhere but a button) → a
card opens right under it, indented with its row, and the rows below move down; the row gets a faint gold
tint and its left chevron turns up (since DW-E0 there is no chevron at the right edge: FEED-39). The card shows the item's icon and name in its quality color, then chips: the slot, the type
(Cloth, Leather, Mail, Plate, Jewelry, Trinkets, Cloak or Weapons; the `Armor type` chip until DW-D3), the
bind (BoP, BoE), the track with rank and item level (`Hero 2/6 · 311`), the primary stat, and Socket or a
tertiary stat when the item has them. Click the row again → the card closes and the rows move back. Click
another row → the card moves to it: one card at a time. Fold the row's header, or type a search that hides
the row → the card goes with it; clear the search → it comes back still open. Result: passed in the client, 2026-10-23 (the owner).

**FEED-14. Both comparisons and the trade box.** Client: both. On a drop the looter's inspect has read, the card's left
box `FOR YOU` and right box `FOR LOOTER (<NAME>)` (`FOR <NAME> (LOOTER)` until feedback-21 H5, FEED-91) each
show a verdict chip (`▲ UPGRADE`, `▼ DOWNGRADE`, …, the arrow first and the chip green, yellow or red since
DW-D0), the item it replaces with its item level and icon (`292 [icon] Old Helm` since FEED-91), `292 → 311
▲ 19` (`· +19` until FEED-91), the track change (`Champion 6/6 → Hero 2/6 ▲`), the secondary stats gained and
lost (`+130 Haste -119 Mastery`), and for you Pawn's score (or `–`, whose tooltip says whether Pawn is
loaded), for the looter their spec and `inspected 40s ago`. The values match the item tooltips the game
shows (compare each by hovering the icons). Below, the trade box shows a chip (`LIKELY TRADEABLE`), the
reason in a sentence, and `Rule: personal loot, Mythic+ · Basis: inspect 40s ago`. Hover every line and chip
→ each tooltip names it and says why; nothing is blank. Result: passed in the client, 2026-10-23 (the owner).

**FEED-15. The card's actions.** Client: both. On another player's drop that is an upgrade for you: `Ask` (`Ask <name>` until FB-DW-02) whispers
them as the row's Ask does; `Edit message` opens a small box over the window with the ask filled in and
`n / 255 bytes`; change the text and click `Send` → the edited text is whispered and the box closes; type
past 255 bytes → Send grays out; `Cancel` or Escape closes it unsent. `Link in chat` puts the item's link in
the chat box. `Retry inspect` is grayed while the looter's read is fresh (its tooltip gives the age); on a
looter whose inspect failed or ran out of range it queues them (`/dw debug on` shows the inspect). Standing
far from the looter, `Trade` reads `Trade · out of range` grayed, with the reason on hover; walk up to them
→ it lights up, and a click opens a trade window with them; in combat it reads `Trade · in combat`. There is
no `Hide this item` (DW-D2: FEED-33). On your own drop the first button is `Offer` (since DW-E2), which
opens the Offer panel, and the For the looter box's Them row reads `(Details)` (`(Multiple)` until DW-F3) with the row's tooltip;
Edit message, Retry inspect and Trade are grayed and each says why. Result: passed in the client, 2026-10-23 (the owner).

**FEED-16. The header beside Loot History (DW-81).** Client: both. Open Ka0s Loot History (`/lh`) and put the two windows
side by side. → Drop Watcher's title bar has no logo (the minimap button and the AddOns list keep it), and
its gold `Drop Watcher` title (WT-DW, 2026-12-18) sits centered on the bar in the same font as Loot History's. `/dw test`
and Loot History's test mode → each shows `TEST MODE` in bright red, the same size and color, 10px right of
its title, with no box behind it; Drop Watcher's hover still shows the test-mode tooltip. The yellow strip
under the filter bar (`TEST MODE: sample drops of real items in every state. …`) is unchanged. On the right,
the restriction badge, `Scan group`, minimize and the close mark keep their places. `/dw test` off, then
`/dw sim start key` → `SIM` in cyan, the same style and place. Minimize with a new drop pending → the
`n new` counter sits after the mode's words. Resize to the least width (1038 since DW-F1; 1132 from DW-E4, 972 from DW-D4, 520 before) with
test mode on → the title stays centered; record whether `TEST MODE` reaches `Scan group` or the restriction
badge (at that width the centered title leaves them little room). Result: passed in the client, 2026-10-23 (the owner).

**FEED-17. The filter bar beside Loot History (DW-82).** Client: both. With the two windows side by side as in
FEED-16 → Drop Watcher's search box is a flat, square-cornered box, the same dark fill, thin gray
line and height as Loot History's `Search items…` box, with its gray hint 6px in; click into it →
its line turns gold, and click away → gray again. (The `Likely tradeable only` checkbox this check
covered is a View value since DW-A1: FEED-20.) The View, Quality and Content dropdowns match Loot
History's (same flat box, chevron, font and height), 8px apart. Switch to History → the control it
does not use (Quality) grays out the same way. (Since DW-07 the search box is LibKa0s-Widgets'
SearchBox, its hint and filter Drop Watcher's: FEED-101.) Result: passed in the client, 2026-10-23 (the owner).
(Superseded by DW-10, 2026-10-23: expanded, the amber and cyan strips mark the two modes and neither word is
drawn beside the title; the words show only while minimized; FEED-102.)

**FEED-18. My eq, Their eq, the two new filters and auto-open on every drop (DW-83).** Client: both. (Since DW-F1 My eq
is the gear part of Me and Their eq of Them, and the My eq and Their eq toggles are gone: read the column
checks below against Me and Them, FEED-49 and FEED-50.) In a Heroic dungeon
with the window open, let the group loot a boss → the `My eq` column sits before `Their eq`; each row shows
the icon of what you wear in the drop's slot (two icons for a ring, trinket or one-hand weapon) with its
item level (`300/296` for two), and `empty slot` where you wear nothing. Hover a My eq icon → the game's own
tooltip for your equipped item (its enchant and gems). Swap a piece of gear → My eq follows within a second.
Their eq shows the looter's worn icon(s) and item level(s); hover the cell → its tooltip names each item and
says `Inspected 2m ago.` (or `From the inspect cache, read …`); an uninspected looter still shows `…`,
`range` or `–`. Settings › Window › Columns → untick My eq → the column goes. (Since DW-D4 the window cannot
be narrowed past the width where every column fits, so no column goes; the headless `test_window_group` pins
My eq shedding before Their eq.) Tick `Usable by me` → the rows reading Can't use or Not wanted in Me go;
tick `Upgrade for me` → only your ▲ rows stay; untick both. (Since DW-A1 these two are View values, not
checkboxes: pick them in the View dropdown, and FEED-20 covers the grayed tabs and the settings.) Close the
window, then let any member loot an item the feed shows → the window opens by itself; close it again and the
next drop opens it again; loot an item yourself → it opens too. Minimize it, let another drop come → it
stays minimized and its `n new` count rises. Untick Situations › Dungeon's Auto-open → drops no
longer open it; tick it back. Enter combat with the window closed and let an item drop → it opens with no
Lua error and no "Interface action blocked" message. `/dw sim start key` with the window closed → the
simulator's first drop opens it. Result: passed in the client, 2026-10-23 (the owner).

**FEED-19. Every drop counted: the two-Yoke regression (DW-A0, feedback-2 spec §0).** Client: both. In a Mythic+
dungeon with a cross-realm group, `/dw debug on`, View: Interesting. Let two members loot the same
item, one for whom it is an equal (sidegrade) and one for whom it is a downgrade, while it is a
downgrade for you (the owner's run: two Yokes of the Charging Bear, `Bùnian-Azralon` and
`Keghunt-Thrall`) → the debug console has an `[FEED] drop n: ... by Bùnian-Azralon` line for
each, both looters spelled as in chat; the group header reads `<run> · Mythic+ · <age> · 2 drops ·
1 shown`; hover it → the tooltip lists `Yoke of the Charging Bear (Bùnian): View: Interesting`.
Switch View to All → both rows show and the header reads `2 drops`. A boss whose every drop View:
Interesting hides → its header still shows, `n drops · 0 shown`, with no row under it; Search for
an item it does not hold → that group leaves the table. A reagent and a non-gear item
(a decor piece) in the same run → one `[FEED] hidden <link> by <looter>: notWatched` line each (`notGear` before DW-CAT2), no
row. Loot an item yourself through a quest reward → one `[FEED] refused <link>: pushed` line.
`/dw diagnostics` → its `drops` section reads `drops: hidden notWatched=2` (plus any others) and
`drops: refused pushed=1`. Result: Passed (owner, 2026-11-05)

**FEED-20. View: All by default, the checkboxes as View values (DW-A1, feedback-2 spec §1).** Client: both. On a
character whose profile never changed the View, `/dw show` → the bar reads `View: All` and no
checkbox is left on it. Open View → its rows are `View: All`, `Interesting`, `Likely tradeable`,
`Usable by me` and `Upgrade for me`, and the menu stays open as you click. Click `Likely tradeable`
→ the button reads `Likely tradeable` and only Yes or Likely rows stay; click `Usable by me` too →
`View: 2 selected`, and a row must pass both; click `Likely tradeable` again → `Usable by me`;
click `View: All` → every row comes back. Hover View → a bullet line per value (`• All: …`,
`• Interesting: …`, `• Likely tradeable: …`, `• Usable by me: …`, `• Upgrade for me: …`). Switch to
History → View stays live, `Likely tradeable` is gray in the menu and does not tick, and its
tooltip line is gray with `(not on this tab)`. Settings › Window
› Starting view (Feed › Filters until feedback-24) → four rows under View, `Interesting`, `Likely
tradeable`, `Usable by me`, `Upgrade for me`, all unticked; no Likely tradeable only row anywhere. `/dw get
feed.view.likely` → `false`; `/dw set feed.view.usable true`, `/reload`, `/dw show` → a fresh
Drops tab reads `Usable by me`; `/dw set feed.view.usable false`. On a character that had
ticked Usable by me or Likely tradeable only in the old settings (or `View: All` saved), the first
load of this version → the same choices show as View values. Result: passed in the client, 2026-10-23 (the owner).

**FEED-21. Item tooltips beside the window (DW-A2, feedback-2 spec §2).** Client: both. `/dw test`, window in the
middle of the screen. Hover an item in each place: a Drops row (icon and name), the Me and Them icons (My eq and Their eq until DW-F1), the detail card's icon, name and Replaces rows, a row of your own, the Offer panel's icon and name,
and a History row → each tooltip opens to the RIGHT of the window, its top level with the hovered
row, and covers none of the table (the Offer panel's opens to the right of the panel). Drag the
window to the screen's right edge and hover again → each opens on the LEFT of the window instead.
Set the UI scale low (or the window's Scale to 0.7) and repeat near the right edge → still beside
the window, never over it, never off screen. Hover the toast's icon → beside the toast. (Where
each tooltip sits against the row is FEED-26's since DW-B2: it rises from the row's top.) Result: passed in the client, 2026-10-23 (the owner).

**FEED-22. Group headers keep the party (DW-A3, feedback-2 spec §3; the header since DW-B4).** Client: both. In a
five-player party, run a dungeon or a key until something drops. Since DW-B4 the header itself names
only you (FEED-28). Hover the header → the tooltip's one line reads `Group: You, A, B, C, D`: your
name first, every name in its class color, a cross-realm member as Name-Realm. Have someone leave
and another join mid-run, then let a drop fall (or just wait for the roster change) → the newcomer
is added to that line, the leaver stays named. Open History → the same group's tooltip names the
same party; `/reload` → it still does. A History group kept before DW-A3 has no `Group:` line and
still reads correctly. In a raid (or `/dw test`, whose Placeholder boss is a raid of eight) → the
line names all eight (ten at most, then `+n`) (superseded by feedback-17, 2026-10-16: `Group (n)` rows naming
everyone five a row, and `/dw test`'s raid bosses are twenty; FEED-79). `/dw sim start key` (it plays on its own) → the run's
tooltip names you and the simulated group, and the simulation's History does too (procedure amended for auto-play, DW-01, 2026-10-23). Result: passed in the client, 2026-10-23 (the owner).

**FEED-23. The Character dropdown (DW-A4, feedback-2 spec §4).** Client: both. Open the window: after Content the
bar holds `Character: Current`. Open it on Drops → `Character: All`,
`Character: Current` and your own character alone, its class icon beside the name, in class color.
Loot something on this character, log on to an alt and loot something there, then open History on
the alt → `Character: Current` shows the alt's drops only; the menu lists both characters, each with
its class icon and color. Tick the main as well → the label reads `Character: 2 selected` and both
characters' groups show. Untick the alt → the label is the main's row and only its drops show. Pick
Current → exactly the alt again, and the Current row lights gold. Pick All → every group, and a group
kept before this version (no recorder) shows its rows only now (under Current or a character it
is left out, no `0 shown` header, since feedback-12 spec §1). Hover a group header while the dropdown hides
some of its drops → the tooltip names them with `Character: Current`. Turn on `/dw test` → History
lists you and `Emberwick`, and Current hides the alt's `Placeholder boss (alt)` until All (since
feedback-17 the alt's group is named for its real boss, ten days old). `/dw sim
start key` (it plays on its own) → the simulated run shows under Current on every tab (procedure amended for auto-play, DW-01, 2026-10-23). Result: passed in the client, 2026-10-23 (the owner).

**FEED-24. The tables' font and row height beside Loot History's (DW-A8, feedback-2 spec §8, FB2-9).** Client: both.
The headless `test_window_group` (`rows:`, `table: the Window page's row height`, and the Trade window
row's height) and `test_history` (`rows take the Window page's row height`) cover the same ground. On a
profile that never moved Row height or Font size, `/dw test`, then open Ka0s Loot History beside the window
→ the Drops text is the same small table font at the same size as Loot History's (compare research
`11-font-vs-loothistory.png`, where Drop Watcher's was larger), the item icon fits inside the row, and each
row is taller than Loot History's 18 pixels by the room the Trade window's countdown bar needs (since
DW-E1), the countdown and its bar never overlapping; untick Settings › Window › Columns › Trade window → the
rows are 18 pixels again; tick it back. History → 18-pixel rows. Settings › Window › Layout → Row height
reads 18 and Font size reads 0, all the way left (Default). Drag Font size to 15 → the text grows on both
tabs, the countdown included (also while it is bold amber, ending soon), and the Drops rows grow with it so
the countdown never runs into its bar (also at Font size 20 with Row height 18); drag it back
to 0 → the original size returns. `/dw get window.fontSize` → `0 (Default)`. On a profile where you had
stored another row height or font size before this version, it is unchanged. Result: passed in the client, 2026-10-23 (the owner).

**FEED-25. Your own drops' headers and the tooltip beside the Offer panel (DW-A9, feedback-2 spec §8,
FB2-10; on Drops since DW-E3).** Client: both. The headless `test_own_drops`, `test_drops_strip` and `test_window_group`
(`beside the docked Offer panel`, `a docked panel's row never opens over the window`) cover the same
ground. `/dw sim start key` and let it play until your own drops fall (procedure amended for auto-play, DW-01, 2026-10-23), or `/dw test` → your own drops
are Drops rows under the same headers as everyone's: `Den of Nalorakk · Mythic+ · 6m ago · 2 drops`, the
party in class color in the tooltip. Click a header → its rows fold away and it reads `(collapsed)`,
while the strip still counts their tradeables (FEED-45); click again → they return. Search for one
item → the header reads `n drops · 1 shown`. Open your own row's Offer panel, docked on the window's right,
then hover a row's item → the tooltip opens to the RIGHT of the panel, never over it; drag
the window toward the screen's right edge until the panel has no room beside it (or the tooltip
does not fit) → the tooltip opens on the window's LEFT. Hover an item in the panel → the tooltip
never covers the window (right of the panel, else left of the window). Close the panel and hover a
row → the tooltip is beside the window again. Result: passed in the client, 2026-10-23 (the owner).

**FEED-26. Every row tooltip at the row's top right, like Loot History (DW-B2, feedback-3 spec §2).** Client: both. Superseded by FEED-109 and FEED-110 (AD-92-DW, LibKa0s#92, 2026-11-18): every tooltip the addon places itself now goes through LibKa0s-Tooltip-1.0, by where the hovered element sits, and the corner placement below is ruled out by WowAddonStandards standalone-windows *Tooltip placement*. Kept as the record of what passed. The
headless `test_row_tooltip` covers the same ground. `/dw test`, window in the middle of the screen, Ka0s
Loot History open for comparison (research `06-loothistory-tooltip-top-right.png`). On Drops hover a
row's item, then its Looter, Me, Them and Trade cells (Me and Them holding the worn gear since DW-F1), the Ask button, then a group header
→ every tooltip's bottom-left corner sits at the hovered row's top-right corner, just outside the window's
right edge, rising above the row, never over the table (compare `04-cell-tooltip-in-row.png`, where a reason
opened over other columns). Hover your own row's Trade and Them cells and its Offer button (or the
dash; `No action` since feedback-11, 2026-10-14: FEED-72), and the strip → the same corner. On History hover each cell of a row and a header → the same. Open a
row's Offer panel (docked right) and hover a window row → the tooltip rises outside the panel's right edge;
hover a candidate's cells, pill, Offer and Trade → the same corner, never over the window. Drag the window
to the screen's right edge and repeat a few → each rises from the row's top-LEFT corner instead, just
outside the window's left edge. The column labels, the tabs, the title bar, the footer and the filter bar
keep their own anchors. Result: passed in the client, 2026-10-23 (the owner).

**FEED-27. The filter bar's tooltips open above their controls (DW-B1, feedback-3 spec §1).** Client: both. Superseded by FEED-110 (AD-92-DW, 2026-11-18): centered above the control, no longer at its corner.
The headless `test_window_shell` (its three `filter bar tooltip` cases) covers the placement math. `/dw test`, window in
the middle of the screen (research `03-view-tooltip-over-dropdown.png` shows the old overlap). Hover View,
Quality, Content, Character, the search box and the footer's Sort (the strip's since feedback-10, 2026-10-14;
FEED-70) in turn → each tooltip's bottom-left
corner sits on the control's top-right corner, the tooltip rising above the control and never covering
it; click a dropdown open while its tooltip shows → the menu is never under the tooltip. Drag the
window to the screen's right edge and hover the right-most controls → the tooltip's bottom-right
corner sits on the control's top-left corner instead, still above it. Result: passed in the client, 2026-10-23 (the owner).

**FEED-28. Group headers name where it dropped and only your character (DW-B4, feedback-3 spec §4).** Client: both.
The headless `test_group_place` covers the names and the capture. Research `07-my-drops-real-timewalking-drop.png`
shows the old header (`Commander Ri'mok · Dungeon · ... · Euthanàsia, Deathllanira, ...`) and
`08-header-roster-too-long.png` the roster crowding it. Run a Timewalking dungeon and kill a boss that
drops something → the Drops header reads `Gate of the Setting Sun · Commander
Ri'mok · Timewalking · 3m ago · 1 drop · <you>`: the instance, the boss, the client's difficulty name
(never the generic `Dungeon`), the time, the count, then only your character, in class color. Do the
same on Normal, Heroic, Mythic, in Raid Finder and in a delve → each header names that difficulty as
the client does. Finish a key and loot the chest → `<Dungeon> · Mythic+ <key level> · ... · <you>`.
Open History → the same groups read the same; `/reload` → they still do; log in on an alt and open
History with `Character: All` → a group the first character saw ends with that character's name, not
the alt's. A History group kept before this version still reads `Label · Situation · ...`. In the open
world → `Open world · Open world group` (or `Solo`). `/dw test` → the key run is a real dungeon at
`Mythic+ 10` and the boss sits in a real instance at Heroic, on Drops and History.
`/dw sim start dungeon` (it plays on its own; procedure amended for auto-play, DW-01, 2026-10-23) → the boss headers name the pool's dungeon and `Mythic`;
`/dw sim start key` → the run's header names the dungeon and `Mythic+ 12`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-29. A tooltip near the top of the screen opens below (DW-B5, feedback-3 spec §5).** Client: both. Superseded by FEED-110 (AD-92-DW, 2026-11-18): centered below the control, no longer at its corner. The headless
`test_window_shell` (its `near the top` cases) covers the placement. (The tab counts this check also
covered, `My drops · 1` and the Group drops header's `· 1 yours on My drops`, are gone since DW-E3: your own
drop is a Drops row and its header counts it with the others, FEED-46.) Solo, `/dw sim start key`, play it
to its loot step → the Drops header counts both drops, yours among them. Drag the window to the top edge of
the screen and hover
View, the search box and the footer's Sort (the strip's since feedback-10, 2026-10-14; FEED-70) → each
tooltip opens below the control, its top-left corner on
the control's bottom-right corner (its top-right on the bottom-left at the screen's right edge), never over
the control or its menu; drag the window back down → above again. Result: passed in the client, 2026-10-23 (the owner).

**FEED-30. A delve's header, and whether the client names its tier (DW-B4, feedback-3 spec §4).** Client: Retail.
The spec names `a delve tier` among the header's difficulties; offline, neither GetInstanceInfo's
difficultyName nor GetDifficultyInfo is known to give it (both are read as `Delves` for difficulty
208), so the header names `Delves` and the tier is a known limitation (ARCHITECTURE.md). The headless
`test_group_place` covers the order the two names are read in. Enter a delve at a known tier (say
Tier 8) → `/dump GetInstanceInfo()` and record its fourth return (difficultyName) and its third
(the difficulty id), then `/dump GetDifficultyInfo(<id>)`'s first. Loot something from its chest →
the Drops header reads `<Delve> · <label> · <the difficultyName recorded> · ... ·
<you>`. If either dump names the tier, the header shows it; if neither does, record that here so
the tier can be read from another source or the gap ratified. Result: passed in the client, 2026-10-23 (the owner).

**FEED-31. One tone per verdict, the arrow first (DW-D0, feedback-4 spec §0).** Client: both. The headless
`test_window_group` (its `cells: Me` and `Them column` cases), `test_compact_cards` and `test_detail_card`
cover the tones and the order. Research `05-delta-arrows-after-text.png` shows the old cells. `/dw test`,
full layout, Drops → in Me and in Them alike an upgrade reads `▲6` in green, a sidegrade `≈0` in
yellow (a yellow lighter than the gold of the headers), a downgrade `▼13` in red (unsigned, after the worn
item level, since DW-F1: FEED-49; `▲ +6` before), `Can't use` and
`Not wanted` gray, `?` muted; the arrow sits before the number, the two in the same
color (since DW-F1 after the worn icons and item level, which stay plain). Them is not inverted: the looter's upgrade is green, not amber. Hover Me and Them → neither tooltip
describes an inversion. History's Me and Them read the same way. Expand a row → the
detail card's verdict chips read `▲ UPGRADE`, `▼ DOWNGRADE`, … in the same tones. `/dw compact` → each
card's You and Them halves keep the arrow first and take the same tones. Result: passed in the client, 2026-10-23 (the owner).

**FEED-32. Action buttons colored by whose move it is (DW-D1, feedback-4 spec §1).** Client: both. The headless
`test_window_group` (`ActionTone`, `the Ask button wears its state's tone`), `test_mine_cells`
(`ToneState`), `test_own_drops`, `test_offer_panel` and `test_compact_group` cover each state. Research
`04-actions-column-uncolored.png` shows the old white column. `/dw test`, full layout, Drops → `Ask` and
`Retry` are red, `Asked` and `Queued` yellow, `Traded` green, a dash stays gray (the gray `No action` button since feedback-11, 2026-10-14; FEED-72). Expand a ready row → the
detail card's `Ask` is red; its other buttons stay white. Your own tradeable drop's `Offer` is cyan (red until DW-F2: FEED-51);
open it and offer one member → that member's `Offer` reads `Offered` in yellow, and the row's `Offer` turns
yellow too (an offer for the drop is out, whoever it went to); the panel's `Announce to group` is red, then
`Announced` (or `Queued` in a boss fight) in yellow. (Since DW-E2 the table has no Announce button: FEED-44.)
Once a drop of yours is traded away (HIST-1, or test mode's History sample) its Offer and the panel's
Announce to group are green. No button is gold. `/dw compact` → each card's Ask, and Offer on your own
card, show the same colors in each state (Offer cyan while it is your move). Result: passed in the client, 2026-10-23 (the owner).

**FEED-33. Nothing dismisses or hides a drop (DW-D2, feedback-4 spec §2).** Client: both. The headless `test_window_group`
(`no row can be dismissed`), `test_detail_card` (`no Hide this item`), `test_own_drops` and
`test_compact_group` cover it. Research `03-dismiss-column.png` shows the old × column. `/dw test`, full
layout → Drops' Actions column holds only the Ask button, Offer on your own drop (or its dash; `No action` since feedback-11, 2026-10-14: FEED-72), no `×`; the
detail card's actions are `Ask` (or `Offer`), `Edit message`, `Link in chat`, `Retry inspect` and `Trade`,
no `Hide this item`. A drop of yours that cannot be traded shows a dash whose tooltip says why (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72), and no
`Hide`; it stays listed. `/dw compact` → no card has an `×` or a `Hide`. (The My drops tab's tooltip this
check also read is gone since DW-E3.)
Turn on auto-ask (ASK-8) → its one-time notice reads
`It holds off when you ask yourself, they leave or you get the item.`, with no word of dismissing. Result: passed in the client, 2026-10-23 (the owner).

**FEED-34. The Type column (DW-D3, feedback-4 spec §3).** Client: both. The headless `test_window_group`
(`Type names the armor type`, `the Type column sits after Slot`) and `test_compact_cards` cover the values.
`/dw test`, full layout, Drops → a `Type` column sits right after `Slot`, its label gold. A head,
shoulder, chest, waist, legs, feet, wrist or hands drop reads `Cloth`, `Leather`, `Mail` or `Plate` as the
game's tooltip names its armor; a neck or ring reads `Jewelry`; a trinket `Trinkets`; a cloak `Cloak` (never
`Cloth`); a one-hand, two-hand, main-hand, off-hand weapon, a shield, a held off hand or a ranged weapon
`Weapons`; anything else (a tier token) a dash whose tooltip says why. Hover a cell → `Type: <word>` and a
reason line. History shows the same column after Slot. Settings › Window ›
Columns has a `Type` box; untick it → the column goes from Drops; tick it back. Expand a row → the
detail card's chips include the same word (no `Armor type` chip). `/dw compact` → each Drops and
History card's second line reads looter · slot · type (the trade on line 3 since feedback-20: FEED-82). Result: passed in the client, 2026-10-23 (the owner).

**FEED-35. Gold column labels (DW-D4, feedback-4 spec §4).** Client: both. The headless `test_drops_layout`
(`the column labels are gold`) covers it. Research `01-full-header-white.png` and
`02-loothistory-header-gold.png` show the old labels and Loot History's. `/dw test`, full layout, Ka0s Loot
History (`/lh`) open beside it → Drops' and History's column labels are the same gold as
Loot History's headers; the group headers stay gold, and the tabs keep their own colors. Result: passed in the client, 2026-10-23 (the owner).

**FEED-36. The search box spans to the window's edge (DW-D4, feedback-4 spec §4).** Client: both. The headless
`test_drops_layout` (`the search box spans from the bar's gap after Character`) covers the width. Research
`06-filter-textbox-gap.png` shows the old gap. Full layout → the `Filter looter or item…` box starts 8px
after the Character dropdown (the same gap as between the dropdowns) and ends at the filter bar's right
edge, with no empty space after it. Drag the corner wider and back → the box widens and narrows with the
window while you drag, not only on release. Switch tabs → the same on each. Result: passed in the client, 2026-10-23 (the owner).

**FEED-37. The window never goes narrower than its default (DW-D4, feedback-4 spec §4; the widths since
DW-E4).** Client: both. The headless `test_window_shell` (`the default size is 1038 x 600`) and `test_drops_layout`
(`at the least width no tab sheds a column`) cover the bounds. On a new profile (Settings › Profiles › New),
`/dw show` → the full window is about 1038 wide (1132 from DW-E4 to DW-F1, 972 before); drag its corner left → it stops at that
width; at it, every column of Drops and History shows, nothing is cut, and Ask stays inside the row. Widen
it and bring it back → it stops at the same width. `/dw compact` → 440 wide (380 before DW-E4); drag the
corner left → it stops at 440 (and at 520 on the right). With a profile whose stored full width is under
1038 (an older build's 972, say), `/reload` → the full window opens at 1038. Result: passed in the client, 2026-10-23 (the owner).

**FEED-38. The group header's chevron is gold (DW-E0, feedback-5 spec §0).** Client: both. The headless
`test_drops_layout` (`a group header's chevron is gold`) covers the color. Research `04-header-chevron.png` shows
the chevron the rows now reuse. `/dw test`, full layout → every Drops header's chevron (down while open,
right while collapsed) is the same gold as its text; History's headers too; `/dw compact` → the compact
headers' chevrons are gold as well. Result: passed in the client, 2026-10-23 (the owner).

**FEED-39. Each drop row's chevron, and the rows indented under their header (DW-E0, feedback-5 spec §0).** Client: both.
The headless `test_drops_layout` (the chevron and indent cases) and `test_compact_group` cover the
geometry. `/dw test`, full layout → every Drops row draws a small chevron at its left edge, before the item
icon, in a muted white (not gold, not bright white), the same on hover; it points down while the row is
closed. Click a row → its chevron points up while its detail card is open, and the card sits indented with
the row; click again → down. No chevron is drawn at the row's right edge. Each row (its stripe, its chevron
and every cell) starts about 12 pixels in from its header's left edge, so the row's chevron sits under the
header's text, not under its gold chevron; the column labels move with the rows and still sit over their
cells. History's rows draw no chevron and are not indented (they do not expand). `/dw compact` → each card
is indented the same and draws the same muted-white chevron before its item button, centered on line 1,
pointing up while its detail card is open. Result: passed in the client, 2026-10-23 (the owner).

**FEED-40. The Actions column is wide enough (DW-E0, feedback-5 spec §0).** Client: both. The headless `test_drops_layout`
(`Actions is 84 pixels`) covers the width. Research `01-actions-cramped.png` shows `Queued` filling the old
64-pixel button. `/dw test`, full layout → Drops' Ask button, in every state (`Ask`, `Asked`, `Queued`,
`Retry`, `Traded`), and Offer on your own drop (`Offer`, `Offered`), show their icon and word with room on
both sides, nothing touching the button's edge; the column label `Actions` sits over it. `/dw compact` →
each card's button is the same width. Result: passed in the client, 2026-10-23 (the owner).

**FEED-41. A Trade window column for every drop, ticking each second (DW-E1, feedback-5 spec §1).** Client: Retail. The
headless `test_window_group` (the Trade window cases), `test_mine_cells` (`TradeWindow`) and
`test_compact_group` cover the words, the estimate and the ticker. `/dw test`, full layout → a `Trade
window` column sits between Trade and Actions, its label gold, on every row, not only yours. Another
player's drop reads an estimate from when it dropped, `~1:42:10`, over a thin green bar; hover it → the
tooltip says it is estimated and names the looter, not your bags. Your own drop in your bags reads the exact
time with no `~`. A bind-on-equip drop reads `No limit (BoE)` over a full bar; a drop that cannot be traded
reads its short reason (`Bonus roll`, `Window passed`, `Their upgrade`), no bar, the whole sentence in the
tooltip; a drop still loading reads `Checking`. Watch for ten seconds → every countdown moves each second,
with no lag between rows and no frame hitch. A drop with ten minutes or less left reads its time in bold
amber, its bar amber, with no `ending soon` words in the cell; its tooltip adds `Ending soon: …`. The
countdown text and its bar never overlap (the row is taller by the bar's room). Settings › Window › Columns
→ untick Trade window → the column goes and the rows return to the row height; tick it back. In a real
dungeon, a member's drop shows the estimate too, and the column keeps moving while the window is open.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-42. Your own drop's Trade counts the upgrades (DW-E2, feedback-5 spec §2).** Client: both. (Superseded by
feedback-7, 2026-10-13: the cell reads `Yes`, the count in its tooltip; FEED-61.) The headless
`test_own_drops` (`Trade appends the upgrade count`) covers the words. `/dw test`, or `/dw sim start key` and play to its loot
step, or loot a tradeable item yourself in a group → your own drop is listed on Drops (always: no setting
hides it), and its Trade cell reads `Yes (2)` or `Likely (1)`, the count of members it would be an upgrade
for, or the bare word when it is nobody's upgrade. Hover it → the tooltip adds `Upgrades 2 members: Offer
shows who.` Settings › Window › Starting view has no `Show my own loot in Group drops` row, and a profile that had it
on loads with no error. Result: passed in the client, 2026-10-23 (the owner).

**FEED-43. Them reads (Details) on your own drop; the keep? rule (DW-E2, feedback-5 spec §2; (Details) and
one Them since DW-F1 and DW-F3).** Client: both. (Superseded by feedback-7, 2026-10-13: `(Details)` reads
`Upgrade for N`; FEED-61, FEED-62.)
The headless `test_own_drops`, `test_tip_marks` and `test_detail_card` cover the tooltip and the rule. On
your own drop that is not an upgrade for you → Them reads `(Details)` (`(Multiple)` in Them and Their eq
until DW-F1 and DW-F3), green when it upgrades at least one member, muted when nobody. Hover it → one line
per member it upgrades, biggest gain first: `Butterz wears 276 Bloodthorn Treads` then a green arrow and
`11` (FEED-52); with none, `Not an upgrade for anyone whose gear was
read.`; `n checking` while inspects run; solo, `Nobody else in your group.` On your own drop that is an
upgrade for you → Trade shows no count, Them reads `Hidden`, and the tooltip says `An upgrade for
you: nobody is offered it unless you choose to. Offer shows who it would help.` Click its Offer → the panel
opens, and from then on (this session) the count and `(Details)` are drawn. Expand the row → the detail
card's Them row reads the same, with the same tooltip. `/dw compact` → line 3's Them reads the same.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-44. Offer on your own drop, and its tones (DW-E2, feedback-5 spec §2).** Client: both. The headless
`test_own_drops` and `test_offer_panel` cover the states. Your own tradeable drop's Actions is `Offer` (cyan since
DW-F2, red before: FEED-51), not Ask; there is no Announce button in the table. Click it → the Offer panel opens for that drop (FEED-43's
reveal), and Announce to group is in the panel's footer. Offer a member from the panel → the row's Offer reads
yellow (sent or queued); once the drop is traded away (HIST-1) → green. A drop of yours that cannot be traded
shows a gray dash whose tooltip gives the reason (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72). The detail card's first button is the same Offer, the same
tone. The detail card no longer says `offer it from My drops`: its reason reads `Your own drop: Offer shows
who it would help.` Result: passed in the client, 2026-10-23 (the owner).

**FEED-45. The strip under Drops and Post my tradeables (DW-E3, feedback-5 spec §3).** Client: both. (Superseded by
feedback-7, 2026-10-13, in the full layout: the strip always shows, with Scan group beside Post, and Post
sits above Sort at its size; FEED-63. Superseded again by feedback-10, 2026-10-14: the row reads `[Post my tradeables]
[Scan group] [Sort]` on the strip; FEED-70.) The headless
`test_drops_strip` covers it. With two or more tradeable drops of your own on Drops (`/dw test`, or a
dungeon) → under the table, above the footer, a strip reads `2 tradeable · next expiry 0:08:41` with
`Post my tradeables` beside it; the next expiry moves each second, also with the drop's group collapsed.
Filter your drops out (Search for another item) → the count follows what the tab lists; with none of the
listed drops tradeable the strip goes and the table takes its room back. Click Post my tradeables → the
one-line post (ASK-7). `/dw compact` → the strip under the cards reads `2 tradeable · next 0:08:41` with a
`Post` button, the same tooltip; switch to full → the full strip again. (Superseded by feedback-15, 2026-10-16:
the compact strip is always shown and its button reads `Post my tradeables` at the full width; FEED-78.) Result: passed in the client, 2026-10-23 (the owner).

**FEED-46. Two tabs, Drops and History (DW-E3, feedback-5 spec §3).** Client: both. The headless `test_drops_strip` (`the
tabs are Drops and History`) and `test_slash` cover it. `/dw show` → the tab strip reads `Drops` and
`History` only; hover Drops → `Every drop your group receives, your own included, …`. On a profile last
left on the My drops tab, `/reload` → the window opens on Drops with no error. `/dw mine` → Drops. `/dw
help` → `mine` reads `Open the Drops tab, where your own drops are listed`. `/dw compact` → the short tabs read
`Drops` and `History`. Settings › Window › Layout › Row height's tooltip names Drops and History, and Font
size's says both tabs.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-47. The least width, full and compact, and the compact card's line 2 (DW-E4, feedback-5 spec §4; line
2 since DW-E1).** Client: both. The headless `test_drops_layout` (`at the least width no tab sheds a column`) and
`test_compact_group` (the least compact width) cover the arithmetic. FEED-37's checks at 1038 (since DW-F1: FEED-54) and 440: on
Drops at 1038, the indent, the chevron, every column at its width with Trade window and the 84-pixel Actions,
nothing shed and nothing cut. `/dw compact` at 440 → every Drops card's line 2 reads looter (a twelve-letter
cross-realm name; its ⊕ retired by feedback-20: FEED-82), slot, type and a counted trade (`Yes (2)` on your own), then on the right the
countdown and its bar, none of it cut; a drop with no countdown shows the inspect freshness there instead
(`2m`, `cached`, `…`). The countdown moves each second and turns bold amber, its bar amber, under ten
minutes. (Superseded by feedback-10, 2026-10-14: the card has no countdown or bar, the freshness is on line 1
and line 2 ends in the action button, its left pieces never cut at 440; FEED-69.) Result: passed in the client, 2026-10-23 (the owner).

**FEED-48. The Trade window column fits its widest answer (DW-F0, feedback-6 spec §0).** Client: Retail. The headless
`test_drops_layout` (`the Trade window column is its widest answer plus its bar's padding`) measures every
answer at the harness's character measure and pins 76 pixels (104 before). Research
`01-trade-window-wide.png` shows the old empty margin. `/dw test`, full layout, Drops at the default size →
the Trade window column ends a few pixels after its longest text: `~1:57:43`, `1:49:43`, `Their upgrade`,
`Your upgrade`, `No limit (BoE)`, `Bonus roll`, `Window passed`, `Legacy loot`, `Warbound`, `Not loaded`,
`Checking` and `Not tradeable` each show whole, none cut or touching Actions, with no wide empty margin after
the countdowns. Each bar spans the narrower column, its right end a few pixels short of the column's edge.
At a larger Font size (Settings › Window › Layout) record whether the longest answers still fit. Result: passed in the client, 2026-10-23 (the owner).

**FEED-49. My eq merged into Me, Their eq into Them (DW-F1, feedback-6 spec §1).** Client: both. The headless
`test_side_cells` covers the cells, the tooltip, the widths and the shed order; `test_compact_cards` and
`test_compact_group` line 3. Research `02-eq-and-verdict-columns.png` shows the four old columns. `/dw test`,
full layout, Drops → no `My eq` or `Their eq` label; Me and Them each read the worn item's icon (two for a
ring, trinket or one-hand weapon), its item level (`321`, or `321/308` for two; each with its own mark since FEED-92) in plain white, then the
verdict's glyph and the item-level difference with no sign, `▲6` green, `≈1` yellow, `▼8` red, the glyph
and number in one color and the glyphs drawn, not boxes. `Can't use` (dim red) and `Not wanted` (gray) stay words after
the gear; nothing worn reads a muted `empty` before the verdict; an unread looter's Them reads `…`,
`range`, `combat`, `!` or `–` with no `?` after it. Hover Me's icon → the game's tooltip for your equipped
item; hover Them → its tooltip lists each worn item and the inspect's age, then the verdict's reasons.
Swap a piece of gear → Me follows within a second. Your own drop's Them reads `(Details)` (FEED-52). History →
Me and Them read the verdict alone in the same unsigned form (`▼4`, `≈0`), since a kept drop holds no worn
items. `/dw compact` → line 3 reads `You 321/308 ▼8` (`You 321 ▼10 / 308 ▼8` since FEED-92) and `Them 276 ▲12` (no icons), `Them (Details)` on
your own card, `⊘ Can't use` for a worded verdict, each part in the table's tone, nothing cut at 440.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-50. The My eq and Their eq toggles are retired (DW-F1, feedback-6 spec §1).** Client: both. The headless
`test_database` (`step 7 retires window.columns.myEq and theirEq`) and `test_schema_rows` cover the
migration and the rows. Settings › Window › Columns → no `My eq` or `Their eq` checkbox; `Me` and `Them` are
there. Untick Me → the whole merged cell goes (gear and verdict); tick it back. On a profile that had My eq or
Their eq unticked, `/reload` → it loads with no error, Me and Them show the gear, and `/dw diagnostics`
reads `schema stored=7 code=7`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-51. Offer in cyan (DW-F2, feedback-6 spec §2).** Client: both. The headless `test_own_drops`, `test_detail_card`,
`test_compact_cards` and `test_offer_panel` (`each member's Offer is cyan, Offered yellow, Retry red`) cover
the tones. Research `03-offer-red.png` shows Offer in Ask's red. `/dw test` → your own tradeable drop's
`Offer` on its Drops row is cyan (a light blue-green, not the blue of a link and not the red of Ask), while
another player's `Ask` and any `Retry` stay red. Expand your own row → the detail card's Offer is the same
cyan. Open the Offer panel → each member's `Offer` is cyan; offer one → it and the row's Offer read
`Offered` in yellow; a failed offer's `Retry` is red; `Announce to group` stays red until sent. Once traded
away → green. `/dw compact` → your own card's Offer is the same cyan. Result: passed in the client, 2026-10-23 (the owner).

**FEED-52. The (Details) tooltip's lines, and the tooltip fits them (DW-F3, feedback-6 spec §3).** Client: both.
(Superseded by feedback-7, 2026-10-13: `(Details)` reads `Upgrade for N` and its tooltip is a grid with the
table's glyphs; FEED-61, FEED-62.) The
headless `test_tip_marks` (the `details:` cases) and `test_own_drops` cover the lines. Research
`04-details-tooltip-boxes.png` shows the old wrapped line with a box for the arrow. `/dw test` (or a group
with members inspected) → hover your own drop's `(Details)` on its row, its detail card's Them row and the
compact card's line 3 → one line per member it upgrades, biggest gain first, each reading `<Name> wears
<item level> <Item>` then a small green up arrow and the gain without a sign (`11`): the name in its class
color, the item in its quality color. A member wearing two rings, trinkets or one-hand weapons is named with
the lower one, the one it would replace. No line wraps: a long item name widens the tooltip instead. The
explanatory lines (the keep? rule's `Hidden`, `n checking`, `Not an upgrade for anyone whose gear was read.`,
`Nobody else in your group.`) still wrap at the usual width. Result: passed in the client, 2026-10-23 (the owner).

**FEED-53. No glyph boxes in any tooltip (DW-F3, feedback-6 spec §3).** Client: both. The headless `test_tip_marks` (its
three `audit:` cases) covers every column tip, every localized string and every test-mode tooltip on both
tabs and both layouts. `/dw test` → hover the `Me` and `Them` column labels on Drops and the `Me` and
`Them` labels on History → any verdict mark in them is a small texture (an up arrow green, a two-way mark
yellow, a down arrow red), never an empty box or a question mark. Hover a dozen Me, Them and Trade cells, the detail card's
verdict chips and their reasons, and the compact cards' line 3 → no tooltip line shows a box where a
glyph should be. The table cells and compact lines themselves still draw `▲ ≈ ▼ ⊘` in the monospace face.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-54. The least width, 1038 (DW-F1, feedback-6 spec §0-§1).** Client: Retail. The headless `test_window_shell` (`the
default size is 1038 x 600`) and `test_drops_layout` (`at the least width no tab sheds a column`) cover the
arithmetic (the comment beside `C.WINDOW.WIDTH`). On a new profile, `/dw show` → the full window is about
1038 wide; drag its corner left → it stops there. At that width every Drops column shows: the indent and
chevron, Item, Ilvl, Slot, Type, Looter, Me and Them whole with two icons, `321/308` and `Not wanted`, Trade,
the 76-pixel Trade window and the 84-pixel Actions, nothing shed, cut or overlapping; History's columns too.
A profile stored at 1132 (M14's least) keeps its width, and one under 1038 opens at 1038. Result: passed in the client, 2026-10-23 (the owner).

**FEED-55. No glyph boxes outside tooltips (DW-F5, feedback-6 spec §3).** Client: both. The default face (`GameFont*`)
has no `→` and none of `▲ ▼ ≈ ⊘ ⊕`; only text set to the monospace face draws them. The headless
`test_tip_marks` (`audit: no text in the default face carries a glyph`) walks every text test mode draws
on Drops, the detail card, the Offer panel and History, both layouts, and `test_toast` pins the toast's
line. `/dw test` → expand a row: the detail card's `FOR YOU` and looter verdict chips start with a small
arrow texture (green up, yellow two-way, red down), and the `Item level` (`292 → 311 · +19`) and `Track`
(`Champion 6/6 → Hero 2/6`, then its mark) rows show a small gray arrow texture between the values, never
an empty box (superseded by feedback-21 H5, 2026-10-18: the chips' and rows' up and down marks are the
table's monospace glyphs, `▲ UPGRADE`, `▲ 19`; the gray `→` texture stays; FEED-91). Open the Offer panel on one of your drops → the `Eq → drop` column label and its tooltip
title, and every member's eq text (`276 → 295`), show the gray arrow texture (superseded by feedback-7,
2026-10-13: the column is Their eq, in the Them cell's monospace glyphs; FEED-56). With `toast.enabled` on,
an upgrade for you that someone else loots → the toast's line reads `Looted by <name> · +n` and a green
up-arrow texture (superseded by feedback-9, 2026-10-13: the toast's verdicts are the table's monospace
glyphs, `You ▲n · Them ▼n`; FEED-66). The table cells and compact lines still draw `▲ ≈ ▼ ⊘` in the monospace face (no `⊕` since feedback-20: FEED-82). Result: passed in the client, 2026-10-23 (the owner).

**FEED-56. The Offer panel's Their eq column, and no Trade button (DW-G0, feedback-7 spec §0).** Client: both. The headless
`test_offer_panel` and `test_side_cells` (the `Offer panel's Their eq` cases) cover the cell and its widths.
Research `01-offer-panel-columns.png` and `03-offer-trade-button.png` show the old `Eq -> drop` and Status
columns and the always-gray Trade. `/dw test` → Offer on one of your sample drops → the panel's columns are
Member, Their eq and Actions, nothing else. Each Their eq cell reads like the Drops table's Them cell: the
member's worn icon(s), the item level (`276`, or `321/308` for rings, trinkets and one-hand weapons), then the
glyph and the difference without a sign in the verdict's color (`▲19` green, `≈0` yellow, `▼4` red), the
glyphs drawn, never boxes. A member who can't use it reads `Can't use` (dim red), one still being read `…`, one
never read `Unavailable` (muted), one wearing nothing there `empty`. The widest cell (`321/308 ▼13`, a mark per worn item since FEED-92, with two
icons) is not cut and does not run into Actions. Actions holds one Offer button per member (or a dash; superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72); there
is no second, grayed button. Hover Their eq → the gear grid (FEED-62) and the verdict's explanation, the
words the old pill's tooltip held. Result: passed in the client, 2026-10-23 (the owner).

**FEED-57. The Offer panel's rows: no class bar, alternating stripes (DW-G0, feedback-7 spec §0).** Client: both. The
headless `test_offer_panel` (`no class bar; every second row striped`) covers the regions. Research
`08-offer-panel-rows.png` shows the class-colored bar. `/dw test` → open the Offer panel on a sample drop with
four or more members → no colored bar at any row's start; the member's name is still in their class color;
every second row has the same faint light stripe as the main window's Drops and History rows, across the
whole row, and the two look alike side by side. Result: passed in the client, 2026-10-23 (the owner).

**FEED-58. An icon on every action button (DW-G1, feedback-7 spec §1).** Client: both. The headless `test_mine_cells`
(`action icons:` cases) and `test_drops_layout` (`every action button's icon and word fit its width`) cover the
look tables and the arithmetic. Research `04-action-buttons.png` shows Ask and Offer without one. `/dw test` →
on Drops, `Ask` shows a chat-bubble icon and your own drop's `Offer` an export (hand-out) icon (superseded by feedback-10, 2026-10-14: `external-link`, a
box with an arrow leaving it; FEED-68), each tinted
with the button's color; `Asked`, `Queued`, `Retry` and `Traded` keep theirs. The same on the compact cards
(`/dw compact`), the detail card's Ask or Offer, each member's Offer in the Offer panel (`Offer`, `Offered`,
`Queued`, `Retry` all fit their 72-pixel button, icon and word, nothing cut; 80 pixels since feedback-11,
2026-10-14, so `No action` fits: FEED-72) and Announce to group. With
`toast.enabled` on, the toast's Ask shows the chat icon too. Result: passed in the client, 2026-10-23 (the owner).

**FEED-59. Trade `No` in red (DW-G2, feedback-7 spec §2).** Client: both. The headless `test_window_group` and
`test_own_drops` cover the tone. Research `07-trade-no-gray.png` shows the gray. `/dw test` → a sample drop its
looter can't trade reads `No` in the addon's red (the red of the down arrow and Retry), not gray, in the Drops
Trade column, the History Trade column, the compact card's trade piece (`/dw compact`) and the detail card's
`NOT TRADEABLE` chip. `Yes` and `Likely` stay green and `Unknown` muted. Result: passed in the client, 2026-10-23 (the owner).

**FEED-60. Your own drop's looter `Name [YOU]` (DW-G2, feedback-7 spec §2).** Client: both. The headless `test_own_drops`,
`test_compact_cards` and `test_detail_card` cover the text. Research `09-looter-column.png` shows the plain
name. `/dw test` → each of your own sample drops reads your name in your class color and ` [YOU]` after it in
gold, in the Drops and History Looter columns and the compact card's line 2 (the detail card's Looter row
retired by feedback-20: FEED-84).
At the least width, and on a character with a long name if you have one → the name is cut first,
`[YOU]` always drawn whole; on the compact card the slot follows the mark without overlap. Result: passed in the client, 2026-10-23 (the owner).

**FEED-61. `Upgrade for N`, and Trade without its count (DW-G2, feedback-7 spec §2).** Client: both. The headless
`test_side_cells` and `test_own_drops` cover the words. Research `10-details-cell.png` shows `(Details)`.
`/dw test` → your own sample drop that upgrades two members reads `Upgrade for 2` in green in Them (the row,
the compact card's line 3 and the detail card's Them row); one that upgrades nobody `No upgrades` (muted); an
upgrade for you `Hidden` until you open its Offer panel. Trade reads `Yes` or `Likely` with no `(2)`; hover
it → the line `Upgrades 2 members: Offer shows who.` is still there. Result: passed in the client, 2026-10-23 (the owner).

**FEED-62. Columnar gear tooltips with the table's arrows (DW-G3, feedback-7 spec §3).** Client: both. The headless
`test_tip_marks` (`grid:` and `tooltip: a grid reserves a line per row` cases) and `test_side_cells` cover the
data and a headless paint; only the client lays out the font strings on GameTooltip. Research
`06-tooltip-arrow.png`, `11-details-tooltip.png` and `12-them-tooltip.png` show the old run-on lines. `/dw
test` → hover your own drop's `Upgrade for 2` → one row per member, biggest gain first, in four aligned
columns: the name in class color, the worn item level, the worn item in its quality color, then `▲` and the
gain, glyph and number both green, the `▲` the table's glyph (not a thin texture arrow, never a box). Each
column starts at the same x on every row, with a clear gap between columns, and the tooltip is wide enough
for the widest row. Hover Them on another player's drop → one row for the looter (two for rings, trinkets or
one-hand weapons, the arrow on the lower, the other's last column empty; `empty` muted for a slot worn
empty), then the read's age and the verdict's reasons as before, with no `X wears` or `Item level A against
B` lines. Hover Me → the same with `You`. The Offer panel's Their eq and the detail card's verdict chips too.
Then hover an item icon, a column label and another addon's frame → no leftover grid text in those
tooltips. Result: passed in the client, 2026-10-23 (the owner).

**FEED-63. Post my tradeables above Sort, Scan group beside it (DW-G4, feedback-7 spec §4).** Client: both. (Superseded by
feedback-10, 2026-10-14: Sort leaves the footer for the strip, which reads `[Post my tradeables] [Scan group]
[Sort]`, and Scan group keeps its place beside Sort while Post is hidden; FEED-70.) The headless
`test_drops_strip` (`Post my tradeables is Sort's size`, `the slots, pure`, `full layout, nothing tradeable`)
covers the geometry. Research `13-post-and-sort.png` and `14-scan-group-button.png` show the old places. `/dw
test` in the full layout → Post my tradeables is exactly as wide and as tall as the footer's Sort dropdown,
its right edge on Sort's, directly above it; Scan group sits just left of it (about 8 pixels), the same
height, and works (`/dw debug on` shows the scan). The title bar has no Scan group; the orange restriction
lock (under a boss's chat lockdown) sits beside the layout toggle. With drops listed but nothing of yours
tradeable (out of test mode and a group, `/dw sim start dungeon`, then `/dw sim loot 2` until none lands on
you) → the strip still shows, with no summary, Post gone and Scan group in Post's place above Sort. On History → no Scan group. `/dw compact` → the title bar's Scan group icon is back and
the shortened strip is unchanged. (Superseded by feedback-15, 2026-10-16: Scan group is Post's width, the
row reads `[Post my tradeables] [Scan group] [Expand all] [Sort]`; FEED-78. Superseded by feedback-16: the
title bar has no Scan group in compact either, it is the compact strip's icon; COMPACT-9.) Result: passed in the client, 2026-10-23 (the owner).

**FEED-64. The empty state's buttons centered as a pair (DW-G4, feedback-7 spec §4).** Client: both. The headless
`test_window_group` (`the empty state's two buttons are centered as a pair`) covers the arithmetic. Research
`15-empty-state-full.png` and `16-empty-state-compact.png` show the pair pushed left. With no drop at all
(out of test mode, `/dw clear`) → `No drops yet`, its line, then `Preview with test data`
and `Scan group` side by side with a small gap, the pair's middle under the text's middle, in the full and
the compact layout. **Superseded by feedback-16 (2026-10-16):** the empty state has no button; COMPACT-9
checks it. Result: passed in the client, 2026-10-23 (the owner).

**FEED-65. When to show as one table (DW-H0, feedback-8 spec §0).** Client: both. The headless `test_settings_pages`
(the `when to show:` cases) covers the rows, the paint, the writes, the dimming, Defaults, a profile switch
and the re-hosting. Research `docs/superpowers/research/2026-10-13-feedback-8/01-when-to-show-today.png`
shows the old blocks, `02-loothistory-price-sources.png` the look. Open Situations → Auto-open
the window at the top, then one table: gold, left-aligned headers Situation, Track, Auto-open and Quality in
a band, then one line per situation in order (Mythic+ first, Solo last), every second line faintly striped,
the checkboxes the panel's gold tick and the Quality dropdowns sized to their column, nothing clipped or
overlapping. Hover a Track, Auto-open or Quality cell → its row's label and tooltip; hover a name → the
situation. Untick Delve's Track → its name grays and its Auto-open and Quality dim; tick it → they light, and
`/dw get situations.delve.track` follows each click. Set Dungeon's Quality to a mode → `/dw get
situations.dungeon.quality` reads it. Untick Auto-open the window → every line's Auto-open dims; tick it →
they light (an untracked line's stays dim). `/dw set situations.raid.track false` with the page open → Raid's
line repaints. Switch to Master controls and back, close and reopen the panel, and switch to another page and
back → the table draws once, in place, with no stray copy on another tab or page. Change a few cells, press
the header's Defaults and accept → the table shows the defaults (Mythic+, dungeons and raids tracked and
auto-opening, Raid Finder tracked only, the rest off, Quality `Use global`). Switch profile on the Profiles
page and return → the table shows that profile's values. Result: passed in the client, 2026-10-23 (the owner).

**FEED-66. The toast as four rows beside a four-row icon (DW-I0, feedback-9 spec §0).** Client: both. The headless
`test_toast` (`Compose answers the four rows' parts`, `the longest rows fit at Toast.WIDTH`, `the four rows
beside a four-row icon, painted` and the right-click cases) covers the parts, the paint and the widths.
Research `docs/superpowers/research/2026-10-13-feedback-9/01-toast-today.png` shows the old line, cut at
`Likely trad…`, and `02-table-verdict-marks.png` the Me and Them cells' look. Settings › Alerts › Toast ›
Show a toast on, then `/dw test` → the toast is 350 pixels wide and its item icon spans all four rows (about
56 pixels square, the toast's insets even all round; superseded by DW-05, 2026-10-30: 426 wide, a 68-pixel
icon, 90 tall; TOAST-8). Row 1: `Big upgrade for you` in gold, Ask and the close
mark at its right. Row 2: the item's name in its quality color (purple for epic), then its item level in
smaller gray text; with a long name the name is cut, never the level. Row 3: `Looted by Seta`, the name in
its class color, then `You ▲19` and `Them` with its verdict, each glyph (`▲`, `≈`, `▼`) drawn in the
monospace face, never a box, glyph and number in one tone (green upgrade, yellow sidegrade, red
downgrade); a verdict in a word (`Can't use` dim red, `Not wanted` gray, `?` muted) reads with no glyph; `You`, `Them` and
the `·` separators muted; no signed `+19` and no texture arrow. Row 4: `Likely tradeable` in green then the
reason in gray (`not an upgrade for Seta`), cut with `…` only at the right inset; hover the toast → its
tooltip is the Trade cell's, with the full reason. Rows 2 to 4 run to the right inset and nothing overlaps
Ask or the close mark. Right-click anywhere on the toast, the icon included → it goes, as the close mark
does, and the drop does not toast again; a left-click keeps it, and in test mode the left button still
drags it. Result: passed in the client, 2026-10-23 (the owner).

**FEED-67. The downgrade glyph is filled (DW-J0, feedback-10 spec §0).** Client: both. The headless `test_window_group`
(`cells: Me shows ▲ ≈ ▼`), `test_tip_marks` (the arrow cell), `test_toast`, `test_compact_history` and
`test_compact_modes` cover the glyph's text. Research `docs/superpowers/research/2026-10-14-feedback-10/01-hollow-down-arrow.png`
shows the old hollow `▽`. `/dw test` → every downgrade in the Drops table's Me and Them cells reads a filled
`▼` before its difference (`321/308 ▼8`; a mark per worn item since FEED-92), in red and the monospace face, never a box, the same height and
weight as `▲` beside it; History's Me and Them (`▼4`) the same. `/dw compact` → line 3's downgrades read `▼`
on Drops and History cards. Hover a Me or Them cell → the tooltip grid's arrow column draws `▼` too. Open the
Offer panel on one of your drops → Their eq's downgrades read `▼`. With `toast.enabled` on → the toast's row 3
reads `Them ▼13` for a downgrade. The texture marks (the detail card's `DOWNGRADE` chip, the legends) are the
solid arrow as before. Result: passed in the client, 2026-10-23 (the owner).

**FEED-68. Offer wears `external-link` (DW-J1, feedback-10 spec §1).** Client: both. The headless `test_mine_cells` (`action
icons:` cases), `test_own_drops` and `test_offer_panel` (`each member's Offer is cyan`) cover the look tables.
Research `02-offer-icon.png` shows the old `export` icon and `05-offer-icon-options.png` the options the owner
chose from. `/dw test` → your own drop's `Offer` on its Drops row shows a box with an arrow leaving it,
tinted cyan with the button; the same on its compact card (`/dw compact`), on the detail card's Offer (its Trade
beside it keeps the two opposing arrows, a different mark) and on each
member's Offer in the Offer panel, the 72-pixel button (80 since feedback-11, 2026-10-14: FEED-72) still fitting icon and word. `Queued`, `Offered`,
`Traded` and `Retry` keep their own icons; Ask keeps its chat bubble. Result: passed in the client, 2026-10-23 (the owner).

**FEED-69. The compact card, simplified (DW-J2, feedback-10 spec §2).** Client: both. The headless `test_compact_cards` (`no
trade window on the card`), `test_compact_group` (`no card shows a trade window`, `a second's tick leaves the
cards as they are`, `at the least width line 2's pieces end before the action button`) and
`test_compact_history` cover the pieces and their places. Research `03-compact-cards.png` shows the old cards.
`/dw test`, `/dw compact` at 440 → each Drops card's line 1 reads the item level then, a small gap after it,
the name in its quality color (`292 Item name`); with a long name the name is cut, never the level; no item
level at the right; the inspect freshness follows the name in brackets, dimmed (`(2m)`, `(cached)`, `(…)`;
no `(…)` since feedback-11, 2026-10-14, Them's `…` says it: FEED-71),
and is left out where there is nothing to say (your own drop: no `–`), a long name cut before it. Line 2:
looter · slot · type (trade on line 3 since feedback-20: FEED-82), then the action button at the right (Ask, Offer on your own, their states); with
no action the slot is empty, hovering it still says why (superseded by feedback-11, 2026-10-14: the gray
`No action` button with its reason; FEED-72); nothing overlapping at 440 with a twelve-letter
cross-realm looter.
No card shows a trade window countdown or bar, your own drops included; the full table's Trade window column
and the strip's `next 0:08:41` still tick. Line 3: `You` and `Them` in gold, Them a short gap (about 12
pixels) after You's last piece rather than at mid-card (`You 321/308 ▼13   Them 298/296 ⊘ Can't use`; You a mark per trinket since FEED-92). On
History → the same line 1 with the outcome at the right, the time on line 2, line 3 the same (since FEED-103,
Trade on line 3 and You and Them on line 4 on both tabs, History's outcome and time at the right of lines 2
and 3). Result: passed in the client, 2026-10-23 (the owner).

**FEED-70. Sort on the tab's strip (DW-J3, feedback-10 spec §3).** Client: both. The headless
`test_drops_strip` (`one row, right-aligned`, `Sort follows the active tab`, `the slots, pure`,
`full layout, nothing tradeable`) and `test_compact_chrome` (`the full layout takes every control
back`) cover the anchors. Research `04-strip-sort.png` shows Sort in the footer. `/dw test` in the
full layout → the Drops strip reads, at its right, `[Post my tradeables] [Scan group] [Sort]`, about
8 pixels apart, Sort at the strip's right edge, Post as wide and tall as Sort; the footer holds only
its health segments, nothing beside the corner grip (since RX-09 there is no separate footer bar:
the status rides the strip after its words and the grip sits in the band's corner, FEED-105). With
nothing of yours tradeable (as FEED-63) → Post is gone and Scan group stays beside Sort, nothing
slides. Click History → Sort is at the right edge of History's strip, Clear history just left of it;
set Sort to Oldest there, back to Drops → Sort is on the Drops strip again and reads Drops' own
value. `/dw compact` → Sort is in the Filters menu, Clear at the History strip's right edge; `/dw
full` → Sort back on the active tab's strip. Hover Sort → its tooltip opens above it. **Superseded
by feedback-15 (2026-10-16)** (DW-Q2, DW-Q3): Expand all / Collapse all sits between Scan group and
Sort on Drops and beside Sort on History, and Clear history left both strips for Settings › Window ›
Layout (Drops › Retention since feedback-24); FEED-78 and HIST-6 check that. Result: passed in the
client, 2026-10-23 (the owner).

**FEED-71. Pending once, and the card's full width (DW-K0, feedback-11 spec §0).** Client: both. The headless
`test_compact_cards` (`the freshness mark is bracketed, and left out where there is nothing to say`),
`test_compact_modes` and `test_compact_group` (`at the least width line 3's fullest halves fit`) cover the mark
and the bound. Research `docs/superpowers/research/2026-10-14-feedback-11/01-pending-twice.png` shows `(…)`
after the name and `Them …` on the same card. `/dw test`, `/dw compact` at 440 → a Drops card whose looter's
read is still pending shows nothing after the name, while its line 3 reads `Them …`; the other freshness marks
still follow the name in brackets, dimmed: `(2m)`, `(cached)`, `(range)`, `(combat)`, `(!)`. A card with a long
Them half (two worn items and a worded verdict) has its last piece cut with `…` at the card's right inset,
never running past the card's edge or under the scroll bar; line 1's long name likewise runs to the right
inset before it is cut. Line 2 alone stops short of the action button. Result: passed in the client, 2026-10-23 (the owner).

**FEED-72. No action (DW-K1, feedback-11 spec §1).** Client: both. The headless `test_window_group` (`a drop with no ask
offered shows the gray No action button with its reason`), `test_compact_group` (`no ask offered shows No action
and why`), `test_detail_card`, `test_own_drops`, `test_offer_panel` and `test_drops_layout` (`every action
button's icon and word fit its width`) cover the look and the fit. `/dw test`, full layout, Drops → every row
with no action (Trade `No`, a bonus roll, not an upgrade for you, the looter unknown, your own drop that cannot
be traded) shows, in Actions, a gray `⊘ No action` button, dimmed like a disabled button, where a dash was;
clicking it does nothing; hovering it shows a tooltip titled `No action` with the reason. The icon and word fit
the 84-pixel button, nothing cut. Expand such a row → the detail card's first action is the same gray
`No action` (no disabled `Ask` or `Offer`). `/dw compact` → the same card's line 2 ends in the gray `No action`
button, never an empty slot, with the same tooltip. Open the Offer panel on one of your drops → a member it is
no upgrade or equal for shows the gray `No action` in Actions, its tooltip the reason, fitting the 80-pixel
button; an untradeable drop of yours shows it on every member's row. Result: passed in the client, 2026-10-23 (the owner).

**FEED-73. History's outcomes in the action buttons' colors (DW-L0, feedback-12 spec §0).** Client: both. The headless
`test_history` (`each row's outcome painted`), `test_compact_cards` (`every History outcome keeps its word and
tone`) and `test_compact_history` cover the tones. `/dw test`, History, full layout → the Outcome column reads
`Asked` and `Offered` in yellow, `Received` and `Traded away` in green, `Expired` in red, `Seen` and `Declined`
in gray (the No action gray), the same colors as the action buttons on Drops. `/dw compact` → each History card's
outcome at line 1's right in the same colors (line 2's right since FEED-103). Result: passed in the client, 2026-10-23 (the owner).

**FEED-74. No `0 shown` header where Character or Content left a group empty (DW-L1, feedback-12 spec §1).** Client: both.
The headless `test_char_filter` (`a group Character and Content leave empty shows no header, full or compact`)
and `test_window_group` (`KeepsHeader`) cover it. With History holding groups kept before the Character dropdown
(no recorder) or seen by an alt: History, `Character: Current`, `Content: All` → no header reads `· 0 shown`,
only groups with a drop shown are listed; the footer still counts every kept group. `/dw compact` → the same.
`View: Interesting` hiding a group's every drop → its header still shows, `n drops · 0 shown`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-75. Each tab's default filters (DW-M0, feedback-13 spec §0).** Client: both. The headless `test_window_shell` (`each tab
opens on its own defaults`), `test_sim_e2e` and `test_compact_chrome` cover it. On a profile that never changed
Settings › Window › Starting view › Content: `/reload`, `/dw` → Drops reads `View: All`, `Quality: Rare+`, `Content: This session`,
`Character: Current`. Select History → `View: All`, `Quality: Rare+` grayed, `Content: All`, `Character: All`, and
every character's groups are listed. Back to Drops → its own values again. `/dw compact` → History's Filters
button reads `Filters` with no count; pick `Character: Current` there → `Filters · 1`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-76. No Lua error from a gear tooltip in combat (DW-N0, feedback-14 spec §0).** Client: both. The headless
`test_tip_marks` (`a secret width or line count in combat`) covers it. In a dungeon or raid, with BugSack on: let
another player loot a drop during a pull, then hover its Me and Them cells (and a compact card's You and Them)
while still in combat → the gear grid shows, its columns perhaps a little wider than out of combat, and BugSack
records nothing from `TipGrid.lua`. Hover again out of combat → the columns fit as before. Result: passed in the client, 2026-10-23 (the owner).

**FEED-77. Content per tab (DW-Q1, feedback-15 spec §1).** Client: both. The headless `test_content_tabs`, `test_compact_chrome`
and `test_compact_modes` cover it. `/dw` → open Drops' Content → `This instance` and `This session` only; hover
it → the tooltip names This instance (since you entered this instance or started this key), This session (since
you logged in; a /reload keeps them) and All (History only). Select History, open Content → `This instance`,
`This session` and `All`, the tab still on `All`, the same tooltip. Drops on `This session`, `/reload` → every drop
since the login is still listed. `/dw compact` → the Filters menu's Content offers the same values per tab. On a
profile whose Settings › Window › Starting view › Content was `All` before this version → it reads `This session`, and so does
Drops. Result: passed in the client, 2026-10-23 (the owner).

**FEED-78. One footer button kind, and Expand all / Collapse all (DW-Q2, feedback-15 spec §2).**
Client: both. The headless `test_footer_row`, `test_drops_strip` and `test_compact_history` cover
it. `/dw test` in the full layout → the Drops strip reads, right to left, Sort, `Expand all`, `Scan
group` and `Post my tradeables`, the three buttons exactly as wide as Sort, about 8 pixels apart,
each with its icon; the `n tradeable · next expiry` text on the left ends before Post, and narrowing
the window cuts it with `…` rather than run it under the buttons. With the older groups collapsed
(the default) click `Expand all` → every group opens and the button reads `Collapse all`; click it →
every group closes and it reads `Expand all`; open one header by hand → still `Expand all`. Search
for something no drop matches → the button is grayed out. Select History → Sort, `Expand all`,
`Clear history` (each the same width) and the toggle works there on its own: History's groups open
or close, Drops' stay as they were. `/dw compact` → Drops' strip shows even with nothing of yours
tradeable, `Expand all` at its right and `Post my tradeables` (full label, same width) left of it
while something is tradeable, no `Post`; Sort is in the Filters menu and Scan group the title bar's
icon; History's strip reads `Expand all` with `Clear history` (no `Clear`) left of it; the toggle
opens and closes the cards' headers on both tabs. (Since DW-Q3 History's strips carry no Clear
history: it is in Settings, HIST-6. Since feedback-16 compact's strip buttons are icons alone and
Drops' carries Scan group, the title bar none: COMPACT-9.) Result: passed in the client, 2026-10-23
(the owner). **Superseded by RX-24 (2026-11-15):** the footer's controls are the library footer's
icon marks in both layouts and Sort is on the filter bar; FEED-107 checks that.

**FEED-79. A group's tooltip is rows (feedback-17).** Client: both. The headless `test_window_group`,
`test_group_roster`, `test_compact_cards` and `test_feed_counts` cover it. `/dw test`, then hover a raid
boss's header in the full layout → the gold title is the boss, then rows with gold labels and the
values lined up in one column: `Instance`, `Difficulty`, `When` (`4m ago`), `Drops` (`5`, or `5 · 3 shown`
while a filter hides some), `Seen by` (you in class color) and `Group (20)` with five names a row, every
member named in class color; then the gray `Drops from one boss encounter.`, any hidden drops, and the
click hint last. The key run's header has no `Instance` row (its title is the dungeon). History's headers
read the same with `2 days ago` and the gray `Kept in the history across sessions.` (superseded by
feedback-21, 2026-10-18: a bulleted `From` row reading `the history, kept across sessions`; FEED-89). `/dw compact` → the
same tooltip on the compact headers, with no one-line `Instance · Boss · … · 10 drops · …` summary. Result: passed in the client, 2026-10-16 (the owner).

**FEED-80. An off-spec upgrade shows cyan with the spec's name (feedback-19, DW-O1, DW-O4).** Client: Retail. The
headless `test_offspec_cells`, `test_test_mode_data` and `test_test_mode` cover it. `/dw test`, expand every group. The last
raid boss is the off-spec showcase (the samples' spec is Protection, its off-spec Holy). Brightmane's
one-hander: Me reads `empty ▲ Holy` with the glyph and `Holy` in cyan, a cyan unlike Offer's; hover →
`For you: Off-spec upgrade for Holy`, `Protection can't use it: …` and `Compared with your best Holy
item: an empty slot.`. Solenne's gloves: Me reads the bag item's level, then `▲13 Holy`; its icon's
tooltip is the bag item's own, not an inventory slot's. Kragmar's bracers read `≈1 Holy` and
Thornbrew's boots `▼11 Holy`, both cyan. Seta's legs (the second boss) read `▲20 Holy` over a worn
item. Ashveil's chest still reads `Can't use` in dim red with no spec name (a wrong armor type). Hover
the Me column's header → the legend has the cyan line. (The tooltips quoted here are rows since
feedback-21, 2026-10-18: one fact per bulleted row, FEED-89.) Expand Seta's legs → the detail card's FOR
YOU chip reads `OFF-SPEC UPGRADE`, its first row `Spec  Holy (off-spec): Protection can't use it`,
then Replaces, Item level and the score row saying off-spec is judged on item level alone. The same
in compact mode: the card's line reads `You … ▲20 Holy`. Open History → the off-spec entries read the
same, `▲11 Holy` and `▲16 Holy`, and their cards carry the chip and the Spec row. With a real
off-spec drop in the client, the Me tooltip's spec names are the client's own. Result: passed in the client, 2026-10-23 (the owner).

**FEED-81. An off-spec groupmate ranks below main-spec upgrades in the Offer panel (feedback-19,
DW-O3, DW-O4).** Client: Retail. The headless `test_offspec_offer` and `test_test_mode_data` cover it. `/dw test`, then open
the Offer panel of your one-hander under the last raid boss → Seta (upgrade) is first, Kaelith second
with Their eq `… ▲14 Holy` in cyan beside the item the off-spec was judged against, and Mistveil
(downgrade) last; Kaelith's Offer is pressable and its whisper's gain reads 14. Hover Kaelith's status
→ `An upgrade for one of their other specs (off-spec).`. The trinket's panel (the second boss) holds
Kaelith's off-spec the same way, after Littlewolf's sidegrade and before Uniquerogue's downgrade. The
row's `Upgrade for N` and the Trade count do not count Kaelith. Result: passed in the client, 2026-10-23 (the owner).

**FEED-82. The compact card's trade on line 3, `Trade <word>` (feedback-20).** Client: both. The headless
`test_compact_cards`, `test_compact_group` and `test_compact_history` cover the pieces and the least
width. `/dw compact`, `/dw test` → each Drops and History card's line 2 reads looter · slot · type with no
trade word; line 3 reads `You … Them … Trade Likely`, the three labels gold, the trade word in its tone
(`Yes`/`Likely` green, a muted green beside your `Can't use` (superseded by feedback-21, 2026-10-18: `Can't use` in dim red instead of the word; FEED-88), `No` red, `Unknown` muted), hovering it gives the full table's Trade tooltip. At the
least width (440) the fullest line (two worn levels and `⊘ Not wanted` on each side) still shows the
trade word, cut with `…` at the card's right edge rather than past it. A looter from another realm has no
`⊕` after the name on either tab; hovering the name still says `From another realm: <realm>.`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-83. The gray `No action` button says why on hover (feedback-20).** Client: both. The headless `test_window`
covers the widget flag. In a party, a drop with no action (a warbound trinket, a looter's upgrade, a
downgrade for you) → hover the gray `⊘ No action` on the row, the compact card and the detail card's first
action → the tooltip `No action` and its reason appears, though the button stays unclickable. Result: passed in the client, 2026-10-23 (the owner).

**FEED-84. Your own upgrade reads as your upgrade, not a passed window; no Looter row (feedback-20).** Client: Retail.
The headless `test_feed` and `test_detail_card` cover it. Loot a bind-on-pickup item above the one you
wear in that slot (personal loot) → its Trade window cell reads `Your upgrade`, never `Window passed`;
the detail card's trade box reads `311 is an upgrade over the 308 you wear, so the game won't let you
trade it.`, Basis your bag's timer; the No action tooltip says the same. A tradeable own drop still
counts down, and once its window runs out reads `Window passed`. Expand any of your own drops → FOR THE
GROUP has no `Looter Name [YOU]` row: the Them row `Upgrade for N`, then one row per groupmate it upgrades,
best first, the name in class color, the icon of the item it would replace, `276 → 287 · +11` in green; with
five or more, three names and `and N more: Offer shows all`. A downgrade-for-you drop nobody gains from
shows only Them; an upgrade for you shows `Hidden` and no names until its Offer panel is opened. Result: passed in the client, 2026-10-23 (the owner).

**FEED-85. Trade muted beside Can't use; a drop opens the window on Drops (feedback-20).** Client: both. The headless
`test_window_group` and `test_window_shell` cover it. In a group, a groupmate loots an item your class
can't wear that they can trade → its Trade reads `Likely` (or `Yes`) in a muted green (superseded by
feedback-21, 2026-10-18: it reads `Can't use` in dim red, the muted green removed; FEED-88), in the table, the
compact card's line 3 and History; hover → the reason, then `You can't use it, so there is nothing for you
to ask for.` (since feedback-21 the bulleted row `For you: can't use, nothing to ask for`; FEED-88, FEED-89). One another spec of yours could use (off-spec, cyan) keeps the full green. Your own drops keep
the full green. Close the window on the History tab, then let something drop in an auto-open situation →
the window opens on Drops. With the window open on History, let something drop → it stays on History.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-86. A late bonus roll joins the key's group (feedback-20).** Client: Retail. The headless `test_feed` covers it.
Finish a Mythic+ key, stay in the dungeon past two minutes, then win a bonus roll (or let a groupmate's
late loot come in) → it joins the key's header, with no second header for the same dungeon. Leave the
dungeon and loot something → a new header for where you are. Result: passed in the client, 2026-10-23 (the owner).

**FEED-87. Can't use reads dim red everywhere (feedback-21).** Client: both. The headless `test_window_group`,
`test_side_cells`, `test_compact_cards`, `test_offspec_cells` and `test_toast` cover the tone. `/dw test`,
expand every group. Ashveil's chest under the first raid boss: Me reads `Can't use` in a dim red, darker
and softer than a downgrade's red `▼`, and with no spec name (a wrong armor type). Mistveil's shoulders
(the third raid boss): Them reads `Can't use` in the same dim red (and Me too, since the test data's
feedback-21 refresh). Littlewolf's weapon still reads `Not
wanted` in gray, so the two words read apart at a glance. Expand Ashveil's chest → the detail card's FOR
YOU chip reads `CAN'T USE` in that dim red. Open History → its `Can't use` cells are dim red too; `/dw
compact` → the cards' `You Can't use` and `Them Can't use` halves the same, on Drops and History. Result: passed in the client, 2026-10-23 (the owner).

**FEED-88. Trade reads Can't use when none of your specs can use the drop (feedback-21).** Client: both. The headless
`test_window_group` covers it. In a group, a groupmate loots an item your class can't wear (a wrong armor
type, say plate on a cloth wearer) that they can trade, or `/dw add <such a link> <member>` → its Trade
reads `Can't use` in the dim red of FEED-87, not `Likely` or `Yes`, in the table, the compact card's line 3
and History; hover → the title `Trade: Can't use`, the trade rows (Rule, This item, what they wear), then
`• For you: can't use, nothing to ask for`. Expand it → the detail card's trade chip reads `CAN'T USE` in
the same dim red, its tooltip the same; its History card the same. A `No` stays red and an `Unknown` stays muted; your own drops
keep their green. `/dw test`, the third raid boss → Mistveil's shoulders (a wrong armor type for you, an
estimate of Likely) read Trade `Can't use`; the first raid boss's Ashveil chest keeps its red `No` (an
upgrade for Ashveil). The last raid boss → Brightmane's one-hander, Solenne's gloves, Kragmar's
bracers and Thornbrew's boots, all Can't use for your spec but usable by Holy, keep Trade `Likely` in its
own green (an off-spec use is a use). Result: passed in the client, 2026-10-23 (the owner).

**FEED-89. Every tooltip is bulleted rows, one per fact (feedback-21).** Client: both. The headless `test_tip_marks`
(its row-shape cases and the test-mode audit) covers the strings. `/dw test`, expand every group, then
hover Seta's head item's Trade (`Likely`, the third raid boss) → the title `Trade: Likely`, then one row
per fact, each `• Label: value`: `Rule`, `This item`, `Seta wears`, `Inspected`, `Basis`, the bullet
and the label gray (muted gold since feedback-21 H3, FEED-90), the value white or in its tone; no row is a sentence of several clauses. Hover, in
turn, a Me and a Them cell, an Ilvl, Slot, Type and Looter cell, an Ask (and one `Queued` and one
`Failed`), a gray `No action`, a group header, a column label, the filter bar's controls, the title bar's
buttons and badge, the strip's buttons and the footer, the detail card's chips and action buttons, the
Offer panel's statuses, History's Outcome cells and cards, the toast, and `/dw sim panel`'s steps; then
`/dw compact` and the cards' halves and Filters ▾ → every one reads the same way: its title, rows, any
gear grid as columns (the grids are unchanged), and at most one closing hint last, gray and with no
bullet (the Offer panel's `Hover for why.`). The bullet draws as a dot, never a box or `?`. Settings
panel tooltips are unchanged prose. Result: passed in the client, 2026-10-23 (the owner).

**FEED-90. A gear grid right under the title, muted gold labels, an arrow on every worn item (feedback-21 H3).** Client: both.
The headless `test_tip_marks` (every tooltip's grid on line 2, the labels' color), `test_side_cells` (each
worn item's arrow) and LibKa0s-Verdict-1.0's `test_verdict_kernel` (`ItemVerdict`) cover the data. `/dw test`, expand every group, then
hover a Me and a Them cell, a History Me and Them cell, the Offer panel's Their eq, your own drop's `Upgrade
for N` and an off-spec (cyan) cell → each tooltip's gear line (`Seta  321  <item>  ▼10`) is the first line
under the title, above every bullet row. Every row's bullet and label (`Slot`, `Inspected`, `Means`, ...)
read a muted gold, dimmer than the title's gold and warmer than the closing hint's gray. Hover a ring,
trinket or one-hand weapon drop's Me cell while you wear two → both worn items' rows end in their own
glyph and difference against the drop's item level, each in its own tone (a 311 drop against 321 and 308:
`▼10` red on the 321, `▲3` green on the 308); with a ring slot empty, the worn ring's row has its own
arrow and the `empty` row the verdict's `▲`. With Settings › Comparison › Sidegrade band above the gap,
the other item's arrow reads `≈` yellow. Result: passed in the client, 2026-10-23 (the owner).

**FEED-91. The detail card's glyphs, titles, stat colors and Replaces row (feedback-21 H5).** Client: both. The headless
`test_detail_card` (the titles' color codes, the Stats row's colors, the Replaces row's lead and quality
color, the chips' and rows' glyphs in the monospace face), `test_offspec_cells` and `test_own_drops` cover
the data. `/dw test`, expand a row with an upgrade for you and a downgrade for the looter → the `FOR YOU`
chip reads `▲ UPGRADE` and the looter's `▼ DOWNGRADE`, the glyph the same filled triangle the table's Me
and Them cells draw (no small arrow-up or arrow-down texture anywhere on the card). The Item level row
reads `292 → 311 ▲ 19` (the triangle and the number in the verdict's green, red for the looter's `▼ 13`),
the Track row `Champion 6/6 → Hero 2/6 ▲`, the gray `→` arrow between the values as before. The left
title reads `FOR YOU`, `YOU` in a muted gold; the right `FOR LOOTER (SETA)`, `LOOTER` in the muted gold and
the name in the looter's class color. The Stats row (`+130 Haste -119 Mastery`): each value muted green
when gained and muted red when lost, and each stat's name in its own color (Crit orange, Haste yellow,
Mastery violet, Vers blue), every one readable on the card. The Replaces row reads `292`, then the worn
item's icon, then its name in its quality color (purple for an epic). On an off-spec (cyan) drop the
Item level glyph is cyan. On your own drop, FOR THE GROUP's member rows read `276 → 287 ▲ 11` in green.
Compact layout: the stacked card shows the same. Result: passed in the client, 2026-10-23 (the owner).

**FEED-92. A mark per worn item on a two-item slot, everywhere a verdict mark is drawn (feedback-21 H7).** Client: both.
The headless `test_side_cells` (the parts, their order and tones, every one-mark case, the painted cell
and the widths), `test_compact_cards` and `test_compact_group` (line 3 at the least width),
`test_offer_panel`, `test_toast` (the parts and the widened frame) and `test_detail_card` (the Item level
row, painted) cover the data. Wear two trinkets of different item levels (say 321 and 308) and two rings,
`/dw test`, expand every group. On a trinket or ring drop's row the Me cell reads both icons, then
`321 ▼10 / 308 ▲3`: each worn item's level in white, then its own glyph and difference in its own tone
(red, green or a yellow `≈` inside Settings › Comparison › Sidegrade band), a gray `/` between the two,
the item the drop was judged against carrying the verdict's own mark, the cell's tooltip grid giving the
same marks on the same items; nothing cut at the default window width (1038), Me and Them both whole. A
looter wearing two trinkets reads the same in Them. A helm drop, a ring slot worn empty, a looter not yet
inspected (`…`), and `Can't use` or `Not wanted` keep one mark; History's Me and Them keep one (it keeps no
worn items). `/dw compact` → line 3 reads `You 321 ▼10 / 308 ▲3` and Them the same way, Trade still on the
line, nothing past the card's edge at 440 wide. Open the Offer panel on one of your trinket drops → a
member read wearing two reads `308 ▼10 / 292 ▲6`-style. Expand the trinket row → the For you box's Item
level reads `321 ▼ 10 / 308 ▲ 3`, the triangles the table's monospace ones; Replaces still names the one
it takes off. With the toast on, a trinket toast whose looter wears two reads `You 321 ▼10 / 308 ▲3 · Them
…` with both marks whole, the toast wider than usual only when it needs to be; the next helm toast is the
usual width. Result: passed in the client, 2026-10-23 (the owner).

**FEED-93. One mark where the drop was not judged against either worn item, or where two do not fit
(feedback-21 R5).** Client: both. The headless LibKa0s-Verdict-1.0's `test_verdict_kernel` (the kernel's `either`), `test_side_cells` (one mark for
a one-hander without dual wield, a two-hander against both hands, a bag baseline; the painted cell at a
wider character measure), `test_compact_group` (line 3 at the least width, a wider measure) and
`test_test_mode` cover the data. On a character that cannot dual wield (a Protection Paladin, a priest),
wearing a one-hander and a shield or held off hand: a one-hand weapon drop's Me cell reads the main
hand's icon and `320 ▼5` alone (`320/310 ▼5` until feedback-22), one mark, the verdict against the main hand; the tooltip grid's off-hand row has no
arrow. A two-hander drop against a one-hander and an off hand reads `330/300 ▲5`, one mark, the
difference against the pair. A dual wielder's one-hander drop and a ring or trinket drop still read a
mark each (FEED-92). With Settings › Comparison › Compare owned on and a bag ring better than both worn,
a ring drop's Me reads one mark. Settings › Window › Font size 16 or larger: a ring drop with both rings
read reads `321/324 ▼10`, one mark, nothing running into the Trade column; in `/dw compact` at 440 wide
line 3 reads the same and Trade stays on the line. Result: passed in the client, 2026-10-23 (the owner).

**FEED-94. A ring slot always reads both rings, a unique-equipped copy too (feedback-22).** Client: both. The
headless LibKa0s-Verdict-1.0's `test_verdict_kernel` (the unique redirection's `either`), `test_side_cells` (`315 ▲3 / 295 ▲23`)
and `test_test_mode` (the unique ring samples) cover the data. Wear a unique-equipped ring (say
Pilfered Precious Band, 315) and another ring (295); when a 318 copy of it drops for someone else →
the Drops row's Me, compact line 3, the detail card's FOR YOU Item level and the toast all read both
rings, `315 ▲3 / 295 ▲23`, the 315's mark the verdict's (it is the one it replaces: Replaces names it,
the Why row says unique-equipped), and the tooltip grid gives each ring its own arrow. The same for
the looter's Them once their rings are read, and for a candidate in the Offer panel. `/dw test` →
Vexxa's ring (second key run, not inspected) and Mistveil's (last boss, read for both) show it.
Without dual wield, a one-hander drop still reads the main hand alone, `320 ▼5`. Result: passed in the client, 2026-10-23 (the owner).

**FEED-95. Trade as Yes, No or ? with its reason (feedback-22).** Client: both. The headless `test_window_group`
(`Trade shows Yes, No or ? and a short reason`), `test_compact_cards`, `test_compact_group`,
`test_compact_modes` and `test_test_mode` cover the data. `/dw test`, full layout: the Trade column reads
`Yes Not their upgrade`, `No Bonus roll`, `No Their upgrade`, `? Not inspected`, `Yes BoE`, the word in
its tone (green, red, gray) and the reason after it in the muted gray, nothing cut at the default width
(about 1080 wide now, the Trade column wider); the tooltip's title keeps the estimate's own word
(`Trade: Likely`). A drop none of your specs can use reads `Yes Can't use` in the dim red. History's
Trade column reads the same. `/dw compact`: each card is four lines, Trade alone on line 4 under You
(`Trade No Bonus roll`; on line 3, above You and Them, since FEED-103), the icon taller to span the four lines, the window opening about 440 x 560 on
a new profile. Result: passed in the client, 2026-10-23 (the owner).

**FEED-96. The glow only on an upgrade that can come to you (feedback-22).** Client: both. The headless `test_glow`
(`an upgrade its looter can't trade`) covers the decision. In a group, an upgrade for you that its
looter can't trade (a bonus roll, their own upgrade, warbound) shows no glow on the Drops row, the
compact card or the detail card's icon; one whose Trade reads Yes (Likely or a BoE) glows as before.
An upgrade whose estimate is still `?` (their gear not read) glows once it turns Yes. Result: passed in the client, 2026-10-23 (the owner).

**FEED-97. The trade box first on the detail card (feedback-22).** Client: both. The headless `test_compact_group`
(the stacked card's order) covers the anchors. Expand a drop, full layout → the NOT TRADEABLE (or
TRADEABLE) box sits right under the item header, across the card, with FOR YOU and FOR LOOTER side by
side under it; `/dw compact` → the trade box, then FOR YOU, then FOR LOOTER, one under another.
Result: passed in the client, 2026-10-23 (the owner).

**FEED-98. The compact button on lines 2 and 3, the narrower pane (feedback-23).** Client: both. The headless
`test_compact_group` (the button's anchor, Them on line 4, both rings at the least width) and
`test_window_compact` (400 x 560) cover it. `/dw test`, `/dw compact` on a new profile (or Reset position)
→ the window opens about 400 x 560 and its grip stops at 400. Each Drops card's Ask, Offer or No action
button spans lines 2 and 3, its label centered; line 1's item name runs to the card's right edge. A
ring or trinket card with both rings on both sides (`You 298 ▲8 / 298 ▲13`, `Them 311 ≈2 / 311 ≈0`)
reads You on line 3 beside the button and Them at the start of line 4, then Trade; a card whose You
and Them fit beside the button keeps them both on line 3, Trade alone on line 4. Nothing runs under
the button, and no card drops to one ring. (Since FEED-103 Trade is line 3, beside the button, and You
and Them line 4, under it: nothing wraps.) Result: passed in the client, 2026-10-23 (the owner).

**FEED-99. The settings pages regrouped (feedback-24).** Client: both. The headless `test_settings_pages` (each
page's strip, the pairings, the moved rows, the Columns note, the five-column situation table) covers
the layout; no stored value moved (`/dw get` reads every path as before). `/dw config` → the list
reads General, Situations, Drops, Comparison, Messages, Window, Alerts, Profiles. General: Master
controls, Simulator. Situations: Auto-open the window, then the table with a Loot rule column (no
Trade page). Drops: Quality (`Minimum quality | Always show upgrades for me`, then the mode's own value
(PANEL-9), the In force now line and the pointer to the Situations page), Items (Kinds, Item kinds until 2026-12-09; Item
level: Minimum item level alone, the mode's own value under it), Retention (Keep history for with
Purge history… beside it, Clear history until 2026-12-09, then Clear on boss kill; since the 2026-12-09
polish run the storage readout and then Purge history… sit under Keep history for, HIST-6). Comparison: Scoring, Weights, Unwanted types.
Messages opens on Sending (`Offer transmog asks | Ask once`, `Edit before sending | Announce
channel`), then Auto-ask (Ask automatically alone), then Templates. Window: Layout (Window layout),
Columns (a note naming the full layout's Drops table, Drops table (Shown columns until 2026-12-09), then Trade window's `Ending
soon threshold (seconds, 0 = off)`), Starting view (Show only, View until 2026-12-09: Interesting … Upgrade for me; Content and sort), Icons.
Alerts: Toast (Show a toast alone, `Gain threshold | Toast duration`, `Show in combat | Play a sound`, Toast scale),
Upgrade glow (Effect, Offset, then Pixel border, Auto cast sparkles, Button, Proc, the Style dropdown
listing them in that order). Each page's Defaults resets only its own tabs. Result: passed in the client, 2026-10-23 (the owner).

**FEED-100. The test-mode banner is LibKa0s-Widgets' strip (DW-06, LibKa0s#48).** Client: both. The headless
`test_window` (the strip built once through `NS.MakeTestStrip` with Drop Watcher's line and the info
mark, its anchors under the filter bar, `BANNER_H - 4` equal to the strip's height, the full text's
right edge and no wrap, compact wrapping, and a window with no Widgets library drawing no banner and
reserving nothing) covers the wiring. Owed in the client, never marked passed by an agent:

- SM-DW-11. `/dw test`, full layout → the amber strip under the filter bar looks as before (the info
  mark, gold text, the same tooltip as the `TEST MODE` title word); narrow the window until the line
  no longer fits → it truncates with an ellipsis instead of running past the strip's right edge.
- SM-DW-12. `/dw compact`, the window 380 px wide → the short line (`TEST: sample drops in every
  state. …`) wraps to two lines and the panes move down to clear it; at 520 px it is one line and the
  panes move back up.
- SM-DW-13. With test mode on, enter combat → test mode ends, and the strip and the room it reserved
  go. While test mode is on, the `TEST MODE` title word shows, minimized too.

Result: passed in the client, 2026-10-23 (the owner). (Superseded by DW-10, 2026-10-23: expanded, the strip
alone marks test mode and the title word shows only while minimized; FEED-102.)

**FEED-101. The filter bar's search box is LibKa0s-Widgets' SearchBox (DW-07, LibKa0s#52).** Client: both. The
headless `test_window_shell` (the box built once through `NS.MakeSearchBox` with Drop Watcher's hint
and no icon, the flat skin, height, face, insets and hint place unchanged, the gold focus line and back,
a focus loss still writing the filter's debug line, and a window with no Widgets library drawing no
search box) covers the wiring. Owed in the client, never marked passed by an agent:

- SM-DW-14. The filter bar's search box looks as before (flat dark box, gray line, `Filter looter or
  item…` hint); focus lights the line gold and blur restores it; typing filters live; Enter and Escape
  drop focus; in compact layout the box sits beside View with its `Filter…` hint and still filters.

Result: passed in the client, 2026-10-23 (the owner).

**FEED-102. A cyan simulation strip; the title words only while minimized (DW-10, LibKa0s v1.76.0
Widgets minor 14; OWNER_SCOPE A).** Client: both. The ids below are the 2026-10-23 sim/preview/strips run's
(`SM-DW-10..13` in its bundle), not FEED-100's or SIM's older ones of the same number. The headless
`test_window_shell` (the words hidden expanded and shown minimized, the strip's `kind` and SimTip),
`test_window` (both strips built through `NS.MakeTestStrip` at one anchor; no Widgets: both nil, the
words shown, nothing reserved), `test_compact_chrome` (the centered title in compact, the short sim
line wrapping at 380 px, the panes reserving the sim strip) and `test_sim_scenario` (the strip shown
during a sim and gone after `sim stop`) cover the wiring. Owed in the client, never marked passed by an
agent:

- SM-DW-10 (FEED-102). `/dw test`, full layout → the amber strip under the filter bar, and NO red
  `TEST MODE` beside the title; the strip's tooltip is unchanged (`Test mode`).
- SM-DW-11 (FEED-102). Minimize the window in test mode → the title bar shows `TEST MODE` again
  (`TEST` in compact), the `n new` counter after it; expand → the word goes and the strip returns.
- SM-DW-12 (FEED-102). `/dw test` off, then `/dw sim start raid 10` → a CYAN strip under the filter bar
  (`SIM: a made-up group session through the real engine. …`), and no `SIM` word beside
  the title; hovering the strip shows the scenario tooltip (`Simulation`, `Scenario: raid (Raid)`);
  `/dw sim stop` removes the strip.
- SM-DW-13 (FEED-102). `/dw compact`, the window about 380 px wide, during a simulation → the short
  sim line (`SIM: a made-up session. …`) wraps to two lines and the panes move down to clear it; the
  title `Drop Watcher` is centered alone.

Result: passed in the client, 2026-10-23 (the owner).

**FEED-103. Trade beside the compact button, You and Them under it, on both tabs (feedback-25).** Client: both. The headless
`test_compact_group` (Trade's anchor on line 3 and its cut before the button, You under Trade's label,
both rings on both halves at the least width) and `test_compact_cards` (the line order) cover the
wiring. Owed in the client, never marked passed by an agent: `/dw test`, `/dw compact` → each Drops
card reads `Trade <word> <reason>` on line 3, left of the Ask, Offer or No action button and never
under it, and You then Them on line 4, running under the button to the card's right edge as line 1's
name does. A ring or trinket card with both rings on both sides (`You 298 ▲8 / 298 ▲13`,
`Them 311 ≈2 / 311 ≈0`) reads both halves on line 4, nothing on a fifth line. `test_compact_history`
covers History's cards: History → each card reads Trade on line 3 and You then Them on line 4, the same
order as Drops; the outcome (`Seen`, `Asked`, `Offered`) sits at the right of line 2 and the date or
time at the right of line 3, where Drops' button is, in the same colors as before; line 1's item name
runs to the card's right edge, and Trade is cut before the date. Result: passed in the client, 2026-10-30 (the owner).

**FEED-104. Line 2's caps, `[YOU]` whole, and the action button on top (RX-05, rolls UX ruling 5;
Review Focus 2).** Client: both. The headless `test_compact_group`, `test_compact_history` and
`test_window_group` cover the widths and the levels. `/dw compact` and drag the window to its
narrowest. A drop looted by someone with a long name (on WoW Forever a two-word name, FOREVER-3) →
the card's line 2 reads `Name · Slot · Type`, the name cut with `…` first, then the slot, then the
type, none of it running under the card's button; hover the card → its tooltip gives the whole name,
slot and type. Your own drop → `Name [YOU] · …`, `[YOU]` gold and never cut, even when the name is.
History's compact cards cut the same way, ending before the outcome. On full Drops rows, compact
cards and Rolling now's rows, hover and click the Ask, Offer, No action or Ask ML button at its left
edge, over the end of a long line → the button takes the hover and the click. The full tables'
Looter, Slot and Type columns cut at their own widths as before, `[YOU]` whole. A short Retail name
reads as before. Result:

**FEED-105. One footer line (RX-09, rolls UX ruling 9).** Client: both. The headless
`test_footer_row`, `test_compact_chrome` and `test_window_shell` cover the layout. `/dw test` in the
full layout → under the Drops table is one line: the strip's own words (the tradeable count), then
the status (inspect freshness, the last loot, the situation or `Simulating: …`, Pawn), then the
strip's buttons on the right. There is no second status bar under it, and the table reaches down to
that line. The resize grip sits in the line's bottom-right corner, clear of Sort. Hover the status →
one tooltip with every segment's words and reasons, hints last. Narrow the window → the status cuts
with `…` before the buttons, never under them. Click History → the status follows, after `n groups,
m drops · kept for 90 days`; Insights → after its period line. `/dw compact` → the same one line
with the short status and the same tooltip. Lock the window (STATE-8) → the grip goes; unlock → it
is back. (Since RX-24 the words are the library footer's own left line and the buttons its icon
marks: FEED-107.) Result:

**FEED-106. The strip under the title bar, and the library's footer (UC-DW, LibKa0s v1.103.0).**
Client: both. The headless `test_window`, `test_compact_chrome`, `test_window_insights`,
`test_rolls_panel`, `test_footer_row`, `test_skin_chrome` and `test_skin_host` cover the anchors,
heights and tokens; this check is the look. `/dw test` in the full layout → the amber strip sits
directly under the title bar, full width, above the tabs (no longer between the filter bar and the
table), and the tabs, the filter bar and the table move down by its height; the title bar shows no
`TEST MODE` word. Click History and Insights → the strip stays in the same place on every tab.
`/dw test` off → the strip goes and the tabs move back up under the title bar. `/dw sim start raid
10` → the cyan strip in the same place, `/dw sim stop` → gone. The footer: no dark band; a thin
hairline in the skin's divider gray runs along the footer's top edge across the window, the row is
24 px tall, its words (the tradeable count, `next`, `n new`, the status) are muted gray, its buttons
and Sort sit on the right, and the resize grip sits in the window's bottom-right corner, clear of
them; hover the words and the status → their tooltips as before. Lock the window → the grip goes.
`/dw compact` → the same: the strip under the title bar (two lines when its words wrap, the tabs
moved down by both), the hairline footer with the short words and icon buttons, the grip in the
corner. Minimize → the strip goes with the body and the title bar's `TEST` word marks the mode.
With the Rolls panel open in test mode (`/dw rolls` with `/dw test` on) → its amber strip sits
directly under the panel's title band, full width, and the rolls start under it; during
`/dw sim roll` the cyan strip sits there instead. Switch skins (Settings › Skin) → the hairline and
the footer's words take the new skin's divider and muted colors with no reload. (Since RX-24 the
footer's buttons are icon marks and Sort is on the filter bar: FEED-107.) Result:

**FEED-107. The footer on the library's lines and marks, Sort on the filter bar (RX-24,
WowAddonStandards v2.110.0 *The footer*).** Client: both. The headless `test_footer_row`,
`test_drops_strip`, `test_window_shell`, `test_compact_chrome`, `test_window_insights` and
`test_offer_panel` cover the words, the marks, the anchors and the actions; this check is the look.
`/dw test` in the full layout on Drops → the footer is one muted line on the left, `5 tradeable ·
next expiry …` then ` · ` and the status (`Inspect …`, the last loot, the situation, Pawn), cut with
`…` where the icons start; on the right, from the grip's corner leftward, three small square icons
and no labeled button: a chevron (Expand all / Collapse all), the people mark (Scan group) and the
speech bubble (Post my tradeables). Hover each icon → it brightens and its tooltip names it with a
reason line; hover the words → one tooltip, the tradeable rows then every status segment's rows,
hints last. Click the people mark → `Inspecting n group members` (or `Nothing to inspect`); the speech
bubble → the tradeable drops posted (printed in test mode); the chevron → every group opens and it
turns into the up chevron, `Collapse all`; again → they close. With nothing of yours tradeable →
the speech bubble is gone and the other two keep their places. Click History → the line reads `n
groups, m drops · kept for 90 days · ` and the status, one icon (the chevron); Insights → the period
then the status, one icon (the reset arrow, `Reset filters`: it puts every Insights filter back to
All). Sort: on Drops and History it is the filter bar's last control, at the bar's right edge, the
search box between Character and it; at the least width (1080, `/dw full` and narrow the window as
far as it goes) every control fits on one row and the search box still has room to type; pick
`Sort: Item level` on Drops → the rows reorder; History keeps its own order; on Insights the bar and
its Sort are gone. Nothing sorts from the footer. `/dw compact` → the footer has the short words
(`5 tradeable · next … · Inspect 4/4 · <situation>`) and the same three icons; Sort is not on the
compact bar but in Filters ▾ as its last row, and picking there sorts the tab; `/dw full` → Sort is
back at the bar's right edge. Lock the window → the grip goes and the icons move into its corner;
unlock → the grip is back with the icons beside it. Open the Offer panel from one of your own drops
→ its footer has the `n members · sorted by gain` note on the right (its tooltip the order) and the
speech bubble in the corner (Announce to group, its tooltip naming it); click it → the announce is
printed, the icon turns into the check mark, grayed, and the footer's left reads `Announced`.
Result:

**FEED-108. Every window's title-bar marks on one strip, with a settings mark (AD-86-DW,
LibKa0s#86; WowAddonStandards v2.113.0 *Title-bar controls*).** Client: both. The headless
`test_header_marks`, `test_title_bar_controls`, `test_window_shell`, `test_compact_chrome` and
`test_skin_host` cover the order, the offsets, the click and the colors; this check is the look and
the settings panel. `/dw show` in the full layout → at the title bar's right, left to right: the lock,
the layout toggle, minimize, a gear and the X, all the same size and evenly spaced, a little wider
apart than before; the restriction badge (in a boss fight) still sits left of the lock. Hover the
gear → `Open settings` above it, in the tooltip's title color; the gear rests gray and lights in the
skin's link color under the pointer, as the lock, layout and minimize marks do; the X lights red.
Click the gear → Drop Watcher's settings panel opens over the window, and the window stays where it
was. Click the lock → it toggles as before (dimmed while unlocked), the layout toggle switches the
layout, minimize collapses the window to its title bar with the gear and the X still on it.
`/dw compact` at its least width (400) → the same five marks; turn on `/dw test` and minimize → the
`TEST` word beside the short title never runs under the lock. Open the Rolls panel (`/dw rolls`) →
its title band carries the chevron (Expand all / Collapse all), a gear and the X; the gear opens the
settings; the X's tooltip still reads `Close the Rolls panel` with its rows; moving the pointer off
the panel across the gear still starts its linger. Open the Offer panel from one of your own drops →
a gear and the X; the gear opens the settings. Open Edit message (a drop's detail card, or with
Edit before sending on) → the X alone, no gear (a modal over the window). Switch skins (Settings ›
Skin) → every gear repaints in the new skin's tint with no reload. Result: passed in the client, 2026-11-19 (the owner).

**FEED-109. Every content tooltip opens beside the window group, level with what you hover (AD-92-DW,
LibKa0s#92; WowAddonStandards standalone-windows *Tooltip placement*, the body rule).** Client: both.
The headless `test_row_tooltip`, `test_tooltip_placement`, `test_offer_panel`, `test_rolls_panel`,
`test_compact_group`, `test_compact_history` and `test_window_group` cover the side, the top and the
gap; this check is the look. `/dw test`, the window in the middle of the screen. On Drops hover a
row's item, then its Looter, Me, Them and Trade cells, the Ask or Offer button, a group header and a
column label → each tooltip opens just outside the window's RIGHT edge (2 px off it), its top level
with the hovered row's top (a header's or a label's own top), never over the table and never at a
corner of the row; shift over an item → the comparison tooltips open further right, not back over the
window. Move the pointer along a row → the tooltip stays put. On History hover a row's cells and a
header → the same. Expand a row and hover the detail card's lines → the same, level with the card.
`/dw compact` and hover each piece of a card → the same, level with the card's top. Drag the window
against the screen's right edge and repeat a few → each opens outside its LEFT edge instead, its
top-right corner 2 px off it. Open the Offer panel from one of your own drops (docked right) and hover a
Drops row → the tooltip opens past the panel's right edge, never over it; hover a candidate's cells and
Offer, a column label and the item header → right of the panel, away from the window; with the panel
docked left (window near the screen's right edge) → left of the panel. Open the Rolls panel (`/dw
test` with a roll on, or ROLLS-18's sample) and hover a roller row, a folded Pass line and an item
header → beside the panel, away from the window; a Drops row with the Rolls panel docked → past the
panel. Hover the test toast → its tooltip opens beside the toast, level with it; hover a roll popup's
side card (ROLLS-9) → beside the card. Result: passed in the client, 2026-11-19 (the owner).

**FEED-110. Every chrome tooltip is attached centered above its control (AD-92-DW, LibKa0s#92;
standalone-windows *Tooltip placement*, the chrome rule).** Client: both. The headless
`test_row_tooltip`, `test_window_shell`, `test_title_bar_controls` and `test_tooltip_placement` cover
the points. `/dw test`, the window in the middle of the screen. Hover, in turn: the lock, the layout
toggle, minimize, the gear and the X on the title bar, the restriction badge (in a boss fight) and the
title's mode word; the TEST MODE strip; the Drops, History and Insights tabs; View, Quality, Content,
Character, the search box and Sort on the filter bar; the footer's left line and each footer mark →
each tooltip is centered on the control, 2 px above it, never at its corner and never under the
pointer; click a dropdown open while its tooltip shows → the menu is never under the tooltip. Drag
the window to the top of the screen and hover View and a tab → the tooltip opens centered 2 px below
instead; drag a control to the screen's right edge → the tooltip slides left only as far as the edge,
still above. Open the Offer panel and hover its footer's note and the Announce mark, then open Edit
message (with Edit before sending on) and hover Send and Cancel → each centered above its control. On
the Rolls panel hover the Expand / Collapse chevron and the X → the same. Result: passed in the client, 2026-11-19 (the owner).

**FEED-111. An Insights chart mark's tooltip opens beside the window (AD-92-DW, LibKa0s#92;
LibKa0s-Charts-1.0's `host.group`).** Client: both. With some History (`/dw test` gives sample
History), open Insights and hover a bar of each chart → the tooltip opens outside the window's right
edge (else its left), level with the hovered bar's top, never at the pointer and never over the
Offer or Rolls panel when one is docked. Result: passed in the client, 2026-11-19 (the owner).

**FEED-112. The footer's words run up to the first icon shown (SD-DW-94, LibKa0s#94, Widgets minor
30).** Client: both. The headless `test_footer_row` covers the anchors; this check is the look.
Narrow the window to its least width. `/dw test` with nothing of yours tradeable, on Drops → the
footer shows two icons on the right (the chevron and the people mark), and the words on the left run
on until a small gap before the people mark: there is no empty slot, about one icon wide, between the
end of the words (or their `…`) and the first icon, where Post my tradeables would sit. Click History
→ one icon (the chevron), and the words run on to just before it, two icons' width further right than
before this build; Insights → the same before Reset filters. Back on Drops with a tradeable drop of
yours (the speech bubble shown) → the words stop before the speech bubble. `/dw compact` → the same on
each tab. Resize the window wider and narrower → the cut point follows the first shown icon. Fail: a
blank gap the width of a hidden icon between the words and the icons, words drawn under an icon, or
a Lua error. Result: Passed (owner, 2026-11-24).

**FEED-113. The Rolls panel, the Offer panel and the Edit message box carry no gear; the feed window
keeps its own (FB-DW-01; standalone-windows, *Settings is on every window but a companion*, standard
v2.119.0, S-T4).** Client: both. The headless `test_header_marks` and `test_title_bar_controls` cover
the order, the offsets and the colors; this check is the look. `/dw show` → the feed window's title
bar still reads the lock, the layout toggle, minimize, a gear and the X, and the gear opens Drop
Watcher's settings. Open the Rolls panel (`/dw rolls`) → its title band carries the chevron (Expand
all / Collapse all) and the X only, the chevron directly left of the X at the same 6 px pitch, with no
gear between them; the X's tooltip still reads `Close the Rolls panel` with its rows. Open the Offer
panel from one of your own drops → the X alone. Open Edit message → the X alone, as before. Switch
skins (Settings › Skin) → each mark repaints with no reload. This supersedes FEED-108's Rolls and
Offer panel sentences. Fail: a gear on either panel or on the editor, a feed window without its gear,
a gap where the gear was, or a Lua error. Result:

**FEED-114. The detail card's Ask reads `Ask`, with no name (FB-DW-02, the owner's feedback of
2026-11-24: "the ask button overflows in the detail view").** Client: both. `/dw test` with the window
open, Drops, full layout → expand another player's tradeable drop: the detail card's first button reads
`Ask` in red, inside its box, with no looter name spilling past its left edge. Its tooltip still names
the looter. Switch to the compact layout and expand the same card → the same `Ask`, inside the box. Click
it → the whisper goes to the looter as before. Fail: a name on the button, text past the button's edge,
or a Lua error. Result:

**FEED-115. A dropdown's selected rows stand off the others, in every skin (FB2-DW-01; LibKa0s
v1.113.0, WidgetsDropdown 4).** Client: both. The headless `test_char_filter` and `test_compact_chrome`
cover the colors. The owner: "make the current selected always be a different color than the other
texts - e.g. gold in ka0s default". `/dw test`, History, full layout → open Character, pick
`Character: Current` and reopen it: `Character: Current` and your own row read in gold under Ka0s
Default, not in your class color, while the alt keeps its class color and `Character: All` reads
plain. Switch the skin (Settings › Skin) to Azeroth, then Obsidian → the selected rows read
the same Ka0s Default gold in every one, never the skin's own accent (the owner's ruling of 2026-11-24
on round 2, FB2-LK-04: gold in every skin, a skin's own accent only where the gold sits too near its
text). On WoW Forever, under its default WoW Forever skin → the selected rows read that gold too, not
the skin's tan accent. Open Sort, Content and View → their selected row reads the same gold. Compact
layout → Filters ▾ → Character → the ticked rows (Current and you) read in gold beside their ticks.
Fail: a selected row in the same color as the plain rows, in its class color or in the skin's own
accent (Forever's tan), or a Lua error. Result:

**FEED-116. An item tooltip that fills in after Show stays beside the window group (RV124A-DW;
LibKa0s v1.124.0, Tooltip minor 2's PlaceOr and FollowGrowth).** Client: both. The headless
`test_row_tooltip` cases fire the growth on a mock tooltip; this check is the client's own late fill.
After a fresh login (so item data is not cached yet), `/dw test`, drag the window low on the screen
so a row sits near the bottom edge, and hover a drop's item icon, then its name → the item tooltip
opens beside the window, its top level with the row, and as the game fills in its lines (stats, set
bonus, the Kind, Rolls and click-hint rows) it stays fully on screen and beside the window or the
docked panels, never running off the bottom or over the Rolls or Offer panel. Your own looted drop
(its bag slot's tooltip, with a trade timer) does the same. Open the Rolls panel with a roll running
(or test mode's sample roll) and hover an item header → its tooltip grows the same way and stays
beside the window group. Move the pointer to another row while a tooltip shows → the new one is
placed for the new row, and the old one never jumps after it hides. A title-bar control, a tab and a
filter-bar control still open their tooltips centered above themselves. Fail: a tooltip that runs off
the screen or covers a docked panel once it fills in, one that jumps after the pointer left, or a Lua
error. Result:

**FEED-117. The window's minimize is the library's stock mark and fold (MIN-DW; standalone-windows
v2.132.0, *The minimize mark*; LibKa0s v1.133.0).** Client: both. Open the window (`/dw show`) → its
title bar reads, left to right, the lock, the layout toggle, the minimize mark, settings and close, the
minimize mark the library's minimize face (never blank). Hover it → the tooltip is titled "Minimize
window", with its Collapses, Position and Counter rows, centered above the mark. Click it → the window
shrinks to its title bar where it stood: the tabs, the body, the footer and the resize grip go, the bar
still drags it; the mark shows the library's expand face (never blank) and its tooltip is titled
"Expand window" with the double-click hint. On Drops first open your own drop's `Offer` and click
another row's `Edit message`, and open a dropdown: minimizing closes all three. With the window
minimized, `/dw test` → the `TEST MODE` word shows beside the title, and in a group a looted drop shows
the `n new` chip; click the mark (or double-click the title bar) → the window expands to the size it
had, the chip goes and the footer's `Last loot …` age ticks again. Do both in combat (no Lua error;
the window holds no secure button, so neither is refused). Fail: a blank mark, a glyph `-` or `+` in
place of the art, a window that moves or changes width, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FEED-118. The folded state is kept like Lock, and a fold never changes the saved size or position
(MIN-DW).** Client: both. Drag the window somewhere new and resize it with the grip, then minimize it
and `/reload` → it comes back minimized, its title bar where you left it. Expand it → it has the size
you gave it before the fold. Minimize it again, switch to another profile under Settings › Profiles
(one that was never minimized) → the window comes back expanded at that profile's own size; switch
back → minimized again, and its expand gives the first profile's size. Lock the window while minimized
and expand it → no resize grip (the lock keeps it hidden); unlock → the grip comes back. A profile from
before this change (`window.minimized` absent) opens expanded, and one saved minimized before it opens
minimized. Fail: a window that opens expanded after being left minimized, a size or point that moved, or
a grip shown while locked or minimized. Result: pass (owner-marked 2026-12-16)

**FEED-119. Folding through the stock mark in test mode and in a simulation (docs/test-sim/2026-12-14 TS-8).**
Client: both. `/dw test`, full layout, then press the minimize mark → the window folds to its band, the TEST
strip goes with the body and the band reads `TEST MODE` beside the title; press it again → the TEST strip is
back under the title bar and the word is gone. `/dw compact` and repeat → the band reads `TEST`. `/dw test`
off, `/dw sim start dungeon`, press the mark → the band reads `SIM`; let a loot step play while folded → the
`n new` chip counts the simulated drops; press the mark → the SIM strip again and the chip gone. Repeat in the
compact layout. Nothing is whispered at any point. Fail: a folded band with no TEST or SIM word, a strip left
on the band, `n new` not counting simulated drops, a whisper, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FEED-120. The search box's clear mark and typing debounce (PL-R-DropWatcher, LibKa0s v1.137.0).** Client: both.
The headless `test_window_shell` (the mark built on the window's box and shown only with text, one repaint after
the debounce, the mark emptying the filter and repainting at once) covers the wiring. `/dw test`, full layout, Drops:
type `cro` quickly into the filter bar's box → the rows filter once you pause (about 0.15 s), not per key, and a
small `x` shows inside the box's right edge; hover it → a `Clear` tooltip above it; click it → the box empties,
the hint returns, every row is back at once and the box keeps the keys. Press Enter mid-word → the filter applies at
once. Repeat on History and in the compact layout (`/dw compact`, the box behind Filters). The settings pages show no
`x` on any edit box. Fail: a repaint per key, no `x`, an `x` left showing on an empty box, a click that leaves rows
filtered, or a Lua error. Result: owner reported pass (2026-12-25)

The next six checks are PL-R-DropWatcher's frame-budget fixes (docs/performance.md, At the ceilings). Turn
`/dw debug on` first: each timed open and transition writes a `[TIMING]` line in the debug console, with
`(over the <N> ms budget)` when it is over. The budgets: a window's first open 50 ms, a transition 16 ms.

**FEED-121. Drops and the compact cards draw the rows on screen alone (VIRT).** Client: both. `/dw test`, then
`/dw sim start raid` and let it run until Drops holds many drops (or a long real session). Full layout: scroll the
Drops table top to bottom with the wheel and by dragging the scrollbar → every row is there as it scrolls into view,
none blank or doubled, no hitch. Open a card mid-list, scroll past it and back → it is still open. `/dw compact`
and scroll the cards the same way. Resize the window taller → the newly visible rows fill at once. Fail: a blank or
missing row, a row drawn twice, a scroll that jumps, a hitch, or a Lua error. Result: owner reported pass (2026-12-25)

**FEED-122. The History tab at a large log: its first switch, search, Expand all (CACHE).** Client: both. On a
character with a long History (hundreds of kept drops or more), open the window on Drops, wait two seconds, then
click the History tab → `[TIMING] tab history` reads under 16 ms, on the first switch too (a tab switch is a
transition, performance-§13). Type
in the search box, clear it, then Expand all and Collapse all → each `[TIMING]` line under 16 ms
(`history expand all`, `history collapse all`), the rows match what was there before. Loot a drop (or `/dw sim
drop`) while History is shown → its group updates. Fail: a hitch you can feel, a wrong or stale row, a group
that does not update, or a Lua error. Result: owner reported pass (2026-12-25)

**FEED-123. Insights at a large log: the first switch, a filter pick, Reset (CACHE+GC+IDLE).** Client: both. Same
character: open the window on Drops, wait two seconds, click Insights → no hitch; pick a Date range, a Quality,
then Reset filters → each redraws at once with no hitch, the counts the same as before this change for the same
picks. Record a drop while Insights is shown → the cards move once the burst settles (about 1.5 s). Fail: a hitch,
a count that differs from the same pick before, a pass that never settles, or a Lua error. Result: owner reported pass (2026-12-25)

**FEED-124. A gear change re-judges the drops a few a frame (STEP).** Client: WoW Forever with Pawn first, then
Retail. With 20 or more gear drops on Drops, swap a weapon or a trinket → no stall; Me and the verdicts update
within a second, newest first. Swap again at once → they settle on the newest gear. Swap in combat → the
verdicts update once the fight ends. Fail: a stall you can feel, a verdict left on the old gear, a drop never
re-judged, or a Lua error. Result: owner reported pass (2026-12-25)

**FEED-125. A reload brings the session's drops back a few a frame, not on the loading screen (STEP).** Client:
WoW Forever with Pawn first, then Retail. With 20 or more drops this session, `/reload` → the loading screen is no
longer than without them; the Drops rows return over about a second after it, oldest first, under their headers,
judged, and Asked still reads Asked. `/reload` in combat and loot a drop in that fight → they return after the
fight, the new drop once. `/reload`, then `/dw clear` while they are still coming back → the Drops tab stays
empty. Fail: a longer loading screen or a stall after it, a missing or doubled drop, a drop back after the clear,
or a Lua error. Result: owner reported pass (2026-12-25)

**FEED-126. The login prune waits out combat; the diagnostics' timing section (COMBAT, MEASURE).** Client: both.
With Keep history for at 7 days and older groups kept, log in and pull at once (within 5 s) → nothing is deleted
in the fight; after it the older groups are gone within 5 s (`/dw debug on` shows `history: login prune`). Then
`/dw diagnostics` → its last section, `timing`, lists the timed labels with their counts and largest ms, a
`steps:` line for the History warm, the Insights warm, the gear re-judge and the feed restore, and `large loads:
none`. Fail: a prune in combat, no timing section, or a Lua error. Result: owner reported pass (2026-12-25)

**FEED-127. Test mode's start, and a History entry's first card (PL-R-DropWatcher review).** Client: both.
`/reload`, `/dw debug on`, open the window on Drops, then `/dw test` → the samples, the TEST strip and the toast
show at once with no hitch; `/dw test` off and on again → no hitch. Click History → its first switch has no hitch;
click a sample row → its card opens under it (the first card of the session is built now), no hitch. Fail: a
hitch you can feel, a missing sample, strip or toast, an empty History tab in test mode, or a Lua error. Result: owner reported pass (2026-12-25)

## Roster

The resolver's rules are headless-tested (`test_roster`); these checks confirm the client's spelling
of names and realms. Each reads the `roster` lines of `/dw diagnostics`, with `/dw debug on` for the
`[ROSTER]` change lines.

**ROSTER-1. Names and realms.** Client: both. In a party with at least one player from another realm, ideally one
whose realm has a space or a hyphen (`Area 52`, `Azjol-Nerub`) → one `roster:` line per member,
the same-realm ones as `Name-<YourRealm>` and the cross-realm ones as `Name-<Realm>` with no space
or hyphen, each with the right `unit=party1..4` and `class=`. Then compare each cross-realm name
against how a loot line in chat spells it: the same `Name-Realm`, realm spelled the same way.
Record any member whose realm differs. Result: passed in the client, 2026-10-23 (the owner).

**ROSTER-2. Raid and online state.** Client: both. In a raid (or a converted party) → `unit=raid1..N`, your own
line carrying `player=true`. Have a member log out → after the next `[ROSTER]` line their
`online=false`. Leave the group → `roster: 1 members` with you alone at `unit=player`. Result: passed in the client, 2026-10-23 (the owner).

**ROSTER-3. The roster survives a raising handler on its shared event (DW-P18, review C-03).** Client: both. In a
party with a second character, `/console scriptErrors 1`. Run
`/run local D=LibStub("AceAddon-3.0"):GetAddon("DropWatcher"); D._s=D.OnSituationEvent; D.OnSituationEvent=function() error("probe") end`,
then have the second character leave and rejoin the party → one Lua error `probe` per roster update,
and `/dw diagnostics`'s `roster:` lines (and the window's group header tooltip) show the member gone,
then back. With `/dw debug on` the console has an `[Init] GROUP_ROSTER_UPDATE: OnSituationEvent
raised: …probe` line for each. Restore with
`/run local D=LibStub("AceAddon-3.0"):GetAddon("DropWatcher"); D.OnSituationEvent=D._s` (or
`/reload`). A roster that stays stale while the error shows is the failure. Result: passed in the client, 2026-10-23 (the owner).

## Item facts

The facts and the load are headless-tested (LibKa0s-Verdict-1.0's `test_verdict_facts`); these checks confirm the shapes the
client answers, which the mock models from the API documentation. Each is a `/dump` on an item link
(shift-click the item into the chat box after `/dump `).

**ITEM-1. The readers' shapes.** Client: both. On a unique-equipped ring or trinket →
`/dump C_Item.GetItemUniquenessByID(link)` answers four values, the last a category id above 0 when
the item names a category ("Unique-Equipped: <Category> (2)"). On a drop with spec icons →
`/dump C_Item.GetItemSpecInfo(link)` answers a list of spec ids. On a tier token →
`/dump C_TooltipInfo.GetHyperlink(link)` holds a line whose `type` equals
`Enum.TooltipDataLineType.RestrictedRaceClass` and whose `leftText` reads `Classes: ...`. On a piece
you have collected → `/dump C_TransmogCollection.PlayerHasTransmogByItemInfo(link)` answers `true`.
Record any reader that answers another shape. Result: passed in the client, 2026-10-23 (the owner).

**ITEM-2. The track ids.** Client: Retail. On one item of each upgrade track you can find (Adventurer, Veteran,
Champion, Hero, Myth) → `/dump C_Item.GetItemUpgradeInfo(link)` answers `trackString` and
`trackStringID`. Record each pair: they fill `C.TRACK_TIER_BY_STRING_ID` so a localized client gets
a track tier. Result: passed in the client, 2026-10-23 (the owner).

**ITEM-3. A real drop reads at its real level and quality (BUG-1).** Client: both. `/dw debug on`, run a Mythic+
dungeon (or any content whose loot carries an upgrade track or scales to your level) and loot an
item yourself, ideally one that also reaches the feed through the encounter's report. → Drops
lists it at the item level and in the quality color its own game tooltip shows (the owner's case:
*Lustrous Golden Plumage*, 311 and Epic, never 19 and Rare). If the console showed `also reported by
encounter` before the chat line, it also shows `(its more complete link taken)` on the chat line's merge. Once the
item is in your bags (a second or two after the loot window closes) the console shows `read from its
bag item <bag>:<slot>`, and `/dw diagnostics` shows a `drops:` line for it reading `complete=true
ilvl=<the tooltip's level> (current) quality=<4 for Epic> (location) mine=true bag=yes`. Its Me
verdict and its Trade window agree with the game tooltip's own "You may trade this item…" line.
Record any drop whose level or color differs from its tooltip, and paste its `drops:` line. Result: passed in the client, 2026-10-23 (the owner).

**ITEM-4. The real game tooltip, everywhere (BUG-2).** Client: both. Hover an item in each place: a Drops row of
your own (the icon and the name), another player's Drops row (the icon and the name), the detail card's icon, name and
Replaces row for you and for the looter, the Offer panel's icon and name, a History row, the toast's
icon, and the Them icons (the Their eq column until DW-F1). → Each shows the game's own item tooltip, exactly as hovering the
item in your bags or on the character sheet does, with the addon's line (shift-click to link,
ctrl-click to try on) after the game's lines. Your own drop that is still tradeable shows the
client's "You may trade this item with players that were also eligible to loot this item for the
next …" line; your own worn item in the Replaces row shows your equipped copy (its enchant and gems).
Move your own drop to another bag slot and hover again → still the right tooltip. Record any place
that shows a tooltip built from text, or misses the trade line. Result: passed in the client, 2026-10-23 (the owner).

**ITEM-5. A multi-stat item is judged for every primary stat (2026-10-15, Fireproof Drape).** Client: Retail. In a
group with a player of another primary stat than yours (as a hunter: a Blood death knight or a
Retribution paladin), loot or watch a cloak, or a plate, leather or mail piece, whose tooltip lists
more than one primary stat (the inactive ones grayed). → The detail card's primary-stat chip reads
every one of them (`Str/Agi/Int` on a cloak), never yours alone; the drop is judged for that player
by item level against what they wear (Them, or your own drop's Upgrade for), never `Its primary
stat does not suit the spec`. A genuinely single-stat item (an Agility trinket) still reads as
unusable for a Strength spec. Record any multi-stat item judged by your own primary stat alone, with
its link. Result: passed in the client, 2026-10-23 (the owner).

**ITEM-6. A tier token's slot, read from its own text (DW-CAT4, issue #13; TT-1).** Client: Retail. On an English
client, with `/dw debug` on, take a current-season tier token (or its link: the Midnight tokens 270913
*Venomforged Idol* and 249366 *Voidforged Unraveled Nullcore*) and `/dump C_Item.GetItemSpell(<link>)`,
then `/dump C_Spell.GetSpellDescription(<spellID>)` → record the text (`Create a soulbound set hand item
appropriate for your class.`, `Synthesize a soulbound set shoulder item ...`). `/dw add <link>` → the
row's Slot reads `Token: <slot>` (`Token: Hands`, `Token: Shoulder`) and the drop is judged against
what you wear there; Type reads its classes, or `Your class` for a token with no Classes line (the
Midnight tokens); `/dw diagnostics` → its drop has a `token slot=INVTYPE_HAND source=use` line. The
first time a token is seen in a session its use spell may not be loaded yet: `/reload`, then `/dw add`
a token you have not linked since → it still reads `Token: <slot>` (the drop waits for the spell's
text), never a plain item or `Token: any slot`.
Then an omni Curio (an epic `... Curio`) → `/dw add <link>` → Slot reads `Token: any slot`, Type `Any
class`, and the diagnostics line reads `source=any`. If you have an older class-group token
(`Gauntlets of the Foreseen Conqueror`), add it too → `Token: Hands`, `source=name`. Fail: a token
read as a slot it does not make, a Curio not seen as a token, or a slot read only through a
`C.TIER_TOKENS` row. Record any token whose text reads another slot or none, with its item ID: it
gets an override row (`docs/common-tasks.md`, "Add a season's tier tokens").
Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**ITEM-7. A token judged against your worn piece (DW-CAT4, issue #13).** Client: Retail. `/dw add <a token for your
class>` → Me reads ▲, ≈ or ▼ with the item-level change against what you wear in the slot it makes
(compare with your worn piece), never a score; Ask is offered as for gear. `/dw add <a token for
another class group>` → Me reads Can't use. An omni Curio (found by its name), or any token whose
text names no slot → Slot reads `Token: any slot` and Me's tooltip names the tier slot it helps most
(*Best in: Legs*); Type reads `Any class` for the Curio only, the token's classes otherwise. Fail:
a scorer's number on a token, a wrong slot, or `?` on a token whose slot ITEM-6 read. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

## Collectibles

Issue #13 (categories design spec §1, §3.2, §4, §8; DW-CAT1..DW-CAT7). The headless suite covers the
category order, the verdicts, the filter, the lists and the samples; these are the client's word on
the collection APIs and the surfaces. Every collectible is feed-only: its Ask reads No action, no
toast pops for it, auto-ask skips it, it is never offered, announced or posted, and no inspect is
asked for it.

**COLL-1. The collection APIs' shapes.** Client: both. `/dump C_MountJournal.GetMountFromItem(<mount item id>)`,
`/dump C_MountJournal.GetMountInfoByID(<that mount id>)` (the 11th return is `isCollected`), `/dump
C_PetJournal.GetPetInfoByItemID(<companion item id>)` (the 13th return is the species), `/dump
C_PetJournal.GetNumCollectedInfo(<species>)`, `/dump C_ToyBox.GetToyInfo(<toy id>)`, `/dump
PlayerHasToy(<toy id>)`, `/dump C_Item.IsCosmeticItem(<cosmetic link>)`, `/dump GetProfessions()` and
`/dump GetProfessionInfo(<each index>)` (the 7th return is the skill line), and `/dump ITEM_SPELL_KNOWN`
→ record each answer's shape, and any that answers nil or secret right after login or in combat (it
goes in `docs/midnight-quirks.md`). Result: Passed (owner, 2026-11-05)

**COLL-2. A mount, new then collected.** Client: both. `/dw add <a mount item you have not learned> Somebody` → the
row's Me reads `New` in green, its tooltip `For you: New to your collection`, Them a dash
(*Collectibles are judged for you alone.*), Ask `No action` (*collectibles are watched, not asked
for*), the detail card's Retry inspect grayed (*collectibles are judged for you alone, not
inspected*), and no toast. Learn that mount (or use one you have) → within a second the same row reads
`Collected` in gray, with no `/reload`. Result: Passed (owner, 2026-11-05)

**COLL-3. A pet's count.** Client: both. `/dw add <a companion pet item>` for a species you have none of → `New`;
for one you have 1 of 3 → `Collected 1/3`, its tooltip's Why naming `you have 1/3`. Learn one more
→ the count moves. Result: Passed (owner, 2026-11-05)

**COLL-4. A toy.** Client: both. `/dw add <a toy you lack>` → `New`; one you own → `Collected`. Result: Passed (owner, 2026-11-05)

**COLL-5. A recipe.** Client: both. On a character with that profession, `/dw add <a recipe you know>` → `Known`;
`<one you have not learned>` → `New`. On a character without the profession → `Can't use` in dim
red, Why *not one of your professions*. Fail: `?` on a recipe whose tooltip shows *Already known*.
Result: Passed (owner, 2026-11-05)

**COLL-6. A bound collectible's trade.** Client: Retail. Loot a bind-on-pickup mount or pet yourself in a group →
the Trade window counts down the real trade time once the bag item is read (the trade timer's exact
answer); Offer reads No action (*collectibles are watched, not offered*), and `/dw offer <link>` prints
*Collectibles are watched, not offered.* Someone else's → Trade reads `?` *Collectible*. Result: Passed (owner, 2026-11-05)

**COLL-7. Always watch and Never watch.** Client: both. Settings › Drops › Item lists → the strip reads Always watch
| Never watch. On Always watch, shift-click a reagent's link into the add box → it is listed with its
icon and name; `/dw add <that reagent>` → it shows, Me `?` with Why *on your Always watch list*.
On Never watch, type the same ID → refused with *That item is on Always watch: remove it there
first.*, the text kept in the box. Remove it from Always watch, add it to Never watch, then add a
piece of gear's ID to Never watch → `/dw add <that gear>` adds no row to Drops (the feed hides it as
`blacklist`, which `/dw diagnostics` counts). `/dw whitelist add <id>`, `/dw whitelist remove <id>` and `/dw blacklist list` do the
same from chat and the panel shows the change on its next render. Drops' Defaults button → the item
kinds and quality reset, both lists kept (its tooltip says so). Turning Mounts off under Kinds
→ a new mount drop is hidden, one already in the feed stays. Result: Passed (owner, 2026-11-05)

**COLL-8. The simulator and test mode make every kind.** Client: Retail. `/dw sim start raid`, then `/dw sim drop
mount me`, `drop pet`, `drop toy`, `drop recipe`, `drop cosmetic` (with Cosmetics turned on), `drop
token` and `drop equipment` → each prints `Simulated drop: 1 drop.` and lists one drop of that kind,
or prints *The simulation has no item of that kind to drop.* when neither the journal nor the curated
samples have one; record which kinds the current season's journal lists. For each kind it lacks, find
an item of that kind, check it with `/dw add item:<id>` (it shows as that kind), and record its ID:
it seeds `NS.SimPool.COLLECTIBLE_SAMPLES` (modules/SimPool.lua), which ships empty because no ID is
guessed. `/dw sim drop reagent` → the usage. `/dw test` → a sixth Heroic boss holds a mount (`New`,
Ask No action), a pet (`Collected 1/3`), a toy (`?`), a cosmetic (`New look`, no For transmog ask), a
tier token (`Token: Head`, ▲ +7, Ask offered) and your own recipe (`Can't use`, no Offer); a kind the
journal lacks is drawn on another item, named for its kind. History in test mode holds a world boss
with a mount at `New` and your pet at `Collected 2/3`. Result: Passed (owner, 2026-11-05)

**COLL-9. New to my collection, and a collectible on every surface.** Client: both. `/dw test` → on Drops, the
sixth boss's mount reads Slot `Mount`, Type a dash, and the recipe Slot `Recipe`, Type its profession
in dim red (you lack it in the sample), or a dash when the sample is drawn on an item that is no
recipe; `/dw add <a recipe>` reads its profession, plain when it is yours. The strip under the table ends with `1 new` (or more: the mounts, pets,
toys, recipes and looks new to you that the tab lists, anyone's), its tooltip a `New to your
collection` row; Post my tradeables does not show for that alone. View › New to my collection → only
the drops new to your collection stay (the mount and the cosmetic, not the pet at `Collected 1/3`,
not the gear); Upgrade for me and Interesting → no collectible stays; Usable by me → the recipe of a
profession you lack is hidden. Expand the mount → the card's slot chip reads `Mount`, FOR YOU's chip
`NEW TO COLLECTION` over Kind and Collection rows (no Replaces, Item level or Score), the looter's
side a dash; the pet's header has a `Collected 1/3` chip. Hover the mount's icon → under the game's
tooltip, `Kind: Mount` and `Collection: New`; a piece of gear's tooltip adds neither. History → the
test log's mount row reads Slot `Mount`, Me `New`, Them a dash, and its card the same FOR YOU. Settings
› Window › Starting view → a New to my collection checkbox; tick it, `/reload` → a fresh Drops tab
opens on New to my collection; untick it. `/dw diagnostics` → the Feed section has `collect: on
equipment tierToken mount pet toy recipe` (cosmetic only when turned on) and `collect: whitelist=n
blacklist=n`, and each drop line names its `kind=`. Result: Passed (owner, 2026-11-05)

**COLL-10. Crafting reagents (DW-RG1, owner report 2026-11-19: Jade never reached the feed).** Client:
both (the report was WoW Forever). The headless LibKa0s-Verdict-1.0's `test_verdict_collect`, `test_feed`, `test_pending` and
`test_feed_counts` cover the rule, `test_collect_cells` the tooltip's `Kind: Reagent` (DW-28). Settings › Drops › Items › Kinds → Crafting reagents (ticked)
beside Containers, and Tradeable quest items beside Everything else that is rolled on on the last line. With the minimum
quality at Uncommon (WoW Forever's default), a group member (or you) loots Jade (item 1529, Trade
Goods, Uncommon) → it shows under its boss reading `Reagent` in the neutral color where gear shows a
verdict, with no ▲ or ▼ gain, no Ask and no toast; expand it → FOR YOU's chip reads `REAGENT`, and
hover its icon → `Kind: Reagent`. A Common reagent (Linen Cloth) looted → not shown (the quality
gate, not the kind rule: `/dw diagnostics` counts it under `drops: hidden quality=`). Rolled on → the
popup's card and Rolling now read `Reagent` too, with Everything else that is rolled on unticked.
History lists it, and Insights' item kind counts it as Reagent, apart from Other loot. Untick Crafting
reagents → the next Jade is not in the window (`hidden category=`); tick it again → it shows.
`/dw diagnostics` → `collect: on` ends with `container reagent questItem`. Result:

**COLL-11. Tradeable quest items and the Darkmoon cards (DW-26A, DW-26B, DropWatcher#26).** Client: WoW Forever.
The headless LibKa0s-Verdict-1.0's `test_verdict_collect`, `test_feed`, `test_pending`, `test_roll_popup` and
`test_collect_cells` cover the rule. Settings › Drops › Items › Kinds → Tradeable quest items is ticked, beside
Everything else that is rolled on. With default settings, have a Darkmoon card rolled on → the popup, Rolling
now, Drops and History all say `Darkmoon card`, in gold. Ace of Portals says the same and is not a tier token. A
Zul'Gurub coin or bijou says `Quest item`, in gold. A soulbound quest item does not appear. Untick Tradeable
quest items → the next card stays out of Drops, but the popup still names it; tick it again. Fail: `Item` or `?`
on a card or a coin, a gain, an Ask or a toast on one, a tier token's slot on Ace of Portals, or a Lua error.
Result: pass (owner-marked 2026-12-29)

**COLL-12. The Darkmoon card sample, old entries, and Retail's cards (DW-26B).** Client: both. `/dw test` → the
last boss shows a drop in gold, someone else's, with the gray `No action`: on WoW Forever it reads
`Darkmoon card`, its detail card's chip `DARKMOON CARD` and its Kind row `Darkmoon card`; on Retail
`Quest item`, `QUEST ITEM` and `Quest item` (TS-2, docs/test-sim/2026-12-30/). End test mode → entries kept in History
before this version keep their old word (`Item` for a card or a coin). On Retail a Darkmoon card still reads
`Reagent`. Insights' Your verdicts counts the cards and the coins as one row, `Quest item`. Fail: an old entry
renamed, two rows in Insights, or a Lua error. Result:

**COLL-13. A tradeable quest item locked to classes (R2-DW, LK-27, DropWatcher#27).** Client: WoW Forever. The headless
`test_feed` and LibKa0s-Verdict-1.0's `test_verdict_facts` cover the rule. Tradeable quest items ticked, a quest item that
is not soulbound and has a "Classes:" line dropped or rolled on (an Ahn'Qiraj idol or a Dire Maul class book) → `Quest
item`, in gold, on a character of a class it names and on one of another class; its icon's tooltip says `Kind: Quest
item`. Untick Tradeable quest items → the next one stays out of Drops. Fail: a tier token, an upgrade or an item
level gain, `Can't use`, an Ask or a toast on one, or a Lua error. Result:

## Gear

The snapshot, the owned best and the throttle are headless-tested (`test_gear`); these checks
confirm the client's answers. Each reads the `gear` lines of `/dw diagnostics`, with `/dw debug on`
for the `[GEAR]` change lines.

**GEAR-1. Worn and owned.** Client: both. With a full set on → `gear: class=<YOURCLASS> spec=<your spec id>` and
one line per slot whose `ilvl=` matches the item level on that item's tooltip, the shirt and tabard
slots `empty` when you wear none. Put a better item for one slot (a higher-level ring, say) in your
bags → after the next `[GEAR]` line that slot shows `owned=<its level>`. A dual wielder with a spare
one-hander → the off hand shows it as owned when it beats the worn one. Record any slot whose level
differs from the tooltip. Result: passed in the client, 2026-10-23 (the owner).

**GEAR-2. The rebuild events.** Client: both. Swap one item → one `[GEAR]` line about half a second later, naming
the event that started it (`PLAYER_EQUIPMENT_CHANGED` or `BAG_UPDATE_DELAYED`); swapping several in
a burst still writes one line. Change your
specialization → a `[GEAR]` line with the new spec, naming `PLAYER_SPECIALIZATION_CHANGED`. Right
after login, any slot still `loading` turns into its level without another action. In combat, use a
potion or loot an item → no `[GEAR]` line until the fight ends, then at most one, naming
`afterCombat` (when the bags changed what you own). Result: passed in the client, 2026-10-23 (the owner).

## Inspect

The queue, its timeouts, the hook and the cache are headless-tested on a mocked clock
(`test_inspect`); these checks confirm what the client really does. Until `/dw scan` (DW-42) the
warm-up starts every inspect: be in a party inside a dungeon (a tracked situation). Each reads the
`inspect` lines of `/dw diagnostics`, with `/dw debug on` for the `[INSPECT]` lines (one per job).

**INSPECT-1. Warm-up and spacing.** Client: both. In a dungeon with four others, all near you, `/dw debug on`
then `/reload` → about two seconds after the load, one `[INSPECT]` line per member, never two
within two seconds of each other, each `fresh` (or `cached`) with `spec=` that member's spec id and
`slots=` the number of items they wear (16 or so). `/dw diagnostics` then shows `queued=0
inFlight=none` and one `inspect:` line per member, `status=fresh` with the same spec. Record a
member whose spec or slot count is wrong. Result: passed in the client, 2026-10-23 (the owner).

**INSPECT-2. The waits and the cache.** Client: both. With one member far away (another zone, or across the
dungeon) during the warm-up → that member's line reads `outOfRange (range)` about 25 seconds later,
and the others are not held up behind it. Have a near member swap one item → within a few seconds
one new `[INSPECT]` line for them (stale, re-queued), and no further line for them after it: the
inspect's own arrival must not set off another (the five-second echo guard). Record a loop of lines
for one member, or a `fresh ... (incomplete)` line (a slot that never completed). Result: passed in the client, 2026-10-23 (the owner).

**INSPECT-3. Courtesy and combat.** Client: both. During a warm-up, right-click a member → Inspect, and keep
Blizzard's inspect window open → no `[INSPECT]` line while it is open, and its contents are not
blanked under you (the broker clears only its own inspect); close it → the queue moves on within a
second or two. Start a pull while members are still queued → no `[INSPECT]` line until the combat
ends, then the rest follow. With another inspect addon loaded (Details!, an item-level addon), the
two take turns: no `failed (timeout)` lines in a quiet group. Result: passed in the client, 2026-10-23 (the owner).

**INSPECT-4. The inspected item level, and the fast path.** Client: both. After INSPECT-1, for one member
compare `/dump C_TooltipInfo.GetInventoryItem("party1", 1)` (its `ItemLevel` line) with
`/dump C_Item.GetDetailedItemLevelInfo(GetInventoryItemLink("party1", 1))`. Record whether they
differ, in normal content and in scaled content (timewalking): if they never do, the tooltip read
is not needed. Then `/reload` again in the same group → members whose data the client still holds
show `cached` (no inspect sent); record whether a `cached` line ever carries a wrong spec or a
missing slot. Then, for a member never inspected this session (one who just joined), `/dump
GetInventoryItemLink("party1", 2), GetInventoryItemLink("party1", 11)` before any inspect → record
whether the neck and ring answer nil while the chest (5) answers a link: the fast path refuses a
read whose neck, rings or trinkets are empty for that reason. Last, during a warm-up, open and close
Blizzard's inspect window on the member in flight → no `fresh` line with `slots=0` ever; a
`failed (empty)` line, or a second send, is the expected answer. Result: passed in the client, 2026-10-23 (the owner).

**INSPECT-5. A looter who left keeps their read (feedback-21 H2).** Client: both. In a key or dungeon, a member
loots a piece once their `[INSPECT]` line has read `fresh` (or `cached`). Open that drop's detail
card → the Spec row reads `<their spec> · inspected <age> ago`. Leave the group (or let the key's
group break up) and open the card again → the Spec row still names their spec, its tooltip adds
`• Looter: not in your group`, and the Them cell's tooltip lists the worn item it was judged
against, never `Slot: nothing read yet` beside an `Inspected: … ago`. A drop whose looter left
before any read: the Spec row reads `not in your group`, never `spec unknown`. The read stays when the
drop is judged again after the looter left: let another member's loot report of the same item
arrive, or wait out a score retry (`[SCORE]` line), then open the card → the same spec and worn
item. `/dw test`, the second raid boss → expand Kaelith's bracers: the Spec row reads `Retribution ·
inspected <age> ago`, its tooltip ending `• Looter: not in your group`; expand Dawnfeather's boots → the
Spec row reads `not in your group`. Result: passed in the client, 2026-10-23 (the owner).

**INSPECT-6. The queue resumes when the Combat restriction lifts after the combat (DW-14).** Client:
Retail. The headless `test_inspect` (`a Combat restriction that outlives the regen edge resumes the
queue when it lifts`) covers the order where the client reports the Combat type's lift after
`PLAYER_REGEN_ENABLED`; whether the client ever does is unmeasured. In a dungeon with `/dw debug on`,
start a pull while members are still queued, and when it ends watch the `[RES] restrictions` lines
(`reason/canSendChat/canInspect/canTrade/inCombat`) → record whether the line whose last field turns
`false` comes before the one whose third field turns `true`, or is the same line. Either way the rest of the queue follows within a second or two of
the later one: `[INSPECT]` lines resume, and `/dw diagnostics` shows `parked=false`. Fail: the queue
stays parked (`queued=` above 0, no `[INSPECT]` line) until a roster change or `/dw scan`. Result: owner reported pass (2026-12-25)

## Trade

The estimator's decision is headless-tested (`test_trade_rules`); TRADE-1..4 confirm it against the
game's own trade rules. They read the Trade column's chips; the rules are the
`trade.rules.<situation>` rows, drawn on Settings › Situations (the Loot rule column) (and `/dw list`). Read each chip's tooltip, and the `TRADE` debug lines with `/dw debug on`.
TRADE-5 (the own-item timer, DW-28) and TRADE-6 (the trade helper, DW-29) are below.

**TRADE-1. Binds.** Client: Retail. A BoE drop shows `Yes` (BoE) whatever the looter's gear. A warbound or
account-bound drop and a bonus-roll drop show `No` with that reason. A drop in a follower dungeon or
a PvP reward shows `No` (legacy). Result: passed in the client, 2026-10-23 (the owner).

**TRADE-2. The looter's item level.** Client: Retail. In a dungeon or a key, a BoP drop for an inspected looter
whose equipped item in that slot is at or above the drop's item level shows `Likely` with both item
levels; one above their equipped item shows `No` (an upgrade for them); before the looter is
inspected the chip shows `Unknown` with the inspect state. Confirm one `Likely` by asking for the
item and seeing the trade succeed. More than four hours after the drop, the chip shows `No` (expired)
within half a minute, with no other event needed (the sweep). For your own BoP drop that is not an
upgrade, the chip shows `Yes` with the timer's countdown once the bag scan has read it, and `No`
(expired) once the countdown ends. Result: passed in the client, 2026-10-23 (the owner).

**TRADE-3. The raid rule.** Client: Retail. In a Normal or Heroic raid, find a BoP drop the game lets its looter
trade although it is an item-level upgrade for them, or one it refuses although it is not. Record
which rule the game applied: if raid loot is tradeable whatever the item level, the raid's default
rule changes from `personal` to `group` before release (design spec §7.2). Confirm too that
Settings › Trade's raid override to `group` turns the raid chips to `Likely` (group loot), and that
the reset restores `personal`. Result: passed in the client, 2026-10-23 (the owner).

**TRADE-4. Equipped versus owned.** Client: Retail. A looter whose equipped item is below the drop's item level but
who carries a higher one in their bags: record whether the game lets them trade the drop. The
estimator compares equipped gear only (an inspect sees nothing else); if the game counts the bags,
record it so the `Likely` chip's tooltip can say so. Result: passed in the client, 2026-10-23 (the owner).

**TRADE-5. Your own item's trade timer.** Client: Retail. The scan, the matching, the decoder, the ticker and the
warning are headless-tested (`test_trade_timer`); this check confirms the client's side. In a
dungeon, loot a BoP item that is not an upgrade for you (its tooltip says "You may trade this item
with players that were also eligible to loot this item for the next …"). With `/dw debug on`, a
`[TRADE]` line reads `scan (…): 1 own drops, 1 live timers` within about two seconds of the loot,
and `/dw diagnostics` shows `trade: timers live=1` and a `trade: drop … left=…s` line whose seconds
match the tooltip's time to the minute. Move the item to another bag slot → the same line, the same
`guid`. With the window closed `ticker=60s`; `/dw show` → `ticker=1s`; close it again → `60s`. For
the warning, wait until ten minutes are left (or `/dw set trade.warnAt 1800` and loot the item) → one chat line `[item]: 10 min left to trade it.` (or the minutes left),
once only, with no second line after a bag move or `/dw disable` then `/dw enable` (a `/reload`
forgets the warning, and warns again once).
Loot an upgrade you equip or an item with no trade line → `expired=true`, no countdown. Loot a
BoE drop → its `trade: drop` line reads `expired=false boe=true`, no countdown, and its Drops row reads
`No limit (BoE)`. The failure
looks like no `trade:` line for a tradeable item (the tooltip line or its sentence did not read:
record the tooltip text as shown), a time that drifts from the tooltip's, or a repeated warning.
Result: passed in the client, 2026-10-23 (the owner).

**TRADE-6. The trade helper.** Client: both. The guards and the call are headless-tested (`test_trade_helper`);
this check confirms the client's side, through the detail card's Trade (the Offer panel's Trade and
the give path behind it were retired with feedback-7 spec §0). In a dungeon, with a member standing
next to you who looted a drop: open that drop's detail card and click Trade → an empty trade window
with that member; cancel it. Walk out of trade range (about 11 yards) → the button is disabled with
"That player is out of trade range."; in combat → "You cannot trade in combat.", with no error from
the client and no Lua error from `CheckInteractDistance`. With `/dw debug on`, each click leaves a
`[TRADE]` `open:` line, or a `refused:` line with its reason; `/dw diagnostics` shows
`trade helper: opens=… refused=… last=…`. The failure looks like no trade window, a client
"Interface action failed" message, or a Lua error. Result: passed in the client, 2026-10-23 (the owner).

## Ask

The messaging core's decisions (token expansion, the length limit, the one-ask guard, the queue's
order and cancel) are headless-tested (`test_messaging`), and the edge's send, queue, flush, cancel
and test-mode routing too (`test_asks`); these checks confirm the client's side. Your own drops'
Offer, the Offer panel's buttons and the strip's Post my tradeables are ASK-5..7 (DW-33, on Drops since
DW-E2/DW-E3) and auto-ask is ASK-8 (DW-54); ASK-1..4
drive the edge from the chat box, with a drop already in the feed (`/dw diagnostics` names the drops; `/dw debug on`
shows the `[MSG]` lines):

```
/run local DW = LibStub("AceAddon-3.0"):GetAddon("DropWatcher"); local d = DW.LootFeed.Drops()[1]; print(d.id, d.looter.name, DW.Asks.Request("ask", d.looter.name, d.id))
```

Use a friend who knows the test is coming: every check whispers them.

**ASK-1. A whisper and its confirmation.** Client: both. In a group, out of combat and outside any encounter, with
a drop the friend looted: run the line above → the friend receives "Hi <name>, if you don't need
[item], could I have it? It'd be +N for me. No worries if not!" with the item link intact, the chat
frame shows your own outgoing whisper, and the addon prints one line `Whispered <name>: [item]`;
the print reads `sent`. Run it again → `refused alreadyAsked`, and nothing is whispered. Swap
`"ask"` for `"announce"` (the target is ignored) → "[item] is up for grabs, whisper me." in party
chat (raid chat in a raid, instance chat in a dungeon finder group) and `Announced in <channel>:
[item]`. In a party (not a raid), `/dw set messages.announceChannel RAID` and announce again → the
print reads `failed noChannel`, nothing is posted and no `Announced` line appears; Post my
tradeables prints `Not announced: You are not in a group, ...` (DW-P17). Set it back to `auto`. The failure looks like a Lua error, no whisper with `sent` printed, a broken link, or a
`[MSG] send failed` line (record its reason). Result: passed in the client, 2026-10-23 (the owner).

**ASK-2. Queued under a restriction, flushed at the kill.** Client: Retail. In a dungeon, pull a boss and, during
the fight, run the line for a drop of an earlier boss → the print reads `queued`, a `[MSG] queued
... (encounter)` line appears, and nothing is whispered. Kill the boss → within about a second of
the kill the whisper goes out with its `Whispered` line and a `[MSG] flush (restrictionLifted)` or
`flush (ENCOUNTER_END)` line. With two or three asks queued (several drops, or two friends), they
leave about 1.5 seconds apart in the order they were asked. In a Mythic+ key, an ask queued between
pulls (record whether `challengeMode` holds it) goes out at the end of the key. The failure looks
like a whisper that never leaves after the kill (`/dw diagnostics` → `messaging: queued ...` still
listed), all of them at once, or a client "Interface action failed" message. Result: passed in the client, 2026-10-23 (the owner).

**ASK-3. Cancel.** Client: both. Queue an ask during a boss fight as in ASK-2, then run it again with `Press` in
place of `Request` → the print reads `ready canceled`, `[MSG] canceled ...`, and the kill sends
nothing. Queue another, then have the friend leave the group before the kill → `[MSG] canceled ...:
left the group`, and nothing is whispered after the kill. Result: passed in the client, 2026-10-23 (the owner).

**ASK-4. A whisper during an encounter.** Client: Retail. The design queues every ask while the Encounter
restriction is active, because the client is expected to block addon chat then. In a boss fight
(outside a key), run `/run C_ChatInfo.SendChatMessage("test", "WHISPER", nil, "<friend-Realm>")`
→ record whether the friend receives it, and any error or "Interface action failed" message. If it
arrives, the queue holds asks longer than it must (design spec §9.2 and COMBAT-2's reasons are
then revisited). Then, outside combat, turn test mode on (`/dw test`) and run the ASK-1 line with
`oneAsk` in mind (a drop not asked yet) → `Test mode, not sent: ...` is printed, the print reads
`sent`, and nobody is whispered. Result: passed in the client, 2026-10-23 (the owner).

**ASK-5. Your own drops on Drops (the My drops tab until DW-E3).** Client: Retail. In a dungeon, loot three or four items
of your own: one you will not wear (a downgrade), one that is an upgrade for you, and, if the boss drops it,
a bonus-roll item. Open the window → Drops lists them with everyone's, one row each (no tab of their own,
no count on the tab): the item button, its item level, Me (your worn item, then `▼5` in red, or `▲3` in green;
FEED-49), Trade with the count of members it upgrades (`Yes (2)`; FEED-42), Them as `(Details)` (`Hidden` on
your upgrade; FEED-43), `Trade window` (`1:59:40` over a green bar that shortens, matching the item tooltip's
time to the minute once the item is in your bags, `~1:59:40` for a moment before that) and `Offer`. The
bonus-roll row reads `Bonus roll` in its Trade window and a dash in Actions whose tooltip says why (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72), and no
Hide (DW-D2); it stays listed. With ten minutes or less left, the countdown turns bold amber (no `ending
soon` words since DW-E1), and the trade timer's chat warning prints once. The strip under the table reads
`2 tradeable · next expiry 0:08:41` (FEED-45). `Offer` is cyan before anything is sent (DW-F2; red from DW-D1). There is no
Announce button in the table: the Offer panel's `Announce to group` posts "[item] is up for grabs, whisper
me." in party (instance) chat and reads `Announced`, yellow and grayed; in a boss fight it reads `Queued`
and goes out at the kill. Hover every cell and button → each tooltip says why; nothing is blank. Result: passed in the client, 2026-10-23 (the owner).

**ASK-6. The Offer panel, Offer and Trade.** Client: both. (Superseded by feedback-7, 2026-10-13: the stripe, the
`291 → 305` text and the pill are one Their eq column in the Them look, and the panel's `Trade` button is
removed; FEED-56, FEED-57. The rest holds.) On the downgrade's row click `Offer` → a panel
`Who could use this? YOUR DROP` opens docked to the window's right edge (move the window to the screen's
right edge and it docks on the left instead; make the window nearly screen-wide and it floats over the
window's right half). Its header shows the item, `You: -5 ilvl · 305 · Trade window 1:47:12`, then every
other member with a class-colored stripe, `291 → 305` and a pill (`+14 UPGRADE`, `EQUAL`, `NO UPGRADE`,
`CAN'T USE`, `CHECKING`), upgrades first by gain; in a raid the list scrolls. Click `Offer` (cyan since DW-F2) on the top
member → they are whispered "Hi <name>, [item] is tradeable and looks like +14 for you. Want it?" and the
button reads `Offered` in yellow, as does the row's `Offer` on Drops (FEED-32). Standing far from them,
`Trade` is grayed with "That player is out of trade range."; walk up → click it → the trade window opens
with the item already placed; cancel it. `Announce to group` posts the announce once. On the upgrade's row,
`Offer` opens the panel and the row's Trade count and `(Details)` are now drawn (FEED-43). Close the panel
with its close mark. Result: passed in the client, 2026-10-23 (the owner). (RX-23: `/dw test`, then
`Offer` on a sample drop of yours → the panel shows an amber TEST strip directly under its title band,
the item header below it; in a simulation a drop of yours shows the cyan SIM strip; a live drop shows
none. The panel's foot is the window's footer look: no fill, a hairline along its top, Announce to group
at its left and `N members · sorted by gain` muted at its right, hover it → the order. Result: )

**ASK-7. Post my tradeables.** Client: both. With two or more tradeable drops of yours, click `Post my
tradeables` on the strip under the Drops table (since DW-E3) → one party (instance) chat line `Up for trade, whisper me:
[item] [item]` with every link intact; with enough drops to pass 255 characters (or long names in a
raid) it is two or more lines, none cut mid-link. Click it again → it posts again. With none
tradeable the strip, and the button with it, is not shown (FEED-45). In test mode (`/dw test`) the lines are printed, not sent. Result: passed in the client, 2026-10-23 (the owner).

**ASK-8. Auto-ask.** Client: both. Its timing, its checks and its cancel rules are headless-tested (`test_auto_ask`); this
confirms the client's side. Settings › Messages › Auto-ask › Ask automatically on → chat reads the one-time
notice (`Auto-ask is on: … 5 or more item levels … 10 seconds after the boss kill or the drop.` and how to
turn it off); turn it off and on again → no second notice, and none after a `/reload`. `/dw test` with it on
→ about 10 seconds later chat reads `Test mode, not sent: …` for the sample drops that qualify, and nothing
is whispered. In a dungeon with `/dw debug on`, kill a boss whose loot gives someone else a likely tradeable
upgrade of 5+ item levels for you → `[MSG] auto-ask scheduled` when the drop lands, then 10 seconds after
the kill (or the drop, if later) the whisper goes with `Whispered <name>: [item]` and the row's Ask reads
`Asked`. Repeat with each cancel: press Ask yourself first (one whisper only) or have the looter leave the
group (none; dismissing the row was a cancel until DW-D2 removed it); each logs `[MSG] auto-ask canceled`
with its reason. Pull the next boss while one is waiting → nothing goes during the fight, and it goes 10
seconds after that boss dies. Result: passed in the client, 2026-10-23 (the owner).

**ASK-9. Auto-ask after leaving an encounter (DW-62).** Client: both. Auto-ask on, `/dw debug on`, in a dungeon
group. Pull a boss, then hearth out (or release and run out) before it dies. After the loading
screen (or a moment later, when the client reports the Encounter restriction lifted after it;
M6 review) the console reads `[MSG] auto-ask: left the encounter without its end; …` (only when
one was held) and `/dw diagnostics` shows auto-ask `inEncounter=false`. Have a member loot a likely
tradeable upgrade for you (or `/dw add` one naming them) → the whisper goes after the delay, not at
the next boss or `/reload`. Back inside, pull a boss and cross into another part of the instance
during the fight → nothing is asked until the boss dies. Result: passed in the client, 2026-10-23 (the owner).

**ASK-10. A stored announce channel without its group is refused (DW-P17, review ANN-1).** Client: both. One of
your own drops in the feed (`/dw add <item link>`), Settings › Messages › Announce channel = **Party**.
Solo: open the drop's Offer panel and press **Announce to group** → chat says `Not announced: You are
not in a group, so there is no channel to post in.`, no red system line about the party, and the
button stays pressable. Join a party with the second character and press it again → `Announced in
Party: [item]`, and the party sees it. Then set Announce channel = **Instance**, stay in the home
party (ANN-1b: a premade group outside an instance) and press it → refused with the same line,
nothing posted. Post my tradeables in the same two states → `Not announced: …` solo, posted in the
party. Set it back to Automatic after. A step that prints `Announced in` without the line appearing
in that channel is the failure. Result: passed in the client, 2026-10-23 (the owner).

**ASK-11. Ask on an off-spec drop sends the off-spec whisper (feedback-19, DW-O2).** Client: Retail. The headless
`test_offspec_ask` covers it. `/dw test`: Brightmane's one-hander under the last raid boss (an off-spec
upgrade into an empty slot) offers Ask; hover it → `Ask for off-spec`, `Ask for it for your Holy
off-spec.`. Click it → chat prints `Test mode, not sent: Hi Brightmane, if you don't need [item],
could I have it for my off-spec? …` (the For off-spec template, Settings › Messages › Templates, its
gain `an empty-slot upgrade`) and the button reads Asked. Kragmar's bracers (an
off-spec sidegrade) also offer Ask; Thornbrew's boots (an off-spec downgrade, tradeable) read `No action`,
hover → `It is not an upgrade for you.`. In a
real group, with a drop your current spec can't use but another spec of your class gains from, Ask
whispers the looter that text with the off-spec difference as the gain; a second Ask on the same
drop is refused (one ask per item per looter). Result: passed in the client, 2026-10-23 (the owner).

**ASK-12. The Offer button toggles the Offer panel (feedback-21 H4).** Client: both. The headless
`test_offer_panel` covers it. `/dw test`, Drops tab: click one of your own drops' **Offer** → the
Offer panel opens for it. Click the same **Offer** again → the panel closes. Open it again, then
click another of your drops' **Offer** → the panel stays open and now shows that drop; its Offer
closes it. Hover an Offer → its tooltip has `• Again: closes the panel`. Repeat on a row's detail
card (click the row, then the card's Offer) and in the compact layout (`/dw compact`, a card's
Offer): each opens and then closes it. `/dw offer <item link>` with the panel already open on that
drop leaves it open. Result: passed in the client, 2026-10-23 (the owner).

**ASK-13. No Offer when no other player is in your group (DW-07; image-66).** Client: both. The headless
`test_offer_alone` covers it. Solo in the open world, loot a tradeable drop of your own (or add one
with `/dw add <item link>`), Drops tab → its Actions reads the gray **No action**, not Offer; hover it
→ `• Why: no other player in your group`. Its detail card's first action and its compact card read
No action the same way. `/dw offer <item link>` prints `Not offered: There is no other player in
your group.` and opens no panel, and the strip under the table shows no **Post my tradeables**
(Scan group and Expand all stay). Repeat in a delve with Brann and in a follower dungeon (its party all
followers) → No action on every drop of yours, with the same tooltip. Then, with one of those drops
still tradeable, join a party with another player (or have one join yours) → within a moment the
row reads **Offer** again without a click, Post my tradeables is back on the strip, and the Offer
panel opens from it; have that player leave with the panel open → the panel closes, Post goes and
the row reads No action again. `/dw test` keeps
its own drops' Offer while solo. Result: Owner reported pass, 2026-10-31.

**ASK-14. A failed send is said in words (DW-1).** Client: both. The headless `test_asks` (`fail
words`), `test_mine_cells` and `test_window_group` cover it. In a party (not a raid), with one of your
own drops in the feed, set Settings › Messages › Announce channel = **Raid**, open its Offer panel and
press **Announce to group** → chat prints exactly one line, `Not sent: Your announce channel, Raid,
does not match your group.`, nothing is posted, and the button reads Retry; hover it → `• Not sent:`
with the same words, never `noChannel`. Leave the party and press it again → `Not sent: You are not
in a group, so there is no channel to post in.` (or the Offer refusal of ASK-13 first). Set it back to
Automatic after. A raw key (`noChannel`, `noApi`) or a file path in chat or in the tooltip is the
failure. Result: owner reported pass (2026-12-25)

**ASK-15. Auto-ask prompts; the whisper is your click (DW-5).** Client: both. The headless
`test_auto_ask`, `test_offspec_ask` and `test_sim_scenario` cover it; it moves ASK-8's expected result,
whose pass recorded the old automatic whisper. Settings › Messages › Auto-ask › Ask automatically on →
the one-time notice now reads `… a prompt shows 10 seconds after the boss kill or the drop; click its
Ask to whisper your ask template.` (a profile that heard the old notice hears no new one). In a group,
have a member loot a likely tradeable upgrade of 5+ item levels for you (or `/dw test`) → about 10
seconds after the kill or the drop a toast titled `Auto-ask: click Ask to whisper` shows and stays
(no countdown), and nothing is whispered. Click its Ask → one whisper with `Whispered <name>:
[item]` (in test mode `Test mode, not sent: …`) and the prompt goes. Repeat with Settings › Alerts ›
Toast off → the prompt still shows; click its close mark → it goes and nothing is whispered. Fail: a
whisper with no click, a prompt that closes itself, or a Lua error. Result: owner reported pass (2026-12-25)

**ASK-16. Post my tradeables is paced, and says a failure once (DW-6).** Client: both. The headless
`test_offer_panel` (`handlers: Post my tradeables sends its first line now`, `a stand-down mid-post`,
`a mismatched stored channel`) covers it; it moves ASK-7's expected result. With enough tradeable drops
of yours for two or more lines (a raid, or long names), click **Post my tradeables** → the first line
posts at once and each next one about 1.5 seconds after the one before, every link intact. In a party
(not a raid), set Settings › Messages › Announce channel = **Raid** and click it → exactly one chat line,
`Not announced: Your announce channel, Raid, does not match your group.`, and nothing posted. Set it
back to Automatic after. Fail: every line in the same instant, one failure line per post line, or a
Lua error. Result: owner reported pass (2026-12-25)

## Situations

The classifier's truth table is headless-tested (`test_situations`); these checks confirm that the
real client's answers land in the right row. Each reads the `situation` lines of `/dw diagnostics`,
with `/dw debug on` for the `[SIT]` change lines. The settings are Situations (PANEL-4);
the `/dw situation` verb's check is SLASH-5.

**SIT-1. Open world.** Client: both. Alone in a city → `situation: solo`. Invite a friend → a `[SIT] situation
solo -> openWorldGroup (GROUP_ROSTER_UPDATE)` line, and the report reads `openWorldGroup`. Leave the
group → back to `solo`. Result: passed in the client, 2026-10-23 (the owner).

**SIT-2. Dungeons and Mythic+.** Client: Retail. Zone into a Normal or Heroic dungeon and a Mythic 0 → `dungeon`
with `difficulty=1`, `2` or `23`. Start a keystone → `mythicPlus` (the line names
`CHALLENGE_MODE_START`, `challengeMode=true`); after the timer ends it stays `mythicPlus` until you
leave. Result: passed in the client, 2026-10-23 (the owner).

**SIT-3. Raids.** Client: Retail. Queue for LFR → `raidLFR` (`difficulty=17`). A Normal, Heroic or Mythic raid →
`raid` (14, 15 or 16). A legacy raid run solo still reads `raid`. Result: passed in the client, 2026-10-23 (the owner).

**SIT-4. Follower dungeons, delves, scenarios and PvP.** Client: Retail. A follower dungeon → `followerDungeon`
(`difficulty=205`, `follower=true`). A delve → `delve` (`difficulty=208`, `delve=true`). Any other
scenario → `scenario`. A battleground or an arena → `pvp`. If a difficulty id reads differently from
these, record it: the ids live in `core/Constants.lua`. Result: passed in the client, 2026-10-23 (the owner).

**SIT-5. Disabled and back.** Client: both. With `/dw debug on`, `/dw disable` in the open world, zone into a
dungeon, `/dw enable` → one `[SIT] situation nil -> dungeon (standUp)` line, and no `[SIT]` line while
disabled. Result: passed in the client, 2026-10-23 (the owner).

**SIT-6. The Loot rule column fits (DW-02; D-18, image-38).** Client: Retail. Settings › Drops › Situations at the
default Settings window size → the five columns read Situation, Track, Auto-open, Quality and Loot
rule, and every Loot rule dropdown shows whole, its arrow left of the scroll bar, with no cell
overlapping the next ("Follower dungeon" clear of its Track box). Open a Loot rule dropdown and a
Quality one → each list reads in full. Repeat under **Obsidian** and **Glass** with **Ignore settings
panel** unticked, and under Ka0s Default with it ticked. Result: Owner reported pass, 2026-10-31.

**SIT-7. The owner's Situations defaults (DW-06; image-64).** Client: Retail. Settings › Profiles → create a new
profile and switch to it (or log in a character that has never had one). Settings › Drops › Situations
→ Auto-open the window is ticked, and the table reads: Mythic+, Dungeon, Follower dungeon, Raid,
Delve, Scenario and Solo with Track and Auto-open ticked; Raid Finder with Track ticked and
Auto-open unticked; PvP and Open world group with neither, their row dimmed. Quality is `Use global`
on every line. Loot rule is `Personal loot` on every line but PvP, which reads `Legacy loot`
(Follower dungeon now reads Personal). Switch back to your own profile → every cell you had set is
as you left it. Result: Owner reported pass, 2026-10-31.

**SIT-8. The loot-spec reminder (DW-7, issue #7).** Client: Retail. Settings › Drops › Situations → a
**Loot specialization** heading sits between Opening and closing and Tracking, with **Loot
specialization reminder** unticked on a fresh profile; hover it → the tooltip says it never changes your
loot specialization and waits until combat ends. Tick it. Set your loot specialization to another spec
(the player portrait's right-click menu, Loot Specialization) and zone into a dungeon → one chat line
`Your loot specialization is <that spec>, but you are playing <your spec>.` once the loading screen ends.
Walk around the instance → no second line, and starting a keystone there prints nothing more; a `/reload`
inside counts as a new entry and prints one more line. Leave and zone back in → one line again.
Set it to **Current Specialization** (and then to your own spec by name) and zone in → no line. Untick the
row and zone in with another spec set → no line. The loot specialization is never changed by the addon.
Fail: no line, a line on Current Specialization or your own spec, more than one line per entry, or a Lua
error.
Result: pass (owner-marked 2026-12-16)

**SIT-9. The loot-spec reminder waits for combat, and is absent on WoW Forever (DW-7).** Client: both.
Retail: with the reminder on and another loot spec set, enter an instance while in combat (a follower
dungeon pulled at the door, or a raid entered mid-fight) → no line while fighting, then the line once
combat ends. `/dw sim start dungeon` with it on → one line, `[sim] Your loot specialization is <another spec of
your class>, but you are playing <yours>.`, once the group forms, and none with the row off (SIT-10;
docs/test-sim/2026-12-14 TS-3). WoW Forever:
Settings › Drops › Situations has no Loot specialization heading and `/dw get lootSpecReminder` says
there is no such setting; zoning into a dungeon prints nothing about a loot specialization. Fail: a line
in combat, a simulated line without its `[sim]` mark or with the row off, the row on WoW Forever, or a Lua
error.
Result: pass (owner-marked 2026-12-16)

**SIT-10. The loot-spec reminder in a simulation (docs/test-sim/2026-12-14 TS-3).** Client: Retail (WoW Forever
checked silent). Settings › Drops › Situations → tick **Loot specialization reminder**; hover it → the
tooltip ends `/dw sim start dungeon shows it.` Leave your loot specialization on Current Specialization.
`/dw sim start dungeon` → exactly one chat line `[sim] Your loot specialization is <another spec of your
class>, but you are playing <yours>.` when the group forms. `/dw sim stop`, `/dw sim start key` → one line
at the join and none when the key starts. `/dw sim stop`, `/dw sim start world` → no line. After `/dw sim
stop`, the player portrait's Loot Specialization menu still reads Current Specialization (nothing was
changed). Untick the row and `/dw sim start dungeon` → no line. WoW Forever: `/dw sim start dungeon`, `raid`
and `world` print nothing about a loot specialization. Fail: no line, a line without `[sim]`, more than one
line per scenario, a line from `world`, a changed loot specialization, or a Lua error.
Result: pass (owner-marked 2026-12-16)

## Quality

The gate's decision is headless-tested (`test_quality_gate`); these checks confirm it on real loot.
Set the `feed.quality.*` rows on Settings › Drops › Quality (or with `/dw set`); its closing line,
`In force now: …`, must read what the filter bar reads.

**QUAL-1. Fixed.** Client: both. Drops › Quality mode `Fixed` at Rare, upgrade override off. In a dungeon, an
Uncommon drop for another player is not listed and a Rare or Epic one is; the filter bar reads
`Quality: Rare+`. With `/dw debug on`, the hidden drop's debug line names the threshold. Result: passed in the client, 2026-10-23 (the owner).

**QUAL-2. Upgrade override.** Client: both. Same settings with the upgrade override on: an Uncommon drop that is an
upgrade for you (an empty or low slot) is listed; one that is not an upgrade stays hidden. Result: passed in the client, 2026-10-23 (the owner).

**QUAL-3. Dynamic per slot and whole character.** Client: both. Mode `Dynamic per slot`: a Rare drop for a slot where
you wear Epic is hidden, and a Rare ring is shown when your lower ring is Rare; the filter bar reads
`Quality: Match slot`. Mode `Dynamic whole character`: the filter bar reads
`Quality: Match gear (<quality>+)` with the most common quality you wear (shirt and tabard not
counted), and the diagnostics report shows the same threshold. Result: passed in the client, 2026-10-23 (the owner).

**QUAL-4. Per-situation override.** Client: both. Global mode `Fixed`, and Situations sets the dungeon's
`Quality` to `Dynamic per slot`. Entering a dungeon switches the filter bar to `Quality: Match slot`;
leaving it, back to `Quality: Rare+`. `Use global` restores the global mode. Result: passed in the client, 2026-10-23 (the owner).

## Scoring

**SCORE-1. Pawn.** Client: Retail. With Pawn installed and Settings › Comparison › Scoring › Score with on
`Automatic`: `/dw diagnostics` → `scoring: scorer=auto inUse=pawn` and `pawn ready=true scale=<your
spec's scale>`. `/dw add <shift-click a ring you carry>` → the detail card's **Pawn** line shows a
signed score, and a drop at a higher item level that Pawn scores lower reads `SIDEGRADE` with the
reason "Item level and score disagree". On a looter's drop once they are inspected, their side's
score uses their spec's scale. Turn Pawn off in the AddOns list and `/reload` → `inUse=none` (or
`weights` when you have set any), the footer reads `Pawn: off`, and verdicts are item level alone.
Score with `Pawn` while Pawn is off → `scorer=pawn inUse=none`. Result: passed in the client, 2026-10-23 (the owner).

**SCORE-3. Pawn counts once it is initialized (DW-62).** Client: both. Pawn installed, weights set for your spec,
Score with on `Automatic`. `/reload` and type `/dw diagnostics` straight away, then again ten
seconds later → the scoring line never pairs `inUse=pawn` with `pawn ready=false`: before Pawn is
ready it reads `inUse=weights`, after it `inUse=pawn`. Result: passed in the client, 2026-10-23 (the owner).

**SCORE-4. Pawn works out of the box (feedback-21 H1).** Client: Retail. Pawn installed with its default settings
(nothing imported, no weights set), Score with on `Automatic`. `/reload` → the footer reads
`Pawn: on` and `/dw diagnostics` → `scoring: scorer=auto inUse=pawn` and `pawn ready=true
scale=<your spec's Pawn scale>`, not `scale=none`. `/dw add <shift-click a piece for your slot>` →
the detail card's **Pawn** row shows a signed score, never "no scorer in use"; its sign agrees with
Pawn's own upgrade arrow on that item's tooltip. On a Monk, the scale named is the one for your
spec (Windwalker is Pawn's third Monk scale, Mistweaver its second). For an inspected looter's drop,
the Them cell's tooltip in the Drops table shows a **Score** row, valued on their spec's scale.
Result: passed in the client, 2026-10-23 (the owner).

**SCORE-5. The scale you show in Pawn (feedback-21 R4).** Client: Retail. Pawn installed, Score with on
`Automatic`. In Pawn's scale list, hide your spec's starter scale and keep one custom scale visible
(an imported Raidbots or QE string, or a copy of the starter with its weights changed). `/reload` →
`/dw diagnostics` reads `scoring: pawn ready=true scale=<your custom scale>`. `/dw add <shift-click
a piece for your slot that Pawn shows no upgrade arrow for>` → the detail card's **Pawn** row is
not positive, agreeing with Pawn's tooltip; show the starter scale again and hide the custom one →
`scale=<the starter scale>`. Result: passed in the client, 2026-10-23 (the owner).

**SCORE-2. Your weights and the Pawn import.** Client: Retail. Without Pawn, set Score with to `My weights`. In
Settings › Comparison › Weights, paste a Pawn scale string (Pawn's Export of your spec's scale) into
**Import a Pawn scale** and press Enter → chat reads `Imported <name> into <spec>: n weights.` and
lists the Pawn keys not scored; the sliders show the imported values; the other specs keep theirs.
Paste `hello` → chat says it is not a Pawn scale string and nothing changes. `/dw diagnostics` →
`scorer=weights inUse=weights`. `/dw add` two drops of one slot whose stats differ → the score line, labeled **Weights**,
shows the weighted score's change and the verdict follows it as SCORE-1 describes. Result: passed in the client, 2026-10-23 (the owner).

## History

**HIST-1. A completed trade.** Client: both. Needs a group member and a tradeable drop. In a dungeon, let a
member loot an item that is a downgrade for them and an upgrade for you; press its Ask. Trade with
them (they put the item in), both accept → with `/dw debug on`, the console shows `[TRADE] trade
with <name> completed: gave 0, got 1` and `history: <item> received`; the Drops row's Ask
button reads `Traded ✓` and the History tab's row `Received`. Then trade one of your own drops away
(its Drops row's Offer › Trade, both accept) → its History row reads `Traded away` and the row's Offer
turns green. Cancel a trade
before both accept → nothing changes. Then a trade that fails after both accept (the partner's bags
full, or one of you walks out of range as the second accept lands) → no `completed` line and the
History row keeps its outcome. If no `completed` line appears after a real trade, record what
`/etrace` shows for `TRADE_ACCEPT_UPDATE`, `TRADE_CLOSED` and `UI_INFO_MESSAGE` (its message type
beside `/dump LE_GAME_ERR_TRADE_COMPLETE`) around the accept, and in which order. Result: passed in the client, 2026-10-23 (the owner).

**HIST-2. The History tab, and the Drops tab across a reload (DW-51; DW-Q0, feedback-15 spec §0).** Client: both.
In a dungeon, after a few drops (one of them yours, still tradeable), note the Drops tab's headers
and rows, then `/reload` → the Drops tab shows the same drops under the same boss or key headers
(Content: This session), each judged again: Me against your gear now, Them as the inspects return,
your own drop's countdown, Offer and Post my tradeables back once the bag scan matches it. No
window opens on its own, no toast shows and no automatic ask is sent for them; a drop you asked for
before the reload reads `Asked` (not `Ask`). `/dw clear`, loot one item, `/reload` → only that item
comes back (the same after Clear on boss kill). Loot one more item →
it joins the feed as usual, and the History tab gains that one drop only (no restored drop is
recorded twice). Log out and back in → the Drops tab is empty (the session is the login) while
History keeps everything; This session there now starts at the login.
Then `/dw history` → the tab opens on View:
All, Content: All and Character: All (feedback-13 spec §0), the drops are under their encounter's header (the newest open), each row
with its Outcome; a header of an older day reads `n days ago`. Right-click a row → a menu with
`Mark as declined`; choose it → the row reads `Declined`; right-click again → `Clear declined`
puts the earlier outcome back. Content: This session → only this login's drops, a reload's included. Settings ›
Drops › Retention › Purge history… (since DW-Q3, Clear history until 2026-12-09; HIST-6) → a confirmation; No keeps everything, Yes empties the tab on this and your other characters, and chat
reads `History cleared.` Result: passed in the client, 2026-10-23 (the owner).

**HIST-3. Keep history for (DW-A5, feedback-2 spec §5).** Client: both. On the first login on this build, `/dw
debug on` → one held `[Migrate] v3 -> v4` line, and every kept group is still there; the History
footer reads `n groups, m drops · kept for 90 days` (no `of 20 groups kept`). Settings › Drops ›
Retention › Keep history for lists 7, 14, 30, 60, 90 and 180 days and Never delete. Pick 180 → taken at
once, no question. With a group older than 7 days kept (or `/dw test`, whose `Placeholder boss
(alt)` is ten days old; since feedback-17 nine of its groups are older than 7 days), pick 7 days → a confirmation, `This deletes n groups (m drops) older than 7
days.`; No → the dropdown reads 180 again, chat says nothing was deleted, and every group stays; pick
7 again and Yes → the older groups leave the tab at once. Pick 7 days with an older group kept and
`/reload` while the confirmation is still open → after the login the dropdown reads the window
agreed before, and no group leaves the tab (an unanswered confirmation deletes nothing). Never delete → the footer reads `kept
forever`. `/reload` with a group older than the window kept → about five seconds after the login it
leaves the tab (`/dw debug on` shows `history: login prune`). Log on to an alt → the same window and
the same groups (account-wide); switch profile → the window does not change. `/dw diagnostics` →
`feed: history groups=n drops=m/5000 keep=90d`. Result: passed in the client, 2026-10-23 (the owner).

**HIST-4. The prune after a disabled start, and a stale confirmation (DW-A9, feedback-2 spec §8,
FB2-10).** Client: both. The headless `test_history_retention` (`enabled later in a session that started
disabled`, `a later change that deletes nothing retires the open popup`, `only the latest popup's
answer counts`) covers the same ground. With a group older than the window kept, `/dw disable`,
`/reload`, wait ten seconds, then `/dw enable` → about five seconds later the old group leaves the
History tab (`/dw debug on` shows `history: login prune`), once only: `/dw disable` and `/dw enable`
again prunes nothing more. With an older group kept, pick 7 days so the confirmation opens; leave it
open and pick 90 days (deletes nothing) → the confirmation closes; if it stays on screen, its Yes
deletes nothing and the dropdown still reads 90. Pick 7 days, then 14 days while the first
confirmation is open → only the 14-day question counts: Yes deletes what 14 days puts out of reach
and the dropdown reads 14. Result: passed in the client, 2026-10-23 (the owner).

**HIST-5. The undone Expired, and This instance across a reload (DW-Q0, feedback-15 spec §0).** Client: Retail.
The headless `test_feed_restore` covers both. A drop of yours whose History row reads `Expired`
while its bag tooltip still shows a trade time (a false Expired from a rule estimate, the owner's
2026-10-16 report): once the trade timer reads it (open the bags, or wait for the scan) → the row
returns to what it read before (`Seen`, `Asked` or `Offered`); a drop whose trade time really ran
out stays `Expired`, and a row you marked `Declined` keeps that. In a dungeon with drops from the
first boss, Content: This instance, `/reload` → the same drops still show (This instance kept its
start); leave and enter another instance, or log out and in → This instance starts again. Result: passed in the client, 2026-10-23 (the owner).

**HIST-6. Purge history… lives in Settings (DW-Q3, feedback-15 spec §3; Clear history until the settings rework of 2026-12-09).** Client: both. The headless
`test_settings_pages`, `test_history`, `test_footer_row` and `test_compact_history` cover it. The
History tab's strip reads, right to left, Sort and `Expand all` in the full layout and `Expand all`
alone in compact: no `Purge history…` on either. `/dw config` → Drops › Retention → under the History
heading: Keep history for, then a line reading the History tab footer's own `N groups, M drops · kept for
90 days`, then `Purge history…` on a line of its own (options-ui-§21's order since the 2026-12-09 polish run;
beside Keep history for until then); hover it → its tooltip. Click it → the confirmation
`Purge the drop history on every character? This cannot be undone.`; No keeps everything; Yes
empties the History tab on this and your other characters, chat reads `History cleared.` and the line
above the button reads `0 groups, 0 drops · …` with the page still open. With
`/dw test` on, the line counts the sample groups and Yes empties only them: turn test mode off → the
account's history is still there. Result: pass (owner-marked 2026-12-10)

**HIST-7. The History tab's detail card (DW-Q4, feedback-15 spec §4).** Client: both. The headless
`test_history_card` covers it. On the History tab each row has the Drops rows' chevron and is
indented under its header. Click a row → a card opens under it in the Drops card's style (the rows
below move down, the chevron points up, the row is tinted gold): the item and its chips (slot, type,
`ilvl N`, the outcome in its color), FOR YOU · AT THE TIME with the verdict and its deltas, FOR THE
GROUP with the looter and the Them verdict (on your own drop `Name [YOU]` and a Them line saying it
is not kept), the trade estimate in the Drops card's words, WHEN AND WHERE (the time, the instance,
boss and difficulty, the character that saw it). Click another row → the card moves; click the open
row → it closes. Right-click a row → the menu still opens and nothing expands. Link in chat → the
item's link in the chat box. Mark declined → the outcome reads `Declined` and the button `Clear
declined`; Clear declined → the earlier outcome. On a drop of this session still in the Drops tab,
Show in Drops → the Drops tab, the drop's header open and its card expanded; on an earlier
session's entry it is off and its tooltip says why. `/dw compact` → the same card, stacked, under
the clicked card. Result: passed in the client, 2026-10-23 (the owner).

**HIST-8. The row menu as the skinned Ka0s menu (V89A-DWH, SM-07).** Client: both. The headless `test_history` covers
the rows handed to the library and the fallback. `/dw history` (or `/dw test` for sample entries),
right-click a row → a menu opens at the pointer, the same Ka0s menu Filters ▾ opens in compact (not the
client's own), with one row, `Mark as declined` (`Clear declined` on a declined entry). Choose it → the menu
closes and the row reads `Declined`; right-click again → `Clear declined`, which puts the earlier outcome
back. Right-click a cell, and a compact card (`/dw compact`) → the same menu. Right-click a second row while
it is open → it moves to the pointer with that row's entry. A press elsewhere, Escape on the window or
`/dw hide` closes it. The menu wears the skin in force (cycle a few). Fail: the client's menu, a menu under
the row instead of at the pointer, or a pick that changes nothing.
Result: owner reported pass (2026-12-25)

**HIST-9. The History is kept for 90 days by default (DW-01).** Client: both. On an account that never changed Keep
history for, or left it at 30 days, log in and open Settings › Drops › Retention → Keep history for reads
90 days, and the History tab's footer says `kept for 90 days`. Pick 14 days (Yes if asked), `/reload` →
still 14 days. Pick 30 days, `/reload` → still 30 days. Put it back. Fail: 30 days on the first look, or
a window you chose replaced by 90.
Result: pass (owner, 2026-12-30)

## Insights

Issue #12 (DW-N1..DW-N4; [`superpowers/specs/2026-11-05-drop-watcher-insights-design.md`](superpowers/specs/2026-11-05-drop-watcher-insights-design.md)).
The Insights tab draws charts over the kept history through LibKa0s-Charts-1.0. Its own bar holds seven
filters, and the strip at the bottom names the period the kept history covers.

**INSIGHT-1. The tab, its tooltip and the period.** Client: both. `/dw insights` → the window opens expanded on a
third tab, Insights, after History, in both layouts. Hover the tab → the tooltip says what it holds
and the period the kept history covers. The strip at the bottom reads `Kept for 90 days: <first day> –
<today> · n drops in m groups` with the default retention. Set Settings › Drops › Retention › Keep
history for to 14 days (confirm if asked) → the caption reads `Kept for 14 days: …` at once, with no
`/reload`, and the tab's tooltip agrees. Never delete → `Every kept day: since <first day> · …`. Put the
retention back after. Fail: no third tab, a caption that keeps the old window, or a Lua error.
Result: Passed (owner, 2026-11-05)

**INSIGHT-2. The filters.** Client: both. On real history, open each of the seven dropdowns (Character, Instance,
Difficulty, Situation, Date, Quality, Category) → each lists only the values present in the kept
history, each with its drop count (`Ruby Life Pools (14)`), under an `All …` head with the total.
Closed, the head reads `All instances (n)`, where n is the number of values. Pick an instance → the
cards and sections redraw, and the other dropdowns' counts shrink to that instance; the other
dropdowns list only values that still have drops, so a pick from them can never empty another one.
With the instance still picked, pick a Date range that has drops but none from that instance (Last 7
days for an instance last run before then, or Today after a run elsewhere) → the Instance dropdown,
which no longer has a match, falls back to All, and the tab shows that range's drops, not an empty
tab. The Date dropdown lists All kept days, Today and the shorter windows under the
retention (Last 7, 14, 30 and 60 days at 90). Reset filters on the strip → every dropdown back to
All. Switch to History and back → the picks are kept for the session. Fail: a value with no drops
listed, a count that does not match the cards, a pick that leaves the tab empty with no way back, or a
Lua error. Result: Passed (owner, 2026-11-05)

**INSIGHT-3. Cards and sections on real history.** Client: both. With every filter on All → eight cards in two
rows of four (Drops seen, Upgrades for me, Asks sent, Items received, Ask success, Active days,
Offers sent, Traded away). Hover each → its numbers. Ask success reads a dash when no ask was sent,
and is green from 50%. Below the cards the sections sit under four dividers, Loot, Upgrades, Trades
and Activity, in this order: Drops by outcome (with its legend), Your verdicts, Trade estimates on
others' drops, Upgrades for me by instance, Upgrades for me by boss, Top instances for upgrades beside
Most generous group members, Item level gained from items received, Asks per day, Drops per day, When
items drop, and drops by looter class, quality, slot and category. Hover a bar, a segment, a list row and a day →
each shows its numbers. Pick a filter that leaves a section with nothing (for example Situation:
Mythic+ for Upgrades for me by boss) → the section keeps its heading with one muted line under it
(`No upgrades for you from a boss kill in these filters. Mythic+ keys are kept as whole runs.`). A
Date range with no drops at all → the cards and sections hide and one line reads `No drops match these
filters.` The footer shows no Sort on Insights, and Sort is back on History. The shared filter bar is
hidden on Insights and back on History. Fail: an overlapping section, a hover with no numbers, a
blank section with no line, a Sort in the Insights footer, or a Lua error. Result: pass (owner-marked 2026-12-29)

**INSIGHT-4. An ask that ends in a trade, then equip the item.** Client: both. Needs a group member and a tradeable
drop that is an upgrade for you, as HIST-1. Note Asks sent, Items received and Ask success. Press its
Ask, trade with them and both accept → Asks sent and Items received each go up by 1 and Ask success
moves with them. Item level gained from items received has a row for the item, `from <member> · <day>`,
with the gain the Me verdict showed before the trade (`+n`), and Most generous group members lists
the member. Now equip the item and wait for the gear rebuild → the History row's Me reads the item as
equal to itself (sidegrade 0), but the Insights row still shows the gain from before (it is the
verdict kept at the trade). Fail: the gain drops to 0 after equipping, or Asks sent does not move.
Result: Passed (owner, 2026-11-05)

**INSIGHT-5. Test mode.** Client: both. `/dw test`, then the Insights tab → the amber test-mode strip sits directly
under the tabs (not one bar's height lower), and every card has a number: Offers sent and Traded away
included. Every section draws rows and none shows its empty line: Drops by outcome has Expired among
others' drops, Upgrades for me by boss lists raid bosses, Most generous group members has Kragmar
with more than one item, Item level gained from items received has one row marked `as last judged`
(the legacy sample), and Drops by category lists Equipment, Tier token, Mount, Pet, Toy, Recipe,
Cosmetic, Lockbox, Container, Reagent, Quest item and Other loot. With Keep history for at 90 days the two
strips are headed Asks per week and Drops per week, and hovering a bar names `Week of …`; pick Last 30 days
→ they read Asks per day and Drops per day; back to All → by week again. With Keep history for at 30 days,
turn test mode off and on → they are by day from the start. When items drop has quiet and busy hours. The
History tab has a raid boss about three weeks back whose five drops read `Lockbox`, `Container`, `Reagent`,
`Item`, and `Darkmoon card` (Retail: `Quest item`) in gold. Hover Asks sent → one ask is counted from an item received before asks were
stamped. The Character dropdown lists you and Emberwick. Turn test mode off → the tab shows your own
account's history again at once, with the filters corrected against it. Fail: an empty section, the
strip a bar's height below the tabs, a week view after Last 30 days is picked, or the samples left behind. Result:

**INSIGHT-6. The simulator.** Client: both. With some real history kept, `/dw sim start dungeon`, `/dw sim pause`,
`/dw sim loot 2 me`, then a member's drop, and `/dw sim trade <its id>` for one of each (as SIM-5)
→ the Insights tab shows only the simulation's drops (Drops seen counts them, not your real
history), the cyan simulation strip sits under the tabs, and Items received or Traded away moves with
the trade. `/dw sim stop` → the tab is back on your real history; `/dw history` shows no simulated
drop. Fail: the real history mixed into the simulation's, or left behind after the stop. Result: Passed (owner, 2026-11-05)

**INSIGHT-7. Compact layout, a skin switch, a resize.** Client: both. Switch to the compact layout (`/dw compact`)
at its 400-pixel minimum on Insights → the filter bar wraps to several rows, the cards are two to a
row, and Top instances and Most generous stack one above the other; no text runs past the edge.
Switch skins on General → Skin (Ka0s Default, then another) with the tab shown → the cards, bars and
headings repaint in the new skin at once, and the class colors (Drops by looter class, Most generous)
and quality colors (Drops by quality, the item names in Item level gained) stay right. Back in the
full layout, drag the window's resize grip → the sections lay out again to the new width. Fail:
clipped or overlapping charts, colors that keep the old skin, or a Lua error. Result: Passed (owner, 2026-11-05)

**INSIGHT-8. The slot of an item you cannot equip, and a Watched item.** Client: both. Hold a mount, pet or toy
item and a tier token in your bags, and run `/dump C_Item.GetItemInfoInstant(<itemID>)` for each →
note the fourth value (the equip slot) for both. Pass if it matches docs/known-limitations.md's
Insights note (both `INVTYPE_NON_EQUIP_IGNORE`, so a pre-#13 mount would read as a tier token);
otherwise correct the note and modules/InsightsFilters.lua's header. Then put a reagent on Always
watch (`/dw whitelist add <link>`), loot one (or `/dw sim` with it) and open Insights → the Category
dropdown lists `Watched item (1)` last, and Drops by category counts it there, not under Equipment
or Tier token. Fail: a different slot than the note says, the reagent under Equipment or Tier token,
or a Lua error. Result: Passed (owner, 2026-11-05)

**INSIGHT-9. Insights open during loot settles (DW-4).** Client: both. The headless
`test_window_insights` (`settles`, `a filter pick`, `a hide`) covers the timer. In a dungeon, with the
window open on the Insights tab, `/dw perf start`, then loot a boss whose drops land several at a time
(or `/dw sim start dungeon` and play its loot steps) → the cards and charts update about 1.5 seconds
after the last drop of a burst, not once per drop, and a filter pick during the burst updates at once.
`/dw perf finish` and record the capture with `/dev-copilot:wow-perf-analysis` → its
`insights.compute` bucket shows one call per burst, not one per drop. Fail: a stale tab after 3
seconds, a pick that waits, or a Lua error. Result: owner reported pass (2026-12-25)

**INSIGHT-10. When items drop, by weekday and hour (DW-169, LibKa0s#169).** Client: both. The headless
`test_insights_stats`, `test_insights_rows` and `test_insights_sections` (`the heatmap`, `When items drop`)
cover the counts. Open Insights with a week of data, or `/dw test` → under Drops per day (per week in test mode: INSIGHT-5), the heatmap When
items drop shows days down and hours across, quiet hours green, the busiest red, empty hours dark, with a
Fewer to More legend at the right of its heading. Hover a cell, a day and an hour → each names itself and
its count. Pick another period or instance → the map follows. Change the skin → the map recolors at once.
Fail: a count under the wrong day or hour, a map that keeps the old skin's colors, or a Lua error. Result: pass (owner-marked 2026-12-29)

## Toast

**TOAST-1. The upgrade toast.** Client: both. Settings › Alerts › Toast › Show a toast on, then `/dw
test` → a toast under the top of the screen reads `Big upgrade for you`, the name of Seta's head
item (a real item since DW-84) and `Looted by Seta · +19 ▲ · Likely tradeable` (superseded by
feedback-9, 2026-10-13: four rows, `Looted by Seta · You ▲19 · Them …` then `Likely tradeable ·
<reason>`; FEED-66), with an Ask button and a close mark; it stays while test mode is on. An amber
TEST strip sits on its top edge, outside it, and takes no click; each stacked placeholder has its
own, clear of the toast beside it (RX-23). Drag it somewhere else, `/dw test` off (it goes),
`/reload`, `/dw test` → it comes back where you left it. Outside test mode it cannot be dragged.
General › Master controls › Reset position → back under the top. With Play a sound on, each toast
plays the epic loot sound. In a dungeon with a group member, when a drop of theirs is a 10+
item-level upgrade for you and likely tradeable → the toast shows once, goes after 8 seconds, and
stays while the pointer is over it (it then has the seconds it had left); press Ask → the button
reads `Queued` or `Asked` and the whisper goes as from the row. A second qualifying drop waits until
the first goes. Pull a mob while one is due → nothing shows in combat, and it shows when combat
ends; with Show in combat on, it shows at once. Result: passed in the client, 2026-10-23 (the
owner).

**TOAST-2. The toast leaves with its drop and with its switch (DW-62).** Client: both. Toast on, `/dw test` → the test
toast shows. Untick Settings › Alerts › Toast › Show a toast → it goes at once (a test toast has no
countdown, so nothing else would take it down). Tick it again and turn test mode off and on → the toast is
back. (The row's × that took the toast down is gone since DW-D2.) Out of test mode, in a group:
`/dw add <a link you would upgrade> <member>` → a toast; `/dw clear` → it goes at once. `/dw add` again,
then Settings › Profiles › switch to a profile with Show a toast off → it goes. In none of these does the
toast's Ask stay pressable for a drop that is gone, and no Lua error shows. Result: passed in the client, 2026-10-23 (the owner).

**TOAST-3. An upgrade into an empty slot toasts and auto-asks (DW-62).** Client: both. Take off a ring. Toast on
with Gain threshold 50, auto-ask on. In a group: `/dw add <a BoE ring link> <member>` → a toast reading
`Looted by <member> · empty ▲ · Tradeable` (superseded by feedback-9, 2026-10-13: row 3 reads `Looted
by <member> · You ▲ empty · Them …`, `empty` in green, and row 4 `Tradeable` with its reason; FEED-66); after the auto-ask delay the whisper goes and reads
`It'd be an empty-slot upgrade for me`: never the ring's item level, never `+?` and never `+an`.
Result: passed in the client, 2026-10-23 (the owner).

**TOAST-4. The toast with LibKa0s present (DW-P21).** Client: both. Toast on, `/dw test` → the close mark sits in the
toast's top-right corner and Ask to its left; click the mark → the toast goes. (Without the library the
mark is absent, never a typed `×`: DEGRADED-2.) Result: passed in the client, 2026-10-23 (the owner).

**TOAST-5. The off-spec toast, and auto-ask sends main spec first (feedback-19, DW-O2).** Client: Retail. The headless
`test_offspec_ask` covers it. In a group, toast on: a groupmate loots a tradeable drop your current
spec can't use but another spec of your class gains from by the toast's least gain or more → the toast's
title reads `Off-spec upgrade for you (Holy)` (your spec's name), and its Ask sends the For off-spec
whisper. An off-spec sidegrade or downgrade raises no toast. Auto-ask on, with one main-spec upgrade
and one off-spec upgrade from the same boss: the main-spec ask is whispered at its delay, and the
off-spec ask about 5 s after it, never before it. Result: passed in the client, 2026-10-23 (the owner).

**TOAST-6. The toast's Scale (feedback-21 G10).** Client: both. The headless `test_toast` (`toast.scale scales a toast
on screen live`, `the first toast is built at toast.scale`) and `test_schema_rows` (`toast scale`) cover
it. Settings › Alerts › Toast: Toast
scale is under the stack's two rows (TOAST-9), beside Toast opacity, reads `100%` and dims
while Show a toast is unticked. Tick Show a toast, `/dw test` → the test toast shows at today's size under
the top of the screen. Drag Toast scale to `150%` → the toast on screen grows as you release, its top edge's
middle staying where it was; `50%` → half size, same anchor; `200%` → double, still on screen. Drag the
toast somewhere else at `200%`, set Scale back to `100%` → it shrinks about where you dropped it, not back
under the top. `/reload`, `/dw test` → it comes back at the stored scale, in the same place. General ›
Master controls › Reset position → back under the top, at the stored scale. Switch to a profile whose Scale is
still `100%` → a toast on screen takes today's size. `/dw get toast.scale` → the stored value (`1.5` at
`150%`); `/dw set toast.scale 3` is refused. Result: Passed (owner, 2026-11-05)

**TOAST-7. The toast on LibKa0s-Toast-1.0: what you saw before is kept (AT-A2).** Client: both. The shell (the queue,
the countdown and its pause, the close mark and right-click, the drag, the scale and the sound) moved
to LibKa0s-Toast-1.0; the rows, the trigger and the combat hold stayed here. The headless `test_toast`
covers each check below; this is the client's word on it. Run TOAST-1 first and keep its settings.

- SM-DW-AT2: the place and the look. Before updating, note where the toast sits (`/dw test`); after
  the update, `/reload`, `/dw test` → it sits in the same place at the same Scale with no reset, the
  same four rows beside the icon, the skinned close mark top-right with Ask to its left, and the same
  border and background. `/dw diagnostics` → `toast: point` reads the point it had before.
- SM-DW-AT3: the lifetime. Out of test mode, a live toast goes after Duration seconds. Hover the toast,
  then its icon, then Ask, then the close mark → it stays while the pointer is over any of them;
  move off the toast from the close mark → it goes after the seconds it had left (at least one). A
  right-click on the toast, its icon or Ask closes it, and that drop never toasts again; a left-click
  on the toast does nothing. A second qualifying drop waits and shows when the first goes.
- SM-DW-AT4: combat. A toast on screen when you pull → it goes, and comes back when combat ends with
  its full Duration. A drop that qualifies in combat → nothing until combat ends. With Show in combat on
  → it shows at once in combat and stays up.
- SM-DW-AT5: test mode. `/dw test` → the test toast stays past its Duration until closed or test mode
  ends; it drags with the left button only in test mode, and its new place survives `/reload`;
  General › Master controls › Reset position → back under the top; Scale changes it live about its
  place.
- SM-DW-AT6: the sound. Play a sound on → each toast plays the epic loot sound once, as before; off →
  silent.
- SM-DW-AT7: diagnostics. In combat with a toast waiting, `/dw diagnostics` → `toast: ... held=true`
  and `toast: queue <drop id>`; `/dw debug on` shows `toast queued`, `toast shown` and `toast: combat
  over, 1 waiting` lines as before.
- SM-DW-AT9: Show in combat turned off mid-combat (AT-A3). With Show in combat on, pull, and let two
  drops qualify: the first shows. Still in combat, turn Show in combat off in Alerts › Toast → the
  toast on screen stays up; close it → nothing more until combat ends, then the second shows. Again
  with a switch to a profile whose Show in combat is off in place of the row → the same.
- SM-DW-AT10: beside Ka0s DPS Race (AT-A3). With both addons enabled and both carrying the same
  `libs\LibKa0s\Toast.lua`, in combat with two drops waiting, `/dw diagnostics` → `toast: queue`
  names both; `/dw clear` → `toast: ... waiting=0`, and nothing toasts when combat ends.

Result: passed in the client, 2026-10-30 (the owner).

**TOAST-8. The toast as tall as DpsRace's new-best toast, every element scaled to match (DW-05).** Client: both.
Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, Addendum 03. The headless `test_toast`
(`90 px tall, DpsRace's new-best toast`, `its icon, Ask and every face scaled`, `with CreateFont, each
scaled face is a named font object`) covers the figures; this is the client's word on the look. Every
size is the first release's times 90 / 74 (about 1.22): the toast 90 pixels tall (74 before) and at
least 426 wide (350), the item icon 68 pixels square (56) with 11 pixels (9) above, below and left of
it, and every face about a fifth larger. Toast on, Scale `100%`, with Ka0s DPS Race enabled:
`/dw test` and DPS Race's General › New-best toast › Test toast, one placed above the other → the two toasts are
the same height. On the Drop Watcher toast: the four rows still fit beside the icon, row 1's gold
`Big upgrade for you` clear of Ask, row 4 sitting on the icon's bottom edge, no row overlapping the
next; Ask is a little taller and wider, its chat mark and `Ask` word larger, still left of the close
mark (the close mark itself is the LibKa0s-Toast shell's and keeps its size, as on DPS Race's toast); the item name and its level, `Looted by Seta · You ▲19 · Them ▼13` with its monospace glyphs,
and the trade line are all larger and none is cut where it was not before. A ring or trinket with
both worn items read (two dual marks) still widens the toast so neither verdict is cut. Scale `150%`
→ the larger toast grows about its anchor as before. Skin › Scope › Ignore fonts on → the toast keeps
its larger size in the client's own font, never shrinking to the first release's. Under Obsidian and
Glass → the same, in each skin's face. Result: Owner reported pass, 2026-10-31.

**TOAST-9. Three upgrades at once, stacked (DW-T2, issue #14).** Client: both. The headless `test_toast_stack`
covers the shape (min(N, stack) toasts, the re-flow, the queue past the stack, the combat hold, Up and
Down, the rows live, Prune and Ask on a toast below the first) and `test_schema_rows` (`toast stack`)
the rows; this is the client's word on it. Settings › Alerts › Toast: Maximum toasts reads `3` and
Growth direction `Down`, both under Show in combat | Play a sound and above Toast scale, both dimmed while Show
a toast is unticked. With Show a toast on and Gain threshold at `1` (so more drops qualify), `/dw sim start
raid`, `/dw sim pull`, `/dw sim kill`, then `/dw sim loot 8` (again if fewer than three of the drops on
Drops read Me ▲ with Trade Likely or Yes) → three toasts are on screen at once, the first under the top
of the screen and each of the others just below the one before, a small gap between them, none
overlapping; any more wait. Each one has its own countdown (hover the second → it stays while the
other two go after Toast duration and the waiting ones come up below it), its own hover pause, its own Ask
(press the third's Ask → only the third's button reads `Queued` or `Asked`, and the whisper names the
third's item) and its own close mark (close the middle one → the one below closes the gap, and a
waiting drop comes up at the bottom). Set Growth direction to `Up` with toasts on screen → they re-stack
above the first at once; Maximum toasts `1` → only the first stays and the others wait their turn, `5`
→ the waiting ones come up. Pull a mob with three on screen and Show in combat off → all three go, and
all three come back when combat ends. `/dw test` → the placeholders that qualify stack the same way
and stay until closed; drag any of them → the whole stack moves with the first, and its place survives
`/reload`. `/dw diagnostics` → `toast: stack=3 grow=DOWN visible=3` and a `toast: on screen` line naming
the three drop ids. `/dw set toast.stack 2.5` and `/dw set toast.stackGrow left` are refused. Result: Passed (owner, 2026-11-05)
not run

**TOAST-10. A simulated drop's toast carries the cyan SIM strip (TS-1, docs/test-sim/2026-12-09/).** Client: both.
The headless `test_toast` (`a simulated drop's toast carries the cyan SIM strip, never the amber one`) and
`test_toast_stack` (`while a simulation runs the gap grows by the strip's height`) cover the shape. With Show a
toast on and Gain threshold at `1`, `/dw sim start raid`, play to the first loot step (or `/dw sim pull`, `/dw sim
kill`, `/dw sim loot 8`) → each simulated upgrade's toast carries the cyan SIM strip on its top edge, outside it,
reading `SIM: a simulated drop. Nothing is sent; /dw sim stop ends it.`; near the screen's top it flips under the
toast. With two or three toasts stacked, no toast covers the strip of the one beside it. No toast carries the
amber TEST strip. `/dw sim stop` → the simulated toasts go. A live drop's toast afterwards carries no strip.
Fail: a simulated toast with no strip or the amber one, a strip covered by the next toast, or a Lua error.
Result: pass (owner-marked 2026-12-10)

**TOAST-11. The TEST and SIM strips stay solid on a faint toast (TS-1, docs/test-sim/2026-12-31/).** Client: both.
The headless `test_toast` (`at a low Toast opacity the TEST and SIM strips stay solid`) covers the shape. With Show a
toast on, `/dw test` → a sample toast with its amber strip. Settings › Alerts › Toast › Toast opacity to 10% → the toast
is faint, and its TEST strip and close mark are as solid as before and easy to read. `/dw test` again to end it, set Gain
threshold to `1`, `/dw sim start raid` and play to the first loot step → each simulated toast is faint and its cyan SIM
strip solid. `/dw sim stop`, then put Toast opacity and Gain threshold back.
Fail: a strip that fades with the toast, a strip left on screen after its toast went, or a Lua error.
Result:

## Upgrade glow

The glow's decision, its settings and each surface's icon are headless-tested (`test_glow`,
`test_schema_rows`); the suites load no LibCustomGlow, so what the effect looks like is checked here.
The settings are Settings › Alerts › Upgrade glow; the main spec's glow is the left column, the
off-spec's the right.

**GLOW-1. The main-spec glow on each surface, and nowhere else (feedback-21).** Client: both. Defaults (Defaults on
the Alerts page). `/dw test`, expand every group → the icons of the drops that are an upgrade for your
current spec glow with the yellow pixel border (lines running around the icon): Kaelith's neck (the key run), Uniquerogue's trinket (the
second raid boss), Seta's head and Littlewolf's ring (the third; Mistveil's shoulders are Can't use since
the test data's feedback-21 refresh). The glow sits
over the icon art, follows the icon at every Row height, and scrolls and clips with its row. Expand
Seta's head → the detail card's header icon glows; its Replaces rows do not. Settings › Alerts › Toast
› Show a toast on, `/dw test` off and on → the toast's icon shows no glow (a toast only ever shows an
upgrade, so a glow there would say nothing; G9).
`/dw compact` → the same cards' icons glow, and switching back and forth leaves no glow on an empty
spot. Never glowing: your own drops (your ring upgrade under the first raid boss included), sidegrades
(Dawnfeather's boots), downgrades, History's rows and cards, and the Offer panel (open your trinket's).
Collapse a group and expand it again, and scroll → no glow is left behind on a row now showing another
drop. In the client, a groupmate's real upgrade for you glows the same. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-2. The off-spec glow (feedback-21).** Client: Retail. Defaults. `/dw test`, the last raid boss → Brightmane's
one-hander and Solenne's gloves glow with a blue pixel border, and so
do Seta's legs under the second raid boss; Kragmar's bracers (an off-spec sidegrade) and Thornbrew's
boots (an off-spec downgrade) do not, nor Ashveil's chest (Can't use with no off-spec). The blue reads
apart from the main glow's yellow on the same screen. Expand Brightmane's one-hander → its detail card's
header icon glows blue; `/dw compact` → its card's too. With a real off-spec upgrade in the client (the
toast on), the toast's icon shows no glow (G9). Result: passed in the client, 2026-10-23 (the owner).

**GLOW-3. The Button style (feedback-21).** Client: both. Main spec style → Button (rotating rays) → every main-spec
upgrade icon (GLOW-1's list) at once shows the action-button rays instead of the pixel border, no old
effect left under it. Main spec speed 2 → the rays turn faster; 0.05 → slower. Main spec color →
pick a red with alpha half way → the rays turn red and fainter. Defaults puts it back. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-4. The Proc style (feedback-21).** Client: both. Main spec style → Proc (flipbook) → the yellow flipbook
around each upgrade icon, opening with a burst once: expand or collapse a row, or let
another drop arrive, and the glowing icons keep looping with no second burst. Main spec start animation off → the next
start has no burst (switch a setting or `/dw test` off and on to restart it); on again → the burst is
back. Main spec duration (seconds) 3 → one loop takes visibly longer. Main spec X offset (px) and Y offset (px)
5 → the flipbook reaches 5 pixels further past the icon's sides and top and bottom; -5 → inside them.
Result: passed in the client, 2026-10-23 (the owner).

**GLOW-5. The Pixel border style (feedback-21).** Client: both. Main spec style Pixel border (the default, H6) → lines
run around each main-spec upgrade icon. Main spec lines 20 → many short lines; 1 → one. Main spec speed 2 → they run
faster. Main spec length (px, 0 = automatic) 20 → long lines; back to 0 → sized from the icon. Main
spec thickness (px) 6 → thick lines. Main spec dark border on → a dark border inside the lines. Main spec X
and Y offset move the lines out or in. The off-spec glow (pixel too) answers its own column's rows
the same and never the main spec's. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-6. The Auto cast style (feedback-21).** Client: both. Main spec style → Auto cast sparkles → sparkles circle
each main-spec upgrade icon. Main spec particles 12 → more sparkles in each ring; 1 → one. Main
spec speed 2 → they circle faster. Main spec scale 3 → bigger sparkles; 0.5 → smaller. The offsets move
the rings out or in. Off-spec style → Auto cast sparkles too → the off-spec icons sparkle in blue, the
main ones in their own color. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-7. Each glow turned off (feedback-21).** Client: both. `/dw test`. Untick Main spec glow → every main-spec
icon's glow stops at once on every surface (table, compact cards, detail card), and the off-spec
icons keep theirs. Tick it again → back at once. Untick Off-spec glow → the off-spec icons stop and the
main ones keep glowing. Both off, `/reload` → nothing glows, and the rows stay off. Profiles › switch to
a profile with the glows on → the icons glow again without a repaint by hand. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-8. A style's knobs dim for another style (feedback-21).** Client: both. Settings › Alerts › Upgrade glow with
the defaults (both Pixel border, H6): in each column the Pixel border and Offset rows are live and the
Auto cast sparkles, Button (rotating rays) and Proc (flipbook) rows dimmed. Main spec style → Proc
(flipbook) → its Proc and Offset rows live, its Pixel border rows dimmed, the off-spec column as it was.
Main spec style → Button (rotating rays) → only
its Button speed is live in the main column, the Offset rows dimmed too. Untick Off-spec glow → every
off-spec row below it, its Style included, dims, but Off-spec color and its Use class color stay live
(a color pair is never dimmed); Main spec's stay as they were. A dimmed row keeps its value and is
never hidden. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-9. Use class color (feedback-21).** Client: both. Settings › Alerts › Upgrade glow: Main spec color | Off-spec
color on one line, Use class color (main spec) | Use class color (off-spec) (both off) on the next, each
below its own swatch (H6, the documented options-ui-§17 deviation). `/dw test`. Untick Use the skin's color (main spec) and (off-spec), the line below. Main spec color → a red with alpha half way, then tick its Use class color → every
main-spec upgrade icon's glow restarts at once in your character's class color, whoever looted the drop,
as faint as the half alpha. The off-spec icons keep
their blue. Untick it → back to the half-alpha red. Hover Main spec color → its tooltip says it is not
read while Use class color is on, except for its opacity; hover Use class color (main spec) → it names
Main spec color, the swatch above. Tick Use class color (off-spec) → the
off-spec icons glow in your class color too, the main ones as their own pair says. Untick Off-spec glow
→ its color and Use class color stay live. `/reload` → the ticks are kept. Defaults → both off. Result: Passed (owner, 2026-11-02)

**GLOW-10. The defaults, and the color rows main left, off-spec right (feedback-21 H6).** Client: Retail. On a profile
that never touched the tab (or Defaults on the Alerts page): Settings › Alerts › Upgrade glow → Main
spec glow | Off-spec glow both ticked, Main spec style | Off-spec style both Pixel border, Main spec
color | Off-spec color on one line (a yellow, `#FFF468`, and a blue, `#3FC7EB`, both opaque), Use class
color (main spec) | Use class color (off-spec) on the next, both unticked, and under Pixel border lines
8 | 8, speed 0.10 | 0.10, length 0 (Automatic) | 0, thickness 1 | 1. Every line of the tab has
the main spec on the left and the off-spec on the right, no line holding one of each glow's controls
out of place. `/dw test` → the main-spec upgrades wear a yellow pixel border and the off-spec ones a
blue one, their lines running slowly round the icon. On a profile that stored a glow's color or style
before this build → it keeps the stored value; only what it never set takes the new default. Result: passed in the client, 2026-10-23 (the owner).

**GLOW-11. Every style on the LibKa0s-Glow-1.0 driver (SM-DW-15, DW-08, LibKa0s#56).** Client: both. The effect is now
drawn through `NS.GlowLib` (`core/GlowSetup.lua`), the library's stateless LibCustomGlow-1.0 driver, in
place of this addon's own mapping; `tests/test_glow.lua` (unchanged) and the Glow parity case cover the
wiring headless. Owed in the client, never marked passed by an agent:

- SM-DW-15. `/dw test`, then for each of the four glow styles in turn (Button: rotating rays, Proc:
  the flash, Pixel border, Auto cast: sparkles), set as Main spec style and as Off-spec style → the
  style shows on the Drops row's icon, the compact card's icon (`/dw compact`) and the detail card's
  header icon, for a main-spec upgrade and for an off-spec one, as it did before this build. Move each
  of that style's knob sliders → every glowing icon restarts with the new value. With Proc, the opening
  burst plays once per drop: scrolling, re-sorting or a new drop repainting the window shows only the
  loop on an icon that already glowed.

Result: passed in the client, 2026-10-23 (the owner).

**GLOW-12. Proc by default, #19FF19 and #3FC7EB (DW-03; D-18, image-39).** Client: both. Supersedes GLOW-10's
defaults (a record, left as it was run). On a new profile, or after Defaults on the Alerts page:
Settings › Alerts › Upgrade glow → Main spec style | Off-spec style both **Proc (flipbook)**, Main spec
color a green, `#19FF19`, and Off-spec color the blue `#3FC7EB`, both opaque. `/dw test` → the
main-spec upgrades' icons wear a green flipbook glow and the off-spec ones a blue one. On a profile that
never chose a glow style or color before this build → it shows Proc and the new green too (AceDB's
defaults; nothing is migrated); one that picked Pixel border or a color keeps its pick. Result: Owner reported pass, 2026-10-31.

**GLOW-13. Only the chosen styles' sections show (DW-04; D-17, image-40..42).** Client: both. Supersedes GLOW-8's
"dimmed, never hidden" for the style sections (a record, left as it was run). Settings › Alerts ›
Upgrade glow on the defaults (both Proc) → the tab reads Effect, Offset and Proc (flipbook), and no
Pixel border, Auto cast sparkles or Button (rotating rays) section. Off-spec style → Pixel border →
within a frame the tab redraws with Pixel border and Proc (flipbook) sections, in the dropdown's order;
in Pixel border the main column is dimmed and the off-spec one live, in Proc the other way round. Main
spec style → Button, then Off-spec style → Button → only Button (rotating rays) is left, Offset still
shown (dimmed). Untick Off-spec glow with its style on Auto cast sparkles → the Auto cast section still
shows, its off-spec column dimmed. With a dropdown's list open, change the other glow's style with
`/dw set glow.main.type pixel` → the tab redraws once, no Lua error. Under **Obsidian** with **Ignore
settings panel** unticked, the same. Result: Owner reported pass, 2026-10-31.

## Item icons

The look's decision, its rows and the surfaces' icons are headless-tested (`test_icon_style`,
`test_schema_rows`, `test_settings_pages`); the suites draw no texture and no backdrop, so what the
crop and the border look like is checked here. The settings are Settings › Window › Icons.

**ICON-1. The default look, and the tab (feedback-21 G11, H6).** Client: both. On a profile that never touched the
tab, `/dw test` → every item icon is cropped a little (its dark rim trimmed) inside a thin flat black
border, 2 pixels, on the Drops rows and their Me
and Them gear icons, the compact cards, the detail card's header and Replaces rows, the Offer panel,
History and the toast. Settings › Window: the strip ends `Upgrade glow`, `Icons`. Icons shows **Zoom**
(Icon zoom, `0.10`), then **Border**: Show border (ticked) on a line of its own, Border style (Solid) |
Border thickness (px) (2), Border color (black, opaque) | Use class color (unticked), then Color by item
quality (unticked). Untick Show border → Border style, Border thickness and Color by item quality dim;
Border color and Use class color do not. Hover each → its tooltip. Result: passed in the client, 2026-10-23 (the owner).
Amended by DW-03, 2026-10-29, after that pass: the Border block gains **Use the skin's border**, ticked
on a new profile, and while it is ticked Border style and Border thickness are dimmed; SKIN-3 and
SKIN-14 check it. Result for the amendment: passed in the client, 2026-10-30 (the owner).
Amended by R3-FIX, 2026-11-03: with Use the skin's border ticked (the default) the edge is the skin's 1 pixel, not 2; SKIN-45 checks it.
Amended by R5-ICON, 2026-11-03: with Use the skin's color ticked (the default) a window's item icon is edged in the skin's icon outline, a mid gray under Ka0s Default, one physical pixel; the toast's icon keeps the black edge; SKIN-49 checks it.

**ICON-2. Icon zoom on every surface.** Client: both. `/dw test`, expand a row, open your own drop's Offer panel,
show a toast (Alerts › Toast › Show a toast, then `/dw test`), and open History beside it in turn. Drag
Icon zoom to `0.00` → every item icon listed in ICON-1 shows its whole texture at once, the dark rim most
item icons carry back, without a repaint or a reopen; `0.25` → a quarter off each side; `0.10` → the
default crop again. Switch to compact (`/dw compact`) → the cards' icons wear the same crop. Result: passed in the client, 2026-10-23 (the owner).

**ICON-3. The border, its class color, and the glow over it.** Client: both. Untick Show border → every item icon's
border goes at once and the three rows dim; tick it → the thin black Solid border is back and they dim
no more. Border style → another border (any
LibSharedMedia border another addon registers is listed) → the icons take it; Border thickness → 8 →
the edge thickens; Border color → a red at half alpha → the borders turn a faint red. Tick Use class
color → your character's class color, as faint. The upgrade glow on a main-spec or off-spec upgrade's
icon (Alerts › Upgrade glow) still draws over the border, never under it, in every glow style. Untick
Show border → the borders go; `/reload` → the settings are kept. Defaults on the Window page → the
icons back to ICON-1's look. Result: passed in the client, 2026-10-23 (the owner).

**ICON-4. Color by item quality.** Client: both. Show border ticked, tick Color by item quality → each icon's border
takes its item's quality color (green, blue, purple, orange) over the swatch and over Use class color,
the swatch's alpha still applied; a Me or Them gear icon takes its worn item's. An item the client has
not cached yet still shows its link's color; the toast's icon does too. Untick it → back to the swatch
(or the class color). `/dw get icons.borderQuality` → `true` while ticked; `/dw set icons.borderSize 0`
is refused. Result: passed in the client, 2026-10-23 (the owner).

**ICON-5. Solid in the list, and a stored profile kept (feedback-21 H6).** Client: both. Border style's dropdown lists
Solid (once, even with AuraMaster loaded, which registers the same name). Pick Blizzard Tooltip → the
tooltip's edge; Solid → the flat edge again, its thickness the Border thickness. On a profile that
stored Icons values before this build (Show border unticked, Icon zoom `0.00`) → after the update it
keeps both; a value it never stored takes the new default. Result: passed in the client, 2026-10-23 (the owner).

**ICON-6. The one-pixel icon edge, unchanged on LibKa0s-Core-1.0's PixelSize (RV124A-DW; LibKa0s
v1.124.0, CorePixel minor 2).** Client: both. The edge's thickness now comes from the library's pixel
read instead of the addon's own; nothing should look different. `/dw test` → every item icon (Drops,
History, the detail card, the Offer panel, the toast) shows its border one pixel thick and crisp, in
the window's gray outline (the toast's black). Change the window's Scale (Settings › Window) to 1.5
and back, then the client's UI Scale → the edge stays exactly one pixel at each, never blurred or two
pixels. Set Border thickness to 3 with Use the skin's border off → three pixels. Fail: an edge thicker,
thinner or blurrier than before, one that does not re-snap after a scale change, or a Lua error.
Result: owner reported pass (2026-12-25)

## Transmog

**TMOG-1. The look chip and the For transmog ask.** Client: Retail. `/dw test`, open the Drops tab and expand
Seta's head item (real items since DW-84) → its header has a gray `Look known` chip; expand
Littlewolf's one-hand weapon → a green `New look` chip, and its Ask is a dash (`It is not an upgrade
for you.`; superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72). Settings › Messages › Sending › Ask for transmog on → the weapon's Ask is offered, its tooltip reads `Ask for
transmog`; press it → chat prints the For transmog template (`… could I have it for transmog? …`),
not the plain ask. Messages › Templates shows five editors (Ask for off-spec among them); edit Ask for transmog and its preview
follows. In a group, on a real drop someone else looted that is no gain for you: `/dump
C_TransmogCollection.PlayerHasTransmogByItemInfo(link)` → `false` for a look you lack, and the card
shows `New look`; the Ask whispers the For transmog text. With CanIMogIt installed, `/dw diagnostics`
→ `transmog: source=CanIMogIt`, and an item whose look you know from another item shows `Look
known` (CanIMogIt's own tooltip agrees); without it → `source=C_TransmogCollection`. Record a cloth
or mail drop on a plate character: whether the card says `New look` for a look your class cannot
collect. Result: passed in the client, 2026-10-23 (the owner).

## Simulator

**SIM-1. Start and stop, the refusals, nothing sent (DW-70).** Client: both. The headless `test_sim_core` covers
the same ground. Solo, outside an instance and out of combat:
`/dw sim start dungeon` → chat says `Simulation started (…): nothing is sent, and your saved history
is not touched.` Ask for a simulated drop → chat prints `[sim] WHISPER to <name>: <text>` and your
whisper tab shows nothing sent. `/dw sim stop` → `Simulation stopped.`, the simulated drops leave the
Drops tab, and the History tab shows only your real history. Each refusal prints its own line:
in a group (`… cannot start in a group: leave it first.`), inside an instance, in combat, with test
mode on (`Turn test mode off before starting a simulation.`), and a second start while one runs.
While one runs, `/dw test` → `Test mode is not available while a simulation runs.` Start one, then
join a group → `Simulation stopped: you joined a group.`; start one, then `/dw disable` →
`Simulation stopped: the addon was disabled.` After a `/reload`, no simulation is running and
`/dw history` shows no simulated drop. Result: passed in the client, 2026-10-23 (the owner).

**SIM-2. A full `key` run (DW-73).** Client: Retail. The headless `test_sim_scenario` (`sim e2e key`) covers the same
ground. Solo, outside an instance, out of combat, with `/dw debug on`: `/dw sim start key` → chat says
`Simulation ready: 4 members, <n> items. …`, the window opens with cyan `SIM` text beside the title
(its tooltip names `Scenario: key (Mythic+)`), and the footer reads `Simulating: Mythic+ · 4 members`.
With nothing pressed it plays on its own (procedure amended for auto-play, DW-01, 2026-10-23) → over about half a minute the badge shows `Mythic+ key`, then each boss's `Encounter`
in turn, then `Chat lockdown` after the completion; the completion's loot lands in Drops, yours among
it, the debug log shows one `[SIM] event …` line per injected event and one `[SIM] timeline step
n/11: …` per step, and chat ends with `The simulation's timeline has finished.` Press Ask on a member's
drop while the lockdown holds → it waits in the badge's queue; when it lifts, chat prints `[sim]
WHISPER to <member>: <text>` and the whisper tab shows nothing sent. Each drop shows your verdict and,
within a few seconds, the looter's. `/dw diagnostics` → the `sim:` lines show `scenario=key`, the
pool's size and `source=journal`, `timeline step=11/11` and the sends printed. Result: passed in the client, 2026-10-23 (the owner).

**SIM-3. A `raid` run with a large roster (DW-73).** Client: both. The headless `test_sim_scenario` (`sim e2e raid`)
covers the same ground. Turn on Messages > Auto-ask first, then `/dw sim start raid 19` → the Drops tab's roster shows 19 invented
members besides you (raid2 onward), the footer reads `Simulating: Raid · 19 members`, and `/dw
situation` says Raid. The run plays on its own (procedure amended for auto-play, DW-01, 2026-10-23) → two bosses, each
with a loot burst of five lines from random looters (a member from another realm named Name-Realm).
Record how long the inspect warm-up takes to read all 19 (the footer's `Inspect n/19 fresh`), whether
any automatic ask goes out (`[sim] WHISPER`, never a real whisper) once the second boss is down, and
the frame rate while the burst lands. `/dw sim trade <id>` on a member's drop → the History tab shows
it `Received`. `/dw sim stop` → the roster is you alone, and the History tab shows only your real
history. Result: passed in the client, 2026-10-23 (the owner).
**SIM-4. Inspect replies, the lockdown queue and its flush (DW-72).** Client: both. The headless `test_sim_events`
covers the same ground. Solo, outside an instance, with `/dw
debug on`: `/dw sim start dungeon`, then `/dw sim pause` (procedure amended for auto-play, DW-01, 2026-10-23) → the Drops tab's roster shows four invented members, and
the footer's situation is the dungeon. `/dw sim loot 1 <member>` → the drop shows the looter's name
(a member from another realm as Name-Realm) and, within a few seconds, a Them verdict; the debug log
shows `[SIM] inspect of <member>: reply in <n>s` and no real inspect window opens. Record whether the
member's spec shows on the drop's detail card (the broker reads it after its own clear; the
simulator answers as the client does). `/dw sim pull` → the badge shows the encounter; press Ask on
a member's drop → it is queued, nothing is printed. `/dw sim kill` → within a few seconds chat prints
`[sim] WHISPER to <member>: <text>`, and the whisper tab shows nothing sent. Result: passed in the client, 2026-10-23 (the owner).

**SIM-5. Your own drops' trade windows and a simulated trade (DW-72).** Client: Retail. The headless `test_sim_events`
covers the same ground. `/dw sim start dungeon`, `/dw sim pause` (procedure amended for auto-play, DW-01, 2026-10-23), then `/dw
sim loot 2 me` → Drops shows both with Offer, the first with about 9 minutes left in its Trade window (it warns at once, since
the warning is at 10 minutes) and the second with about 4 hours; your real bags are unchanged.
Open a member's drop's detail card and press Trade → chat prints `[sim] Would open a trade with <unit>.`
and no trade window opens. `/dw sim trade <its id>` → the History tab shows it `Traded away`; loot a
member's drop and `/dw sim trade <its id>` → `Received`. After `/dw sim stop` the History tab shows
only your real history. Result: passed in the client, 2026-10-23 (the owner).

**SIM-6. The item pool: the Encounter Journal and its fallback (DW-71).** Client: Retail. The headless `test_sim_pool`
covers the same ground. Solo, outside an instance, with `/dw
debug on`: open the Encounter Journal, pick an older instance, a difficulty and a class filter,
and close it. `/dw sim start key` → the debug log shows `[SIM] pool: <n> items from the journal (0
still loading)` within a few seconds, and a simulated drop's tooltip shows a current-season item at
the keystone item level. Reopen the Encounter Journal → it shows the instance, difficulty and class
filter you left, not the last one the simulator read. `/dw sim stop`, then `/dw sim start raid` →
the pool line again, with raid items. The fallback: leave the Encounter Journal open and start one
→ no pool line while it stays open; after 5 seconds chat says `The Encounter Journal gave no items,
so this simulation drops your own gear instead.` and the drops are your own items. Stop and start
again with it still open → the line is not printed a second time this session. Close it before the
5 seconds instead → the journal pool is read once it closes. Record the item count of each pool.
Result: passed in the client, 2026-10-23 (the owner).

**SIM-7. The verbs' refusals and the automatic stop end to end (DW-73).** Client: both. The headless
`test_sim_scenario` and `test_sim_core` cover the same ground. With no simulation running, `/dw sim
run`, `step`, `pull`, `kill`, `loot`, `lockdown on`, `trade 1` and `stop` each print `No simulation is
running: start one with /dw sim start <scenario>.`; `/dw sim start nowhere` prints `Unknown
scenario 'nowhere'. Scenarios: …` with the scenario names (the library's line since DW-03, SIM-15); `/dw disable`, then `/dw sim start dungeon` → the disabled line, and no simulation starts.
With one running: `/dw sim pull` twice → `A simulated boss is already engaged: /dw sim kill first.`;
`/dw sim run` while it plays → `The timeline is already playing.` Start one (it plays on its own), then accept a
real group invite mid-run (procedure amended for auto-play, DW-01, 2026-10-23) → `Simulation stopped: you joined a group.`, the `SIM` text goes, no further
step plays, and the footer shows the real situation. Start one, then zone into an instance (a
follower dungeon will do) → `Simulation stopped: you entered an instance.` Result: passed in the client, 2026-10-23 (the owner).

**SIM-8. Real loot during a simulation stays real (DW-70 review).** Client: both. The headless `test_sim_core`
(`sim history: a real drop while a simulation runs …`) covers the same ground. Solo in the open
world: `/dw sim start world`, then loot a real item from a mob or chest → it appears in the feed
with your real situation (solo), not the simulated group's, and it is not marked as simulated. `/dw sim stop` → the simulated
drops go, the real one stays in the feed, and the History tab (the account's log again) shows it.
`/reload` → it is still in History. Result: passed in the client, 2026-10-23 (the owner).

**SIM-9. A sim run fills the window under the default filters (DW-90, sim feedback §0).** Client: both. The
headless `test_sim_e2e` covers the same ground in every scenario, at the content's level and
outgearing it. Solo, out of an instance, with the window's filters at their defaults (View:
All, Quality: Rare+, Content: This session, as `test_sim_e2e` asserts) and your usual gear: `/dw sim start key`
(it plays on its own; procedure amended for auto-play, DW-01, 2026-10-23) → chat prints one line per step (`Simulation step 1 of 11: runStart.` … `Simulation
step 10 of 11: loot: 2 drops.` … `step 11 of 11: lockdownOff.`), the footer reads `Simulating:
Mythic+ · 4 members` and `Inspect 4/4 fresh` once the inspects land, and Drops shows at least one
member's drop and at least one of yours. Repeat with `/dw sim start delve` and `/dw sim
start world` (both untracked by default) → each fills the window the same way. `/dw sim start lfr`
→ an ask's announce goes to instance chat (`[sim] INSTANCE_CHAT: …`). In `/dw sim start raid 12`
→ you show online in the roster (`/dw diagnostics`, `unit=raid1`). Result: passed in the client, 2026-10-23 (the owner).

**SIM-10. The simulation step panel (DW-91, sim feedback §1; LibKa0s-Sim-1.0's since DW-04).** Client: both. The
headless `test_sim_panel` covers DropWatcher's part; the panel's own behavior is LibKa0s-Sim-1.0's.

- SM-DW-7: solo, out of an instance, `/dw sim panel` → the panel `Drop Watcher - SIM` (WT-DW, 2026-12-18)
  docks beside the window (right of it, else left, else floating right of center by 420 when
  neither side fits or the window is closed), with Start, the steps and Stop, each with its typed
  command; a played step turns green with the done tick, the current one gold, the next bright,
  those ahead gray and Stop muted red; an actionable row lights on hover. The buttons are now the
  library's default buttons and the tooltips plain GameTooltip lines (accepted change, OWNER_SCOPE
  C.7), and the panel gains a width grip. Each step's name and tooltip are DropWatcher's
  (`Pull: <boss>`, `Loot: 2 drops`, what it injects), and since DW-04 the chat's step line names the
  step the same way (`Simulation step 2 of 15: Pull: Warden Ashvane.`).
- SM-DW-8: pick Raid in the picker → the size dropdown appears (Random, 9, 12, 15, 19); Start; click
  a step two ahead → every step up to it plays in order, one chat line each; Pause, Resume, Restart
  and Stop do what the typed verbs do; the panel grows with the rows without empty space.
- SM-DW-9: drag the panel, `/reload`, `/dw sim panel` → it docks beside the window again (the
  position is session-only now; nothing is written to SavedVariables); Reset position (General ›
  Master controls) redocks a dragged panel; `/dw disable` while it is open hides it, and
  `/dw sim panel` while disabled is refused. Close the window, then `/dw sim start raid 12` on a fresh
  login (the journal still loading) with the panel open → once the window opens the panel moves
  beside it, not over it.

Result: passed in the client, 2026-10-23 (the owner).

**SIM-11. The simulation step delay (DW-A7, feedback-2 spec §8).** Client: both. The headless `test_sim_scenario`
(`sim step delay`) covers the same ground. Settings › General › Simulator →
`Simulation step delay` reads 1 on a profile that never set it (the default since the owner's
2026-10-23 simulator feedback; 2 before) and runs from 0.5 to 10 in steps of 0.5. `/dw sim start dungeon`
(it plays on its own; procedure amended for auto-play, DW-01, 2026-10-23) → the steps come about one second apart. Set the slider to 6 while it plays → the step
already waiting keeps its time, and the next ones come about six seconds apart. `/dw set
sim.stepDelay 1.5` → the steps speed up from the next one, and `/dw get sim.stepDelay` reads 1.5.
(Since DW-04 the run controls' tooltips are the library's and name only their typed commands; DW-01 removed the Run all button.) Result: passed in the client, 2026-10-23 (the owner).

**SIM-12. The loot step says where its drops went, and the window reconciles (DW-B0, feedback-3 spec
§0; one tab since DW-E3).** Client: both. The headless `test_sim_report` covers the same ground in every scenario. Solo,
with the window's filters at their defaults: `/dw sim start key`, then play it to its loot step → the
panel row and the chat line read `Loot: 2 drops` (`Simulation step 10 of 11: Loot: 2 drops.` since DW-04; the
`(1 yours)` is gone since DW-E2); hover the row → it names each drop, its looter and where it is
(`… (you): Drops`, `… (<member>): Drops`). Drops shows both under a header reading `2 drops`, yours
with Offer, even when your drop is an upgrade you keep. `/dw set feed.minIlvlMode absolute` and
`/dw set feed.minIlvl 900`, then `/dw sim loot 2` → chat reads `Simulated loot: 2 drops (2
hidden).` and the tables gain nothing (set both back afterwards). Result: passed in the client, 2026-10-23 (the owner).

**SIM-13. The loot step honors the feed the window shows (DW-B5, feedback-3 spec §5).** Client: both. The headless
`test_sim_report` (its `View` cases) covers it. `/dw sim start key` and play to its loot step → the panel
row and the chat line read `Loot: 2 drops`. Turn test mode on (`/dw test`) with the step played → the row
reads `Loot: 2 drops (2 not shown in test mode)` and its tooltip `… not shown while test mode is on`; turn
test mode off → the places come back. (`feed.showOwn`, and with it the `Group drops and My drops` and
`not on My drops` places this check also read, are gone since DW-E2/DW-E3: `/dw get feed.showOwn` finds no
setting.) Result: passed in the client, 2026-10-23 (the owner).

SIM-1..13 are owed again since DW-02..DW-04 moved the simulator onto LibKa0s-Sim-1.0 (LibKa0s#54):
the session, its stop, the timeline's step machine, the `/dw sim` grammar and the step panel are the
library's now, and DropWatcher keeps its scenarios, world, event drivers, restrictions and five
verbs. Re-run each on the library (SM-DW-10); SIM-14..16 name what visibly changed.

**SIM-14. The session on LibKa0s-Sim-1.0 (DW-02; SM-DW-4, SM-DW-5).** Client: both. The headless `test_sim_core`
and `test_sim_scenario` cover DropWatcher's part; the session and the timeline are the library's
(its `test_sim_session` and `test_sim_timeline`). Solo, outside an instance, out of combat:

- SM-DW-4: re-run SIM-1 → `/dw sim start dungeon` prints DropWatcher's own start line
  (`Simulation started (…): nothing is sent, and your saved history is not touched.`); each refusal
  (in a group, inside an instance, in combat, with test mode on, a second start) prints its line as
  before; join a group → `Simulation stopped: you joined a group.`; `/dw disable` → `Simulation
  stopped: the addon was disabled.`; after a `/reload` no simulation runs.
- SM-DW-5: `/dw sim start key` → the steps play on their own about 1 second apart (procedure amended for auto-play, DW-01, 2026-10-23) (the
  `sim.stepDelay` setting still applies; its default is 1 since 2026-10-23); `/dw sim pause` and `/dw sim resume` hold and continue it.
  `/dw sim restart` → chat prints `Simulation stopped to restart.`, the library's stop line for a
  restart (accepted change, OWNER_SCOPE C.7), and the same scenario starts again.

Result: passed in the client, 2026-10-23 (the owner).

**SIM-15. `/dw sim` through the library's grammar (DW-03; SM-DW-6).** Client: both. The headless
`test_sim_scenario` covers DropWatcher's six verbs (`drop <kind>` included); the grammar is the library's (its
`test_sim_verbs`). SM-DW-6: `/dw sim` alone prints the status and the usage and opens the panel;
`/dw sim start key`, `step`, `pull`, `kill`, `loot 3`, `lockdown on`, `trade <id>`, `status` and `stop`
each print the same lines as before; `/dw sim bogus` prints the usage; `/dw sim start nosuch` prints
`Unknown scenario 'nosuch'. Scenarios: …` with the scenario names, the library's line (accepted
change, OWNER_SCOPE C.7; it was `Unknown scenario.`); `/dw disable`, then `/dw sim run` → the one
disabled refusal line. Result: Passed (owner, 2026-11-05)

**SIM-16. The library's step panel, its position session-only (DW-04; SM-DW-7..9).** Client: both. The headless
`test_sim_panel` covers DropWatcher's part; the panel is the library's (its `test_sim_panel` and
`test_sim_panel_render`). Run SIM-10's SM-DW-7, SM-DW-8 and SM-DW-9 and confirm each accepted
visible change (OWNER_SCOPE C.7, C.11): the panel's buttons are the library's default buttons, its
tips plain GameTooltip lines, and it has a width grip; and the panel forgets its point at `/reload`:
drag it, `/reload`, `/dw sim panel` → it docks beside the window again, and `SavedVariables` holds no
`simPanel` key (migration 9 removed an old one). Result: passed in the client, 2026-10-23 (the owner).

**SIM-17. A started simulation plays on its own; Run all is gone (DW-01, LibKa0s v1.76.0; SM-DW-01..04).** Client: both.
The headless `test_sim_scenario` (`sim run: a typed start plays on its own`, `… waits for the pool,
then plays`, `sim step: a typed step while it plays …`, `sim pause before the pool is ready …`) and
`test_sim_panel` (`the controls are Pause, Restart and Stop`) cover DropWatcher's part; the step
machine and the controls are LibKa0s-Sim-1.0's. Solo, outside an instance, out of combat:

- SM-DW-01: `/dw sim start key` → chat says `Simulation ready: 4 members, <n> items. It plays now:
  /dw sim pause holds it, /dw sim step plays one event at a time.`; the panel's footer shows Pause,
  Restart and Stop (no Run all), and with nothing pressed the steps play about 1 s apart, each
  printing `Simulation step n of 11: …`, ending with the finished line. Settings › General ›
  Simulator › `Simulation step delay`'s tooltip reads `How many seconds the simulator waits between
  steps as it plays.` and no longer names Run all.
- SM-DW-02: while a run plays, click the next (ready) row → the run pauses (the button reads Resume)
  and exactly that one step plays. Click a row three ahead → the steps up to it play back to back
  and the run stays paused. Press Resume → it continues at the step delay.
- SM-DW-03: press Restart mid-run → the scenario starts again with a fresh seed and plays on its own
  from step 1.
- SM-DW-04: with the Encounter Journal open (the pool waits while it is shown), `/dw sim start raid 10`,
  then `/dw sim pause` at once while the pool is still loading, then close the journal →
  when the pool is ready nothing plays. `/dw sim resume` plays it, and `/dw sim run`, typed while it
  plays, prints `The timeline is already playing.`

Result: passed in the client, 2026-10-23 (the owner).

**SIM-18. The item pool after the journal shims moved (FX-DW-SIZE).** Client: Retail. The Encounter Journal's reads moved
to `core/CompatJournal.lua`. `/reload` → no Lua error. Run SIM-6's first steps: `/dw debug on`, then
`/dw sim start key` → the debug log shows the `[SIM] pool:` line with journal items, and the journal's
selection comes back as it was. Fail: a Lua error, or the fallback line with the journal closed. Result: owner reported pass (2026-12-25)

**SIM-19. Master controls' Sim mode box (R6-SIM).** Client: both. The owner's ask: a sim checkbox next to Test.
`/dw config` → General → Master controls: **Sim mode** sits on the line under Minimap button and Test
mode, unticked, and its tooltip says it runs the simulation as the sim slash command does. Tick it → the
same as a typed `/dw sim`: the status line prints and the Simulation panel opens; the box stays
ticked (since R7-SIM, SIM-20). Start `key` from the panel → the box stays ticked, with the page still
open. Untick it → the sim stops (`Simulation stopped.`), the panel closes and the box is unticked. With the page open, `/dw sim start key` → the
box ticks; `/dw sim stop` → it stays ticked while the Simulation panel is open, and unticks once it
closes. Close the settings, `/dw sim start key`, reopen Master controls
→ the box is ticked; the launcher's right-click Sim mode entry agrees, and clicking it stops the sim,
closes the panel and unticks the box. In combat, tick it → the panel opens and the box is ticked, but
nothing starts, and a start from the panel prints `A simulation cannot start in combat.` With a sim running, Reset
all settings (accept the popup) → the sim stops; with none running, Reset all settings → no sim starts
and no Simulation panel opens. With test mode on, tick it → the panel opens and nothing starts; start `key`
from the panel → the sim refuses (`Turn test mode off before starting a simulation.`) and the box stays
ticked for the open panel. With a sim running, `/reload` → the box is
unticked. Fail: a tick that starts something `/dw sim` would not, an untick that leaves the sim running,
a box that disagrees with the running sim, a reset that starts a sim, or a Lua error.
Result: Passed (owner, 2026-11-04)

**SIM-20. The Sim mode box follows the Simulation panel as well as the sim (R7-SIM).** Client: both. The owner's rule:
ticked while the sim window is open and/or a sim runs, unticked when neither. With `/dw config` → General
→ Master controls open, type `/dw sim` → the Simulation panel opens idle and the box is ticked. Untick
it → the panel closes and the box is unticked. Tick it → the panel opens and the box stays ticked.
Type `/dw sim panel` → the panel closes and the box unticks (the idle panel's close mark and Escape close it
the same way since LibKa0s v1.130.0, SIM-28); `/dw sim` again → it ticks. Open
the panel, start `key` from it, then `/dw sim panel` while it runs → the panel closes, the box
stays ticked, and unticks when the run is stopped (`/dw sim stop`). With the panel open and idle, the
launcher's right-click menu shows Sim mode ticked; click it → the panel closes, and the next menu shows
it unticked. Start `key` and close the panel (`/dw sim panel`) → the menu shows Sim mode ticked; click it → the sim
stops and the panel stays closed. Fail: a box or menu entry unticked with the panel open, ticked with
the panel closed and nothing running, an untick that leaves the panel open, or a Lua error.
Result: pass (owner-marked 2026-12-10)

**SIM-21. `/dw sim drop` and the item kinds in a burst (DW-CAT6, issue #13).** Client: both. `/dw sim` → the usage
lists `/dw sim drop equipment|token|mount|pet|toy|recipe|cosmetic|questitem [player|me]` among the host verbs.
On WoW Forever, with a simulation running, `/dw sim drop questitem` → one drop, Ace of Portals, reading
`Darkmoon card` in gold, with no Ask and no toast (TS-4, docs/test-sim/2026-12-30/); on Retail → *The simulation has no
item of that kind to drop.*
`/dw sim start raid`, `/dw sim drop equipment` → one drop, a random looter; `/dw sim drop equipment
<a member's name>` → that member's; `/dw sim drop mount Nobody` → *No one by that name is in the
simulated group.* Play a whole run (`/dw sim start raid`, let it finish): when the journal lists any
mount, pet, toy, recipe or token, about one line in eight of the loot bursts is one of them. Nothing
is whispered and saved history is untouched (SIM-1). Result:

**SIM-22. `/dw sim roll` (DW-FP17).** Client: both. `/dw sim` → the usage lists `/dw sim roll: a
simulated group-loot roll, chosen and won over the next seconds.` among the host verbs. `/dw sim roll`
without a running simulation → refused, nothing opens. `/dw sim start dungeon`, then `/dw sim roll` →
*Simulated roll opened: [item], N players.*; a stand-in titled `Roll popup (simulated)` shows
above the middle of the screen with your verdict on its side card (ROLLS-4, ROLLS-9), a cyan SIM
strip on the top edge of each (RX-23), and Drops'
`Rolling now` header gains the roll. `/dw sim roll` again while it is open → a second stand-in
stacked just above the first, its own card beside it (up to four). Over about six seconds the count
line counts the choices as they land, Need before
Greed, the numbers appear at the close and the winner is set: the row leaves Rolling now and the drop
lands under its boss with its ROLLS box on the detail card; the stand-in goes with it. About one roll
in six everyone passes: the row reads `Everyone passed` for a minute, then goes, and nothing reaches
the boss groups or History. The status line (`/dw sim status`) counts the rolls. `/dw sim stop` with a
roll open → the stand-in and the open roll go at once. Nothing is whispered and saved history is
untouched (SIM-1). Result: owner reported pass (2026-12-25)

**SIM-23. `/dw sim ml` and the master-loot ask (DW-FP18, DW-FP19).** Client: both. `/dw sim start
dungeon`, then `/dw sim ml` → *Simulated master loot: [Epic], waiting for <member>.*; Drops' Rolling
now section gains a master-loot row: `Master looter: <member>` and `awaiting master looter` where a
roll's summary and time are, and an Ask button when the Epic is an upgrade or sidegrade for you (the
gray `No action` otherwise). Hover the button → its tooltip names the master looter. Click it → the
`askML` whisper is printed with `[sim]`, never sent, and the button reads Asked; the text is the
Messages › Templates `Ask the master looter` template, its gain written `+N`. About twenty seconds
later the master looter hands the Epic to you or a member: the row leaves Rolling now and the drop
lands as a plain receipt under its boss, its History entry marked as asked. `/dw sim ml` without a
running simulation → refused, nothing is held. Result: owner reported pass (2026-12-25)

**SIM-24. `/dw sim raid` (RX-19; rolls panel design §3.6).** Client: both. `/dw sim` → the usage
lists `/dw sim raid: a simulated 40-player raid roll on several items, to show the Rolls panel's
raid mode.` among the host verbs. `/dw sim raid` without a running simulation → refused, nothing
opens. `/dw sim start dungeon`, then `/dw sim raid` → *Simulated raid roll opened: 6 items, 40
players.*; Rolling now gains six rolls, up to four stand-ins stack mid-screen with their side cards,
and the Rolls panel shows raid mode (ROLLS-15). The forty are you, the simulated group and invented
raiders, every name apart and none numbered (on WoW Forever each a two-word name). The items close
about two seconds apart, each won or everyone passing as `/dw sim roll`'s; a won one lands under its
boss. The status line counts the six. `/dw sim stop` while they roll → the rolls and the stand-ins
go at once; the panel's blocks read `done` and leave after the linger. Nothing is whispered and
saved history is untouched (SIM-1). Result: owner reported pass (2026-12-25)

**SIM-25. Every start shows the step panel (FB2-DW-01; LibKa0s v1.113.0, Sim 5).** Client: both.
The headless `test_sim_panel` covers each start path (its `every start shows it` cases). The owner's
rule: a sim started from a command, a panel or a box always shows the stepper. With the panel closed
each time: `/dw sim start dungeon` → the step panel opens beside the window and plays; `/dw sim stop`,
close the panel, then `/dw sim start raid 9` → it opens again. Close it while that sim runs and type
`/dw sim restart` → the restarted sim shows it. `/dw sim stop` and close it; Settings › General › Master controls → tick
Sim mode → the panel opens (as before). In test mode (`/dw test`), `/dw sim start dungeon` → refused
with its one line, and no panel opens. Fail: a start that plays with no panel, a refused start that
opens one, or a Lua error. Result: owner reported pass (2026-12-25)

**SIM-26. The simulated group and the raid's rollers are the library's sample crowd (FB2-DW-01,
LibKa0s#104).** Client: both. The headless `test_sample_names` and `test_sim_pool` cover it. `/dw sim
start dungeon` → the group's four are `Sample…` and `Mock…` names (on WoW Forever `First Surname`),
none of the old invented ones (`Brakk`, `Seta`, `Kaelis`, `Tavi Frostvale`, …), and on Retail most
share your realm while about one in three reads `Samplerealm` or `Mockrealm`. `/dw sim raid` → all
forty in the Rolls panel are named apart, every one a `Sample…`/`Mock…` name, none numbered. Fail: an
old name, a real-looking realm, a numbered name, or a Lua error. Result: owner reported pass (2026-12-25)

**SIM-27. The Sim mode box hears the panel through the library (LibKa0s v1.129.0, Sim minor 7, RV-DropWatcher).**
Client: both. SIM-20 again, now that the library says when its panel shows and hides (`panel.onShown`) and Drop
Watcher no longer hooks the panel frame: with General › Master controls open, `/dw sim` → the box ticks at once;
`/dw sim panel` → it unticks at once (and so does the idle panel's close mark or Escape since LibKa0s v1.130.0,
SIM-28); `/dw sim` then `/dw sim panel` → ticks, then unticks; tick the box → the panel
opens; untick it → it closes. No Lua error with `/dw debug` on. Fail: the box lagging the panel until the page is
reopened, or a Lua error. Result: pass (owner-marked 2026-12-10)

**SIM-28. The step panel is pinned while a session runs: no close mark, no Escape (TS-2, docs/test-sim/2026-12-09/;
amended by the LibKa0s v1.130.0 re-vendor, Sim minor 8 `close = "session"`).** Client: both. The headless
`test_sim_panel` (`pinned while a session runs, closable while idle`) covers the descriptor and the routes.
`/dw sim start dungeon` → the step panel opens with no close mark on its title band (settings takes the corner).
Close the Drop Watcher window → the step panel stays, still playing, and press Escape → it stays. `/dw sim stop`
→ the idle panel stays up and its close mark comes back: click it → the panel closes; `/dw sim` and press Escape
→ it closes too. `/dw sim start dungeon` again → the mark goes again for the run. `/dw sim panel` → it closes;
`/dw sim panel` again → it opens. Settings › General › Master controls → untick Sim mode → the panel goes; tick
it → it opens; with a run playing, untick it → the session stops and the panel goes. The launcher's right-click
Sim mode entry closes and opens it the same way. Fail: a close mark or Escape closing the panel while a run plays,
no close mark on the idle panel, a route above that leaves it up, or a Lua error. Result: pass (owner-marked 2026-12-10)

**SIM-29. A simulation names you by the sample "you", never your character (RV-DW, LibKa0s#138).** Client: both.
The headless `test_real_name` (a simulated dungeon and raid under the kit's real-name guard) covers it.
`/dw sim start dungeon` and let it play → every drop of yours on Drops reads `Sampleself [YOU]` on Retail
(`Sampleself Mockmirror [YOU]` on WoW Forever) in your real class color, full and compact, and its toast and
detail card name the sample too. `/dw sim stop`, then `/dw sim start raid` and let it play to its rolls → the
Rolls panel's row for you reads `Sampleself [YOU]`, the History tab's headers, Seen by and Character dropdown
read the sample name (`Sampleself-Samplerealm` on Retail), and Insights' Character filter too. Character:
Current still shows the run. `/dw sim stop` → nothing of the run is left, and a real drop afterwards names your
real character. Fail: your character's name or realm anywhere while the simulation runs, `[YOU]` missing from
your own drops or roll row, the wrong class color, or a Lua error.
Result: pass (owner-marked 2026-12-16)

## Compact

**COMPACT-1. The layout switch (DW-C0).** Client: both. With the window open in its full layout, hover the title bar's new
mark between Scan group and minimize → `Compact view`, naming the Layout setting. Click it → the same window
narrows to 440 x 460 with its top-right corner where the full window's was, and the mark turns to the
enlarge mark (`Full view`). Drag it somewhere else and size it from the corner → it stops at 440 (its
default, since DW-E4; 380 from DW-D4, 320 before) and 520 wide (220 and 900 tall). Click the mark → the full window comes
back at its own size and place; click again → compact returns where you left it. `/dw compact` and
`/dw full` do the same and print `Compact view.` / `Full view.`; Settings → Window → Layout shows the choice
and switching it there moves the window too. `/reload` → the window opens in the layout it was in, each at
its own place; Reset position puts both back. An account that had the old compact preset on opens compact
after the update. Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-2. Drops cards (DW-C2).** Client: both. Turn test mode on (`/dw test`) and switch to the compact layout
(`/dw compact`) → each drop is a three-line card about 50 pixels tall under a one-line header
(`Instance · Boss · Difficulty · 3m · 2 · <you>`, no `ago` and no `drops`; its tooltip has the long form and
any hidden drops (superseded by feedback-17, 2026-10-16: the full view's rows, no long form; FEED-79); its chevron gold since DW-E0). Each card sits indented under its header with a
muted-white chevron before its icon (DW-E0: FEED-39). Line 1: the icon spans the three lines, the item name in its quality color with a thin
bar of that color at the left edge, the item level right-aligned and `Ask` (no × since DW-D2). Line 2: the
looter in class color (from another realm: the realm in its tooltip, no ⊕ since feedback-20), the slot, the type (since
DW-D3: FEED-34), the trade state in its tone, and on the right the countdown and its bar for a drop with
one (since DW-E1: FEED-47), else the inspect freshness dimmed (`2m`, `cached`, `…`, `range`). (Superseded by
feedback-10, 2026-10-14: line 1 reads the item level before the name, the freshness at its right; line 2 ends in
the Ask; no countdown or bar on the card; line 3's `You` and `Them` in gold, Them close after You;
FEED-69.) Line 3: `You 292 ▲19`-style and `Them 321/308 ▼13`-style halves (a mark per worn item since FEED-92), the worn item levels then the
verdict, unsigned, as the table's Me and Them without icons (since DW-F1: FEED-49; `You ▲ +19 (292)`
before), `Them 298/296 ⊘ Can't use` for a worded verdict, no `?` after a gear part that already says why (`…`, `range`), each
in the full table's tone (FEED-31). Check every test-mode state: the Ask button reads Ask,
Queued, Asked, Retry or Traded, in the full table's tones (FEED-32), and a drop with no ask shows a dash
whose tooltip says why (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72). Hover the icon or the name → the game's own item tooltip. Click a card → the detail
card opens right under it at the compact width, For you, For the looter and the trade box one under another,
the actions on two or three lines, nothing cut off on the right; click it again → it closes; switch to full
with it open → the same row is open there. Settings → Window → Font size 14 → the cards grow with the text.
Run `/dw sim start` and step it → the cards fill the same way. On each tab, switch to full and back → the
same drops under the same headers, in the same order, and the same counts on the tabs (DW-C5). With the
defaults, `/dw sim start key` and close the window while it plays (procedure amended for auto-play, DW-01, 2026-10-23) → the next drop opens it compact; stop the
simulation, close the window and open it → the full layout. Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-3. Your own cards, the countdown, Offer and the strip (DW-C3; on Drops since DW-E3).** Client: both. Turn test
mode on and switch to the compact layout → on Drops each drop of yours is a three-line card among the
others (no My drops tab since DW-E3). Line 1: the icon, the name in its quality color, the item level and
`Offer` (cyan since DW-F2, red from DW-D1; yellow once an offer is out, green once traded away; it was gold
when someone would gain), or a dash whose tooltip says why on a drop that cannot be traded (superseded by feedback-11, 2026-10-14: the gray `No action` button with its reason; FEED-72). Line 2: you, the slot, the
type and the trade with its upgrade count (`Yes (2)`; FEED-42), then the countdown and a short bar after it
on the right, bold amber under ten minutes, `Not tradeable` with no bar on a dead drop, `No limit (BoE)`
with a full bar on a bind-on-equip one (superseded by feedback-10, 2026-10-14: Offer is at line 2's right, the
item level before the name on line 1, and the card shows no countdown or bar; FEED-69). Line 3: You and Them, Them reading `(Details)` (or `Hidden` on
your upgrade; `(Multiple)` until DW-F3) with the full table's tooltip (FEED-43). No Announce on the card (since DW-E2) and no Hide
(since DW-D2). The countdown moves every second (gone from the card since DW-J2: FEED-69). The strip under the cards reads `n tradeable · next
0:08:41` with a `Post` button whose tooltip is Post my tradeables' (`Post my tradeables` at the full width, beside
Expand all, since DW-Q2: FEED-78). Click Offer → the Offer panel opens beside the compact window
at its usual width, on the right; drag the window to the screen's right edge → it moves to the left side;
make the window short → the panel keeps a usable height. Switch to full → the strip and the table are back
as before. Run `/dw sim start` and step it → your own drops fill the cards the same way. Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-4. History cards and their outcomes (DW-C3).** Client: both. In the compact layout, open History → each
kept group is a one-line header (`Boss · Dungeon · 2m · 2 · <you>`, `3d` once a day old) and each
entry a three-line card (four since feedback-22; the outcome on line 2's right and the time on line 3's since FEED-103): the item and its level (the level first since DW-J2: FEED-69) with the outcome on the right in its tone (Seen,
Asked, Offered, Received, Traded away, Expired, Declined); the looter in class color (another
realm in its tooltip, no ⊕ since feedback-20), slot, trade (on line 3 since feedback-20) and the time on the right (`17:02`, or `Oct 9` past a day); `You` and `Them`
verdicts. Right-click a card → Mark as declined; its outcome reads Declined; right-click again →
Clear declined. The strip's button reads `Clear` with the Clear history tooltip, and it still asks
first. Switch to full → `Clear history` again (left of Sort since DW-J3: FEED-70). (Superseded by feedback-15,
2026-10-16: it reads `Clear history` at the one footer width in both layouts; FEED-78. Then by DW-Q3: Clear
history left both strips for Settings; HIST-6.) Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-5. The compact chrome and the Filters ▾ menu (DW-C4).** Client: both. Switch to the
compact layout → the title reads `Drop Watcher`, centered; turn test mode on → `TEST` in red beside
it, the two centered together, and the yellow strip's shorter text, on two lines if the window is
narrow; run `/dw sim start` → `SIM` in cyan instead. Scan group is an icon button with its tooltip;
the lock button, the layout toggle, minimize and close sit at the right. Start a boss encounter with
an ask queued → the badge at the bar's left is its lock and `1`, its tooltip the full reason and
queue. The tabs read `Drops` and `History` (since DW-E3; `Group`, `Mine · n` and `History` before),
with their tooltips. The filter bar is one row: View, the search box reading `Filter…`, and
`Filters` on the right. Click Filters → a small panel under it holds Quality, Content, Character and
Sort; open each → the same choices as the full bar and the tab's Sort, Character still multi-select
with Current (Content: This instance and This session on Drops, All too on History, since DW-Q1).
Pick Content: This instance and Character: All → the button reads `Filters · 2`, and its tooltip
lists every value with a dot on those two. Pick a Sort → the cards reorder, and the count does not
change. Click Filters again, minimize, close or switch to full → the panel closes. The footer is one
line, `Inspect 4/4 · Mythic+`-style, and its tooltip lists the last loot, the situation and Pawn.
Switch to full → every control is back on the bar and Sort back at the right edge of the tab's strip
(in the footer until feedback-10, 2026-10-14; FEED-70), each at its place. Result: passed in the
client, 2026-10-23 (the owner). Superseded in part by COMPACT-11 (V89A-DW, 2026-11-06): Filters
opens a menu with a child level per control in place of the panel; the count, the tooltip and the
choices are unchanged.

**COMPACT-6. Open in compact view during a run (DW-C0).** Client: Retail. With the Layout on Full and Settings →
Window → Open in compact view during a run on (the default), close the window and start a Mythic+
key → the first drop (the chest, right after the key completes) opens the window compact; the
Layout setting still reads Full. Keep it open past two minutes after the completion → it stays
compact; close it and reopen it (`/dw show`) → it opens full, and a later drop in the same instance
opens it full too.
Close it inside a dungeon run, let a drop open it → compact; click the toggle → full at once, and it
stays the player's choice. Turn the option off → an auto-open in a run keeps the Layout. Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-7. Card tooltips at the card's top right (DW-C2).** Client: both. Superseded by FEED-109 (AD-92-DW, 2026-11-18): beside the window, level with the card's top, no longer at its corner. In the compact layout, hover each piece of a
card (the item level, the looter, the slot, the trade, the freshness, You, Them, the worn levels and Ask)
and a header → each tooltip rises from the card's top-right corner, just outside the window's right edge (or
its left edge when the window sits against the right of the screen), never over the cards. Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-8. Compact headers read from the left and fit the pane (feedback-15).** Client: both. At the default compact
width (440), open History and Drops with an LFR encounter's group (or `/dw sim` a raid finder boss) → every
gold header starts beside its chevron, the difficulty reads `LFR`, and a long instance, boss or recorder name
ends in `…` on its own piece while the age, the count and the recorder stay on the line; hovering the header
shows the whole names in the long form (since feedback-17, in the tooltip's rows: FEED-79). Result: passed in the client, 2026-10-23 (the owner).

**COMPACT-9. The compact strips are icons, the toggle chevrons, the empty state bare
(feedback-16).** Client: both. The headless `test_footer_row`, `test_drops_strip` and
`test_window_group` cover the placement. `/dw compact` with something of yours tradeable → the Drops
strip reads, right to left, an up/down chevron (Expand all / Collapse all), the people mark (Scan
group) and the speech bubble (Post my tradeables), each a small square with no label, and hovering
each names it with its line; the summary on the left has room. Nothing of yours tradeable → the
chevron and the people mark. History's strip → the chevron alone. Click each → it does what its full
button does. The title bar has no Scan group in either layout. `/dw full` → the labeled buttons
again, the toggle's mark a chevron there too. With no drop at all (`/dw clear`, out of test mode) →
`No drops yet` and its line, no button, in both layouts. Result: passed in the client, 2026-10-23
(the owner). **Superseded by RX-24 (2026-11-15):** the icons are the library footer's own marks in
both layouts, with no labeled buttons in full and no strip under them; FEED-107 checks that.

**COMPACT-10. The Filters menu closes on a press outside it (R5-DD).** Client: both. `/dw compact`, `/dw test`, then click
Filters ▾ → the menu opens. Press in turn on the window's rows, on the game world, and on the View dropdown on
the bar → each press closes the menu (every level of it), and the last also opens View's list. Open the menu
again, hover Character and pick a character in its child level → the pick applies and both levels stay open.
Click Filters ▾ again → it closes, as before. Escape still closes the window. Fail: the menu left open after an
outside press, or closed by a Character pick. (Since V89A-DW, 2026-11-06, the library's menu does this itself;
until then a hand-built panel listened for the press.)
Result: owner reported pass (2026-12-25)

**COMPACT-11. The Filters ▾ cascade (V89A-DW, SM-04).** Client: both. `/dw compact`, `/dw test`, click Filters ▾ → a menu
under the button with four rows, `Quality`, `Content`, `Character` and `Sort`, each with the submenu arrow.
Hover each → its child opens beside the row, the parent stays drawn, and the rows are the full bar's
dropdown's own, the value in force ticked: Quality's mode, Content's value (This instance and This session on
Drops, All too on History), Character's (Current and your own name both ticked at the default), the tab's Sort.
Pick Content: This instance → the menu closes and the button reads `Filters · 1`. Open Character, pick
`Character: All` → the menu stays open, All is ticked and the others clear, and the button reads `Filters · 2`;
the list filters with each pick. Pick a Sort → one choice ticked, the cards reorder, the count does not change.
On History, Quality is grayed and opens nothing. `/dw full` → the bar's dropdowns read the same choices; back in
compact the dropdowns are not on the bar. The menu wears the skin in force (cycle a few). Fail: a child whose
tick disagrees with the full bar, a Character pick that closes the menu, or a dropdown visible on the compact bar.
Result: owner reported pass (2026-12-25)

**COMPACT-12. Card style: the four styles on Drops and History (DW-9, issue #9).** Client: both.
`/dw compact`, `/dw test`. Settings › Window › Layout → a **Cards** heading between Mode and Tables, with
**Card style** reading **Detailed** on a fresh profile; its dropdown lists Detailed, Two lines, Three lines and
Four lines, no numbers. Detailed → the cards are exactly as before this build (four lines, every number).
**Two lines** → each Drops card is half as tall: line 1 the item level, name and freshness; line 2 the looter,
your verdict as a glyph and a word (`▲ Upgrade`, `▼ Downgrade`, `⊘ Can't use`) and Trade as `↔ Likely` or `↔ No`,
the Ask (or Offer, or No action) button one line tall at the right; no slot, type or Them. Hover your verdict →
its tooltip has your worn levels and difference, then the looter's verdict (Them); hover the looter → the
slot and type are rows there. **Three lines** → line 2 the looter and one token (`Plate legs`, `Finger`), the
button over lines 2 and 3 as before; line 3 `You ▲13  Trade Likely`. **Four lines, no numbers** → today's
shape, but line 2 shows only an armor type (`Plate`), Trade shows its word alone (its reason a Reason row in
its tooltip) and line 4 reads `You ▲ Upgrade  Them ▼ Downgrade`. In every style the glyphs draw (no boxes),
each piece's tooltip still carries the full numbers, a click still opens the detail card (unchanged), and Ask
and Offer still work. Open the History tab in each style → the same shapes; on Two lines the outcome sits at
the right of line 2, there is no time, and the outcome's tooltip has the Dropped time. A Rolling now card
(test mode's sample roll) keeps its four lines in every style. Change Font size under Tables and switch skins
→ the cards follow. `/reload` → the style is kept. Fail: a card in a lighter style that is not shorter where
it should be, text running under the button, a piece's number missing from every tooltip, an empty gap where
Them was, or a Lua error.
Result: pass (owner-marked 2026-12-16)

**COMPACT-13. Card style's live preview on the settings page (DW-9).** Client: both. Settings › Window ›
Layout → under Card style, one line of explanation, then two sample cards: a ring one of the library's
sample people looted (an upgrade for you, Likely tradeable, glowing) and plate legs a plate-wearing sample
person looted (a Warrior, Paladin or Death Knight; a downgrade, not tradeable). Both looters are
`Sample…`/`Mock…` names, `First Surname` on WoW Forever, the same two on every open, never Thrallgar or
Lysaria (docs/test-sim/2026-12-14 TS-1). When you wear a ring and legs their icons are yours; otherwise the
mockup's names. Pick each Card style → the
preview redraws at once in that style and the page below moves up or down with it. Change Font size, then
switch the skin → the preview follows. Hover the pieces → the same tooltips as on a real card; click the card,
its item and its Ask button → nothing happens (no whisper, nothing expands in the window). Close and reopen
the panel, switch to another Window tab and back → the preview is drawn once, never doubled or left behind on
another tab. Fail: a preview in the wrong style, one that does not redraw, a click that sends or expands, a
preview left on another tab, or a Lua error.
Result: pass (owner-marked 2026-12-16)

**COMPACT-14. Fit the compact view to its drops (DW-23, issue #23).** Client: both. Settings › Window ›
Layout › Mode → **Fit the compact view to its drops**, ticked on a fresh profile. `/dw compact` on the Drops
tab with no drops → the window is at its least height (220) with the empty state. `/dw sim` (or a real run)
and let 1, then 3 drops arrive → after each, the window is exactly as tall as its cards: no empty space under
the last card, the top edge (title bar) never moving, the window growing downward. Let 8 or more arrive →
it stops at the window's height (560 on a fresh profile) and the cards scroll. Expand a card's detail card, collapse a group header, switch the Card
style (try Two lines) and the skin → it re-fits each time. Resolve or clear drops (`/dw sim stop`, Clear) →
it shrinks back. Drag the corner to about 600 tall on Drops → it grows no taller than that from now on, still
shrinking for fewer cards; switch to History and drag it to another height → History keeps that height, Drops
its fit. Settings → Reset position → Drops can grow to 560 again. A window placed with its center stored (an
old profile) → the first fit keeps it where it is. Loot arriving in combat resizes it with no Lua error and
no blocked-action message. Untick the row → Drops keeps the size you drag it to, as before this build; tick
it → it fits again. `/reload` keeps the row and the tallest. Fail: a gap under the cards, the title bar
jumping, a re-fit missed after a card or group change, History resized by Drops' fit, or a Lua error.
Result: pass (owner-marked 2026-12-16)

**COMPACT-17. The fit never grows past the window's own height (owner report, 2026-12-15).** Client: both.
On a profile whose compact window was resized before the fit existed (no drag on Drops since), or after Reset
position: `/dw compact`, Drops, then `/dw test` → the window grows no taller than the height it had before (560 after
Reset) and the cards scroll; it is never taller than that. Fewer drops still shrink it. Drag the corner on Drops →
that becomes the tallest, as before. Hover the Fit the compact view to its drops row → its tooltip says the
tallest is the height the window already has until you drag it. Fail: the window growing past its height, toward
900, or a Lua error.
Result: pass (owner-marked 2026-12-16)

**COMPACT-15. The card preview's sample items name no item to the client (docs/test-sim/2026-12-14 TS-2).**
Client: both. Unequip both rings and your legs, then open Settings › Window › Layout → under Cards, the ring card
shows the client's ring-slot picture and `Signet of the Hidden Door` in epic purple, the legs card the legs-slot
picture and `Greaves of Quiet Water` in rare blue. Hover each picture and each name → a text tooltip of the
item's name and its item level, never an empty tooltip, a question mark icon or another item's tooltip;
shift-click and ctrl-click on them do nothing. Put a ring and your legs back on and reopen the page → your own
items' icons and their game tooltips again. Both cards' item levels sit near your own gear's (about your
average, the ring 13 above it and the legs 4 below), not Retail's 639 and 636 on a geared character (TS-4).
WoW Forever: the legs card's Trade tooltip gives WoW Forever's own reason (`Bind on Pickup items can't
change hands once looted.`), never "Bonus roll loot can't be traded.", and the levels are near your gear's.
Fail: a question mark icon, an empty or wrong tooltip, a bonus-roll reason on WoW Forever, Retail's levels
on a geared WoW Forever character, a Lua error, or an item link in chat.
Result: pass (owner-marked 2026-12-16)

**COMPACT-16. The compact fit under test mode and a simulation (docs/test-sim/2026-12-14 TS-6).** Client: both.
Settings › Window › Layout › Mode → Fit the compact view to its drops ticked (the default), no drops this
session. `/dw compact` on Drops → the least height (220) and the empty state. `/dw test` → the window grows to
its height (560 on a fresh profile) at once and its cards scroll; the TEST strip sits above the first card with no overlap, and the last card
scrolls fully into view above the footer. `/dw test` again (off) → back to 220 and the empty state.
`/dw sim start dungeon` → 220 with the SIM strip until the first loot step, then the window grows by that
step's cards, its top edge still; `/dw sim drop mount` adds one card's height; the SIM strip never covers a
card. `/dw sim stop` → back to 220. Fail: a window that stays short in test mode, a card under a strip, a gap
under the last card, a top edge that moves, or a Lua error.
Result: pass (owner-marked 2026-12-16)

## Non-English client

**LOC-1. A deDE or frFR client.** Client: both. What this build reads that a locale can change, enumerated from the
code: the loot lines (`modules/LootParser.lua` reads `CHAT_MSG_LOOT` with patterns built from the
client's own `LOOT_ITEM*`, `CHANGED_OWN_ITEM`, `LOOT_ITEM_CREATED_SELF*` and `CREATED_ITEM*`
GlobalStrings, positional `%2$s` arguments in their own order), and the readers in
`core/Compat.lua` (the trade-time sentence and its duration, the `ITEM_LEVEL` and upgrade-level
lines, the class restriction line), headless-tested in enUS, deDE and ruRU shapes. Track names come
from the API, never from parsing (ITEM-2). Its own strings are English through `NS.L`, which answers
the key itself on any client. On a deDE or frFR client: `/reload`, open the window, run `/dw help`
and `/dw diagnostics` → English text throughout, no Lua error, and no stray `%s` or `%d` in any
line. Then repeat FEED-1's loot steps with `/dw debug on` → every loot line chat shows has its
`[PARSE]` line with the right kind, link, quantity and looter, and `/dw diagnostics` shows
`ignored` counting only roll lines. The failure looks like a raw format token in chat, a missing
label, or a loot line with no `[PARSE]` line (its GlobalString did not compile: record
`/dump LOOT_ITEM, LOOT_ITEM_SELF, LOOT_ITEM_MULTIPLE` and the line as chat shows it). Then the
trade-time decode: loot a tradeable bind-on-pickup item → its Drops row's Trade window is exact (no
`~`) within a few seconds of the item reaching your bags, and `/dw diagnostics`'s `trade` lines
show its seconds left close to the tooltip's `… remaining` sentence; an item that stays `~` or reads
expired while the tooltip still shows the sentence is the failure (record the sentence and `/dump
INT_SPELL_DURATION_HOURS, INT_SPELL_DURATION_MIN, TIME_UNIT_DELIMITER`). Last, the track names:
expand a drop that has an upgrade track → the detail card's track chip shows the client's own
(localized) track name and rank, never an English name; the track change line may be missing on
this client (Known Limitations), and its absence is not a failure. Result: passed in the client, 2026-10-23 (the owner).

**LOC-2. The enUS catalog reads the same (DW-P19).** Client: both. On an enUS client: open the window on both tabs,
expand a drop's detail card, open the Offer panel, every settings page and tab, `/dw help`,
`/dw diagnostics` and the minimap tooltip → every string reads as it did before DW-P19 (the catalog
now carries every routed string, so a typo in a key would show as different text). No raw key, no
stray `%s` or `%d`, and no Lua error. Result: passed in the client, 2026-10-23 (the owner).

## Skins

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items
DW-RV to DW-05, on LibKa0s v1.80.0), re-vendored to LibKa0s v1.81.0 by the skin library follow-ups
(`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, DW-RV to DW-02), which moved the expectations of SKIN-1,
SKIN-11, SKIN-12, SKIN-16 and SKIN-19. The palette, the tokens, the Skin tab's rows, the reset step and
the picker's timing are headless-tested (`test_skin_setup`, `test_skin_settings`, `test_skin_chrome`,
`test_skin_hud`, `test_skin_picker`, `test_skin_values`, `test_skin_switch`); the suites draw no font and no texture, so
what each skin looks like is checked here. Start from a **fresh client start**, not a `/reload`: the
client reads new font files only when it starts, so a reload leaves the skins' faces as fallback
squares. Pick skins on `/dw config` → General → **Skin**. Every check also fails on a Lua error or a
taint warning.

**SKIN-1. Loads clean on LibKa0s v1.81.0 (DW-RV).** Client: Retail. Fresh client start with Drop Watcher alone →
no Lua error and no new chat line; `/dump LibStub.minors["LibKa0s-Skin-1.0"]` prints a number (not
`nil`). Then with every Ka0s addon enabled → the same. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-2. Ka0s Default keeps its colors, with three visible changes (DW-01 to DW-04; X1, D2, D3).** Client: both.
On a profile that never touched the Skin tab (Ka0s Default), `/dw test`, then walk both tabs in both
layouts, expand a detail card, open your own drop's Offer panel, the compact Filters menu, a toast
and the settings pages → every color is the one drawn before the skinning run: the verdict tones
(green upgrade, yellow sidegrade, red downgrade, cyan Offer and off-spec, dim red Can't use, gray Not
wanted), the gold column labels and headings, the stripes and the open row's wash, the chevrons, the
countdown bar and its track, the detail card's boxes and verdict badges, the amber TEST MODE strip. The header's chips changed on purpose on 2026-12-26 (SKIN-56). The look changes of the full skinning run (SKIN-43, FS-DW-FIX) are expected too. Three
things look new from the rollout, all expected: every string reads in **Oxanium** (a squared, technical face) instead
of Friz Quadrata, the verdict glyphs ▲ ≈ ▼ keeping their monospace face; the title bar wears a
**darker band** behind the title (the shell's top bar, D3); and the four scroll bars (Drops, History,
compact, the Offer panel) are a **corridor with one flat knob** instead of Blizzard's art (D2). Record
whether the owner keeps the title band (D3 asks). Fail: any other changed color, edge or spacing, text
clipped or overlapping because the face is wider, or a glyph drawn as a box. Amended 2026-12-26 (the header's chips); its pass of 2026-11-02 was of the older look. Result:

**SKIN-3. The icon border's one-time reset, under Ka0s Default (DW-03; O2, X5).** Client: both. Before checking out
the branch, set Window › Icons → Border style to something other than Solid (Blizzard Tooltip, say) and
Border thickness to 6 on one profile; leave a second profile untouched. Fresh client start on the
branch → on the first profile every item icon's border is now the skin's thin flat edge, 1 pixel
(Ka0s Default's icon border; 2 until LibKa0s v1.85.0's R3-FIX), in the color you had; Window › Icons shows **Use the skin's border**
ticked, Border style and Border thickness dimmed and still reading Blizzard Tooltip and 6. This change
is expected (the owner's O2: every player meets the skin once). Untick Use the skin's border → your
Blizzard Tooltip 6px border comes back at once. `/reload`, then a fresh client start → it stays
unticked (the reset ran once). The second profile looks exactly as before. Fail: a border that
vanished, a color that changed, the reset running again, or a stored style lost. Re-opened by R3-FIX: the
skin's edge is 1 pixel. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-4. The Skin tab (DW-01).** Client: both. Settings → General → the strip reads Master controls, Simulator,
**Skin**, Keybindings → Skin shows **Skin source** (*Ka0s skins* chosen; *EllesmereUI* disabled with a
line saying why, unless EllesmereUI can skin this addon), **Look** (nine skins three to a line, each with
its swatches, Ka0s Default chosen), **Font and texture** (**Font** and **Texture**, both *Skin's default*
on a new profile), the Scope (**Ignore settings panel** ticked and **Ignore fonts** unticked on a new
profile), **Copy to every Ka0s addon…** and the note that skins change every visual element. Pick
**Obsidian** → no reload; `/dw get skin.skin` prints `obsidian`. `/dw set skin.skin azeroth` → the
window and the tab follow. Result: Owner reported pass, 2026-10-31.

**SKIN-5. Each skin, live, on the window (DW-02).** Client: both. With `/dw test` on and the window open on Drops,
pick each skin in turn: Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight, WoW
Forever, then Ka0s Default again → with **no reload** the window's edge and title bar, the tab strip and
its underline, the filter bar (View dropdown and its menu, the search box), the column labels, the group
headers' rules, the rows' stripes and hover, the chevrons, the verdict tones, the Trade column's
countdown bar and track, the action buttons and their boxes, the badge, the footer buttons and the
scroll bar all repaint in that skin and stay readable. Scroll so pooled rows come into view → they wear
it too. Ka0s Default again → the first look comes back exactly. Fail: a surface that keeps the old skin
until `/reload`. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-6. The detail card, the Offer panel and History (DW-02).** Client: both. Under **Azeroth** and **WoW
Forever**, expand a drop's detail card (its boxes, chips, the trade box, the stat names and arrows),
open your own drop's Offer panel (its rows, stripes, Their eq column and buttons), then the History tab
and a History detail card → each wears the skin. The four secondary stats' names keep their own hues
(identity colors), and item names keep their quality color. Fail: a box, chip or row on the old skin.
Result: passed in the client, 2026-10-30 (the owner).

**SKIN-7. Compact mode (DW-02).** Client: both. `/dw compact` under **Glass** and **Ember** → the cards, their lines
and action buttons, the strip's icon buttons, the empty state and the **Filters ▾** button (the skin's
inset; its menu is the library's, COMPACT-11) wear the skin; switch skins with the compact window open → they repaint. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-8. The toast (DW-02).** Client: both. Alerts › Toast on, `/dw test`, then show a toast; while it is on screen,
switch from Ka0s Default to **Obsidian** → the toast's frame and its four rows (title, verdicts, trade
reason, the icon's border) repaint in place, with no reload; Ka0s Default again → as before. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-9. Tooltips (DW-02; X8).** Client: both. Under **Azeroth** and **High Contrast**, hover a Drops row, a gear
icon in Me and Them, the (Details) cell, a group header and a filter bar control → the lines Drop
Watcher writes (labels, bullets, the gear grid, the hint line) take the skin's colors and are readable;
the tooltip frame itself stays Blizzard's. Item links keep the game's quality color. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-10. The verdict glyphs under every skin (DW-02; R5).** Client: both. Walk all nine skins with `/dw test` on →
every ▲ ≈ ▼ mark on the rows, the compact cards, the detail card and the tooltips draws as a glyph,
never an empty square. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-11. The test and simulation strips (DW-02).** Client: both. Under a non-default skin, `/dw test` → the
TEST MODE strip wears the skin's test strip; `/dw test` again, then `/dw sim start key` → the cyan
SIM strip and the library's step panel wear the skin; `/dw sim stop`. Minimize the window
during each → the title word shows in the strip's color. On LibKa0s v1.81.0 also: each strip's line
is drawn in the skin's body face and accent color (Ka0s Default's gold, in Oxanium); the step panel's
row, command and button labels are in the skin's face, its scenario and size dropdowns wear the skin
and open their menu in it, and its row and button tooltips take the skin's tooltip colors (the key
column the skin's tooltip title color: Ka0s Default's tooltip gold). Result: passed in the client, 2026-10-30 (the owner).

**SKIN-12. The tool windows (DW-04).** Client: both. Under **Azeroth**, open the debug console (`/dw debug`) and its
**Copy** window, the perf panel (`/dw perf`) and the sim panel (`/dw sim start key`) → each wears Drop
Watcher's skin: the window edge and title, the log lines, scroll bars and buttons; the console keeps its
monospace face. Switch to **Ka0s Default** with the console open → it recolors with no reload. On
LibKa0s v1.81.0 also: the console's title-bar labels (the toggle, Diagnostics, and Copy and Clear where
drawn as words) and the perf panel's step and command columns are in the skin's face (Oxanium under
Ka0s Default, where they were Friz Quadrata); under **Azeroth** the resize grip in each tool window's
corner (the console, its Copy window, the perf and sim panels) and in the main window's corner is
tinted alike, and under Ka0s Default and WoW Default each is the client's own grip art. Tick **Ignore fonts** → those labels go back to the
game's face, live; **Ignore settings panel** changes nothing on these windows (they are windows, not
the settings panel). Result: passed in the client, 2026-10-30 (the owner).

**SKIN-13. The settings panel follows the skin, and only when asked (DW-04).** Client: both. On **Obsidian** with
**Ignore settings panel** ticked → every Drop Watcher settings page is the client's own look. Untick it
→ with no reload the nav rail, the tab strips, headings, check boxes, sliders, dropdowns, edit boxes and
buttons on every page wear the skin: Drops › Situations' table (its check boxes and dropdowns), the
Comparison weights editor, Messages › Templates and its Edit message box (the box painted, its text
still the chat font), Window › Icons, the Profiles page. Switch skins with Drops › Situations open →
the table's cells repaint. Then open another Ka0s addon's and another AceGUI addon's settings and flip
back and forth a few times → theirs stay stock every time. Fail: a control on the old skin, a skinned
control with Ignore settings panel on, or another addon's widget wearing this skin. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-14. The icon border follows each skin (DW-03).** Client: both. With **Use the skin's border** ticked, walk all
nine skins with `/dw test` on → the item icons' border takes each skin's icon border style and
thickness (a skin whose icon border is None draws none), in your Border color only with **Use the skin's color** unticked; the upgrade glow
still draws over it. Untick it → your own style and thickness, under any skin. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-15. Fonts (DW-02; R4).** Client: both. On an English client each skin draws its own family with no fallback
squares: Ka0s Default Prototype, Obsidian Expressway, Azeroth Open Sans Semibold, Glass Avant Garde,
High Contrast Doris PP, Ember Emblem, WoW Midnight Segoe UI Semibold, WoW Forever Fira Sans, WoW Default
Ka0s Ubuntu (reopened by LibKa0s v1.83.0, DW-F01, and by R3-FRIZ: Ka0s Friz Quadrata TT before). Then set Window › Layout's Font size to its largest and switch skins → the size holds in
the new face; back to the default size → the face holds. Fail: a table, card or countdown that keeps
the old face, or a size that resets on a switch. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-16. The font and texture overrides, and Ignore fonts (DW-01).** Client: both. Pick a clearly different font
from **Font** → with no reload the window, cards, toast and tooltips' lines take it at their own sizes,
and the verdict glyphs and the debug console keep their monospace face; switch skins → the override
stays; *Skin's default* → the skin's face returns. Tick **Ignore fonts** → every string goes back to the
game's face (the override stays selected), the filter bar's dropdown menus, the TEST MODE and
SIM strips and the tool windows' labels included (LibKa0s v1.81.0), while the verdict glyphs
▲ ≈ ▼ keep their monospace face (chosen for glyph coverage: the follow-ups' D-10); untick → it
returns. Drop Watcher draws no HUD text, so Ignore fonts reaching the HUD has nothing to show here.
Pick a texture → nothing drawn as a bar
of data changes look (the countdown bar is flat by design, D5). Result: Owner reported pass, 2026-10-31.

**SKIN-17. EllesmereUI on (DW-01; skinning-§5).** Client: Retail. With EllesmereUI loaded, its third-party skinning on
and Drop Watcher on in its Third-Party list → Skin → **Skin source** offers **EllesmereUI**; choosing
it repaints the window, compact cards, toast and settings in the EllesmereUI look, live. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-18. EllesmereUI off (DW-01).** Client: Retail. Turn Drop Watcher off in EllesmereUI's Third-Party list (or
disable EllesmereUI) and `/reload` → the EllesmereUI choice is disabled, the failing condition and its
fix are listed, and Drop Watcher wears its Ka0s skin. With EllesmereUI as the source, pick **Ka0s
skins** → a reload is offered; after it the Ka0s skin shows. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-19. The first-run skin picker (DW-04; O3, X6).** Client: both. On a profile that has never closed it (any
profile after the run, `skin.pickerSeen` false), fresh client start → about two seconds after login a
small window titled **Choose a skin** shows **Ka0s Drop Watcher** on its own line above the skin
dropdown, never cut off (the window is as wide as the whole name needs; LibKa0s v1.81.0), then the
dropdown of the skins, an eye, a gear, and **Apply** (**Apply to all Ka0s addons** too when another Ka0s addon that uses skins is loaded). Pick
**Ember** → the window previews it; the eye → test mode turns on and the window opens, wearing Ember,
with the picker still on top. Press Escape → the stored skin comes back and nothing is saved; `/reload`
→ the picker does not show again on this profile. Reset the profile (Profiles → Reset Profile) → it
shows again; pick **Glass** and **Apply** → saved (`/dw get skin.skin` prints `glass`). Show it once
more on a new profile and press the gear → the pick is saved and the settings open on General →
**Skin**. Result: passed in the client, 2026-10-30 (the owner).

Amended by R6-PV, 2026-11-04: the selector's preview is test mode through `spec.preview`, so with the window closed test mode turns on as the selector shows, the eye turns it off and on, and every close puts it back; SKIN-51 checks it.

**SKIN-20. The picker waits (DW-04).** Client: both. Disable the addon (`/dw disable`) on a profile that has not
closed the picker, and start a fresh client → no picker; `/dw enable` → it shows about two seconds
later. Start in combat on a target dummy (fresh client start, attack at once) → no picker while in
combat; it shows when combat ends. With two Ka0s addons' pickers due → one shows, the other after it
closes. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-21. Copy to every Ka0s addon (DW-01).** Client: both. With another Ka0s addon that uses skins loaded, pick
**WoW Midnight** on Drop Watcher's Skin tab and press **Copy to every Ka0s addon…** → a confirmation
names the other addons; confirm → each of them wears WoW Midnight with no reload. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-22. Profiles (DW-01).** Client: both. Give two profiles different skins and a different Ignore settings panel,
switch between them on the Profiles page, then copy one into the other and reset one → the skin, the
scope and the overrides follow the profile each time, with no reload. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-23. Combat (R7).** Client: both. In combat on a target dummy, try to change the skin on the Skin tab and in the
picker → the change is refused as every setting is in combat, with no Lua error and no taint warning;
the window, the toast and the countdown keep updating. Result: passed in the client, 2026-10-30 (the owner).

**SKIN-24. The minimap button, popups and other addons (X7).** Client: both. Under every skin → the minimap button
and its tooltip, the reset and Purge history… confirmations and the `[DW]` chat lines look as before the
run. With Drop Watcher on a non-default skin, open two other Ka0s addons' windows and settings → each
looks as it did before. Result: passed in the client, 2026-10-30 (the owner).

### LibKa0s v1.82.0: fonts, outline and `/dw skin` (DW-01)

The skin fonts and feedback run (Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`,
DW-01) re-vendors LibKa0s v1.82.0. Its faces supersede SKIN-2's and SKIN-15's face names (records,
left as they were run): Ka0s Default draws Prototype, Obsidian Expressway, WoW Forever Fira Sans
Medium for its body text. Start from a fresh client start, as above.

**SKIN-25. The Font outline (DW-01; D-06).** Client: both. General → **Skin** → Font and texture: under **Reset
font** and **Reset texture** sits **Font outline**, *HUD text only* on a new profile (v1.83.0, D-10) →
with `/dw test` on, the window's tables, the compact cards, the toast, the detail card and the strips'
text are unoutlined under every skin (it is window text; Drop Watcher draws no HUD text). Pick *All
text* → with no reload all of that text takes its outline; *Off* → it goes again; *HUD text only* →
back. A profile that already stored *All text* keeps it. `/dw get skin.outline` prints the pick; switch profile and back → each profile's pick follows. Tick **Ignore fonts** → the
dropdown grays out. The verdict glyphs ▲ ≈ ▼ and ⊘ are never outlined. Result: Owner reported pass, 2026-10-31.

**SKIN-26. From skin flags at any Font size (DW-01; D-07).** Client: both. Set Window › Layout › Tables' **Font
size** to its largest, then walk *All text*, *HUD text only* and *Off* on the Skin tab → the tables'
text keeps the large size and takes each outline, live; back to Default (0) → the template's size, still
outlined while *All text* is picked. (The tables' Font flags stay at their default, From skin, for this check;
SKIN-30 walks the rest of their font setting.) Result: Owner reported pass, 2026-10-31.

**SKIN-27. `/dw skin` (DW-01; D-16).** Client: both. On a profile whose first-run picker was closed, `/dw skin` →
the **Choose a skin** picker opens as a new profile shows it, whatever skin is worn; Escape closes it
and nothing is saved. `/dw help` lists `skin` right after `config` ("Choose a skin: open the skin
picker"). In combat on a target dummy, `/dw skin` twice → a gray "cannot open the skin picker during
combat" line each time and no picker. `/dw disable`, `/dw skin` → the one disabled line; `/dw enable`.
Result: Owner reported pass, 2026-10-31.

**SKIN-28. Width parity of the windows (DW-01; D-08).** Client: both. With `/dw test` on, walk all nine skins with
*All text* on → the full window's column headers and cells (Item, Item level, Slot, Armor, Looter, Me,
Them, Trade, Trade window, the Ask buttons), the compact cards' four lines, the detail card, the Offer
panel, History, the toast and the title bar's buttons and badge fit as they do under Ka0s Default: no
text newly cut off or overlapping in any skin, Obsidian and Glass in particular. Result: Owner reported pass, 2026-10-31.

**SKIN-29. The v1.82.0 faces and characters (DW-01; D-02, D-19).** Client: both. On an English client: Ka0s Default
draws Prototype, Obsidian Expressway, WoW Forever Fira Sans Medium (titles SemiBold), the rest as in
SKIN-15 (as v1.83.0 restated it), with no fallback squares anywhere, the verdict glyphs ▲ ≈ ▼ and ⊘ included (the mono face).
Pick a Font override, then another skin → the override goes back to the new skin's default (LibKa0s
v1.82.0); **Reset font** does the same without a skin change. The Skin tab reads, in order, Skin
source, Look (its note first), Font and texture, Scope, then **Other Ka0s addons** with the copy
button. Result: Owner reported pass, 2026-10-31.

**SKIN-30. The tables' whole font setting (DW-01; the lead's ruling on D-07).** Client: both. Settings → Window →
Layout → **Tables**: under Row height (px) sit **Font** | **Font size**, **Font color** | **Use class
color**, **Font flags** | **Font shadow**, then **Use the skin's font** and **Use the skin's shadow**, ticked. On a profile that never
touched them, `/dw test` → the tables look exactly as before this run, under Ka0s Default and under
another skin (the skin's face, the template's size, the skin's plain text color, unoutlined under the
default *HUD text only* and outlined under *All text*, the skin's shadow). Font flags reads *From skin*. Then, with no reload, on Drops, History and
the compact cards: untick Use the skin's font and pick another Font → every table text takes it, the
verdict glyphs ▲ ≈ ▼ keep their monospace face; pick a Font color → the plain text (item levels,
slots, types, `Name [YOU]`'s name) takes it, while the verdicts keep green, yellow and red, the item
names their quality colors and the looters their class colors; tick Use class color → that plain text
turns your class's color; Font flags *Thick outline* → the outline thickens whatever the Skin tab's
Font outline says, *From skin* → it follows the Font outline again; untick Use the skin's shadow, then untick Font shadow → the text's
shadow goes, tick it → it is back. The detail card, the Offer panel and the toast are not tables and
do not change. Settings → Window's **Defaults** → every row back to the first state. `/dw get
window.tableFontFlags` prints `@skin`. Result: Passed (owner, 2026-11-02)

### LibKa0s v1.83.0: faces, outline and pickers (DW-F01, DW-F02)

The font pickers and skin faces run (Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`) re-vendors LibKa0s v1.83.0. New font files need a full
client restart, not a `/reload`.

**SKIN-31. The window fits the new faces (DW-F01; D-06, D-07).** Client: both. With `/dw test` on, walk Azeroth,
Glass, High Contrast, Ember, WoW Midnight and WoW Default, each once under the default *HUD text only*
and once under *All text* → the full window's column headers and cells, the compact cards' four lines,
the detail card, the Offer panel, History, the toast and the title bar's buttons and badge fit as they
do under Ka0s Default, in the face SKIN-15 names. Ember's Emblem and Glass's Avant Garde are the ones to
watch. Fail: text newly cut off or overlapping, or a square where a glyph should be. Result: Owner reported pass, 2026-10-31.

**SKIN-32. WoW Default is not Ka0s Default (DW-F01; D-01).** Client: both. Switch between Ka0s Default and WoW
Default on the Skin tab → the window's text visibly changes face, Prototype to Ubuntu (R3-FRIZ). Then set
the Skin tab's Font to *Ka0s Ubuntu* and back to *Skin's default* → the face follows. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-33. The media pickers preview (DW-F01, DW-F02; D-08).** Client: both. Open each: the Skin tab's **Font** and
**Texture**, Window › Layout › Tables' **Font** (untick Use the skin's font first) and Window › Icons'
**Border style** (with its skin companion off) → the closed row and every pull-out row show what they
offer: fonts each in their own face, textures with their bar, borders with their swatch, and the Skin
tab's lists start with *Skin's default (X)*. Pick one in each → it applies and survives a `/reload`.
Fail: a list of plain names, a blank row, or a list holding only the no-media entry. Result: Owner reported pass, 2026-10-31.

**SKIN-34. The tabs after the repaint change (FX-DW-PERF).** Client: both. `/dw`, then click between Drops and History
→ the active tab's label is the skin's accent and the idle one gray, as before. Switch skin on the Skin
tab with the window open → both labels change at once and keep the right role; repeat after switching
tab. Fail: both labels the same color, a label stuck in the old skin's color until a tab click, or an
empty label. Result: owner reported pass (2026-12-25)

**SKIN-35. The tables' plain text color after the repaint change (FX-DW-PERF).** Client: both. With `/dw test` on, set
Window › Layout › Tables' Font color to a clear color → the plain text takes it at once. Tick Use
class color → your class color. Untick it and reset the swatch to its default → plain text goes back
to the skin's plain color with nothing left behind. Fail: a stale color in any row after the reset, in
either layout. Result: owner reported pass (2026-12-25)

**SKIN-36. Tooltip text after the locale split (FX-DW-SIZE).** Client: both. Hover a Drops row's Trade, You, Them and
Looter cells, the title bar's buttons, the filter bar and the footer → every tooltip reads as before,
in English sentences. A key showing where a sentence should be is impossible on enUS; the failure to
look for is a Lua error at login or a blank tooltip row. Result: owner reported pass (2026-12-25)

**SKIN-37. LibKa0s v1.85.0 loads, and the look changes it brings for free (FS-DW-RV).** Client: Retail. Fresh client start → no Lua error. `/dw sim` → the Steps panel's title band is 30 high with its title on the middle and no close mark while a session runs (the panel is pinned for the session since LibKa0s v1.130.0, SIM-28; idle it has its close mark), a tooltip title on that panel takes the skin's tooltip title color, and the test and simulation strips' icons take the skin's icon tint. Result: pass (owner-marked 2026-12-10)

**SKIN-38. Ka0s Default keeps the HUD's pixels (FS-DW-FLIP).** Client: both. On a new profile on Ka0s Default, `/dw test` → item icons wear the flat black border, a main-spec upgrade glows #19FF19, an off-spec one #3FC7EB, and the tables' text has its soft black shadow. Fail: any of those moved. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-39. The tables' shadow follows the skin (D6).** Client: both. With `/dw test` on, Azeroth → the table text's shadow is the skin's dark brown; High Contrast → a heavier one at 2, -2; Ka0s Default → black 1, -1. Tick **Ignore fonts** under Azeroth → the stored Font shadow decides. Do not judge the shadow's color by eye under a dark skin on a dark table; compare the offset. Result: Passed (owner, 2026-11-02)

**SKIN-40. The border and glow colors leave Ka0s Default (D4, D5).** Client: both. Each skin states its own `glow.color` and `icon.border` from its palette (the owner's ruling of 2026-11-01). Switch between two non-default skins with `/dw test` on → a main-spec glow takes each skin's `glow.color`, an off-spec one its `sem.warband`, and the item icon's border each skin's `icon.border`. Ka0s Default draws what SKIN-38 says. The warning tints (urgent, restricted) do not move. Fail: the two glows draw one hue, or the border or the main glow keeps one color across skins. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-41. The companions.** Client: both. Window → Icons → Border and Layout → Tables, Alerts → Upgrade glow: **Use the skin's color** (one per glow, under Use class color), **Use the skin's shadow**. Untick one → the stored swatch or Font shadow draws at once; the swatch is never grayed. Tick Use class color → the class color wins with the skin's ticked. On the border, Color by item quality wins too. Result: Passed (owner, 2026-11-02)

**SKIN-42. The one step on an existing profile (schema 11).** Client: both. Before updating, give a profile its own border color, glow colors, Font shadow off and Thick outline flags. Update and log in → it follows the skin, Font flags *From skin*. Untick each companion → your color and shadow come back. Tick nothing more, `/reload` and press Window's and Alerts' **Defaults**, untick one again, `/reload` → it stays unticked. Result: Passed (owner, 2026-11-02)

**SKIN-43. The window's own surfaces (FS-DW-FIX; A1, L4, L8, L9).** Client: both. Under Ka0s Default
expect: tabs with the skin's backing, an idle tab in `tab.text` gray (0.7, a touch lighter), a faint
band behind the column heads, the footer's hairline in the divider gray with no band (since UC-DW),
untoned buttons' marks in 0.85 gray, a white wash on the hovered row or card, from a cell inside it
too. Under another skin each follows it; an untoned button's label takes the skin's hover color
under the pointer, and a toned Ask or Offer keeps its tone. With **Ignore settings panel** cleared,
the Situations table's heads and labels wear the skin's body face; ticked, the client's. Fail: a tab
or head clipped, a wash left on a row after the pointer leaves, a toned label changing color on
hover. Result: Passed (owner, 2026-11-02)

**SKIN-44. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema 12).** Client: both. Before updating, set Window › Layout's table Font (or the Skin tab's Font) to *Ka0s Friz Quadrata TT* in two profiles and log out. Update and fully restart the client (a new font file) → the table draws in Ubuntu and the Font row reads *Ka0s Ubuntu*; switch to the other profile → the same. A font set to Blizzard's own *Friz Quadrata TT* keeps it. Fail: the table on the game's default face, or a row still naming Ka0s Friz Quadrata TT. Result: owner reported pass (2026-12-25)

**SKIN-45. Item icon borders are 1 pixel in every skin (R3-FIX).** Client: both. With Window › Icons → *Use the skin's border* ticked, `/dw test` on, pick Ka0s Default, Azeroth, Ember, WoW Midnight and WoW Default → every item icon (the Drops rows, the cards, the toast) has a flat 1-pixel edge, never 2 pixels and never the tooltip-style edge WoW Default drew before. Untick the box → your stored style and thickness come back. Fail: a 2-pixel or tooltip edge under any skin. Result: Passed (owner, 2026-11-05, provisional: not yet run in the client; #15)

**SKIN-46. No line under any window's title (R4-SEP).** Client: both. The Skin Tester's showroom is the reference: its title band meets the body with no rule between them. Under Ka0s Default, `/dw show` → the title band is a dark gold gradient and the body starts right under it with no gray line, in the full and the compact layout and minimized. Switch to Obsidian, Glass and WoW Midnight → still no line. Then open `/dw debug`, its Copy window, the skin selector (`/dw skin` or the Skin tab's picker) and `/dw sim`'s Steps panel → none draws a line under its title. The thin rules above the Drops and History bottom strips are body rules and stay. Fail: a 1-pixel line under any of those titles in any skin. Result: owner reported pass (2026-12-25)

**SKIN-47. LibKa0s v1.85.0, round 5 re-cut (R5-RV).** Client: Retail. Under Ka0s Default, `/dw show` → the title band is darker than round 4's, the same olive-gold gradient with its gold title. Open the skin selector (`/dw skin` or the Skin tab's picker) and open its skin list, then press in turn: the selector's own body, the game world, and its Font dropdown → each press closes the list, and the last also opens the Font list. Open `/dw debug`, its Copy window and `/dw sim`'s Steps panel under Ka0s Default and WoW Midnight → each has its title band flush inside the edge, the title and the close mark centered on it top to bottom (the Steps panel has no close mark since TS-2, SIM-28: its title alone). Fail: the band as light as round 4's, a skin list left open after any of the three presses, or a title or close mark sitting above or below the band's middle. Result: owner reported pass (2026-12-25)

**SKIN-48. Every window's header on the band, like Ka0s Loot History's (R5-WIN).** Client: both. Under Ka0s Default, `/dw test`, then `/dw show` → the title band sits flush inside the window's edge with no dark strip between the edge and the band, and the title, the TEST MODE word, the minimize, layout and close marks are centered on the band top to bottom; in the compact layout and minimized the same, and minimized the window is the band and its edges alone. Open your own drop's Offer panel and the Edit message box (a drop's detail card → Edit message) → each has the same full band across its top, its title and close mark centered on it, and its content starting below the band, not touching it. Switch to WoW Midnight (a 2 px edge), Obsidian and EllesmereUI if installed → still flush, still centered, the minimized window showing the whole band. Fail: a strip of body color between the edge and a band, a band clipped by the edge, or a title or close mark above or below the band's middle. Result: owner reported pass (2026-12-25)

**SKIN-49. Item icons: a gray 1-pixel outline in the window, black on the toast (R5-ICON).** Client: both. Images 53 to 56 are the before. With Window › Icons at its defaults, `/dw test`, `/dw compact` → under Ka0s Default every card's big item icon has a thin mid-gray edge (#4D4D57), clearly visible against the dark card, one screen pixel wide and the same width on all four sides, its art cropped (no rough native rim); the same on the full layout's Drops rows and their Me and Them gear icons, the detail card's header and Replaces rows, History and the Offer panel. Show a toast (Alerts › Toast) → its icon keeps the black edge. Switch to WoW Forever → the window icons' edge is a warm gray-brown that stands out from the card (#5A5048), not the card-colored edge of image 56; the toast's is the skin's HUD edge. Change the UI scale (System › Graphics › UI Scale), the window's Scale and Alerts › Toast's Scale → the edge stays one pixel at once, before any new drop repaints a row. Tick Color by item quality → the quality colors still win; untick Use the skin's color → your swatch everywhere. Fail: a window icon edged in black under Ka0s Default, an edge two pixels or uneven, or the toast's icon gray. SKIN-38's black border now holds for the toast alone. Result: owner reported pass (2026-12-25)

**SKIN-50. LibKa0s v1.85.0, round 6 re-cut (R6-RV).** Client: Retail. Only the skin selector moved (OptionsSkinPicker minor 11). `/dw skin` → the selector opens in front of everything, its skin list opens and closes, a pick previews live on the window, Apply keeps it, and reopening and closing with the close mark or Escape puts the stored skin back. `/dw debug` → no Lua error at login or on any of those steps. Fail: a Lua error, a selector behind the window, or a close that keeps an unapplied pick. Result: owner reported pass (2026-12-25)

**SKIN-51. The skin selector's preview is test mode, and every close puts it back (R6-PV).** Client: both. Images 62, 63 and 66 are the owner's ask. With test mode off and the window closed (`/dw hide`), `/dw skin` → test mode turns on: the window opens with its TEST MODE strip and placeholder drops, and the selector stays in front of it. The eye is lit; hover it → its tooltip says test mode is on. Click the eye → test mode turns off and the window closes; the eye dims and its tooltip says test mode is off. Click it again → on, the window back. Now close the selector, once by each route in turn, reopening it each time with the window closed: the close mark, Escape, **Apply**, the gear (it also opens General → Skin) → after each, test mode is off and the window closed, as before the selector opened; the Master controls Test mode box and the launcher's Test mode entry agree. Then `/dw test` (test mode on, window open), `/dw skin`, click the eye (off), close with Escape → test mode is on again, its window open. Then `/dw show` with test mode off, `/dw skin` → the window stays as it is, test mode stays off and the eye is dimmed; close → the window still open. In combat with the selector up and test mode off, click the eye → `Test mode is not available in combat.` and nothing moves; close → nothing changes. Last, with test mode off and the window closed, `/dw skin` (test mode on, the window open), then `/dw disable` → the selector closes and the window goes; `/dw enable` → test mode stays off and the window stays closed. Fail: the selector behind the window, an eye that only turns test mode on, test mode or the window left changed by any close, or a window back after `/dw enable` that only the selector's test mode had opened. Result: owner reported pass (2026-12-25)

**SKIN-52. An expanded row stands apart from the stripes (AD-82-DW, LibKa0s#82/#84).** Client: both.
Skin Ka0s Default (`/dw skin`). `/dw test`, Drops → expand one row on an even line (striped) and one
on an odd line → each expanded row's gold wash reads clearly brighter than a plain or a striped row
next to it, and a hovered row reads brighter again (the hover adds to it). The same in compact view
on a card. Switch to Obsidian and back → the expanded wash follows the skin's own hover there and
returns to the gold under Ka0s Default. Fail: an expanded row that reads like a striped one, or a
Lua error. Result: passed in the client, 2026-11-19 (the owner).

Amended by SD-SK-DW, 2026-11-20: the expanded wash follows the skin's selection (`list.sel`, Ka0s
Default's gold .26), no longer its hover (the owner's U-18); SKIN-54 checks it.

**SKIN-53. The tables' Font color has its own Use the skin's color (SD-RV-DW, LibKa0s v1.108.0).**
Client: both. On a fresh profile, Window › Layout › Tables → after Use the skin's font, a new **Use the
skin's color** checkbox, ticked; hover it → it says the Font color row is not read while it is on.
Font color is not dimmed. `/dw test`, Drops → item levels, slots and types draw the skin's plain text
color. Pick a bright orange in Font color with the box ticked → the tables do not change. Untick it →
the orange at once, on Drops, History and a compact card; a verdict, an item's quality and a looter's
class keep their own colors. Tick it again → the skin's color, and the swatch still shows the orange.
Switch to WoW Forever and Obsidian with it ticked → the plain text follows each skin. Font shadow is
dimmed while Use the skin's shadow is ticked, and live once it is unticked. Then, on a profile that
had picked a Font color before this build (or one made by setting the color on the previous build),
log in → the picked color still draws and Use the skin's color is unticked (migration step 14). Fail:
the picked color drawn while the box is ticked, a profile's earlier pick lost after the update, two
Use the skin's shadow rows, or a Lua error. Result: Passed (owner, 2026-11-24).

**SKIN-54. An expanded row is the skin's selection, apart from its hover (SD-SK-DW, the owner's
U-18).** Client: both. Skin Ka0s Default (`/dw skin`). `/dw test`, Drops → expand a row and hover a
different one → the expanded row's gold wash reads clearly stronger than the hovered row's, and both
stand off a plain and a striped row. The same on History, on a Rolling now row and on a compact card
(`/dw compact`). Switch to Obsidian and WoW Midnight → the expanded row takes each skin's selection
color, still apart from its hover. Fail: an expanded row that looks like a hovered one, or a Lua
error. Result: Passed (owner, 2026-11-24).

**SKIN-55. The Edit message box's text in the skin's face and input color (SD-SK-DW, the owner's
U-19).** Client: both. `/dw test`, Drops → open a drop, Edit message → the typed text is in the
skin's body face (Ka0s Default's Ka0s Prototype, not chat's face) and a light gray, not chat's white; type
a few words → the same. Switch to WoW Forever and Obsidian with the box open (or reopen it) → the face
and color follow each skin. Tick Ignore fonts on the Skin tab → the box's text goes back to chat's
face. Fail: chat's face under a skin that sets one, a text color that never changes with the skin, or
a Lua error. Result: Passed (owner, 2026-11-24).

**SKIN-56. The header's chips look like Loot History's Farm Session boxes (the owner's ruling of
2026-12-26).** Client: both. Skin Ka0s Default, `/dw test`, Drops → open a drop: the chips under the
item's name are the skin's card (a shade lighter than the card they sit on), their words light gray,
no wider and no taller than before. Open a tier token → `Makes:` is a dimmer gray than the slot and
classes after it; a pet → `Collected` is dimmer than its count, and the count is green at 0 and gray
once you own one. History → open an entry: `ilvl` is dimmer than its number, and the outcome keeps its
color. The verdict badges (`UPGRADE`, `LIKELY TRADEABLE`), the trade box and the FOR YOU and FOR LOOTER
boxes look as they did. Put Loot History's Farm Session panel beside it → its chips and these read as
one style. Switch to Obsidian, WoW Midnight and High Contrast with a card open → the chips and their
muted labels follow each skin. Fail: a label as bright as its value, a chip left in the old skin's
colors, a verdict badge that lost its color, a chip that grew, or a Lua error. Result:

## Rolls

Everyone's group-loot rolls (Forever port design §5 to §7). ROLLS-1 to ROLLS-7 are Retail's; the
same checks on WoW Forever are FOREVER-10 to FOREVER-13. ROLLS-8 to ROLLS-18, the rolls UX round
(2026-11-14) and its Rolls panel (2026-11-15), are both clients': record a result per client. The
in-game reads the design leaves open (when the numbers appear, how often the loot history fires, a
trash roll's encounter, your popup's own timer, a Disenchant pick's state) are probes P-R1 to P-R7
in [`forever-probes.md`](forever-probes.md); run them alongside.

**ROLLS-1. Rolling now, live (DW-FP14, DW-FP15).** Client: Retail. In a group whose loot method is
group loot (a Normal or Heroic dungeon), kill a boss whose drop goes to a roll → while the roll is
open a `Rolling now (N)` header sits above the boss groups on Drops, one row per open roll: the item,
your verdict in Me (the same mark and words its drop row would get), the roll count line (the dice,
coin, Disenchant on Retail only, pass and hourglass icons, each with how many chose it so far; RX-06),
whose tooltip lists every roll by choice with your verdict at the foot, and the time left, counting
down each second. Click the row → its ROLLS box opens under it: every player in class color with the choice
word, the numbers once the client gives them. Click the header → the section collapses like a boss
header. The roll ends → the row leaves the section at once and the drop lands under its boss as a
normal row, its looter the winner. `/dw compact` during a roll → the same roll as a card above the
groups. Fail: a rolling drop listed under a boss before it is won, or a section that stays after the
last roll ends. Result: owner reported pass (2026-12-25)

**ROLLS-2. The resolved drop's Rolls box, and History (DW-FP15, DW-FP16).** Client: Retail. After
ROLLS-1's roll is won, expand the drop's row → its detail card has a ROLLS box: the winner first,
marked `Won`, then every player with their choice and number; a player Blizzard's win protection
passed over reads `(protected)`; past ten lines the box ends `and n more`. Open History → the same
drop's detail card shows the same ROLLS box, and after a `/reload` it is still there. A roll where
everyone passes → the row reads `Everyone passed` for about a minute, then goes, and nothing is added
to the boss group or History. Result: owner reported pass (2026-12-25)

**ROLLS-3. Drops › Rolls (DW-FP15, DW-FP16, DW-FP20).** Client: Retail. Settings → Drops › Rolls holds
Show rolls, Keep rolls in history and Mark the roll popup, all on. Untick Show rolls during an open
roll → the Rolling now section and the resolved drop's ROLLS box go at once; tick it again → they are
back, the rolls in between still tracked. Untick Keep rolls in history, then win a roll → its History
entry has no ROLLS box (earlier entries keep theirs). Untick Mark the roll popup with a popup up → the
card beside it goes at once. Result: owner reported pass (2026-12-25)

**ROLLS-4. Your verdict on Blizzard's roll popup (DW-FP20).** Client: Retail. With a roll popup up
(the game's own Need, Greed and Pass frame) → a small card in the window's skin sits beside its
right edge, top-aligned (to its left when the popup is near the screen's right edge, RX-07): line 1
your verdict's mark and word with the gain (`▲ Upgrade +12`, with `· score +N` while a scorer is in
use), line 2 the count line (dice, coin, Disenchant, pass and still-to-roll icons with their counts,
ROLLS-8) as the choices land; hover the card → every roll in its tooltip. Choose on the popup → the
popup and its card go together. A drop the Drops tab's own filters hide still gets line 1, without
line 2. Nothing on the popup itself moves, its buttons and their tooltips work as before, and it
works in combat. Turn the addon off (`/dw disable`) → the next popup has no card. Result: owner reported pass (2026-12-25)

**ROLLS-5. Two copies of one item (Review Focus 1).** Client: Retail. A boss that drops two copies of
the same item to a roll → Rolling now has two rows, each with its own summary; the two popups each
carry their own count line, matched oldest first, and choosing differently on each moves only its
own count. Each resolves into its own drop with its own ROLLS box. Result: owner reported pass (2026-12-25)

**ROLLS-6. A `/reload` mid-roll (Review Focus 3).** Client: Retail. With a roll open, `/reload` → the
roll is back in Rolling now once, not twice, with the choices already made; the popup's card is back
beside the popup. It resolves into exactly one drop with its ROLLS box. Result: owner reported pass (2026-12-25)

**ROLLS-7. Guild Master Loot: the awaiting item and Ask master looter (DW-FP18, DW-FP19).** Client:
Retail. In a guild group under Guild Master Loot, as a raider who is not the master looter, open a
boss's corpse whose loot is at or above the group's loot threshold → Drops' Rolling now section
gains a row per item at or above it (rolls UX RX-03; a Rare under an Uncommon threshold too):
`Master looter: <name>` and `awaiting master looter`, and an Ask button when it is an upgrade or
sidegrade for you. Click Ask → one whisper to the master looter with the `Ask the master looter`
template, its gain written `+N`; the button reads Asked. The master looter hands it out → the row
goes and the drop lands under its boss, its History entry marked as asked. Re-opening the corpse
adds no second row. Become the master looter → your held items go. Whether the loot window lists the
slots to a raider at all is probe P-ML1; record what it showed. Result: owner reported pass (2026-12-25)

**ROLLS-8. The icon count line and the every-roll tooltip (RX-06, rolls UX rulings 1 and 2).**
Client: both. The headless `test_roll_cells` and `test_window_pending` cover the counts and the
order. During an open group-loot roll (or `/dw sim start dungeon`, then `/dw sim roll`) → Rolling
now's row, and its compact card, read one line of icons with a count after each: the dice for Need
(an off-spec Need too), the coin for Greed (a Transmog too), the cross for Pass and the hourglass for
those still to roll, a choice nobody made left out; the counts move as the choices land. Hover the
row → the tooltip names the item, then a row per choice (`Need (3): Brakk 87, Seta 12, Lyra`), the
numbers highest first, each name in its class color and yours marked `[YOU]`, then those still to
roll, the time left, and your verdict on a `You` row at the foot. Once it is won, the drop's ROLLS
box on its detail card, and the same drop's History card, draw the same count line beside `Won by
<name> (Need 87)`. On Retail a Disenchant choice has its own icon (the game's DE button art), count
and tooltip group when the roll table names one; the loot history gives no Disenchant state today
(probe P-R7, a known limitation), so record what a Disenchant pick showed. On WoW Forever no
Disenchant icon, group or word appears anywhere: not on the line, in the tooltip, in the ROLLS box
or on the popup's card (clients-§4). Fail: a `?` where the name is plain, a count that disagrees
with the tooltip, or the word Disenchant on Forever. Result: owner reported pass (2026-12-25)

**ROLLS-9. The roll popup's side card and its flip (RX-07, rolls UX ruling 1; Review Focus 1).**
Client: both. The headless `test_roll_popup` covers the anchors. With Blizzard's roll popup where
the game puts it → the card sits to the popup's right, 4 px out, its top level with the popup's, in
the window's skin (the skin's background, edge and text, not a gray box), and follows a skin change
(General › Skin). Line 1 is your verdict (a lockbox reads `Lockbox` in the neutral color,
ROLLS-11); line 2 is ROLLS-8's count line. No `Need so far` anywhere, and nothing above the popup.
Hover the card → ROLLS-8's tooltip, read again on each hover. Where the client lets you move the
popups (Edit Mode on Retail), put them near the screen's right edge → each card flips to its popup's
left, top-aligned. A boss with several rolls at once (four if you can get them) → a popup each, each
with its own card; no card covers a popup or another card, on either side. Choose on one popup →
its card goes with it and the others stay. `/dw sim start dungeon`, then `/dw sim roll` twice → two
stand-ins stacked, each with its own card on its right (the stand-ins sit mid-screen, so they never
show the flip). Nothing on Blizzard's popups moves or stops working, in combat too. Result: owner reported pass (2026-12-25)

**ROLLS-10. The roll's time left (RX-02, rolls UX design §3.4; Review Focus 5).** Client: both.
The headless `test_roll_cells` and `test_compat_loot` cover the guard. Run probes P-R4 and P-R6
beside it. A roll your own popup shows → Rolling now's time left starts near the roll's length (a
minute or two, never hours: the old 2717:57) and counts down each second in step with the popup's
own timer bar; the tooltip's Time left reads the same. Choose on the popup → the time keeps counting
or goes away, and never jumps to a large number. A roll with no popup of yours (one you can't roll
on, or one whose timer stopped answering after your choice) → a time of at most 5:00, or none at
all. At the end → `Roll ended` or the winner, never a negative time. Record on each client what the
row read at the start and after your choice. Result: owner reported pass (2026-12-25)

**ROLLS-11. Lockboxes, bags and the catch-all (RX-04, RX-15, rolls UX ruling 3; Review Focus 3).**
Client: both. Probe P-BOX first. The headless LibKa0s-Verdict-1.0's `test_verdict_collect`, `test_pending` and `test_feed`
cover the kinds. Settings › Drops › Items › Kinds lists Lockboxes (ticked), Containers (ticked)
and Everything else that is rolled on (unticked). A group roll on a lockbox (a Junkbox, a Heavy or
Ornate Bronze Lockbox) → Rolling now shows it with `Lockbox` where gear shows a verdict, in the
neutral color, with no ▲ or ▼ gain; the popup's card reads `Lockbox` too. Once won it lands under
its boss reading `Lockbox`, with no gain and no Ask, and in History. A bag rolled on → `Container`;
on WoW Forever a quiver or an ammo pouch rolled on → `Container` too. Nothing reads `Unknown`. A
soulbound quest item or other item of no kind rolled on → not in the window; tick Everything else that is
rolled on → the next one shows as `Item`, neutral, no gain, and lands in History, where Insights'
item kind counts it as Other loot, a lockbox as Lockbox and a bag as Container, three separate
labels. The same item looted with no roll → still not shown, the catch-all on. A lockbox, a bag and
a soulbound quest item rolled together with the defaults → the lockbox and the bag show, the quest item does
not. (A reagent is its own kind since DW-RG1: COLL-10; a quest item that does not bind since DW-26A: COLL-11.)
Untick Lockboxes → the next lockbox roll is not in the window, though the popup's card still reads
its kind, and a bag still shows; tick it again and untick Containers → the next bag roll is not in
the window, and a lockbox still shows. Result: pass (owner-marked 2026-12-29)

ROLLS-12 to ROLLS-18 are the Rolls panel (rolls panel design, RX-17 to RX-19). The headless
`test_rolls_panel` covers the rules; these checks are what it cannot see. Each runs on both clients
(on WoW Forever a two-word name stays whole in the panel's rows, and no row reads Disenchant) and,
where it names a layout, in both: the dungeon layout from `/dw sim start dungeon` then `/dw sim roll`
(or a real party's roll), raid mode from `/dw sim raid` (SIM-24) or a real raid's roll.

**ROLLS-12. The Rolls panel in a dungeon (RX-17, RX-21; design §3.1, §3.2).** Client: both. With the
window open on Drops, `/dw sim start dungeon`, then `/dw sim roll` → a panel titled `Rolls` (no count)
docks right of the window, its left edge touching the window's right edge, top edges level, in the
window's skin (its panel, edge, title band, Expand all, Collapse all and close buttons), the cyan sim
strip directly under its title band. One block: an item header in the look of the window's `Rolling
now (1)` header (the faint band, a gold chevron pointing down), the item's icon, its name in its
quality color (a long one cut with `…`), the time left counting down each second with a thin bar
under the header shrinking with it. A row per player, alternately shaded: Need first, then Greed,
Pass and still to roll (the hourglass), highest roll first in each, each mark the same art as Rolling
now's count line, names in class color, `[YOU]` in gold on yours, and each Need, Greed (and on Retail
Disenchant) row's number right-aligned as it lands; Pass and Waiting show none. No verdict line
(`^ Upgrade +9`) anywhere in the panel. At the close the winner's row turns gold and `Won by <name>
(<choice> <roll>)` appears under the rows, or `Everyone passed`, and the time reads `done`. `/dw sim
roll` again while one is open → a second block under the first, both open. Hover the header → the
item's own tooltip with every roll under it and the click hint; hover a row → the player, choice, roll
and class; hover the strip, the buttons and the close → each has a tooltip. The header's and every
row's tooltip opens outside the panel, beside its right edge (the side away from the window), its
top level with the hovered line's top, never over the panel's own rows (RX-26). Result: owner reported pass (2026-12-25)

**ROLLS-13. The panel's side and its flip (RX-17; design §3.1; Review Focus 1).** Client: both. With a
roll in the panel (ROLLS-12), drag the window toward the screen's right edge until the panel would
leave the screen → it moves to the window's left, its top-right flush on the window's top-left; drag
back → it returns right. Resize the window and change its Scale (Window › Layout) → the panel
follows, as tall as its blocks, never taller than the window. Settings › Drops › Rolls › Panel ›
Side: Left → it docks left; near the left edge it flips right; the Side tooltip says it flips when
there is no room. With the panel on the right and room on both sides, open the Offer panel on one of
your drops (or `/dw test` and Offer on a sample drop of yours) → the Rolls panel moves to the window's
left, the Offer panel on the right, no overlap; close the Offer panel → the Rolls panel returns right.
Drag the window to the screen's left edge and open the Offer panel again → the Rolls panel hides
while it is up and comes back when it closes (RX-20). With the panel docked left, hover an item
header and a row → each tooltip opens beside the panel's left edge, away from the window (RX-26). With
a roll popup's side card up too, note which frames touch. Result: owner reported pass (2026-12-25)

**ROLLS-14. The linger and the hover (RX-17, RX-21; design part A ruling 9).** Client: both. `/dw
sim roll` twice, and let the first end before the second → the first stays with its result while the
second runs; when the second ends both stay about 10 seconds, then the panel closes with them. Start
another roll during those 10 seconds → the count stops and both finished rolls stay with the new
one. Rest the pointer on the panel as the last roll ends and keep it there past 10 seconds → nothing
closes; move the pointer off (from the body, the scroll bar, a button or the strip too) → the count
starts over, about 10 seconds from then. Panel
close delay (seconds, 0 = at once): 0 → the panel closes as the last roll ends; 60 → about a minute. An auto-opened window
(STATE-9, STATE-10) does not close while the panel holds a roll, and closes its own count later; put
the panel away with its close button while a finished roll lingers → the window's own count closes
it (RX-28). Rest the pointer on the panel as the last roll ends, then close the window (or minimize
it, or press Alt-Z) without moving the pointer → reopen it with the pointer elsewhere: the count
runs and the panel closes about 10 seconds later, nothing held (RX-28). Each roll's countdown bar
starts full at the roll's own length and drains to empty (half full half way through the roll,
RX-28). Result: owner reported pass (2026-12-25)

**ROLLS-15. Raid mode, the collapsers (RX-18, RX-21; design §3.3).** Client: both. `/dw sim start
dungeon`, then `/dw sim raid` → the title reads `Rolls`; every item is open. Need and Greed list
every player with their numbers; Pass and Waiting are one line each, `Pass 12 · <three names>…`:
hover it → a tooltip lists every name in class color, bulleted, beside the panel away from the
window (RX-26); click it → that block lists every player in the group; the folded line's names are
in class color, yours followed by `[YOU]` (RX-28); hover one of the listed players → its tooltip
ends with the click's hint; click it → the group folds to one line again (RX-28). In a dungeon group
with a roll of five, have the group grow past five members (an invite, or `/dw sim` joining a raid)
→ the panel folds at once, with no roll changing (RX-28). Click an item's header → it collapses to
its header with the count line under it and the chevron pointing right; it stays collapsed as the
roll changes; click again → it opens. The title bar holds one toggle (RX-25): while any item is open
it is chevron-up, `Collapse all` → every item is a header and it turns chevron-down, `Expand all` →
every item is open. Collapse one item by hand → it still reads `Collapse all`; collapse the last
open one → `Expand all`. A roll that starts after Collapse all is open, and the toggle reads
`Collapse all` again. A resolved collapsed block is a dimmed header reading its winner and roll,
`done`. The body scrolls when the blocks pass the window's height, its bar shown only then; the
frame rate holds while 40 players choose. Untick Fold Pass and Waiting in a raid → every player is a
row. In a real raid (more than five members) a roll reads the same. Result: owner reported pass (2026-12-25)

**ROLLS-16. The compact layout (RX-18, RX-21; design §3.1).** Client: both. With a roll in the panel in
each layout (ROLLS-12, ROLLS-15), `/dw compact` → the panel narrows (250 against the full layout's
290), stays docked flush to the compact window's side and flips the same way; names and the roll
number never overlap, a long name cut with `…`; `/dw full` → it widens again. Window › Layout ›
Font size 15 → the panel widens with the text (435 full, 375 compact); Default → back to 290 and 250
(RX-28). Result: owner reported pass (2026-12-25)

**ROLLS-17. Minimized or closed, the close button and `/dw rolls` (RX-17; design §3.1, §3.4).**
Client: both. With a roll in the panel, minimize the window → the panel hides; expand it → the panel
returns with its rolls. Close the window → it hides; reopen it while the roll lingers → it returns; a
roll starting with the window closed never shows the panel by itself (STATE-10's auto-open may open
the window, and then the panel shows beside it). Click the panel's close (its tooltip says until the
next roll starts) → it hides; a change to the same roll keeps it hidden; the next roll shows it.
`/dw rolls` with no roll → an empty panel reading `No rolls right now`, which stays until closed or
`/dw rolls` again; with the window closed → *The Rolls panel shows beside the window: open the window
first.*; with Show the Rolls panel beside the window unticked → the line naming it, and no roll shows
the panel. Hover the title bar's Expand / Collapse toggle and click it without moving the pointer →
the tooltip changes with the mark (`Collapse all` to `Expand all` and back); the same on the window
footer's Expand all / Collapse all mark (RX-28). With the panel docked right, hover a Drops row's item
→ its tooltip opens beyond the Rolls panel's right edge, never over the panel (RX-28; a row level
with the panel; a row below it opens flush to the window, ROLLS-20). Result: owner reported pass (2026-12-25)

**ROLLS-18. Test mode's sample in the panel (RX-19, RX-21; design §3.6, part A ruling 1).** Client:
both. With no roll on, `/dw test` → the window opens (or stays) with the sample roll in Rolling now,
and the Rolls panel docks beside it with that roll: nine players, so raid mode (Pass and Waiting
folded), every Need and Greed row showing its number, and the amber test strip directly under the
panel's title band reading *TEST: sample rolls. Nothing is sent; combat ends it.*; the band itself
carries no TEST MODE word; its words wrap to a second line rather than end in `…` (the body sits
under both lines, RX-28). `/dw test` off → the panel's sample leaves at once and the panel hides;
`/dw test` on again → it is back. `/dw test` off, then `/dw rolls` → the empty panel shows no strip.
Hover the folded lines, a row and the header: every tooltip is bulleted rows, no glyph boxes.
Result: owner reported pass (2026-12-25)

**ROLLS-19. Test mode's roll popup (RX-22; part A ruling 11).** Client: both. With Mark Blizzard's roll
popup ticked, `/dw test` → a stand-in titled `Roll popup (test)` shows above the middle of the screen
with the sample roll's item, and its side card beside it reads the sample's verdict (`Upgrade +9`)
and its count line; an amber TEST strip sits on the top edge of each, outside it, and takes no
click (RX-23); hover the card → every roll, by choice, with each number. `/dw test` off → the
stand-in and its card go at once. `/dw test` on, then enter combat → test mode ends and both go.
With the popup mark unticked, `/dw test` → no stand-in. Result: owner reported pass (2026-12-25)

**ROLLS-20. A Drops row's tooltip sits flush to the window unless it would cover the Rolls panel
(AF-DW-TIP; the owner's img-15 and img-16).** Client: both. `/dw test` with the Rolls panel docked on
the window's right (ROLLS-18). Hover a Drops row's Trade cell on a row **below** the Rolls panel's
bottom edge → the tooltip opens against the window's right edge, 2 px off, level with the row, in
the gap under the panel, not beyond the panel. Hover a row (or its Trade cell) **level with** the
panel, so a flush tooltip would cover it → the tooltip opens beyond the panel's right edge, as
before (img-16). Hover a row in the Rolls panel itself → its tooltip opens on the panel's side away
from the window, unchanged. Close the Rolls panel and hover the high row again → flush to the window.
Drag the window to the screen's right edge, so the right side has no room → the same two cases on
the left, the panel docked left: flush to the window's left edge below the panel, beyond the panel
level with it. Item tooltips with comparisons open further out on the same side. Result: owner reported pass (2026-12-25)

**ROLLS-21. The roll popup's side card carries a small Drop Watcher header (AF-DW-ROLLHDR; the
owner's img-17 and img-18).** Client: both. With Mark the roll popup ticked, `/dw test` → the side
card beside `Roll popup (test)` has a header band across its top reading `Drop Watcher`, in the same
band color, title font and title color as the main window's title bar (compare the two side by
side), shorter than the window's bar, with no close, gear, lock or any other control on it; the
verdict and count lines sit under it, nothing clipped, and the card stays shorter than the stand-in.
The card's top edge is still level with the stand-in's top, and its TEST strip still sits outside
the card, above the header. Hover the header → the every-roll tooltip, as anywhere on the card; a
click or drag on it does nothing. Drag the stand-in to the screen's right edge → the card flips to
its left with the header. Switch the skin (`/dw skin`) to two others → the header follows each
skin's title band, as the main window's does. On a real group-loot roll the card beside Blizzard's
popup carries the same header, top-aligned with the popup. Result: owner reported pass (2026-12-25)

**ROLLS-22. The Rolls panel's countdown bar, winner wash and `[YOU]` in the skin's accent (SD-SK-DW).**
Client: both. Until this build they read a color name no skin defines, so they drew nothing (or no
color). `/dw test` with the window open → the Rolls panel: under each open item's header band a thin
countdown bar in gold (Ka0s Default's accent), shrinking as the roll runs; `[YOU]` after your name
in gold, in the panel's rows and in the tooltip of a folded line and of the roll popup's side card.
The countdown starts again each time it runs out, since test mode's sample never ends (FB-DW-03;
until then the sample had no timer, so neither the bar nor the time showed). Let a roll finish:
`/dw sim start dungeon`, then `/dw sim roll` (`roll` is one of Drop Watcher's own sim commands, listed by
a bare `/dw sim`; on Retail the dungeon scenario plays no roll of its own, because loot is personal
there; on WoW Forever its bosses roll too), and wait → while it runs the same bar shrinks under its
header; then the winner's row has a faint gold wash and its roll number is gold. Switch to WoW Midnight and Obsidian → the bar, the wash, the number and `[YOU]` take each
skin's accent with no reload. Fail: no countdown bar on an open roll, a winner row with no wash,
`[YOU]` in plain white, or a Lua error. Result: Passed (owner, 2026-11-24).

## WoW Forever

The Forever port (DW-FP01 to DW-FP21) on the WoW Forever client. The probes each check leans on are in
[`forever-probes.md`](forever-probes.md); run the probe first when a check names one. A character with
a surname (two words, "First Surname") is needed for FOREVER-3.

**FOREVER-1. The install through `_forever_` (DW-FP12).** Client: WoW Forever. Link the repo folder
as `<WoW>\_forever_\Interface\AddOns\DropWatcher` (the collection's `symlinks.txt` holds the
`mklink /d` line), start the Forever client and open the AddOns list → Drop Watcher is listed, not
out of date (the TOC's `## Interface: 120105, 16001`). `/reload` → no Lua error and no chat line;
`/dw version` answers; the minimap gem shows. A fresh profile wears the WoW Forever skin (General →
Skin), not Ka0s Default. `/dw diagnostics` → the report opens with no error line. Result: owner reported pass (2026-12-25)

**FOREVER-2. The Retail-only features are absent (DW-FP10, DW-FP11, DW-FP21).** Client: WoW Forever.
Settings → Drops › Situations lists Dungeon, Raid, PvP, Open-world group and Solo only: no Mythic+,
Raid Finder, delve, follower dungeon or scenario row, and no Loot rule column. Messages › Templates
has Ask, Ask the master looter, Offer and Announce: no Ask for transmog or Ask for off-spec, and no
Offer transmog asks row. Alerts › Upgrade glow is the main spec's column alone. Window › Columns has
no Trade window row and no warning slider; the Drops table has no Trade window column and its rows
are the plain row height. A drop's detail card has no look chip and no Track row. `/dw diagnostics`
→ no CanIMogIt or transmog line, no `transmogAsk=`, and an auto-ask waiting line has no `offSpec=`.
`/dw sim start key` (and `lfr`, `delve`) → refused as an unknown scenario; `/dw sim start` lists
dungeon, raid and world. Fail: any of those words or rows on Forever. Result: owner reported pass (2026-12-25)

**FOREVER-3. Two-word names (DW-FP04, DW-FP19; Review Focus 4).** Client: WoW Forever. Probe P-NAME
first. With a member whose name has a surname ("Doom Dock") → the Looter column, the group header's
party and the Offer panel read the whole name, never "Doom" nor "Doom-Dock". They loot a drop you
want → Ask whispers "Doom Dock" and the whisper arrives. Their name in a ROLLS box and as a master
looter (`Master looter: Doom Dock`, the Ask master looter whisper) reads the same. Result: owner reported pass (2026-12-25)

**FOREVER-4. The class data and armor by level (DW-FP05; Review Focus 5).** Client: WoW Forever.
Probe P-LVL first. On a Hunter below level 40, a mail drop → Me reads Can't use with the reason `an
armor type the class wears only at a higher level`, never `Need: upgrade` or an upgrade; a leather
drop is judged as gear. At 40 or above, mail is judged as gear. The same on a Warrior or Paladin with
plate. A drop with a primary stat your class does not favor is judged on its level, not refused.
Result: owner reported pass (2026-12-25)

**FOREVER-5. Pawn by talent tree, and the weights strip (DW-FP07).** Client: WoW Forever. Probe P-PAWN
first. With Pawn installed and Comparison's scorer Pawn → a drop's detail card names the scale it
used (your own tree's, the one shown in Pawn, or the best of your class's for a looter). Settings →
Comparison's weights strip lists your class's talent trees by the client's names, your current tree
first; a weight set on one tree scores that tree's drops. The secondary stats the editor offers are
probe P-STATS: record which of them Forever items carry. On a Feral Druid in a group with no
assigned roles: Settings → Comparison → Scoring → Role's tooltip (General → Role until 2026-12-09) ends `Automatic now picks Damage: your talents
(Feral Combat).`; pick Tank → a drop's card names the bear scale (Pawn 3), and `/dw reset char.role`
goes back to the cat's (design §11.4). Result: owner reported pass (2026-12-25)

**FOREVER-6. Score-first verdicts (DW-FP08).** Client: WoW Forever. With a scorer in use, a drop that
scores higher than what you wear at a lower item level → Me reads an upgrade, and its detail card
says `An upgrade by score, though its item level is lower.` with `Decided by: the score (item level
breaks a tie)`. With the scorer None → verdicts are by item level, as on Retail. The toast and
auto-ask take a score-led upgrade as passing their least gain. Result: owner reported pass (2026-12-25)

**FOREVER-7. The ranged slot (DW-FP06).** Client: WoW Forever. Probe P-SLOT first. On a Hunter, a bow,
gun, crossbow or thrown drop → Me compares it with the item in slot 18, never your main hand. On a
Paladin, Druid or Shaman, a relic (libram, idol, totem) → compared with slot 18; a wand on a caster
likewise. The detail card's Replaces row names the slot 18 item. Result: owner reported pass (2026-12-25)

**FOREVER-8. BoE and BoP trade (DW-FP11).** Client: WoW Forever. Probe P-BOP first. Another member's
bind-on-pickup drop → Trade reads `No` with `Soulbound`, its tooltip `Bind on Pickup items can't
change hands once looted.`, and its icon never glows. A bind-on-equip drop → Trade reads Yes with `BoE`, its
tooltip `Bind on equip: anyone can trade this.` Your own BoE drop → Offer opens the Offer panel, whose item line
reads `You: … · 305 · No limit (BoE)` with no words `Trade window`. No chat line ever warns of a
trade window ending. Result: owner reported pass (2026-12-25)

**FOREVER-9. The situations (DW-FP09).** Client: WoW Forever. Probe P-INST first. Enter a dungeon →
the footer reads Dungeon and the window opens as its row says; Molten Core or another raid → Raid;
a battleground → PvP; a group in the open world → Open-world group; alone → Solo. The group header
names the instance and the difficulty the client answers. Result: owner reported pass (2026-12-25)

**FOREVER-10. Rolls live (DW-FP13 to DW-FP15).** Client: WoW Forever. ROLLS-1 on Forever, where group
loot is the party's and the raid's default: an open roll in Rolling now with your verdict, the count line
(never a Disenchant icon, ROLLS-8) and the time left (ROLLS-10); a click opens its ROLLS box. Run
probes P-R1, P-R2, P-R4 and P-R6 during the roll and
record whether the numbers show before the close. Result: owner reported pass (2026-12-25)

**FOREVER-11. Rolls final (DW-FP15, DW-FP16).** Client: WoW Forever. ROLLS-2 on Forever: the won drop's
ROLLS box on Drops and in History, `(protected)`, `Everyone passed`, and the box after a `/reload`.
A roll on trash or an open-world elite → recorded under the encounter the client files it under
(probe P-R3). Result: owner reported pass (2026-12-25)

**FOREVER-12. Master-loot pending and Ask master looter (DW-FP18, DW-FP19).** Client: WoW Forever.
Probe P-ML1 first. ROLLS-7 under Forever's master loot (any group, no guild needed), with the master
looter a two-word name (FOREVER-3). The threshold is the party's Loot Threshold (Uncommon unless
the leader moves it): a green at or above it is held, and nothing below it (probe P-ML3). Result: owner reported pass (2026-12-25)

**FOREVER-13. The roll popup mark (DW-FP20).** Client: WoW Forever. Probe P-POPUP first. ROLLS-4 on
Forever, plus the bound-on-pickup wording: a BoP upgrade's card reads `▲ Need: upgrade +N`, a BoP
drop you can't use `Greed / Pass: you can't use it`; a BoE drop keeps the verdict word. Two copies
of one item (ROLLS-5) each keep their own count. ROLLS-9 on Forever: the card beside the popup,
flipping to its left near the screen's right edge. Turn on the gamepad UI → no card is drawn (the
client lists rolls in its own gamepad frame, a known limitation). Result: owner reported pass (2026-12-25)

**FOREVER-14. The simulator (DW-FP09, DW-FP17).** Client: WoW Forever. `/dw sim start dungeon` → the
group is Forever's classes with whole names, and the item pool is your own gear (the Encounter
Journal is disabled there); each boss also drops one group-loot roll, which
plays through Rolling now as SIM-22 describes. `/dw sim roll` and `/dw sim ml` as SIM-22 and SIM-23.
No bonus roll ever appears. Result: owner reported pass (2026-12-25)

**FOREVER-15. Test mode (DW-FP09, DW-FP17).** Client: WoW Forever. STATE-7 on Forever: the sample
groups are Forever's places and classes, with no Mythic+ run, no off-spec sample and no look chip;
the sample roll sits in Rolling now and one History sample keeps its ROLLS box. Result: owner reported pass (2026-12-25)

**FOREVER-16. Running the `both` checks on Forever (DW-FP22).** Client: WoW Forever. Every check
outside this theme tagged `Client: both.` runs on Forever too: record its Forever result on its own
`Result:` line in that check, not here. Skip the steps that need a feature FOREVER-2 lists as absent
(a Mythic+ key, Raid Finder, a delve, a follower dungeon or scenario, an upgrade track, a look chip or
a transmog ask, an off-spec verdict or glow, the Trade window column and its countdown, a bonus roll,
a Loot rule cell): a skipped step is no fail, and a drop Retail would show with one of those reads
as FOREVER-2 and FOREVER-8 say instead. Where a check starts the `key`, `lfr` or `delve` scenario,
start `dungeon` (a party) or `raid` (a raid) on Forever; the step and drop counts it quotes are
then that scenario's. Run the SKIN checks under the WoW Forever skin as well as the others. The 68
older checks still tagged Retail are a Retail-only feature or lean on one throughout: Blizzard's
restrictions and secret values (COMPAT-1, COMPAT-2, COMBAT-1, COMBAT-2, COMBAT-4, ASK-2, ASK-4), the
upgrade track, Mythic+, delve and Devourer reads (FEED-5 to FEED-7, FEED-30, FEED-86, ITEM-2), the
trade timer and the Retail trade rules (FEED-41, FEED-48, FEED-54, FEED-84, ASK-5, COLL-6, TRADE-1 to
TRADE-5, HIST-5, SIM-5), off-spec and transmog (FEED-80, FEED-81, ASK-11, TOAST-5, GLOW-2, GLOW-10,
TMOG-1, COMPAT-4), the Retail situations and their Loot rule (LAYOUT-1, LAYOUT-4, PANEL-4, SIT-2 to
SIT-4, SIT-6, SIT-7), Pawn and the weights by spec (PANEL-5, COMPAT-3, SCORE-1, SCORE-2, SCORE-4,
SCORE-5; Forever's are FOREVER-5), the Encounter Journal pool and Retail's test data (STATE-6,
COLL-8, SIM-2, SIM-6, SIM-18, COMPACT-6; Forever's are FOREVER-14 and FOREVER-15), the primary-stat
gate and Retail's tier tokens (ITEM-5 to ITEM-7; Forever's soft gate is FOREVER-4), the past LibKa0s
re-vendors (INSTALL-4 to INSTALL-6, PANEL-11, SKIN-1, SKIN-37, SKIN-47, SKIN-50), EllesmereUI
(SKIN-17, SKIN-18) and the collection census (SLASH-7). ROLLS-1 to ROLLS-7 stay Retail's: FOREVER-10
to FOREVER-13 run them on Forever with its probes. Result: owner reported pass (2026-12-25)

**FOREVER-17. Forever's defaults (RX-01, rolls UX ruling 7).** Client: WoW Forever. Settings ›
Profiles → create a new profile. Drops › Situations → Open-world group has Track and Auto-open
ticked, as Dungeon, Raid and Solo do, and PvP neither; Auto-open the window and Auto-close the
window are ticked and Auto-close delay reads 10. Drops › Quality → Minimum quality Fixed at Uncommon,
Always show upgrades for me ticked, and the closing line reads `In force now: Quality: Uncommon+`;
the filter bar's Quality reads `Uncommon+`. In a group in the open world, someone loots a green you
could use → the window opens by itself with the drop, and closes as STATE-9 says. Switch back to
your old profile → its stored values are unchanged. On Retail a new profile keeps the open-world
group untracked and Fixed at Rare (SIT-7, QUAL-1). Result: owner reported pass (2026-12-25)

**FOREVER-18. Where a drop comes from, with ForeverDB (SF-DW-01, LibKa0s#105).** Superseded by
Item Search (IS-DW-07 retired the chip), which has since moved to its own addon (FOREVER-21). Kept as the record. Client: WoW
Forever, with the ForeverDB addon installed and enabled (CurseForge `forever-db`), and no other addon
that loads it at login. `/reload`, then `/dump C_AddOns.IsAddOnLoaded("ForeverDB")` → `false`: Drop
Watcher loads nothing at login. Settings › Window › Layout → a Detail card heading between Mode and
Tables, holding Show where it comes from, ticked; its tooltip says it needs the ForeverDB addon.
`/dw test` (or real loot from a creature) → open a drop's detail card → the dump now answers `true`
(the first card opened is the load, a short hitch at most), and the header's last chip reads
`Drops from <name> <chance>`, naming the likeliest source that has a name (a chest or other object has
none yet, so it leads only as `Drops from an object <chance>` when nothing named drops it), or
`Sold by <name>` or `World drop` for an item with no drop source.
Hover it → `Where it comes from`, up to three sources with their chances (`rate unknown` where
ForeverDB has none), `and N more` past three, `World drop: from level N` when it is one, `Sold by:`
with up to three vendors, and `From the ForeverDB addon.`. Check one drop's figures against
ForeverDB's own tooltip if you run one. Close and reopen cards → no further hitch. `/dw compact`
(the stacked detail card) and narrow the window → the Sources chip is the first chip left out once
the header runs out of width; the item's own chips stay, by design. Untick Show where it comes
from → the chip goes at once; tick it → it comes back. `/dw diagnostics` → the identity
section's ForeverDB line reads present and loaded, with its version, build and hash. Fail: ForeverDB
loaded before a card opened, a chip on an item ForeverDB knows nothing about, a chip that pushes out
the item's own chips, or a Lua error. Result: Passed (owner, 2026-11-25).

**FOREVER-19. Without ForeverDB (SF-DW-01).** Superseded by Item Search, which has since
moved to its own addon (FOREVER-21). Kept as the record. Client: WoW Forever. Disable ForeverDB in the addon
list (or remove it) and `/reload`. Open any drop's detail card (`/dw test`) → the header is the one
FOREVER-18 showed minus the Sources chip, and nothing else moved; no Lua error, no chat line. The
Settings row is still there and its tooltip says it needs the ForeverDB addon. `/dw diagnostics` →
the ForeverDB line reads not loaded (present, but disabled; or not present when it is removed).
Fail: an empty chip, a chip saying anything, or an error. Result: Passed (owner, 2026-11-25).

**FOREVER-20. No Sources chip on Retail (SF-DW-01).** Client: Retail (ForeverDB installed or not).
Settings › Window › Layout → Mode then Tables, with no Detail card heading and no Show where it comes
from row. `/dw test` → open a detail card → the header is unchanged from before this run, and
`/dump C_AddOns.IsAddOnLoaded("ForeverDB")` answers `false`. Fail: the row, the chip, or ForeverDB
loaded. Result: Passed (owner, 2026-11-25).

**FOREVER-21. No Item Search left (DropWatcher#19).** Client: WoW Forever, then Retail. Item Search
is now its own addon, Ka0s Item Search (https://github.com/tusharsaxena/ItemSearch); Drop Watcher
keeps nothing of it. With Ka0s Item Search NOT installed and ForeverDB installed, log in on a
character whose profile used Item Search, and `/reload`. Hover items in your bags, a chat link and
the loot window → no Drop Watcher block under any item tooltip, and
`/dump C_AddOns.IsAddOnLoaded("ForeverDB")` still answers `false` a minute after login: Drop
Watcher loads nothing of it. The main window's title bar → lock, layout toggle, minimize, settings
and close, no magnifier. `/dw search` → the unknown-verb line, and `/dw` lists no `search`. Settings
→ no Item Search page after Alerts; General › Keybindings → the one Toggle drop feed row; Options →
Keybindings → Ka0s Drop Watcher → the same one row. `/dw diagnostics` → the schema line reads
`stored=19 code=19`, and no `itemSearch:` line. `/dump DropWatcherDB.global.itemSearch` and `/dump
DropWatcherDB.profiles.Default.itemSearch` → `nil`. On Retail, the same title bar, slash list and
settings pages. Fail: any Item Search surface, ForeverDB loaded, a stored `itemSearch` table, or a
Lua error. Result: owner reported pass (2026-12-25)

## Fade

Every window and HUD display fades in on show and out on hide (LibKa0s#98, LibKa0s v1.134.0 WidgetsFade
minor 1; FF-2 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`). The defaults are on,
0.2 s in and 0.2 s out. A fade at 0.2 s is quick: for the checks below, set both durations to **1** first
(Settings › General › Window, or `/dw set general.fadeIn 1` and `/dw set general.fadeOut 1`) so the ramp
and a reversal are easy to see, and put them back to 0.2 after.

**FADE-1. General › Window (FF-2).** Client: both. Settings → Ka0s Drop Watcher → General → the strip reads
Master controls, Simulator, Window, Skin, Keybindings. Window holds **Fade windows and displays** (ticked),
**Fade-in duration (s)** and **Fade-out duration (s)** (each 0.2, a slider from 0 to 1 in steps of 0.05).
Hover each → its tooltip. Untick the switch → both sliders dim; tick it → they come back. `/dw get
general.fadeIn` → 0.2. The header's Defaults puts all three back. Fail: no Window tab, the tab in another
place, a slider that stays live with the switch off, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-2. The main window fades in and out (FF-2).** Client: both. Durations at 1 s. `/dw show` → the window
fades in over about a second to the Master opacity: set the Master opacity to 60% first, and it
stops at 60%, never at full (or `/dw set alpha 0.6`). `/dw hide` (or the close mark) → it fades out over about a second, then is
gone. Press Escape with the window shown → it goes at once (Escape is the client's own close, no fade).
Fail: a window that pops in or out, one that fades in to full opacity past the Master setting, or a Lua
error. Result: pass (owner-marked 2026-12-16)

**FADE-3. A second toggle during a fade-out reverses it (FF-2).** Client: both. Durations at 1 s, the window
shown. Press the Show window key (or `/dw toggle`) → the fade-out starts; press it again before the
window is gone → it fades back in from where it was, never vanishing first, and stays open; `/reload` →
it comes back open. Fail: the second press hides the window or leaves it closed, a flicker to nothing,
or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-4. 0 s and the switch off are instant (FF-2).** Client: both. Fade-in and Fade-out at 0 → `/dw show`
and `/dw hide` show and hide the window at once. Durations back at 1, untick Fade windows and displays →
the same, at once. Tick it again → the fade is back. Fail: any fade with 0 s or the switch off. Result: pass (owner-marked 2026-12-16)

**FADE-5. The Offer panel and the Edit message box (FF-2).** Client: both. Durations at 1 s. Test mode on
(`/dw test`), the Drops tab: press a drop of your own's Offer → the Offer panel fades in beside the window;
its close → it fades out. Press Offer again, then close the panel and press Offer again before it is gone
→ it fades back in from where it was. Messages › Sending › Edit before sending on, press an Offer in the
panel → the Edit message box fades in; Cancel, Escape and its close mark → it fades out. With the
durations at 0, or the switch off, each appears and goes at once. Fail: a pop in or out, a panel left
invisible but in the way, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-6. The Rolls panel (FF-2).** Client: both. Durations at 1 s, the window shown and a group roll open
(`/dw sim` and its dungeon run, or a real one) → the Rolls panel fades in beside the window. `/dw rolls` →
it fades out; `/dw rolls` twice quickly → the second reverses the fade-out and the panel stays. Its close
mark → it fades out. At 0 s, or the switch off → at once. Fail: a pop in or out, a second `/dw rolls` that
leaves the panel closed, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-7. The roll popup's side card and the stand-ins (FF-2).** Client: both. Durations at 1 s. Test mode
on → each simulated popup stand-in and its side card fade in; test mode off → both fade out. In a real
group roll → the side card beside Blizzard's popup fades in while Blizzard's popup itself appears at
once, and fades out after you roll (Blizzard's popup goes at once). At 0 s, or the switch off → at once.
Fail: Blizzard's popup fading, a card that pops, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-8. The library's windows follow the setting (FF-1, FF-2).** Client: both. Durations at 1 s.
`/dw debug` → the debug console fades in; its close → fades out. Its Copy → the copy window fades in and
out the same way. `/dw sim` → the Simulation step panel fades in; its close → fades out. Switch off →
each at once. Fail: any of them at the library's 0.2 s defaults whatever Drop Watcher says, or a Lua
error. Result: pass (owner-marked 2026-12-16)

**FADE-9. The combat ladder (FF-2).** Client: both. Durations at 1 s, `/dw set visibility outOfCombat` (show out of
combat only), the window open. Pull a training dummy →
the window goes, at once or in a quick fade (a fade-out under way finishes when combat starts), and no
Lua error or blocked-action message. Leave combat → the window fades back in by itself: your choice to
have it open was kept. Fail: the window stays closed after combat, a taint or blocked-action message,
or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-10. The folded window's mode word (FF-3).** Client: both. `/dw test on`, the window shown, full
layout. Expanded: the yellow test strip under the filter bar, no word after the title. Minimize → the
strip goes with the body and `TEST MODE` shows after the title, in the strip's amber (no longer red),
with the `n new` counter after it. Switch to compact → the word reads `TEST`, and the title and the
word center together. Expand → the word goes and the strip is back. `/dw test off`, `/dw sim start
raid 10`, minimize → `SIM` in cyan after the title; `/dw sim stop` → the word goes. Switch the skin in
Settings → Appearance with the window folded → the word recolors to the new skin's strip color, no
reload. Fail: the word shows while expanded, both a strip and the word at once, a red word, or a Lua
error. Result: pass (owner-marked 2026-12-16)

**FADE-11. The folded window's mode word is the title's size (R8-DW1).** Client: both. `/dw test on`, the
window shown, full layout, minimize → `TEST MODE` after the title is the same height and face as the
`Drop Watcher` title, never larger. Switch to compact → `TEST`, the same size, and the title, the word and
the `n new` counter fit between the bar's controls without overlapping them. Switch the skin to two
others in Settings → Appearance while folded → the word stays no larger than the title in each. Fail: the
word in a bigger font than the title, the word overlapping a title-bar control, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FADE-12. What test mode and a simulation open fades (TS2-2, TS2-3).** Client: both. Durations at 1 s, the window closed.
`/dw test` → the window fades in over about a second with the yellow TEST strip; `/dw test` → it fades
out and is gone. `/dw test` again, wait for the window, then `/dw test` twice quickly → the second turns
test mode back on before the window is gone, and it fades back in from where it was and stays, with the
strip. Test mode on, pull a training dummy → test mode ends and the window goes, at once or in a quick
fade, with no Lua error or blocked-action message. Fail: a window that pops in or out, a second
`/dw test` that leaves it closed or half faded, a window left on screen in combat, or a Lua error.
Simulation: durations at 1 s, test mode off, the window closed. `/dw sim start dungeon` → the window fades
in when the group forms, with the cyan SIM strip. During the session `/dw sim roll` → the stand-in popup
and its side card fade in, each with the cyan SIM strip (never the yellow TEST one); `/dw sim stop` →
they fade out and nothing is left on screen. Fail: a window, stand-in or card that pops in or out, a
TEST strip on a simulated roll, a stand-in or card left behind after the stop, or a Lua error. Result: pass (owner-marked 2026-12-17)

**FADE-13. Tool window scale (RV-DW, LibKa0s#167).** Client: both. Settings → General → Window → a fourth row,
**Tool window scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/dw debug`) → the console
grows around its own center. Open the copy window (the console's Copy), the performance panel (`/dw perf`),
the Simulation step panel (`/dw sim`) and the skin picker (`/dw skin`) → all are larger, and each opens where
it did before. The Drop Watcher window itself does not change size. Fold the console → its title bar stays
put. Set the row back to 1 → every open one returns to its size.
At scale 2, on the smallest screen you use, the console's title bar and close mark can still be reached. Drag
the console, `/reload`, open it → it is on screen. Fail: a window that jumps, one that opens somewhere else or
off screen, a close mark out of reach, or a Lua error. Result: pass (owner-marked 2026-12-29)

**FADE-14. A composed row's tooltip says its default (RV-DW, LibKa0s#168).** Client: both. Hover three rows the library
composes: Settings → General → Master controls → Master scale, Window → Layout → Tables → Font size, and
General → Window → Fade-in duration. Each tooltip gives the default once ("Default: 1.", "Default: 0." and
"Default: 0.2 seconds."), and before any "Needs ..." line. Fail: no default, the default twice, or a Lua
error. Result: pass (owner-marked 2026-12-29)

**FADE-15. Tool window scale names this addon's windows (R2-DW, LibKa0s#179).** Client: both. Settings → General →
Window → hover **Tool window scale** → "Scales this addon's debug console, copy, simulator, performance and skin
picker windows. Separate from Master scale.", then "Default: 1." Open each: `/dw debug`, the console's Copy,
`/dw sim`, `/dw perf` and `/dw skin`. Fail: an export or icon window named, one of the five missing, or a Lua
error. Result:

## Window titles

The owner's ruling of 2026-12-18 (Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`, WT-DW): a
window title bar reads the addon's name without the brand word. The brand stays where the addon is
listed beside other addons. Owed: WT-1.

**WT-1. Every title bar reads `Drop Watcher`.** Client: both. `/dw show` → the main window's title reads
`Drop Watcher`, with no `Ka0s`; switch to the compact layout → the same `Drop Watcher`. `/dw sim panel` →
the step panel reads `Drop Watcher - SIM`. `/dw debug` → the console reads `Drop Watcher — Debug`.
`/dw perf start`, then `/dw perf cancel` → the panel reads `Drop Watcher — Perf Run`. Then the brand's
places: Settings → AddOns, Options → Keybindings, the minimap button's tooltip and `/dw diagnostics`'s
markers still read `Ka0s Drop Watcher`. Fail: `Ka0s` in any title bar, or the brand gone from a listed
place. Result: pass (owner-marked 2026-12-19)


## LibKa0s v1.138.0 re-vendor

The re-vendor of LibKa0s v1.138.0 (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`,
IR-RV-DropWatcher). From this tag the library bounds a skinned title bar's title itself, laying it
again on a skin switch and whenever the bar is resized, and the window's fold re-lays the title
beside the folded mode word. The window keeps placing its own title (RX-30, the compact word shift).
Owed: RV138-1, RV138-2.

**RV138-1. The title stays where the window puts it through a skin switch and a resize.** Client: both.
`/dw show`. In the Skin tab pick a skin whose title aligns RIGHT, then one that aligns LEFT, then
Ka0s Default (centered). After each, the title stands clear of the right-hand marks and the lock (and
of the restriction badge in combat). Drag the window's grip narrower and wider after each pick: the
title does not jump to another place or run under the marks. Fail: a title under the close,
minimize, layout or lock mark, or one that moves on a resize and stays there until the next repaint.
Result: owner reported pass (2026-12-25)

**RV138-2. Compact and minimized in test mode, TEST sits beside the title, the two centered together.**
Client: both. `/dw test`, switch to the compact layout, minimize the window. The title shifts left so
the title and `TEST` center on the bar together, with `TEST` just after the title. Expand: `TEST` goes,
the title centers alone. Repeat with `/dw sim start`: the sim strip marks it and the title stays centered
alone. Fail: the title centered alone with `TEST` pushed right of center, or `TEST` over the marks.
Result: owner reported pass (2026-12-25)

## LibKa0s v1.143.0 re-vendor

From this tag the library draws the Insights cards as the figure box (the owner's ruling of 2026-12-26).
Owed: RV143-1.

**RV143-1. The Insights cards look like the Farm Session boxes.** Client: both. `/dw test`, the Insights
tab, Loot History's Farm Session panel open beside it. Every card has its small gray label on top and
its larger white figure under it, centered, on the same card; a figure with a color of its own keeps it;
the cards are the size they were. Switch skins → they follow with no reload. Fail: a gold figure, a
figure over its label, the two overlapping, or a card that keeps the old skin.
Result:

## LibKa0s v1.145.0 re-vendor

From this tag a chart's name and number columns are as wide as their longest text. Owed: RV145-1.

**RV145-1. The Insights bars reach close to their names and numbers.** Client: both. `/dw test`, the
Insights tab. In every section the bars start a small gap after the longest name and end a small gap before
the numbers, and all bars of a section start and end level; a legend stands under its section's bars. Change
the skin and the window's scale → the same. Fail: a wide empty strip beside the numbers, text over a bar, or
a name newly cut with "…".
Result:

## Icon crop and the virtual band (IR-R-DropWatcher)

The rollout of LibKa0s v1.138.0 (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`,
IR-R-DropWatcher). Game icon art (an item's icon) is drawn cropped through the library, 0.08 a side
at the least (skinning-§11; the owner's R10 and R11 of 2026-12-21): Window › Icons' zoom keeps its
0.10 default, its slider now starts at 0.08, and a value saved under 0.08 draws at 0.08. A Ka0s glyph
(the question mark an item with no icon shows) and the stock paper-doll slot pictures are drawn whole.
The Drops and History tables and both compact views draw their visible rows through the library's
`W.VirtualBand` (LibKa0s#162), which replaced this addon's own band, `modules/WindowSpan.lua`.
Owed: IR138-1 to IR138-7.

**IR138-1. Every item icon is cropped, the Rolls panel's header icon too.** Client: both. `/dw test`,
expand a row, switch to the compact layout and back, open History and a kept entry, let a toast show,
and open the Rolls panel on a roll (`/dw sim start` plays one). Each item icon (the Drops row, its Me and
Them icons, the detail card's header and Replaces rows, a compact card, History, the toast, the Offer
panel) shows no dark bevel at its edge, cropped as before at the 0.10 default. The Rolls panel's
block header icon, drawn whole until now, is cropped too (about 8% a side). Fail: a bevel left on any
item icon, or the Rolls header icon drawn whole.
Result: owner reported pass (2026-12-25)

**IR138-2. The Icon zoom slider starts at 0.08, and a lower saved value draws at it.** Client: both.
Settings › Window › Icons › Icon zoom: the slider's left end reads 0.08 and its right end 0.25. Drag
it to 0.08, then 0.20: every item icon on screen follows at once. Tooltip: "Crop each item icon's
edges: 0.08 trims the dark edge baked into most item icons, 0.25 crops a quarter off each side." On a
profile saved at a zoom under 0.08 (an old profile, or `icons.zoom` set to 0 in the SavedVariables file
with the game closed), every item icon still draws cropped 0.08, and the slider shows its left end. Fail: an item icon drawn whole, or the stored 0 changed in the
SavedVariables without a write.
Result: owner reported pass (2026-12-25)

**IR138-3. Glyphs and slot pictures are drawn whole.** Client: both. An item the client has no icon
for shows the question-mark glyph (a fresh drop of an uncached item, for a moment): the glyph is
whole, its outer ring not clipped. Settings › Window › Layout › Cards: with nothing worn in the ring or
legs slot, the preview's sample items show the stock paper-doll slot picture whole, its frame not
cut. Fail: a glyph or a slot picture with its edge cut off.
Result: owner reported pass (2026-12-25)

**IR138-4. The band draws every row you scroll to, the open card under its row.** Client: both.
`/dw test` (or a long raid's drops), every group open. Scroll the Drops table from top to bottom and
back, fast with the wheel and by dragging the bar: no gap and no blank row appears, the stripes keep
alternating, and the bar's length matches the table. Open a row's detail card near the bottom and
scroll away and back: the card sits under its row, the rows under it are not covered, and their
stripes keep alternating past it. History: Expand all, then scroll the whole log the same way and open
an entry's card. Repeat both in the compact layout, then switch full ↔ compact while scrolled halfway:
the view keeps its scroll position across the switch. Fail: a blank row or gap, an overlap with the
card, a card away from its row, or the scroll position lost on the switch.
Result: owner reported pass (2026-12-25)

**IR138-5. Settings keep each page's content through every switch (LibKa0s#160).** Client: both.
Open Settings, visit General, Drops, Comparison, Messages, Window and Alerts, and a few tabs in each;
then switch the profile (Profiles), switch the skin, and come back to each page. Each page shows its
own rows, with the values in force, the first rows drawn at once and the rest following. Fail: a page
showing another page's rows, a stale value after the profile or skin switch, or a blank page.
Result: owner reported pass (2026-12-25)

**IR138-6. No title is clipped (LibKa0s#140).** Client: both. `/dw show`, drag the window to its
narrowest: the title stays centered while it fits, then slides left and ends in an ellipsis, never
running under the marks. Open the Rolls panel, the Offer panel, `/dw debug` and `/dw sim panel` and
check each title the same way. Fail: a title cut off mid-letter with no ellipsis, or under a mark.
Result: owner reported pass (2026-12-25)

**IR138-7. A resize drag keeps the compact title beside its mode word.** Client: both. `/dw test`,
switch to the compact layout and minimize the window, so TEST shows beside the title. Drag the resize
grip slowly narrower and wider without letting go: through the whole drag the title and TEST stay
centered together, TEST clear of the right-hand marks, with no jump when you release. Fail: the title
jumping to the bar's middle mid-drag, TEST running under the marks, or a snap on release.
Result: owner reported pass (2026-12-25)

## A loot with the window open (FU-DW-BAND)

The owner's Lua error of 2026-12-22 (Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, FU-DW-BAND):
`WidgetsVirtualBand.lua:272: attempt to perform arithmetic on field '?' (a nil value)` when the owner
looted a skinned item (a corpse's Skinning loot) with the window open. The band read the scroll
frame's height while laying out the new drop, the client fired the frame's size change inside that read, and the window's band watch redrew
the band before the new drop had a place. LibKa0s v1.139.0 (FU-LK-VB) makes a redraw inside the band's
own pass wait for it; `tests/test_window_band.lua` guards the window's side. Owed: FU-BAND-1.

**FU-BAND-1. Looting with the window open raises no error and draws the new drop.** Client: both.
`/dw show` and switch to the compact layout. Skin a beast's corpse and loot what it gives (the
owner's case), then loot any other item; do both again in the full layout, and once more with the
window resized just before the loot. Each time the new drop appears at once, no card or row overlaps
another, and no Lua error shows (BugSack or the
default error frame). Fail: the `WidgetsVirtualBand.lua` error, or the new drop missing or drawn over
another until the next scroll.
Result: owner reported pass (2026-12-25)

## Load-time indexing notice (LN-AD-DropWatcher)

The owner's request of 2026-12-23 (Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`): whatever
indexing runs at load prints one end line in chat, with the time it took (no start line since LibKa0s
v1.140.1). Drop Watcher's one
load-time indexing is the reload's feed restore (`modules/FeedRestore.lua`), announced as `drop feed`
through LibKa0s v1.140.1's announcer; the switch is General → Master controls → **Announce load-time indexing in
chat** (`announce.indexing`, on). `tests/test_load_notices.lua` guards the headless side. Owed: LN-DW-1.

**LN-DW-1. A reload announces the feed restore once, and the switch silences it.** Client: both.
/reload with the setting on: one 'Indexing done: ...' line with its time in chat, under this addon prefix,
and no 'Indexing: ...' line; setting off: no lines. (Have a few drops in the Drops tab this session
before the /reload, so the restore has work; `[DW]` is the prefix, and `drop feed` the job's name.)
Fail: no line, an 'Indexing: ...' start line, more than one 'Indexing done' line from `[DW]`, a line under another prefix, or any line
with the setting off.
Result: owner reported pass (2026-12-25)

## Pending sign-off

On 2026-10-23 the owner reported every check in this file then written passed in the client, SIM-17
(DW-01) and FEED-102 (DW-10) included, and each one's `Result:` line records it. On 2026-10-24 the
owner reported every check of the keybindings, settings layout and frame layering run passed
(KEYBIND-1..3, LAYER-1..4 and LAYOUT-1..4, the one key button rewrite DW-RV3 included), and each
one's `Result:` line records it.

On 2026-10-30 the owner reported that FEED-103 (feedback-25, 2026-10-25: the compact cards' Trade on
line 3 and You and Them on line 4 on both tabs, History's outcome and time at the right of lines 2 and
3) and the LibKa0s-Toast-1.0 checks (2026-10-28): INSTALL-6 (AT-A1), TOAST-7 and DEGRADED-3 (AT-A2)
passed, and each one's `Result:` line records it.

On 2026-10-30 the owner reported that every check of the skinning rollout (2026-10-29, LibKa0s
v1.80.0; Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`) and the skin library follow-ups
(2026-10-30, LibKa0s v1.81.0; Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, DW-RV
to DW-02) passed: SKIN-1..24, SKIN-1 on v1.81.0 and the changed expectations of SKIN-11, SKIN-12,
SKIN-16 and SKIN-19 included, and the Window › Icons amendment (DW-03) beside ICON-1. Each one's
`Result:` line records it as passed in the client, 2026-10-30 (the owner). SKIN-2 and SKIN-3 recorded
the visible changes under Ka0s Default the owner's rulings brought (Oxanium, the title band, the scroll
bars, the icon border's one-time reset); SKIN-2 also asked whether the title band stays (DropWatcher
D3). No pixel of an item's quality color moved under Ka0s Default (its `q.*` tokens are now the
client's own), and Drop Watcher never asked for the retired stock look, so no stock-look row moved.

Reopened by LibKa0s v1.83.0 (DW-F01, 2026-10-31): SKIN-4 and SKIN-16 (the row reads *Skin's default*)
and SKIN-15 (the faces); their earlier passes are in git history.

On 2026-10-31 the owner reported that every check of the skin fonts and feedback run (2026-10-30,
LibKa0s v1.82.0; Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`) and the font pickers
and skin faces run (2026-10-31, LibKa0s v1.83.0; Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`) passed: SKIN-25..33, SIT-6, SIT-7, GLOW-12, GLOW-13,
TOAST-8 and ASK-13, plus the three reopened above. Each one's `Result:` line records it.

Owed by the findings remediation (2026-10-31; Ka0sAddonsCommonTasks
`docs/2026-10-31-FINDINGS_REMEDIATION/`): SKIN-34..36, SIM-18, PANEL-9 and PANEL-10. Their `Result:` lines are empty
until the owner runs them; an agent never marks one passed.

Owed by the full skinning run (2026-11-01; Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`): SKIN-37..43, and SKIN-2, SKIN-14, SKIN-30 and GLOW-9, whose expected results moved and whose pass marks went with them. An agent never marks one passed.

Owed by the owner's third smoke round (2026-11-02; Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`, R3-FRIZ): SKIN-44, and SKIN-15 and SKIN-32, whose WoW Default face is now Ka0s Ubuntu and whose pass marks went with it.

Owed by the owner's fourth smoke round (2026-11-03; Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, R4-SEP): SKIN-46. An agent never marks one passed.

Owed by the owner's fifth smoke round (2026-11-03; Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`): SKIN-47 (R5-RV), SKIN-48 (R5-WIN), COMPACT-10 (R5-DD), SKIN-49 (R5-ICON). An agent never marks one passed.

Owed by the owner's sixth smoke round (2026-11-04; Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`): SKIN-50 (R6-RV), SKIN-51 (R6-PV), PANEL-11 (R6-RV2), SIM-19 (R6-SIM). An agent never marks one passed.

Owed by the owner's seventh smoke round (2026-11-04; Ka0sAddonsCommonTasks `docs/2026-11-04-SMOKE_ROUND7/`): SIM-20 (R7-SIM), and SIM-19, whose expected results moved with it. An agent never marks one passed. On 2026-11-04 the owner reported that every check of the round passed (R7-SMOKE); SIM-19 and SIM-20 record it on their `Result:` lines as `Passed (owner, 2026-11-04)`.

Owed by the issues #10-#14 run (2026-11-05; `docs/superpowers/plans/2026-11-05-issues-10-14.md`): COMBAT-4 (DW-I11), TOAST-9 (DW-T2), SLASH-9 (DW-CAT5), ITEM-6 and ITEM-7 (DW-CAT4), COLL-1..8 (DW-CAT1..DW-CAT6, issue #13), COLL-9 (DW-CAT7), SIM-21 (DW-CAT6), INSIGHT-1..8 (DW-N1..DW-N4, issue #12) and DEGRADED-4 (DW-N2, issue #12), and the checks it reopened, whose expected results moved and whose pass marks went with them: LAYOUT-1 (DW-CAT2, DW-CAT5), FEED-4 and FEED-19 (DW-CAT2), TOAST-6 (DW-T2) and SIM-15 (DW-CAT6). An agent never marks one passed. On 2026-11-05 the owner reported that every check the run owed passed, the reopened ones included; each one's `Result:` line records it as `Passed (owner, 2026-11-05)`.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: GLOW-9, SKIN-2, SKIN-30, SKIN-37, SKIN-39, SKIN-41, SKIN-42 and SKIN-43. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SKIN-14, SKIN-38 and SKIN-40.

Owed by TT-1 (2026-11-05: a tier token's slot read from its Use text and its name, the omni Curio by its name, no per-season id table): ITEM-6 and ITEM-7, whose expected results moved and whose pass marks went with them. An agent never marks one passed. On 2026-11-05 the owner, with no reliable way to stage these yet, asked for ITEM-6, ITEM-7, SKIN-3, SKIN-14, SKIN-15, SKIN-32, SKIN-38, SKIN-40 and SKIN-45 to be marked passed provisionally; each `Result:` line says so and points at issue #15, where they wait to be run.

Owed by the owner's 2026-11-24 feedback batch (FB-DW-01; Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`): FEED-113 and FEED-114, new. FEED-108 keeps its 2026-11-19 pass for what it checked then; its Rolls and Offer panel gears are retired by FEED-113. An agent never marks one passed.

Owed by round 2 of the owner's 2026-11-24 feedback batch (FB2-DW-01; Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, LibKa0s v1.113.0): STATE-12, SIM-25, SIM-26 and FEED-115, new. STATE-11 keeps its 2026-11-19 pass for the five protagonists; its names past them are retired by STATE-12. An agent never marks one passed.

On 2026-11-24 the owner reported that the checks owed from the LibKa0s #94, #97, #99, #100 run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, LibKa0s v1.108.0, SD-DW-94, SD-RV-DW and SD-SK-DW; run SKIN 11-20 of the owner's smoke sheet, a copy of `Ka0sPendingSmoke-2026-11-23.csv`) passed, recorded on the owner's word. Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-24)`: FEED-112, SKIN-53, SKIN-54, SKIN-55 and ROLLS-22.

Owed by the seeds and ForeverDB run (2026-11-25; Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`, SF-DW-01, LibKa0s v1.114.0): FOREVER-18, FOREVER-19 and FOREVER-20, new. An agent never marks one passed. On 2026-11-25 the owner reported that every check the run owed passed; each one's `Result:` line records it as `Passed (owner, 2026-11-25)`.

Owed by the Item Search split run (2026-11-27; DropWatcher#19, plan task D1): FOREVER-21, new. The ITEM-SEARCH checks went with Item Search; they live on as Ka0s Item Search's own smoke tests. An agent never marks one passed.

Owed by the LibKa0s v1.124.0 re-vendor run (2026-12-01; Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, RV124A-DW): FEED-116 and ICON-6, new. An agent never marks one passed.

Owed by the collection sweep (2026-12-08; Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`):
ASK-14 (DW-1), ASK-15 (DW-5), ASK-16 (DW-6), INSIGHT-9 (DW-4) and INSPECT-6 (DW-14), new; ASK-8 and ASK-7, whose
expected results ASK-15 and ASK-16 move; PANEL-12 (RV-DropWatcher, the LibKa0s v1.129.0 re-vendor's ISS-LK127
sites) and SIM-27 (the same re-vendor's Sim panel.onShown), new. An agent never marks one passed.

Owed by the test and sim mode re-look (2026-12-09; `docs/test-sim/2026-12-09/`): SIM-28 (TS-2), TOAST-10 (TS-1) and
STATE-13 (TS-3) and STATE-14 (TS-5), new; SIM-20
and SKIN-37, whose steps or expected results the pinned step panel moves and whose pass marks went with
them; SIM-27, amended the same way. An agent never marks one passed.

Owed by the LibKa0s v1.132.0 re-vendor (2026-12-13; `docs/revendor/2026-12-13-v1.132.0/`, RV-DW of
Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`): STATE-15 and SIM-29 (LibKa0s#138, the sample "you"), new.
An agent never marks one passed.

Owed by the LibKa0s v1.133.0 re-vendor and the minimize rollout (2026-12-14; `docs/revendor/2026-12-14-v1.133.0/`,
RV133-DW and MIN-DW of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`): DIAG-5,
FEED-117 and FEED-118, new; FEED-9 keeps its 2026-10-23 pass for what it checked then, its mark's faces
moved to FEED-117. An agent never marks one passed.

Owed by DW-9 (2026-12-14, issue #9; Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`): COMPACT-12 (the four
card styles) and COMPACT-13 (the settings page's live preview), new. An agent never marks one passed.

Owed by DW-23 (2026-12-14, issue #23; Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`): COMPACT-14 (the
compact view's fit to its drops), new. An agent never marks one passed.

Owed by the fade and folded-marker rollout (2026-12-15; `docs/revendor/2026-12-15-v1.134.0/`, FF-1 to FF-3 of
Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`): FADE-1..9 (FF-2) and FADE-10 (FF-3, the folded
mode word is the fold's marker), new. Results blank. An agent never marks one passed.

Owed by the owner's feedback round 8 (2026-12-15, R8-DW1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`): FADE-11 (the folded mode word in the title's size), new. Result blank.
An agent never marks one passed.

Owed by the figure boxes (2026-12-26, the owner's ruling): SKIN-56, new; SKIN-2, amended (the header's
chips), its Result cleared. Results blank. An agent never marks one passed.

Owed by the owner's feedback round 8b (2026-12-16, R8B-GRIP of Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`; `docs/revendor/2026-12-16-v1.135.0/`): STATE-16 (a locked window hides
its resize grip, through the library), new. Result blank. An agent never marks one passed.

Owed by the fit-ceiling fix (2026-12-15, owner report: the fit grew past the window's height): COMPACT-17, new;
COMPACT-14 and COMPACT-16, their 900 amended to the window's height. Results blank. An agent never marks one passed.

Owed by the test and sim mode re-look (2026-12-14; `docs/test-sim/2026-12-14/`): COMPACT-13, amended (TS-1: the
preview's looters are the library's sample people); its Result was blank and stays blank. COMPACT-15 (TS-2, with TS-4's levels and WoW Forever clause) SIT-10 (TS-3) and COMPACT-16 (TS-6) and FEED-119 (TS-8), new; SIT-9, amended (TS-3: a simulation's
join now reminds, marked `[sim]`), its Result blank as before. An agent never marks
one passed.

Owed by the test and sim mode re-look (2026-12-16; `docs/test-sim/2026-12-16/`): FADE-12 (TS2-2 and TS2-3, what
test mode and a simulation open fade in and out), new. Result blank. An agent never marks one passed.

Owed by the LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-DW of Ka0sAddonsCommonTasks
`docs/2026-12-28-ISSUE_BATCH/`): FADE-13 (Tool window scale) and FADE-14 (the default a composed row's tooltip
says), new. Results blank. An agent never marks one passed.

Owed by the LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-DW of Ka0sAddonsCommonTasks
`docs/2026-12-29-ISSUE_BATCH_2/`): FADE-15 (the windows Tool window scale's tooltip names) and COLL-13 (a tradeable
quest item locked to classes), new. Results blank. An agent never marks one passed.

Owed by the test and sim mode re-look (2026-12-30; `docs/test-sim/2026-12-30/`): STATE-13 and COLL-12 (TS-2),
INSIGHT-5 (TS-1, TS-3) and SIM-21 (TS-4), whose steps or expected results changed and whose pass marks went
with them. Results blank. An agent never marks one passed.

Owed by DW-28 (2026-12-29, issue #28; Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`): COLL-10, whose
`Kind: Reagent` tooltip line the addon now shows and whose pass mark went with it. Result blank. An agent never
marks one passed.

Owed by DW-26A and DW-26B (2026-12-28, issue #26; Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): COLL-11
and COLL-12, new; COLL-10, ROLLS-11 and STATE-13, whose steps or expected results name the new kind and whose
pass marks went with them. Results blank. An agent never marks one passed.

Owed by DW-169 (2026-12-28, LibKa0s#169; Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): INSIGHT-10, new;
INSIGHT-3, whose order of sections gains the heatmap and whose pass mark went with it. Results blank. An agent never marks one passed.

Owed by the debug coverage fixes (2026-12-31; `docs/debug-coverage/2026-12-30/`): DIAG-6, new.

Owed by the LibKa0s v1.151.0 re-vendor (2026-12-31; `docs/revendor/2026-12-31-v1.151.0/`): PANEL-14, new. PANEL-6
keeps its pass for the steps left in it. An agent never marks one passed.

Owed by the LibKa0s v1.130.0 re-vendor (2026-12-09; `docs/revendor/2026-12-09-v1.130.0/`): PANEL-13 (B1), new;
SIM-28 (B5), its expected results amended for the session pin, with SIM-20, SIM-27 and SKIN-37, whose step
notes it moves. An agent never marks one passed.

DW-15 pre-check (2026-12-14, issue #15; Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`). An agent read the checks the issue names against the round records in Ka0sAddonsCommonTasks. It recorded no pass and changed no `Result:` line; this paragraph says only where the owner already signed a check off in a round's own record, so the owner can confirm and fill the line in.

- Covered by a round's sign-off, row by row. COMPACT-10, SKIN-47, SKIN-48 and SKIN-49 are rows of `docs/2026-11-03-SMOKE_ROUND5/06_SMOKE_TESTS.md`, and its `checkpoints.tsv` row R5-SMOKE records "every round 5 check ... passed" (owner, 2026-11-03). SKIN-50, SKIN-51 and PANEL-11 are rows of `docs/2026-11-03-SMOKE_ROUND6/06_SMOKE_TESTS.md`, and round 7's `inputs/OWNER_FEEDBACK.md` reads "All other smoke tests from the last run pass" (owner, 2026-11-04); that feedback reopened the Sim mode box (SIM-19), not PANEL-11's layout. SKIN-46 is a row of `docs/2026-11-03-SMOKE_ROUND4/06_SMOKE_TESTS.md`, and that bundle's `checkpoints.tsv` row R4-SMOKE records "apart from the feedback, assume all smoke tests pass" (owner, 2026-11-03); round 5's feedback on DropWatcher touched its header shade and its icon edges (SKIN-47, SKIN-49), not SKIN-46's title rule.
- Covered by a run-level sign-off only. PANEL-9, PANEL-10, SIM-18, SKIN-34, SKIN-35 and SKIN-36 were owed by the findings remediation (`docs/2026-10-31-FINDINGS_REMEDIATION/`), which had no smoke sheet; its `checkpoints.tsv` row M3 (2026-11-01) reads "Owner smoke passed, including the pickers". That names PANEL-10's picker; the other five rest on the run-level statement alone.
- Not covered. SKIN-44 was a row of `docs/2026-11-02-SMOKE_ROUND3/06_SMOKE_TESTS.md`, and no record says the owner passed round 3's list (round 4's feedback lists failures and no blanket pass). It checks the upgrade from schema 11, which every live profile left long ago, so it cannot be staged in the client without hand-editing SavedVariables (a lower schema stamp and a stored `Ka0s Friz Quadrata TT`). `tests/test_database.lua` (step 12) covers the move headlessly. SKIN-3's first half is the same kind of check (step 10, covered by `tests/test_skin_hud.lua`); its second half (untick *Use the skin's border*, `/reload`, it stays unticked, your style comes back) can be run on a live profile.
- Stageable now, with `/dw test` and the Skin tab: SKIN-14, SKIN-15, SKIN-32, SKIN-38, SKIN-40 and SKIN-45, still marked provisional, and SKIN-3's second half. They go on the issue batch's smoke sheet (`06_SMOKE_TESTS.md`) by the owner's ruling. SKIN-14, SKIN-38 and SKIN-40 failed before R3-L3 and are the likeliest to fail again.
- ITEM-6 and ITEM-7 keep issue #15 open by the owner's ruling (2026-12-13): they need an omni Curio, and ITEM-7 a tier token, to run.

### Review 2026-10-14 (M24) sign-off

The review's in-client checks (`reviews/2026-10-14/03_SMOKE_TESTS.md`, a frozen bundle) live above
under these IDs, and this table is where their sign-off is recorded. The owner fills it; an agent
never marks a row passed. DW-P25 (the disabled-state suite), DW-P26 (TOC labels) and DW-P27 (the
documentation spill) change no code the client runs, and have no in-client check.

| Review ID | Check here | Tested? | Pass/Fail | Notes |
|---|---|---|---|---|
| C-01 | STATE-5 (its combat and zone half) | yes | pass (owner, 2026-10-23) | |
| C-02 (ANN-1, ANN-1b) | ASK-10, ASK-1 | yes | pass (owner, 2026-10-23) | |
| C-03 | ROSTER-3 | yes | pass (owner, 2026-10-23) | |
| C-04 | DIAG-4 | yes | pass (owner, 2026-10-23) | DW-P22 and DW-P24 landed; owed the owner's capture |
| C-05 | LOC-2 | yes | pass (owner, 2026-10-23) | |
| C-06 | COMPAT-4 | yes | pass (owner, 2026-10-23) | |
| C-07 | none | n/a | n/a | Comment only |
| C-08 | STATE-5, DIAG-2 | yes | pass (owner, 2026-10-23) | |
| U-1/U-2 re-vendor | INSTALL-4 | yes | pass (owner, 2026-10-23) | DW-P22 landed (`ff567d3`); owed the owner's client pass |
| DW-P21 (F11, F12) | PANEL-8, DEGRADED-2, TOAST-4 | yes | pass (owner, 2026-10-23) | |
| Regression | INSTALL-1..3, PROFILE-1, STATE-1, STATE-3, PANEL-3, SIM-1 | yes | pass (owner, 2026-10-23) | |
| Cross-addon | SLASH-7 | yes | pass (owner, 2026-10-23) | |

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)
