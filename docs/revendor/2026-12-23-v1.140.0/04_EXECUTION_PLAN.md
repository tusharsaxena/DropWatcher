# Execution plan: LibKa0s v1.139.1 -> v1.140.0

1. `LN-RV-DropWatcher`: the re-vendor commit (both payloads, the prune, the provenance line, this bundle).
2. `LN-AD-DropWatcher`: the announcer's adoption, tests first (registration with no shared list;
   `enabled()` off for the setting, stand-down, perf hold, test mode; the setting's default; the feed
   restore descriptor carrying `announce = "feedRestore"`, `host = "DropWatcher"`), then
   `Announce:Host` at OnEnable, the setting, locales, docs and a smoke row.
