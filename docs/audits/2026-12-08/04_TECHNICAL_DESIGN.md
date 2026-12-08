# Technical design: Ka0s Drop Watcher remediation (audit 2026-12-08)

Standard v2.127.0. Each change below is keyed to the deviations in `02_DEVIATIONS.md`. Nothing here
touches a player-facing behavior unless the owner picks DRW-21 option (b).

## 1. Register maintenance (DRW-13, DRW-21 row half, DRW-25)

These are edits to `docs/ARCHITECTURE.md` → `## Documented deviations` only.

- **DRW-13.** Delete the `documentation-§1 item 1` row (`:586`). v2.124.0's MAY makes
  `# Drop Watcher` compliant, because `## Title` and the launcher label both read `Ka0s Drop
  Watcher`. The commit body records the retirement and cites the v2.124.0 changelog sentence. No
  README change.
- **DRW-25.** In the library-stack-§7 chat sender row (`:577`):
  - append a dated re-check to the Decided cell (2026-12-08 against v2.127.0: the third-copy trigger
    fired at the 2026-12-07 harvest, open-evolutions recorded the premise unchanged, and §11 keeps
    the seam as one host line);
  - narrow the chat-sender half of the trigger to its remaining clause, the send API moving so that
    the second rung becomes reachable;
  - leave the reader and decoder half unchanged.
- **DRW-21, row half.** Replace the `(no rule yet)` row (`:578`) according to the owner's ruling in
  §2. Under option (a) the row becomes:
  - *Rule:* `events-frames-taint-§11 (send only on a player's act)`.
  - *What differs:* auto-ask (`modules/AutoAsk.lua`) whispers the looter `messages.autoAsk.delay`
    seconds after the drop or boss kill, without a click, when the player has turned
    `messages.autoAsk.enabled` on (off by default).
  - *Why:* an opt-in setting the player switches on, guarded by the one-ask guard and the
    restriction queue, and confirmed in chat like a click.
  - *Decided:* the owner's date.
  - *Re-check trigger:* "§11 rules on opt-in automatic sends".

  Every other clause of the old row is now met by §11 itself and leaves the register.

**Risk:** none at runtime. **Ordering:** do these before any re-check, so the next audit reads a
current register.

## 2. Auto-ask under §11 (DRW-21 behavior half): an owner decision

There are two shapes. The owner picks one.

- **(a) Keep the opt-in send and ratify it.** No code change; the register row in §1 is the whole
  fix. This matches design spec §9.4 and the opt-in default.
- **(b) Make auto-ask a prompt.** `AA.Fire` would no longer call `NS.Asks.Request`. It would raise
  the existing toast with an armed Ask button, so the send happens on the player's click. That
  touches:
  - `modules/AutoAsk.lua` (`AA.Fire`);
  - `modules/Toast.lua` (an ask affordance, if the toast lacks one);
  - the `messages.autoAsk.*` row tooltips in `settings/SchemaRows.lua`;
  - `locales/enUS*.lua`;
  - `docs/settings-panel.md`, `docs/data-flow.md` and README FAQ wording.

  Risk: a behavior change for players who turned auto-ask on, so it needs a release note.

## 3. §11 conformance and pacing (DRW-22, DRW-23)

- **DRW-22.** Add one case to `tests/test_asks.lua`. It drives `NS.PressAsk` (which prints) with a
  secret edited text: `opts = { text = T.secret("Hi") }`, with `m.issecretvalue = T.isSecret`. It
  asserts `state == "refused"`, `#m.chatSent == 0` and exactly one printed `Not asked:` line.
  - If `M.Request` does not refuse a secret `text` today (`modules/Messaging.lua` `messageText`),
    add a refusal there first: `if NS.Compat.IsSecret(text) then return refuse("secret") end` before
    the length check, plus an `ASK_REFUSAL.secret` wording in `core/DropWatcher.lua:315`. That makes
    the clause enforced as well as tested.
  - Add the `-- red under:` line naming that guard.
- **DRW-23.** In `NS.PostTradeables` (`core/DropWatcher.lua:594-628`), send line 1 through
  `NS.Asks.Request` as now, and file lines 2+ as queued announces. Either pass
  `opts.queue = true`, which `coreOpts` turns into `canSend = false`, or add `A.RequestLater`. Then
  call `A.Flush("post")`, after adding `post` to `C.MESSAGE_FLUSH_TRIGGERS`, so the lines drain at
  `C.MESSAGE_FLUSH_INTERVAL` (1.5 s) on the existing cancelable `C_Timer.NewTimer`. Tests:
  - three lines produce one immediate send, then two sends at 1.5 s steps (`m.advance`);
  - a stand-down mid-drain cancels the rest (the queue already drops on `NS.STAND_DOWN`,
    `modules/Asks.lua:651`).

  If the owner prefers the burst, record the reason in a code comment beside the loop. That is a
  SHOULD, so a comment suffices.

## 4. Disabled conformance step 6 (DRW-20)

`tests/test_disabled.lua` case 3 gains a one-way block after its event loop:

- `m.NotifyInspect("party1")`, which the mock routes through the installed `hooksecurefunc`;
- with a roll open (`m.activeLootRolls = { 11 }`), `m.GroupLootFrame1:Show()` then `:Hide()`.

It asserts `m.__svWrites()` is empty, `#m.prints == 0` and `#m.__shownFrames() == shownBefore`, with
`-- red under: drop \`if stoodDown() then return end\` from modules/RollPopup.lua's onShow`.

Case 6 (the stand-up) gains a popup kept shown across the disable, and asserts that stand-up marks
it (`RP.Overlay(1):IsShown()`) without a second OnShow. If it does not, the stand-up step in
`modules/RollPopup.lua` owes a "re-mark the shown popups" pass. That is a code change, gated by this
test.

**Risk:** the mock may not route `hooksecurefunc` on a C function. If it does not, call the
registered body directly through the handle `NS.Compat.HookNotifyInspect` was given, which step 6
allows: "the handler the addon registered, called with the event's arguments".

## 5. Docs (DRW-03, DRW-24, DRW-26)

- **DRW-03.** Move `docs/ARCHITECTURE.md:143-289` (`### Per-client features (clients-§4)`) whole to
  `docs/module-map.md` under a heading of the same name. In the hub's *Module Map* summary, add one
  sentence: "The per-client feature table (clients-§4) is in `module-map.md`". Update the map's
  `module-map.md` row to say it carries the table. Re-measure: the hub drops to about 450 lines. If
  the owner wants it under roughly 400, Slash Commands (`:332-377`) can spill to `slash-dispatch.md`.
- **DRW-24.** Move the `forever-probes.md` row from `### Addon-specific` to `### Conditional`:
  `| forever-probes.md | Present | Clients includes Forever and the port carries unanswered probes
  (35 open on <date>; documentation-§3, v2.127.0) |`.
- **DRW-26.** Rewrite `:540` and `:546` in the dated-command form of the compat row (`:545`). For
  example: "`grep -cE '^\s*\{ *\"[a-z]+\"' settings/Slash.lua` answered 35 on <date>".

## Constraints

- One commit per item group. The docs-only items (§1, §5) can land together. §3 and §4 carry tests
  and must leave both kit profiles green (`ka0s-bounded lua tests/run.lua`, plus the same under
  `KA0S_KIT_CLIENT=forever`), with `luacheck .` at 0/0.
- No re-vendor is owed: LibKa0s v1.124.1 and kit 68 meet every rule measured.
