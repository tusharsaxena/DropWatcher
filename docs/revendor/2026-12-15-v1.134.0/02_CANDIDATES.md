# Candidates (2026-12-15, fade and folded-marker rollout re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's `CHANGELOG.md` block v1.134.0,
`docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md` and
`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`, and the run's host brief
(Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- **The library's own windows fade** (LK-FADE): `/dw debug`'s console, the copy window and the Simulation step panel
  fade in and out with the defaults until the host registers its config, and with the Window tab's settings after.

## B. Host change required

- **B1. The Window tab and the host's own windows and displays through the fader** (`W.RegisterFade`, `O.FadeRows`,
  `W.FadeShow`/`FadeHide`/`FadeShown`; LibKa0s#98, calls C1 to C5, C8). Additive for the tab; routing replaces
  plain Show and Hide calls on the main window, the Offer and Rolls panels, the roll-popup cards and their stand-ins
  and the note editor.
- **B2. The fold's mode marker** (`W.Fold`'s `spec.marker`, WidgetsHeader 6, call C6). Replaces the main window's
  hand-built TEST MODE and SIM title words while minimized.

## C. Whole-module adoption

None. No major is added; the unwired majors stay settled on their recorded reasons.
