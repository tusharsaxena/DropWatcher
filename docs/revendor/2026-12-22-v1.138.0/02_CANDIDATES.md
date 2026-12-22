# Candidates: LibKa0s v1.137.0 -> v1.138.0 (Ka0s Drop Watcher)

Sources: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` (22 commits), the tag's `CHANGELOG.md`
block `## v1.138.0` ("What a consumer owes" / "To adopt"), and the `docs/api/` documents of the majors
that moved. Contract changes classed as blockers in `01_DELTA.md` are not listed here.

## A. Delivered on the re-vendor alone (not offered)

| Item | Evidence | Note |
|---|---|---|
| Library icon crops at 0.08 | CHANGELOG v1.138.0 *The icon crop at 0.08*; SkinPaintControls 22, Widgets 35 | `S.IconBorder`'s default zoom and `W.IconText`'s markup (`8:92`) reach every library-drawn icon here. |
| A header title bounded against its controls | CHANGELOG v1.138.0 (LibKa0s#140); SkinPaintTitle 1 | Reaches this addon's placed title as a lay between skin replays (blocker 1 keeps the window's own placement). |
| The fold's mode word in the title's face | CHANGELOG v1.138.0 (LibKa0s#143 item 2); WidgetsHeader 8 | Under a skin owner the word is built in `marker.font` and painted `S.Font(fs, "title")`, so a skin switch no longer leaves it in the old face. |
| Kept tab bodies survive view switches | CHANGELOG v1.138.0 (LibKa0s#160); OptionsTabbed 5 | Applies to `opts.keep` tabs; this addon declares none today. |
| 0.4 MB less Lua parsed at load | CHANGELOG v1.138.0 (LibKa0s#153) | The Forever data files no longer ship here (`LibKa0s forever: no.`). |

## B. Host change required (candidates)

| # | Candidate | Evidence | Files here | Recommendation | Blast radius |
|---|---|---|---|---|---|
| B1 | `W.VirtualBand` replaces `modules/WindowSpan.lua` | CHANGELOG v1.138.0 *To adopt* (LibKa0s#162, R17); `docs/api/Widgets/` WidgetsVirtualBand 1 | `modules/WindowSpan.lua` and its three draw loops | adopt: this run (IR-R-DropWatcher, the run's adoption matrix) | Replaces host code |
| B2 | Hand-written icon crop moves to `Core.CropIcon` / `Core.SetIcon`, zoom floored at `ICON_CROP` | CHANGELOG v1.138.0 *The icon crop at 0.08* "To adopt" (R18); CoreIcon 1 | `modules/IconStyle.lua:235` (`b.art:SetTexCoord(z, 1 - z, z, 1 - z)`) | adopt: this run (IR-R-DropWatcher, §1.4) | Replaces host code (one site) |
| B3 | The folded mode word painted `S.Font(fs, "title")` or via `spec.marker` | CHANGELOG v1.138.0 (LibKa0s#143) "To adopt" names Drop Watcher | `modules/Window.lua` `foldMarker`, `modules/WindowTitleBar.lua` | deferred, out of scope (not in the run's adoption matrix; the fold already paints the word in the title role under a skin owner, class A) | Additive |
| B4 | Let the library bound the title (`Skin:RelayTitle` with a tail) instead of `CompactChrome.placeTitle` | CHANGELOG v1.138.0 (LibKa0s#140) "To adopt" | `modules/CompactChrome.lua`, `modules/WindowTitleBar.lua` | deferred, out of scope (the library's CENTER rule does not carry the compact layout's shift by half the word; the window keeps its own placement, blockers 1-2) | Replaces host code |

## C. Whole-module adoption

None new. TooltipBlock (declined, v1.124.0 re-vendor), Export, Feed, IconBrowser, Callout and
WaypointArrow stay unwired for the reasons `docs/ARCHITECTURE.md` records.
