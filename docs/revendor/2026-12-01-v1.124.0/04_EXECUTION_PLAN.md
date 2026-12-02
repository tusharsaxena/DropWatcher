# 04 — Execution plan

Milestone M2 of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. One item in this repo, on the run
branch `feat/2026-12-01-revendor-libka0s-v1-124`.

1. **RV124A-DW: clear-win adoptions** (`tooltip2-placeor-follow`, `pixelsize`, `keybind-mock`).
   - Characterization first (`tests/test_row_tooltip.lua`): a row's item button opens the game's item tooltip owned at
     `ANCHOR_NONE`, placed by the body rule on its row, with the click hint. The existing body, chrome, fallback and
     icon-edge cases stay as they are.
   - New behaviour: an item tooltip that grows after Show is placed again (on `OnSizeChanged` and on the next frame),
     never once another frame owns it or it is hidden; a Rolls panel header's item tooltip follows too. The icon edge
     reads `Core.PixelSize`, with a case for the library-absent arm.
   - Adoption: `modules/RowTooltip.lua` places through `PlaceOr` (chrome, and the body rule as a function kind) and
     gains `RT.FollowGrowth`; `modules/WindowGroup.lua` and `modules/RollsPanel.lua` follow their item tooltips;
     `modules/IconStyle.lua` reads `Core.PixelSize`; `Compat.PixelFactor` and its case go;
     `tests/test_bindings.lua` passes its mock to `Kit.keybindThroughTab`.
   - Docs: the comment and doc mentions of `Compat.PixelFactor`, `docs/test-cases.md` regenerated, the README test
     badge, the smoke checks FEED-116 and ICON-6.

Gate at the commit: `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` through `ka0s-bounded`
(0 failed), `ka0s-bounded luacheck .` 0/0, `python3 -m pytest -q tools/seeds`, every Lua file at 1500 lines or fewer.
