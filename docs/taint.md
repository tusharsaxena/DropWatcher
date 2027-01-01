# Taint notes — Ka0s Drop Watcher

What the addon does near Blizzard's protected and secure code, and why each touch is safe. Spilled
from `ARCHITECTURE.md` → Taint Notes (documentation-§3), which keeps a summary and links here.

The window and the toast are plain `Frame`s, never secure, so showing, hiding and moving them are
allowed in combat and nothing defers (the toast waits out combat by choice, `toast.inCombat`). The
upgrade glow (`modules/Glow.lua`) is LibCustomGlow-1.0's plain frames parented to the window's item
buttons (never the toast's), none of them secure, so it starts and stops in combat too. Settings
writes touch no protected frame. Opening the settings panel is refused in combat by the options
library, which also locks a page shown in combat; the addon adds no lock of its own and never closes
Blizzard's settings window (options-ui-§2). The trade action (`InitiateTrade`) and the chat sender
are wrapped in `core/Compat.lua` and guard nothing themselves: the trade helper
(`modules/TradeHelper.lua`) and the messaging edge (`modules/Asks.lua`) call them only from a click,
or for a queued ask from the flush timer, and check combat, range and restriction state first
(design spec §4, §9). The chat sender runs inside `pcall`, so a client refusal is a failed ask,
never a Lua error; a whisper and a PARTY, RAID or INSTANCE_CHAT message need no hardware event, so
the timer may send them, and SAY and YELL, which do, are never used. A request whose edited text
or any token value is secret is refused `secret` before a message is built, with a `Not asked:`
line in chat (events-frames-taint-§11, DW-8). The trade helper reads
`NS.Restrictions.CanTrade()` before the trade range, because `CheckInteractDistance` is not to be
called in combat. The inspect broker (`modules/Inspect.lua`) watches `NotifyInspect` through
`hooksecurefunc` (in `core/Compat.lua`), never by replacing it; it never inspects in combat or while
Blizzard's inspect window is open, and calls `ClearInspectPlayer` only for an inspect it started and
nobody took over, so another addon's or the player's inspect is never cleared under them. While a
simulation runs (`modules/Sim.lua`), the seam over `core/Compat.lua` (`core/SimSetup.lua`,
LibKa0s-Sim-1.0's `NewSeam`) keeps the chat sender, the inspect calls and the trade action from the
client altogether: a send is printed with `[sim]`, a trade is printed, and nothing is inspected or
traded (simulator spec §5). The stop cancels every queued ask before it lifts its simulated
restrictions (its `OnStopGuarded` step), so nothing it queued can reach the real sender.
`NS.Sim:Fire` calls each handler under `pcall` (through `NS.DeliverEvent`), as the client's event
dispatch and the live shared dispatcher (`DW:OnSharedFeatureEvent`) isolate it, and the library's
stop runs each `OnStop` step under `pcall`, so one that raises never skips the rest nor the later
stand-down steps; the failure is a `SIM` debug line. The live stand-down and stand-up run their
`NS.STAND_DOWN` / `NS.STAND_UP` steps, and the loot parser's, the roster's and the feed's removal sinks
run, through `NS.RunIsolated` (`core/CoreSetup.lua`, DW-2, DW-3): each step or sink under
`NS.Rethrowable`, so one that raises never skips a later one, and the first error is raised once
they all ran (the stand-down's and stand-up's after the rest of their own work), never left in a
debug line that is off by default. While its combat edge is up, the simulator
answers `InCombatLockdown` and the player's combat flag `true` through the seam and never `false`,
so a caller that must not act in combat is never told it may (DW-90). The roll popup mark
(`modules/RollPopup.lua`, since DW-FP20) draws its own cards over Blizzard's roll popups,
`GroupLootFrame1..4`, which are plain frames on both clients (no secure template, no protected
attribute: R2 §10.1). Each card is parented to UIParent and, on every paint, anchored beside its
popup (since RX-07: its TOPLEFT on the popup's TOPRIGHT, 4 px out, or its TOPRIGHT on the popup's
TOPLEFT when the screen has no room on the right), so the card depends on the popup and never the
other way round. The popup's right edge is read through `Compat.RollPopupRight`, a read only. The
one call made on a Blizzard popup is `HookScript("OnShow")` and `HookScript("OnHide")`, installed
once at enable through `core/CompatLoot.lua` (`Compat.HookRollPopup`);
`hooksecurefunc("GroupLootFrame_OnShow")` is not used, because the XML binds that function at load.
The hooks can't be removed, so their bodies gate on the disabled state; OnShow re-checks the popup
is still shown with a plain rollID (`Compat.RollPopupOpen`), because Blizzard can close it inside
its own OnShow. Nothing is written to a popup or its table: no field, no `SetScript`, `SetParent`,
`SetPoint` or strata change, and the buttons (on the frame on Retail, in `LootButtonContainer` on
Forever) are never touched, so the container's managed layout is not tainted. None of it is
protected, so it draws in combat too. Auto-close (`modules/WindowAutoClose.lua`, RX-10) closes the
window with a `Hide` of that owned frame, so it runs in combat as the auto-open's `Show` does. The
one-way `OnMouseDown`, `OnEnter` and `OnLeave` `HookScript`s it lays (each once per frame; under the
Rolls panel only the pointer's, RX-20) are on the window's own frames, none of them protected, and
never on a Blizzard frame; only on a frame that already takes the mouse (`IsMouseEnabled`), so a
frame the window leaves mouse-transparent is never mouse-enabled by a script (RX-12). The
master-loot pending kind (`modules/PendingML.lua`, DW-FP18) only reads the loot window you opened,
through `core/CompatLoot.lua` (`LootSlots`: each slot's link, quality, lock and source GUID, after
LOOT_READY or LOOT_OPENED, and the group's loot threshold, `Compat.LootThreshold`, once per opening,
RX-03); it never touches the loot frame or its buttons, never loots a slot and never calls a
master-loot assignment. The addon's four confirmations, Purge history… (`modules/History.lua`'s
`AskClear`, since DW-Q3), a shorter Keep history for (`modules/HistoryRetention.lua`, since DW-A5),
Reset all settings (`settings/Schema.lua`) and Comparison's Defaults (`settings/Pages.lua`, since the settings
review of 2026-12-30), set `preferredIndex = 3`, so none shares a
StaticPopup slot with Blizzard's own dialogs (DW-62).
