# 02 Findings: Ka0s Drop Watcher settings (2026-12-31, third review)

Counts: no missing control, no misplaced row, no wording to fix in the addon. Nothing here stops a release.

## Coverage now

As in the second review: every window, card, icon, message and sound the addon draws or plays has a setting, takes its look from the skin, or is on the *Fixed by design* list in `docs/settings-panel.md`. 204 rows over both clients: 203 on Retail, 155 on WoW Forever.

## Missing (SC)

None. The code changed since the second review draws nothing and decides nothing new.

## Misplaced (SL)

None. No section passes 12 rows and no tab passes 6 sections.

## Badly worded (SR)

None. No label or tooltip changed.

## Upstream items

- LibKa0s issues #187 (the two fade durations) and #188 (the three border rows) cover the library's grayed rows that do not say what they need. Nothing new is asked.

## Taste notes

As in the second review: *Icon zoom* against KickCD's *Icon crop (%)*, and *Font size* saying *Default: 0.*

## For another part

None.

## Carried forward

- No open decision.
- Issues #24 (a card layout of your own) and #29 (watch every drop above the minimum quality) stay open on their own.
- The ruled *Fixed by design* list, the one-row *Simulator* tab, the item lists outside the Drops page's Defaults, and *Use class color* below its swatch stay as ruled.
