# Execution plan (2026-12-09, LG re-vendor)

One commit per adopted candidate, characterization test first, then luacheck 0/0, both clients' suites and the seed
tests green. Run in this order (a live defect, then the recorded gaps, then the rest).

| # | Files | Test written first | Proving assertion | Commit |
|---|---|---|---|---|
| B1 | `settings/Schema.lua`, `settings/Panel.lua`, `modules/History.lua`, `modules/HistoryRetention.lua`, new `tests/test_confirm_combat.lua`, `docs/settings-panel.md`, `docs/testing.md`, smoke PANEL-13 | in combat: Reset all settings' button and the page Defaults, Purge history…'s button, and each popup's `OnAccept` | in combat no popup is shown, an accept writes nothing (the settings, the history and the retention window unchanged), the library's gray notice prints once and each refusal writes its `Cfg` line; out of combat each act runs as before; `/dw resetall`'s accept keeps the addon's own rule | `f72e8d0` |
| B2 | `docs/data-flow.md` | none (docs) | the table cites `version-8.3.13.6-docs.md`, H7 reads three surfaces onto one handler | `88331b6` |
| B3 | `docs/ARCHITECTURE.md` | none (docs) | the out-of-scope sentence names `docs/settings-rework/<date>/` | `d29338f` |
| B4 | `settings/Panel.lua`, `docs/schema.md`, `tests/test_test_mode.lua` | the composed row's own default is `false` with no host `defaults.testMode`; the reset with test mode off prints nothing | the TS-5 reset case still passes with the host default gone | `9e1cda5` |
| B5 | `modules/SimPanel.lua`, `tests/test_sim_panel.lua`, smoke | `F.close == "session"`; idle the panel is closable, running it is pinned | the renderer's pin follows a start and a stop | `a7e6c1d` |
| B6 | `tests/run.lua` | none (the suites that call `T.secret` / `T.isSecret` are the test) | both clients green with the two lines gone | `f5213cd` |

As run: B1's suite went red in four of five cases first (the slash case passes by design); B4's first case went red
on the host default; B5's case went red on `close == false`. A first draft of B4's second case asserted the reset
wrote nothing, and was wrong: the reset makes the first-run skin picker due, whose preview turns test mode on and
off (the TS-5 case says so). It was replaced by the row's `set(false)` while off, which is the value-based claim.
