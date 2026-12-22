# Summary: LibKa0s v1.137.0 -> v1.138.0 (Ka0s Drop Watcher)

- **Tag:** v1.137.0 -> v1.138.0 (local tag, `7faae3b1`), base from the CLAUDE.md provenance line,
  cross-checked against `74add50` (the last payload commit). Kit revision 78 -> 81. Per-file minors in
  `01_DELTA.md` 3c: six new files (CoreIcon, TooltipBlockRoles, WaypointArrowProvider, SkinPaintTitle,
  WidgetsReorderPool, WidgetsVirtualBand), no new major. No cross-major skew.
- **Span bundle:** none. **Base correction:** none (Step 0 ok).
- **Diffs after the copy:** content and bytes empty against the tag before the prune, both payloads.
- **Delivered for free (class A):** library icon crops at 0.08; the bounded header title between
  skin replays; the fold's mode word in the title's face across skin switches; kept-body view
  switches (no `keep` tab here yet); 0.4 MB less Lua at load (no Forever data files).
- **Contract blockers, fixed in the re-vendor commit only as far as the gate needed:**
  1. `modules/CompactChrome.lua` `placeTitle`: the unchanged-place skip also reads the title's own
     point (`placedAt`), so the library's bounded lay (`S.TitleBar` place, a skin replay, the bar's
     `OnSizeChanged`) is put back by the next pass (RX-30 cases in `tests/test_skin_host.lua`).
  2. `modules/Window.lua` `foldMarker` passes `place = TB.MarkerPlace(f)` (new in
     `modules/WindowTitleBar.lua`, the word where the fold put it), so WidgetsHeader 8's
     `Skin:RelayTitle` does not re-center the compact title (`tests/test_compact_chrome.lua`).
  3. `settings/OptionsSetup.lua`: the degraded stub gains `H.KeepProbe` (OptionsTabbed 5).
  4. `tests/perf_budgets.lua` ceilings: `fold` 15600 bytes / 24 api, `page_general_Simulator` 62000
     bytes, `reportWhitelist` and `reportBlacklist` 4000 bytes.
- **Forever declaration:** `LibKa0s forever: no.` written under the icons line; the prune removed
  `LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`,
  `RecipesForever.lua` and `GatherNodes.lua`. The TOC lists only `libs\LibKa0s\LibKa0s.xml`.
- **Icons:** `LibKa0s icons:` line kept unchanged (32 names): Open Iconic 30 kept, Phosphor 1,
  Game-icons 1; sound packs: all removed (none declared). No provenance split. **README credits:**
  unchanged (all three sets still ship). **Dead stub mirrors:** none.
- **Docs moved with the bytes:** `docs/ARCHITECTURE.md` (v1.138.0, thirty majors, six unwired),
  `docs/module-map.md` (v1.138.0), `DEPENDENCIES.md` (ForeverDB no longer shipped). `docs/test-cases.md`
  unchanged (the inventory did not move: 2803).
- **Left for IR-R-DropWatcher:** `tests/run.lua` `bootAddon` still fires `PLAYER_ENTERING_WORLD` at
  ForeverDB's `__loadFrame`, now always absent here (guarded, harmless).
- **Refresh file:** none.
- **Adopted in this step:** nothing. **Pre-decided for IR-R-DropWatcher:** B1, B2 (`03_DECISIONS.md`).
- **Declined:** none; no GitHub issue filed (non-interactive run). B3, B4 deferred, out of scope.
- **Gate after the copy:** see the commit `IR-RV-DropWatcher: re-vendor LibKa0s v1.138.0` (Retail and
  Forever 0 failed, both also with `--jobs auto`; luacheck 0/0; `tests/perf.lua` exit 0;
  `tools/seeds` pytest green).
