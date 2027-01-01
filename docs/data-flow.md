# Data flow — Ka0s Drop Watcher

## The loot pipeline (design spec §3)

```
 CHAT_MSG_LOOT ─┐                         ┌─> Window (Drops / History)
 ENCOUNTER_LOOT ├─> LootParser ─> LootFeed ┼─> DetailCard, OfferPanel, Toast
 LOOT_HISTORY  ─┘                     │    └─> History
   Situations ──gate──────────────────┤
   QualityGate ──gate─────────────────┼─> ItemFacts ─> Evaluate ─> verdicts (+ OffSpec.Attach)
                                      │     Roster ─┐      ▲
                                      │     Inspect ┴─> candidate gear/spec
                                      │     Gear (me) ┘
                                      ├─> TradeRules ─> trade estimate
                                      └─> TradeTimer (own bag items)
 Restrictions ──> Messaging queue ──> Compat.ChatSender (pcall)   TradeHelper ──> InitiateTrade
```

Beside the feed, the pending store (`modules/Pending.lua`) holds the drops seen but not yet
assigned: an open group-loot roll from the loot history, and on master loot an item at or above the
group's loot threshold awaiting the master looter (`modules/PendingML.lua`). A pending item has no
looter, so it never enters the feed; it hands over to it when the drop resolves (below, *Rolls and
master-loot pending*). The pipeline is the same on Retail and WoW Forever; where a stage differs per
client, its section says so, and `module-map.md` → Per-client features lists every difference.

Modules talk over the `NS.MSG` catalog in `core/Bus.lua`, one sender per message; the UI only
listens. Each stage is drawn in its own section below. The README's `## How the loot watching works`
is the same pipeline told for players.

## A setting changes

```
panel checkbox ─┐
/dw set|lock ───┼─> NS.SchemaRuntime.Set(path, v) ─> store ─> [Set] line ─> row.onChange ─> announce
launcher entry ─┘                                                   │                    │
                                                    Settings.REACTIONS[path]       panel refresh
                                                    (enabled → latch, visibility/scale/alpha/locked
                                                     → Window.ApplySettings)
```

## The window's show decision

`Window.UpdateVisibility` reads one ladder: stood down → hidden; `visibility` says no (never, or the
combat condition fails) → hidden; the player opened it → shown. Turning test mode on opens a closed
window and remembers that it did, and turning it off closes the window again only in that case, so
Close, Toggle and Escape always win over test mode. It runs on every open and close, on test mode,
on both combat edges (`PLAYER_REGEN_DISABLED` / `_ENABLED`, which pass the edge itself rather than
re-reading `UnitAffectingCombat`), on the stand-down and stand-up, and on a profile change. The
frame's `OnShow` and `OnHide`, by whatever path, tell each `Window.AddVisibilityListener` listener
(the trade timer, which paces its ticker by the window; compact mode's run override; and the compact
Filters menu, which closes with the window); the window calls no engine module.

Auto-close (rolls UX design §3.6, RX-10, `modules/WindowAutoClose.lua`) closes only a show an
auto-open made: the auto-open arms it after its `Window.Open`, and every `Window.Open` and
`Window.Close` disarms it first, so a manual show never closes by itself. Armed, one
`C_Timer.NewTimer` of `window.autoClose.seconds` runs; `DropAdded`, `PendingChanged` and the pointer
entering or leaving the frame or any frame under it start it over (so it closes a full count after
the pointer left, RX-12). At its end, the frame on screen, nothing in Rolling now a roll
(`Pending.All` of the shown feed; a master-loot item awaiting the master looter rolls nothing and
does not count, RX-12, nor does any roll while `rolls.show` is off and Rolling now lists none,
RX-20, nor a roll everyone passed or whose time ran out, lingering `P.LINGER` seconds, RX-29) and
the pointer elsewhere, it calls `Window.Close`; otherwise it starts over. A window the visibility
ladder hides (General visibility in or out of combat) keeps the player's open and is not closed: the
count stops while it is off screen (the ladder's hide, or a parent's, Alt-Z), and starts over when
the window shows (a visibility listener), so the auto-open is not lost to a long fight (RX-12,
RX-29). Escape or the close mark, a hide of the frame itself, disarms it at once (Window's onHide,
RX-29). A test drop's auto-open (test mode on) arms nothing: test mode's window stays until test
mode goes off (RX-29); test mode turned on over a live auto-open lets the count go when it runs out,
and the window stays open after. A drag, or a press on the frame or any frame under it (a tab, a
title bar button, a row: one-way `OnMouseDown` hooks, laid at the arm and after each repaint while
armed, and only on a frame that already takes the mouse, so a mouse-transparent cell, border or glow
stays transparent, RX-12; the walk keeps each frame's children and reads them again only when its
child count moved, RX-29), disarms it for that show, but a press on the read-only Rolls panel docked
beside it (its child: its close button, a raid header, a fold line) does not: under it the walk
hooks only the pointer, `AC.PointerOnly` (RX-20); with `window.autoClose.enabled` or `autoOpen` off
it lets go at its end. Combat does not matter: the close is a Hide of an owned, non-protected frame.

## What the window repaints on

```
RestrictionChanged(reason) ─> the badge (`Encounter · n queued`, hidden while reason is nil)
AskStateChanged ───────────> the badge's queued count (NS.Asks.Queued, read); shown: the active
                             tab's body (each row's Ask button)
SituationChanged(key) ─────> "This instance" starts now (Session.MarkSituation: a reload's first one in
                             the stored situation and instance gives back the stored start); footer,
                             Quality label
DropAdded(id) ─────────────> NS.LootFeed.Get(id) (read); a drop of the feed shown (live, or test
                             mode's while it is on):
                               ├─> hidden, in an auto-open situation: opens it (every drop, your
                               │   own included; no latch; DW-83, FB-12; never a restored drop),
                               │   on the Drops tab (an open window keeps its tab; feedback-20)
                               │   and, with auto-close on, arms its count (RX-10, below)
                               ├─> minimized: stays minimized, `n new` counts it (never a
                               │   restored drop)
                               └─> shown: tabs, filter bar, footer, active body
PendingChanged(id, cause) ─> shown: the same repaint; `open` or `popup` of a roll item holding your
                             roll popup (its rollID, RX-20; NS.Pending.Get(id): not
                             kind `ml`, which has no roll popup, nor `restored`, which Pending.Rebuild
                             opened at a login, a reload or the stand-up, never a zone change, RX-29)
                             of the feed shown, with `rolls.show`
                             on (off, Rolling now lists nothing and the roll opens nothing): the drop's
                             auto-open above, on Drops, arming auto-close, which then waits while the
                             roll runs (RX-16); a minimized window counts nothing until it is a drop
DropUpdated ───────────────> shown: the same repaint
GearChanged ───────────────> shown: the same repaint (the Me cells' gear, My eq until DW-F1; DW-83)
InspectDone ───────────────> shown: the footer's inspect freshness
TradeTimerTick ────────────> shown and expanded: the Drops tab's countdowns while it is active
                             (WindowGroup.TickCountdowns: the Trade window cells and the footer
                             summary's next expiry; the compact cards show none, feedback-10 §2), the Offer
                             panel while it
                             is open; nothing else
countdown ticker (1s) ─────> shown, expanded and Drops showing a live countdown
                             (WindowGroup.LiveCountdown, K.COUNTDOWN_TICK; feedback-5 §1): the same
                             countdowns alone; it stops when none is left
TradeTimerExpiring ────────> shown: the whole repaint
footer ticker (5s) ────────> shown and expanded: the status after the tab's words on the footer's left line
                             ("Last loot 12s ago"; WindowFooter.Refresh, RX-24), then what
                             TradeTimerTick repaints
filter bar / Sort ─────────> NS.WindowFilterBar.Set(tab, key, v) ─> the active tab's body
                             (Sort at the filter bar's right edge in the full layout, the
                             compact Filters menu's last row; RX-24)
Scan group ────────────────> NS.ScanGroup ─> NS.Inspect.Scan       (the host handler, not the engine;
                             the Drops footer's mark, in both layouts (the title bar's removed by
                             feedback-16; RX-24); feedback-7 §4)
Quality ───────────────────> NS.SetQualityMode ─> feed.quality.mode (the next drops)
resize (grip released) ────> the whole repaint (the table's columns take the new width); never
                             under the layout's least width, its default (full 1080, compact 400;
                             feedback-4 §4, recomputed by feedback-5 §4, feedback-6 §0-§1 and feedback-23); the search box, anchored 8px after Character and
                             8px before Sort at the bar's right edge, tracks it live (WindowFilterBar.SearchWidth)
lock (any route) ──────────> Window.ApplySettings: the grip's `grip:Sync()` (LibKa0s Core 22's
                             `isLocked`, R8B-GRIP) hides it locked and shows it unlocked, never
                             folded; the footer's corner follows the grip; then the repaint
minimize ──────────────────> the window's LibKa0s fold (MIN-DW): `window.minimized` written, the
                             body and the grip hidden, the stock mark's face turned; then its
                             onFold: the Offer panel and the Edit message box close; the anchor moves to
                             the top-left corner first, so the title bar stays where it is
a skin switch ─────────────> NS.Skin.OnLooksChanged, after the library repainted the frames it
                             recorded: core/SkinSetup.lua first refills C.TONE and re-runs
                             every NS.SkinPaint; then, each its own listener, the shown window's
                             whole repaint
                             (the rows' font size re-read, WindowRows.OnLooksChanged), the shown
                             toast's rows, every item icon (IconStyle.Refresh) and the Situations
                             table's held cells; no bus message
```

Every bus repaint above but InspectDone's and the countdowns' is batched: a message marks the window
and one repaint runs on the next frame (`C_Timer.NewTimer(0)`, a handle the stand-down cancels), so
a burst (test mode's placeholders, a Scan group's `DropUpdated` per drop) costs one pass. A player's
own click repaints at once.

The tab's body (DW-31, DW-33, DW-51) is handed `Window.TabContext(tab)`: its feed (`test` in test
mode), its filter state, the controls it honors, `matches(drop)` and `compare(a, b)`.

## The Drops table

```
Window.Refresh ─> the group body's refresh(pane, TabContext("group"))
  ├─> WindowGroup.Columns(profile.window.columns)                          (pure; the layout)
  ├─> WindowGroup.Layout(columns, the rows' width)                          (pure)
  ├─> WindowCells.Entries(NS.LootFeed.Groups(feed), NS.LootFeed.Get, ctx,   (pure: groups newest
  │                       NS.State.windowGroup)                              first, filtered, sorted)
  │     your own drops among the others (feedback-5 §2: feed.showOwn retired)
  │     each header: the shown drops, every drop of the group, and the hidden ones with
  │     the control that hid each (ctx.hiddenBy = WindowFilterBar.HiddenBy) ─> WindowCells.Header:
  │     `2 drops · 1 shown`, the tooltip naming each hidden drop and its filter (feedback-2 spec §0);
  │     a group the View hid whole keeps its header, `n drops · 0 shown`; one Search, Content or
  │     Character hid whole is left out, a group with no recorder too (WindowCells.KeepsHeader,
  │     feedback-12 spec §1); the header's chevron
  │     gold (the skin's text.heading, feedback-5 §0)
  ├─> NS.Pool.ReleaseAll(rows), ReleaseAll(headers) ─> Acquire in order (each row built once)
  ├─> each row, indented K.ROW_INDENT, its chevron first (WindowGroup.PaintChevron: down, up while
  │     its card is open, the dw.chevron token; feedback-5 §0), then the cells after WindowGroup.CHEVRON_LEAD:
  │     NS.WindowCells.Item / Ilvl / Slot / ArmorType / Looter (your own: the name in class color
  │       and ` [YOU]` in gold beside it, never cut; feedback-7 §2);
  │     Me: SideCells.Me(drop, your gear) ─> WindowCells.MyEq + WindowCells.Me merged (SideCells.Merge:
  │       `[icons] 292 ▲19`, the difference unsigned; feedback-6 §1, DW-F1; two worn items both
  │       read take a mark each, `[icons] 321 ▼10 / 308 ▲3`, SideCells.Parts: the verdict's on the
  │       item it was judged against, TipMarks.ItemArrow's on the other, feedback-21 H7; only when
  │       the kernel's `either` says the drop could take either, the baseline one of the two worn,
  │       and the pieces fit the cell (WindowGroup.DualFits), else the one mark: feedback-21 R5);
  │     Trade: WindowOwn.Trade (your own drop: MineCells.OwnTrade, `Yes`, the upgrade count in its
  │       tooltip; else WindowCells.Trade), No in C.TONE.red (feedback-7 §2); on another player's
  │       drop none of your specs can use (main cantUse, no off-spec part), Yes or Likely reads
  │       `Can't use` in C.TONE.redMuted, the trade rows kept (feedback-21);
  │     Them: WindowGroup.ThemCell ─> SideCells.Them (your own drop: MineCells.Details, `Upgrade for
  │       N` (feedback-7 §2), its tooltip a gear grid, a row per upgrade from MineCells.Candidates,
  │       ranked by gain (TipMarks.GearRows, feedback-7 §3), `Hidden` while unrevealed; else
  │       WindowCells.TheirEq + WindowCells.Them merged); each painted by paintSide and placed by
  │       WindowGroup.PlaceSide (icons, plain level, the glyph and difference in the verdict's tone);
  │     Trade window: MineCells.TradeWindow(drop, now, TradeTimer.WarnAt()) ─> the countdown over its
  │       bar (an estimate from drop.at for another player's drop), the row WindowRows.CountdownRowHeight
  │       tall while the column shows (feedback-5 §1);
  │     Actions: WindowGroup.Action (your own drop: WindowOwn.Offer ─> MineCells.OwnOffer, toned by
  │       WindowOwn.ToneStates' offer half, No action while WindowOwn.Alone (DW-07: no other player
  │       in your group, Roster.OtherPlayerPresent false); else WindowCells.Ask; no action: WindowCells.NoAction(reason),
  │       the gray `No action` with `ban`, state `none`, dimmed and not clickable, its reason in the
  │       tooltip, feedback-11 §1), the tone: WindowCells.ActionTone(state,
  │       kind) ─> WindowGroup.ToneButton (red your move, cyan for an Offer, yellow waiting, green
  │       Traded; feedback-4 §1, feedback-6 §2), its state's icon through Window.SetButtonMark
  │       (Ask `chat`, Offer `external-link`; feedback-7 §1, feedback-10 §1); the
  │       verdicts one tone each, the arrow first (WindowGroup.PlaceGlyph; §0);
  │     the item button, after ApplyRowIcon: Glow.Apply(button, drop) (the upgrade glow, below)
                  reads: NS.Gear.Snapshot().equipped (Me's gear; its icons show your inventory slot's
                  own tooltip), NS.TestMode.InspectOf(drop).gear (Them's gear: NS.Inspect.Get(looter guid),
                  else the read the drop was judged with, `drop.inspect`, once the broker has
                  forgotten a looter who left the group (feedback-21 H2; a later re-judge keeps it, R4), or a
                  sample's own entry),
                  NS.TestMode.AskState(drop, NS.Asks.StateOf("ask", …))
                  client: Compat.ItemIcon, Compat.ClassColor, ITEM_QUALITY_COLORS
  └─> DropsStrip.Paint(pane, ctx, compact) (feedback-5 §3): DropsStrip.Own(feed drops, ctx.matches)
        ─> MineCells.Summary(yours, now) ─> `2 tradeable · next expiry 0:08:41` (a collectible not
        counted, as Post leaves it out) into the pane's `foot` model (info, tip, controls) ─>
        WindowFooter.PaintTab(pane) ─> foot:SetLeft(LineText(info, status)) (the window footer's
        own left line, the status after the words, one line the library cuts; RX-24) and
        FooterRow.Bind(controls): the footer's marks, right to left from the grip's corner, the
        toggle, Scan group and Post my tradeables (only while one is tradeable and someone can read
        it), the same in both layouts; FooterRow.PaintFold(fold, pane.entries); the scroll frame's
        bottom kept over the footer

header click ──> WindowGroup.ToggleGroup ─> State.windowGroup.collapsed ─> repaint
Expand all / Collapse all ─> WindowGroup.FoldAll(pane.entries, collapse) ─> FooterRow.FoldAll:
                 every header with a shown drop ─> State.windowGroup.collapsed ─> repaint
                 (FooterRow.FoldState: `Expand all` while one is collapsed, `Collapse all` once
                 every one is open, off with none; feedback-15 §2)
Ask ───────────> WindowOwn.PressAction ─> NS.PressAsk(id) ─> NS.Asks.Press("ask", looter, id)
                 ─> AskStateChanged ─> repaint
Offer ─────────> WindowOwn.PressAction ─> OfferPanel.Toggle(id): the panel showing this drop closes,
                 else OfferPanel.Open(id) ─> WindowOwn.Reveal(id) (your own drop; feedback-21 H4)
Post my tradeables ─> NS.PostTradeables() ─> MineCells.PostLines(your tradeable links)
                 ─> NS.Asks.Request("announce", nil, "post:<n>:<i>", { text, pace = i > 1 }) per
                    line: the first sent now, the rest queued and sent one C.MESSAGE_FLUSH_INTERVAL
                    (1.5s) apart by the flush timer (DW-6); the first failure stops the post and is
                    one chat line, `Not announced: <why>` (or `Posted n of m lines; …`)
item button ───> hover: GameTooltip:SetHyperlink; shift-click: Compat.InsertChatLink;
                 ctrl-click: Compat.DressUpItem; a plain click expands the row
row hover ─────> a cell, button or header: Window.AttachTooltip (body) ─> GameTooltip:Show() ─>
                 RowTooltip.Place ─> LibKa0s-Tooltip PlaceBeside: TOPLEFT 2 px past the window group's
                 right edge, level with the row's top (else TOPRIGHT 2 px past its left edge); a
                 window row flush to the window itself unless that would overlap a docked panel
                 (RowTooltip.FlushOverlaps, AF-DW-TIP); the item button the same (AD-92-DW, LibKa0s#92);
                 a line given as `{ text, wrap = false }` is added unwrapped, so the
                 tooltip grows to fit it, and a verdict mark in a tooltip is a TipMarks texture, never
                 a font glyph (feedback-6 §3, DW-F3); every tooltip is its title, then one row per
                 fact, TipMarks.Row(label, value, tone) `• Label: value` (the bullet and label in
                 C.TONE.mutedGold since feedback-21 H3, a nil value drops the row), a gear grid
                 right under the title (feedback-21 H3), then at most a TipMarks.Hint, gray and
                 unbulleted (feedback-21); a `{ grid = rows }` line (TipMarks.Grid,
                 feedback-7 §3) ─> TipGrid.Begin, then TipGrid.Add reserves a blank line per row,
                 then after Show TipGrid.Paint draws the cells as columns on a pooled child of
                 GameTooltip (anchored through Compat.TooltipLeftLine; the arrow column the mono
                 glyph and the difference in the verdict tone), SetMinimumWidth for the widest row;
                 released on the next Begin, on hide and on OnTooltipCleared
NS.SetWindowMode ─> SchemaRuntime.Set("window.mode") ─> WindowCompact.OnModeChanged ─> Apply
row click ─────> WindowGroup.ToggleExpand(id) ─> State.windowGroup.expanded ─> repaint
no drop at all > the empty state (DropsStrip.BuildEmpty: `No drops yet` and its line, no button
                 since feedback-16)
```

In the compact layout (`WindowGroup.IsCompact()`, compact spec §2) the same refresh computes the
same entries and hands them over instead of drawing the table:

```
WindowGroup refresh ─> CompactGroup.Refresh(pane, entries, compact)   (the table's scroll hidden)
  ├─> CompactGroup.Metrics(WindowRows.FontSize(window.fontSize), CompactCards.Lines(window.cardStyle))
  │     (pure: line, card height, icon; the Card style's lines, DW-9; the Rolling now cards keep four)
  ├─> each card's model through CompactCards.Styled(card, window.cardStyle) (DW-9: the card itself in
  │     Detailed; Two lines, Three lines or Four lines, no numbers reshape it, the pieces left out folded
  │     into the kept pieces' tooltips), painted by the style's layout (CompactGroup.PlaceHalves)
  ├─> NS.Pool.ReleaseAll(cards), ReleaseAll(headers) ─> Acquire in order (each card built once)
  ├─> each header: WindowGroup.NewHeader, painted with CompactCards.Header (the short form)
  ├─> each card, indented K.ROW_INDENT, its chevron (WindowGroup.RowChevron) before the item button:
  │     CompactCards.Group(drop, { now, your gear, the looter's gear, WindowGroup.AskState,
  │     messages.transmogAsk, Compat.NormalizedRealm; your own drop: its WindowOwn.IsRevealed and
  │     offer tone }) ─> four lines of pieces (line 1: ilvl then item, then CompactCards.FreshMark's
  │     `(2m)` right after it or nothing, never `(…)` while Them reads `…` (feedback-11 §0), the name cut by WindowRows.MarkedWidth; line 2: looter · slot ·
  │     type, ` [YOU]` in gold after your own name, each piece cut at its cap (WindowRows.LineTwoWidths, the
  │     name first, the mark never: rolls UX §3.1), the Ask or Offer on the right of lines 2 and 3 (the gray
  │     `No action` with neither, feedback-11 §1), toned by WindowGroup.ToneButton as the
  │     row's; no trade window countdown, feedback-10 §2; line 3 the Trade cell, `Trade No Bonus
  │     roll`, its Yes, No or ? then its short reason in the muted gray (WindowCells.TradeText,
  │     feedback-22), beside the button and cut at its left edge (CompactGroup.TradeInset,
  │     feedback-25; feedback-11 §0); line 4, under the button to the card's right inset
  │     (feedback-25), SideCells' Me and Them without icons, `You 321 ▼10 / 308 ▲3  Them Upgrade for 2` (a mark per worn item on a
  │     two-item slot, feedback-21 H7; the one mark each when the two would push Them off the
  │     card, CompactGroup.HalvesFit, feedback-21 R5; a ring or trinket slot always both,
  │     a unique-equipped copy too, `315 ▲3 / 295 ▲23`, Evaluate's `either`, feedback-22; the main
  │     hand alone for a one-hander it alone can take, SideCells.JudgedItem); the labels gold, Them
  │     CompactGroup.PlaceThem's fixed gap after You (Them wrapped to line 4 before Trade from
  │     feedback-23 until feedback-25); feedback-6 §1, feedback-7 §2)
  └─> DropsStrip.Paint(pane, ctx, true): the summary shortened (DropsStrip.SummaryText) on the
        footer's left line, the same marks as the full layout (RX-24)
card click ────> WindowGroup.ToggleExpand(id) (the same state) ─> DetailCard.Paint(stacked card)
piece hover ───> Window.AttachTooltip (body) ─> RowTooltip.Place beside the window, level with the card
switch ────────> the scroll offset carried over (CompactGroup.CarryScroll)
```

## Test mode (design spec §11.6, ui spec §4)

```
Master controls checkbox ─┐
launcher menu entry ──────┼─> NS.SetTestMode(on) (refused stood down, in combat or while a simulation runs)
/dw test, Preview button ─┘     ├─> on:  TestMode.Populate()
                                │          ├─> LootFeed.Clear("test"); State.testHistory = an empty log
                                │          ├─> the Drops tab's View ─> All (the old value kept)
                                │          └─> SimPool.BuildInto(State.testPool, …)   (the journal at Mythic
                                │                Keystone, your own gear as the fallback; meanwhile the tab
                                │                says "Gathering real items for test mode.")
                                │                └─> ready ─> TestData.Placeholders(GetTime(), you, src)  (pure)
                                │                      ├─> LootFeed.AddTest(spec) each ─> the test feed ─> DropAdded
                                │                      └─> TestData.History(time(), you, src) ─> State.testHistory
                                │                            ─> HistoryChanged (History.Log() answers it while on)
                                ├─> off: TestMode.Clear() ─> the pool's timers canceled, LootFeed.Clear("test"),
                                │          State.testHistory = nil, the View put back
                                └─> Window.OnTestModeChanged ─> the TEST MODE title text and banner, the test feed drawn
PLAYER_REGEN_DISABLED ─> NS.SetTestMode(false) ─> "Test mode ended: you entered combat."
NS.StandDown ─> State.testMode = false; TestMode's stand-down row ─> TestMode.Clear()
Ask, Offer, Announce, Post my tradeables on a sample ─> NS.Asks ─> printed ("Test mode, not sent: …")
```

Test mode also puts one open sample roll in the pending store's own test store
(`TestData.PendingSamples` ─> `Pending.AddTest`, `State.pendingTest`; `Pending.ClearTest` on off), and
one History sample group's drop keeps a roll table (DW-FP17). **Rolling now follows the feed the
window shows**: `WindowPending.Items` reads `Pending.All(Window.FeedName())`, so while test mode
is on the section shows the test store alone, never a live roll beside the samples (even before the
first sample lands: a missing test store reads as empty), as the boss groups show the test feed
alone; off, it reads the live store again. Every repaint first asks `WindowPending.None`
(`rolls.show` off, or `Pending.Count` of that store at 0), so a window with nothing pending builds
no list and no feed-view table for the section (`tests/perf.lua`'s refresh pairs). A sample roll is never read
from the client, never ticked and never handed to the feed.

A placeholder is never judged, re-estimated or inspected: its verdicts, trade, inspect entry
(`testInspect`) and ask state (`testAsk`) are the data's. The ask state shows only while the
messaging edge holds none for it, so a click on Ask moves it like a live row's. Its off-spec part is
the data's too (feedback-19 spec §4): an off-spec sample carries `eval.offSpec` as the off-spec pass
shapes it, and its Me cell reads `testOffGear` (TestMode.GearOf), the item the off-spec verdict was
judged against, in place of `testGear`. A sample's `testLeft` stands for a looter who has left the group: the detail card's Spec row then says `not in your group` (feedback-21 H2).

## The simulator (simulator spec §1, §2, §4, §5, §6)

```
NS.Sim:Start(opts) (LibKa0s-Sim-1.0) ─> refused (printed): an unknown scenario, already running,
                      then NS.SimHost.Refusal inside NS.SimSeam:Live (stood down, test mode,
                      combat, an instance, a real group)
                  └─> the session { sim = true, scenario, size, seed, … }; NS.Sim:IsActive() true
                  └─> prepare: NS.SimHost.Begin (the host fields) ─> NS.SimScenario.Prepare
every NS.Compat call ─> core/SimSetup.lua's seam (Sim:NewSeam) while active
                          ├─> a provider (the simulator's invented answer, else the live member)
                          └─> guarded: ChatSender prints "[sim] …"; inspect and trade calls do nothing
NS.Sim:Fire(event, …) ─> NS.DeliverEvent (core/DropWatcher.lua): every handler NS.FEATURE_EVENTS
                         declares for it, in row order, each under pcall (a raise is a SIM debug
                         line, never rethrown); an event in NS.rejectedEvents is skipped (answers 0)
NS.SimHost.SetRestriction(name, on) ─> answered active ─> Fire(ADDON_RESTRICTION_STATE_CHANGED, type, on)
NS.SimHost.SetLockdown(on) ─> InChatMessagingLockdown answered ─> NS.Restrictions.Refresh
DropAdded of a drop made while active (rec.sim) ─> History.Log() = the session log, never global.history
NS.Sim:Stop(reason) ─> its timers canceled ─> OnStopGuarded: NS.Asks.CancelQueued (seam still on)
                   ─> the seam off, NS.Sim:IsActive() false ─> OnStop, in order: SimEvents' step
                      ─> its restrictions lifted (event)
                   ─> its drops' automatic asks ─> LootFeed.RemoveWhere(sim, context reset)
                   ─> Inspect.Forget(its GUIDs) ─> Roster.Refresh ─> History.ReleaseLog
                   ─> TradeTimer.Scan ─> Situations.Refresh ─> the open window repainted
                   ─> the library's listeners told (the step panel) ─> its stop line
GROUP_ROSTER_UPDATE, PLAYER_ENTERING_WORLD, ZONE_CHANGED_NEW_AREA ─> OnSimWorldEvent (first)
                   ─> a real group or an instance ─> Stop("group" | "instance")
NS.StandDown ─> Sim's stand-down row (first) ─> Stop("standDown")
NS.SimPool.Build(opts, done) ─> the journal's frame shown? ─> look again every RETRY seconds
                            ─> ReadJournal: save the selection ─> the newest tier's dungeons or raids,
                               every difficulty of the side, under the class filter ─> restore it
                            ─> entries still loading ─> EJ_LOOT_DATA_RECIEVED (settled) ─> read again
                            ─> all loaded or TIMEOUT ─> the session's pool (journal), else own gear (fallback)
NS.SimRoster.Create(opts) ─> Members (pure, seeded) ─> Gear per member from the pool's gear entries,
                          each worn at a level inside the band above the content's (ContentLevel: the
                          pool's drops' median; the inspect answers it) ─> NS.SimHost.MarkGUID
                          ─> the session's members
NS.SimEvents.Join() ─> Fire(GROUP_ROSTER_UPDATE), Fire(PLAYER_ENTERING_WORLD) ─> the roster, the situation
                   and the inspect warm-up read the group and the place NS.SimWorld answers through
                   NS.Compat (core/CompatWorld.lua: the group, a unit, the instance, combat); the
                   simulated situation is tracked whatever its row says (Situations.IsTracking)
NS.SimEvents.Loot(n, who) ─> Plan (pure, seeded) ─> your own drop: NS.SimWorld.AddBagItem (its trade window)
                         ─> WriteLine from LOOT_ITEM* (Compat.GlobalString) ─> Fire(CHAT_MSG_LOOT, …)
                         ─> the real parser ─> the feed ─> BAG_UPDATE_DELAYED (your own) ─> the trade timer
the broker's NotifyInspect (guarded) ─> NS.SimWorld schedules INSPECT_READY(guid) after a seeded delay
                         ─> the broker reads the member's slots and spec (answered until ClearInspectPlayer)
NS.SimEvents.Pull() ─> Fire(ENCOUNTER_START) ─> Combat(true): PLAYER_REGEN_DISABLED + Combat restriction
                   ─> SetRestriction(Encounter, on) ─> an ask now is queued
NS.SimEvents.Kill() ─> Fire(ENCOUNTER_END, …, 1) ─> Combat(false) ─> SetRestriction(Encounter, off)
                   ─> RestrictionChanged (chat allowed) ─> the queue flushes, printed "[sim] …"
NS.SimEvents.RunStart() / RunEnd() ─> CHALLENGE_MODE_START / COMPLETED with the ChallengeMode restriction
NS.SimEvents.Trade(dropID) ─> NS.SimWorld.SetTrade ─> TRADE_SHOW, the item change, TRADE_ACCEPT_UPDATE,
                   TRADE_CLOSED, UI_INFO_MESSAGE ─> History settles received or tradedAway in the session log
/dw sim <verb> ─> NS.Sim:RunVerb (LibKa0s-Sim-1.0's grammar, then NS.SimVerbs.VERBS: pull, kill,
                   loot, drop, lockdown, trade, roll; else the usage) ─> no simulation running: "No simulation
                   is running: …" (but the bare form, status, start and panel)
/dw sim start <scenario> [size] ─> NS.Sim:Start (refusals, an unknown
                   scenario among them) ─> prepare: NS.SimScenario.Prepare ─> NS.SimPool.Build
                   ─> SimRoster.Create ─> SimEvents.Join ─> the window opens ─> ready()
                   (a ready from an earlier session is ignored, OWNER_SCOPE C.1); the typed start
                   (and the panel's Start, and Restart) arms the run (LibKa0s v1.76.0, DW-01): it is
                   playing from the start, and its first step plays on the frame after ready()
/dw sim step ─> NS.Sim:Step (LibKa0s-Sim-1.0's step machine; the steps are the scenario's pure
                   Timeline) ─> play: NS.SimScenario.Play ─> the next step's driver: RunStart, Pull,
                   SetLockdown(on), Kill, Loot(burst), SetLockdown(off), RunEnd (refused `building`
                   while the pool builds) ─> the library's chat line, the step named as the panel names it
                   (the descriptor's panel.stepLabel, SimPanel.StepLabel: `Kill: Warden Ashvane`), typed or played
the loot step and `/dw sim loot` ─> NS.SimReport.Loot: Mark (the feed's receipt sequence and merge
                   count) ─> SimEvents.Loot ─> Collect (the records made since: added, loading or
                   hidden by a gate) ─> kept on the step; Summarize (pure) ─> `Loot: 3 drops (1 hidden)`
                   in chat and on the panel row, TipLines (pure, { left, right } lines) ─> the
                   row's tooltip: each drop, its looter, Drops or the gate that hid it (feedback-3 §0);
                   each place honors the feed the window shows (SimReport.View = Window.FeedView:
                   not shown in test mode; §5); yours are on Drops like any other (feedback-5 §2);
                   a burst's line is one of the pool's extras about one time in eight (SimPool.Extras:
                   its mounts, pets, toys, recipes, cosmetics and tier tokens; issue #13)
/dw sim drop <kind> [player|me] ─> NS.SimReport.Drop: Mark ─> SimEvents.Drop ─> SimPool.KindDrops
                   (the pool's items of that kind, else the curated COLLECTIBLE_SAMPLES; none:
                   `noSample`) ─> one line through the same delivery ─> Collect ─> `Simulated drop: 1 drop.`
the armed run ─> a step, then one every stepDelay seconds (the descriptor's
                   SimScenario.StepDelay(): `sim.stepDelay`, 1 by default, read as each next step is
                   set) on the session's own timers (the stop ends it) ─> at the last step the
                   library's finished line (`… /dw sim stop ends it.`); `/dw sim step` (or a click on
                   a row) holds it first and leaves it paused
/dw sim run ─> NS.Sim:Run: the resume synonym, `The timeline is already playing.` while it plays;
                   it still plays a session started through the member (NS.SimScenario.Start)
/dw sim pause | resume | restart ─> NS.Sim:Pause (the pending tick canceled) | Resume (Run) | Restart
                   (Stop("restart"), `Simulation stopped to restart.`, then Start with the same
                   scenario, size and start options and a fresh seed)
the step panel (DW-04: LibKa0s-Sim-1.0's; `/dw sim` and `/dw sim panel` open it, NS.Sim:ShowPanel /
                   TogglePanel, and since Sim 5, LibKa0s v1.113.0, every successful start shows it) ─> its rows, states, run controls, picker and click-ahead are the
                   library's, every action the typed verb (NS.Sim:RunVerb) ─> it repaints on every move
                   of the timeline; what DropWatcher gives it is the descriptor's `panel`
                   (NS.SimPanel.FIELDS, modules/SimPanel.lua): the title, each step's name
                   (SimPanel.StepLabel: the boss, the loot count or where the drops went), each
                   step's tooltip (SimPanel.StepTip: what it injects, the loot report's lines), the
                   Start and Stop tooltips, the window to dock beside (anchorTo) and the done tick;
                   the scenarios' names are their defs' `label` ─> its position is session-only
                   (dragged: held for the session; Reset position: NS.Sim:ResetPanelPosition), and
                   nothing reaches SavedVariables; a pool that opens the window later re-places a
                   shown panel beside it (SimScenario's ready: NS.Sim:ShowPanel); standing down hides it
                   ─> its shown edge (the descriptor's panel.onShown, Sim minor 7, R7-SIM) and the
                   sim's listener re-read Master controls' Sim mode box (NS.IsSimMode: shown or running)
the SIM title text, the footer's "Simulating: …" and the `sim` diagnostics section read NS.SimHost.Status,
                   NS.SimRoster.Get, NS.SimPool.Status and NS.SimScenario.Status
```

The host-only members (the session log, the invented GUIDs, the simulated restrictions and
lockdown, the refusals, the automatic stop, the guarded answers' counts and the host half of the
status) live on `NS.SimHost`, never on `NS.Sim` (`modules/Sim.lua`).

The simulator never writes a verdict, a trade estimate or an inspect state: what it invents enters
at the client seam and through the event handlers, and the engine computes the rest. Test mode and
the simulator are exclusive: each refuses while the other is on.

## The detail card

```
the group body's refresh, the open row drawn ─> DetailCard.Paint(card, drop, width, now)
  ├─> DetailCells.Chips(drop)                                   (pure: the header's chips; Type is
  │                                                               WindowCells.ArmorType's, §3)
  ├─> DetailCells.ForYou(drop, Scoring.InUse(vcfg), classFile, your gear)   (pure)
  ├─> DetailCells.ForLooter(drop, TestMode.InspectOf(drop), Compat.SpecName(specID), now,
  │     WindowOwn.IsRevealed(id), looterLeft(drop))                 (pure; left: the looter is no
  │     longer in your group, the drop's own read kept and Spec reading `not in your group`, never
  │     `spec unknown`; a sample's own `testLeft`; feedback-21 H2)
  │     (two worn items both read: Item level is the cells' dual mark, `321 ▼10 / 300 ▲11`, its
  │      second part the row's `more`, SideCells.Parts; Replaces still the one taken off; H7)
  ├─> DetailCells.TradeBox(drop, the situation's label)         (pure)
  └─> DetailCells.Actions(drop, { NS.Asks.StateOf("ask", …), the inspect entry,
                                  NS.TradeHelper.CanTradeWith(looter) })                  (pure)
  (your own drop: Offer in place of Ask, toned as the row's, and the For the looter Them row
   `Upgrade for N` with the row's tooltip: MineCells.OwnOffer / Details; feedback-5 §2, feedback-6 §3,
   feedback-7 §2; no Looter row, the group being everyone but you; under Them a row per member it
   upgrades, MineCells.Upgrades, the name in class color, feedback-20; with no action the first action
   is the gray `No action` with its reason, WindowCells.NoAction, not a disabled Ask or Offer,
   feedback-11 §1, its tooltip shown while disabled: Window.AttachTooltip)

Ask ───────────> NS.PressAsk(id) ─> NS.Asks.Press ─> AskStateChanged ─> repaint
                 (messages.editFirst on, window shown, not queued: ─> DetailCard.OpenEditor(id, "ask"))
Edit message ──> DetailCard.OpenEditor(id) ─> NS.Asks.Preview("ask", looter, id) (nothing sent)
                   Send ─> NS.PressAsk(id, { text = edited }) ─> NS.Asks.Press
Link in chat ──> Compat.InsertChatLink(link)
Retry inspect ─> NS.RetryInspect(id) ─> NS.Inspect.Request(looter guid, PRIORITY.looter)
                   ─> InspectDone ─> LootFeed re-judges ─> DropUpdated ─> repaint
Trade ─────────> NS.TradeWithLooter(id) ─> NS.TradeHelper.Open(looter) (its guards; a refusal printed)
```

## Your own drops and the Offer panel

Your own drops are Drops rows like any other (above; feedback-5 §2, DW-E2): Trade's tooltip counts
their upgrades, Them reads `Upgrade for N` (feedback-6 §1, §3; feedback-7 §2), Actions is Offer (cyan
while your move, §2). What is theirs alone is the reveal
state and the Offer panel:

```
Offer (row, card, detail card) ─> WindowOwn.PressAction ─> OfferPanel.Toggle(id)
      ─> open on this drop: OfferPanel.Close() (feedback-21 H4); else OfferPanel.Open(id)
      (another drop's Offer switches the panel; `/dw offer` calls Open, never closes)
      ─> State.offerPanel.dropId, WindowOwn.Reveal(id) (State.windowOwn.revealed) ─> repaint
         (the count and Upgrade for N drawn from now on: the keep? rule, MineCells.OwnTrade / Details)
Window.Refresh ─> OfferPanel.Refresh() (open: its drop, else nothing)
  ├─> MineCells.DockSide(window left, right, panel width, screen width)   (pure)
  ├─> MineCells.PanelHeader(drop, now, warnAt), MineCells.Candidates(drop)   (pure)
  └─> each candidate (every second row the faint stripe, no class stripe; feedback-7 §0):
                      the name in class color (WindowGroup.ClassTone),
                      SideCells.Candidate(drop, entry, NS.Inspect.Get(guid), now) (Their eq in
                      the Them look, painted by WindowGroup.PaintSide; its tooltip the member's
                      gear grid and the verdict's explanation; feedback-7 §0, §3),
                      MineCells.OfferButton(NS.Asks.StateOf("offer", member, id)) (kind `offer`,
                      cyan while it reads Offer; Retry red; feedback-6 §2), toned by
                      MineCells.ToneState(NS.History.OutcomeOf(id), its state); a member it is
                      no upgrade or equal for, or a drop that cannot be traded: WindowCells.NoAction
                      (reason) through WindowOwn.SetButtonLook, the gray `No action` on the same
                      80px button (K.PANEL_BTN_W; feedback-11 §1);
      Announce to group: MineCells.AnnounceButton(NS.Asks.StateOf("announce", nil, id)) ─> the
                      footer's one mark (RX-24): its catalog art and tooltip by state, off once
                      sent or when the drop cannot be traded, and the state's word on the footer's
                      left line once it is not ready; the order note on its right line

panel Offer ───────> NS.PressOffer(id, member) ─> NS.Asks.Press("offer", member, id) ─> AskStateChanged
Announce to group ─> NS.PressAnnounce(id) ─> NS.Asks.Press("announce", nil, id) ─> AskStateChanged
close mark ────────> OfferPanel.Close() ─> State.offerPanel = nil

messages.editFirst on: panel Offer ─> DetailCard.OpenEditor(id, "offer", member), Announce to
group ─> DetailCard.OpenEditor(id, "announce"); the box's Send ─> NS.PressOffer(id, member,
{ text }) / NS.PressAnnounce(id, { text }) ─> NS.Asks.Press(…, { text })
```

The Offer panel docks beside the compact window by the same side rule:
`OfferPanel.Refresh` ─> compact: `MineCells.DockSide`, then top-aligned,
`OfferPanel.CompactHeight(window)`.

## Enable and disable

`enabled = false` → `Lifecycle:Set("disabled", true)` → `NS.StandDown`: feature events unregistered,
tracked bus registrations taken down, test mode ended, each module's teardown, window hidden. The
stand-up re-registers and re-applies the window from current settings. The perf harness's suspend
takes the same latch's `perf` hold.

```
a press or verb while the latch is down (Ask, Offer, Announce to group, Trade, Retry inspect,
Scan group / `/dw scan`, Post my tradeables, `/dw test`, `/dw sim start`)
  └─> NS.StoodDownRefusal()  (core/LifecycleSetup.lua, read before any other guard)
        ├─> `disabled` hold taken ─> SlashCommands:DisabledLine()  ("… is disabled — enable it with /dw enable")
        └─> `perf` hold alone     ─> "Not available during a performance capture."
      ─> NS.Print(line), alone (never inside `Not asked: …`); the Press* calls return
         ("refused", NS.StoodDownReason()) = `disabled` | `perf`; nothing sent, queued or inspected
```

## The situation

```
six events (PLAYER_ENTERING_WORLD, ZONE_CHANGED_NEW_AREA, CHALLENGE_MODE_START,
            CHALLENGE_MODE_COMPLETED, GROUP_ROSTER_UPDATE, PLAYER_DIFFICULTY_CHANGED)
  └─> DW.OnSituationEvent ─> Situations.Refresh
        ├─> ReadInputs: GetInstanceInfo, IsInInstance, C_ChallengeMode, IsInGroup / IsInRaid,
        │               GetDifficultyInfo (an unknown id reads as nil)
        ├─> Classify (pure) ─> key
        └─> key changed? ─> NS.State.situation ─> SituationChanged (key, previousKey)
```

`IsTracking`, `ShouldAutoOpen` and `QualityOverride` resolve the current key against
`profile.situations.<key>`, falling back to the spec defaults. The stand-down clears the key; the
stand-up re-reads the client and announces where the player is.

## The roster

```
GROUP_ROSTER_UPDATE ─> DW:OnSharedFeatureEvent (each handler under pcall; the first error is
  raised after the rest ran) ─> DW.OnSituationEvent (above), then
  └─> DW.OnRosterEvent ─> Roster.Refresh
        ├─> tokens: raid1..N, or player + party1..N-1, or player alone
        ├─> per token: UnitGUID (secret or missing: skipped), UnitCharacterName (secret or
        │              Unknown: no name; the whole name, no realm, on WoW Forever), UnitClass,
        │              UnitIsConnected; same-realm realm from Compat.NameRealm (nil on Forever)
        ├─> NS.State.roster = { byGUID, list }, each member's specID carried over
        └─> changed: the change sinks ─> GroupRoster.Grow
              └─> LootFeed.OpenGroup (the live group a drop now would join, if it exists)
                    ─> GroupRoster.Merge(its roster, GroupRoster.Current()) ─> grew:
                    History.GrowRoster (its History group, HistoryChanged) + Window.ScheduleRepaint

Roster.Resolve(GUID | "Name-Realm" | "Name", classFile?)
  ├─> GUID hit, else name (+ realm) match without case, realms normalized
  ├─> a tie: classFile narrows, then (bare name) the player's own realm
  └─> a miss: Refresh once, then try again; still none or still a tie: nil
```

The roster sends no message: a module that needs the fresh group declares `GROUP_ROSTER_UPDATE`
below `modules/Roster.lua` in the TOC and hears it after the roster's handler. The one exception is
the group's roster snapshot (feedback-2 spec §3): `modules/GroupRoster.lua` is told through
`Roster.AddChangeSink`, only when the re-read changed the group. Each feed group also takes the
members with every drop it receives (`GroupRoster.Note`, from the feed's add; a test drop takes its
spec's roster), so the snapshot grows with a mid-run joiner and never shrinks. The stand-down drops
the roster; the stand-up re-reads it.

## The item facts

The facts cache is the verdict engine's (LibKa0s-Verdict-1.0's `VerdictFacts.lua`), held by this
addon's one instance (`NS.VerdictEngine`, `core/VerdictSetup.lua`); `NS.ItemFacts` and `NS.ItemRead`
(`core/VerdictViews.lua`) are views onto it, and every `R.*` read below is the instance's own
(`v.R`, LibKa0s-Verdict-1.0's `lib.Reads`, resolved at each call; the host answers `PlayerRole` alone),
which the simulator's seam covers in place (`Sim:Cover`, `core/VerdictSetup.lua`, LibKa0s#111).

```
ItemFacts.Get(link) ─> v:Facts(link): the cache, else v:ReadFacts(link):
  R.GetItemInfo (nil: uncached) ─> name, base ilvl, equipLoc, classID, subClassID, bindType, setID
  ItemRead.QualityOf ─> quality + qualitySource (the client's for the link `item`, else its color `link`)
  ItemRead.EffectiveItemLevel ─> ilvl + ilvlSource (gear: `detailed`, else `base`;
                                 anything else: the detailed level all the same, else the base)
  R.GetItemUpgradeInfo ─> track (+ tier)
  R.GetItemStats + ItemPrimaryStats ─> stats (every primary stat, off the tooltip)
  R.GetItemSpecs ─> specs, specsClass (the class playing: the list covers it alone)
  R.GetItemUniqueness ─> unique           R.IsItemBindToAccount* ─> warbound
  R.ItemUseText (not gear only; TT-1) ─> useText, useSpellLoading (a use spell not loaded yet)
  R.ItemClassRestriction ─> classes; TierTokens.Listed / Users (IsCurio, UseNamesClass) ─> isTierToken, tokenUsers
  TierTokens.SlotOf (table, use (else R.TierTokenSlot), name, else any) ─> tokenSlot +
                    tokenSlotSource; a concrete slot becomes equipLoc
  R.PlayerHasTransmog ─> transmogKnown  (CanIMogIt when loaded, else C_TransmogCollection)
  Collectibles.Read ─> category, collect

ItemFacts.Request(link, cb) ─> v:Request: facts now ("ready"), else one shared load per link:
  R.LoadItem(id, retry) ─> retry reads again ───────> facts: every waiter called back
                                                  └─> still uncached: LoadItem again, up to 5,
                                                      then every waiter with nil
  cached facts waiting on a use spell (useSpellLoading, R.CanRequestSpellLoad):
    R.RequestSpellLoad(spellID) ─> C_Timer.After(SPELL_LOAD_WAIT 0.4 s) ─> the use text, token
    flag, slot and category read again (rereadToken); up to 5 tries, then the facts as read
```

`SPELL_TEXT_UPDATE` re-reads every cached item whose `useSpellLoading` is that spell (rereadToken).

`TRANSMOG_COLLECTION_UPDATED` (Retail) re-reads `transmogKnown` on the cached facts (from
`rawEquipLoc`), then arms the engine's collection re-read (`v:CollectionsChanged`, see the feed
below). `RereadCollections` runs `Collectibles.Read` again on every cached collectible, for that
re-read and for the feed's regen pass. Each event reaches the instance through its
`NS.FEATURE_EVENTS` row (`OnVerdictEvent`). The stand-down (the instance's `StandDown`) drops the
cache and the loads; a load that answers after it is ignored.

## The gear snapshot

The snapshot is the instance's too (LibKa0s-Verdict-1.0's `VerdictGear.lua`); `NS.Gear` is its view,
and `NS.State.gear` mirrors the last snapshot this addon saw, for the diagnostics.

```
PLAYER_EQUIPMENT_CHANGED ─┐
BAG_UPDATE_DELAYED ───────┼─> v:ScheduleGear ─> one 0.5 s timer (later events join it)
PLAYER_SPECIALIZATION_    │                          │
  CHANGED ("player") ─────┤                          v
an item load answering ───┘   v:RefreshGear ─> v:ReadGear:
                                UnitClass, R.PlayerSpecID ─> classFile, specID
                                ClassData ─> dualWield, titanGrip
                                every slot: R.InventoryItemLink ─> ItemFacts.Request
                                  ─> a copy at R.InventoryItemLevel (else the facts' ilvl)
                                bags 0-4: R.BagSlotCount / BagItemLink ─> ItemFacts.Request
                                  ─> kept when Evaluate.Equippability says "ok"
                                owned: each slot in id order takes the best unplaced item fitting it
                              ─> the snapshot; signature moved ─> host.onChange("gear")
                                 ─> State.gear (the mirror) ─> GearChanged
Gear.Candidate() ─> { classFile, specID, dualWield, titanGrip, gear, owned }   (Evaluate, for you)
Gear.Qualities() ─> { [slot] = quality | false }     (QualityGate ctx.gear; modules/GearQualities.lua)
```

A bag event is held while the host's `deferWhile` holds (Drop Watcher's is combat,
`NS.Restrictions.InCombat`, in `core/VerdictSetup.lua`), and the next `PLAYER_REGEN_ENABLED` rebuilds.

A link the client has not cached is requested and its slot left out (unknown, not empty); its
arrival arms the same timer. The instance stands up at OnEnable (`NS.VerdictEnable`) lazily
(`v:StandUp{ lazy = true }`, LibKa0s#108) and reads no gear then; the first ask through `NS.Gear`
reads it, quietly, so the first read a caller sees announces nothing and reflects the client at
that ask. A gear event before that ask rebuilds and announces as ever, and the ask keeps that
snapshot. The stand-down cancels the timer and drops the snapshot and the mirror; the stand-up rebuilds it and announces it.

## The loot parser

```
CHAT_MSG_LOOT (text, ..., guid) ─> LootParser.Parse   [Perf bucket `parse`]
  text secret ─> dropped, counted `secret`
  LOOT_ITEM* globals changed (rawequal against the strings the set was built from) ─> Rebuild
  first matching pattern, in order:
    CHANGED_OWN_ITEM, LOOT_ITEM_CREATED_SELF*, CREATED_ITEM* ─> rejected
    self:  bonus, pushed, loot (each *_MULTIPLE first) ─> looter = the player
    other: bonus, pushed, loot (each *_MULTIPLE first) ─> looter = Roster.Resolve(name),
                                                          else the name and the event's GUID
    no match, or a link that is not an item ─> ignored
  ─> { looterName, looterGUID, link, qty, kind, isSelf } ─> every sink (the feed), NS.RunIsolated:
     each isolated, the first raise re-raised once every sink ran (DW-2)
  ─> State.lootParser: hits, ignored, rejected, secret, the last loot seen
```

The counters are kept for the session, across a stand-down; the stand-down unregisters the event.

## Inspecting a member

```
Inspect.Request(guid, priority) ─> entry still good (fresh or cached, not stale, < 600s)? ─> answer it
  else queue it (looter 1 < offer 2 < warm-up 3, then arrival); a queued job may be raised
Pump (one timer; nothing in flight, not parked, 2.0s since the last NotifyInspect, inspect window shut)
  first job whose gates pass:
    no online unit for the GUID ──── 10s ─> failed (identity)
    CanInspect false or out of range ── 25s ─> outOfRange   (no attempt used)
  every link readable already ─> read now, `cached`            [Perf bucket `inspect.read`]
  else NotifyInspect(unit), 2.5s timeout ─> re-queue once, then failed (timeout)
INSPECT_READY(guid), the job's or any member's ─> 0.15s ─> read slots 1-17   [`inspect.read`]
  incomplete slot ─> retry 0.3s apart, three times, then keep it (reason incomplete)
  ─> entry { status fresh, gear (link + tooltip ilvl per slot), specID, gen+1 } ─> Roster.SetSpec
  ─> ClearInspectPlayer (ours only) ─> the items' facts loaded ─> InspectDone(guid)
NotifyInspect by anyone else (hook) ─> spacing reset; the job in flight re-queued, free
PLAYER_REGEN_DISABLED ─> parked (the job in flight ends or times out); ENABLED ─> resumes
UNIT_INVENTORY_CHANGED(group unit), 5s after the read ─> stale, re-queued as warm-up
GROUP_ROSTER_UPDATE, or PLAYER_ENTERING_WORLD inside an instance ─> 2s ─> Scan, when tracked and idle
Inspect.Candidate(guid) ─> { classFile (roster), specID, hand flags, gear (facts at the read level) }
```

The state is memory only (`State.inspect`) and is dropped by the stand-down, which also cancels
every timer and clears an inspect the broker started.

## The feed

```
CHAT_MSG_LOOT ─> LootParser sink ─> source `chat` (your own `pushed` lines skipped)
ENCOUNTER_LOOT_RECEIVED(encounterID, itemID, link, qty, name, classFile) ─> source `encounter`
LOOT_HISTORY_UPDATE_DROP(encounterID, lootListID) ─> Compat.LootHistoryDrop ─> a winner? once ─> `history`
LootFeed.Add(link, looter, opts) ─> source `manual` (skips the situation gate; opts.test skips every gate)
FeedRestore (after a reload) ─> LootFeed.Restore(r, adopt) ─> source `restore`: dated, placed and
  grouped as its History entry was; skips the situation gate and the filters, never merged (a later
  live line merges into it); adopt(id) = History.Adopt before its DropAdded (see The history)
  every payload secret-guarded; the looter resolved through the roster
LootFeed.Receive   [Perf bucket `feed.add`]
  same item id + same looter (GUID, else name without realm) within 120s, not yet from this source
    ─> merged: sources += source, a learned GUID asks for the inspect,
       the more complete link kept (FeedRecords.PreferredLink: more bonus ids and modifiers, chat's on
       a tie; ui spec §0): a shown drop re-reads its facts (LootFeed.Refresh), a loading one loads the
       new link, a hidden one runs the gates again ─> DropUpdated(id, "source")
  else a new drop, its group fixed now:
    keystone run (until 120s after CHALLENGE_MODE_COMPLETED) ─> the run's group
    else the encounter it names, else the encounter in progress or killed < 120s ago
    else the area's group (instance name or "Open world")
  Situations.IsTracking(situation)? no ─> hidden `notTracking` (nothing loaded, no inspect)
  ItemFacts.Request ─> loading? wait for the load, then go on
  FeedFilter.Filter (Never watch `blacklist` first, beating Always watch; then Always watch, passing
    with `forced`, kept as rec.forced, past everything after it; heirloom, no watched kind (unless
    rolled on, a roll table on the drop or Pending's gate, with the `other` catch-all on: RX-04), a
    kind turned off, minimum item level) ─> hidden with its reason
  Evaluate(facts, your candidate)                       [Perf bucket `evaluate`, within `feed.add`]   ─> drop.me
    (opts from LootFeed.VerdictConfig(); opts.scorer = Scoring.Scorer(vcfg): Pawn, your weights or
     none, read per judgment)
    a collectible (mount, pet, toy, recipe, cosmetic): Collectibles.Verdict(facts) instead ─> drop.me
      { verdict = newCollect | collected | collectUnknown | cantUse, collect = true }: feed-only
    a lockbox (`lockbox`), a bag, quiver or ammo pouch (`container`), a crafting reagent (`reagent`, DW-RG1),
    a quest item that does not bind (`questItem`, DW-26A) or an item of no kind: its kind word (RX-04, RX-15)
      { verdict = lockbox | container | reagent | questItem | item, collect = true, category }: feed-only, no gain
      (one of the 32 Darkmoon cards adds `word = darkmoonCard`, the word it reads as: DW-26B)
  QualityGate.Passes(quality, mode, { gear, baseline slot, your verdict })   [`quality.gate`, within `feed.add`]
    (the upgrade override lets `upgrade` and `newCollect` through below the threshold; an Always
    watch drop (`ctx.forced`) passes as `whitelisted`; the situation gate above still holds)
    ─> hidden `quality` (one FEED line with the reason, one QUAL line with the threshold), before any inspect
  someone else's drop: Inspect.Request(looter, looter priority)
      ─> Evaluate(facts, Inspect.Candidate(looter)) once read ─> drop.them
      ─> TradeRules.Estimate(bind facts + bonus roll, drop.them, situation rule) ─> drop.trade
  your own drop:  TradeRules.Estimate(…, drop.me) ─> drop.trade
      ─> every other member: Evaluate when their read exists, else checking / unavailable
         (their inspects asked for at offer priority while the trade is not `no`)
  a collectible, either side: no inspect, no Them, no candidates (none, also when the trade
      re-estimate moves your own off `no`); TradeRules.Estimate with ctx.collectible: the bind and rule
      answers kept, the looter's item-level check `unknown collectible`; someone else's collectible
      stays out of the trade sweep, your own stays in (the trade timer's exact read)
  ─> State.feed.live (200 drops, oldest out) ─> DropAdded(id)
InspectDone(guid) ─> that looter's drops and your drops' candidate re-judged ─> DropUpdated(id, "inspect")
GearChanged ─> you re-judged on every drop (and your drops' trade) ─> DropUpdated(id, "gear")
TradeTimerTick ─> LootFeed.ReadBagItems: each own drop the timer matched, read from its bag item
    (the bag item's link when more complete; ItemRead.ItemLevelAt / QualityAt, exact, laid over the
    cached facts as `current` / `location`) ─> re-judged ─> DropUpdated(id, "bag") when it moved
a scorer answering "pending" ─> one shared 1s timer, five tries per drop ─> DropUpdated(id, "score")
NEW_MOUNT_ADDED, NEW_PET_ADDED, NEW_TOY_ADDED, NEW_RECIPE_LEARNED, SKILL_LINES_CHANGED,
  TRANSMOG_COLLECTION_UPDATED (Retail; after the facts' own transmog re-read)
    ─> the engine's v:CollectionsChanged ─> its one 0.5s timer per burst
    ─> v:RereadCollections (the cache's one writer) ─> host.onChange("collection")
    ─> CollectFeed.OnCollectionsChanged: every live collectible (the full pass)
  PLAYER_REGEN_ENABLED, a live collectible at collectUnknown (OnCollectRegenEvent)
    ─> CollectFeed's own REREAD_DELAY 0.5s timer ─> ItemFacts.RereadCollections, for those alone
  either pass ─> each live collectible whose verdict moved: LootFeed.Refresh(rec, "collection")
       ─> re-judged ─> DropUpdated(id, "collection")
ENCOUNTER_START / ENCOUNTER_END, CHALLENGE_MODE_START / COMPLETED ─> the grouping context
```

A collectible is feed-only: no Ask (WindowCells' No action, `Messaging.AskTemplate` nil, so no
transmog ask for a cosmetic either), no toast and so no auto-ask (`Toast.Qualifies`: `collectible`),
no Offer panel (`OfferPanel.Open` nil; `/dw offer` says why), no Announce or Offer request
(`Asks.Request` refuses `collectible`, and since review 2026-11-28-2 F-004 so does `Asks.Preview`, the
Edit message box's; chat words it `Collectibles are judged for you alone.`, and a refusal with no words of
its own prints one localized line, its raw key to the debug log only), not in Post my tradeables (`FB.IsTradeableMine`), no Retry
inspect (the detail card's is grayed; `NS.RetryInspect` prints why), no glow (its verdict is never
`upgrade`). A tier token is gear and is not refused.

The stand-down unregisters the events and the bus receivers, cancels the score timer and the collection re-read, and drops the
dedupe window, the context and any drop still loading; the recorded drops are kept for the session.

## Your own drops' trade timer (design spec §7.4)

```
BAG_UPDATE_DELAYED / LOOT_CLOSED / DropAdded(id) for your own drop
  ─> TradeTimer.Schedule (one scan per 2s; the asks inside share it)
  ─> TradeTimer.Scan: your own live drops (never test drops)
      ─> each bag item matched to a drop: the exact link first, then its identity (item id and
         bonus ids: ItemRead.IdentityKey), then the item id; one item per drop
      ─> NS.Compat.TradeTimeRemaining(bag, slot): the TradeTimeRemaining line, or the
         BIND_TRADE_TIME_REMAINING sentence decoded with the duration globals
      ─> State.tradeTimer.timers[itemGUID] = { dropID, expiresAt | expired, warned }
      ─> an item that left the bags drops its entry
  ─> warn: remaining <= trade.warnAt (600s), once per item
         ─> TradeTimerExpiring(dropID, guid, remaining) and one chat line
  ─> TradeTimerTick
  ─> the shared ticker retuned: 1s while the window is shown, 60s while it is hidden, off with
     nothing live; each tick expires, warns and sends TradeTimerTick
Window OnShow / OnHide (NS.Window.AddVisibilityListener) ─> the ticker retuned
```

The stand-down cancels the ticker and the pending scan and keeps the entries (their warned flags
with them); the stand-up scans again.

The countdown and the warning are Retail's alone (`C.FEATURE.tradeTimer`): on WoW Forever the scan
still matches your drops to their bag items (for the exact level), every entry is permanent, nothing
warns, and the Drops table has no Trade window column (DW-FP11, DW-FP21).

## Rolls and master-loot pending (Forever port design §5, §6)

```
LOOT_HISTORY_UPDATE_ENCOUNTER(encounterID)
  ─> Compat.LootHistoryDropsFor ─> each open drop, keyed encounterID:dropKey (not held, not done)
      ─> ItemFacts ─> LootFeed.GateFor (the feed's pre-looter gates, design §11.1) ─> refused: done
      ─> Pending item { kind = "roll", state = open, facts, me, roll } ─> PendingChanged(id, "open")
LOOT_HISTORY_UPDATE_DROP(encounterID, dropKey) / the 1s ticker while any roll is open
  ─> Compat.LootHistoryRolls ─> a changed table ─> PendingChanged(id, "rolls")
  ─> a winner ─> LootFeed.OnLootHistoryDrop(…, roll, pendingKey) ─> the feed's history source
        (merged into a chat or encounter receipt that came first) ─> Pending.Close ─> PendingChanged(id, "closed")
  ─> everyone passed, or startTime + duration passed on Compat.LootHistoryNow with no winner
        ─> state allPassed | expired, LINGER (60s) on screen, then closed; nothing reaches the feed
START_LOOT_ROLL(rollID) ─> your popup claims the oldest unclaimed item of the same item ID (rollID)
  ─> an item already in the store ─> PendingChanged(id, "popup") (RX-20); a popup up first is
     claimed as its item enters, before its `open`
GearChanged, the score retry ─> me judged again ─> PendingChanged(id, "verdict")
LOOT_HISTORY_CLEAR_HISTORY ─> open items detached from their keys; PLAYER_ENTERING_WORLD and the
  stand-up rebuild the store from the client (a /reload mid-roll: one item, not two; each item a
  login, a reload (PLAYER_ENTERING_WORLD's isInitialLogin or isReloadingUi) or the stand-up opens is
  `restored`, so it opens no window, RX-16; one a zone change's loading screen hid is new and can,
  RX-29; a walk that raises still clears the rebuild flag and its error goes on to the dispatcher)

LOOT_READY / LOOT_OPENED, the method master loot and you not the master looter (Compat.LootMethod)
  ─> Compat.LootSlots ─> each slot at or above the threshold with a link and a source GUID
      ─> LootFeed.GateFor ─> Pending item { kind = "ml", key = sourceGUID:itemID, state = awaiting, ml }
  ─> the Ask master looter button ─> NS.PressAskML ─> NS.Asks (kind askML, the master looter's name)
        ─> sent ─> Pending.NoteAskedML
  ─> a chat or encounter receipt for the same item ID within 600s ─> Pending.ClaimML: the oldest
        awaiting item assigned, its askedML on the drop and in History ─> closed
  ─> expired: 900s, leaving the group or the instance, or you becoming the master looter
        ─> closed, an ask still queued for it canceled

PendingChanged ─> Window (the Drops tab's Rolling now section, WindowPending; a roll's `open` or `popup`
  auto-opens a closed window once the item holds your popup, RX-16, RX-20), RollPopup (the mark), RollsPanel (its blocks, RX-17)
```

The Rolling now section (`modules/WindowPending.lua`) draws every item of the store the window's
feed names (the live one, or test mode's), oldest first, above the boss groups in both layouts while
`rolls.show` is on; a roll row's time left and summary repaint each second on the window's countdown
ticker. An open roll's summary is `RollCells.CountLine`, an icon and a count per choice (Need,
Greed, Disenchant on Retail only, Pass, still to roll), and it hovers `RollCells.Tooltip`, every
roll by choice with your verdict at the foot; a ROLLS box draws the same count line beside a
resolved result (rolls UX RX-06). A won drop's roll table rides into the feed record as `roll` and,
while `rolls.keep` is on, into its History entry (`rolls`), which the detail card's and the History
card's ROLLS box draw. On Retail master loot is Guild Master Loot alone (design §11.2); the store is
the same on both clients.

## The roll popup mark (Forever port design §7)

```
RP.Install (OnEnable) ─> one owned side card per GroupLootFrame1..4, parented to UIParent, in the
  window's skin (NS.ApplySkin + S.Shell), headed `Drop Watcher` (S.TitleBar, HEADER_H 20, no
  control: AF-DW-ROLLHDR); Compat.HookRollPopup: HookScript OnShow / OnHide once
START_LOOT_ROLL(rollID) ─> Compat.LootRollInfo (link, bop) ─> LootFeed.JudgeMe ─> cache[rollID]
popup OnShow ─> Compat.RollPopupOpen (still shown, a plain rollID) ─> not disabled, rolls.popupMark
  on, not the gamepad UI ─> line 1: the verdict's mark, word and gain (Forever BoP: Need: upgrade,
  Greed / Pass: you can't use it; a non-gear item its kind); line 2: RollCells.CountLine over
  Pending.ForRoll(rollID)'s roll ─> placed: TOPLEFT on the popup's TOPRIGHT + 4, or, when
  Compat.RollPopupRight + 4 + the card's width is past UIParent's width, TOPRIGHT on its TOPLEFT - 4
card OnEnter ─> RollCells.Tooltip (every roll, the time left, your verdict), read on the hover
PendingChanged, GearChanged, the rolls.popupMark row, the stand-up ─> the shown cards repainted
CANCEL_LOOT_ROLL / popup OnHide ─> the card down, the cache entry dropped
a simulated START_LOOT_ROLL ─> the same card beside an owned stand-in of the popup's size, the
  first free of four (RP.StandIn(n)), each next one stacked above the last
every repaint in test mode ─> a stand-in (`Roll popup (test)`) and its card per sample roll
  (Pending.All("test"), keyed by its `test:<n>` id, read off the item, never the client); test mode
  off or ended by combat (Pending.ClearTest's PendingChanged) ─> they go (RX-22, part A ruling 11)
every repaint ─> each shown stand-in and its card carry the mode strip on their top edge, outside
  them (NS.MakeTestStrip's `target`, dock = "hud"): the test strip for a sample, the sim strip for a
  simulated roll; the next stand-in stacks the strip's height higher (RX-23, preview-mode)
```

## The Rolls panel (rolls panel design, RX-17 to RX-19)

```
PendingChanged ─> RollsPanel.Refresh ─> reconcile: WindowPending.Items() less kind `ml`
  a new id (not seen, not left) ─> a block, in start order; the close button's dismissal clears
  a block's item not open (allPassed, expired) ─> done; closed by the store (a won roll: Get nil,
    the block keeps the item table, its final roll) ─> done; still held but not listed ─> dropped
  done ─> stays (winner washed, result line) while any block still runs (RX-21)
  every block done ─> one rolls.panel.linger s countdown (0: at once); a new roll cancels it ─> every
    block leaves and the panel closes, unless the pointer is over the visible panel (held: the
    panel's OnLeave, or its OnHide, starts the count again, RX-28) ─> WindowAutoClose.Bump
paint: rolls.panel.enabled, the window shown and not minimized, not dismissed, a block or /dw rolls
  ─> test mode ─> the test strip under the title band; a simulation ─> the sim strip; the body moves
    down by the strip (RX-21)
  ─> raid mode? (RollsPanelRows.IsRaid on the larger of Compat.GroupSize and the most players on one
    block's roll: more than 5) ─> rolls.panel.foldInRaid ─> Pass and Waiting one line each
    (RollsPanelRows.Fold: the names in class color, [YOU] after yours), a click unfolds, a click on
    an unfolded group's row folds it again (RX-28)
  ─> every block open unless the player collapsed it (its header's click, Collapse all; a collapsed
    header reads the count line, or its result once over, dimmed)
  ─> the title bar's one toggle (RX-25): chevron-up, Collapse all, while any block is open; else
    chevron-down, Expand all ─> a click sets every block's collapsed and repaints
  ─> pooled headers and lines in the scroll body (RollsPanelRows.Block: Grouped rows, kept while the
    roll reads the same, alternately shaded, a number on Need / Greed / Disenchant; the result; no
    verdict line; title Rolls; 290 wide, 250 compact, scaled with window.fontSize; the bar past the
    window's height; the countdown bar the time left over the roll's own duration, RX-28)
  ─> docked flush right or left of the window (RollsPanelRows.Side, the screen's room) ─> a 1 s
    ticker while open
Window show / hide / move / resize / layout / minimize (visibility and geometry listeners) ─> paint
GROUP_ROSTER_UPDATE ─> OnRollsPanelRosterEvent ─> a shown panel repaints (raid mode at once, RX-28)
Window › Layout › Font size (window.fontSize's onChange) ─> RollsPanel.Refresh (its width, RX-28)
WindowAutoClose idle() ─> false while RollsPanel.HoldsWindow() (a block, not dismissed, RX-28)
test mode on ─> Pending.AddTest (the sample roll, nine players) ─> PendingChanged ─> a block (raid mode)
/dw sim raid ─> SimEvents.Raid ─> 6 simulated rolls of 40 players ─> PendingChanged ─> 6 blocks, raid mode
Sim:OnStop (and any reconcile with no simulation running) ─> every block that joined during the
  simulation leaves at once, open or finished, no linger (preview-mode: never unmarked; RX-21 review)
```

## Opening a trade (design spec §4)

```
a click (the detail card's Trade: NS.TradeWithLooter)
  ─> TradeHelper.Open(target)
      ─> the guards, in order: stoodDown, combat (Restrictions.CanTrade), noTarget
         (Roster.Resolve: a GUID, Name-Realm or Name), self, offline, range (Compat.InTradeRange)
      ─> Compat.InitiateTrade(member.unit)   (no API: noApi)
  <─ ok, or false and the reason; ReasonText(reason) is the button's tooltip
```

The give path that placed your drop in the trade (`TradeHelper.Give`, `NS.GiveDrop`, for the Offer
panel's Trade button) was retired with that button (feedback-7 spec §0).

Nothing is sent on the bus; the trade itself is the client's. Stood down, every call refuses with
`stoodDown`.

## The off-spec verdict (feedback-19)

```
Evaluate.run(facts, candidate, opts) ─> the main verdict (unchanged)
  └─> OffSpec.Attach(out, facts, candidate, opts, run)    only for cantUse with a spec-dependent
        │                                                 reason: primaryStat, specList, shield,
        │                                                 offhand, dualWield (never armorType,
        │                                                 weaponType or classRestricted)
        ├─> each other spec X of ClassData.CLASS_SPECS[class]: run(facts, derived candidate, opts)
        │     derived: X's dualWield and titanGrip, undesiredBySpec[X], the same sidegradeBand and
        │     heirloomProtect, no scorer, no compareOwned; gear = candidate.offSpecGear(X) (pcall)
        │       you:    Gear.OffSpecGear(X), the best item per slot X could equip, worn or in your bags
        │               (nil while any item still loads: X is skipped until the load's GearChanged)
        │       looter: Inspect's worn gear through OffSpec.WornGear (worn gear only)
        └─> the best of upgrade > sidegrade > downgrade (then the larger gain, an empty slot largest,
            then the lower spec id) ─> eval.offSpec = { specID, mainSpecID, verdict, ilvlDelta,
            trackDelta, baseline, baselineSlot, reasons }

readers: OffSpec.Of(eval) (cantUse with an off-spec upgrade, sidegrade or downgrade, else nil)
         OffSpec.EvalFor(eval) (that part, else eval: every gain reader, {mygain}, {gain}, the toast)
```

**The tones.** A main-spec verdict keeps its tone (upgrade green, sidegrade yellow, downgrade red,
can't use dim red `redMuted` since feedback-21). An off-spec verdict is drawn in `C.TONE.offspec` (cyan, apart from Offer's
`C.TONE.cyan`) for all three of its verdicts, with the spec's name after the difference:
WindowCells.Verdict ─> OffSpecCells.Verdict ─> SideCells.Merge, `291 ▲20 Holy`; the Me cell's gear
half is the item it was compared with (OffSpecCells.Eq), the looter's Them cell too (with the
inspect's age), the detail and History cards take the OFF-SPEC chip and a Spec row
(`Holy (off-spec): Protection can't use it`; the looter's side keyed `offSpec`, before their own
inspected spec row), and History keeps
`offSpec = { specID, mainSpecID, verdict, ilvlDelta }`.

**The ask precedence.** Main spec always comes first:

```
Messaging.AskTemplate(drop): main upgrade or sidegrade ─> ask
                             off-spec upgrade or sidegrade ─> askOffSpec
                             look not collected (messages.transmogAsk) ─> transmog
                             else nil (no Ask)      one ask per item per looter, kind `ask`
Toast.Qualifies(drop, minGain) ─> ok, why, offSpec   (the least gain on the off-spec difference)
AutoAsk: an off-spec ask is due AA.OFFSPEC_LAG (5s) after its main-spec time, and re-arms 5s on
         while any main-spec ask is still pending
MineCells.Candidates: upgrade 1, sidegrade 2, offSpecUpgrade 3, offSpecSidegrade 4, downgrade 5,
         cantUse and doesntWant 6, unknown 7, checking 8, unavailable 9
```

`Upgrade for N`, the Trade count, keep? and the trade estimate stay main-spec only.

## The upgrade glow (feedback-21)

```
a repaint of a surface ─> Glow.Apply(button, drop)
    the full table's Drops row (WindowGroup, after ApplyRowIcon), the compact card (CompactGroup),
    the detail card's header (DetailCard); never the toast (it only shows an upgrade, so a glow
    there says nothing, G9), History, the Offer panel or the Replaces rows
  ─> Glow.KindOf(drop): your own drop ─> nil; me.verdict upgrade ─> main;
       cantUse with OffSpec.Of(me).verdict upgrade ─> offSpec; else nil
  ─> glow.<kind>.enabled off ─> as nil
  ─> color: NS.ResolveColor(glow.<kind>.color, glow.<kind>.useClassColor): the player's class
       color with the swatch's alpha while it is on, else (or for a class with no color) the swatch
  ─> the same kind, settings generation and button width as last time ─> nothing (no library call)
  ─> else stop the old effect (key DropWatcherUpgrade), record button.glowKind, start
       LibCustomGlow-1.0's glow.<kind>.type at frame level 2 over the button (over the icon's
       border, IconStyle's child frame at 1; G11):
       pixel    PixelGlow_Start(button, color, lines, frequency, length or nil, thickness, x, y, border)
       autocast AutoCastGlow_Start(button, color, particles, frequency, scale, x, y)
       button   ButtonGlow_Start(button, color, frequency)
       proc     ProcGlow_Start(button, { color, startAnim, duration, xOffset, yOffset })
       (no library, headless or a LibStub miss: glowKind recorded, nothing drawn)
WindowGroup / CompactGroup repaint ─> Glow.StopFree(pool): the rows or cards left unused lose it
a glow.* row's write, a profile switch / copy / reset ─> Glow.Refresh(): the generation + 1,
    Window.Refresh ─> every glowing icon restarts once
```

## Every item icon's look (feedback-21 G11)

```
WindowGroup.ItemButton (any surface: the Drops rows and their Me and Them icons, the compact
    cards, the detail card's header and Replaces rows, the toast, History, the Offer panel)
  ─> IconStyle.Apply(button, nil): the button is remembered (a weak set), and styled
WindowGroup.SetItem(button, link) ─> IconStyle.Apply(button, link)
  ─> the settings generation and (Color by item quality on) the link as last time ─> nothing
  ─> else NS.CropIcon(art, z): z = NS.IconFloor(zoom) for game icon art (icons.zoom, 0.08 to 0.25,
       a stored value under 0.08 drawn at 0.08, skinning-§11), 0 for a Ka0s glyph (button.iconSrc)
       icons.borderShow off ─> the border frame (if any) hidden
       on ─> the BackdropTemplate child frame (made on first use, one level over the button)
             the style and size: icons.borderStyleFromSkin on (the default, DW-03) ─> the skin's
                 icon.borderStyle / icon.borderSize (NS.Skin.Resolve; Solid 1px in every skin; a
                 skin's "None" ─> no edge); off, or no string token (degraded) ─> the stored picks
             SetBackdrop{ edgeFile = LSM:Fetch("border", style), else WHITE8X8 for
                                     Solid (the default), else the tooltip's edge,
                          edgeSize = size physical pixels: Core.PixelSize(button, size),
                                     the pixel factor over the button's scale (R5-ICON) }
             SetBackdropBorderColor: NS.ResolveColor(icons.borderColor, icons.useClassColorBorder)
               (the player's class), or the skin's icon.outline (the toast's icon.border, a HUD
               icon; R5-ICON) while icons.borderColorFromSkin
               and no class color, else with icons.borderQuality the item's quality color
               (ItemRead.QualityOf ─> ITEM_QUALITY_COLORS, else the link's |cAARRGGBB), the
               swatch's alpha kept; no quality known ─> the swatch's mode
an icons.* row's write, a profile switch / copy / reset, a skin switch (NS.Skin.OnLooksChanged)
    ─> IconStyle.Refresh(): the generation + 1,
    every button remembered, pooled or not, re-applied for its b.link
```

Can't use reads `C.TONE.redMuted` (dim red) wherever a verdict is drawn, and Not wanted stays gray
(`bad`); Trade's `Can't use` (above, the Drops table) is the same dim red, and an off-spec use keeps
Trade's Yes or Likely in its green.

## Asking, offering and announcing (design spec §9.2-§9.3)

```
a click (row button, Offer panel, DW-33, or auto-ask's prompt, DW-54/DW-5)
  ─> Asks.Request(kind, target, dropID, opts)       Asks.Press: a queued ask is canceled instead
      ─> stoodDown: refused disabled
      ─> recipient: an announce is "group"; a test drop or test mode takes the name as given;
         else Roster.Resolve ─> notInGroup / self / offline, or the member's Name-Realm
      ─> tokens from the drop: item, ilvl, slot, track, gain (the looter's, or the candidate's
         for an offer), mygain (yours); into an empty slot a gain is the words `an empty-slot upgrade`;
         opts.ctx laid over them, opts.text replaces the template
      ─> a secret edited text or token value: refused secret (events-frames-taint-§11, DW-8)
      ─> Messaging.Request (pure): alreadyAsked / tooLong / badRequest, or queue, or send
         canSend = test or Restrictions.CanSendChat()
  queue ─> AskStateChanged(dropID, "queued", kind, target)
  send  ─> pcall(Compat.ChatSender(), text, "WHISPER", nil, Name-Realm)
           (announce: INSTANCE_CHAT, else RAID, else PARTY; a stored channel only while in that
            kind of group; else noChannel)
           test: NS.Print("Test mode, not sent: ...") instead
        ─> Messaging.MarkSent, "Whispered Name: [item]"      or Messaging.MarkFailed(reason)
        ─> AskStateChanged(dropID, "sent" | "failed", kind, target, reason)
        a press that failed prints `Not sent: <Asks.FailureText(reason)>` (DW-1): noChannel
        names the stored channel or says you are not in a group, noApi the client, any other
        reason (a raw Lua error) `The game refused the message.`; the Retry tooltip says the same

RestrictionChanged(reason, canSendChat = true) ─┐
ENCOUNTER_END ─> Restrictions.Refresh ──────────┼─> Asks.Flush(trigger)
CHALLENGE_MODE_COMPLETED ─> Restrictions.Refresh┘     Messaging.ShouldFlush ─> one ask now, then one
                                                      every 1.5s (C_Timer); stops while chat is
                                                      restricted again
GROUP_ROSTER_UPDATE (after the roster re-read) ─> Asks.OnRosterChanged
  ─> Messaging.CancelTarget for each member who left (and "group" once the announce has no channel)
  ─> AskStateChanged(dropID, "ready", kind, target, "left")
```

The stand-down cancels the flush timer and drops the queued asks; the sent registry is kept.

## The history

```
DropAdded(id) ─────────> History.OnDropAdded ─> Snapshot(rec, time()) ─> Record(global.history,
                          (live drops only)        group = feed group @ session; Trim: 50 a group,
                                                   CEILING 5,000 drops in all, the oldest first)
                          (the entry keeps the item kind, `category` (`watched` for an Always watch item
                           of no kind), and a tier token's `tokenSlot` and `tokenUsers`;
                           a collectible's `me` its collection verdict: `collect`, `category`,
                           `count`, `limit`, `reasonKey`)
PLAYER_ENTERING_WORLD ─> Session.OnEnteringWorld (before the situation's handler): isInitialLogin
                          ─> char.session.start = time(), cleared dropped; isReloadingUi ─> kept;
                          neither ─> nothing
                          (History.SessionStart reads it: the group keys' @<start>, This session)
first PLAYER_ENTERING_WORLD, isReloadingUi ─> FeedRestore.Run (after the situation's and the
                          retention's handlers): global.history's groups keyed @<start>, entries
                          seenBy you, not gone, not dated before char.session.cleared (the last
                          live LootFeed.Clear), oldest first, the newest 200 ─> each:
                          LootFeed.Restore(Receipt: GetTime() - (time() - at), the History group's
                          feed key, label, kind, situation, place, roster; looter's GUID from the
                          roster now) ─> History.Adopt(id, entry) ─> DropAdded: not recorded again
first PLAYER_ENTERING_WORLD, or the stand-up after a disabled start
                          ─> 5s (canceled by the stand-down) ─> HistoryRetention.LoginPrune:
                          groups whose newest entry is older than retentionDays ─> HistoryChanged
Keep history for row ─> HistoryRetention.OnChanged ─> deletes nothing: taken | deletes: StaticPopup
                          ─> Yes: PruneAll (account + shown session log) | No: the agreed value back
                          (HistoryRetention.Answer: only the latest pending choice; a later change
                          retires the open popup)
DropUpdated(id) ───────> History.OnDropUpdated ─> Refresh: verdicts, trade; `no expired` ─> expired
                          (beforeExpired kept); `yes` on the timer's read ─> back to beforeExpired
                          (HistoryChanged only when the entry changed)
AskStateChanged(sent) ─> History.OnAskState ───> asked (ask) / offered (offer, announce); askedAt /
                          offeredAt stamped once, HistoryChanged on a stamp even with no advance
TRADE_SHOW ─> partner, items ─> *_ITEM_CHANGED (re-read, accept off) ─> TRADE_ACCEPT_UPDATE(either
          side 1: the offer) ─> UI_INFO_MESSAGE "Trade complete." (before TRADE_CLOSED, or within
          5s after it) ─> MatchTrade(offer): got ─> received, gave ─> tradedAway (History.Settle:
          settledAt on both; on received `got`, the `me` verdict frozen, so equipping the item
          and the gear re-judge after it never rewrite the gain Insights reads)
          TRADE_CLOSED alone ─> nothing (a cancel or a failed trade)
row right-click ─> NS.ContextMenu (W.ContextMenu at the pointer; without the library
                 Compat.ContextMenu) ─> History.SetEntryDeclined
row (or compact card) click ─> WindowHistory.ToggleExpand(entry) ─> State.windowHistory.expanded
                 ─> repaint: HistoryCard.Paint(card, drop, width, WindowHistory.CardContext(drop))
                    under the row (feedback-15 §4; the snapshot only: HistoryCard.Model)
card Mark declined / Clear declined ─> History.SetEntryDeclined
card Show in Drops (History.DropOf(entry) finds it live) ─> WindowGroup.Reveal(id): its header
                 opened, its card expanded ─> Window.SelectTab("group")
Settings › Drops › Retention › Purge history… (under the storage readout, History's afterSubgroup; feedback-15 §3)
                 ─> History.AskClear ─> StaticPopup ─> Yes: History.Clear (Log(): the account's,
                                                   or test mode's / the simulation's session log)
Expand all / Collapse all ─> WindowHistory.FoldAll(pane.entries, collapse) ─> FooterRow.FoldAll
                 ─> State.windowHistory.collapsed ─> repaint (its own state, not the Drops tab's)
every change ─> HistoryChanged ─> WindowHistory ─> Window.ScheduleRepaint: one pass next frame,
                                   shared with DropUpdated's
                                   (the History tab; a received drop's Ask reads Traded)
```

The History tab's body reads `NS.History.Groups()` (oldest first) through the pure
`WindowHistory.Entries`, filtered by the tab's state with This instance and This session turned
into `time()` marks (`WindowHistory.Context`; the Drops tab turns the session start the other way,
into the client clock, `Session.StartClock`, DW-Q1); each entry is painted with the Drops table's
cell composers over a drop-shaped copy (`WindowHistory.AsDrop`); its Me and Them are the merged
cells' verdict part alone (`WindowHistory.MeCell` / `ThemCell` over `SideCells.Merge`, `▼4`), since
a kept entry holds no worn items (feedback-6 §1). In the compact layout the same
entries go to `CompactHistory.Refresh(pane, entries, compact)` (DW-C3): `CompactCards.History(drop,
{ time(), date, Compat.NormalizedRealm() })` per card through `CompactGroup`'s kit, headers by
`CompactCards.HistoryHeader`, a right-click on a card to `WindowHistory.OpenMenu`. A row's or a
card's click opens its entry's detail card under it (`HistoryCard`, DW-Q4), side by side in the
table and stacked in the compact layout; both layouts read the one open entry.

## The Insights tab (issue #12)

```
window repaint ─> Window.Refresh ─> WindowInsights refresh(pane): the cache key
    { H.Log() identity, H.Log().groups identity, revision, testMode, Sim:IsActive(), the filters'
      signature, R.Days(), today, width, compact }
    window hidden or minimized ─> nothing (the frame's OnShow ─> visibility listener ─> refresh)
    unchanged ──────────> nothing
    width or layout only ─> InsightsSections.Layout (no recompute)
    data or filters ─> InsightsFilters.Rows(H.Log().groups)   one row a drop, its facets read once
                     ─> Normalize(rows, State.insightsFilters, now, keep) ─> f', Options
                          (zero-count picks back to All, in ORDER; each dropdown's rows and counts)
                     ─> Filter(rows, f', now) ─> Period(rows, R.Days(), f'.date, now)
                     ─> InsightsStats.Compute(rows, period)   one pass: REDUCERS, then FINALIZERS
                          (rHeat counts each drop by weekday and local hour: stats.heat, DW-169)
                     ─> InsightsRows builders (cards, sections, PeriodText, the empty lines)
                     ─> InsightsSections.Layout ─> the Charts context (NS.Charts:New(content,
                          NS.ChartsHost())): cards, bars, stacked bars, list panels, range, strips,
                          and When items drop, a heatmap (IR.HeatGrid ─> ctx:renderHeatmap)
HistoryChanged ─> WindowInsights' receiver ─> revision + 1, then
                    on screen: (re)arm one C_Timer of C.INSIGHTS_SETTLE (1.5s, DW-4); while armed a
                      pass whose key moved only by the revision keeps the last pass; its end
                      ─> Window.ScheduleRepaint (one recompute per burst of recorded drops)
                    off screen: Window.ScheduleRepaint (the show's pass recomputes at once)
                  a hide and the stand-down drop the timer; a pick or Reset computes at once
dropdown pick ─> WindowInsights.SetFilter: State.insightsFilters[key] = v (keep = key) ─> Window.OnFilterChanged
Reset filters (the strip) ─> WindowInsights.ResetFilters: DEFAULTS ─> Window.OnFilterChanged
the skin's OnLooksChanged ─> ctx:Reskin ─> onReskin ─> WindowInsights.MarkLayout ─> recompute (the Quality rows' colors) and the rows bound again
```

`H.Log()` is whichever log is in force: the account's `global.history`, test mode's sample log
(`State.testHistory`, a persistent table whose `groups` `TestData.History` fills) or a running
simulation's session log (`SimHost.HistoryLog`). The cache key holds both the log's and its
`groups`' identities and the two mode flags, because turning test mode off sends no
`HistoryChanged`: the swap is seen through identity alone. Test mode's samples carry the stamps a
live entry does (`askedAt`, `offeredAt`, `settledAt`, `got`), one legacy received item, an expired
ask, a member who traded twice, every item kind and boss kills with upgrades, so every card and
section has rows; a simulated trade (`SimEvents.Trade`) settles the simulation's log through the
same `History.Settle`. The filters are session-only and survive a swap; Normalize corrects them
against the log in force. `Perf.Note` brackets `insights.compute` and `insights.layout` under
`Perf.on`; each recompute logs one `insights: n drops, m after filters` line under UI.

## The toast

The shell is LibKa0s-Toast-1.0 (`NS.NewToast`, `core/ToastSetup.lua`, since AT-A2): `shell:` below
is its instance; `modules/Toast.lua` is the builder, the trigger, the combat hold and the settings.

```
DropAdded(id) / DropUpdated(id) ─> Toast.Consider: toast.enabled? not toasted yet? not restored?
    ─> Qualifies(rec, toast.minGain): not yours, me = upgrade by >= minGain (or into an empty
       slot, whatever minGain), trade likely / yes
    ─> syncHold (combat without toast.inCombat: shell:Hold(true), the toast on screen kept up;
       otherwise a hold left: shell:Release); also the toast.inCombat row's reaction and the
       profile reload
    ─> shell:Show(id, { key = id, sticky = a test drop }) (newest 5 wait): shown at once while
       fewer than toast.stack (1 to 5, default 3; DW-T2, issue #14) are on screen and not held
    ─> its turn: the builder, next still wanted (in the feed, qualifying, not asked; else false and
       the shell tries the next) ─> on the frame the shell gives it (its pool: one per toast on
       screen, DropWatcherToast, DropWatcherToast2, ...), the rows made once (icon and Ask
       attached), f.dropId = id (that frame's Ask asks for it) ─> Compose(rec, your gear,
       their inspect gear) (the four rows' parts, feedback-9 spec §0) ─> paint: title; item
       (quality color) + item level; Looted by <looter> (class color) · You <glyph n> · Them
       <glyph n> (segments, mono glyphs, toned; on a two-item slot read in full the cells' dual
       mark, `321 ▼10 / 300 ▲11`, and the frame Toast.WidthFor(row 3) wide, never under WIDTH:
       feedback-21 H7);
       trade word (Trade tone) + short reason (muted, cut at the inset); tooltip = Trade cell's
       ─> the shell: sound? (toast.sound: toast.soundFile's file, else the epic loot kit, on
          toast.soundChannel), toast.opacity, toast.duration countdown (none when sticky), placed: the
          first (the head) at the saved point, each after it under the one before (toast.stackGrow
          down) or above it (up), a gap between (in test mode the gap grows by the strip's
          height: a test drop's toast carries the TEST strip on its top edge, dock = "hud", RX-23)
    ─> expired ─> the shell's re-flow (the rest close up on the head) and next (at the tail)
close mark / right-click anywhere on one (frame, icon, Ask) ─> the shell's dismiss of that toast
    (not asked, never toasts again) ─> re-flow and next
hover (a frame or its attached control) ─> pause that toast (seconds left kept)   leave ─> resume (at least 1s)
PLAYER_REGEN_DISABLED ─> shell:Hold: every toast on screen back to the queue's head, in order (full
    duration again)
PLAYER_REGEN_ENABLED ─> shell:Release (the stack fills again)
a frame's Ask ─> Toast.Ask(f.dropId) ─> NS.PressAsk(id), that frame's Ask repainted (a drop already
    gone: only its toast goes, Toast.Dismiss(id) = shell:Remove(id), nothing asked)
AskStateChanged / DropUpdated of a drop on screen ─> shell:FrameFor(id) ─> repaint its Ask
skin switch (NS.Skin.OnLooksChanged) ─> for each shell:Visible() id ─> repaint its frame
LootFeed.Clear / the cap's trim ─> removal sink ─> Toast.Prune: shell:Remove(id) for each waiting
    drop gone, then each drop on screen gone (the stats' visibleKeys) ─> re-flow and next
toast.stack / toast.stackGrow (the rows' reaction, Toast.ApplyStack) ─> shell:SetStack(n, grow): a
    smaller stack's tail back to the queue's head in order, a larger one filled, re-anchored
toast.enabled off (the row's reaction) / a profile with it off / the stand-down ─> shell:Clear: the
    toast goes, the queue empties, the hold is let go
drag (test mode only: the shell's draggable; on any toast, it moves the head and the rest follow)
    ─> setPosition ─> profile.toast.point (offsets x
    toast.scale: UIParent's units, the shape it always had)
Reset position ─> Toast.ResetPosition ─> shell:ResetPosition ─> setPosition(nil)
toast.opacity (the row's reaction, Toast.ApplyOpacity) ─> shell:SetAlpha, on every toast on screen
toast.scale (the row's reaction, Toast.ApplyScale) / each toast / profile reload
    ─> shell:Refresh: SetScale(toast.scale), then SetPoint(getPosition's offsets / toast.scale);
       it reads toast.stack and toast.stackGrow again too (a profile reload's incoming stack)
       (the anchor stays where it was put; toast.point is never rewritten)
```

## Auto-ask (design spec §9.4)

```
DropAdded(id) / DropUpdated(id) ─> AutoAsk.Consider: messages.autoAsk.enabled? not considered yet?
    ─> Toast.Qualifies(rec, autoAsk.minGain), the looter known, the ask still ready, not received,
       recorded after auto-ask was turned on, not restored after a reload ─> pending (one C_Timer each)
    ─> due = DueAt(drop, last ENCOUNTER_END, autoAsk.delay)   (held while an encounter is in progress)
ENCOUNTER_START ─> timers stopped        ENCOUNTER_END ─> every waiting ask due delay after now
PLAYER_ENTERING_WORLD / ZONE_CHANGED_NEW_AREA, held, no Encounter restriction ─> as ENCOUNTER_END
due ─> AutoAsk.Fire: checked again (on, in the feed, qualifying, never asked, not received, looter in
       the group) ─> Toast.Prompt(id): the drop's toast, sticky, `Auto-ask: click Ask to whisper`,
       whatever toast.enabled and toast.minGain say; nothing is sent (DW-5, events-frames-taint-§11)
the prompt's Ask (the player's click) ─> Toast.Ask ─> NS.PressAsk ─> Asks.Press   (guard, queue under
       a restriction, send, confirm); sent ─> the prompt goes; its close mark declines it
cancel: AskStateChanged(id, _, "ask") (you asked)   GROUP_ROSTER_UPDATE (looter left)
        HistoryChanged + received                    the row turned off
        the stand-down
first turned on ─> one-time notice ─> global.notices.autoAsk = true
```

## Event Subscriptions

Every game event is declared in `NS.FEATURE_EVENTS` and registered through
`NS.SafeRegisterEvent`, so `OnEnable` and the stand-up register exactly that list and the
stand-down unregisters it. (Compact mode's Filters menu is LibKa0s-Widgets' shared menu, whose own
`GLOBAL_MOUSE_DOWN` listener closes it on a press outside it; the addon registers none for it,
`modules/CompactChrome.lua`.) Two
modules may declare the same event: AceEvent keeps one handler per event, so such an event is
registered once, on `DW:OnSharedFeatureEvent`, which calls each declared handler in row order (the
TOC order of the modules). Each handler runs under `pcall`, so one that raises never skips the
rest: its error is an `Init` debug line, and the first error is raised once every handler has run,
the way the client's own registrant dispatch and AceAddon's errorCollector behave. `NS.FeatureEventNames()` is the declared list with each event once.
`NS.DeliverEvent(event, ...)`, beside the dispatcher in `core/DropWatcher.lua`, is the simulator's
replay of the same `NS.FEATURE_EVENTS` rows (`NS.Sim:Fire` and `NS.Sim:DeliverForCleanup` call it):
it skips an event listed in `NS.rejectedEvents`, as the client never delivers one it rejected at
registration, calls each declared handler in row order under `pcall`, writes a raise as a `SIM`
debug line and never rethrows it (the deliberate difference from the live dispatcher), and answers
how many handlers it called.

| Event | Handler | Why |
|---|---|---|
| `PLAYER_REGEN_DISABLED` | `DW.OnCombatStart`, then `DW.OnInspectCombatEvent`, then `DW.OnToastCombatStart` (through `DW:OnSharedFeatureEvent`) | ends test mode; re-runs the window's show decision; hands the combat edge to `modules/Restrictions.lua`; then parks the inspect queue (`modules/Inspect.lua`); then, unless `toast.inCombat`, holds the toast: the shell's `Hold` takes every toast on screen down and puts them back at the head of its queue, in order (`modules/Toast.lua`) |
| `PLAYER_REGEN_ENABLED` | `DW.OnCombatEnd`, then `DW.OnVerdictEvent`, then `DW.OnCollectRegenEvent`, then `DW.OnInspectCombatEvent`, then `DW.OnToastCombatEnd` (the same) | re-runs the window's show decision; hands the combat edge to `modules/Restrictions.lua`; then the verdict engine arms the gear rebuild a bag event deferred in combat (`core/VerdictSetup.lua`, LibKa0s-Verdict-1.0's gear); then (since DW-CAT3) arms the collection re-read for the live collectibles still at `collectUnknown`, whose protected answer may read now (`modules/CollectFeed.lua`); then resumes the inspect queue (`modules/Inspect.lua`); then shows the toast combat held, the shell's `Release` (`modules/Toast.lua`) |
| `ADDON_RESTRICTION_STATE_CHANGED` | `DW.OnRestrictionEvent` | records the type's state as a hint and re-reads the restrictions (`modules/Restrictions.lua`); sends `RestrictionChanged` on a change, which (since DW-14) also resumes an inspect queue the Combat type held parked past `PLAYER_REGEN_ENABLED` (`modules/Inspect.lua`) |
| `PLAYER_ENTERING_WORLD` | `DW.OnSimWorldEvent`, then `DW.OnSessionWorldEvent`, then `DW.OnSituationEvent`, then `DW.OnInspectWorldEvent`, then `DW.OnPendingWorldEvent`, then `DW.OnPendingWhere`, then `DW.OnRetentionWorldEvent`, then `DW.OnRestoreWorldEvent`, then `DW.OnAutoAskWorldEvent` (through `DW:OnSharedFeatureEvent`) | ends a running simulation when the real client is now inside an instance or in a group (`modules/Sim.lua`, read past the seam); then (since DW-Q0) an initial login starts the session now, a reload keeps it (`modules/Session.lua`, `char.session.start`); then re-classifies the situation (`modules/Situations.lua`); sends `SituationChanged` on a change; then, inside an instance, arms the inspect warm-up (`modules/Inspect.lua`); then (since DW-FP14) rebuilds the open group-loot rolls from the client, every encounter's open drops and your open roll popups, never opening a drop twice (`modules/Pending.lua`, Forever port design §5.2); then (since DW-FP18) expires each pending master-loot item seen in another instance (`modules/PendingML.lua`); then (since DW-A5) the first one of the session arms the History's prune by age five seconds later on a cancelable timer the stand-down takes back (`modules/HistoryRetention.lua`); then (since DW-Q0) the first one of a load that says `isReloadingUi` rebuilds the Drops tab from this session's History entries (`modules/FeedRestore.lua`); then (since DW-62) ends auto-ask's encounter hold when no Encounter restriction is left in force, so a player who left mid-fight is not held for good, or, while it is still in force, lets its later lifting (`RestrictionChanged`) end the hold (`modules/AutoAsk.lua`) |
| `ZONE_CHANGED_NEW_AREA` | `DW.OnSimWorldEvent`, then `DW.OnSituationEvent`, then `DW.OnAutoAskWorldEvent` (through `DW:OnSharedFeatureEvent`) | the simulation's automatic stop and the situation, as above; then auto-ask's encounter hold, as above |
| `CHALLENGE_MODE_START` | `DW.OnSituationEvent`, then `DW.OnFeedRunStart`, then `DW.OnCompactRunStart` (through `DW:OnSharedFeatureEvent`) | Retail only (`clients = { "retail" }`, DW-FP09: WoW Forever has no keystones): the same (a keystone started); then opens the run's drop group (`modules/LootFeed.lua`); then (since DW-C0) clears compact mode's completed-key latch and its grace timer (`modules/WindowCompact.lua`) |
| `CHALLENGE_MODE_COMPLETED` | `DW.OnSituationEvent`, then `DW.OnFeedRunEnd`, then `DW.OnAskFlushEvent`, then `DW.OnCompactRunEnd` (the same) | Retail only (`clients = { "retail" }`, DW-FP09): the same (a keystone ended); then keeps the run's group open while you stay in its instance, else 120 seconds, for the chest and a late bonus roll (feedback-20); then re-reads the restrictions and flushes the queued asks when chat may be sent (`modules/Asks.lua`); then (since DW-C0) arms compact mode's grace timer: 120 seconds later the run override ends (a hidden window lets go at once, a shown one when next hidden) and the situation is latched, since a completed key still reads as mythicPlus until the player leaves (`modules/WindowCompact.lua`) |
| `GROUP_ROSTER_UPDATE` | `DW.OnSimWorldEvent`, then `DW.OnSituationEvent`, then `DW.OnRosterEvent`, then `DW.OnInspectRosterEvent`, then `DW.OnPendingRoster`, then `DW.OnAskRosterEvent`, then `DW.OnAutoAskRosterEvent`, then `DW.OnRollsPanelRosterEvent` (through `DW:OnSharedFeatureEvent`) | the simulation's automatic stop (joining a real group ends it); then the situation (solo and open-world group turn on it); then re-reads the group's members (`modules/Roster.lua`), and on a change its sinks grow the open group's roster and its History group's (`modules/GroupRoster.lua`); then drops the inspect entries of members who left and arms the inspect warm-up (`modules/Inspect.lua`); then (since DW-FP18), out of a group, expires every pending master-loot item (`modules/PendingML.lua`); then cancels the asks queued to members who left, and the queued announces once you are out of a group (`modules/Asks.lua`); then cancels the waiting automatic asks to looters who left (`modules/AutoAsk.lua`); then (RX-28) repaints a shown Rolls panel, so a group growing into a raid folds it at once (`modules/RollsPanel.lua`) |
| `PLAYER_DIFFICULTY_CHANGED` | `DW.OnSituationEvent` | the same |
| `SPELL_TEXT_UPDATE` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | (since TT-1) a spell's text arrived: every cached item whose use spell it is and whose use text came back empty (`useSpellLoading`, not loaded yet) reads its use text, tier-token flag, made slot and category again (the engine's facts cache); a drop of such an item already waits for the spell through `ItemFacts.Request` |
| `TRANSMOG_COLLECTION_UPDATED` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | Retail only (`clients = { "retail" }`, the engine's `C.FEATURE_CLIENTS.transmog`, DW-FP10: WoW Forever has no transmog): re-reads whether each cached item's appearance is collected, then arms the engine's collection re-read, whose `"collection"` change runs the feed's pass, so a live cosmetic's verdict follows (`modules/CollectFeed.lua`) |
| `NEW_MOUNT_ADDED`, `NEW_PET_ADDED`, `NEW_TOY_ADDED`, `NEW_RECIPE_LEARNED`, `SKILL_LINES_CHANGED` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | (since DW-CAT3) a mount, pet, toy or recipe learned, or a profession gained or lost: arms the engine's one 0.5-second timer, so a burst reads once; it re-reads the cached collectibles and tells the host, whose `"collection"` change re-judges each live collectible whose verdict moved through `LootFeed.Refresh(rec, "collection")`, which sends `DropUpdated(id, "collection")` (`modules/CollectFeed.lua`); the stand-down cancels the timer. `PET_JOURNAL_LIST_UPDATE` is not used: it fires too often |
| `PLAYER_EQUIPMENT_CHANGED` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | arms the engine's throttled gear rebuild (LibKa0s-Verdict-1.0's `VerdictGear.lua`); its `"gear"` change sends `GearChanged` when the snapshot moved |
| `BAG_UPDATE_DELAYED` | `DW.OnVerdictEvent`, then `DW.OnTradeTimerEvent` (through `DW:OnSharedFeatureEvent`) | the same (a better item may have entered or left the bags), except in combat, where it is noted for the combat's end (the combat check is the engine host's `deferWhile`, `core/VerdictSetup.lua`, a check of `NS.Restrictions.InCombat`); a bag-only rebuild keeps the worn slots whose link stayed and reads no worn tooltip; then asks for the trade timer's scan of your own drops' bag items, at most one per 2 seconds (`modules/TradeTimer.lua`) |
| `PLAYER_SPECIALIZATION_CHANGED` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | Retail only (`clients = { "retail" }`): the same, for your own unit only (another member's spec change is ignored) |
| `TRAIT_CONFIG_UPDATED`, `CHARACTER_POINTS_CHANGED` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | WoW Forever only (`clients = { "forever" }`, DW-FP05): a talent change is the spec change there (the talent trees are the specs), so it arms the same rebuild, which re-reads your top talent tree (the engine's own `PlayerTalentTree` read, LibKa0s-Verdict-1.0's `lib.Reads`) |
| `PLAYER_LEVEL_UP` | `DW.OnVerdictEvent` (core/VerdictSetup.lua: the verdict engine's row, handed to its instance) | WoW Forever only (`clients = { "forever" }`, DW-FP09): a level gained moves what you can wear (plate or mail from level 40), so it arms the same rebuild, which re-reads your level once the throttle runs |
| `CHAT_MSG_LOOT` | `DW.OnChatMsgLoot` | parses the line (`modules/LootParser.lua`), counts it, and hands a receipt to the feed's sink (`modules/LootFeed.lua`) |
| `INSPECT_READY` | `DW.OnInspectReadyEvent` | reads the inspected member's slots and spec after 0.15s, for the job in flight or any other group member (`modules/Inspect.lua`); sends `InspectDone` when the job ends |
| `UNIT_INVENTORY_CHANGED` | `DW.OnInspectInventoryEvent` | marks a group member's inspect read stale and re-queues it as a warm-up job (`modules/Inspect.lua`) |
| `ENCOUNTER_START` | `DW.OnFeedEncounterStart`, then `DW.OnAutoAskEncounterStart` (through `DW:OnSharedFeatureEvent`) | the encounter in progress, which names the group of the drops that follow (`modules/LootFeed.lua`); then holds the waiting automatic asks until it ends (`modules/AutoAsk.lua`) |
| `ENCOUNTER_END` | `DW.OnFeedEncounterEnd`, then `DW.OnAskFlushEvent`, then `DW.OnAutoAskEncounterEnd` (through `DW:OnSharedFeatureEvent`) | a kill keeps the encounter's group open 120 seconds for its loot; a wipe closes it; then re-reads the restrictions and flushes the queued asks when chat may be sent (`modules/Asks.lua`); then makes every waiting automatic ask due its delay after now (`modules/AutoAsk.lua`) |
| `ENCOUNTER_LOOT_RECEIVED` | `DW.OnFeedEncounterLoot` | a drop reported by the encounter, with its encounter id; merged with the chat line of the same drop, the more complete of the two links kept (ui spec §0) |
| `LOOT_CLOSED` | `DW.OnTradeTimerEvent` | asks for the trade timer's scan: the items just looted are in the bags (`modules/TradeTimer.lua`) |
| `LOOT_HISTORY_UPDATE_ENCOUNTER` | `DW.OnPendingEncounter` | both clients (since DW-FP14): walks the encounter's drops (`Compat.LootHistoryDropsFor`) and opens each open one that passes the feed's pre-looter gates (`NS.FeedFilter.PassesForMe` through `LootFeed.GateFor`, design §11.1) as a pending roll item (`modules/Pending.lua`); sends `PendingChanged(id, "open")` |
| `LOOT_HISTORY_UPDATE_DROP` | `DW.OnPendingDrop` | both clients (the feed's until DW-FP14): re-reads one drop's roll table (`Compat.LootHistoryRolls`, `core/CompatLoot.lua`). A changed table of an open item sends `PendingChanged(id, "rolls")` once; a winner hands the final table to the feed (`LootFeed.OnLootHistoryDrop` with `roll` and `pendingKey`: the `history` source, taken once, merged with the other reports, the most complete link kept, `rec.roll` kept) and closes the item (`PendingChanged(id, "closed")`); everyone passing keeps the item 60 s, then closes it, with nothing in the feed; a drop with a winner and no item goes to the feed as before |
| `LOOT_HISTORY_CLEAR_HISTORY` | `DW.OnPendingClear` | both clients (since DW-FP14): drops the pending store's live key mapping and detaches every open roll item from its `encounterID:dropKey` (a reused key never resolves the wrong drop); a detached item, or an open item whose drop the history no longer answers, expires on the next tick |
| `START_LOOT_ROLL`, `CANCEL_LOOT_ROLL` | `DW.OnPendingStartRoll`, then `DW.OnRollPopupStart`; `DW.OnPendingCancelRoll`, then `DW.OnRollPopupCancel` (through `DW:OnSharedFeatureEvent`) | both clients (since DW-FP14): your own roll popup (`Compat.LootRollInfo`) claims the oldest unclaimed open item of its item ID (`Pending.ForRoll`, for the popup mark, design §7), and lets it go when canceled; then (since DW-FP20) the popup mark reads the popup's item, judges it for you and caches it by rollID, drawing a simulated roll on a stand-in of its own, stacked above the last (since RX-07; test mode's sample rolls too, since RX-22), and drops it when canceled (`modules/RollPopup.lua`) |
| `LOOT_READY`, `LOOT_OPENED` | `DW.OnPendingLootReady`, `DW.OnPendingLootOpened` | both clients (since DW-FP18; on Retail master loot is Guild Master Loot only): under master loot (`Compat.LootMethod`, `core/CompatLoot.lua`) and when you are not the master looter, holds each loot-window slot (`Compat.LootSlots`) at or above the group's loot threshold (`Compat.LootThreshold`: `GetLootThreshold`, else 2, Uncommon; rolls UX RX-03, not `MasterLootQualityThreshold`, which only gates Blizzard's distribution-confirm popup) that passes the feed's pre-looter gates as a pending `ml` item keyed `sourceGUID:itemID` (`modules/PendingML.lua`); a re-opened corpse adds nothing. A chat or encounter receipt for that item inside 600 s assigns it (the drop carries `pendingKey` and `askedML`); it expires at 900 s |
| `PARTY_LOOT_METHOD_CHANGED` | `DW.OnPendingLootMethod` | both clients (since DW-FP18): made master looter, your pending `ml` items expire (nothing is pending for the master looter) |
| `TRADE_SHOW` | `DW.OnHistoryTradeShow` | a trade opened: its partner (`UnitCharacterName("NPC")`: the whole name on WoW Forever) and the window's items are read (`modules/History.lua`, through `core/Compat.lua`) |
| `TRADE_PLAYER_ITEM_CHANGED`, `TRADE_TARGET_ITEM_CHANGED` | `DW.OnHistoryTradeItems` | the items moved: re-read, and any both-accepted state is off |
| `TRADE_ACCEPT_UPDATE` | `DW.OnHistoryTradeAccept` | either side accepted: the items are read once more and kept as the offer, since they are gone by the end |
| `TRADE_CLOSED` | `DW.OnHistoryTradeClosed` | the window closed, completed or not: the trade waits `CLOSED_GRACE` (5) seconds for its "Trade complete."; alone it is a cancel or a failure and completes nothing. The client's second `TRADE_CLOSED` changes nothing |
| `EJ_LOOT_DATA_RECIEVED` (the client's spelling) | `DW.OnSimPoolLoot` | Retail only (`clients = C.FEATURE_CLIENTS.journalPool`, DW-FP10: WoW Forever disables the journal, and its pool is your own gear): a journal entry loaded: every item-pool build waiting for its data (a simulation's, or test mode's since DW-84) reads the journal again once the burst settles (`modules/SimPool.lua`); with no build waiting it does nothing |
| `UI_INFO_MESSAGE` | `DW.OnHistoryInfoMessage` | the client's "Trade complete." (`Compat.IsTradeCompleteMessage`), before the close or within the grace after it, completes the trade: the offer's items you got mark the matching drops `received`, the items you gave your own `tradedAway`; sends `HistoryChanged`. Any other message, or no trade, returns at once |
| `UI_SCALE_CHANGED`, `DISPLAY_SIZE_CHANGED` | `DW.OnIconScaleEvent` | the client's UI scale or display size moved every pixel: each item button made so far whose effective scale changed re-snaps its icon edge to one physical pixel (`NS.IconStyle.Resnap`, `modules/IconStyle.lua`; the window's and the toast's Scale rows call it too, R5-ICON) |

AceDB's `OnProfileChanged`, `OnProfileCopied`, `OnProfileReset` and `OnProfileDeleted` callbacks are setup and stay up
while disabled. Events the client refuses are kept in `NS.rejectedEvents` and reported by the
`[Init]` summary and the diagnostics report.

### The simulator on LibKa0s-Sim-1.0

The simulator is LibKa0s-Sim-1.0 hosting DropWatcher's scenarios, world providers, event drivers,
restriction model and nine verbs (DW-02..DW-04, LibKa0s#54). The library owns the answer seam, the
session and its two-phase stop, the timeline's step machine, the `/dw sim` grammar and the step
panel; it reaches this addon's handlers only through `NS.DeliverEvent` above. The host contract
(LibKa0s `docs/api/Sim/version-8.3.13.6-docs.md`, *The host contract (H1–H10)*, as LibKa0s v1.130.0's LG-01
corrected it to follow preview-mode; the standard's
preview-mode, *The in-game simulator*) binds this addon, and each obligation is met here:

| | Obligation | Where DropWatcher meets it |
|---|---|---|
| H1 | Every simulated client read and outward action is a Compat member, or a read of the verdict instance's `v.R`, read at call time; senders and actions are guarded | `NS.Compat` routing (`core/Compat.lua`, `CompatWorld.lua`, `CompatItem.lua`) and `Sim:Cover` over `NS.VerdictEngine.R` (`core/VerdictSetup.lua`, LibKa0s#111); the chat sender, the inspect calls and the trade action in `core/SimSetup.lua`'s `GUARDED`; `test_sim_e2e`'s scan fails a module that names a world global the simulator answers |
| H2 | `Sim:NewSeam` straight after the Compat files, `Sim:Cover` over the verdict instance's reads before `modules/Sim*.lua` register, and `Unwrapped()` empty | `core/SimSetup.lua`'s TOC slot right after `core/CompatCollect.lua` (the last of the compat family), under a LOAD-BEARING comment; `core/VerdictSetup.lua` (ahead of `modules/Sim.lua` in the TOC) covers `v.R` right after `V:New(host)`, and a provider keyed by a cover-only read (`modules/SimWorld.lua`'s `BagItemLevelQuality`) raises at load without it; `test_sim_e2e` asserts `NS.SimSeam:Unwrapped()` empty and every `v.R` read but `PlayerRole` and the pure keys in `Keys()` |
| H3 | One `deliver` with the client's handler set and order | `NS.DeliverEvent` (`core/DropWatcher.lua`, this section above): the `NS.FEATURE_EVENTS` rows in order, `NS.rejectedEvents` skipped |
| H4 | Session-only storage for every saved write the capture path reaches, and a before/after test | `History.LogFor` (`modules/History.lua`) gives a simulated drop or trade the session's log, never `global.history`; `test_sim_core`'s `sim history` cases hold the saved history untouched |
| H5 | `refusal` covers stood down, test mode, and combat, an instance and a group in every host | `NS.SimHost.Refusal` (`modules/Sim.lua`): stood down, test mode, combat, an instance, a real group; test mode refuses while a simulation runs (`Test mode is not available while a simulation runs.`) |
| H6 | `Stop("standDown")` is the first stand-down step | `modules/Sim.lua` puts `NS.Sim:Stop("standDown")` first in `NS.STAND_DOWN` (it loads before every other module that adds one); the automatic stops say `group` and `instance` with their own lines |
| H7 | Three surfaces onto one handler, and no key binding | the `sim` row in `settings/Slash.lua` calling `NS.Sim:RunVerb`; no key binding (*Show window*'s is the launcher's). Since LibKa0s v1.85.0 the launcher menu's Sim mode entry (`isSimMode` / `toggleSim`, `core/LauncherSetup.lua`; SG-RV) and Master controls' Sim mode box (R6-SIM) run that same verb through `NS.ToggleSim` (`core/DropWatcher.lua`), so a click prints what `/dw sim` or `/dw sim stop` prints; since R7-SIM the pair reads "panel shown or running" and an untick also closes the panel |
| H8 | The docked cyan `TestStrip` while a session runs (no mode word in a title bar it shows under), a diagnostics section and a debug tag | the cyan simulation strip docked under the title bar (`f.simBanner`, `modules/Window.lua`; DW-10), the Rolls panel's own sim strip under its title band (`simStrip`, `modules/RollsPanel.lua`; RX-21), the `SIM` word after the title while minimized (the window fold's marker), or expanded too with no Widgets library (`modules/WindowTitleBar.lua`'s no-fold word, TS2-1; `SIM` in compact), the footer's `Simulating: <situation> · n members` line (`modules/WindowFooter.lua`), the `sim` diagnostics section (`modules/Diagnostics.lua`) and the `SIM` debug tag (the descriptor's `debug` sink) |
| H9 | The degradation stub, with surface parity | the seam stub in `core/SimSetup.lua` and the session stub in `modules/Sim.lua`; `test_surface_parity` holds both to the live surface |
| H10 | The panel position is session-only | the descriptor's `panel` (`modules/SimPanel.lua`) carries no `store`; migration 9 (`core/Database.lua`) retired the old `profile.simPanel` point, and `schema.md` names the position session-only |

The pool also keeps the journal's drops that are not gear, by item kind (`NS.SimPool.Extras`: the
tier tokens, mounts, pets, toys, recipes and cosmetics), so a loot burst draws one line in eight from
them and `/dw sim drop <kind> [player|me]` sends one item of a named kind (`NS.SimEvents.Drop`); a
kind the journal lists none of falls back to `NS.SimPool.COLLECTIBLE_SAMPLES`, curated ids that ship
empty until each is checked in the client (issue #13, DW-CAT6, smoke check COLL-8). Test mode's sixth
boss draws its item-kind samples the same way (`NS.TestMode.Source`).

**Sample characters (preview-mode, *Sample characters*; LibKa0s#87, AD-87-DW).** Test mode's people
follow the collection's convention: every name a capitalized `Sample` or `Mock` word, never a real
player's or realm's, one word on Retail (on your realm) and `First Surname` on WoW Forever, never
localized. Its five protagonists (`NS.TestData.SAMPLE_KEYS`: Samplehunter, Sampleblade, Mockflame,
Samplemender and Mockshield) are LibKa0s-Sim-1.0's `Sim.Sample(client)`, with the library's class and
spec (Retail's specID, Forever's talent tree). Since LibKa0s v1.113.0 (LibKa0s#104, FB2-DW-01; the
convention's rule 6 retired) every other named person is the library's too: the nineteen members
that fill the raids keep their slot's class and spec, and each is the first person of that class in
`Sim.SampleCrowd(client, CROWD_MAX, NS.TestData.CROWD_SEED)` (seed 1), the alt (`NS.TestData.ALT`)
the crowd's next Warlock. Members are keyed by their GUID's number (`m01` is `Player-0-0000T001`),
never by a name. Without the library nobody is named: each member is the placeholder `Member<NN>`.
The simulator's group and the raid's rollers (`modules/SimRoster.lua`, `R.Crowd`) are the session's
seeded crowd: the group its first rows, the raiders the rows past it. `test_sample_names` holds the
addon's own code (outside `tests/`, `libs/` and `docs/`) to no `Sample`/`Mock` name of its own.

**The sample "you" (LibKa0s#138, LibKa0s v1.132.0, RV-DW).** Wherever test mode or a simulation would
name the player, it names LibKa0s-Sim-1.0's sample "you" (`Sim.SampleYouAs(nil, <your classFile>, <your
spec>)`, through `NS.SampleYou` and `NS.SampleYouName` in `core/SimSetup.lua`): `Sampleself` on Retail,
`Sampleself Mockmirror` on WoW Forever, realm `Samplerealm`. The owner's ruling (2026-12-13): your class
and spec stay real, so class colors and icons still show what you play. The swap is at the display edge
only. Test mode's looter (`modules/TestMode.lua`), a simulated drop of yours (`modules/LootFeed.lua`,
`shownLooter`, on a record made while the simulator delivers) and your row on a simulated roll table
(`modules/SimWorld.lua`) carry the sample name. Your recorder key is drawn through `NS.CharFilter.Shown`
(group headers, History's Seen by, the Character dropdown and Insights' Character filter), and test
mode's alt sits on the sample realm. Every "is this me" key stays real: a looter's GUID, `isSelf` and
`isMine` (so `[YOU]` still lands on your rows), the recorder key `seenBy`, and the roster's `isPlayer`.
Without the library there is no sample, and the drawn label is the plain "You". `test_real_name` runs test
mode and a simulated dungeon and raid under the test kit's real-name guard (revision 75).
