# Execution plan

One commit, RV-DW.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Re-pin `tests/test_verdict_setup.lua` (Verdict 5), the one suite the payload alone turned red.
3. Tests first, red without the row: `tests/test_window_fade.lua` (the fourth row, its default, a write through the addon's
   seam, `W.ToolScale`, and an open console resized at once), `tests/test_schema_rows.lua` (the stored path) and
   `tests/test_settings_pages.lua` (a composed row says its default once).
4. `toolScale = true` in `settings/Panel.lua`, `toolScale = 1` in `defaults/Profile.lua`. An added key, so no schema step.
5. Font size's tooltip no longer holds `Default: `, which had made the library leave the sentence out.
6. The two byte ceilings the fourth row moves in `tests/perf_budgets.lua`, docs, and smoke rows FADE-13 and FADE-14.
