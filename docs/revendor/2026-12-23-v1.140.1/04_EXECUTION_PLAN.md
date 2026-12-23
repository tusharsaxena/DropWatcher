# Execution plan: LibKa0s v1.140.0 -> v1.140.1

1. `LN-RV2-DropWatcher`, one commit: both payloads, the prune, the provenance line, this bundle, and the
   re-pins the delta needs: `tests/test_load_notices.lua` (one `Indexing done` line, no start line; test
   renamed), `docs/test-cases.md` regenerated, the setting's tooltip (`settings/SchemaRows.lua`,
   `locales/enUS_Settings.lua`: one line when the indexing is done), `docs/settings-panel.md`,
   `docs/schema.md`, the LN-DW-1 smoke row in `docs/smoke-tests.md`, and the comments in
   `defaults/Profile.lua`, `settings/SchemaRows.lua` and `modules/FeedRestore.lua`. The setting itself
   (`announce.indexing`, on) is unchanged.
