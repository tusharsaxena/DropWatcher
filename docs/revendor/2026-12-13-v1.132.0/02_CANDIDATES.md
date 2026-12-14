# Candidates (2026-12-13, issue-batch re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (LK-138, LK-137, LK-136, LK-135, LK-FP,
LK-TABS, LK-EUI, LK-REV, LK-TAG), the tag's `CHANGELOG.md` block v1.132.0 and the API documents 01_DELTA.md 3g names.
No contract blocker was found.

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- **LK-136, Perf 19:** a `/dw perf` capture records the client it ran on (`client:` line), and on WoW Forever the
  whole player name. No host change.
- **Test kit revision 75:** `Kit.guardRealName` and `Kit.assertNoRealName` arrive with the whole-folder copy.

## B. Host change required

- **B1, LK-138, Sim 9 `SampleYou` / `SampleYouAs` and the kit's real-name check** (`docs/api/Sim/version-9.3.13.7-docs.md`,
  *The sample "you"*; `docs/api/testkit/version-75-docs.md`). Test mode and the simulator drew your own character's
  name and realm: test mode's looter (`modules/TestMode.lua`, `you()`, `Compat.UnitCharacterName("player")`), a
  simulated drop of yours (the loot parser's self looter, `NS.Roster.Player()`'s live name), your row on a simulated
  roll table (`modules/SimWorld.lua`, `you()`), and your recorder key wherever it is drawn (group headers,
  History's Seen by, the Character dropdown, Insights' Character filter), with test mode's alt on your real realm.
  Touches `core/SimSetup.lua`, `modules/TestMode.lua`, `modules/LootFeed.lua`, `modules/SimWorld.lua`,
  `modules/CharFilter.lua`, `modules/GroupPlace.lua`, `modules/HistoryCard.lua`, `modules/InsightsFilters.lua`,
  `modules/TestData.lua`. Recommendation: adopt (the issue names Drop Watcher; the owner's ruling fixes the shape).
  Blast radius: additive at the display edge; no "is this me" key moves.
- **B2, LK-137, WidgetsHeader 5 `spec.minimize` and `W.Fold`** (`docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`).
  Drop Watcher's title bar already has its own minimize mark (`modules/WindowTitleBar.lua`), which carries
  behavior the stock mark does not: the `n new` count and the title words drawn only while minimized, and a
  double-click on the bar to expand. Recommendation: not now; the run's follow-up issue for the standard rule and
  the per-addon HUD rollout of the minimize mark (M4 of the issue batch) is where it is decided. Blast radius:
  replaces host-owned code.
- **B3, LK-FP, WidgetsFramePick 1:** a frame picker. Drop Watcher anchors nothing to another addon's frame. Not
  applicable.
- **B4, LK-TABS, OptionsTabs 19 `muted`:** a muted tab for a switched-off section. Drop Watcher's settings have no
  tab whose section a switch turns off. Not applicable.
- **B5, LK-EUI, SkinEUI 5 `borderInset`:** Drop Watcher passes no checkbox inset. Not applicable.

## C. Whole-module adoption

None new. No major is added. The two unwired majors stay settled on their recorded reasons, as in the v1.131.0
bundle: `LibKa0s-Callout-1.0` (`docs/ARCHITECTURE.md:19`, "since it draws no callout") and
`LibKa0s-WaypointArrow-1.0` (gone with Item Search to Ka0s Item Search, DropWatcher#19). Neither file moved a minor.
