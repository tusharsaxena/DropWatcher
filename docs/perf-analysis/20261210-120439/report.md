# Capture — 20261210-120439

What the client printed, copied out of the debug console after `/dw perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json). Every line of the run is a `[Perf]` line: nothing else logged during it.

## The report

```
12:04:39 | [Perf] capture: 2026-12-10 12:02  (DropWatcher, schema 2, v1.1.0)
12:04:39 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:04:39 | [Perf] where:     Desolace
12:04:39 | [Perf] group:     solo
12:04:39 | [Perf] active:       33.2s    5928 frames   178.8 fps    5.59 ms/frame
12:04:39 | [Perf] suspended:    35.2s    5819 frames   165.5 fps    6.04 ms/frame
12:04:39 | [Perf] delta:                                                   -0.45 ms/frame
12:04:39 | [Perf]
12:04:39 | [Perf] bucket            calls   total ms       ms/s    max ms
12:04:39 | [Perf] tradeTimer.scan        3       0.05      0.001     0.017
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes.

```
12:02:53 | [Perf] run started — 2026-12-10 12:02
12:02:53 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:02:53 | [Perf] where:     Desolace
12:02:53 | [Perf] group:     solo
12:02:53 | [Perf] perf run STARTED — 2026-12-10 12:02
12:02:54 | [Perf] experiment A armed (addon active) — waiting for combat
12:03:05 | [Perf] Experiment A RECORDING — combat started
12:03:38 | [Perf] Experiment A ENDED — 33.2s, 5928 frames, 178.8 fps
12:03:52 | [Perf] addon SUSPENDED — inert
12:03:52 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:04:00 | [Perf] Experiment B RECORDING — combat started
12:04:35 | [Perf] Experiment B ENDED — 35.2s, 5819 frames, 165.5 fps
12:04:39 | [Perf] run finished — A 33.2s / 5928 frames, B 35.2s / 5819 frames
12:04:39 | [Perf] addon RESUMED — events and frames restored
12:04:39 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:04:39 | [Perf] {"addon":"DropWatcher","buckets":{"tradeTimer.scan":{"calls":3,"maxMs":0.0166,"totalMs":0.0462}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":178.7804,"frames":5928,"msPerFrame":5.5935,"seconds":33.1580},"deltaMsPerFrame":-0.4500,"suspended":{"avgFps":165.4676,"frames":5819,"msPerFrame":6.0435,"seconds":35.1670}},"interface":16001,"label":"2026-12-10 12:02","schema":2,"source":"ingame","timestamp":1796884479,"version":"1.1.0"}
```
