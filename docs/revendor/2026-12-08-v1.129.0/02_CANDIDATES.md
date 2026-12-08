# Candidates (2026-12-08, RV-DropWatcher)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`, the tag's `CHANGELOG.md` blocks v1.125.0 to
v1.129.0 (each block's *What a consumer owes* line), and the sweep's hand-off (Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/plan-data/m3-handoff.md`), whose per-addon adoption notes and the adoption brief's
"Do not hand-roll" column were read as the candidate list. No contract blocker was found (01_DELTA.md 3g), so none
appears here.

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- LKA-7: each unread receiver named `_` in sixteen payload files; colon calls land as before.
- LKA-25: Toast 5 (and Core, DragHandle) number readers ask `issecretvalue` first; Drop Watcher's toasts take it.
- VerdictSettings 3: the verdict editor tabs' notes sit 8 px above their rows, where 6 stood (owner-visible).
- LIB-ORB-3 (kit 72): `M.__fire` walks only the fired event's registrations; the suites run unchanged.
- CorePixel 3 / WidgetsDragPlace 3: with no stop and no `place.width`, the old walk and geometry byte for byte.

## B. Host change required

| # | Surface | Evidence | Drop Watcher files | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Kit 72 `M.__hooks()` / `M.__fireHooks()` (LIB-DW-18) | CHANGELOG v1.129.0, *Test kit: a cheaper `M.__fire`, and one-way registrations recorded* | `tests/wow_mock.lua`, `tests/test_disabled.lua` | test only | adopt (mandated, DW-18) |
| B2 | `O.TextRow{ gapBelow }`, `ROW_VSPACER` at the five #127 sites (ISS-LK127) | CHANGELOG v1.129.0, *A note's gap below it*; `inputs/issue-LK-127.md` Tier A and C rows for Drop Watcher | `settings/PageEditors.lua`, `settings/ListEditors.lua` | replaces copied numbers; 2 to 8 px moves | adopt (mandated) |
| B3 | Sim `d.panel.onShown` (LIB-ABT-13) | CHANGELOG v1.129.0, *The step window says when it is shown*; `docs/api/Sim/version-7.3.12.5-docs.md` | `modules/Sim.lua`, `core/DropWatcher.lua` | replaces a ShowPanel wrap and a frame hook by global name | adopt: retires host code, same behavior, testable headless |
| B4 | `O.SkinNoticeArm` (LIB-PCS-25) | CHANGELOG v1.129.0, *The skin notice's combat retry* | none | n/a | decline: no `NOTICE_RETRY` block here |
| B5 | Slash `isPerfHeld` (LIB-ABT-6) | CHANGELOG v1.129.0, *The perf-hold refusal* | `settings/Slash.lua` | behavior change | decline: verbs answer under the perf hold by design |
| B6 | Skin `Escape` / `S.Escape` (LIB-TC-35) | CHANGELOG v1.129.0, *A color token's inline escape* | `core/SkinSetup.lua` callers | replaces `NS.SkinEscape` | decline: different shape, nothing retired |
| B7 | DebugLog `unchangedSuffix` (LIB-CM-17) | CHANGELOG v1.129.0, *The change gate counts what it held back* | `core/DebugLogSetup.lua` | wording change | decline: no host counter to retire |
| B8 | Sim `panel.close = false` (LIB-RNG-3) | CHANGELOG v1.129.0, *A pinned step panel* | none | n/a | decline: the panel is not pinned |
| B9 | `Core.PixelStop`, `Footer{ pixelStopAt }` (ISS-LK132) | CHANGELOG v1.129.0, *The pixel watch stops where the host says* | none | n/a | decline: nothing under a non-owned frame |
| B10 | `place.width` (ISS-LK131) | CHANGELOG v1.129.0, *The width a placed handle takes* | none | n/a | decline: no `spec.place` |
| B11 | Function row tooltip (ISS-LK133) | CHANGELOG v1.129.0, *Function tooltips* | none | additive | decline: no stale-tooltip workaround |
| B12 | WidgetsHeader `SetTint` (v1.126.0) | CHANGELOG v1.126.0, *A header mark's rest tint* | none | additive | decline: the default tint already |
| B13 | `lib.CreateMediaPicker` (LIB-LKST-17) | CHANGELOG v1.129.0, *A public media picker* | none | n/a | decline: no host media picker |
| B14 | Kit 71 `Kit.run{ afterSuite }` | CHANGELOG v1.128.0, *The kit's per-suite hook* | none | n/a | decline: no faked per-suite hook |

## C. Whole-module adoption

| # | Major | Recorded reason | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new, v1.129.0) | none yet | decline: a new feature, retires nothing |
| C2 | `LibKa0s-Recipes-1.0` (new, v1.127.0) | none yet | decline: Drop Watcher reads no recipes |
| C3 | IconBrowser, Feed, TooltipBlock, Callout, ForeverDB, WaypointArrow (moved, unwired) | `docs/ARCHITECTURE.md` unwired list | settled; no premise moved in this range |
