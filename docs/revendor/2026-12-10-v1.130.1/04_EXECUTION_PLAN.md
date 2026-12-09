# Execution plan (2026-12-10, SF re-vendor)

Nothing was adopted (03_DECISIONS.md), so there is no candidate commit to plan. The run is the copy commit alone:
both payloads whole from `git archive v1.130.1`, the provenance line rolled, the icon declaration kept and the prune
re-run, the three doc lines that state the bundled version as current moved to v1.130.1 (01_DELTA.md *Pins*), and
this bundle. Gate before it: luacheck 0/0, Retail and Forever suites 0 failed, the 1500-line cap.
