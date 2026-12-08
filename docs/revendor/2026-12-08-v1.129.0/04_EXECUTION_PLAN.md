# Execution plan (2026-12-08, RV-DropWatcher)

One commit per adopted candidate, characterization test first, then luacheck 0/0, both clients' suites and the seed
tests green. Each was run in this order.

| # | Files | Test written first | Proving assertion | Commit |
|---|---|---|---|---|
| B1 | `tests/wow_mock.lua`, `tests/test_disabled.lua`, `docs/testing.md` | disabled 3 asks `m.__fireHooks("NotifyInspect", "party1")` | answers 1 (was 0 while the mock's own `hooksecurefunc` replaced the kit recorder); no write, print, frame, timer or stamp | `9c5da0f` |
| B2 | `settings/PageEditors.lua`, `settings/ListEditors.lua`, new `tests/test_flush_notes.lua`, smoke PANEL-12 | four cases, all seen red | `T.flushNotes` empty on Messages > Templates; each spacer under the Columns note, the Item lists description and above the situation table is a library spacer of `ROW_VSPACER` | `8055373` |
| B3 | `modules/Sim.lua`, `core/DropWatcher.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_panel.lua`, smoke SIM-27 | the shown-edge case, seen red | `NS.Sim.ShowPanel`'s source is the library's `SimPanel.lua`; one refresh per show, hide, close-mark hide and later show, none for a repeated show | `55a887b` |
