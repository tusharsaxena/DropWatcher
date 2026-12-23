# Candidates: LibKa0s v1.139.1 -> v1.140.0

**Class A (delivered on the copy):** Stepper 2's `st:Stats()` gains `paused`; nothing else changes for a
host that registers no Announce host (every Announce call returns at once and allocates nothing). The
ForeverDB and Recipes minors are pruned here (`LibKa0s forever: no.`).

**Class B:** the load-time announcer (`Stepper.Announce`, the descriptor's `announce`/`host`). Not offered
in this run: its adoption in Drop Watcher is pre-decided by the cross-repo bundle
(Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`, item LN-AD-DropWatcher) and lands as its own
commit after this one.

**Class C:** none. The release adds no module.

Other candidates: deferred: none needed.
