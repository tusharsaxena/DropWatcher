# Testing — Ka0s Drop Watcher

## The green commit gate

All of these MUST pass before every commit (testing-§4). Drop Watcher is `Retail · Forever` (the
roster's Clients column, clients-§2), so the headless suite runs under both kit profiles, and a
suite green on one and red on the other is a failing suite (clients-§6):

```sh
lua tests/run.lua                               # the headless suite, Lua 5.1, the Retail profile (the default)
KA0S_KIT_CLIENT=forever lua tests/run.lua       # the same suite as WoW Forever (1.60.1, interface 16001)
lua tests/run.lua --jobs auto                   # sharded: every suite stands on its own (Retail)
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto  # and on WoW Forever
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .  # 0 warnings / 0 errors
```

A per-client feature has a case on each profile, present where `docs/ARCHITECTURE.md`'s per-client
feature table declares it and absent where not; a case takes its expectation from
`NS.Compat.ClientKey()` (or `T.forever`). The Forever run skips the cases that pin a Retail-only
feature's own behavior (`T.RETAIL_ONLY`); a case that mixes such a feature with something both
clients share is split, so the shared half runs on Forever too (DW-FP21: the glow styles and Use
class color on the main glow, the situation edge's inputs). The TOC's Forever number arms the kit's missing-globals gate
(`test_client_globals`) for the `forever` name set as well as `live`.

A change under `tools/seeds/` (the seed-validation tool, `docs/validate-seeds.md`) also runs its
own cases, `python3 -m pytest -q tools/seeds` (or `python3 -m unittest discover -s tools/seeds`):
fixture tables only, no network. They sit outside the Lua gate (layout, *A non-Lua generator sits
outside the green gate*), and a seed-validation run lists them in its `## Gate`.

No authored `.lua` file may pass 1500 lines (layout-§1); the kit's `test_layout_cap` reads the
census in [`ARCHITECTURE.md`](ARCHITECTURE.md). Toolchain: [`DEPENDENCIES.md`](../DEPENDENCIES.md).
The suite needs a sibling `../LibKa0s` checkout for the vendor gate's two payload cases (they SKIP
without it, and, since kit revision 67, LibKa0s#110, when that checkout cannot resolve the tag the
provenance line names, so a run before the tag is cut reads two fewer passes than
[`test-cases.md`](test-cases.md)'s Total).

## The harness

`tests/run.lua` on the vendored LibKa0s kit (`tests/_kit/`, revision 84, never edited).
`tests/loader.lua` builds a fresh, isolated addon per case from the TOC's own file list and the
library files `libs/LibKa0s/LibKa0s.xml` names; `tests/wow_mock.lua` extends the kit's base mock with
what this addon reads (combat state, the client's addon list, the chat sink, the launcher's two
libraries, the main window's whole frame tree (each region its own object, with its points, size,
text, text color, texture and check state recorded, and its backdrop, edit-box font and insets, checked texture and hit insets), and the client APIs `core/Compat.lua` wraps: the tooltip
data, the chat sender and lockdown, the restriction state, `C_Item`'s upgrade, bind and GUID
answers, the trade action, the enums it resolves by name and the enUS GlobalStrings it parses),
and a mocked clock: `advance(seconds)` runs the kit's timer queue in due order, and
`C_Timer.NewTicker` is a repeating ticker on the same queue (its handle carries `ticker`).
`tests/wow_mock_collect.lua`, which `tests/wow_mock.lua`'s builder calls, holds the collection reads
`core/CompatCollect.lua` wraps (the mount and pet journals, the toy box, the cosmetic flag, the
professions, the recipe's known line and a tier token's slot names), split out to keep
`tests/wow_mock.lua` out of the 1000-line band. `tests/wow_mock_loot.lua`, its own mock family, holds
the loot surface `core/CompatLoot.lua` wraps (`C_LootHistory`, which serves a drop's key as
`lootListID` on the retail profile and `lootListKey` on the forever one, the roll globals,
`C_PartyInfo.GetLootMethod`, the loot-window slots and plain `GroupLootFrame1`..`4` stand-ins).
Suites that need a secret value use `T.secret(v)` and install the kit's `issecretvalue` on the
mock (`m.issecretvalue = function(v) return T.isSecret(v) end`).

**Fixture names** (preview-mode, *Sample characters*; AD-87-DW). What the addon ships, test mode's
people (`modules/TestData.lua`), follows the convention in full: `Sample`/`Mock` names, the five protagonists
from `Sim.Sample` and everyone else from `Sim.SampleCrowd` (LibKa0s#104), as is the simulator's
roster (`modules/SimRoster.lua`). A fixture under `tests/` is not shipped data, and the rule asks only that a fixture pairing
a real-looking name with a real realm move, so the suites' realms are fictional (`Samplerealm`,
`Mockrealm`, `Testrealm`, `Realm`; `Mock 52`, `Mock Haven` and `Mock-Sample` where a case needs a realm
spelled with a space, a digit or a hyphen) and no fixture carries a real player's name. The suites' own
invented people (`Brakk`, `Seta`, `Lyra`, `Doom Dock`, `Vex`) stay: they never reach the client, they pair
with no real realm, and several are pinned by length, accent or a Forever surname. `test_sample_names`
(FB2-DW-01) holds the addon's own code to no `Sample`/`Mock` name of its own and the simulator's people
to the seed's crowd.

Suites reach the harness as `local T = _G.DW_TEST` and build instances with the three factories,
each taking an `opts` table (`skip`, `mock`, `inCombat`, `skin`) and returning `(NS, env, mock)`:

- `T.newAddon(opts)` — every file loaded.
- `T.bootAddon(opts)` — plus `OnInitialize` (the database, the migrations, the chat commands).
- `T.enableAddon(opts)` — plus `OnEnable` (events, settings category, launcher, the latch).

`opts.skip = T.loadAddon.libFiles` loads the addon with the whole LibKa0s payload absent, which is how
every degradation stub is tested: by a real load, never by a hand-written stub (testing-§8).

`opts.skin = "ka0s"` makes that skin the instance's client default (`Skin:DefaultSkin()`, so
`NS.DEFAULT_SKIN` and `skin.skin`'s default). A new profile wears Ka0s Default on Retail and WoW Forever
on Forever (skinning-§2), so a case pinning Ka0s Default's pixels chooses it by name this way and
reads the same on both kit profiles; `test_skin_setup` pins the per-client default itself.

Names differ per kit profile (forever-quirks-§4, DW-FP04): on Forever the mock's `RegionalUniqueNamesEnabled`
answers true and a unit row's `realm` stands for UnitName's second value, the surname, so the roster
names a member by the whole name with no realm. `T.forever` says which profile runs,
`T.rosterName(name, realm)` is the name the roster gives a mock row on it (`Name-Realm` with the
realm normalized, `Testrealm` when the row names none, on Retail; `Name Surname`, or `Name`, on
Forever), and `T.ME` is the player's (`Testchar-Testrealm` on Retail, `Testchar` on Forever: your
recorder key and your roster name both). A case that pins a looter, a whisper target or a recorder
key takes its expectation from them; a cross-realm case states its Forever behavior beside it.

Named suites the standard requires: `test_surface_parity` (testing-§8; since AT-A2 it also holds
`core/ToastSetup.lua`'s `NS.ToastStub` to a live LibKa0s-Toast-1.0 instance), `test_vendor_sync`
(testing-§11, delegating to the kit), `test_disabled` (slash-commands-§7; its own cases 9 and 10
hold every stood-down refusal to `NS.StoodDownRefusal()`: the capture line under the `perf` hold
alone, the one refusal line, unwrapped, while disabled; review F01/F10, DW-P16. Case 3 is step 6: it
fires every event in `NS.FeatureEventNames()` through the kit's `__fireUnconditional` and asserts
each returned count is at least 1, so a fire that reaches no handler fails rather than passing on
silence; it then fires the one-way registrations a stand-down cannot take back, the
`NotifyInspect` hook alone through the kit's hook record (kit 72's `m.__fireHooks`, which
`tests/wow_mock.lua`'s calling-through `hooksecurefunc` feeds; DW-18) and a roll popup's `OnShow` /
`OnHide` with a roll open (the popup is the mock's plain stand-in, so its own `Show` / `Hide` run
its hooks), and holds them to no
write, print, shown frame, timer or inspect stamp, and case 6b holds the stand-up to marking a popup
that opened while the addon was off (DW-7). Cases 4 and 5 are step 7 over every verb in `NS.COMMANDS` and the bare command, case 8 is
step 8 over both launcher buttons and the Show window key binding's press (one refusal line, no
toggle, no write; case 9 holds the press to the capture line under the perf hold alone), and case 11
is step 10 through `Kit.assertLatchHoldOrder`; review F04 F05 F18, DW-P25). The addon's own:
`test_harness` (the load, the repository's shape, and the TOC's position labels: no `Conventional:`
comment on a load-bearing position, nor one stating handler order, toc-file-§5), `test_setup` (each
adopted module's wiring, and the shared event dispatcher running every handler when one raises, the
first error raised after the rest; review F03, DW-P18; and `evaluate` and `quality.gate` declared
within `feed.add`, observed inside it on a Receive-only capture, mixed with top level on a later
load or re-judge, and the depth counter cleared when Receive raises; review F06, DW-P24),
`test_database` (the defaults tree and the migration runner: the stamp, a raising step, step 2
reaching a stored profile that is not the active one, step 3 folding the View and its checkboxes
into the View set, step 4 retiring the History's group cap and pruning nothing, step 6 retiring
`feed.showOwn`, step 7 retiring the `myEq` and `theirEq` column toggles, step 12 retiring the
deleted Friz, step 13 turning Gear only and Include tier tokens into the item kinds in every stored
profile; step 8 is in `test_content_tabs`), `test_schema`, `test_schema_rows` (every spec §12.1
setting has a row whose default is `defaults/Profile.lua`'s and passes its own check, the refused
values, the per-spec maps, the readers that go through `NS.Setting`, the M3 handoffs through the
seam, the account-wide Keep history for, the CLI and the degraded load; the item-020 guard, every
stored path with its type and default pinned so a layout change cannot move one; Alerts › Upgrade
glow, feedback-21: every glow row and its default (both proc since DW-03, D-18; `pixelFrequency`
0.1, H6; the colors `C.TONE.glowMain` `#19FF19` and `C.TONE.glowOffSpec` `#3FC7EB`, apart from the
verdicts' tones), the main | off-spec alternation on every line, the two swatches on one line and
their Use class color companions on the next (off, player-scoped; the pinned options-ui-§17
deviation), the refused values and colors, a style's knobs dimmed for another style and the style
while its glow is off, the color pair never, the `NS.Glow.Refresh` reaction, `/dw set` on a color
and `0 (Automatic)`, its subsections in the Style dropdown's order with Offset first (feedback-24);
Alerts › Toast's Toast scale, feedback-21 G10: its 0.5-2 by 0.05 range, `isPercent`, default 1, dimmed
with the toast off, the refused values and its place after Play a sound; Window › Icons, feedback-21
G11: the Zoom row then the composed Border block in order (the composer's labels, the quality extra
after the mandated four), the H6 defaults (zoom 0.1, a Solid black border 2 pixels thick), the color
pair player-scoped, starting its line and never dimmed, the refused values, style, thickness and
quality dimmed with Show border off, `/dw set` on the color, and the degraded load keeping Zoom with
the border's profile defaults), `test_settings_pages` (the settings pages built headless, as
feedback-24, item 020 and the settings rework of 2026-12-09 regrouped them: the page list and each
page's strip, the General strip the same on both clients, a page's rows by its key, the headings of
Situations (Opening and closing, Tracking), Items (Kinds, Item level), Columns (Drops table) and
Starting view (Show only), the compact-run row's location tail, the Drops › Situations table (one line per situation, its Loot rule column, its gold headers
and stripe, each cell's value, a toggle writing its path, the dimmed cells, Defaults and a profile
switch repainting it, built once and re-hosted, parked by its placeholder's own `OnRelease` outside
the renderer (options-ui-§19, DW-P21), the rows still schema rows and `skipRender`, stamped to the
Drops page), the Drops page's Defaults tooltip and reset reaching the situations, the Drops page's
"in force now" readout and its pairings, the switches alone on their line with their knobs paired
under them, Messages opening on Sending, Window's Columns note and moved rows, the Comparison page's
per-spec weights and unwanted types written whole through the seam, the Messages page's live
counters, preview, token chips and Reset templates, Drops › Retention's History order (Keep history
for, the storage readout refreshed on `HistoryChanged`, then Purge history… on its own line; options-ui-§21), Purge history… (asking first with the Purge wording, clearing on Yes, test mode's samples only while it is on; feedback-15
spec §3), each page's Defaults, the editors' pure halves, and every page and tab opened with no
unheaded row after a subsection for the flow engine to report (LibKa0s v1.130.0, OptionsFlow minor 4),
with a planted row proving the walk can fail), `test_role_override` (WoW Forever's
`char.role` on Comparison › Scoring, last, on its closure row, the Comparison strip unchanged, the
page's Defaults keeping it and saying so, `/dw reset char.role` reaching it, and the Automatic
sentence rewritten on each render and tab click; Retail has no row), `test_slash`, `test_window`
(the show decision, geometry, lock and test mode, and on a load with no Widgets library the title
word that marks test mode and a simulation, TS2-1),
`test_window_shell` (the window's chrome built headless: the title bar (no Scan group since
feedback-16: the Drops footer's mark, in both layouts, feedback-7 spec §4, RX-24), the restriction
badge, the tabs and their lazy panes, the filter bar's per-tab state and its Loot History flat skin,
the multi-select View (its values, label, grayed values and bullet tooltip), Sort at the filter
bar's right edge with the search box ending at it and room to type at the least width (RX-24), the
footer's composer, minimize, auto-open on every drop, the default size, 1080 x 600, as the least
width, a tooltip on every control, the build without the Widgets library, and the pure row
predicates), `test_window_fold` (MIN-DW: the window's minimize on the library's stock mark and one
`W.Fold`: five characterization cases green before the move (the fold and the expand, the state in
the profile, the saved size and point untouched, the grip hidden, a profile saved folded built
folded, a fold in combat) and four for the move (the stock mark inward of settings, its faces and
words, the fold reading the profile, the face turned only on a state change), and two for test mode
and a simulation (docs/test-sim/2026-12-14 TS-8: the stock mark's fold showing the TEST or SIM word on the
band and the strip again on expand, in both layouts, and `n new` counting simulated drops)), `test_window_grip_lock`
(R8B-GRIP, standalone-windows v2.134.0 *Locking*: seven characterization cases green on the host's own lock
plumbing before the move (locked, the grip hidden and a corner press refused, unlocked back and sizing; every lock
route; a fold and an expand while locked; an unlock while folded; a lock taken while closed; a profile switch to a
locked profile; the footer's corner following the grip) and three red before it, pinning the lock through LibKa0s
Core 22: the grip's `IsLocked` reads `locked`, `Core.SyncResizeGrips("DropWatcher")` and `grip:Sync()` alone
turn it, and the fold carries no `gripShown`), `test_window_compact` (compact mode's switch, DW-C0: the pure layout, run, size, bounds
and corner reads, schema step 5, the title-bar toggle, each layout's own size and point on the one
frame, the Layout row, and the run override taken on an auto-open and let go when the run ends),
`test_compact_fit` (the fit to the drops, DW-23, issue #23: the pure tallest and height, every card style's
cards fitted with no gap, the edge's fit from the top edge, a CENTER point turned TOPLEFT in place, one fit
queued per burst, History and Insights keeping the stored height, the full layout and a minimized window
left alone, a corner drag setting the tallest and Reset forgetting it, the row off, and no allocation;
test mode filling to the tallest with the TEST strip counted in the chrome and off going back to the least
and the empty state, and a simulation's loot step growing the window with the SIM strip counted,
docs/test-sim/2026-12-14 TS-6; and a fit run while combat answers true, TS-7),
`test_card_styles` (the Card style, DW-9, issue #9: each style's lines on both tabs and that every piece a lighter style leaves out is still in a tooltip (pure), the cards drawn in each style (their height, the one-line button on a two-line card, where the halves sit, Them and History's time hidden, switching back), and Window › Layout › Cards' live preview: drawn in the stored style, repainted on a write, inert to clicks, its sample drops, their two looters the library's seeded crowd in the client's shape and none without the library, docs/test-sim/2026-12-14 TS-1; a slot you wear nothing in drawn from an id-less sample, its stock slot picture and a text tooltip, with no item asked of the client, TS-2; the levels your gear's average or the client's own, the legs' reason WoW Forever's soulbound rule there, TS-4), and test mode's every sample painted in each of the four styles on Drops and History, each card at its style's height with its name (TS-5), `test_compact_cards` (compact mode's cards, DW-C1, pure: each Drops and History card's four lines
(Trade on line 3, its word and short reason, You and Them on line 4: feedback-22, feedback-25) in
every verdict, trade, inspect, ask and outcome state (line 1's item level before the name and the
freshness bracketed right after it or left out (`FreshMark`; a pending read left out too, Them's `…`
saying it, feedback-11 spec §0), `No action` on line 2 with no action (feedback-11 spec §1, where
feedback-10 left the slot empty), no trade window on the card with or without a countdown,
feedback-10 spec §2; your own card's Offer, `Upgrade for N` and ` [YOU]`, feedback-5 spec §2,
feedback-7 spec §2; line 4's `You 321/308 ▼8`, feedback-6 spec §1), each piece's tone and tooltip
checked against the full view's composer, the cross-realm mark, and the header's short form, an LFR
header cut piece by piece to fit the default width, feedback-15), `test_compact_group` (the Drops
tab in the compact layout, DW-C2: the card's metrics and the scroll carry-over, the stacked detail
card's action flow and height, pure; then the cards built headless: one pooled card per drop under a
one-line header, each piece's text, color and full-view reason tooltip, every tooltip beside the
window, level with the card's top (AD-92-DW), the stacked detail card inline, Ask in its state's tone and no card dismissable, the ask
states and the gray `No action` with its reason, never an empty slot (feedback-11 spec §1), the text
size, the pool's reuse, the collapsing headers; each card indented under its header with the
muted-white chevron, no card showing a trade window and a second's tick leaving the cards as they
are (feedback-10 spec §2), Them's last piece cut at the card's right inset (feedback-11 spec §0),
and the least compact width, 400 (440 until feedback-23), at which line 2's fullest pieces end
before the action button, feedback-5 spec §0, §4, Trade on line 3 ends before the button (lines 2
and 3's) and is cut there, and line 4's two dual marks, under the button, still read both rings,
feedback-21 H7, feedback-25, and at a wider character measure give way to the one mark each,
feedback-21 R5), `test_compact_history` (the History tab in the compact layout, DW-C3: the kept
entries as cards under one-line headers, the outcome in its tone, the time, the row menu on a
right-click, declined repainting, the collapsing headers, every tooltip beside the window (AD-92-DW), the
strip without Purge history… in both layouts, the text size and test mode's samples),
`test_history_card` (the History tab's detail card, feedback-15 spec §4, DW-Q4: the pure `Model`
over a kept entry, the header's chips, For you at the time, For the group and your own drop's, the
recorded trade estimate, when and where and the actions; then headless, a row click expanding it
under the row with the chevron up and the rows below moved, one at a time, a right-click still the
menu, the columns after the indent and chevron, Link in chat, Mark and Clear declined, Show in Drops
selecting the Drops tab with the drop's header open and its card expanded, the stacked card under a
compact card, the Rolls box, and a kept roll table read back once across repaints until History
replaces it), `test_compact_chrome` (the window's chrome in the compact layout, DW-C4: the short tab
labels, `TEST` and `SIM`, the badge's count, the footer's one line and its tooltip, the Filters
count, label and tooltip, pure; then headless: the short title centered with its word, the badge at
the left with its tooltip, Scan group as an icon button, the short tabs at their width with the full
names in their tooltips, View, the search box and Filters on one row with Quality, Content,
Character and Sort kept on the full bar and hidden, the Filters menu the library's cascade on its
button (V89A-DW: the rows handed to `NS.ContextMenu` captured, one submenu per dropdown with that
dropdown's own rows, single-select rows radio and Character's keepOpen, each tick read from and each
pick made through the dropdown, the count and tooltip in step, a control the tab does not honor a
disabled row, no button and no menu without the library), the menu closing on a second click, hide,
minimize and the switch and on a press outside it (R5-DD: not on its button), the full layout taking
every control back (Sort to the tab's strip, feedback-10 spec §3), the one-line footer under the
ticker, and the filter state kept across a switch), `test_compact_modes` (the two layouts over one
engine, DW-C5, compact spec §5: the same drop set, the full table and the compact cards drawing the
same drops and headers in the same order on every tab, for test mode's samples and a simulated
dungeon and open-world run, under every View, Content, Character, search and Sort, with a group
collapsed, a drop expanded and your own drops shown; switching back and forth on every tab leaving
every verdict, trade state, inspect status, feed count, history entry and send as it was; and every
test-mode state on a compact card saying what its full row says: the verdicts, trade words, ask
states, inspect freshness and worn levels on Drops, your own drops' Offer and `Upgrade for N` among
them (and no countdown on the card, feedback-10 spec §2), and every outcome on History),
`test_window_group` (the Drops table: every cell's text, glyph, tone and reason tooltip for each
verdict, trade, inspect and ask state (one tone per verdict in Me and Them, the arrow first;
`ActionTone`, Offer's cyan; the Type column's every value; feedback-4 spec §0, §1, §3, feedback-6
spec §2), the merged Me and Them cells, the column sets and the entry order, then the table built
headless: pooled rows, collapsing headers, the item button's tooltip, link and dressing room, the
item tooltip beside the window group, level with the row, else left of it (AD-92-DW), the Ask button, its repaint and its tone by
state, the gray `No action` (`ban`) with its reason where there is no ask (feedback-11 spec §1), no
row dismissable, the Type column after Slot, the shed order (Trade window among it), the Trade
window column on every drop (another player's an estimate, its bar, the row taller by the bar's
room, the countdown moving each second, feedback-5 spec §1), the hand-off to the compact cards, the
filters, the empty state and its two buttons centered as a pair (feedback-7 spec §4), and the
filters' empty line), `test_drops_layout` (the Drops table's geometry, split from
`test_window_group`: every column shown at the least width, 1080, and neither tab shedding there,
the search box spanning from Character to the bar's edge, the gold column labels, the 84px Actions,
each drop row's muted-white chevron and indent under its header and the header's gold chevron, the
Trade window column pinned to its widest `MineCells.TradeWindow` answer plus its padding, 76,
feedback-4 spec §4, feedback-5 spec §0, §4, feedback-6 spec §0; every action button's icon and word
fitting its width, feedback-7 spec §1, `No action` in the 84px `ASK_W` and the Offer panel's 80px
`PANEL_BTN_W` included, feedback-11 spec §1), `test_side_cells` (the Me and Them cells, feedback-6
spec §1, DW-F1, pure: every verdict kind, two worn items, an empty slot, every inspect state, your
own drop's `Upgrade for N` and `No upgrades`, the merged tooltip with its gear grid (two worn items
two rows, the arrow on the replaced one, a slot worn empty its own row) and History's verdict alone;
the dual mark on two worn items both read, a mark per item in its own tone, and every case that
keeps one (feedback-21 H7), a drop judged against one of two worn items or a bag item among them
(feedback-21 R5); the Offer panel's Their eq (`SideCells.Candidate`, feedback-7 spec §0) in every
candidate state and at least Them's width; then each column's width measured over every kind at the
harness's character measure (the dual mark's longest realistic cell inside them), the shed order,
and the cells painted headless on the Drops table, a dual mark too wide for its cell painted as the
one mark, R5), `test_detail_card` (the detail card: the header's chips, both comparisons, the trade
box and the actions with their reasons, state by state, then the card built headless: the row click
that expands it inline and moves the rows below, one row at a time, a reason on every line, each
action through its host handler, the first action's `No action` with its reason where there is none
(feedback-11 spec §1), no Hide this item, the card indented with its row, Offer (cyan), `Upgrade for
N`, no Looter row and a row per member it upgrades on your own drop, a looter who left the group:
the Spec row from the drop's kept read, `not in your group` without one (feedback-21 H2), the card's
marks as the table's glyphs in the monospace face, the titles' muted gold and class-colored name,
the Stats row's colors and the Replaces row's item level first and quality color (feedback-21 H5),
the Item level row's dual mark, composed and painted (feedback-21 H7), and the Edit message box),
`test_mine_cells` (`NS.MineCells`, pure: the countdown and the Trade window cell, exact and
estimated, another player's naming its looter, ending soon in tone and tooltip only; the candidates
ranked with their judgment, the buttons' lifecycles and tones (`ToneState`), the Trade button gone,
every state of every action look table carrying a shipped icon and the detail card's actions wearing
their state's (feedback-7 spec §1), the strip's summary and its short compact form, Post my
tradeables' lines, the Offer panel's header and its dock), `test_own_drops` (your own drops on
Drops, feedback-5 spec §2, DW-E2: always listed; Trade's `Yes` with the upgrade count in its
tooltip, Them's `Upgrade for N` and its grid ranked by gain, the looter's gold `[YOU]`, Trade's `No`
in red (feedback-7 spec §2), the keep? rule's `Hidden` until the Offer panel is opened, Offer toned
by the furthest offer sent and `No action` with the reason where it cannot be traded (a dash until
feedback-11 spec §1); then the table, the detail card and the compact card painted headless),
`test_tip_marks` (the tooltips' verdict marks and lines, feedback-6 spec §3, DW-F3: `NS.TipMarks`'
escape strings, the TGA size, each mark and its fallback without the media library, the class and
quality colors, the non-wrapping line added unwrapped, `Upgrade for N`'s grid rows ranked and
colored with the lower of two rings named; the gear grid, feedback-7 spec §3: the arrow cell's glyph
and number in the verdict tone, a member's rows, the columns' widths and gap (`TipGrid.Columns`), a
grid painted headless as columns on reserved lines with the glyph in the monospace face, and
`Compat.TooltipLeftLine`; and audits that no column tip, `L[]` string or test-mode tooltip on either
tab in either layout carries → ▲ ▼ ≈ ⊘ or ⊕; DW-F5: the arrow texture, the drawn-width count, and an
audit that no text test mode draws in the default face, on Drops, the detail card, the Offer panel
or History in either layout, carries one; the tooltip rows, feedback-21: `TM.Row`'s `• Label: value`
and its nil value, `TM.Hint`, `TM.BULLET`, one row-shape case per builder family, and an audit that
every tooltip test mode attaches is its title, rows and grids, then only a closing hint),
`test_glow` (the upgrade glow, feedback-21: `Glow.KindOf` on every verdict shape and your own drop,
and no glow on an upgrade whose trade is not Yes or Likely, feedback-22, the headless `glowKind` and
each glow's `enabled`, each style's arguments through a fake LibCustomGlow, no library call on an
unchanged repaint and a restart on a setting or a size, the drawn color with and without Use class
color (the player's class, the swatch's alpha, the swatch for a class with no color), each of the
three surfaces' icons, the toast's never, a reused or unused pooled row losing it, a glow row's
write and a profile copy re-applying), `test_icon_style` (every item icon's look, feedback-21 G11:
the H6 defaults (0.1 cropped a side, the Solid flat edge 1 pixel thick (the skin's, R3-FIX; the
stored pick is 2), black, drawn without LibSharedMedia too), Solid registered with LibSharedMedia at
load, a stored zoom under Core's ICON_CROP drawing game icon art at 0.08 with no border and no frame
made (R11), the slider starting at 0.08, a Ka0s glyph drawn whole, the zoom's crop and its clamp, an unchanged repaint making no call, a row's write restyling every button made so far (one
showing nothing too), the border's child frame made on first use with LibSharedMedia's texture,
Solid's flat edge or the tooltip's edge, its size and swatch, Use class color (the player's class,
the swatch's alpha), Color by item quality (the cached item's quality color, an uncached link's own
color, the swatch's mode for no quality), the Drops row, its Me icons, the detail card's header, the
compact card and the toast styled live, the glow's frame level over the border, a profile copy
re-reading it, and the edge's pixel size from LibKa0s-Core-1.0's `PixelSize`, with its count in UI units
without the library, RV124A-DW), the ten skin suites (the skinning rollout, DW-01 to DW-04, the skin fonts run's two,
the full skinning run's `test_skin_flip` and `test_skin_host`, and round 5's `test_header_band`):
`test_skin_setup` (the seam: the owner and its facade, the twenty-five `dw.*` owner tokens at Ka0s
Default's pixels and their follow tokens elsewhere, `C.TONE` refilled in place, the eight `skin.*`
rows, `/dw set` on a skin, an exception and an override, the write seam, the Skin tab's place, one
pick one repaint, the profile's skin applied after AceDB and on every profile event, the factories
built for the owner, the TOC's place and EllesmereUI, and the degraded facade), `test_skin_chrome`
(the window's pixels under Ka0s Default, a switch repainting every surface and the cells' tones, the
font size held across a switch, the verdict glyphs in `font.mono`, the shown toast's repaint, the
token escapes, the quality colors as the skin's `q.*` tokens (Ka0s Default's the client's own) and
the degraded window), `test_skin_flip` (the color and shadow companions, step 11 on stored partial
profiles, the record through every Defaults path, and what the border, the glows and the tables draw
on a skin switch), `test_skin_host` (the button, tabs, head band, hover wash, footer and title bar
on the library's primitives), `test_header_band` (R5-WIN: every window's header on the band S.Shell
lays, at its inset in a 1 and a 2 px edge, the main window's bar taking the band's rect, the
minimized window the band and its edges, the Offer panel's and the Edit message box's title and
close on the band's middle and their content below it), `test_skin_hud` (the icon border's
companion: on by default, the stored style and thickness unread while it is on, a switch restyling
every button, a skin's None, the stored swatches kept, the composed row and its dimming, the
degraded load; migration step 10 running once per stored profile, keeping a later pick, idempotent
and sentinel-free, handing the library an unseeded companion with `{ companions = true }`),
`test_skin_picker` (the first-run picker: its row and spec, an unseen profile showing it, the login
fuse, the stand-down and stand-up, the combat hold, the off and perf holds, a new or reset profile,
who marks it seen, preview, Apply, the close's put-back, the gear, the preview (R6-PV: test mode
entered at show with the window hidden, the eye's toggle, every close's restore, a shown window left
alone, the player's own test mode kept, the combat refusal, no window the stand-down's close leaves
for the stand-up), a pending preview on a stand-down or a profile switch, the one-time skin notice
refused in combat held on a flag for the combat edge with no timer and dropped by the stand-down
(F-001), and the degraded load),
`test_skin_settings` (the pages' own AceGUI widgets painted past the proxy and restored on release,
the Situations placeholder's undo and its cells following a switch and Ignore settings panel, the
Profiles tree, the degraded load, and the tool windows owned by this addon), `test_skin_outline`
(the Font outline: `skin.outline` written only through the seam and the row, applied at load, on
every profile event and on its own write) and `test_skin_verb` (`/dw skin`: the first-run spec
whatever `skin.pickerSeen` says, refused while disabled, the combat line and the library-absent
line), `test_table_font` (Window › Layout › Tables' font block: each key stored and drawn on both
tabs in both layouts, the defaults keeping the skin's look), `test_offer_alone` (DW-07: solo,
followers and a delve companion read No action, the panel will not open and every send refuses; a
player joining brings the Offer back; a test drop keeps it), `test_layers` (frame-layering, item
030: the one `NS.Constants.LAYERS` table's strata keys and level order, then every frame class
through the kit's frame-layer recorder, which `tests/wow_mock.lua` installs on every instance: the
window MEDIUM, toplevel and clamped, the Offer panel in the window's strata at W+1 docked and W+30
floating, the compact Filters menu the library's shared menu at FULLSCREEN_DIALOG with no dropdown
moved, the Edit message box DIALOG at W+40 and toplevel, the toast HIGH and toplevel
(LibKa0s-Toast-1.0's T5 tier, `LAYERS.STRATA.ALERT`), an item button's border explicit at +1 under
the glow at +2, and a static scan for strata literals and absolute levels in `core/`, `modules/` and
`settings/`), `test_drops_strip` (the tab strip, Drops and History, the retired `mine` opening
Drops; the Drops summary on the window footer's left line counting your listed tradeable drops, its
filters applied, collapsed or not, its next expiry moving each second and keeping the ticker
running, Post my tradeables and Scan group marks through their handlers, a repaint that changes
nothing re-binding no mark, and compact's summary shortened with the same marks; feedback-5 spec §3,
DW-E3; feedback-7 spec §4; RX-24), `test_footer_row` (the window footer on the library's lines and
marks, RX-24, WowAddonStandards v2.110.0 *The footer*, anti-pattern #118: the footer is W.Footer and
nothing of the host's is laid over it but the line's tooltip host; the pure `LineText` and
`LineTip`; the words through `foot:SetLeft`, the tab's info then the status, in both layouts and
following the tab; each tab's marks right to left with a tooltip, Post only while something is
tradeable, each doing what its button did; the pure `FoldState` and `FoldAll`, the toggle's words
and mark, both directions, on both tabs in both layouts, off with no header, each tab's collapsed
state its own; the grip in the footer's corner, the marks clearing it, locked hiding it),
`test_offer_panel` (the Offer panel opened from your own drop's Offer, built headless: docked beside
the full or compact window on the side with room, the candidates ranked with Their eq in the Them
look (both worn items from the read), no class bar and every second row striped, every part's reason
tooltip (Their eq's holding the old pill's explanation), Offer and Announce to group through their
host handlers and toned by whose move it is (Offer cyan, Offered yellow, Retry and Announce red), a
member it is no upgrade or equal for showing the gray `No action` with its reason (feedback-11 spec
§1), the Edit message box, closing, the Offer button's toggle from a row, a compact card and the
detail card (feedback-21 H4), its body tooltips beside the window group and its footer's and the
Edit box's attached above (AD-92-DW); then the host handlers Post my tradeables (its lines paced, the
first at once and one each 1.5 seconds, none after a stand-down, a mismatched stored channel said once:
DW-6), Offer and Announce),
`test_row_tooltip` (the seam onto LibKa0s-Tooltip-1.0, AD-92-DW, on the kit's fake screen,
`tests/_kit/mock_screen.lua`: the body rule's TOPLEFT 2 px past the window group's right edge, else
its TOPRIGHT past the left edge, level with the row's top, at each frame's scale, the row a cell
sits in, the docked Offer and Rolls panels in the group and a panel's own rows on its side away from
the window, a window row flush beside the window when that clears a short Rolls panel and beyond the
panel only where it would overlap it, on either side (AF-DW-TIP), the fallback above the row on unreadable geometry or no room; the chrome rule centered
above a control, below without room; then every cell, button and header of both tabs, a column
label and a tab; through the library's `PlaceOr`, a row's item button opening its item tooltip beside the
window, and an item tooltip that grows after Show placed again at once and on the next frame (a hidden one
not), the Rolls panel headers' too, `FollowGrowth`, RV124A-DW), `test_tooltip_placement` (AD-92-DW: every widget `Window.AttachTooltip` hooks,
classified body or chrome by the file that built it, each hover calling its class's placer owned at
`ANCHOR_NONE`; the Insights charts' `host.group`; a source guard holding the addon's code to no
cursor or corner anchor),
`test_sample_names` (FB2-DW-01, LibKa0s#104: no `Sample`/`Mock` name word in the addon's own
code, a planted one caught, no looter named by a string literal of any shape (docs/test-sim/2026-12-14
TS-1), the simulator's group and raiders the seed's `SampleCrowd`),
`test_real_name` (RV-DW, LibKa0s#138: test mode's tabs, full and compact, and a simulated dungeon and
raid draw no trace of the player's real name or realm under the kit's real-name guard, installed
before any file loads; the sample "you" keeps your real class; no sample without the library),
`test_test_mode_data` (test mode's sample data, pure: every Me and Them verdict, trade estimate,
inspect state, ask state, countdown and candidate status covered by the data, over pool items that
keep their slot and level, the worn items the nearest of their slot, an empty pool giving none;
feedback-17's realism: each group the size its content brings (five, twenty, twenty-five), the
session's eight groups and forty drops, the sixth boss's six the item kinds of issue #13 with
their collection verdicts, no inspect and the pool's item of each kind before a stand-in, its five
more a lockbox, a container, a reagent, a tradeable quest item (Quest item on Retail, Darkmoon card on
WoW Forever) and a catch-all item, each feed-only with its kind word (TS-3, DW-26B), the same five in
History, and History past the weekly strips' limit but never past Keep history for (docs/test-sim/2026-12-30),
and
History's world boss with a mount and a pet, History's thirty groups across every content
within the default 90 days, each group one real place whose loot is that boss's or dungeon's at the group's
difficulty, the keys' loot read at Mythic+ 10 with the journal's preview put back; the sample
characters, LibKa0s-Sim-1.0's per client, the others and the alt its seeded crowd, numbered
placeholders without the library, Forever's nine classes and places; feedback-19's off-spec
samples: every off-spec verdict, an empty slot, a bag item and a worn one, askable only for an
upgrade or a sidegrade (each tradeable, so a downgrade's No action says it is not an upgrade), a
wrong armor type left Can't use, an Offer candidate's
off-spec ranked below main-spec upgrades and above a downgrade, History's asked and received
off-spec entries (none in the alt's group); the History sample with every outcome and the stamps a
live entry carries; each member's class, spec and GUID, DW#20), `test_test_mode` (test mode live:
`AddTest` and the test feed filled from the mock journal's pool (`seedGearJournal`) and emptied with
test mode, while the pool loads, with no pool at all, by combat, by the stand-down and by Reset all
settings, with nothing left on after the first-run picker's preview (TS-5), the Test mode row's
default `false` the library's own (OptionsComposeMaster minor 2) and its set taking a value; the History
tab's samples never written to `global.history`, and built on their first read rather than in the start's frame, once (test and sim re-look 2026-12-26, TS-1); the window built headless with every sample drawn
with a real icon, a reason on every cell, the TEST MODE text and banner, your own samples on Drops;
feedback-18's Me: with your real gear all at 999, every sample's You in both layouts is its own worn
gear, the first slot the item its detail card replaces; feedback-19's drawn Me cell cyan with the
spec's name and its detail card's Spec row; feedback-22: the unique ring on both sides, every short trade reason, an upgrade that glows and
ones that cannot; the item kinds' collection words; no button label or Trade window cell ending in
an ellipsis; Ask and Post my tradeables printed, never sent; the sample roll in Rolling now and a
History drop with rolls), `test_compat` (the compat seam: the
secret guards on both load paths, the localized duration decoder in three client languages, the
tooltip line reader, the trade window's items and partner, the row menu, the optional-addon probe
`IsAddOnLoaded` (DW-P20), the Pawn seam against a fake shaped like Pawn 2.13.6 (its `PawnIsReady()`,
the scale asked by spec index, the unenchanted value; feedback-21 H1; the scale you show, a custom
one first, R4), and each shim's fallback with its API absent), `test_compat_client` (DW-FP02, on
each kit profile: the client helpers and their library-absent stub, `ForClient`'s tokens, the whole
character name and the character key, the talent tree and the role through LibKa0s-Role-1.0 over
`db.char.role`, the inspect spec's `C_SpecializationInfo` rung, and a `NS.FEATURE_EVENTS` row
registered and replayed only on the client its `clients` names), `test_compat_collect`
(`core/CompatCollect.lua`'s collection reads, issue #13: each member's answer, its API absent and a
secret answer, the recipe's known line by its whole text, a curated sample's link by its id
(`ItemLinkByID`, DW-CAT6), the seam wrapping every member, and no other file naming the APIs),
`test_compat_loot` (`core/CompatLoot.lua`'s loot history and roll reads, DW-FP13, on both kit
profiles: a drop's roll table field by field, a secret field, row or list degrading that field or
row and never the table (Review Focus 2), the drop key under either client's name, `LootHistoryDrop`
unchanged as a view, an encounter's drops, the history clock, your open rolls and a roll's
bind on pickup flag, the seam wrapping every member, and no other file naming the APIs),
`test_text_parse` (the pure text parsers of `core/TextParse.lua`, the localized strings passed in,
and that the module reads no global), `test_constants` (the game-data tables; the class lists, the
verdict kernel, the off-spec pass, the scorers, the item facts and the collection verdict are
LibKa0s-Verdict-1.0's since the Item Search split, pinned by the library's own suites; the golden
suite below pins this addon's read of them), `test_offspec` (feedback-19 spec §0: the off-spec pass's gate in this addon,
Retail's alone through `C.FEATURE.offSpec`, with its rows, template and words),
`test_verdict_setup` (`core/VerdictSetup.lua` and `core/VerdictViews.lua`: the one instance and its
client, the vendored Verdict 6, VerdictFacts 3 and Sim 9 minors, no debug line built while logging is off, `PlayerRole` the one host read and every other the
library's at the call, the events as `NS.FEATURE_EVENTS` rows read from `EventsFor` of both clients
that the replay reaches (each event the instance registers has its row on the client, no row is dead,
and the stand-in has none), the lazy stand-up at OnEnable, the quiet first gear read, a gear event
before it announcing, and `GearChanged` after it, the stand-down, the
collection change, the client named on every kernel view (a client the caller names kept), the off-spec
gate (`offSpecGear` handed to the kernel where `C.FEATURE.offSpec` is true alone, the class list in
force never deciding), the scorer from the settings, the
Comparison rows and the stand-in's surface), `test_offspec_cells` (DW-O1: how
off-spec looks: the `offspec` cyan, the verdict cell through `WindowCells.Verdict`, the Me cell from
the off-spec baseline, the compact line, the marks' tone override, the detail card and the History
snapshot and card, the filter bar and the legends; a Can't use with no off-spec pinned unchanged),
`test_offspec_ask` (DW-O2: the `askOffSpec` template's pick, text, row and editor, {mygain} from the
off-spec result, the Ask button's tooltip, the toast and auto-ask, main spec first),
`test_offspec_offer` (DW-O3: an off-spec Offer candidate ranked after every main-spec upgrade and
equal, its Their eq cell `311 ▲14 Holy`, Upgrade for N and keep-hidden staying main-spec only, and
the Offer whisper's {gain}), `test_quality_gate` (the
minimum-quality gate: each mode, the floor, empty slots, ties, both overrides), `test_situations`
(the situation classifier's truth table for every key, the per-situation settings and their spec
defaults, the six re-evaluation events and the stand-down), `test_loot_spec` (DW-7: the loot-spec
reminder's pure decision, the spec reads nil on WoW Forever, once per run entry, held through combat,
a simulated entry reminding once through the seam's LootSpecID, marked `[sim]`, and silent with the row off or no other spec to name (docs/test-sim/2026-12-14 TS-3), secret answers from the three spec reads (the kit's `T.secret`) reading nil and never reminding (TS-9), no row on WoW Forever), `test_trade_rules` (the trade estimator:
every row of the Estimate table in order, the trade window, the rule per situation and the owner's
override map), `test_messaging` (the messaging core: token expansion, the length limit, the one-ask
guard, queueing under restriction, the flush order, cancel and a failed send's retry, and
`FurthestState`, the furthest state any ask of a kind reached for one drop), `test_restrictions`
(the restriction tracker: each restriction type's reason and what it blocks, the priority order, the
chat lockdown, the combat edges ahead of the client's flag, the event's numeric, boolean and secret
payloads, `RestrictionChanged` and the stand-down), `test_roster` (the roster: solo, party and raid
tokens, the realm normalization, resolving by GUID, Name-Realm and bare name, the same-name tie
settled by classFile and by the player's realm, the re-read on a miss, the shared
`GROUP_ROSTER_UPDATE`, secret unit answers and the stand-down), `test_collect_feed` (DW-CAT3: a collectible through the feed: judged by its
collection verdict, no looter inspect, no Them and no candidates, also through the trade
re-estimate; the trade estimate's `collectible`; the trade sweep dropping someone else's and keeping
your own; `newCollect` through the quality gate's override; the collection events coalesced into one
re-read that re-judges only a moved verdict, the regen pass for `collectUnknown` alone, a learned
appearance, the stand-down's cancel and `RereadCollections` the cache's one writer; and the refusals
at the edges: Asks (`Asks.Preview` refusing as `Asks.Request` does, F-004), the Offer panel and
`/dw offer` (a bag collectible refused before it is adopted, so no drop is added), auto-ask;
`NS.PressAsk`'s refusal in words, and a refusal with no words printed as one localized line with its
raw key in the debug log only (F-004); and an Always watch drop of no kind staying feed-only once the lists
change, with no looter inspect), `test_item_lists` (DW-CAT5: `NS.ItemLists`' `ParseId`, Add, Remove
and List, the refusal of an ID on the other list both ways, every write a whole copy through the
seam, `/dw whitelist|blacklist` and their refusal while disabled, `/dw get` and a named reset; Never
watch hiding gear and winning an overlap, Always watch showing an item of no kind as a feed-only
`unknown`, passing a kind turned off and the quality gate, never the situation gate),
`test_item_lists_panel` (Drops › Item lists: the tab after Items, its secondary strip and healed
pointer, the IdList's entries, candidates and writes, a refusal raised, and the page's Defaults
keeping both lists), `test_flush_notes` (LibKa0s#127: no note on Messages › Templates sits
flush on its control, through the kit's `T.flushNotes` asked with the build's own spacer record, and
the Columns note, the Item lists description and the situation table each take `ROW_VSPACER`,
where a copied 6, 6 and 4 stood), `test_save_boxes` (options-ui-§36, LibKa0s v1.151.0: a template is stored on
Enter or Save alone, unsaved text outlives a refresh and a redraw, a refused one stays, a profile
change, copy and reset drop it, a token chip's text is unsaved, Escape puts the counter back, and Reset
templates drops unsaved text), `test_confirm_combat` (options-ui-§2, LibKa0s v1.130.0: in combat Reset all
settings' button and General's Defaults, Purge history… and each confirmation's Yes, Keep history for's
included, show nothing and write nothing, with the library's gray notice once and each act's `Cfg` line;
out of combat each acts as before; `/dw resetall`'s Yes is not refused), `test_collect_cells` (DW-CAT3, pure: `NS.CollectCells`' words, tones and
tooltip, the `WindowCells.Verdict` and `Them` hooks, the merged cells with no gear part, your own
collectible's Them and Offer, History's stored verdict, and the refusals: the Ask button, the ask
template's transmog fallback, the toast, Post my tradeables and the glow; a tier token not refused;
DW-28: a crafting reagent's one `Kind: Reagent` row in the item tooltip),
`test_collect_surfaces` (DW-CAT7: a collectible's Slot (its kind) and Type (a recipe's profession)
cells, a kept token's Type a dash, the detail card's chips, FOR YOU and looter boxes, the History
row and card from the kept verdict, the item tooltip's Kind rows, the Drops strip's `n new`, the
compact cards with no ⊘, the diagnostics' `collect:` lines, and the View's New to my collection
beside the other values' answers and its `feed.view.newCollect` row), `test_tier_token` (DW-CAT4,
TT-1: a token's slot by rung, the curated table, then its Use text, else a tooltip line matched by
its whole text, then a slot noun in its name, else `any`, in that order and in the enUS locale
table's words; the tooltip not read when the table answers; a Use text's class phrase making a token
with no class line; an omni Curio told by its name and judged in any slot; a use spell not loaded
yet waited for, re-read on SPELL_TEXT_UPDATE and given up after MAX_LOAD_TRIES; the concrete-slot
verdicts against what is worn there (upgrade, sidegrade, downgrade), another class's token `cantUse`
and an unread slot `unknown`, a token judged in any slot folded to its best tier slot and another
class's Curio `cantUse`, who may use a classless token from its kept `tokenUsers`, the scorer
skipped with the opts and the facts left untouched, the looter judged on their own class and gear, a
token through the feed, the drops diagnostics' token line, the minimum item level, and the Slot,
Type, Makes and Me cells), `test_item_read` (BUG-1 and BUG-2 of the M8 feedback, DW-80: the
reproduction with realistic 12.x links per loot source and each hypothesis proved or refuted, the
merge keeping the most complete link (loading and hidden drops included), `libs/LibKa0s/VerdictFacts.lua`'s link
detail, better link, identity, effective level, location reads and quality, the bag match by
identity, an own drop read from its bag item, the `drops` diagnostics line, and the real game
tooltip: bag slot, worn slot, link, and the addon's line after the game's), `test_gear` (the gear
snapshot: each worn slot at its current level, empty and loading slots, the candidate's class, spec
and hand flags, the per-slot qualities, the owned best per slot with pairs, dual wield, held off
hands and Titan's Grip, tier tokens and secret links left out, the candidate judged by the verdict
kernel with and without the bags, the throttled rebuild and `GearChanged`, a bag event in combat
deferred to its end, a bag-only rebuild keeping the worn slots, bag items with no slot plan never
asked of the item facts, the spec event, the quiet first read, an item still loading, and the
stand-down), `test_loot_parser` (the loot parser: every `LOOT_ITEM*` variant, self and third person,
single and multiple, bonus roll and pushed; same-realm, cross-realm, hyperlinked, colored and
unknown looters; the upgrade and crafting echoes rejected; non-receipt lines and non-item links
ignored; secret text, a secret GUID and secret, empty or absent globals; globals rewritten at
runtime and rebuilt; a deDE client and positional arguments; the event's sinks, counters and twelfth
argument, a failing sink's raise surfacing after the later sinks ran (DW-2); and the stand-down),
`test_run_isolated` (`NS.RunIsolated`, DW-2 and DW-3: every handler runs and the first error is
raised after; the roster's change sinks and the feed's removal sinks; a raising first stand-down or
stand-up step leaving every later step run), `test_inspect` (the inspect broker on the mock's clock,
`advance(seconds)`: one inspect in flight, the 2s spacing, the priority order and a raised job, the
ready timeout and its one retry, the range and identity waits, `CanInspect` false and an offline
member, incomplete and nameless links retried and kept, the tooltip level, the fast path and its
hidden-slot guard, a read with no data (cleared before the read, or a moved unit token) re-queued,
failed or dropped and never stored as `fresh`, a foreign inspect before and after the data arrived,
anyone's `INSPECT_READY` read, the combat park, the open inspect window, the TTL, the invalidation
and its echo guard, the roster prune, the warm-up and `Scan`, the candidate judged by the verdict
kernel, `InspectDone` after the items load, one debug line per job, secrets, and the stand-down),
`test_feed` (the feed: a member's drop judged for you, its looter's inspect asked for and their
verdict and trade arriving with `DropUpdated`, the read kept on the drop once its looter leaves the
group, through any later re-judge (feedback-21 H2, R4); the trade re-made over time, a group drop
past its window turning `no expired` on the sweep, your own drop taking the timer's `yes` and then
`no expired`, a timer moving it off `no` asking for its candidates, a BoE drop keeping its bind; the
dedupe across chat, the encounter loot event and the loot history in either order, by GUID or by
name, a GUID learned from a later source, two copies and another looter's copy kept apart, the
window's end; the loot history taken once with a winner; the grouping by trash, a kill's loot
window, a wipe, an earlier encounter's late loot, a keystone run with its chest, the open world; the
gate order, the situation hiding a drop before its item loads and the quality gate before any
inspect, the upgrade override, the stored quality settings and a situation's mode; the pure filters
row by row and the relative item level; an item still loading and one that never loads; your own
drop with its trade by your verdict and every member a candidate, no inspects for an untradeable
one, pushed items; `GearChanged`; the score retry and its limit; `Add`, the test feed and `Clear`;
the cap; secret payloads; the stand-down; and the DRW-19 split: the judge (`modules/FeedJudge.lua`)
and the re-judge path (`modules/FeedRejudge.lua`) their own modules, FeedJudge before the feed and
FeedRejudge directly after it in the TOC, each file under the feed's 1100-line split point),
`test_pending` (`modules/Pending.lua`, DW-FP14, on
both kit profiles: an open group-loot roll opening one item, a changed table sending
`PendingChanged` once, a winner handing its final table to the feed (`rec.roll`) and closing the
item, a chat receipt that came first taking the roll by merge, two identical items on one encounter
kept apart with their own tables and roll popups (Review Focus 1), a reload mid-roll rebuilding one
item whose winner makes one drop (Review Focus 3), everyone passing lingering 60 s with no feed
record, the quality gate keeping a drop out, the 1 s ticker alive only while a roll is open, and the
stand-down; since the M4 review also a history clear during an item load, a closed roll releasing
its popup, a cleared history detaching open items, and your verdict judged again on a gear change
and on the score retry), `test_pending_ml` (`modules/PendingML.lua`, DW-FP18, on both kit profiles:
a slot at the group's loot threshold opening one `ml` item that a re-opened corpse does not
duplicate, the hold at `GetLootThreshold` and not the master-loot confirm constant (a Rare under an
Uncommon threshold held, an Uncommon under a Rare one not, Uncommon when unread; rolls UX RX-03), a
receipt inside 600 s assigning it with `askedML` on the drop, a late or other receipt assigning
nothing, nothing pending for the master looter, expiry at 900 s and on leaving the group or the
instance, nothing from the loot window under group or personal loot, and the stand-down),
`test_ask_ml` (the master-loot ask, `askML`, DW-FP19, on both kit profiles: one press whispering the
master looter once and the one-ask guard refusing a second, queued under a chat restriction and sent
on the lift (and canceled when its item is assigned first), refused when you are the master looter,
when it is no upgrade for you and when the master looter is offline, the whole two-word name as the
whisper target on Forever (Review Focus 4), the received drop's History entry reading `asked` while
a feed drop with the pending item's id stays untouched, auto-ask never sending it, the Edit message
box with `editFirst`, and the diagnostics line), `test_roll_cells` (`modules/RollCells.lua`,
DW-FP15, on both kit profiles: the open summary's counts in the state order, the won summary with
the winner's choice and number, the rows' order (the winner, numbers high to low, chosen without a
number, waiting, pass), a nameless row kept as `?` (Review Focus 2), win protection marked only once
won, the time left on the history's clock and the grid a box flows its rows into),
`test_window_pending` (`modules/WindowPending.lua`, DW-FP15, on both kit profiles: the Rolling now
section above the boss groups only while an item exists and `rolls.show` is on, collapsing on its
header, keeping the empty state away; a row's verdict, summary and time left with no action for a
roll, a click expanding the roll table inline, the timer ticking and a won, ended or all-passed roll
saying so, a master-loot item naming its master looter and never reading Roll ended (DW-FP18
review); the compact layout's card; the resolved drop's Rolls box on its detail card; the row
tooltip's summary line; and the score and spec rows naming the scale each score used, through the
shipped card's `S.ScoreFor` calls), `test_roll_popup` (`modules/RollPopup.lua`, DW-FP20, on both kit
profiles: an upgrade roll marking GroupLootFrame1 from a side card anchored beside its right edge
(TOPLEFT on TOPRIGHT, 4 px, top-aligned) at the alert tier, two identical items on two popups each
with its own RollCells count line (Review Focus 1), the card flipped to the popup's left near the
screen's right edge (a popup's scale read too), four popups by the right edge with no card
overlapping a popup or another card, the window's skin (S.Shell, not the detail box), the card's
small `Drop Watcher` header (S.TitleBar as the window's bar, `HEADER_H` tall, no control, no mouse,
line 1 under it) and its height counting the header while staying shorter than the popup
(AF-DW-ROLLHDR), a lockbox's
kind in the neutral tone, the hover's every-roll tooltip (RX-07), a popup closed at once or with no
rollID drawing nothing, the disabled state and `rolls.popupMark` off drawing nothing through the
same one-way hooks, no key added to or changed on Blizzard's frame table and no second hook after a
stand-up, gamepad mode skipped, the Forever BoP wording (`Greed / Pass: you can't use it`, `Need:
upgrade`) beside Retail's, the simulator's stand-ins stacked one per roll, each stand-in and its
card carrying the test or sim strip on its top edge (RX-23), and a popup shown before its drop
reaches the loot history gaining its count line when the drop lands (DW-FP20 review); it sets the
mock's `__decorateUIParent`, so the owned cards' text regions answer), `test_feed_counts`
(feedback-2 spec §0: the owner's two-Yoke chat lines through the real parser and feed, the accented
cross-realm looter, both Yokes kept apart, the reagent and the altar hidden as in no watched item
kind and both Yokes by the kind rule with Equipment off, the currency and money lines never read as
loot; every hidden and refused receipt counted by reason, logged under FEED and reported in the
`drops` diagnostics section; the group headers' `2 drops · 1 shown` and the tooltip naming each
hidden drop and its filter, on Drops and History), `test_group_roster` (feedback-2 spec §3: the
roster snapshot's pure core, `Entry`, `Merge` (it only grows, you first, never the same character
twice), `Copy`, `Names` (the first few then `+n`, every name by default, class-colored, the realm
when not yours) and `TipRows` (the tooltip's `Group (n)` rows, five names a row, every member,
feedback-17); a feed group taking the party with its first drop and a mid-run joiner on the roster
event or with the next drop, its History group keeping it; the Drops and History headers naming only
the recorder (feedback-3 spec §4), and an older History group with no `Group` rows; test mode's
sample rosters are `test_test_mode_data`'s and a simulated run's `test_sim_e2e`'s), `test_group_place`
(feedback-3 spec §4, DW-B4: `GroupPlace`'s pure `DifficultyName`, `Parts` (with its roles and
`ShortNames`' LFR, feedback-15) and `Who`; Compat's `DifficultyName` and `KeystoneLevel`; the
owner's Timewalking drop through the real feed, its header `Gate of the Setting Sun · Commander
Ri'mok · Timewalking · 1 drop · Testchar` and its History group keeping the place and the recorder;
a group keeping the place it opened in; a key's end chest reading `Mythic+ <level>` after the run
completed; the open world's situation-word fallback; test mode's and the simulator's realistic
instance and difficulty names), `test_char_filter` (feedback-2 spec §4: the Character dropdown's
pure core, `Key`, `IconMarkup`, `Passes` (All passes everything, a drop with no recorder only All,
the session sentinel is you), `Canonical`, `Label` and `IsCurrent`, `Characters` and `Options`; your
recorder read live and unknown until the realm is; every drop record, test placeholder and History
entry stamped with who saw it; the dropdown after Content on every tab, multi-select, Current by
default on Drops and All on History (feedback-13 spec §0), the session tabs listing you alone and
History every recorder; History filtered by it, unknown only under All, a group it leaves empty with
no `0 shown` header in either layout (feedback-12 spec §1); `HiddenBy`'s `char` reason and its
label; test mode's alt group is `test_test_mode_data`'s and a simulated run's recorder `test_sim_e2e`'s),
`test_trade_timer` (your own drops' trade timer: the `TradeTimeRemaining` line read by its type and
keyed by item GUID, a line of another type ignored, the localized sentence decoded from deDE-shaped
globals without the line type, no line read as `no expired`; the match by exact link then item id,
one item per drop, a stranger's item, a member's drop and a test drop untimed, a moved item kept and
a removed one dropped; the three scan triggers sharing one throttled scan; the ticker slow while the
window is hidden, fast while it is shown and off with nothing live, one ticker for every item; the
warning once per item at the threshold with its message and chat line, at once below it, off at 0;
secret links, GUIDs and lines; and the stand-down keeping the warned flags), `test_trade_helper`
(the trade helper: combat refused before the range is read; a stranger, yourself, an offline member
and one out of range; the stand-down; every reason's tooltip line; `Open` and its missing API; the
diagnostics line), `test_asks` (the messaging edge: a whisper to the looter's Name-Realm with the
template expanded from the drop's tokens and one confirmation line; an empty slot's gain read as `an
empty-slot upgrade`, never the item level, its `+` dropped; the one-ask guard and `messages.oneAsk`;
an edited text over 255 bytes; a stranger, yourself, an offline member and a missing or secret
target refused; an offer to a candidate; a raising sender failed with its message and retried, a
secret error, no sender, the deprecated global fallback; a failure's words (`FailureText`, the
pressing button's one `Not sent:` line naming a mismatched stored channel, a raw error never in
chat; DW-1); the announce channel (a stored Party, Raid
or Instance channel refused `noChannel` outside that kind of group, and retryable; Post my
tradeables the same; DW-P17); queueing under a restriction and the flush on the lift,
`ENCOUNTER_END` and `CHALLENGE_MODE_COMPLETED`, one send every 1.5 seconds first in first out,
stopped by a lockdown mid-flush; cancel by a second press and when the looter leaves, and a queued
announce once it has no channel; test mode printing instead of sending; the stand-down),
`test_transmog` (the transmog-known flag: CanIMogIt answering first when loaded, its no-appearance
answer, a raise or a non-boolean falling back to `C_TransmogCollection`, and the source named; the
item facts reading through it; the ask template picked for a drop (the plain ask for a gain, the For
transmog ask only with `messages.transmogAsk` on and the look known missing); its default text and a
request that names it; the detail card's `New look` and `Look known` chips; the Ask button and the
card's actions offering it; the edge sending its text under the ask's key; its settings rows and
preview sample; the test mode placeholders; the diagnostics lines), `test_history` (the history: the
shape made in place with the retention row kept, the snapshot kept small, no group cap, 50 drops a
group and the safety ceiling (the oldest drops first, an emptied group with them), outcomes moving
forward only, an expired trade, declined set and cleared by hand, the trade match by partner then
item id and your own drops traded away; then the edge on the bus: a live drop recorded and a test
drop never, `DropUpdated`, a sent ask, offer or announce; a completed trade marking `received` and
the Ask button `Traded`, one given away, and an unfinished or changed trade marking nothing; Clear
history behind its confirmation (`History.AskClear`; the strip has none since DW-Q3); the
diagnostics line; and the History tab built headless: kept groups newest first, the outcome column
in the action buttons' tones (feedback-12 spec §0), a reason on every cell, a header toggle,
Content's This session, the row menu as the rows handed to LibKa0s-Widgets' menu at the pointer
(V89A-DWH), and without the library through the client's menu or at once, the empty line and
`HistoryChanged`'s repaint), `test_history_retention` (Keep history for, feedback-2 spec §5: the
labels, choices and footer, a group's age by its newest entry, Count deleting nothing and Prune
deleting whole groups; the row, account-wide with its listed windows; a longer window or one that
deletes nothing taken at once, a shorter one asking first with Yes pruning and No writing the agreed
window back, headless pruning at once; the login prune once per session, deferred, taken back by the
stand-down and armed again by the stand-up, Never delete keeping everything; test mode's ten-day-old
alt sample pruned by a 7-day window while the account's log is kept), `test_insights_filters` (the
Insights tab's rows and filters, issue #12, DW-N1: each facet's legacy fallback; `Options`, where a
dropdown counts the rows the other six filters keep, a row failing two counts nowhere, the pick is
kept at 0 and the head carries its count and choices; `Normalize` in ORDER with `keep` spared and
the input never written; the date ranges by the retention, the local midnights across a DST change,
each dropdown's order, the period and the closed label), `test_insights_stats` (the one stats pass,
DW-N1: every spec §1 definition on fixture logs, asks and offers from the stamps, the held outcomes
and the legacy trades, the success rate, the outcome rows, upgrades with the off-spec part, by
instance, by boss and per visit with its 2-visit floor, the most generous members ordered by count
and then by the latest trade's settle stamp, the gain from `got` against the legacy one, the days
and weeks, the heatmap's weekday and local hour (DW-169), the mixes, the empty pass, and each reducer seeing each row once in one pass),
`test_insights_rows` (what the tab draws as plain data, DW-N2 and DW-N3: the eight cards' figures,
hovers and tone with `IR.DASH` when there is nothing to show, the card grid at 4 and 2 columns,
`BarPlan`'s wrap at the full, a middle and the compact width, the period caption in the singular and
the plural, the empty lines, the heatmap's grid, and every section builder's rows and colors), `test_insights_sections`
(the chart sections on screen, DW-N3: the spec's order under its four dividers, a section with no
rows drawing its heading and one muted line and never calling its renderer, the two list panels side
by side and stacked in compact, the hover numbers, the heatmap's 168 cells following the filters, a second pass building no new frame, the empty
state hiding every section, a skin switch re-laying them out) and `test_window_insights` (the tab in
the window, DW-N2 to DW-N4: the `ownBar` plumbing that hides the shared bar and the footer's Sort
and moves the mode strips; the seven dropdowns, a pick and Reset; the cache, where an unrelated
repaint computes nothing, HistoryChanged and test mode off recompute, a HistoryChanged burst on
screen settling into one recompute 1.5s after the last, a pick at once and a hide dropping the
settle (DW-4), a resize lays out alone, a
hidden window computes nothing (combat start ending test mode) and the show draws it afresh, and a
skin switch recomputes the Quality rows' colors; the period strip and the retention; test mode
filling every card and section; the degraded loads without Charts and without Widgets; compact's
two-column cards and wrapped bar), `test_feed_restore` (the session is the login and the Drops tab
survives a reload, feedback-15 spec §0: the per-character session start an initial login sets, a
reload keeps and a zone change leaves, stable with no stored value; after a reload this session's
drops back in the feed under their History group's key, label, place and roster, dated by the client
clock, judged anew and linked to their entries, nothing recorded twice; an initial login restoring
nothing; this session's and this character's entries only, gone ones skipped, the newest
`MAX_DROPS`; restored drops never merging with each other while a live line merges in; the quality
gate kept and the situation gate and filters skipped; no auto-open, toast or automatic ask for a
restored drop; a drop asked for before the reload reading Asked after it; drops cleared from the
Drops tab (`/dw clear`, Clear on boss kill) staying cleared; the false Expired a live timer read
undoes, and nothing else does; This instance kept across a reload in the same situation and instance
only), `test_content_tabs` (Content per tab, feedback-15 spec §1: Drops offers This instance and
This session, History adds All, a value the tab does not offer refused; the dropdown's rows the
active tab's in both layouts; the one tooltip; Drops' This session from the stored login in the
client clock; the `feed.content` row's two values; step 8 turning a stored `all` into `session`, per
profile, idempotent), `test_toast` (the toast: the pure qualifier, someone else's upgrade for you of
`toast.minGain` or more (or into an empty slot, whatever the least gain) with a `likely` or `yes`
trade, and every reason it refuses, and the board 06 C texts, `empty` for an empty slot, the dual
marks on a two-item slot and the width they widen the toast to (feedback-21 H7), the scaled figures
(DW-05: 90 tall, DpsRace's new-best toast, every size times 90 / 74); then the edge: on for a new
profile and nothing built while it is off, a qualifying drop shown and painted and gone after its
duration, one at a time with each drop once, the queue's cap, a drop that turns likely on its
`DropUpdated`, the hover pause and its resume, combat holding it and `toast.inCombat`, a drop asked
for or gone skipped, the Ask button through the host handler, the sound, the drag only in test mode
with the point saved and Reset position, `toast.scale` applied live and at the build about the saved
anchor, the point saved in UIParent's units and unchanged by a scale change, a profile switch taking
the incoming scale (feedback-21 G10), test mode's placeholder toast, a simulated drop's toast
carrying the cyan SIM strip and never the amber one (TS-1), both strips solid at a low Toast
opacity (TS-1 of docs/test-sim/2026-12-31), a drop leaving the feed (a
clear, the cap's trim) taking its toast and its place in the queue, an Ask on a gone drop, no typed
`×` close mark when Core has no close mark (Ask in its corner, a right-click still closes; DW-P21),
no toast at all without LibKa0s (the seam's stub), turning the toast off or switching to a profile
with it off, the stand-down and the diagnostics line; and, on the LibKa0s-Toast-1.0 shell since
AT-A2, what the player saw before kept: a point saved before the shell placed with no migration, the
icon and Ask holding the countdown, a drop met in combat after a switch's Clear still held and
`toast.inCombat` turned on mid-combat showing the next, a toast held for combat coming back with its
full duration, `toast.inCombat` turned off mid-combat (by its row or a profile switch) keeping the
toast on screen up and holding the next (AT-A3), and the drops gone from the feed leaving the queue
on a shell whose `Stats` names no waiting keys; its edge cases run at a stack of 1, the
one-at-a-time toast), `test_settings_review` (what the settings review of 2026-12-30 added and changed: the toast's
opacity, sound and channel, each at the default what a toast did before), `test_toast_stack` (the stack, DW-T2, issue #14: at the default `toast.stack`
of 3, N qualifying drops give min(N, 3) toasts on frames of their own, each painted with its drop;
past the stack they queue under the queue's cap; Down and Up hang each toast under or over the one
before from the saved point; a closed toast re-flows the rest and the next waiting comes up; each
its own countdown and hover pause; the combat hold sending every toast back in order and bringing
them all again, and `Hold(true)` keeping the stack up; the two rows applied live (`SetStack`) and a
profile switch's incoming stack; `Prune`, Ask and the Ask repaint acting on a toast below the first;
the skin repaint of every toast on screen; test mode's placeholders stacking; the gap growing by
the strip's height while a simulation runs (TS-1); the diagnostics' stack
lines), `test_auto_ask` (auto-ask: the pure `DueAt` and the delay's clamp; then the edge: off by
default, a qualifying drop prompted for after the delay (the drop's toast, sticky, even with the
toast off) and whispered once with the ask template only on the click, the close mark declining it
(DW-5), the delay and least
gain read from the rows, an upgrade into an empty slot asked for whatever the least gain, a
sidegrade, your own drop or an unknown trade left alone and a later `likely` scheduled, held through
an encounter and due after its end, a loading screen or a new zone ending a hold with no Encounter
restriction left (and keeping it while one is, until its lifting after the world event; a lifting
with no world event keeping it), an encounter ending after the drop pushing it back, each cancel
rule (your own ask, the looter leaving, the item received, a drop gone or no longer qualifying when
due, turning it off, the stand-down), only drops from after it was turned on, the one-time notice,
test mode printing instead of sending and the diagnostics lines), `test_sim_core` (the simulator's
core: the seam wraps every Compat member that answers for the client and no pure one, a provider
answers only while a simulation runs and a live read skips it, the guarded sender prints `[sim]` and
never reaches the client (an ask through the real messaging edge included), no real inspect or
trade, each refusal and the line it prints, test mode refused while one runs, an event delivered to
the handlers its registration calls, the simulated Encounter restriction and lockdown, its timers,
the session-only history log with saved history untouched, a real drop or trade arriving while one
runs kept real and saved, a raising handler or stop step isolated so the driver and the rest of the
cleanup go on, a stop that takes its drops, groups, inspect entries and restrictions and leaves a
real drop, a queued ask canceled before the lift so it never goes out, the situation re-read, the
automatic stop on joining a group or entering an instance, and the stand-down), `test_sim_pool` (the
simulator's item pool and group: the journal shims and their absent answers, the world-boss flag,
the boss names and the keys' preview level set and restored, an `everything` read covering both
sides (feedback-17), each situation's side and difficulty, a read of every instance of the newest
tier at every difficulty with the player's selection restored, even when a read raises, no read
while the journal's frame is shown, the wait for `EJ_LOOT_DATA_RECIEVED` and its timeout keeping
what loaded, the class filter, the own-items fallback reported once, the stop ending a waiting
build; the pool's extras (its drops that are not gear, by kind, issue #13) and a kind with none
falling back to the curated samples once the client has them; the seeded random source, a party of
four and a raid of nine to nineteen with distinct names and GUIDs and each spec its class's, the
gear drawn inside the band from what the class can wear with the rest left empty and the off hand
empty behind a two-hander, and the group kept on the session and forgotten by the stop),
`test_sim_events` (the simulator's event drivers and its world: every `LOOT_ITEM*` shape written
from its GlobalString and read back by the parser, a reordering locale written in its own order, a
burst's size, your own lines and its looter from another realm; one line in eight from the pool's
extras and none moved without them, and `drop <kind>` reaching the feed judged for your collection,
with its refusals (issue #13); the roster, the situation and the announce channel reading the
invented party or raid while a live read sees the real world, and the stop putting it back; a
member's line, bare or Name-Realm, reaching the feed under their GUID with saved history untouched;
an inspect read through the broker's queue after the reply, never the fast path, giving the looter's
verdict, a failing member timing out and one out of range giving up, the reply delay replayed by its
seed; a pull's combat edge and Encounter restriction with the ask queued and flushed (printed) after
the kill, loot after a kill grouped under the boss, a wipe not counted, a keystone run's group and
ChallengeMode restriction; your own drops in your bags with their trade windows (the ending-soon one
closing) and the scenario's window; a simulated trade settling `tradedAway` and `received` in the
session's log with no real trade, and its refusals; and the stop ending the combat edge and the bag
items), `test_sim_scenario` (the simulator's scenarios, timeline and controls: the pure verb parser
and timeline; `/dw sim` through the real dispatcher with its status, usage and refusals, refused
while disabled, in combat and with test mode on; a scenario's pool, group, situation and window, a
raid sized by its argument; the timeline waiting for the pool, a step at a time, a run a few seconds
per step to its end, the stop and the stand-down ending a playing run; the SIM text, the footer's
`Simulating` line, the `sim` diagnostics section and the `SIM` debug lines; every Retail run
scenario's join reminding of the loot specialization once, marked `[sim]`, `world` and WoW Forever
silent, the real answer back after the stop (docs/test-sim/2026-12-14 TS-3); and the end-to-end
scenarios (spec §7): a `key` and a `raid` run headless, asserting drops parsed from the written
lines, your verdict and the looter's after the simulated inspect, the ask held in the lockdown and
flushed, auto-ask firing after its delay, your own drop's countdown, a simulated trade in the
session's log, saved history untouched and the real chat sender, inspect and trade never called;
and a whole session, every step, loot, a trade and a roll, then the stop, leaving `DropWatcherDB` and
`DropWatcherPerfDB` byte-identical, keys sorted, on both clients (TS-4)), `test_sim_e2e` (the sim feedback regression, DW-90: a scan failing any module that names a world
global the simulator answers, the seam wrapping every world read, the combat flags and the
GlobalStrings; every scenario run in the real solo, out-of-instance world, at the content's level
and outgearing it, with drops in the feed, your verdict and the looter's, a chat line per step, the
footer's `Simulating` and `Inspect n/n`, and rows on Drops, yours among them, under the default
filters, and the History footer's `kept for 90 days` with a shorter window that deletes nothing of
the fresh run and so asks nothing; the combat flags during and after the simulated fight, the loot
lines written from the GlobalStrings Compat reads, `raid1` as you and online in a raid, and Raid
Finder's instance chat; every scenario runs once in each layout, DW-C5: the full table with Compact
view when it auto-opens in a run off, and the compact cards with no piece of any card blank; and a
simulated key's auto-open is compact by default and full with the option off, the stored layout back
once the run is stopped), `test_sim_report` (the owner's `Loot: 2 drops` with one drop shown, DW-B0,
feedback-3 spec §0: the root cause reproduced, your own drop on Drops and nothing lost; the pure
`Place`, `Summarize` and `TipLines`; the panel row, its tooltip and the chat line; a Drops header no
longer counting drops of yours apart; `/dw sim loot`'s line; and the regression over every scenario:
each loot step's drops on Drops and hidden add up to its count, the minimum item level gate hiding
them all included; and the report honoring test mode's feed, `feed.showOwn` retired, feedback-5 spec
§2-§3), `test_sim_panel` (the simulation step panel's DropWatcher content, DW-04: the panel is
LibKa0s-Sim-1.0's, whose own suites pin its rows, states, controls, click-ahead, stale-click guard
and placement order; here the descriptor's presentation fields and nothing else, the step names with
their bosses and loot counts, each kind's tooltip and Start's and Stop's, the scenarios' names and a
raid's sizes in the picker, the done tick's texture, `/dw sim` and `panel` opening or toggling it,
the dock beside the window, also once a slow pool opens it, a drag writing nothing to the profile
and Reset position redocking, the stand-down hiding it, idle or running, and the panel pinned while a
session runs, with no close mark and off UISpecialFrames, both back on the idle panel and gone again for a
second session, TS-2 and Sim minor 8's `close = "session"`), `test_sim_checkbox`
(Master controls' Sim mode box, R6-SIM: the session-only row beside Test mode, the launcher's one
`NS.IsSimMode` / `NS.ToggleSim` pair as its get and set, ticking it running `/dw sim`'s bare verb
and unticking it stopping the sim, Reset all settings stopping a running sim and never starting one,
and the sim's listener refreshing the open page; R7-SIM: the box ticked while the step panel is open
and idle and while a sim runs with it hidden, unticked once the panel's own close hides it, an
untick stopping a run and closing the panel, and the panel's show and hide refreshing the open
page), `test_bindings` (the Show window key binding, launcher-§6: `Bindings.xml` held to
`NS.BINDINGS` by the kit's `Kit.assertBindingsXml`, its own category and no header, no default key
and no TOC line, the plain hidden `AnyDown` button, one press per toggle, the two labels, and the
button on a library-less install; and General → Keybindings, options-ui-§20: the strip's last tab,
its rows and labels, a key bound through it with `Kit.keybindThroughTab`, a key set elsewhere
repainting it, the one key button and Clear with a second key counted on it (`F7 +1`,
OptionsKeybinds minor 4), its combat refusal and the Defaults tooltip; on the kit's
`tests/_kit/mock_bindings.lua`, which `tests/wow_mock.lua` installs), `test_diagnostics`,
`test_debug_coverage` (what the debug log and the report carry, debug-logging-§8, §9, §14: a drop's
item level and trade reason, a re-judged drop, the encounter and keystone edges, each hold and its
release over an encounter or combat, the trade scan logged on change only, the search box once on
focus lost, and the report's drop, toast-queue and auto-ask lines), `test_debug_rows` (the approved rows of
`docs/debug-coverage/2026-12-30`: no debug call builds text before the gate, read from every file's
source and counted on a drop; why the window and the Rolls panel show, hide or stay shut; how a roll
ended and after how many changes; each early refusal, deletion and hold; the paths that stay quiet when
repeated; and the report's `pending` section), `test_locale` (every literal
`L["..."]` / `NS.L["..."]` in an addon file has a raw entry in `locales/enUS.lua`,
`locales/enUS_Settings.lua` or `locales/enUS_Tooltips.lua`, the key-on-miss fallback bypassed, and
every enUS key's text appears in an addon file, a loose reverse since some keys are reached
dynamically; review F07, decision D8. Both read the union of the enUS files, listed from the TOC and
loaded in its order (localization-§6), and it fails on a key written in two of them, on a folder
topic file's key read outside its folder, and on a topic file misnamed, out of the block after
`enUS.lua`, or keeping its own table), `test_window_autoclose` (auto-close, RX-10: the count after the
last roll and drop, what resets, restarts and cancels it, and the auto-open a roll popup for a watched
item makes, RX-16), `test_header_marks` (every window's title-bar marks on the library's
`HeaderButtons`: their order, size and pitch, and a settings mark on every window but a companion,
AD-86-DW), `test_title_bar_controls` (each title-bar control's hover tooltip and its rest and hover
colors, SR-DW), `test_section_header_bands` (the section headers' band and text colors, repainted on a
skin switch, SR-DW), `test_launcher_skin_entry` (the launcher menu's *Open skin selector* entry runs
the skin verb), `test_slash_report` (the report verbs write to the debug console with one chat pointer,
debug-logging-§15) and `test_load_notices` (the load-time indexing line, its setting and when it stays
quiet, LN-AD-DropWatcher). Kit suites, declared by directory: `test_eol`, `test_prose`,
`test_layout_cap`, `test_diagnostics_contract`, `test_lizard_sighted`, the two skin gates
(`test_skin_values`, `test_skin_switch`, below), `test_client_globals` (clients-§6) and
`test_toc_paths` (kit revision 68, LibKa0s#112, toc-file-§5: every `core/`, `modules/` and
`settings/` path a TOC comment names exists, and the check is falsifiable).

**Simulator suites on LibKa0s-Sim-1.0.** Since DW-02..DW-04 the simulator's seam, session, two-phase
stop, step machine, verb grammar and step panel are LibKa0s-Sim-1.0's, and their generic behavior
is pinned in the library's own `test_sim_*` suites (LK-12..LK-17: the seam, the session and its stop,
the timeline, the verbs, the panel, isolation, the reference stub and a DropWatcher-shaped mini
host, `test_sim_host`). The seven DropWatcher suites
stay as integration over this addon's host half: `test_sim_core` (the seam's members and guards,
the refusals, the session log, the stop's host steps), `test_sim_e2e` (the H1 scan and `Unwrapped`,
every scenario through the real engine), `test_sim_events` (the event drivers and the world
providers), `test_sim_pool` (the item pool and group), `test_sim_report` (the loot step's report),
`test_sim_scenario` (the scenarios, the timeline's steps, the nine verbs through `/dw sim`, `drop <kind>` included) and
`test_sim_panel` (the panel's presentation fields). Where a DropWatcher case was deleted because a
library case asserts the same line, the DW-02, DW-03 and DW-04 commit bodies record each mapping,
DropWatcher case to library case.

The golden verdict suite, `test_verdict_golden` (Item Search split plan, task A1), pins "my verdict on this item" end to end through Drop Watcher's own seams over a plain-data table, `tests/fixtures/verdict_golden.lua`: each case seeds the mock and judges a link through `NS.ItemFacts.Get` and `NS.LootFeed.JudgeMe`, your gear from `NS.Gear.Snapshot`, on its own client's profile (a declared skip on the other). Its kernel half, plain facts judged for a plain candidate, was a byte copy of LibKa0s-Verdict-1.0's own golden fixture and was dropped with the fixture's `cases` table (audit-review fixes plan, task B5, review F-002, testing-§8): the library's golden suite owns those verdicts. What `core/VerdictViews.lua` adds over the kernel is pinned in `test_verdict_setup` instead: the client in force named on every view (a client the caller names kept) and the off-spec gate, `C.FEATURE.offSpec`, that hands a candidate's `offSpecGear` to the kernel on Retail alone, whatever class list is in force. An expected value there is what the engine answers, never what it ought to: a surprise is recorded, not fixed.

**The fade (LibKa0s#98, kit revision 76).** The kit's mock sets `LIBKA0S_FADE_MODE = "instant"`, so every
`NS.FadeShow` / `NS.FadeHide` completes inside its call and a suite asserting end states needs nothing.
The cases that test the ramp set `W.FadeMode("live")` on the suite's own `LibKa0s-Widgets-1.0`, advance
with `W.FadeStep(seconds)` or complete with `W.FadeFinish()`, and restore with `W.FadeMode(nil)`:
`test_window_fade` (General › Window's three fade rows and their place in the strip, Tool window scale as the
fourth, the windows its tooltip names and its reach to an open debug console, the registered config,
and the main window's fade in to the Master opacity, fade out before the real Hide, a second toggle
reversing a fade-out, 0 s and the switch off at once, the ladder's hide keeping the player's choice
across the deferred OnHide, an opacity change, and the window test mode opens: its fade-in and
fade-out, test mode off then on inside the fade-out keeping it open, and combat ending test mode
leaving no half-faded window, TS2-2), and one case each in `test_offer_panel` (the Offer
panel and the Edit message box), `test_rolls_panel` and `test_roll_popup` (the side card and test
mode's stand-in), `test_sim_events` (a simulated roll's stand-in and side card, with the sim strip,
fading out on the roll's cancel and at the stop, TS2-3) and `test_sim_scenario` (the window a
scenario's join opens, TS2-3). The mock fires no OnHide on Hide, so a case that needs the window's OnHide fires it.

Write tests first for pure logic. Extend `tests/wow_mock.lua` for a new client API (a collection
read in `tests/wow_mock_collect.lua`), never `tests/_kit/`.

The kit's two skin gates are declared in `tests/run.lua`: `test_skin_values` (kit revision 50; from
revision 58 it also reads keyed and plain color tables, multi-assigned and `return` triples) reads
every tracked file under `core/`, `modules/` and `settings/` for a typed color or texture no kit
category takes, with this addon's color helpers named in `calls` and its host rows (DW-FP15's roll
glyphs and RX-06's Disenchant one in `modules/RollCells.lua`, the game's group-loot roll-button art,
cause A6; the four secondary-stat hues in `core/Constants.lua`, cause MC, the Meaning colors class;
`RC.Grid`'s counts, category `not a color`), and `test_skin_switch` runs the surfaces
`tests/skin_switch_facts.lua` declares through a probe skin, so a declared surface that draws the same
under it fails. From revision 58 each setter family (texture, color, font, shadow) has to move on its
own, so the facts install a LibSharedMedia fake (every key its own path) on the suite's instances:
without one every skin's face resolves to the same fallback and a string's face never moves. Each
surface holds one painted part (SD-SK-DW.1 split the new ones so), and the Insights bar and strip
column declare `expect = "texture"`; the Rolls panel, a roll popup's side card, the History, Rolling
now and compact rows, the compact Filters button, the Edit message box, the countdown bar and track
(Retail only), the Drops empty state and the Drops and History scrollbars' corridor and knob joined the list with the skin-defaults audit (LibKa0s#97); for the scrollbars the facts give a UIPanelScrollFrameTemplate scroll frame the bar the headless template lacks (`installScrollBar`). The Insights tab declares four
of those surfaces over a one-drop history: a card, a section heading with its divider, a bar in a
host color and a strip column.

The offline perf scenario `insightsCompute` (`lua tests/perf.lua`, [`performance.md`](performance.md)) measures the Insights recompute's pure pass over a log at the 5,000-drop safety ceiling, and `insightsPickKept` the same pass over rows the tab already keeps (a filter pick). `tests/perf_ceilings.lua` (not a suite; `tests/perf.lua` runs it after `tests/perf_budgets.lua`) holds the frame budgets at the data ceilings, PL-R-DropWatcher's: Drops at 200 drops, History and Insights at 5,000 entries (their warms as `step` checks, their first switches as transitions), and the reload restore and the gear re-judge on a stand-in scorer that costs about 20 ms a judge on a fresh scorer, to model Pawn on WoW Forever. Its ScrollFrames are 440 px tall (the default window's viewport), since the tables draw the viewport's rows alone. The headless cases behind those fixes: `test_window_band` (the library's `W.VirtualBand` on every view, the degraded band, the scroll watch, every row reachable; LibKa0s#162), `test_history` (the entries cache, the warm, and the records let go of another log's or a pruned group's entries), `test_window_insights` and `test_insights_stats` (the kept rows and reads, the Insights warm, an entry changed during it), `test_feed` (one scorer per snapshot, `WarmScorer`, the stepped gear re-judge, a clear during it), `test_feed_restore` (the stepped restore, never in the event's frame, a live drop never restored twice, a clear during it kept), `test_history_retention` (the prune waiting out combat) and `test_diagnostics` (the timing section). A stepped build is driven in a case by a fake clock (`m.debugprofilestop` answering a few ms more each read) and `m.__fireTimers()`, one frame a call. Its frame-budget checks (`tests/perf_budgets.lua`, [`performance.md`](performance.md), Frame budgets) hold the window, its transitions, the settings pages and the report verbs to the owner's frame budgets.

`lua tests/run.lua --list` prints the case inventory; it is committed as
[`test-cases.md`](test-cases.md), and its Total is the README's `[tests]` badge. Regenerate both in
the change that moves the count (testing-§5). Both are the default (Retail) profile's run; the
Forever run lists the same cases and skips more of them.

## Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs of the same
runner, each with `--shard I/N` (`tests/_kit/framework.lua`). Every shard loads every suite file, so
what a suite publishes at load time is there, but runs only its own contiguous slice of the suite
list in `tests/run.lua`. `auto` picks N from the machine (CPUs, capped by memory), so the slice
boundaries move from one machine, or one load, to the next, and **every suite has to stand on its
own**: it may not lean on state an earlier suite left behind, and it must not leave behind state a
later one would trip on.

Drop Watcher needs no helper for it. Each case builds its own instance with `T.newAddon`,
`T.bootAddon` or `T.enableAddon` (a fresh mock and a fresh load, `OnEnable` included where the case
asks for it), and the one instance shared across cases (`T.LibStub`, the surface-parity load) is
only read, so a suite's outcome does not depend on which suites ran before it. Keep it that way: a new
suite sets up what it needs and restores what it moves; there is no before-suite hook.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in the suite list in `tests/run.lua` (146 today) and I the suite's place in it.
Sweeping every I on both profiles, and `--jobs 2, 3, 4, 5, 7, auto`, was green when this note was
written (2026-12-17). The green gate's `--jobs auto` lines are what catch a new order dependency.

## Members only the suites call

A member with no shipped caller is removed, with one exception: a read or drive seam the suites use
to pin shipped behavior they could not otherwise reach. These stay, each named here so a dead-export
pass does not have to rule on it again (verified 2026-10-31, the last seven rows 2026-12-30: no
string-keyed dispatch reaches them).

| Member | What a suite does with it |
|---|---|
| `A.IsFlushing` (`modules/Asks.lua`) | reads the private flush timer |
| `CC.Plain` (`modules/CompactCards.lua`) | reads a card's lines as text, in a Card style (four in the default, DW-9) |
| `DCard.Editor` (`modules/DetailCard.lua`) | reaches the private Edit message box |
| `RP.HasBlocks` (`modules/RollsPanel.lua`) | reads whether the panel still tracks a block, a hidden or dismissed panel's too (its shipped reader became `HoldsWindow`, RX-28) |
| `Host.IsSimGUID` (`modules/Sim.lua`) | reads the running simulation's private GUID set |
| `E.Configure` (`modules/SimEvents.lua`) | shortens a simulated trade window |
| `W.SetMember`, `W.BagItems` (`modules/SimWorld.lua`) | marks a simulated member, reads the simulated bag |
| `Sit.LastInputs` (`modules/Situations.lua`) | reads what the edge last classified |
| `TG.Painted` (`modules/TipGrid.lua`) | reads what the last grid paint drew |
| `TT.TickerPeriod` (`modules/TradeTimer.lua`) | reads the private ticker's period |
| `Window.TooltipOf` (`modules/Window.lua`) | reads exactly what a hover would show |
| `FR.Progress` (`modules/FeedRestore.lua`) | reads how far the private stepped restore has come |
| `WH.EntriesCacheState` (`modules/WindowHistory.lua`) | reads the private entries cache and its build count |
| `WI.RowsBuilt` (`modules/WindowInsights.lua`) | reads how many times the kept rows were built |
| `AC.Armed` (`modules/WindowAutoClose.lua`) | reads whether auto-close is armed |
| `Toast.IsPrompt` (`modules/Toast.lua`) | reads whether a drop's toast is an auto-ask prompt |
| `RP.StandIn` (`modules/RollPopup.lua`) | reaches the n-th private stand-in popup |
| `P.StorageText` (`settings/PageEditors.lua`) | reads the storage readout's line |

## The four suites, and which checkpoint each gates

| Suite | Command | Commit / run | Release (the tag) |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **gates** | gates |
| `tests` | `lua tests/run.lua` (the runner's run, the Retail profile; the commit gate adds `KA0S_KIT_CLIENT=forever lua tests/run.lua` and the `--jobs auto` run of each; see *Suite order and `--jobs`*) | **gates** | gates |
| `perf` | `lua tests/perf.lua` (offline scenarios; see [`performance.md`](performance.md)) | recorded, never fails a run or blocks a commit | gates |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (the sighted shadow) | recorded, never fails a run or blocks a commit | gates, with zero functions above CCN 15 and `blindFiles` 0, and no crashed run (a crashed or bounded lizard run is a fail, its files listed as crashedFiles) |

The release gate is evaluated by `/dev-copilot:bump-version` from the run's `manifest.json`
(automated-tests-§3). The record itself: [`automated-tests/README.md`](automated-tests/README.md).
For long batteries run through the bounded runner, `~/.claude/dev-copilot/bin/ka0s-bounded`.

## In game

[`smoke-tests.md`](smoke-tests.md) — the checks the headless suite cannot make, each naming its
client; the Forever port's are its ROLLS and FOREVER themes, and its open in-game reads are the
probe sheet, [`forever-probes.md`](forever-probes.md). They are the owner's to run; an agent never
marks one passed.
