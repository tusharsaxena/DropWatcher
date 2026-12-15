# Test and sim mode re-look 2026-12-14: plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0). `01_INVENTORY.md`,
`02_COVERAGE.md` and `03_FIX_LIST.md` are frozen from the approval below; only this file's ledger
moves.

## Approval

The owner asked on 2026-12-14 for "test mode/sim mode data for all the new features you added". The
run lead relayed that as the approval recorded in `03_FIX_LIST.md` → `## Owner approval`: every P1
row, and every P2 or P3 row that closes a gap on one of the 2026-12-13 batch's four features (the
loot-spec reminder, Card style and its preview, the compact fit, the minimize). That is TS-1 to TS-10,
all ten. Carry-over C-1 (the curated kind samples) concerns an older feature and stays deferred.

The work lands on `feat/2026-12-14-test-sim`, the branch the run was started on.

## Approved rows

TS-1 and TS-2 (P1), TS-3 and TS-4 (P2), TS-5 to TS-10 (P3).

## Answers to the open decisions

No one answered them in the conversation. `03_FIX_LIST.md` → `## Calls made` decided them as
Claude's calls (1 to 7), and the approval took them as written. They are not repeated here.

## Method, per row

- A characterization case first, with a `-- red under:` comment naming what turns it red, seen red
  where the fix is additive. A characterization case that pins today's behavior (TS-5, TS-7, TS-9)
  is seen red by planting the defect its comment names, then reverted.
- Samples go through the live render path (the pane's own card, the real fit, the real fold).
  Builders stay deterministic and stores stay session-only. Sample people come only from
  `Sim.Sample` or `Sim.SampleCrowd`, labels go through the locale table, and per-client data is
  gated with ids valid on that client.
- The gate after each row: `ka0s-bounded luacheck .` 0/0, and `ka0s-bounded lua tests/run.lua`
  0 failed under both `retail` and `KA0S_KIT_CLIENT=forever` (`roster_clients.py DropWatcher` →
  `retail+forever`). Files stay under the 1500-line cap.
- New smoke rows go into `docs/smoke-tests.md` with their Result blank. The row's commit also
  regenerates `docs/test-cases.md` and the README badge.

## Further calls made while executing

Recorded as each row lands.

- **TS-1: the preview's looters are named only with the library present.** Without LibKa0s-Sim-1.0
  the looter keeps a class (Mage for the ring, Warrior for the legs) and no name, as test mode's
  members fall back to a placeholder and never to an invented person.
- **TS-2: the stock pictures are the client's paper-doll slot textures**
  (`Interface\\PaperDoll\\UI-PaperDoll-Slot-Finger`, `…-Slot-Legs`), not an `INV_*` icon, because
  every client ships them, WoW Forever included, and an icon path cannot be checked offline per
  client. The worn gear a sample is judged against carries a level and no link, so its You tooltip
  asks the client about nothing either. The two paths are declared in the skin-values gate's host
  rows (`tests/run.lua`, cause A6: the game's own art). The level line of the text tooltip takes the
  skin's `gtip.value`. COMPACT-15 owes a ring and a legs picture rather than the fix list's "plate-legs
  picture".
- **TS-3: `Compat.ClassSpecIDs` reads LibKa0s-Role-1.0's `SpecsForClass`**, which already walks the
  client's class and spec list, rather than new client reads of its own; no global joins the lint
  list. It is a Compat member in `core/CompatClient.lua`, so the seam wraps it (the e2e case asserts
  `Unwrapped()` stays empty). The provider answers on Retail whenever a session is active, not only
  once a group is drawn, so the headless case can drive `LS.OnSituationChanged` directly. The row's
  tooltip sentence is the fix list's call 3, without the backticks the settings tooltips never use.
  The `[sim] ` line is printed through `NS.Print`, so it carries the addon's chat prefix before it.
  The docs lines for `scope.md` and `slash-dispatch.md` land with TS-10, which writes them for all
  four features at once.
- **TS-4: a character wearing nothing still needs levels on WoW Forever.** The fix list kept Retail's
  626/640 for a bare Retail character and said nothing of a bare WoW Forever one, so
  `E.PREVIEW_LEVELS.forever` gives 60 and 66 (a level-60 character's dungeon blue and raid epic). The
  average skips a slot reading level 0, and the looter's worn legs never go under level 1. The legs'
  reason follows `K.FEATURE.bonusRollSim` (Retail) and is `soulbound` elsewhere.
- **TS-5 is a characterization case, green on arrival.** It was seen red by planting the defect its
  comment names (`CC.Styled` answering nil for your own drop's card): it and one older case failed,
  and the plant was reverted. Detailed draws the card itself, whose view carries no `style`.
- **TS-6: the mock lays nothing out**, so the cases model the client's anchor chain: the cards' scroll
  view is the frame less a fixed chrome, less the body's offset, which the TEST or SIM strip sets. Both
  cases went red with `Window`'s `RequestFit` call planted out (the test-mode one stayed at 220, the
  simulation's missed its strip and cards), and the plant was reverted.
- **TS-7 asserts the resize alone.** The fix list's "free of protected calls" half cannot be held
  headless (the mock's frames answer `IsProtected` as it likes), so it stays with COMPACT-14's in-game
  check. Seen red with `ApplyFit` planted to return while `NS.Restrictions.InCombat()`, then reverted.
- **TS-8 is two cases**, one per mode, each in both layouts: the mock's `IsVisible` looks at the frame
  alone, so the cases walk the parent chain to tell what is on screen. Both went red with the title-bar
  words planted under the body, then the plant was reverted.
- **TS-9 is a characterization case, green on arrival.** Seen red by planting the defect its comment
  names (`safeNumber` handing back the raw value): the spec read then compared a secret. It ends with
  plain answers that do remind, so it can fail the other way too.
- **TS-10 is doc lines only**: `docs/scope.md`'s test mode and simulator bullet, and a paragraph in
  `docs/slash-dispatch.md` beside what the scenarios play. `docs/ARCHITECTURE.md`'s Documentation map
  already names `docs/test-sim/<date>/` as a directory (the 2026-12-09 run), so it is unchanged.

## Rows left for later

None of the ten. Carry-over C-1 stays deferred, as `03_FIX_LIST.md` records.

## Result

- **Gate after the last fix:** `luacheck` 0 warnings / 0 errors in 275 files; `lua tests/run.lua`
  2737 passed, 0 failed, 6 skipped on Retail and 2625 passed, 0 failed, 113 skipped under
  `KA0S_KIT_CLIENT=forever` (2722 and 2610 at the baseline); `pytest tools/seeds` 14 passed.
- **Matrix totals, 39 rows a client.** Retail before: 25 covered by test mode, a scenario or the
  preview, 2 drawn wrongly, 6 headless only, 2 gaps, 4 not applicable; after: 30, 0, 5, 0, 4 (CS9 and
  CS10 drawn rightly; LS1, LS3 and LS4 by every Retail run scenario's join; LS6 and CF12 now headless
  cases with secrets and with combat; LS2, LS5 and MN7 stay headless). WoW Forever before: 24, 3, 1, 1,
  10; after: 27, 0, 2, 0, 10. CS1 to CS7, CF7, CF8, MN2 and MN3 gained the cases and smoke rows that
  pin them.
- **Smoke rows owed (Results blank):** COMPACT-15, COMPACT-16, SIT-10 and FEED-119, new; COMPACT-13 and
  SIT-9, amended (both were unsigned, so no sign-off was cleared).
- **Left for later:** carry-over C-1 (the curated kind samples), deferred as `03_FIX_LIST.md` records.
- **Upstream:** the standards evolution `03_FIX_LIST.md` names (a sample-person scan for any literal,
  not only the `Sample…`/`Mock…` shape), to file on WowAddonStandards. No LibKa0s item.
- **Side findings:** the fix-list ID reuse across bundles that `03_FIX_LIST.md` reports; nothing new.
- **Release:** the next `/dev-copilot:bump-version` asks Step 1b's preview and simulation question;
  this bundle and its ten commits are the evidence for a *Refreshed* answer.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | 87f9fe3 |
| TS-2 | done | 6d76cb4 |
| TS-3 | done | 18189f8 |
| TS-4 | done | 2066f3d |
| TS-5 | done | 9c57a81 |
| TS-6 | done | a4a37a4 |
| TS-7 | done | 8ddb67a |
| TS-8 | done | ad4a2de |
| TS-9 | done | ebd5761 |
| TS-10 | done | this commit (TS-10) |
