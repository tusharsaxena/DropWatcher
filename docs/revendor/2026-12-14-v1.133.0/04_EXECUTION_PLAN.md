# Execution plan (2026-12-14, M6 minimize rollout re-vendor)

1. **The copy commit** (`RV133-DW: re-vendor LibKa0s v1.133.0`): both payloads whole from `git archive v1.133.0`,
   the provenance line rolled, `expand` added to the icon declaration and the tag's prune re-run, the doc lines
   that state the bundled version as current moved (01_DELTA.md *Pins*), this bundle. No test re-pin is owed.
   Gate: luacheck 0/0, Retail and Forever suites 0 failed, the seed tests, the 1500-line cap.
2. **MIN-DW** (separate item of the M6 addendum, its own commit): the main window's own minimize moves onto the
   stock `spec.minimize` mark and one `lib.Fold`, the saved `minimized` key kept. Characterization tests first.
