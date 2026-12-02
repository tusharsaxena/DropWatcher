# Summary: LibKa0s v1.120.0 -> v1.124.0

- **Moved:** from v1.120.0 (the base, read from the CLAUDE.md provenance line) to the tag v1.124.0. Minors moved:
  CorePixel 1 -> 2, Tooltip 1 -> 2, Widgets 30 -> 31, WidgetsDragHandle 17 -> 18, WidgetsHeader 2 -> 3,
  DebugLogDiagnostics 13 -> 15, Options 38 -> 39, OptionsTabs 17 -> 18, OptionsSwitch 1 -> 2 and
  IconBrowser 2 -> 3. New: the majors Feed (with five parts) and TooltipBlock, plus WidgetsDragPlace 1 and
  OptionsIconChooser 1. Kit revision 67 -> 68 (`01_DELTA.md`). No span bundle and no base correction.
- **Copy:** both payloads were copied whole from `git archive v1.124.0`, and the content diffs were empty before the
  prune. The prune (the tag's `tools/prune-icons.lua`) kept the 32 declared icons and no sounds, so nothing under
  `libs/LibKa0s/media/` changed. The `LibKa0s icons:` line is unchanged, and so are the README credits.
- **Blockers fixed in the re-vendor commit (RV124-DW):**
  - `tests/run.lua` declares the kit suite `test_toc_paths` (kit revision 68, `toc-file-§5`). Every TOC comment
    path resolves, so the TOC is unchanged.
  - `settings/OptionsSetup.lua`'s library-absent Helpers stub gains `IconChooser`, `IconChooserLease`,
    `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown`, the five public members Options 39
    attaches. Without them the Options surface-parity case fails.
- **Contract changes:** none. Every change in the range is additive, and no suite here pins a minor that moved.
- **Gate:** `ka0s-bounded luacheck .` reports 0/0 in 266 files. `ka0s-bounded lua tests/run.lua` gives 2614
  passed, 0 failed, 6 skipped. `KA0S_KIT_CLIENT=forever` gives 2502 passed, 0 failed, 113 skipped.
  `python3 -m pytest -q tools/seeds` gives 14 passed.
- **Candidates and decisions (M2, RV124A-DW):** five candidates (`02_CANDIDATES.md`), decided by the owner's upfront
  rulings of 2026-12-01 and the lead's clear-win rule (`03_DECISIONS.md`); the plan is `04_EXECUTION_PLAN.md`.
  - **Adopted:** `tooltip2-placeor-follow` (`RowTooltip` places through Tooltip minor 2's `PlaceOr`, its own
    attach-above kept only for the library-absent install; the item buttons' and the Rolls panel headers' item
    tooltips follow their growth through `FollowGrowth`), `pixelsize` (`IconStyle`'s edge reads `Core.PixelSize`;
    `Compat.PixelFactor` and its case are gone) and `keybind-mock` (`tests/test_bindings.lua` passes its mock to
    `Kit.keybindThroughTab`; the global `LibStub` swap is gone).
  - **Declined (owner ruling, no issue):** `itemtip-refill-rows` and `tipgrid-tooltipblock`, the TooltipBlock port of
    the refill hook and the tip grid.
  - **Gate at RV124A-DW:** `ka0s-bounded luacheck .` 0/0 in 266 files; `ka0s-bounded lua tests/run.lua` 2618 passed,
    0 failed, 6 skipped; `KA0S_KIT_CLIENT=forever` 2506 passed, 0 failed, 113 skipped; `pytest tools/seeds` 14 passed;
    no Lua file over 1500 lines. `docs/test-cases.md` regenerated and the README badge set to 2618.
  - **Smoke owed:** FEED-116 (late-growing item tooltips) and ICON-6 (the icon edge on `PixelSize`), in
    `docs/smoke-tests.md`.
