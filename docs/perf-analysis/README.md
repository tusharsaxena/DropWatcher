# Perf analysis — Ka0s Drop Watcher

The store for **in-game** performance captures (performance-§8). An interpretation without its
record is an assertion, so every capture this repo cites lands here as a frozen bundle. What the
harness measures and why is on [performance.md](../performance.md).

## Bundle naming

`docs/perf-analysis/<YYYYMMDD-HHMMSS>/`, in local time, taken from the record's own timestamp
rather than from when the bundle was written.

## The three artifacts

| File | What it is |
|---|---|
| `report.md` | The text report the client printed after `/dw perf finish` |
| `dump.json` | The JSON dump, byte for byte as copied out of the client |
| `ANALYSIS.md` | The write-up, per the standards repo's `PERF_ANALYSIS.md` playbook |

Bundles are never edited and never pruned.

## Record schema

The record is LibKa0s-Perf's, not this addon's: `lib.SCHEMA` in `libs/LibKa0s/Perf.lua`, documented
field by field in the library's `docs/api/Perf/`. The buckets are declared in `core/PerfSetup.lua`.

## How to capture

1. `/dw perf` opens the step panel.
2. Run Experiment A, then Experiment B, then finish.
3. Copy the report and the dump.
4. Run `/dev-copilot:wow-perf-analysis` with both; it writes the bundle here.

Offline runs (`lua tests/perf.lua`) are not captures. They are recorded with the automated-test
battery in [`automated-tests/`](../automated-tests/RESULTS.md).

## Captures

Three captures so far: two on Retail and one on WoW Forever. Smoke check DIAG-4 (the `feed.add`
nesting) records the owner's pass of 2026-10-23, but no capture here observes loot inside the clean
arm, so the bundle DIAG-4 asks for is still owed.

Forever arms run about 30–40 s, which is what a Forever session allows. The ±0.3 ms/frame
resolution floor was measured on 60–80 s arms, so on Forever captures it is wider by an amount no
capture has measured; read their frame-time deltas accordingly and read the buckets as the cost.

| Stamp | Addon version | Label | What it measured | Bundle |
|---|---|---|---|---|
| 20261210-120439 | 1.1.0 | `2026-12-10 12:02` | First Forever capture (interface 16001): solo level-48 hunter in Desolace, 33.2 s and 35.2 s. Three `tradeTimer.scan` calls (0.0154 ms each, 0.0014 ms/s) were the only addon code measured; nine buckets never fired (no loot in combat, window unbuilt, solo); the -0.45 ms/frame delta is under the floor and backwards | [ANALYSIS](20261210-120439/ANALYSIS.md) |
| 20261025-153429 | 1.0.0 | `2026-10-25 15:30` | Two trash pulls in Murder Row, party of 5, 62.0 s and 69.3 s. One `tradeTimer.scan` (0.0154 ms, 0.00025 ms/s) was the only addon code measured; the -0.47 ms/frame delta is inside the floor and backwards | [ANALYSIS](20261025-153429/ANALYSIS.md) |
| 20261017-010913 | 0.1.0 | `2026-10-17 01:04` | Two trash pulls in Murder Row, party of 5, 19.1 s and 15.0 s. No bucket fired, so it measured no addon code; the -2.35 ms/frame delta is backwards (the pulls differed) | [ANALYSIS](20261017-010913/ANALYSIS.md) |
