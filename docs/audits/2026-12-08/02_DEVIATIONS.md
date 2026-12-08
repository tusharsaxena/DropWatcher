# Deviations: Ka0s Drop Watcher (standards audit, 2026-12-08)

Audited against standard **v2.127.0 (2026-12-07)** at `868832c`.

**Verdict: minor deviations.** Nothing filed hits a player, a SavedVariables file or a game session
as a defect today. Lint is 0/0, the suite is green on both clients, and the complexity suite is
green. The vendored payload and kit match tag v1.124.1, and the line-ending and packaging checks are
clean. What is filed:

- record-keeping (three register rows that need updating);
- one hub that has not finished spilling;
- one doc filed in the wrong map table;
- two conformance-test gaps;
- one new-rule ruling the owner has to make: whether auto-ask, which is opt-in and sends with no
  click, may stand under events-frames-taint-§11.

**Tallies.** Two entries are filed as `derived from DRW-21`: DRW-22 and DRW-23.

| Grade | Roots (headline) | Total incl. dependents | Roots failing a MUST |
|---|---|---|---|
| High | 0 | 0 | 0 |
| Medium | 0 | 0 | 0 |
| Low | 7 (DRW-03, -13, -20, -21, -24, -25, -26) | 9 (+DRW-22, -23) | 6 (all but DRW-26, a SHOULD) |
| Info | 1 (DRW-09) | 1 | 0 |
| **Total** | **8** | **10** | **6** |

The headline counts roots only, and the total adds the two dependents. Counting the same way, MUST
failures are 6 among roots and 7 including dependents: DRW-22 fails a MUST and DRW-23 a SHOULD. Every
Low is Low because no user reaches a defect: each is a doc, a register row or a test, or (DRW-21) a
send the player switched on themselves. Each still names its MUST.

**Since the 2026-11-28 run.** Closed, with evidence in `03_EVIDENCE.md` §P:

- DRW-04 (step 5 captures `F_on`);
- DRW-07 (the compat count reads 99, dated);
- DRW-10 and DRW-19 (a clean close-out run on 2026-11-29, with the band ruled);
- DRW-11 (re-check note written);
- DRW-12 (the TOC clauses fixed, `test_toc_paths` green);
- DRW-14 (README names both places);
- DRW-15 (`SetToplevel(true)`);
- DRW-16 (all 38 vendored tags recorded);
- DRW-17 (the packaging checks are clean, and v2.124.0 settled the cache question);
- DRW-18 (#19 is `state:done`).

DRW-03 recurs in a narrower form. DRW-13 is reborn as a retirement, because the standard has since
ruled.

**Recorded deviations (accepted, not counted).** Seven of the ten register rows are accepted under
their rule and Decided date, and none counts toward the MUST tally (DRW-09). The other three are
DRW-13, DRW-21 and DRW-25.

**Owed at adoption, no severity.**

- None of LibKa0s #79, #86, #87 or #92 is open for Drop Watcher, which has adopted Report, the header
  strip, Sim.Sample and Tooltip.
- The HUD unlock anchor's place spec (v2.125.0) has nothing to bind: the addon draws no `DragHandle`.
- `TooltipBlock` has nothing to bind: the addon adds no lines to a client-anchored tooltip through a
  post-call.

## Entries

### DRW-03: the per-client feature table still sits in the hub, which is 597 lines (recurring, narrowed)

- **Section:** documentation-§3 (**MUST**: hub shape; a mandated section past roughly 60 lines spills
  to its topic doc, and the hub stays under roughly 400 lines). Also clients-§4 as amended in v2.124.0:
  the table spills whole with *Module Map*.
- **Grade:** Low. Documentation only.
- **Description:** A2 spilled Event Subscriptions and Skins, which took the hub from 856 to 597 lines.
  *Module Map* (`docs/ARCHITECTURE.md:68-289`, 222 lines) has handed its inventory to
  `docs/module-map.md`, but it still carries `### Per-client features (clients-§4)` (`:143-289`, 147
  lines) inline. The last fix plan deferred this until WowAddonStandards#19 was ruled. v2.124.0 ruled
  it: the table belongs to *Module Map* and spills with it.
- **Fix direction:** move the per-client table whole into `docs/module-map.md` and leave one link and
  a summary sentence naming it in the hub. That takes the hub to about 450 lines. Then, if it is still
  over roughly 400, look at Slash Commands (46 lines) or Taint Notes (60).

### DRW-09: register rows re-checked (Info)

- **Section:** audit-review-history (the register's three MUSTs).
- **Grade:** Info.
- **Description:** ten rows; every evidence id resolves. LibKa0s#49 is closed `state:will-not-do`.
  LibKa0s#51 is closed `state:done`. WowAddonStandards#11 and #18 are now closed `state:done`. Both
  Ka0sAddonsCommonTasks paths exist. Status by row:
  - **Loot parser and restriction tracker:** their rules are unchanged and their triggers have not
    fired.
  - **Two localization-§4 rows:** only enUS ships (`locales/enUS*.lua`).
  - **Tooltip placement:** LibKa0s-Tooltip-1.0 minor 2 added `PlaceOr`/`FollowGrowth` but no
    flush-first body rule, so the row stands.
  - **Side card:** the card is still not movable.
  - **options-ui-§17:** the placement sentence (`options-ui.md:491`) is unchanged since the 2026-11-28
    re-check.
  - **Three rows need action:** DRW-13, DRW-21 and DRW-25.

### DRW-13: the README-H1 register row is stale; its trigger fired in v2.124.0 and the H1 is now compliant

- **Section:** audit-review-history (**MUST**: a row whose re-check trigger has fired is reported, and
  it ended the deviation the day it came true).
- **Grade:** Low. A record only.
- **Description:** `docs/ARCHITECTURE.md:586` ratifies `# Drop Watcher` with the trigger "The standard
  rules on whether a README H1 may drop the brand (WowAddonStandards#18)". v2.124.0 ruled on it:
  documentation-§1 item 1 now lets the H1 be `# <Name>` where the TOC `## Title` and the launcher
  `label` both carry `Ka0s <Name>`. Both do here (`DropWatcher.toc:2`; `core/LauncherSetup.lua:87` →
  `core/Namespace.lua:13`). The H1 is therefore compliant, and the row now asserts a live deviation
  that no longer exists.
- **Fix direction:** delete the row, noting in the commit that v2.124.0 made the H1 compliant (the
  v2.124.0 changelog names this exact retirement). Change nothing in the README.

### DRW-20: the disabled suite's step 6 does not fire the one-way registrations (new in v2.127.0)

- **Section:** slash-commands-§7, *The conformance test every addon ships*, step 6 (**MUST**: where
  the addon holds a one-way registration, fire its callback too and assert zero writes, prints and
  shows; after step 9's re-enable, assert that stand-up applied what the stood-down fire skipped).
- **Grade:** Low. A test gap. Both hook bodies gate on the latch in code.
- **Description:** the addon holds two kinds of one-way registration:
  - `hooksecurefunc("NotifyInspect")` (`core/Compat.lua:414`);
  - the roll popups' `HookScript("OnShow"/"OnHide")` (`core/CompatLoot.lua:343-344`).

  `tests/test_disabled.lua` case 3 (`:185-202`) fires the feature events only. The hook gates are
  tested elsewhere, and only in part:
  - `tests/test_roll_popup.lua:350-365` asserts the overlay stays hidden, not the three zeros. Its
    "enabled again" half re-shows the popup rather than checking that stand-up re-marked a popup that
    was already open.
  - `tests/test_inspect.lua:690` asserts only the hook's state.
- **Fix direction:** in case 3, after the event loop, call `NS.Compat`'s hooked bodies. Fire
  `m.NotifyInspect("party1")` and `GroupLootFrame1`'s OnShow/OnHide with a roll open. Assert
  `__svWrites`, `m.prints` and `__shownFrames()` are unchanged, with a `-- red under:` line (for
  example, drop `if stoodDown() then return end` from `modules/RollPopup.lua`'s `onShow`). In case 6,
  keep a popup shown across the disable and assert that stand-up marks it.

### DRW-21: chat sent as the player — the register row predates §11, and auto-ask's no-click send has no ruling

- **Section:** events-frames-taint-§11 (**MUST**: "send only on a player's act — a click, a key, or a
  timer draining what one queued — never unprompted"). Also audit-review-history (**MUST**: a row
  whose cited rule has changed is reported).
- **Grade:** Low. Auto-ask is off by default (`defaults/Profile.lua:179-180`, `enabled = false`), and
  it sends only after the player turns it on, so no player meets an unasked whisper. What is missing
  is the ruling, not behavior anyone sees as a defect. The owner may grade it Medium if they read the
  opt-in as not being a player's act.
- **Description:** two things.
  - **The row is stale.** `docs/ARCHITECTURE.md:578` is the "(no rule yet) chat sent by an addon"
    row. Its trigger, "The standard adopts a rule for addon-sent chat", fired with v2.127.0's
    events-frames-taint-§11. The v2.127.0 changelog says the row "retires or becomes a named
    deviation".
  - **One clause fails.** Measured against §11, the sender meets the seam-and-`pcall`, no
    SAY/YELL/CHANNEL, 255-byte refusal, lockdown/restriction and test-mode/simulator clauses
    (`03_EVIDENCE.md` §C). It fails the player's-act clause in one path. Auto-ask
    (`modules/AutoAsk.lua:2-3`, "an opt-in ask sent on your behalf, a few seconds after the boss kill
    or the drop") calls `NS.Asks.Request` from its own due timer (`AA.Fire`, `:222`). That timer is
    driven by `DropAdded`/`DropUpdated` and `ENCOUNTER_END`, not by a click and not by draining
    something the player queued.
- **Fix direction:** the owner picks one.
  - (a) Re-cite the row as `events-frames-taint-§11 (player's act)`. Narrow its *What differs* to
    auto-ask's opt-in send. Rewrite *Why*: the player opts in, it is off by default, the one-ask
    guard applies, and it is confirmed in chat. Give it a forward trigger, such as "§11 ruling on
    opt-in automatic sends".
  - (b) Make auto-ask queue the ask for a one-click confirm (toast or button) instead of sending.

  Either way, drop "(no rule yet)" and the open-proposal wording citing WowAddonStandards#11, which is
  now closed `state:done`. Whether an opt-in automatic send counts as a player's act is also a
  question for the next harvest (U-1).
- **Dependents:** DRW-22, DRW-23. One cause links all three: the sender was built to design spec §9
  before §11 existed, and has not been re-measured against §11.

### DRW-22: §11's secret-payload conformance case is covered only for the recipient (derived from DRW-21)

- **Section:** events-frames-taint-§11, *Conformance (testing)* (**MUST**: "a message built from a
  value the mock marks secret is refused with a printed reason").
- **Grade:** Low. A test gap. It does not graduate: same root, same grade, and not reachable on its
  own.
- **Description:** `tests/test_asks.lua:191` refuses a secret **target** (`noTarget`) at the
  `A.Request` level, which prints nothing. No case builds the message from a secret token value (an
  edited text or a context field) and asserts both the refusal and the printed line. The other five
  conformance cases are present: a raising sender at `:228`, the 256-byte case at `:173-174`, the
  lockdown queue at `:379`, test mode at `:506`, and SAY by construction, since `CHANNELS` excludes
  it (`modules/Asks.lua:86`).
- **Fix direction:** add a `test_asks.lua` case. Pass `opts.text = T.secret("…")` (or a secret
  context token) through `NS.PressAsk`, and assert `refused`, zero `m.chatSent` and one `Not asked:`
  line, with a `-- red under:` comment.

### DRW-23: *Post my tradeables* sends its lines back to back, unpaced (derived from DRW-21)

- **Section:** events-frames-taint-§11 (**SHOULD**: pace multi-line sends at about one line a
  second).
- **Grade:** Low. A long post can reach the server throttle, and a throttled line raises inside the
  `pcall`, is reported as failed and is printed.
- **Description:** `core/DropWatcher.lua:618-619` loops over `NS.MineCells.PostLines(links)` and
  calls `NS.Asks.Request("announce", …)` for each line in the same frame. Only queued sends go
  through the 1.5-second flush (`core/Constants.lua:655`).
- **Fix direction:** send the first line and route the rest through the Asks queue's paced flush, so
  they drain at `C.MESSAGE_FLUSH_INTERVAL`. Or record why a burst of two or three lines is acceptable.

### DRW-24: `forever-probes.md` is a Tier 2 doc since v2.127.0, but is registered as Tier 3

- **Section:** documentation-§3 (**MUST**: every `.md` is in the right one of the four tables; a
  Tier 2 doc is registered in `### Conditional` with its trigger).
- **Grade:** Low. Documentation only.
- **Description:** `docs/ARCHITECTURE.md:567` lists `forever-probes.md` under `### Addon-specific
  (documentation-§3, Tier 3)`. v2.127.0 made it a Tier 2 doc
  (`documentation.md:299`: required while Clients includes Forever and a probe is unanswered). Here
  the trigger has fired: 35 `Result:` lines, none filled. The doc itself already has the shape §3
  describes: each probe has a line to type and what to read, an owner-only `Result:`, and
  `forever-quirks.md` cites the sheet.
- **Fix direction:** move the row to `### Conditional` as `| forever-probes.md | Present | Clients
  includes Forever and the port carries unanswered probes (35 open on <date>) |`.

### DRW-25: the chat-sender register row's re-check trigger fired at the 2026-12-07 harvest

- **Section:** audit-review-history (**MUST**: every row's re-check trigger is evaluated, and a fired
  one is reported).
- **Grade:** Low. A record only. The decision stands.
- **Description:** `docs/ARCHITECTURE.md:577` gives the chat sender's trigger as "a third roster
  addon sends chat through the API with the same resolution". The standard's open-evolutions
  (`open-evolutions.md:15`) records that it fired: "a third same-resolution copy, Combat Trail
  `core/Compat.lua:715-718`". The re-check found the premise unchanged (the fallback rung is still
  unreachable), so no promotion was ruled. The row has no re-check note for this, so it reads as if
  its trigger is still pending.
- **Fix direction:** append to the row's Decided cell: "Re-checked 2026-12-08 against v2.127.0: the
  third-copy trigger fired (Combat Trail); open-evolutions records the premise unchanged and no
  promotion; §11 keeps the seam one host line". Give it a forward trigger, the send API moving so
  that the second rung becomes reachable. Leave the reader and decoder half unchanged.

### DRW-26: two undated hand counts of the repo's own tree in the hub's map

- **Section:** documentation-§6 (**SHOULD**: no undated hand count of the repo's own tree in a live
  doc).
- **Grade:** Low. Both counts are correct today: 35 COMMANDS rows and 11 messages.
- **Description:** `docs/ARCHITECTURE.md:540` ("35 commands in `NS.COMMANDS` on both clients") and
  `:546` ("11 messages are defined, more than ten") state counts with no date and no command. The
  compat row beside them (`:545`) shows the compliant shape: a command, its answer and the date. The
  sweep found 0 present-tense `path:line` citations in live docs.
- **Fix direction:** rewrite both counts in the compat row's form, as a command that "answered N on
  <date>", or state the trigger without the number ("more than ten messages").

## Upstream notes (not Drop Watcher deviations; for the next harvest, no issue filed)

| ID | Repo | Note |
|---|---|---|
| U-1 | WowAddonStandards | events-frames-taint-§11's player's-act clause: say whether an **opt-in** automatic send (a setting the player turned on, off by default, guarded and confirmed) counts as a player's act, or whether it needs a register row in every addon that ships one (DRW-21) |
| U-2 | WowAddonStandards | slash-commands-§7 step 6's one-way-registration half asks for a hand-written fire per hook. A kit helper that walks recorded `hooksecurefunc`/`HookScript` installs, alongside the open-evolutions item *a mock that records callbacks*, would make this mechanical (DRW-20) |
