# Candidates (2026-12-09, LG re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, the tag's `CHANGELOG.md` block v1.130.0
(each entry's *What a consumer owes*), the Options document
`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` and the Sim document
`docs/api/Sim/version-8.3.13.6-docs.md` against their v1.129.0 predecessors, and the run's gap file (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), whose consumer lists name Drop Watcher in G-02, G-11, G-23 and G-37. No
contract blocker was found (01_DELTA.md 3g), so none appears here.

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- LG-01 (G-02): the Sim document's host contract follows preview-mode (three surfaces onto one handler, the docked
  cyan strip, the three refusals, no named sample person without the library). This closes the one Upstream item of
  `docs/test-sim/2026-12-09/03_FIX_LIST.md` (*Upstream items*); that bundle is frozen and is not edited.
- LG-03 (G-11): the composed *Test mode* row declares `default = false` itself. Drop Watcher's own
  `defaults.testMode = false` gives the same row; B4 retires it.
- LG-05 (G-47): the Font flags *From skin* tooltip on *Window > Layout > Tables* names "the General page > Skin".
- LG-13 (G-23): the prose gate skips `docs/test-sim/` and `docs/settings-rework/` (and `docs/seed-research/`) on its
  own. Drop Watcher carries no `skipDirs` waiver for any of them (`tests/prose_waivers.lua`), so nothing is disclosed
  as redundant.
- LG-12 (G-22): `Kit.expose` publishes the secret simulator; B6 drops the hand-threaded copy.

## B. Host change required

| # | Surface | Evidence | Drop Watcher files | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.RefuseInCombat(kind, subject)` on each settings-page confirmation, press and `OnAccept` (LG-07, G-37) | Options 41 doc line 2752; CHANGELOG v1.130.0 *`O.RefuseInCombat`*; options-ui-§2 *A host confirmation is refused in combat too* (MUST from this re-vendor), anti-pattern #132 | `settings/Schema.lua`, `settings/Panel.lua`, `modules/History.lua`, `modules/HistoryRetention.lua` | additive: a refusal on three popups that had none | adopt (G-37 names Drop Watcher; a MUST at this re-vendor) |
| B2 | The host-contract table re-read against the corrected Sim document (LG-01, G-02) | Sim 8.3.13.6 doc lines 58, 966, 1112-1145 | `docs/data-flow.md` | docs only | adopt (G-02 names Drop Watcher; the table cites `version-2.3.10.3-docs.md` and calls H7 slash-only) |
| B3 | Name `docs/settings-rework/` in the Documentation map's out-of-scope sentence (LG-13, G-23) | CHANGELOG v1.130.0 *The prose gate skips …*: "every host keeping `docs/test-sim/` or `docs/settings-rework/` name both stores" | `docs/ARCHITECTURE.md` | docs only | adopt (G-23 names Drop Watcher; the map names `docs/test-sim/` and not `docs/settings-rework/`) |
| B4 | Drop `defaults.testMode = false` from the MasterControls spec (LG-03, G-11) | Options 41 doc line 87-92 | `settings/Panel.lua`, `docs/schema.md`, `tests/test_test_mode.lua` | removes a host workaround; the row is byte-identical | adopt (G-11 names Drop Watcher; the reset case from TS-5 stays and now proves the library's default) |
| B5 | Sim `panel.close = "session"` in place of `false` (LG-02) | Sim 8.3.13.6 doc lines 20-46, 645, 666; preview-mode, *The in-game simulator*, the marker bullet (`close = "session"` the stated form, `close = false` the MAY) | `modules/SimPanel.lua`, a Sim panel suite, smoke | one field; the idle panel gets its close mark and Escape back, a running session stays pinned | adopt: the standard's own form, and the idle panel TS-2 pinned for no marker reason closes again |
| B6 | Drop `secret` / `isSecret` from `tests/run.lua`'s `Kit.expose` table (LG-12) | testkit `docs/api/testkit/version-73-docs.md`; CHANGELOG v1.130.0 *The secret installers reach the mock env* | `tests/run.lua` | test only; retires a comment the kit made false | adopt: two lines and a false comment |
| B7 | OptionsCompose `spec.needs` (LG-04, G-29) | Options 41 doc line 63-68, 4342 | none | additive | decline: neither composed group sits under an outside switch. The Icons > Border group's switch is its own `show = true` row, which `needs` would tail too, and the Tables font group has no parent |
| B8 | `O.PageHeader{ layout }` (LG-06, G-36) | CHANGELOG v1.130.0 *The page band's AceGUI container* | none | n/a | decline: no page draws a band of its own; the three `SimpleGroup`s (`settings/PageEditors.lua:316`, `settings/ListEditors.lua:110`, `settings/Profiles.lua:29`) are page-body holders |
| B9 | `O.Section(ctx, label, { parent })` (LG-08, G-38) | CHANGELOG v1.130.0 *A section heading in a bespoke editor* | none | n/a | decline: no bespoke editor draws a heading by hand (`grep -rn '"Heading"' settings modules` prints nothing) |
| B10 | `Kit.installSecretValue(env)` / `Kit.installSecretType(env)` (LG-12) | testkit version-73 doc | none | test only | decline: the suites set `m.issecretvalue` on a fresh mock per case, which needs no restore, and no suite shadows `type` |

## C. Whole-module adoption

| # | Major | Recorded reason | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Callout-1.0` (minor 8, `tag`) | `docs/ARCHITECTURE.md:19`: "since it draws no callout" | settled; the tag line changes nothing about that premise |
| C2 | `LibKa0s-WaypointArrow-1.0` (minor 4, `sampleStrip`) | `docs/ARCHITECTURE.md:19-21`: went with Item Search to Ka0s Item Search (DropWatcher#19) | settled |
