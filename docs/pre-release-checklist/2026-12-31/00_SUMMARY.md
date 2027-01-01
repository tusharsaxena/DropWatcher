# DropWatcher: release checklist, 2026-12-31

Moment: check. Standard v2.153.1. HEAD `4e8f520` on `feat/2026-12-30-pre-release`. Last release: 2.2.0-release (2026-12-26), 30 commits since.

The chain that called this check started on 2026-12-30; this record carries the local date it ran on. LibKa0s v1.150.0. Interface
120107 (Retail) and 16001 (WoW Forever), passed in by that chain.

Verdict: blocked by B4, B7, B8, B11, B13, B15, B16, B18, and by 43 open questions, 7 of which block on their own.

Those 7 questions: `DEBUG:unsafe:modules/LootFeed.lua:add`, `DEBUG:missing:modules/Window.lua:UpdateVisibility`, `DEBUG:missing:modules/Window.lua:maybeAutoOpen`, `DEBUG:missing:modules/Pending.lua:linger`, `DEBUG:missing:modules/History.lua:Clear`, `DEBUG:missing:core/DropWatcher.lua:OnInitialize`, `CCN:modules/TestData.lua:TD.History`. The other 36 change files and hold the release until they are answered; `02_OWED.md` lists them all.

Proposed version: 2.3.0 (minor), the owner confirms it.

Next: releasing-§4 step 2. The owner answers the questions and runs the in-game rows in `02_OWED.md`, then
`/dev-copilot:wow-pre-release DropWatcher` again.

Blockers: 8 passed / 8 blocking / 2 owed / 0 n/a / 0 not evaluated. Warnings raised: 6 (W1, W2, W3, W5, W6, W7).
