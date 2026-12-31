# Test and sim mode re-look 2026-12-31, second run: 02 Coverage (Ka0s Drop Watcher)

Marks as in the 2026-12-26 bundle. The rows are the same on Retail and WoW Forever.

| # | Row | Test mode | Simulator | Suite and smoke | Fix |
|---|---|---|---|---|---|
| E-a | The trade estimate raises: the drop reads unknown, and one debug line says why | n/a: it needs a defect | n/a | K:test_debug_rows | none |
| O-b | The TEST or SIM strip of a toast at a low opacity (the first run's TS-1) | T, solid | S, solid | K:test_toast; M:TOAST-11 | closed |

**Totals:** 1 row drawn by both modes, 1 `K` only. The rows of the earlier bundles stand: their cases are green in the
baseline.

## Do the samples make the estimate raise?

Until DC-17 such an error left no trace, so a sample could have been showing an unknown trade for the wrong reason. In
a scratch copy the estimate wrote every call and every caught error to a file while the whole suite ran, the test mode
and scenario suites included. Retail made 11734 calls and WoW Forever 2649. The only errors were the ones DC-17's own case
plants.

## Event-driven features with no scenario step

None is new.

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, test mode, marker, simulator and sample characters | Compliant: the text did not change, nor did any code it governs since TS-1 |
| preview-mode, *Kept current at every release*: Coverage | Nothing new to draw |
| Currency | Compliant: no id changed |
| Fidelity | Compliant: no sample or step names a removed member or a renamed setting, and every scenario plays to its end (`test_sim_scenario`, `test_sim_e2e`) |
