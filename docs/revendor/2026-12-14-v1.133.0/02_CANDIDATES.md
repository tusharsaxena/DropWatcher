# Candidates (2026-12-14, M6 minimize rollout re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` (LK-139 only), the tag's `CHANGELOG.md`
block v1.133.0 and `docs/api/DebugLog/version-24.17.2.6-docs.md`. No contract blocker was found.

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- **LK-139, DebugLogWindow 6:** `/dw debug`'s console carries the stock minimize mark and folds to its title bar
  (the log, the scroll bar, the footer and the grip hide; an expand gives the height back). The library's "What a
  consumer owes" line: nothing to adopt. The one host duty is the `expand` art on the icon line (01_DELTA.md 3i).

## B. Host change required

None new in this range. The stock `spec.minimize` mark and `W.Fold` arrived at v1.132.0 (that bundle's B2, "not
now"); the M6 rollout now adopts them for the main window under its own item, MIN-DW (03_DECISIONS.md).

## C. Whole-module adoption

None. No major is added; the two unwired majors (`LibKa0s-Callout-1.0`, `LibKa0s-WaypointArrow-1.0`) stay settled
on their recorded reasons and neither moved a minor.
