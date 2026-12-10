# Candidates (2026-12-10, SF re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (three commits, all SF-LIB), the tag's
`CHANGELOG.md` block v1.130.1, and `docs/api/testkit/version-74-docs.md` against `version-73-docs.md`. No LibStub minor
moved (01_DELTA.md 3c), so no major's API document has a new version and no `Since` marker is new in this range. No
contract blocker was found (01_DELTA.md 3g).

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- Kit revision 74 (KC-AT-1): `run-automated-tests.sh`'s perf suite counts and tables scenario rows wider than five
  columns. Drop Watcher's `tests/perf.lua:305-307` prints five columns, so its runner output is unchanged
  (`version-74-docs.md`, *What changed*: "A five-column table renders byte for byte as it did through revision 73").
  A sixth column added later would now be counted and tabled with no runner change.

## B. Host change required

None. The range adds no public surface, descriptor field, row type or seam
(`version-74-docs.md`: "no public member moves").

## C. Whole-module adoption

None new. No major is added in the range. The two unwired majors stay settled on their recorded reasons, as in the
v1.130.0 bundle: `LibKa0s-Callout-1.0` (`docs/ARCHITECTURE.md:19`, "since it draws no callout") and
`LibKa0s-WaypointArrow-1.0` (`docs/ARCHITECTURE.md:19-21`, gone with Item Search to Ka0s Item Search,
DropWatcher#19). Neither file moved a minor, so no premise moved.
