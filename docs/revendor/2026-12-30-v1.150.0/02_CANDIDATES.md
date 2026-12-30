# Candidates: LibKa0s v1.149.0 -> v1.150.0

Read from the library's `CHANGELOG.md` block v1.150.0 and `docs/api/ForeverDB/version-12.6.3.1.1.2-docs.md`.

## A. Delivered by the copy alone

Test kit revision 84. Nothing a player sees.

## B. Host change required

None. The one new surface, `RecipeTaught(spellID)`, is in ForeverDB, which this addon does not ship (`LibKa0s forever: no.`).

## C. Whole-module adoption

None new. The majors this addon does not use (ForeverDB, Recipes, Export, Feed, IconBrowser, Callout, WaypointArrow and
TooltipBlock) were settled in earlier bundles. Only ForeverDB moved, and the reason for leaving it out still holds: its
reads went to Search Master (DropWatcher#19).
