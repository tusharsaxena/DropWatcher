# Execution plan (2026-12-13, issue-batch re-vendor)

Two commits, the copy first.

1. **The copy commit** (`RV-DW: re-vendor LibKa0s v1.132.0`): both payloads whole from `git archive v1.132.0`, the
   provenance line rolled, the icon declaration kept and the tag's prune re-run, the doc lines that state the
   bundled version as current moved (01_DELTA.md *Pins*), `tests/test_verdict_setup.lua`'s `MODULES.Sim` pin 8 -> 9,
   this bundle's 01 to 03 and the v1.131.1 span bundle. Gate: luacheck 0/0, Retail and Forever suites 0 failed, the
   seed tests, the 1500-line cap.
2. **The adoption commit, B1** (`RV-DW: test mode and the simulator draw the sample "you", never your name`):
   - Test first: `tests/test_real_name.lua`, every fixture case under the kit's real-name guard installed before
     any file loads (`tests/loader.lua`'s `opts.mock`). The mock's regions take their own `SetText`
     (`tests/wow_mock.lua`, `decorateText`), which replaces the guard's recorder on them, so the suite also keeps
     every object the mock builds and hands the guard each one's current text after every draw. Red before the
     code: test mode's tabs, its message preview and a simulated dungeon and raid named the sentinel.
   - `core/SimSetup.lua`: `NS.SampleYou()` (`Sim.SampleYouAs(nil, <classFile>, <spec>)`, the spec Retail's
     `PlayerSpecID`, Forever's `PlayerTalentTree().index`, through the verdict instance's reads) and
     `NS.SampleYouName()` (the unit-name shape: "First Surname" on Forever, one name on Retail).
   - The label sites: `modules/TestMode.lua` `you()`, `modules/SimWorld.lua` `you()`, `modules/LootFeed.lua`
     `shownLooter` (a simulated drop of yours), and `NS.CharFilter.Shown(key)` for the recorder key at
     `modules/GroupPlace.lua` (`GP.Who`), `modules/HistoryCard.lua` (Seen by), `modules/CharFilter.lua` (the
     dropdown's rows and its one-character label) and `modules/InsightsFilters.lua` (the Character filter).
     `modules/TestData.lua`'s alt moves to the sample realm.
   - Keys kept: a looter's GUID, `isSelf`, `isMine`, `seenBy` and the roster's `isPlayer` are untouched; the
     suite asserts your drops keep `isMine` and your GUID, and `test_test_mode` asserts the dropdown's values are
     still your real key with no row label naming you.
   - Re-pinned: `test_test_mode` and `test_test_mode_data` expect the alt on the sample realm.
   - Docs: `docs/data-flow.md` (the sample "you"), `docs/testing.md` (`test_real_name`), smoke rows STATE-15 and
     SIM-29, `docs/test-cases.md` regenerated and the README badge.
