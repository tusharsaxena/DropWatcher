# Candidates (2026-12-16, owner feedback round 8b re-vendor)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the tag's `CHANGELOG.md` block v1.135.0,
`docs/api/Core/version-22.3-docs.md`, and the run's grip brief (Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## A. Reached Drop Watcher on the copy alone (delivered, not offered)

- The composed *Lock frame* row's tooltip reads "Stop the frame being dragged or resized."

## B. Host change required

- **B1. The main window's grip through `isLocked`** (Core 22, WidgetsHeader 7; standalone-windows *Locking*,
  anti-pattern #135). Replaces the fold's lock-only `gripShown` and moves the lock out of `canResize`; the lock's
  reaction re-syncs the grip.

## C. Whole-module adoption

None. No major is added.
