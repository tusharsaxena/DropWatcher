# DropWatcher: release checklist, 2027-01-01

Moment: check. Standard v2.154.0. HEAD `454bfc2` on `feat/2026-12-30-pre-release`. Last release: 2.2.0-release (2026-12-26), 79 commits since
(89 with merges).

LibKa0s v1.152.0. Interface 120107 (Retail) and 16001 (WoW Forever), passed in by the pre-release run.

Verdict: blocked by B4. Only its commit gate is missing: this run was told to run no suite, so the gate was not run at HEAD. Nothing is
known to fail. B11 is waived by the owner. No question is open.

Proposed version: 2.3.0 (minor), the owner confirms it.

Next: releasing-§4 step 1. Run this checklist again with the commit gate (`/dev-copilot:wow-release-checklist commit`).

Blockers: 14 passed / 1 not evaluated, which blocks / 1 blocking but waived / 2 owed / 0 n/a. Warnings raised: 4 (W1, W2, W3, W6).
