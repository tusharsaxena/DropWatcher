# Deviations: Ka0s Drop Watcher (standards audit, 2026-12-31, second run)

Audited against standard **v2.154.0 (2026-12-31)** at `e0d5927`.

**Verdict: minor deviations.** The new save-box rule owes nothing here. One Low entry carries over and the
owner has already said yes to it. Two small Low entries are new. No entry can hurt a player, a
SavedVariables file or a game session, and none is graded Medium or above (releasing-§2.B17). DRW-31 keeps
`tests/perf.lua` red until the fixes step runs, and that suite has to pass before a tag (releasing-§2.B4).

| Grade | Roots (headline) | Total incl. dependents | Roots failing a MUST |
|---|---|---|---|
| High | 0 | 0 | 0 |
| Medium | 0 | 0 | 0 |
| Low | 3 (DRW-31, DRW-33, DRW-34) | 4 | 3 |
| Info | 1 (DRW-09) | 1 | 0 |
| **Total** | **4** | **5** | **3** |

The headline counts roots only. The one dependent, DRW-32, also fails a MUST.

## Low

### DRW-31: the settings review outgrew five frame-budget ceilings (recurs, ruled)

- **Rule:** performance-§13 (MUST). Anti-pattern #137.
- **Where:** `tests/perf_budgets.lua:120`, `:126`, `:128`, `:152` and `:158`.
- **State:** the owner answered "yes, as recommended" on 2026-12-31, and the fixes step carries it out. It is not
  asked again. The figures are the same as this morning's, except that `page_feed` is 229 bytes larger, from the
  new "Needs" words in its tooltips.
- **Fix:** set the five ceilings to today's figures plus about 2%, with the reason beside them.

### DRW-32: `docs/performance.md` counts 62 budget checks; the run makes 61 (derived from DRW-31)

- **Rule:** documentation-§3 (MUST). **Where:** `docs/performance.md:144`, and the unused ceiling at
  `tests/perf_budgets.lua:125`. The same answer covers it.

### DRW-33: the fade settings are registered while the file loads, not in `OnInitialize`

- **Rule:** standalone-windows, *Fading in and out* (MUST): the addon registers its config "once, in
  `OnInitialize`".
- **Where:** `core/WidgetsSetup.lua:274-279`. No earlier audit filed it.
- **Impact:** Low, and nothing a player can notice. The addon hands over a function that is read at every show and hide, so
  the player's settings apply all the same. Only the place differs from the rule.
- **Fix:** publish the call as `NS.RegisterFade` and call it once from `OnInitialize`.

### DRW-34: a line in `docs/ARCHITECTURE.md` says `locales/enUS.lua` left the 1000-line band; it is back in it

- **Rule:** documentation-§3 (MUST): the document describes the current tree.
- **Where:** `docs/ARCHITECTURE.md:394`. The file has 1084 lines today. The DRW-30 row in the same document lists it
  correctly as a file in the band, so the page disagrees with itself.
- **Fix:** drop the clause about the band.

## Info

### DRW-09: the deviation register, re-read (recurs every audit)

All nine rows of `## Documented deviations` are recorded deviations, accepted under their own rule and date, and none
counts here. No trigger has fired (`03_EVIDENCE.md` §R). No decision was found that lives only in an issue.

## Questions for the owner

None. DRW-31 (with DRW-32) is answered. DRW-33 and DRW-34 block no release and no player would notice them, so
they are named here and in the plan and are not asked.

## Not findings, for LibKa0s

As recorded this morning: `lib.__withDefault` has two callers and no document, and `Item.LoadItem` waits on a timer that
cannot be canceled. Drop Watcher's one call passes no callback, so no timer is armed here.

## Not measured

- The wall-clock budgets, because the machine was loaded (`03_EVIDENCE.md` §P).
- The Blizzard side of the `NotifyInspect` and roll popup hooks: no `wow-ui-source` checkout is beside this repo. The
  2026-12-08 bundle checked them, and the hooks are the same.
- Anything in game. Smoke rows are the owner's.
