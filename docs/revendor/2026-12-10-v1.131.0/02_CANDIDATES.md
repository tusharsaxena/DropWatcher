# Candidates (2026-12-10, PF re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (PF-LK-01, -02, -03, -04), the tag's
`CHANGELOG.md` block v1.131.0, and the API documents of the three majors that moved: `docs/api/Perf/version-18.1.1.14-docs.md`,
`docs/api/TooltipBlock/version-3-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`.
No contract blocker was found (01_DELTA.md 3g).

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- **PF-LK-01, Perf 18:** a perf report whose record has no bucket prints `(no bucket fired)` under the bucket
  header, so an empty capture no longer reads as a paste cut off mid-table. Drop Watcher's `/dw perf` report takes
  it with no host change.
- **PF-LK-04, OptionsSkinPicker 13 / Queue 3:** a player close of the first-run skin picker leaves the client's
  default skin (WoW Forever on Forever, Ka0s Default on Retail). Drop Watcher already met the rule: its `get`
  (`NS.SkinChoice`, `core/SkinSetup.lua:427-429`) answers `NS.DEFAULT_SKIN` (`Skin:DefaultSkin()`,
  `core/SkinSetup.lua:105`) on a new profile, so the close's put-back wears the client default and the library's
  settle has nothing to write. A new case in `tests/test_skin_picker.lua` pins this on both client defaults.

## B. Host change required

- **PF-LK-02, TooltipBlock 3 `perfParent`:** a new optional `NewBlock` field. Not a candidate here: Drop Watcher
  builds no tooltip block and does not look up `LibKa0s-TooltipBlock-1.0` (01_DELTA.md 3e).

No other surface, descriptor field, row type or seam is added in the range.

## C. Whole-module adoption

None new. No major is added. The two unwired majors stay settled on their recorded reasons, as in the v1.130.1
bundle: `LibKa0s-Callout-1.0` (`docs/ARCHITECTURE.md:19`, "since it draws no callout") and
`LibKa0s-WaypointArrow-1.0` (`docs/ARCHITECTURE.md:19-21`, gone with Item Search to Ka0s Item Search, DropWatcher#19).
Neither file moved a minor, so no premise moved.
