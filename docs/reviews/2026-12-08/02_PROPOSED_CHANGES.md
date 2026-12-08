# Proposed changes — Ka0s Drop Watcher review 2026-12-08

Standard resolved: **v2.127.0 (2026-12-07)**, network fetch of `standards/STANDARDS.md` and all 32 section
files it links, byte-identical to the sibling `../WowAddonStandards` checkout at `969d90b` (= `origin/master`).
Finding IDs refer to `01_FINDINGS.md`. No change below targets `libs/` or `tests/_kit/`.

## HLD

### Theme A — A raise is isolated, then reported (F-001, F-003)

The addon already has the right shape in one place: `DW:OnSharedFeatureEvent` runs every handler under
`NS.Rethrowable`, keeps going, and re-raises the first error after the loop (`core/DropWatcher.lua:69-79`).
Three sink fan-outs and the stand-down runner do half of that (isolate and log) or none of it (no isolation).
Bring all four to the same shape through **one small helper** in `core/CoreSetup.lua` beside
`NS.Rethrowable`, e.g. `NS.RunIsolated(list, tag, label, ...)`: call each with `NS.Rethrowable`, write the
debug line as today, and `error(first, 0)` after the loop.

- *Alternative rejected:* `geterrorhandler()(err)` per failure. It reports every failure but changes the
  number of error popups per event and diverges from the dispatcher; one rethrow per loop matches the
  client's own registrant dispatch, which the dispatcher comment already cites.
- *Alternative rejected:* leave the sinks swallowing and raise the debug default. Logging on by default
  contradicts debug-logging-§5 (default off).
- *Trade-off:* a broken sink now produces a Lua error popup per loot line. That is the point — it is what
  makes the bug report possible — and the other sinks still run first.
- Two consumers with the same semantics (the dispatcher and the four loops) clear the bar for a shared
  helper (anti-pattern #55's test: same semantics, no per-consumer flags). The simulator's
  `NS.DeliverEvent` deliberately never rethrows and stays as it is.

### Theme B — Recompute Insights only when someone is looking (F-002)

The cache key is sound; the cost is that every HistoryChanged invalidates it. Keep the revision bump, but
**defer the recompute** while loot is arriving: on HistoryChanged with the tab visible, schedule one
recompute after a short settle (e.g. 1.5 s after the last HistoryChanged, re-armed by each new one) instead
of on the next frame; the tab paints its previous pass until then. A player clicking a filter still
recomputes at once (that path sets `p.keep` or changes the filter signature, which is not deferred).

- *Alternative rejected:* incremental stats (fold one new row into the totals). Normalize and the filter
  dropdown counts depend on the whole row set; an incremental path is a second implementation of
  `InsightsStats.Compute` that drifts.
- *Alternative rejected:* skip recompute in combat only. Loot arrives out of combat (after the kill), which
  is exactly when the hitch shows.
- *Measure:* the `insights.compute` bucket count per capture should fall from one per drop/roll update to
  one per loot burst; `tests/perf.lua`'s `insightsCompute` ms/bytes per pass are unchanged (the pass itself
  is not cheaper). Add an offline scenario that fires N HistoryChanged in a burst and asserts
  `WI.Drawn().computes` grows by 1.

### Theme C — Every send outcome is worded, on both surfaces (F-004, F-007)

Give failure reasons the same treatment F-004 of 2026-11-28 gave refusals: one localized table of failure
words (`noChannel`, `noApi`, and a generic "the client refused the message" for a raised send), used by
**both** the chat line and the Retry tooltip. `noChannel` gets two wordings: "You are not in a group" when
you are not, and "Your Announce channel is set to %s, and you are not in that kind of group" when the
stored channel mismatches. Press* functions print a line for `failed` as well as `refused`. The raw reason
stays in the debug log only.

Post my tradeables: collect outcomes, print **one** summary line (n of m posted, plus the first failure's
words), and route its lines through the existing queue/flush pacing when more than one line is due
(events-frames-taint-§11 SHOULD, about one a second).

### Theme D — Small robustness fixes (F-005, F-006)

- Inspect: listen for RESTRICTION_CHANGED (tracked bus target, as Asks does) and call `schedulePump(0)` on it,
  so a lingering Combat type cannot strand the queue; re-label waiting jobs on that edge too.
- Inspect: restore `notifying` even when `NotifyInspect` raises (a local `pcall` that re-raises, or
  `NS.Rethrowable`).

### Cross-addon (F-008)

No code change here: the split closes when Drop Watcher re-vendors LibKa0s at the collection's tag
(`/dev-copilot:wow-revendor-libka0s`), as its own commit. Listed so the sweep does not lose it.

## Upstream change-set

None. No `[upstream]` defect was found in `libs/` or `tests/_kit/`. (The library latch not catching a
raising `standDown` is the documented contract — `libs/LibKa0s/Lifecycle.lua:95` says the *sinks* are
pcall'd — so F-003 is fixed host-side, in the addon's own runner, not in the library.)

## LLD

### C-01 — `NS.RunIsolated` and its four call sites (F-001, F-003)

- **`core/CoreSetup.lua`** (beside `NS.Rethrowable`, `:32`): add

  ```lua
  --- Call each function of `list` with `...`, isolated: one that raises costs only itself, its error is a
  --- debug line under `tag`, and the first error is raised once the loop is done (the shape of
  --- DW:OnSharedFeatureEvent and of the client's own registrant dispatch).
  function NS.RunIsolated(list, tag, label, ...)
      local first
      for _, fn in ipairs(list) do
          local ok, err = NS.Rethrowable(fn, ...)
          if not ok then
              NS.Debug(tag, "%s failed: %s", label, NS.SafeToString(err))
              if first == nil then first = err end
          end
      end
      if first ~= nil then error(first, 0) end
  end
  ```
- **`modules/LootParser.lua:280-285`** `deliver` → `NS.RunIsolated(sinks, TAG, "loot sink", loot)`.
- **`modules/Roster.lua:311-314`** → `NS.RunIsolated(changeSinks, TAG, "change sink")`.
- **`modules/LootFeed.lua:295-300`** `notifyRemoved` → `NS.RunIsolated(removalSinks, TAG, "removal sink", name)`.
- **`core/DropWatcher.lua:126-128`** `runAll(list)` → `NS.RunIsolated(list, "Init", "stand step")`. The stand-down
  then completes every step before raising, so the latch's recorded state matches the addon.
- `core/DropWatcher.lua:69-79` may be re-expressed through the helper only if the per-handler method lookup
  stays identical; otherwise leave it (no behavior change smuggled into a mechanical diff).
- **Risk:** a sink that raised silently before now shows a Lua error. Run both clients' suites; any newly
  red case is a real bug the swallow was hiding — fix the sink, never the test.
- **Tests (move the count):** extend `tests/test_loot_parser.lua`'s sink case to assert the event handler
  raises *after* the second and third sinks ran (`-- red under: drop the error(first, 0) in NS.RunIsolated`);
  add one stand-down case to `tests/test_disabled.lua` that plants a raising `NS.STAND_DOWN` step first and
  asserts the later steps' effects (a timer canceled, a frame hidden) still happened. Each new case moves
  the pass count: regenerate `docs/test-cases.md` and the README badge **in the same commit** (testing-§5).

### C-02 — Settle the Insights recompute (F-002)

- **`modules/WindowInsights.lua:349-352`**: the HistoryChanged receiver bumps `revision` and arms (or re-arms)
  one `C_Timer.NewTimer(K.INSIGHTS_SETTLE, ...)` that calls `NS.Window.ScheduleRepaint()`; it no longer
  repaints on the next frame. Add `INSIGHTS_SETTLE = 1.5` to the window constants table in
  `core/Constants.lua` (beside `FOOTER_TICK`), not a literal.
- **`refresh` (`:302-318`)**: while the settle timer is armed and the only key change is `revision`, keep the
  last pass (compare the key with `revision` excluded). Filter clicks, `p.keep`, width and layout still
  recompute or re-lay at once.
- Cancel the timer in the module's `NS.STAND_DOWN` step and on the window's hide (visibility listener).
- **Risk:** the tab can show a pass up to 1.5 s old during loot; the footer's period line is unaffected.
- **Tests:** a case firing five HistoryChanged 0.2 s apart asserts `computes` +1 after the settle
  (`-- red under: repaint on the next frame again`); a case asserting a filter click still recomputes at once.
  Optional `tests/perf.lua` scenario `insightsBurst` (outside the gate; not a test case, testing-§7).

### C-03 — Worded failures (F-004, F-007)

- **`locales/enUS_Tooltips.lua`** (beside `L["Not sent"]`) and **`locales/enUS.lua`**: the failure words,
  e.g. `L["Your announce channel is %s, and you are not in that kind of group."]`,
  `L["This client cannot send chat."]` (already present), `L["The game refused the message."]`.
- **`modules/Asks.lua`**: one `A.FailureText(reason, kind)` that answers the localized sentence for a
  failure reason (the stored channel read through `A.Settings().announceChannel` for `noChannel`), and maps
  any unknown/raw reason to `L["The game refused the message."]`. The raw `reason` is still recorded on the
  ask and logged.
- **`modules/WindowCells.lua:921`**: `row(L["Not sent"], NS.Asks.FailureText(reason))`.
- **`core/DropWatcher.lua`** `NS.PressAsk` / `PressAskML` / `PressOffer` / `PressAnnounce`: add an
  `elseif state == "failed"` branch printing `L["Not sent: %s"]` with `FailureText`.
  `SEND_REFUSAL.announce.noChannel` (`:510`) stays for the outside-a-group refusal only.
- **`NS.PostTradeables` (`:594-628`)**: count posted/failed, print one summary line after the loop; when
  more than one line is due, queue lines after the first so `A.Flush`'s `C.MESSAGE_FLUSH_INTERVAL` paces
  them (reuse the queue; no new timer).
- **Tests:** `tests/test_mine_cells.lua:134-135` and `tests/test_window_group.lua:256` assert the worded
  tooltip for `noChannel` and for a raw error string instead of the made-up `throttled` key — this is a
  correction of what the case asserts (it pinned an internal token), not a weakening. New cases: stored
  RAID in a party → chat line names the channel; a raising sender → chat line has no file path; Post my
  tradeables with three lines and a failing channel → one chat line. Move `docs/test-cases.md` and the badge
  in the same commit.

### C-04 — Inspect resilience (F-005, F-006)

- **`modules/Inspect.lua`**: a tracked bus target registering `NS.MSG.RESTRICTION_CHANGED` → `schedulePump(0)`
  (plus the `NS.Bus.tracked` stand-down/up pair used in `modules/Asks.lua:631-659`).
- **`send` (`:371-381`)**: `local ok, err = NS.Rethrowable(NS.Compat.NotifyInspect, unit); notifying = false;
  if not ok then error(err, 0) end`.
- **Tests:** in `tests/test_inspect.lua`, a case where the mock keeps the Combat restriction active through
  `PLAYER_REGEN_ENABLED` and clears it later with `ADDON_RESTRICTION_STATE_CHANGED` asserts the queued job
  is sent (`-- red under: drop the RESTRICTION_CHANGED receiver`); a case with a raising `NotifyInspect` mock
  asserts a later foreign inspect still re-queues the flight.

## Standards conformance (per change)

| Change | Conformance |
|---|---|
| C-01 | Keeps the single dispatcher shape; slash-commands-§7 (stand-down total) is better served, not changed. No new SV, event or verb. debug-logging-§5 default-off untouched. |
| C-02 | New constant goes in the constants table (anti-pattern of hard-coded literals avoided). Perf bucket set unchanged; performance-§3 still holds. The perf scenario is outside the gate and never counted as a case (testing-§7). |
| C-03 | Every new string goes through `NS.L` (localization-§1, US English, localization-§5). Satisfies events-frames-taint-§11's "reported failure, never dropped silently" and its pacing SHOULD. Test-count movement lands with the change (testing-§5). |
| C-04 | Uses the existing tracked-bus pattern (`NS.Bus:NewTarget`); no new event registration, so `NS.FEATURE_EVENTS` and the disabled conformance suite are unaffected. |

**Complexity note for the next release's regeneration:** C-01 removes four loops and adds one ~10-line
helper (CCN ≤ 3); C-03 adds a branch to each Press* function — `NS.PressAsk` and `NS.PressAskML` should be
checked against CCN 15 at the next release run (both are long `if/elseif` ladders today). A note for the
release, not a task to run now.
