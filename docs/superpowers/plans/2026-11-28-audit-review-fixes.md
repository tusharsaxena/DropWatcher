# Audit and review fixes: plan (2026-11-28)

**Spec:** `docs/superpowers/specs/2026-11-28-audit-review-fixes-design.md`.
**Branch:** `feat/2026-11-28-audit-review` (Drop Watcher). Tasks run in order in one checkout, one
commit or more each, each gated (Retail and Forever 0 failed, luacheck 0/0, `pytest tools/seeds`,
all through `ka0s-bounded`); `docs/test-cases.md` and the README Tests badge move in the commit
that moves the count. Push after B5 and after D1; no merge without the owner's go-ahead.

**Resume:** read the ledger; the first row not `done` is next; `git log master..HEAD` confirms.

## Ledger

| Task | What | Findings | Status | Commit |
|---|---|---|---|---|
| U | File upstream issues; relabel DW#19 | U-1, U-3, U-4, U-5, U-6, F-005, DRW-18 | done: WAS#18 (U-1), #19 (U-4), #20 (U-5), #21 (U-6); LibKa0s#112 (U-3), #113 (F-005); DW#19 relabeled | n/a |
| A1 | Docs and metadata: TOC comments, README keybinding sentence, compat count, §17 re-check note, README-H1 register row, `.pkgmeta`, v1.120.0 re-vendor bundle | DRW-12, -14, -07, -11, -13, -17, -16 | done | 30ffc3a |
| A2 | Hub split: Event Subscriptions -> data-flow.md, Skins + Tooltip placement -> docs/skins.md, map registered, anchors fixed | DRW-03 | done | 9ad5a2f |
| B1 | Skin notice: no timer, held flag, two tests | F-001 | done | 68f2eb8 |
| B2 | `NS.Rethrowable` at the seven rethrow sites, test names the handler | F-003 | done | ea292a9 |
| B3 | Refusal wording, localized fallback, Preview refuses collectibles, two tests | F-004 | done | 77567f7 |
| B4 | Disabled suite step 5 captures F_on; stand-in popup SetToplevel + test | DRW-04, DRW-15 | done | d247938 |
| B5 | Golden suite: kernel half and fixture table dropped, view tests added | F-002 | done | ff8d5bb |
| C1 | Split `modules/LootFeed.lua` below its trigger (TOC, load-order test, docs) | DRW-19 | done | e938c31 |
| C2 | Split `tests/test_test_mode.lua` | DRW-19 | done | 879b721 |
| D1 | Close-out: docs sync, automated-test bundle + RESULTS.md with watch-list rulings, gate, push | DRW-10, DRW-19 | done: re-run on a clean tree after B1, B3, C1 landed; bundle 20261129-013617 at d2ae01b replaces 20261129-002956 (dirty at 39942db) as the current record. Push not made: none authorized | d2ae01b, ea1a553 (5229ed1 superseded) |
| G | Owner go-ahead, merge, cleanup (branch, stashes, worktrees) | | done: owner go-ahead 2026-11-29; B1/B3/C1 re-verified, B3 follow-up fixed in 0f4ec0c; hub size left unregistered pending WowAddonStandards#19 (owner) | merge commit |
