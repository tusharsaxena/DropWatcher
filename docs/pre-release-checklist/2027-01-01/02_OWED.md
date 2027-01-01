# DropWatcher: owed before the release, 2027-01-01

Nothing is owed in game for this release: B7 and B8 are cleared, and the owner waived the perf capture (B11) on 2027-01-01.

## The owner, a decision

- **The version:** confirm 2.3.0 and its notes (`03_VERSION.md`).
- W1: 22 older smoke checks still open (`01_CHECKLIST.md`).
- W2: eight open enhancements. #29 and #24 are untriaged.
- W3: the screenshots do not show the new Insights chart, the quest item kind or the renamed settings.
- W6: DRW-33, the fade registered at load (`core/WidgetsSetup.lua:274`). The audit left it for a later change.

## A command

- B4: run the commit gate at HEAD, as `CLAUDE.md` writes it, by running `/dev-copilot:wow-release-checklist commit` again without the
  "run no suite" limit. The 2.3.0 battery still holds and needs no new run.
- W3: `/dev-copilot:wow-screenshot-showcase`, if the owner wants new screenshots.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
