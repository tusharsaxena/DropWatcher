# Execution plan: Ka0s Drop Watcher remediation (audit 2026-12-08)

The steps are ordered and checkable. Each is tied to its deviation ID in `02_DEVIATIONS.md`, and the
design is in `04_TECHNICAL_DESIGN.md`. The gate after every sprint: `ka0s-bounded luacheck .` is 0/0,
and `ka0s-bounded lua tests/run.lua` is green under both the default and the
`KA0S_KIT_CLIENT=forever` profiles.

**Tally carried here** (the same as `02_DEVIATIONS.md`): 8 root deviations (7 Low, 1 Info), and 10
including the two dependents of DRW-21. MUST failures: 6 roots, 7 including dependents.

## Sprint 0: owner decision (blocks S2 step 2.2)

- [ ] **0.1 (DRW-21)** The owner rules on auto-ask under events-frames-taint-§11's player's-act
      clause. Option (a) keeps the opt-in send and ratifies it with a register row. Option (b)
      turns auto-ask into a one-click prompt. Record the ruling and its date.

## Sprint 1: register and docs (no code)

- [ ] **1.1 (DRW-13)** Delete the `documentation-§1 item 1` row (`docs/ARCHITECTURE.md:586`), citing
      v2.124.0 in the commit body.
- [ ] **1.2 (DRW-25)** Add a dated 2026-12-08 re-check to the chat-sender row (`:577`). Narrow its
      chat-sender trigger to "the send API moves so the second rung becomes reachable".
- [ ] **1.3 (DRW-21)** Replace the `(no rule yet)` row (`:578`). Under 0.1(a), use the
      `events-frames-taint-§11` row from `04_TECHNICAL_DESIGN.md` §1. Under 0.1(b), delete it in the
      same commit as step 2.2.
- [ ] **1.4 (DRW-24)** Move the `forever-probes.md` row to `### Conditional`, with its v2.127.0
      trigger and a dated open-probe count.
- [ ] **1.5 (DRW-26)** Re-word the `slash-dispatch.md` and `message-bus.md` triggers (`:540`, `:546`)
      in the dated-command form.
- [ ] **1.6 (DRW-03)** Move the per-client table (`:143-289`) whole into `docs/module-map.md`, and
      leave one summary sentence and the link in the hub. Run `wc -l docs/ARCHITECTURE.md` and record
      the new figure in the commit.
- [ ] **1.7** Verify: the map still covers every live `.md` exactly once, with no dangling rows.

## Sprint 2: §11 conformance

- [ ] **2.1 (DRW-22)** Add a `tests/test_asks.lua` case: a secret edited text through
      `NS.PressAsk` is refused, sends nothing and prints one `Not asked:` line, with a `-- red under:`
      line. If it goes red against today's code, add the `M.Request` secret-text refusal and its
      `ASK_REFUSAL.secret` wording first.
- [ ] **2.2 (DRW-21, only under 0.1(b))** Route `AA.Fire` to a toast or button prompt instead of
      `NS.Asks.Request`. Update the tests in `tests/test_auto_ask.lua`, the row tooltips, the locale
      strings, `docs/data-flow.md`, `docs/settings-panel.md` and the README FAQ.
- [ ] **2.3 (DRW-23)** Pace *Post my tradeables*: line 1 sends at once and the rest drain through the
      Asks queue at `C.MESSAGE_FLUSH_INTERVAL`. Add tests for the 1.5-second steps and for a
      stand-down mid-drain. Or, if the owner keeps the burst, add the reason as a comment beside
      `core/DropWatcher.lua:618`.

## Sprint 3: disabled conformance step 6

- [ ] **3.1 (DRW-20)** In `tests/test_disabled.lua` case 3, fire the NotifyInspect hook and roll
      popup 1's OnShow/OnHide while disabled. Assert zero SavedVariables writes, prints and shows,
      with a `-- red under:` line.
- [ ] **3.2 (DRW-20)** In case 6, keep a popup shown across the disable and assert that stand-up
      marks it. If it goes red, add a re-mark pass to `modules/RollPopup.lua`'s `NS.STAND_UP` step.

## Sprint 4: close-out

- [ ] **4.1** Re-run the three suites, the complexity suite (`bash tests/_kit/run-automated-tests.sh
      --suite complexity --no-bundle`) and the §11 sender check from `03_EVIDENCE.md` §C. Confirm
      DRW-03, -13, -20 to -26 are closed.
- [ ] **4.2** At the next release, produce the automated-test bundle (the record is 16 commits
      behind, which is not owed before a release) and answer the preview re-look.

## Not in scope

- No re-vendor is owed: LibKa0s v1.124.1 and kit 68 meet every measured rule.
- The upstream notes U-1 and U-2 are notes for the next harvest. This run files no issue for them.
- The §10 callee reads for `ChatFrameUtil.InsertLink`, `DressUpItemLink` and `InitiateTrade` were not
  performed this run (`03_EVIDENCE.md` §H). The next audit reads them in the UI source.
