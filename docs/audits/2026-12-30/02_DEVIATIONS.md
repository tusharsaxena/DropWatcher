# Deviations: Ka0s Drop Watcher (standards audit, 2026-12-30)

Audited against standard **v2.153.1 (2026-12-30)** at `2a41941`.

**Verdict: minor deviations.** Four, all Low and all in documents. Nothing found can hurt a player, a
SavedVariables file or a game session, and nothing blocks a release under releasing-§2.B17.

| Grade | Roots (headline) | Total incl. dependents | Roots failing a MUST |
|---|---|---|---|
| High | 0 | 0 | 0 |
| Medium | 0 | 0 | 0 |
| Low | 4 (DRW-27, -28, -29, -30) | 4 | 4 |
| Info | 1 (DRW-09) | 1 | 0 |
| **Total** | **5** | **5** | **4** |

No entry is `derived from` another, so the two tallies are the same.

## Low

### DRW-27: the documentation map leaves out the pre-release record store

- **Rule:** documentation-§3, *`## Documentation map`* (MUST): `docs/pre-release-checklist/` is named
  as a directory, once, among the stores that are out of scope.
- **Where:** `docs/ARCHITECTURE.md:307-315`. The store has existed since 2026-12-26 (`083197d`). The
  same paragraph credits `docs/settings-rework/` to a command that has since been replaced
  (`:312`); the store itself is still correctly named, as history.
- **Impact:** Low. A reader of the map does not learn where release records live.
- **Fix:** name the store; word the settings store as history.

### DRW-28: five live lines state a version or count the tree has moved past

- **Rule:** documentation-§7 (MUST NOT drift) for `DEPENDENCIES.md`; documentation-§3 for the hub, the
  module map, `docs/testing.md` and `docs/performance.md`, which describe the current tree.
- **Where:**
  - `docs/ARCHITECTURE.md:14`, `docs/module-map.md:5` and `DEPENDENCIES.md:41` say LibKa0s v1.145.0;
    the vendored tag is v1.150.0 (`CLAUDE.md:49`).
  - `docs/testing.md:39` says test kit revision 82; it is 84.
  - `docs/performance.md:144` says 61 budget checks; `tests/perf.lua` prints 62.
- **Impact:** Low. The tag the gate reads is right, so nothing is checked against the wrong version.
- **Fix:** correct the five lines, and drop the version from the three that only repeat `CLAUDE.md`,
  so the next re-vendor cannot leave them behind.

### DRW-29: the README says auto-ask sends whispers without a click

- **Rule:** documentation-§1 item 3 (MUST): the Description says what the addon does.
- **Where:** `README.md:15`: "nobody gets a whisper unless you click Ask or turn on auto-ask". Since
  `e5cf7ed` (2026-12-08) auto-ask only shows a prompt, and the whisper goes on the click
  (`modules/AutoAsk.lua:221-226`). `README.md:89` and `:119` already say so.
- **Impact:** Low. It is a player-facing sentence, but it warns of more than the addon does, and the
  FAQ corrects it.
- **Fix:** end the sentence at "unless you click Ask".

### DRW-30: twelve files are carried on the complexity watch list past three release runs

- **Rule:** automated-tests-§4 (MUST NOT carry an entry as accepted indefinitely) and anti-pattern #53.
  An entry at its third release run is fixed, or becomes a tracked deviation with an id and an owner.
- **Where:** `docs/automated-tests/RESULTS.md:235-249`. Eleven rows are *Accepted* and one is *Peel
  next* (`modules/TestData.lua`). All twelve were in the 1000-1500 band at 2.0.0, 2.1.0 and 2.2.0, and
  each row says itself that it is owed. Two are past the 1250 lines their own dispositions set:
  `modules/WindowGroup.lua` (1252) and `modules/TestData.lua` (1251).
- **Not in question:** no file is over the 1500-line cap, no function is over CCN 15, and the other
  three band files are at their first or second release run.
- **Impact:** Low. It costs whoever edits those files, not a player.
- **Fix:** split the two that passed their own line, and track the other ten under this id.

## Info

### DRW-09: the deviation register, re-read (recurs every audit)

All eight rows of `## Documented deviations` (`docs/ARCHITECTURE.md:371-378`) are recorded deviations,
accepted under their own rule and date, and none counts here. No trigger has fired: the evidence is in
`03_EVIDENCE.md` §R. No decision was found that lives only in an issue.

## Closed since 2026-12-08

| Id | Closed by |
|---|---|
| DRW-03 | the hub is 389 lines and its tables are spilled |
| DRW-13, DRW-25 | the retired register row is gone; the chat-sender trigger is rewritten (`docs/ARCHITECTURE.md:371`) |
| DRW-20 | `tests/test_disabled.lua:201-216` fires the one-way hooks |
| DRW-21 | auto-ask prompts, the click sends (`modules/AutoAsk.lua:226`) |
| DRW-22 | `tests/test_asks.lua:198-215` covers a secret text and a secret token |
| DRW-23 | *Post my tradeables* paces its lines (`core/DropWatcher.lua:610-611`) |
| DRW-24 | `forever-probes.md` is in the Conditional table |
| DRW-26 | the hub's counts carry dated commands |

## Not findings, for other repos

- **LibKa0s.** `Item.LoadItem` waits on `C_Timer.After`, which cannot be canceled
  (`libs/LibKa0s/Item.lua:169`), and the addon's library-absent stub copies the shape
  (`core/ItemSetup.lua:51`). Drop Watcher's one call passes no callback (`modules/SimPool.lua:203`),
  so no timer is armed here.

## Not measured

- The wall-clock frame budgets, because the machine was loaded. The Insights frames have grown by
  about a quarter since 2.2.0 and had the least room to spare, so the quiet re-run should look at them
  first (`03_EVIDENCE.md` §P).
- The Blizzard side of the `NotifyInspect` and `GroupLootFrame` hooks: no `wow-ui-source` checkout is
  beside this repo. The 2026-12-08 bundle checked them at `440c243e`; the hook lines are unchanged.
- Anything in game. Smoke rows are the owner's.
