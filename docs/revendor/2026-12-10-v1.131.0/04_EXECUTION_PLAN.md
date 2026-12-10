# Execution plan (2026-12-10, PF re-vendor)

Nothing was adopted (03_DECISIONS.md), so there is no candidate commit. The run is the copy commit alone
(`PF-RV-DW: re-vendor LibKa0s v1.131.0`): both payloads whole from `git archive v1.131.0`, the provenance line rolled,
the icon declaration kept and the tag's prune re-run, the doc lines that state the bundled version as current moved
to v1.131.0 (01_DELTA.md *Pins*), the characterization case for the picker's close default in
`tests/test_skin_picker.lua`, and this bundle. Gate: luacheck 0/0, Retail and Forever suites 0 failed, the
1500-line cap.
