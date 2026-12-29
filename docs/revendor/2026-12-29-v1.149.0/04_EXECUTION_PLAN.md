# Execution plan

One commit, R2-DW.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Tests first, red without the change: `tests/test_window_fade.lua` (the windows the scale tooltip names),
   `tests/test_verdict_setup.lua` (no line built while logging is off; the minors) and `tests/test_feed.lua` (a tradeable
   class-locked quest item from the chat line to the verdict, its kind on and off; red with VerdictFacts minor 2).
3. `toolScale = TOOL_SCALE` in `settings/Panel.lua`, `debugEnabled` in `core/VerdictSetup.lua`.
4. Docs, and smoke rows FADE-15 and COLL-13.
