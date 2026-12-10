# Analysis — 20261210-120439

- **Addon:** DropWatcher 1.1.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `DropWatcher`, the repository this bundle sits in; dump
  `version` = `1.1.0`, matching `DropWatcher.toc:5` (`## Version: 1.1.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the
  Forever half of the TOC's `## Interface: 120105, 16001` (`DropWatcher.toc:1`). Both arms have
  frames (5928 and 5819), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json):
  33.1580 → 33.2 s, 178.7804 → 178.8 fps, 5.5935 → 5.59; 35.1670 → 35.2 s, 165.4676 → 165.5 fps,
  6.0435 → 6.04; delta −0.4500 → −0.45 (and 5.5935 − 6.0435 = −0.4500); `tradeTimer.scan` 0.0462 →
  0.05 ms, 0.0462 / 33.1580 = 0.0014 → 0.001 ms/s, 0.0166 → 0.017 max. Nothing failed.
- **Captured:** 2026-12-10 12:04 local (the record's `timestamp`, which is when the run finished),
  label `2026-12-10 12:02`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter · Desolace (no subzone) · solo
- **Delta:** −0.45 ms/frame — **unresolved**: below the ~0.5 ms/frame line, on arms too short for the
  floor to be calibrated, and backwards (the suspended arm was slower)
- **Previous capture:** [20261025-153429](../20261025-153429/ANALYSIS.md)

## Headline

The first DropWatcher capture on WoW Forever, and the first on 1.1.0. Over 33.2 s of solo combat the
addon ran one piece of measured code three times: `tradeTimer.scan`, 0.0462 ms in all, **0.0014 ms
per second of combat** ([`dump.json`](dump.json)). The frame-time delta (−0.45 ms/frame) resolves
nothing: it is under the line, the arms are about half the length the floor was measured on, and it
points the wrong way. Nine of the ten declared buckets never fired, and that is the real result: a
solo hunter in open world, with the window off screen and loot picked up between pulls, exercises
almost none of a group-loot addon's combat path. There is nothing in the addon's code to act on;
DIAG-4's bundle is still owed.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 33.1580 | 5928 | 178.7804 | 5.5935 |
| suspended (addon inert) | 35.1670 | 5819 | 165.4676 | 6.0435 |
| **delta** (active − suspended) | −2.009 | +109 | +13.3128 | **−0.4500** |

The delta is unresolved, for three reasons, each enough on its own:

1. **It is under the line.** At 0.45 ms/frame it is below the roughly 0.5 ms/frame at which
   `performance-§8` says a delta starts to carry information.
2. **The floor is not calibrated for these arms.** The ±0.3 ms/frame run-to-run spread was measured
   on 60–80 s arms. These ran 33.2 s and 35.2 s, about half that, so the spread here is wider by an
   amount no capture has measured. Arms of this length are what a Forever session allows, so this is
   a property of the client's captures rather than a protocol slip.
3. **It is backwards.** Arm B, with the addon inert, drew frames more slowly (6.04 ms) than arm A with
   it running (5.59 ms). That is the environment moving between the two pulls, not a speed-up the
   addon causes.

For scale, the buckets account for 0.0000078 ms per frame of arm A (0.0462 ms over 5928 frames), so
the delta's magnitude is about 58,000 times what the addon's measured Lua could explain, and in the
wrong direction. Arm B ran 2.009 s (6.1%) longer than arm A; combat gating sets each arm's length by
when its pull ends.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
33.1580 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `tradeTimer.scan` | 3 | 0.0462 | 0.0014 | 0.0166 | none declared — a root (`core/PerfSetup.lua:29`) |
| `parse` | — | — | — | — | root (`core/PerfSetup.lua:21`); **absent: never fired** |
| `inspect.read` | — | — | — | — | root (`core/PerfSetup.lua:22`); **absent: never fired** |
| `feed.add` | — | — | — | — | root (`core/PerfSetup.lua:23`); **absent: never fired** |
| `evaluate` | — | — | — | — | declares `within: feed.add` (`core/PerfSetup.lua:27`); **absent**, parent not observed |
| `quality.gate` | — | — | — | — | declares `within: feed.add` (`core/PerfSetup.lua:28`); **absent**, parent not observed |
| `gear.rebuild` | — | — | — | — | root (`core/PerfSetup.lua:30`); **absent: never fired** |
| `window.refresh` | — | — | — | — | root (`core/PerfSetup.lua:31`); **absent: never fired** |
| `insights.compute` | — | — | — | — | declares `within: window.refresh` (`core/PerfSetup.lua:33`); **absent**, parent not observed |
| `insights.layout` | — | — | — | — | declares `within: window.refresh` (`core/PerfSetup.lua:34`); **absent**, parent not observed |

**Total accounted cost: 0.0014 ms per second of combat** (0.0462 ms over 33.1580 s), from the one
root that fired. No nested bucket fired, so there is nothing to exclude and no observed or mixed
containment to bound: the figure is exact for what was bracketed. That is 0.0000078 ms per frame
against a 5.5935 ms frame.

The ratios that survive a change of combat duration:

- **0.0154 ms per scan** (0.0462 / 3); worst single scan 0.0166 ms, 0.3% of one 5.59 ms frame.
- **0.090 scans per second** (3 / 33.1580). `TT.THROTTLE` is 2 s (`modules/TradeTimer.lua:65`) and
  asks inside a throttle window share one scan (`modules/TradeTimer.lua:378-386`), so the ceiling was
  about 16 scans in this arm. Three means the asking events were sparse, not that the throttle bound.

### Why the scan costs what it costs

`TT.Scan` brackets only `scan()` (`modules/TradeTimer.lua:363-368`). `scan()` walks the bags only
when you have own drops in the live feed (`modules/TradeTimer.lua:344-345`: `own.n > 0 and
bagItems(own) or {}`), and `ownDrops()` counts records in `NS.LootFeed.Drops()` that are yours and not
test drops (`modules/TradeTimer.lua:243-255`). The post-run diagnostics the lead took (debug logging
switched on at 12:04:41, after the run, so they describe the state just after it rather than during
it) read `drops group=0 mine=0`, with 23 drops hidden as not watched or below the quality gate. With
`own.n` at 0 the bag walk is skipped, so each 0.0154 ms scan is a pass over an empty feed list plus
the store write: the fixed cost of the path. On Forever the tooltip read would be skipped even with
own drops: `tradeTimer` is a Retail-only feature (`core/Constants.lua:404`), and `readEntry` marks
every entry `permanent` without reading the trade line (`modules/TradeTimer.lua:322-325`).

What asked for the three scans: `BAG_UPDATE_DELAYED` or `LOOT_CLOSED`
(`modules/TradeTimer.lua:397-402`), or a `DropAdded` for your own drop
(`modules/TradeTimer.lua:409-412`). With no own drop in the feed it was a bag change or a closed loot
window during arm A; the record cannot say which.

### What the run did not exercise

Nine declared buckets never fired. Each absence is a result about the run, and each has a reason in
the code:

- **`parse` and `feed.add`**: no `CHAT_MSG_LOOT` line arrived inside arm A. `LP.Parse` brackets every
  loot line (`modules/LootParser.lua:233-238`, reached from `OnChatMsgLoot` at
  `modules/LootParser.lua:289-291`), so even a refused line would have noted `parse`. Solo, the
  player loots corpses between pulls, out of combat, and the arms close at combat end. The post-run
  notes agree: the parser had 46 hits over the session, the last on the player's own loot between
  pulls, none inside a recording window.
- **`evaluate` and `quality.gate`** run inside `LF.Receive` (`modules/LootFeed.lua:459-466`) or at
  top level on a later re-judge. With no receipt they never ran, so their declared `within: feed.add`
  is **unobserved** again. This capture neither confirms nor contradicts the nesting.
- **`inspect.read`**: the inspect broker reads *another group member's* gear
  (`modules/Inspect.lua:2`) and parks in combat (`modules/Inspect.lua:24`). Solo and in combat, it
  had nobody to read.
- **`gear.rebuild`**: by design it cannot fire inside a combat-gated arm on a bag event. The verdict
  instance's `deferWhile` is `NS.Restrictions.InCombat()` (`core/VerdictSetup.lua:168`), and
  `OnGearEvent` parks a `BAG_UPDATE_DELAYED` that arrives while it holds, rebuilding only on
  `PLAYER_REGEN_ENABLED` (`libs/LibKa0s/VerdictGear.lua:348-360`), which is the edge that closes the
  arm. The same bag events that asked for the trade scans were held here. Only an equipment change,
  a talent change or a level-up in combat (`libs/LibKa0s/VerdictGear.lua:518-530`) could reach it.
- **`window.refresh`, `insights.compute`, `insights.layout`**: `Window.Refresh` returns before its
  bracket when the frame was never built (`modules/Window.lua:558-560`). The post-run diagnostics read
  `window built=false shown=false shouldShow=false` (compact mode), so the window was not on screen
  during the run and none of its repaint work, nor the Insights tab's inside it, could run.

The post-run notes also say the window's tickers (footer, countdown, trade timer, pending, rolls
panel) were not running; the trade ticker never starts on Forever because no entry is ever live
(`modules/TradeTimer.lua:43-48`). None of those has a declared bucket.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **The pull.** Arm A recorded 12:03:05–12:03:38 and arm B 12:04:00–12:04:35: two different pulls,
  22 s apart, with the suspend landing at 12:03:52, before arm B armed. Nothing ties them to the same
  mob, and the backwards delta says the second was heavier on the client.
- **Arm length.** 33.158 s against 35.167 s, both about half the 60–80 s the floor assumes.
- **No `/reload` and no zone change.** One `run started` banner, no `[Init]` line, no world
  transition. The `where:` line is taken once, at 12:02:53, so arm B's zone is inferred from the
  absence of a transition.
- **Solo, open world, both arms.** Desolace is a quiet zone, which is what `performance-§7` asks for.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed and `addon
  RESUMED — events and frames restored` only after `run finished`, as `performance-§6` requires.
  `dump.json` carries one aggregate `buckets` object for the run, so "arm B contributed nothing" is
  the library's design rather than something this record shows.
- **Other addons.** The record does not say what else was loaded. The post-run notes name Pawn as a
  loaded optional dependency; protocol step 1 asks for the addon under test and the stock UI only.

## What moved

Compared against [20261025-153429](../20261025-153429/dump.json) on `ms/s` and per-call ratios. The
comparison is weak: different client (Forever 16001 against Retail 120105), different version (1.1.0
against 1.0.0), different character and class (level 48 Hunter against level 90 Protection Paladin),
solo against a party of five, and a different zone (Desolace against Murder Row).

| Figure | 20261025 | 20261210 | Movement |
|---|---|---|---|
| Accounted cost | 0.00025 ms/s | 0.0014 ms/s | ×5.6 |
| `tradeTimer.scan` calls per second | 0.0161 (1 in 62.0 s) | 0.090 (3 in 33.2 s) | ×5.6 |
| ms per scan | 0.0154 | 0.0154 | unchanged |
| worst single call | 0.0154 ms | 0.0166 ms | +8% |
| Delta | −0.47 ms/frame | −0.45 ms/frame | both backwards, both under the line |

- **The ×5.6 is call frequency, not cost.** The per-scan figure did not move (0.0154 ms both times),
  so the rise in ms/s is more bag or loot-window events per second in this run's arm A, on another
  client with another playstyle. It says nothing about the addon getting slower.
- **The worst call is up 8%, on three samples against one**: noise at this size.
- **Not moved:** the record schema (2); the only bucket that fires in a combat-gated arm
  (`tradeTimer.scan`, in both captures); and the `feed.add` family, still absent.
- **New since the last capture:** `insights.compute` and `insights.layout` are declared now
  (`core/PerfSetup.lua:33-34`) and were not among the eight buckets 20261025's analysis lists; they
  never fired here because the window was not built.

## Actions

1. **DIAG-4's bundle is still owed, and this capture could not have supplied it.**
   `docs/smoke-tests.md:739` (DIAG-4) asks for a dungeon, a group and a boss kill with its loot in the
   clean arm; this was solo open-world trash. It is the third capture to leave `evaluate` and
   `quality.gate` unobserved inside `feed.add`. Carried forward from 20261025-153429's Action 1,
   still open, including its question about whether combat-gated arms can see `feed.add` at all when
   loot arrives after combat ends.
2. **To measure the window on Forever, show it during arm A.** `window.refresh` and both Insights
   buckets cannot fire with the frame unbuilt (`modules/Window.lua:558-560`); a capture with the
   window open (any mode) would give Forever its first repaint figures. **New here.**
3. **Read `gear.rebuild`'s absence from bag-driven arms as by design, not as an unreached bracket.**
   It is deferred out of combat (`libs/LibKa0s/VerdictGear.lua:348-360`). If a capture is ever wanted
   for it, swap a piece of gear during arm A (`PLAYER_EQUIPMENT_CHANGED` is not deferred).
   **New here.**
4. None for the addon's code. Its one measured cost in 33 s of combat is 0.0462 ms.

**Baseline for Forever (solo, window unbuilt, no loot in combat):** 0.0014 ms/s accounted cost,
0.0154 ms per trade scan, 0.0166 ms worst call, 0.090 scans per second.
