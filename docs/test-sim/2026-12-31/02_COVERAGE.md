# Test and sim mode re-look 2026-12-31: 02 Coverage (Ka0s Drop Watcher)

Marks as in the 2026-12-26 bundle: `T` test mode, `S` a scenario step or host verb, `K` a headless case only,
`M` a smoke row, `n/a` cannot apply. State before this run's fix. Every row is the same on Retail and WoW Forever.

| # | Row | Test mode | Simulator | Suite and smoke | Fix |
|---|---|---|---|---|---|
| O-a | A toast at another opacity, live on the ones on screen | T | S: any loot step | K:test_settings_review; M:PANEL-16 | none |
| O-b | The TEST or SIM strip of a toast at a low opacity | **T, wrongly**: the strip fades with the toast | **S, wrongly**: the same | neither | TS-1 |
| O-c | The close mark of a toast at a low opacity | T | S: any loot step | the library's own suite; M:PANEL-16 | none |
| S-a | The picked sound, on the picked channel | T | S: any loot step | K:test_settings_review; M:PANEL-17 | none |
| S-b | A picked sound no addon registers any more | n/a: needs an addon removed | n/a | K:test_settings_review | none |
| D-a | The report's pending section while rolls are open | n/a: it reads live rolls, never samples | S:`roll` | K:test_debug_rows | none |

**Totals, 6 rows a client:** 5 drawn by a mode, one of them wrongly (O-b), and 1 `K` only (S-b). After the fix, none
wrongly.

The rows of the earlier bundles stand: their cases are green in the baseline.

## Event-driven features with no scenario step

None is new.

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, the test mode's marker (a visible text marker) and *Where the strip sits* | **TS-1.** At the 10% end of Toast opacity the strip is drawn at 10% as well. The library keeps the strips it docks on its own displays solid for this reason (`libs/LibKa0s/WaypointArrow.lua:1133`, `FeedInput.lua:132`) |
| frame-layering-§2, a control does not take its display's opacity | Compliant: the shell keeps the close mark solid |
| preview-mode, simulator and sample characters | Compliant; nothing since 2026-12-30 touches them |
| preview-mode, *Kept current at every release*: Coverage | Every new look is drawn by both modes |
| Currency | Compliant: no id changed |
| Fidelity | Compliant: no sample or step names a removed member or a renamed setting, and every scenario plays to its end (`test_sim_scenario`, `test_sim_e2e`) |
