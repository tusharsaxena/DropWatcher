# DropWatcher: owed before the release, 2027-01-01

## The owner, in game

- **B7, the load check on each client.** REL-LOAD-1 (`docs/smoke-tests.md:5647`): log in and `/reload` with this build on Retail and
  on WoW Forever. The recorded passes are from 2026-12-25, before 2.2.0.
- **B8, 16 checks new since 2.2.0, each with a blank Result:**
  - PANEL-15 (`docs/smoke-tests.md:456`, blank, new since tag): the indexing notice is on Master controls
  - PANEL-16 (`docs/smoke-tests.md:464`, blank, new since tag): Toast opacity
  - PANEL-17 (`docs/smoke-tests.md:472`, blank, new since tag): Toast sound and Sound channel
  - PANEL-18 (`docs/smoke-tests.md:481`, blank, new since tag): Comparison's Defaults asks first
  - PANEL-19 (`docs/smoke-tests.md:489`, blank, new since tag): every tooltip says its default
  - PANEL-20 (`docs/smoke-tests.md:499`, blank, new since tag): the renamed rows and questions
  - PANEL-21 (`docs/smoke-tests.md:511`, blank, new since tag): the grayed boxes say what they need
  - STATE-13 (`docs/smoke-tests.md:706`, blank, id line changed since tag): test mode's sixth boss drops the sample quest item: Quest item on Retail, Darkmoon card on WoW Forever
  - DIAG-6 (`docs/smoke-tests.md:859`, blank, new since tag): the debug log over a real dungeon
  - COLL-12 (`docs/smoke-tests.md:2639`, blank, new since tag): the Darkmoon card sample, old History entries, Retail cards
  - COLL-13 (`docs/smoke-tests.md:2647`, blank, new since tag): WoW Forever only: a tradeable quest item locked to classes
  - TOAST-11 (`docs/smoke-tests.md:3516`, blank, new since tag): the TEST and SIM strips stay solid on a faint toast
  - SKIN-56 (`docs/smoke-tests.md:4706`, blank, new since tag): the detail card's chips beside the Farm Session boxes
  - FADE-15 (`docs/smoke-tests.md:5296`, blank, new since tag): Tool window scale names this addon's windows
  - RV143-1 (`docs/smoke-tests.md:5345`, blank, new since tag): the Insights cards beside the Farm Session boxes
  - RV145-1 (`docs/smoke-tests.md:5356`, blank, new since tag): the Insights bars reach close to names and numbers
- **B11, a perf capture that hovers item icons.** The item tooltip adds a Kind row for tradeable quest items and crafting reagents
  (`modules/CollectCells.lua:372`, run from `modules/WindowGroup.lua:459`). Record it with `/dev-copilot:wow-perf-analysis`. The owner may
  waive this one, with a reason: it is one more row on a tooltip that shows when you hover an icon in this addon's own window.

## The owner, a decision

- **`BAND:third-release-run`** (`docs/ARCHITECTURE.md:385`), which changes files and so holds the verdict until it is answered: modules/CompactGroup.lua (1052 lines) and modules/Window.lua (1099 lines) have now been accepted over 1000 lines for three releases, the most the standard allows without a tracked record: shall they join the twelve files already tracked as DRW-30?
  Recommendation: Yes: it changes only documents, so this release run stays good. Splitting the two files instead would change code and need a new release run.
- **The version:** confirm 2.3.0 and its notes (`03_VERSION.md`).
- W1: 22 older smoke checks still open (`01_CHECKLIST.md`).
- W2: eight open enhancements. #29 and #24 are untriaged.
- W3: the screenshots do not show the new Insights chart, the quest item kind or the renamed settings.
- W6: DRW-33, the fade registered at load (`core/WidgetsSetup.lua:274`). The audit left it for a later change.

## A command

- `/dev-copilot:wow-pre-release DropWatcher`, after the answer and the in-game rows. It carries the answer out and runs this checklist again.
- W3: `/dev-copilot:wow-screenshot-showcase`, if the owner wants new screenshots.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
