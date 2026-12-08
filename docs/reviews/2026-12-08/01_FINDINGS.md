# Findings — Ka0s Drop Watcher, whole-addon review (2026-12-08)

**Verdict: minor issues.** No Critical or High finding. Four Medium and four Low, all in Drop Watcher's
own files except F-008 (cross-addon, mid-sweep). Lint, both clients' suites and the seed contract are
green; the committed inventory matches today's `--list` exactly.

**Resolved scope:** `all` — the whole repository at `868832c` on `feat/2026-12-08-collection-sweep`
(clean tree): the 266 tracked authored Lua files (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`,
`tests/` included), the TOC, `Bindings.xml`, the docs, and `tools/seeds`. `libs/` and `tests/_kit/` were
read only for the descriptor/stub seam and the upstream rule; their implementations were not reviewed.

Repo profile: `wow`, kind `addon`, Clients `retail+forever` (`roster_clients.py DropWatcher`). Standard
v2.127.0 (2026-12-07), fetched from GitHub; byte-identical to the sibling checkout at `969d90b`, which
equals `origin/master` (`git ls-remote`).

## Measurement run

All Lua runs through `~/.claude/dev-copilot/bin/ka0s-bounded` (written `B` below), output to a scratch
path outside the repo; nothing in the repo was regenerated.

| Suite | Command | Result |
|---|---|---|
| luacheck | `B luacheck .` | **pass** — `0 warnings / 0 errors in 266 files` |
| Headless suite, Retail | `B lua5.1 tests/run.lua` | **pass** — `2618 passed, 0 failed, 6 skipped, 2624 total` |
| Headless suite, Forever | `KA0S_KIT_CLIENT=forever B lua5.1 tests/run.lua` | **pass** — `2506 passed, 0 failed, 113 skipped, 2619 total` (101 "Retail-only feature", 11 retail-pinned, 1 diagnostics default) |
| `--list` inventory | `B lua5.1 tests/run.lua --list` (and the Forever twin) | 3172 lines Retail, 3167 Forever; Retail list **identical** to committed `docs/test-cases.md` (`diff` empty after CR strip) |
| Seed contract | `python3 -m pytest -q tools/seeds -p no:cacheprovider` | **pass** — `14 passed in 0.28s` |
| Offline perf | `B lua5.1 tests/perf.lua` (and Forever) | **ran**, exit 0. Retail: `refreshCaptureOff 11120.0 B/iter`, `refreshCaptureOn 11120.0`, `refreshCompact* 6768.0`, `showDecisionStoodDown 0.0`, `parseCapture* 664.0`, `insightsCompute 44.17420 ms/iter, 4957904.0 B/iter` (20 iters), `rollsPanelRaid 79392.0`. Off/on pairs allocate equally (zero-overhead pins hold). Forever figures within a few hundred bytes. |
| Complexity (sighted) | `B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` (kit revision 68; and Forever) | **pass** — `0 warnings, 74211 NLOC / 8998 funcs, avg CCN 2.5 (max 15)`; no blind or crashed files reported |
| `make test` | — | not applicable (no root `Makefile`) |
| Vendor sync | `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` to scratch, then `diff -rq` | `tests/_kit/` **identical** to `testkit/` at v1.124.1. `libs/LibKa0s/` differs only by `Only in <tag>` icon files and `media/sounds/callout` — the CLAUDE.md icon/sound prune; no file differs in content and none exists only in the addon |
| Cross-addon, class 1 (slash) | the two loops of the review brief over the 21 roster addons (`ADDONS.md` derivation, `$#` = 21) | **clean** — 40 roots, no duplicate; Drop Watcher `dw`, `dropwatcher`; no raw `SLASH_*` in any TOC load list |
| Cross-addon, class 2 (minors) | the class-2 loop | **split** — 19 addons on one minor set, 2 on another (LootHistory at LibKa0s v1.128.0, TradeCraft at v1.127.0; `Feed:5`, `ForeverDB:5`, `Recipes:1` vs Drop Watcher's `Feed:4`, `ForeverDB:4`). See F-008 |
| Cross-addon, class 3 (bytes) | `diff -rq <ref>/libs/LibKa0s DropWatcher/libs/LibKa0s`, `Only in` lines filtered (per-addon icon prune) | vs AbsorbTracker and QuickComms: **identical**. vs LootHistory and TradeCraft: 9 files differ (`DebugLogDiagnostics`, `Feed*`, `ForeverDB`, `LibKa0s.xml`, `WidgetsHeader`), each with a **higher per-file minor** there (e.g. `DIAG_MINOR = 15` here vs `16`, `HEADER_MINOR = 3` vs `4`) — the tag split, not an edit in place. 223 payload files here |
| Cross-addon, class 4 (`## Interface:`) | the class-4 loop | **clean per slot** — Retail slot `120105` everywhere it appears, Forever slot `16001` everywhere it appears; Drop Watcher `120105, 16001` (retail+forever, correct shape) |
| Library baseline at v1.124.1 | `git -C LibKa0s show v1.124.1:tests/majors.lua \| grep -c 'major = "LibKa0s-'`; `ls-tree … \| wc -l` | 29 majors; 6390 payload files at the tag (223 here after the declared icon prune) |

**Committed artifacts vs today:**

- `docs/automated-tests/RESULTS.md` — newest row `20261129-013617` at `d2ae01b` records tests `2609/6/2615`,
  `74100` NLOC, `8976` functions. Today: `2618/6/2624`, `74211`, `8998`. The runner itself says the bundle is
  "16 commit(s) behind HEAD". **Stale, not wrong**: regeneration belongs to the next release (automated-tests).
  The watch list is unchanged in substance (0 warnings then and now, max CCN 15).
- `docs/test-cases.md` and the README `Tests-2618%2F2618_passing` badge — **agree** with today's Retail run.
- `docs/performance.md` — every fresh figure is under its stated ceiling (e.g. `insightsCompute` 4957904 vs
  the 5200000 ceiling; `refreshCaptureOff` 11120 vs 14500). No drift worth reporting.
- `docs/perf-analysis/` — two captures (`20261017-010913`, `20261025-153429`); neither carries an
  `insights.compute` bucket (`grep -l insights docs/perf-analysis/*/report.md` is empty), so F-002 has no
  in-client figure yet.

In-client checks are deliberately absent here; they are in `03_SMOKE_TESTS.md`.

---

## Medium

### F-001 `[error-handling]` The loot, roster and removal sink fan-outs swallow a raise into a debug line that is off by default

- **Where:** `modules/LootParser.lua:282-283` `local ok, err = pcall(fn, loot)` /
  `if not ok then NS.Debug(TAG, "loot sink failed: %s", err) end`; the same shape at
  `modules/Roster.lua:312-313` (`if not ok then NS.Debug(TAG, "change sink failed: %s", NS.SafeToString(err)) end`)
  and `modules/LootFeed.lua:297-298` (`"removal sink failed: %s"`). The loot parser has exactly one
  production sink, `modules/LootFeed.lua:683` `NS.LootParser.AddSink(function(loot) LF.OnChatLoot(loot) end)`.
  `core/State.lua:9` `State.debug = false`.
- **Problem:** a raise inside a sink is caught and written only to the debug log, which records nothing
  unless the player has turned logging on; no error reaches the client's error handler. The addon's own
  shared event dispatcher was built the other way on purpose — isolate each handler, then re-raise the
  first error once the loop is done (`core/DropWatcher.lua:78` `if first ~= nil then error(first, 0) end`).
- **Impact:** if `LF.OnChatLoot` (or anything under it: the judge, the trade estimate, the group roster)
  starts raising for some item, every chat-sourced drop silently vanishes from the feed. The player sees an
  empty table, no Lua error, and nothing in a bug report.
- **Reachability:** Any player on a default profile, every `CHAT_MSG_LOOT` receipt, from the day a sink
  raises. Nothing raises there today that the suites know of, which is why this is Medium and not High.
- **Tests:** `tests/test_loot_parser.lua:279` `assertEqual(#got, 1, "a failing sink costs that sink only")`
  pins the isolation. Nothing pins that the raise is *reported*; the case cannot tell a reported failure
  from a swallowed one.
- **Census:** `git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | xargs grep -n 'pcall(fn'` → `LootFeed.lua:297`,
  `LootParser.lua:282`, `Roster.lua:312`, and `Diagnostics.lua:21` (a diagnostics reader; out of scope here).
  Scope: authored shipping Lua, `tests/` excluded because the question is runtime behavior.

### F-002 `[perf]` The Insights tab re-runs its whole 44 ms, 5 MB pass on every HistoryChanged while it is on screen

- **Where:** `modules/WindowInsights.lua:350` `revision = revision + 1` (the HistoryChanged receiver) feeds
  `:184` `return table.concat({ tostring(log), tostring(groups), revision, …` and `:309`
  `if p.dataKey ~= dataKey(log, groups, filters(), now) or p.keep then` → `compute(...)`. HistoryChanged is
  sent per recorded drop (`modules/History.lua:783` `changed()`, in `H.OnDropAdded`) and per moved entry
  (`:793` `if moved then changed() end`). The log's safety ceiling is `modules/History.lua:128`
  `H.CEILING = 5000`.
- **Measured (today, offline, orientation only):** `insightsCompute 20 iters, 44.17420 ms/iter, 4957904.0 bytes/iter`
  over a log at the ceiling (`tests/perf.lua`). The coalesced repaint (`Window.ScheduleRepaint`) folds a
  burst inside one frame, but a loot sequence spreads its drops, rolls and verdict refreshes over seconds,
  so each arrival costs one full Rows → Normalize → Filter → Period → Compute pass.
- **Impact:** with a long history and the Insights tab open during a boss's loot, every drop or roll
  update is a frame hitch of tens of milliseconds and ~5 MB of garbage. Unverified in client: no committed
  capture carries the `insights.compute` bucket.
- **Reachability:** Only players who keep the Insights tab on screen while loot is arriving and whose
  history is large (the cost scales with the log; the 44 ms figure is at the 5,000-drop ceiling).

### F-003 `[design]` `[error-handling]` `NS.StandDown` runs 26 cross-module teardown steps with no isolation, so one raise leaves the rest standing

- **Where:** `core/DropWatcher.lua:126-127` `local function runAll(list)` / `for _, fn in ipairs(list) do fn() end`,
  called at `:145` `runAll(NS.STAND_DOWN)`. The library latch does not catch either
  (`libs/LibKa0s/Lifecycle.lua:152` `if wanted then d.standDown() else d.standUp() end`).
- **Census:** `git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | xargs grep -c 'NS.STAND_DOWN\[#NS.STAND_DOWN + 1\]'`
  → 26 steps in 26 files; the same for `NS.STAND_UP` → 20 in 20 files (authored shipping Lua).
- **Problem:** the feature events and the bus are taken down first (`:141-142`), then the steps run in TOC
  order. If step *k* raises, steps *k+1…26* never run — their timers, tickers and frames stay live — while
  the latch has already recorded the addon as down.
- **Impact:** a half-stood-down addon is exactly the state slash-commands-§7 forbids, and nothing reports
  which steps were skipped. Re-enabling runs `NS.StandUp`, which re-arms modules that were never torn down.
- **Reachability:** Nobody today: no stand-down step is known to raise, and the suites (disabled 1-12) pass.
  It becomes reachable for any player who disables the addon the first time a future step, or a degraded
  path inside one, raises. Medium as a maintainability hazard on a MUST path.

### F-004 `[ux]` `[locale]` A failed send is never worded: the Retry tooltip prints the raw reason, and Ask/Offer/Announce print nothing in chat

- **Where:** `modules/WindowCells.lua:921` `local r = { row(L["Not sent"], tostring(reason or "?")), hint(L["Click to try again."]) }`
  (reached from `modules/MineCells.lua:466` `if state == "failed" then return L["Retry"], WC.WaitRows(state, who, reason) end`
  and the ask button). The reasons a failure carries are internal keys or a raw Lua message:
  `modules/Asks.lua:303` `if not chatType then return false, "noChannel" end`, `"noApi"`, and `:307`
  `if not ok then return false, errorText(err) end` with `:290` `if type(err) == "string" and err ~= "" then return err end`.
  In chat, `NS.PressAsk`, `NS.PressOffer` and `NS.PressAnnounce` print only for `state == "refused"`
  (`core/DropWatcher.lua:378`, `:550`, `:581` `elseif state == "refused" then`), so a `failed` send prints nothing.
- **Problem:** the review of 2026-11-28 (F-004 there) worded every *refusal* in chat; the *failure* path
  was left out on both surfaces. A stored Announce channel of *Raid* or *Instance* while in a five-player
  party fails `noChannel` (`modules/Asks.lua:157` `return (has and has(Compat)) and want or nil`); the click
  prints nothing and the button's tooltip reads `Not sent: noChannel`. A raising sender shows a Lua error
  string with a file path.
- **Impact:** the player cannot tell what went wrong or what to do (change the Announce channel). The
  standard's chat-as-player rule asks that a refusal be "a reported failure" and never dropped silently
  (events-frames-taint-§11).
- **Reachability:** Any player who sets *Announce channel* to Raid or Instance and announces from a party
  (a documented settings choice, `settings/SchemaRows.lua:431`), or whose send the client refuses.
- **Tests:** `tests/test_mine_cells.lua:135` `"Retry | • To: Seta | • Not sent: throttled | Click to try again."`
  and `tests/test_window_group.lua:256` `assertEqual(P(failed.tip[3]), "• Not sent: throttled")` pin the raw
  key in the tooltip (and `throttled` is not a reason the code ever produces). `tests/test_asks.lua:311`
  covers the `noChannel` failure itself but not what the player is shown.

## Low

### F-005 `[correctness]` The inspect queue can stay parked after combat if the Combat restriction outlives `PLAYER_REGEN_ENABLED`

- **Where:** `modules/Inspect.lua:160` `return store().parked or not NS.Restrictions.CanInspect()`;
  `:411` `if stoodDown() or s.inFlight or #s.queue == 0 or isParked() then return end` (returns without
  re-arming); `:602` `if not fighting then schedulePump(0) end` is the only resume. `CanInspect` is
  `modules/Restrictions.lua:103` `return not R.ActiveSet().combat`, and the Combat type counts while its
  hint **or** the client says so (`:71`). The broker has no RESTRICTION_CHANGED receiver.
- **Problem:** if the client still reports the Combat restriction when the regen edge's pump runs, the
  pump returns parked and nothing wakes it when the type clears. The next `I.Request` (a new drop's
  looter, an inventory change) unsticks it.
- **Impact:** queued looters' gear reads, and so their verdicts, wait for the next unrelated trigger;
  their status reads `combatParked` out of combat.
- **Reachability:** Any grouped player after combat, **only if** the Combat type clears after
  `PLAYER_REGEN_ENABLED` — an ordering not measured (`docs/midnight-quirks.md` says only that the type
  "follows the PLAYER_REGEN edges"). **Unverified.** `tests/test_inspect.lua:431` drives the edge alone.

### F-006 `[error-handling]` The broker's `notifying` flag is not restored if `NotifyInspect` raises

- **Where:** `modules/Inspect.lua:377-379` `notifying = true` / `NS.Compat.NotifyInspect(unit)` / `notifying = false`.
- **Impact:** a raise leaves `notifying` true for the session, so the hook (`I.OnNotifyInspect`) treats
  every later foreign inspect as the broker's own and stops yielding to other addons and to Blizzard's
  inspect window.
- **Reachability:** Nobody known: `NotifyInspect` is called only after `CanInspectUnit` and range gates
  pass, and no raise has been observed.

### F-007 `[ux]` Post my tradeables repeats one refusal per line, with wrong words for a channel mismatch, and sends its lines unpaced

- **Where:** `core/DropWatcher.lua:619` `local state, reason = NS.Asks.Request("announce", nil, ("post:%d:%d"):format(postSeq, i), { text = text })`
  and `:623` `NS.Print(L["Not announced: %s"]:format(sendRefusal("announce", reason)))` inside the per-line
  loop; `:510` `noChannel = NS.L["You are not in a group, so there is no channel to post in."]`.
- **Problem:** a failure prints once per line, all identical; for the stored-Raid-in-a-party case (F-004)
  the sentence says you are not in a group when you are. When chat is open, every line is sent in the same
  frame rather than paced (events-frames-taint-§11 SHOULD: about one line a second).
- **Reachability:** Players who post three or more tradeables (two links fit a line) with a mismatched
  stored channel, or whose send the client refuses.

### F-008 `[cross-addon]` LibKa0s minors are split across the collection: Drop Watcher (v1.124.1) runs LootHistory's or TradeCraft's newer files in a shared session

- **Where:** the class-2 loop prints two lines: 19 addons at `Feed:4 ForeverDB:4 …` (v1.124.1) and two at
  `Feed:5 ForeverDB:5 Recipes:1 …` (LootHistory v1.128.0, TradeCraft v1.127.0, per their CLAUDE.md
  provenance lines). Class 3 shows 9 differing files, each with a higher per-file minor in those two.
- **Problem:** LibStub admits the highest minor, so any session loading LootHistory or TradeCraft with
  Drop Watcher runs `DIAG_MINOR = 16`, `HEADER_MINOR = 4` and Feed/ForeverDB minor 5 — code Drop Watcher's
  suites never ran against (its kit and gate test v1.124.1).
- **Reachability:** Any player running Drop Watcher together with Ka0s Loot History or Ka0s TradeCraft —
  the newer minors win whichever loads first. Low: the minors are additive by contract and this is the
  normal mid-sweep state (this branch is the collection sweep); it closes when Drop Watcher re-vendors.
- **Repos involved:** DropWatcher, LootHistory, TradeCraft (and LibKa0s as the source).

---

## Checked and clean (no finding)

- **Taint / Blizzard symbols.** The only Blizzard-frame hooks are `HookScript("OnShow"/"OnHide")` on
  `GroupLootFrame1..4` (`core/CompatLoot.lua:343-344`), verified at
  `wow-ui-source@440c243e:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/GroupLootFrame.xml:652-655`
  (`<Frame name="GroupLootFrame1" inherits="MKBGroupLootFrameTemplate" id="1"/>` …) and the read of
  `frame.rollID` at `…/GroupLootFrame.lua:166` (`frame.rollID = rollID;`). Nothing is written to a
  Blizzard frame; no Blizzard `*_OnClick`/`*_Hide` is driven from addon code (events-frames-taint-§10).
  The gamepad roll list (`GamepadGroupLootRollFrame`, `…/GroupLootFrame.xml:610`) is gated off and recorded in
  `docs/known-limitations.md`. `hooksecurefunc("NotifyInspect", …)` is a C API hook, installed once,
  latch-gated.
- **Secret values.** Every client read in `core/Compat*.lua` passes `IsSecret`/`IsSafeKey` before use;
  the loot parser drops a secret line before any pattern; GUIDs are kept only as safe keys.
- **Events.** All registrations go through `NS.FEATURE_EVENTS` and are registered at `OnEnable`; per-client
  rows carry `clients`; `BAG_UPDATE_DELAYED` (not `BAG_UPDATE`) drives the trade scan. `CHAT_MSG_LOOT`'s
  GUID is argument 12 (`select(11, ...)` after the text) — correct.
- **Disabled state.** `tests/test_disabled.lua` asserts on the mock's registration set, drives
  `__fireUnconditional` per event, covers the latch in both orders, and carries `-- red under:` lines.
- **SavedVariables.** No direct `db.profile.<setting> =` write outside the schema seam (grep empty); the
  window geometry and toast state live in profile sub-tables by design.
- **Client detection.** `WOW_PROJECT_*` is read only in `core/Compat.lua`'s documented stub arm; no
  `GetBuildInfo` interface-number test.
- **Strata / levels.** No literal `SetFrameStrata("…")` or numeric `SetFrameLevel(n)` in authored code.
- **Prints.** No raw `print(` outside the library-missing fallback in `core/CoreSetup.lua`.
- **Perf brackets.** `core/PerfSetup.lua` declares 10 buckets; nine have exactly one authored `Perf.Note`
  site and `gear.rebuild` is bracketed by the library through the verdict host's `perf` (as its comment
  says). `within` nesting is declared for the nested ones.
- **LOC.** No authored file over 1500 lines; ten files sit in the 1000-1500 band
  (largest `tests/test_window_shell.lua` 1298, `modules/TestData.lua` 1222, `modules/WindowCells.lua` 1194;
  `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000'`).
- **Previous review (2026-11-28-2).** F-001 (skin notice timer), F-002 (golden suite), F-003 (rethrow
  stacks) and F-004 (refusal words in chat) are closed in code (`68f2eb8`, `ff8d5bb`, `ea292a9`,
  `77567f7`/`0f4ec0c`); F-004's tooltip half is this review's F-004.

## Audit referral (not a review finding)

Standard v2.127.0 added events-frames-taint-§11 (*Chat an addon sends as the player*), whose second
MUST reads "send only on a player's act … never unprompted". Auto-ask (`modules/AutoAsk.lua`, opt-in,
off by default) whispers on a timer after a setting was turned on, not after a per-send click. Whether
an opt-in setting is a "player's act" is the standards audit's question, not this review's; it is noted
here so the next `/dev-copilot:wow-standards-audit` reads it.
