# Evidence: Ka0s Drop Watcher (standards audit, 2026-12-08)

Standard v2.127.0, read from the sibling checkout `../WowAddonStandards` at `969d90b8`. The tree was
`868832c`, on a clean checkout. Every command below was run from the repo root on 2026-12-08. Its
output is pasted as it printed, trimmed only where marked. Before writing this file, every
`file:line` cited in the five artifacts was re-read, and the quoted text is beside it.

**Census scope.** Unless a section says otherwise:

- the authored set is `git ls-files '*.lua' | grep -v -e '^libs/' -e '^tests/_kit/'`, which gives
  266 files and includes `tests/`;
- the runtime set is the TOC-derived load list, 133 files;
- the line-ending and packaging checks cover the whole tracked set.

The frozen stores (`docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/superpowers/`,
`docs/seed-research/`, `docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`) are excluded
from every doc sweep.

## §K Kind, standard source

```
$ dev-copilot-profile
profile=wow  kind=addon  repo=…/DropWatcher  name=DropWatcher  reason=toc:## Interface
$ git -C ../WowAddonStandards status --porcelain        # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
```

`ADDONS.md:24`: `| Ka0s Drop Watcher | ../../DropWatcher/ | … | Retail · Forever | Enabled · Locked ·
Test mode · Sim mode · Show window (the drop feed) | test | next to Test mode |`.

## §L Lint, suites, complexity (all through `~/.claude/dev-copilot/bin/ka0s-bounded`)

```
$ ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 266 files            exit 0
$ ka0s-bounded lua tests/run.lua
2618 passed, 0 failed, 6 skipped, 2624 total         exit 0
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua
2506 passed, 0 failed, 113 skipped, 2619 total       exit 0
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 0 warnings (fun rate 0.00), 74211 NLOC / 8998 funcs, avg NLOC 7.6, avg CCN 2.5 (max 15), avg tokens 78.1 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261129-013617 measured d2ae01b, 16 commit(s) behind HEAD
exit 0
```

- The six Retail skips are five `golden me: forever:` cases pinned to the Forever profile, plus the
  kit's diagnostics opt-out case.
- `.luacheckrc:11` reads
  `exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "docs/revendor/", "_dev/", "tests/_kit/" }`.
  `:13` reads `-- No top-level \`ignore\`: a blanket suppression reaches every file (lint).` The one
  `ignore` sits inside the `files["settings/Slash.lua"]` stanza (`:133-135`, `ignore = { "212/self" }`).
- `tests/_kit/framework.lua:20` reads `Kit.VERSION = 68`, which is past 35, so the gate is sighted.
- `tests/run.lua:446` declares `test_lizard_sighted`.
- The newest bundle's `manifest.json` `suites.complexity` has `blindFiles 0`, `crashedFiles 0`,
  `warnings 0` and `maxCcn 15`.

**Drift.** Measured against `docs/automated-tests/RESULTS.md:139-148`: no function crossed a
threshold, and no file entered or left the 1000-1500 band. Today's ten band files are the record's
ten. The only movement is `locales/enUS.lua` from 1061 to 1063, `modules/WindowGroup.lua` from 1177
to 1178, and `tests/test_feed.lua` from 1207 to 1220.

The record row at `RESULTS.md:35` names commit `d2ae01b`, `clean`. `git rev-list --count d2ae01b..HEAD`
gives `16`. The last release bundle is `20261025-153954` (1.1.0). Its `ANALYSIS.md:84` carries
`## Preview and simulation data`, `**Answer:** Current`. Only that one release has run, so
anti-pattern #53's three runs are not met.

## §E Line endings (line-endings)

```
$ test -f .gitattributes && echo present                         → present
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'   → 26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'      → 36:*.sh text eol=lf / 37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'                        → 20
$ tr -d '\r' < .gitattributes | head -84 | diff - <line-endings.md:164-247>  → (empty)  BODY-IDENTICAL
$ tr -d '\r' < .gitattributes | tail -n +85 | wc -l                       → 0
$ git ls-files -z | xargs -0 sh -c '<the agent prompt's (e) loop, verbatim>' sh | tr -cd "\0" | wc -c
0
```

The kit gate is wired at `tests/run.lua:442` (`{ name = "test_eol", dir = "tests/_kit/" }`).

## §G Packaging (packaging)

The playbook's three loops ran verbatim, including `untracked_ignored`. Output:

```
(a)
(b)
(c)
done
```

`.pkgmeta` ignore list (excerpt): `- .claude`, `- .pytest_cache`, `- .ruff_cache`, `- docs`,
`- tests`, `- tools`, `- CLAUDE.md`, `- DEPENDENCIES.md`, `- media/screenshots`, `- _dev`. The
`.superpowers` line is commented out (`# - .superpowers   # ONLY once the repo HAS a .superpowers/`).

## §V Vendored LibKa0s (library-stack-§7, anti-patterns #45/#48/#59)

```
$ grep -n 'Bundles \[LibKa0s\]' -A3 CLAUDE.md
48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
49-LibKa0s icons: add, arrow-down, …, volume-high.            (32 names)
$ grep -n 'Bundles \[LibKa0s\]' README.md                     → (none)
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C <scratch>/lk
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | wc -l           → 5806
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -v '^Only in .*/LibKa0s/media/icons'
Only in <scratch>/lk/LibKa0s/media/sounds: callout
$ diff -r <scratch>/lk/testkit tests/_kit ; echo $?            → 0
```

- Every line of the payload diff is an undeclared icon, plus the one `callout` pack the missing sounds
  line (`none`) excludes. None is a `differ` line and none starts `Only in libs/…`.
- `find libs/LibKa0s/media/icons -type f` lists the 32 declared `.tga` files, plus `CREDITS.txt`,
  `LICENSE-open-iconic.txt`, `phosphor/LICENSE-phosphor.txt`, `game-icons/LICENSE-game-icons.txt`
  and `game-icons/AUTHORS.txt`.
- The addon's own icon names (`NS.Icon("…")` and `icon = "…"` across `core/ modules/ settings/`) are
  all on the line. The library-drawn `close`, `copy`, `clear` and `info` are declared.
- `libs/LibKa0s/media/sounds` is an empty directory.

**Re-vendor bundles (audit-review-history).** The playbook loop ran with its scratch files in a
private directory:

```
horizon=2026-10-14 vendored=38 recorded=38
unrecorded:            (none)
newest vendored: v1.120.0 v1.124.0 v1.124.1; newest bundles 2026-11-28-v1.120.0, 2026-12-01-v1.124.0, 2026-12-02-v1.124.1
```

## §D Docs (documentation)

**Live docs census.** Command: `git ls-files 'docs/*.md'` with the frozen stores grepped out. It
gives 26 files: ARCHITECTURE, automated-tests/README, automated-tests/RESULTS, common-tasks,
compat-layer, data-flow, debug, design-readings, forever-probes, forever-quirks, known-limitations,
message-bus, midnight-quirks, module-map, perf-analysis/README, performance, profiles, schema,
scope, settings-panel, skins, slash-dispatch, smoke-tests, test-cases, testing and validate-seeds.

The map tables at `docs/ARCHITECTURE.md:524-567` register them as follows:

| Table | Rows |
|---|---|
| Required | 6 |
| Conditional | 9 present plus `taint.md` *Not applicable* |
| Verification and record | 6 |
| Addon-specific | 4 |

That is 25 rows, plus the hub, whose own row is a MAY. There are no orphans and no dangling rows.
`docs/ARCHITECTURE.md:567` reads `| \`forever-probes.md\` | The WoW Forever port's in-game probe
sheet: …`, in the Addon-specific table (DRW-24). `documentation.md:299` reads "`docs/forever-probes.md`
| the roster's **Clients** value includes **Forever** **and** the addon carries at least one
**unanswered** WoW Forever probe … (v2.127.0)". `grep -c 'Result:' docs/forever-probes.md` gives
`35`. `grep -n 'Result: *[^ ]'` hits only prose line 6, so no result is filled.

**Quirks blocks.** Extracted between the exact `<!-- BEGIN VENDORED…` and `<!-- END VENDORED -->`
lines, with CR stripped:

```
$ diff <(tr -d '\r' < blk_forever-quirks) ../WowAddonStandards/standards/standards/forever-quirks.md  → FQ-IDENTICAL
$ diff <(tr -d '\r' < blk_midnight-quirks) ../WowAddonStandards/standards/standards/client-quirks.md  → CQ-IDENTICAL
```

The stamps are `docs/forever-quirks.md:5` (`forever quirks catalog v2.127.0`) and
`docs/midnight-quirks.md:5` (`quirks catalog v2.127.0`).

**Hub shape.** `wc -l docs/ARCHITECTURE.md` gives `597`. Its headings are `## Module Map` at `:68`,
`### Per-client features (clients-§4)` at `:143`, and `## Settings Schema` at `:290`. So *Module Map*
runs from 68 to 289 (222 lines), and the per-client table from 143 to 289 (147 lines). `:70-72`
reads "every one, its kind, its one-line responsibility … is in [`module-map.md`](module-map.md),
the only inventory" (DRW-03).

**documentation-§6 sweeps** (live docs plus README/CLAUDE/DEPENDENCIES, 29 files):

```
$ … | xargs grep -nE '\b(core|modules|settings|tests|locales|defaults)/[A-Za-z_]+\.lua:[0-9]+' | wc -l   → 0
$ … | xargs grep -nE '\b[0-9]{2,} (commands|messages|files|modules|rows|tests|cases|shims|functions)\b'
docs/ARCHITECTURE.md:540: | `slash-dispatch.md` | Present | 35 commands in `NS.COMMANDS` on both clients |
docs/ARCHITECTURE.md:546: | `message-bus.md` | Present | 11 messages are defined, more than ten (…) |
(RESULTS.md and test-cases.md hits are generated records, out of scope)
```

The counts are true today: `grep -cE '^\s*\{ *"[a-z]+"' settings/Slash.lua` gives 35, and the
message constants count 11. `docs/ARCHITECTURE.md:545` is the dated form: "answered 99 on
2026-12-02".

**README.**

- `:1` reads `# Drop Watcher`. `:6` reads `![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)`,
  the bare form.
- No hit for `media/logos` or `<img>`.
- The numbered-list grep finds nothing. The `font|OFL` grep hits only `:73` ("sets the font …"),
  which is not licence text.
- `:73` reads "`/dw skin` brings it back". `:49` reads "Bind a key under Options → Keybindings → Ka0s
  Drop Watcher, or Settings › General › Keybindings".
- `:118` is `## Reporting a bug`, between `:105` Troubleshooting and `:126` Issues.
- `:141` credits "`help` by Sbed from [Game-icons.net](https://game-icons.net) (CC BY 3.0, changed
  from the original: rasterized and recolored white)".

**superpowers.** `git log --since='2026-11-28 00:00' --diff-filter=A --name-only -- docs/superpowers`
lists three files:

- `plans/2026-11-28-audit-review-fixes.md`
- `plans/2026-11-28-issue-fixes.md`
- `specs/2026-11-28-audit-review-fixes-design.md`

The issue-fixes plan was added at 12:12 on 2026-11-28 (`0685855`), the same date as the previous
audit, so it is not newer than that audit and is not filed.

## §R Register and issue store (audit-review-history)

`gh issue list --state all --limit 200 --json number,title,state,labels` lists 21 issues, none with
`state:will-not-do`. #22, #16 and #9 are open `state:untriaged`, which is an ordinary stray, not a
deviation. #19 is closed `state:done` (DRW-18 closed). Evidence ids:

```
$ gh issue view 11 -R tusharsaxena/WowAddonStandards   → CLOSED enhancement,state:done  "Proposal: a rule for chat an addon sends on the player's behalf"
$ gh issue view 18 -R tusharsaxena/WowAddonStandards   → CLOSED state:done  "documentation-§1: may a README H1 drop the Ka0s brand …"
$ gh issue view 49 -R tusharsaxena/LibKa0s             → CLOSED enhancement,state:will-not-do
$ gh issue view 51 -R tusharsaxena/LibKa0s             → CLOSED enhancement,state:done
$ ls ../Ka0sAddonsCommonTasks/docs/2026-11-19-ADOPTION_FEEDBACK/inputs/OWNER_FEEDBACK.md  ../Ka0sAddonsCommonTasks/docs/2026-11-03-SMOKE_ROUND6/inputs/OWNER_ANSWERS.md   → both exist
```

Rows that need action:

- **`docs/ARCHITECTURE.md:577`** (chat sender, reader and decoder). Its trigger includes "or a third
  roster addon sends chat through the API with the same resolution". `open-evolutions.md:15` reads
  "**The second trigger fired at the 2026-12-07 harvest** — a third same-resolution copy, Combat Trail
  `core/Compat.lua:715-718`". The row's Decided cell ends at "Re-checked 2026-10-22" (DRW-25).
- **`docs/ARCHITECTURE.md:578`** reads `| (no rule yet) chat sent by an addon | … | The standard adopts
  a rule for addon-sent chat |`. events-frames-taint-§11 is headed "Chat an addon sends as the player
  (MUST, v2.127.0)" (DRW-21).
- **`docs/ARCHITECTURE.md:586`** reads `| documentation-§1 item 1 | The README H1 is \`# Drop Watcher\`
  … | The standard rules on whether a README H1 may drop the brand ([WowAddonStandards#18]…) |`. The
  v2.124.0 changelog says "this generalizes Drop Watcher's ruling R6-NAME … so its register row
  retires at its next audit". `DropWatcher.toc:2` reads `## Title: Ka0s Drop Watcher`.
  `core/LauncherSetup.lua:87` reads `label = NS.BRAND,`, and `core/Namespace.lua:13` reads
  `NS.BRAND = "Ka0s Drop Watcher"` (DRW-13).

Rows still good:

- **`docs/ARCHITECTURE.md:585`** (options-ui-§17): `options-ui.md:491` reads "placed immediately to
  its right in the two-column layout", unchanged.
- **Tooltip row:** `modules/RowTooltip.lua:21-27` keeps flush-first as the host's own ("FLUSH FIRST
  (AF-DW-TIP …)"), and the library's minor-2 notes (`../LibKa0s/docs/api/Tooltip/version-1-docs.md:241`:
  "four new members, `PlaceOr`, `FollowGrowth`, `HideFor` and `ShowLines`") add no flush rule.

## §C Chat sent as the player (events-frames-taint-§11)

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | xargs grep -nE 'SendChatMessage|macrotext|ChatSender|InChatMessagingLockdown'
core/Compat.lua:121:function Compat.ChatSender()           core/Compat.lua:123/124: C_ChatInfo.SendChatMessage, then SendChatMessage
core/Compat.lua:231:function Compat.InChatMessagingLockdown()
core/SimSetup.lua:76:GUARDED.ChatSender = function() return printSend end
modules/Asks.lua:304:    local sender = NS.Compat.ChatSender()
modules/Restrictions.lua:82:    if NS.Compat.InChatMessagingLockdown() then set.chatLockdown = true end
```

One sender, and no `macrotext`. Clause by clause:

| Clause | Met | Evidence |
|---|---|---|
| Compat seam, inside `pcall` | yes | `core/Compat.lua:121-124`. `modules/Asks.lua:306`: `local ok, err = pcall(sender, a.text, chatType, nil, to)` |
| Player's act only | **no, auto-ask** | Clicks: `core/DropWatcher.lua:374`, `NS.Asks.Press("ask", …)`. Queue drain: `modules/Asks.lua:493`, `flushTimer = C_Timer.NewTimer(A.FLUSH_INTERVAL, flushStep)`. Auto-ask: `modules/AutoAsk.lua:2-3`, "an opt-in ask sent on your behalf, a few seconds after the boss kill or the drop", fired from `AA.Fire` (`:222`), off by default (`defaults/Profile.lua:180`, `enabled = false,`) |
| No SAY/YELL/CHANNEL from a timer | yes | `modules/Asks.lua:86`: `local CHANNELS = { INSTANCE_CHAT = true, RAID = true, PARTY = true }`. Whispers use `"WHISPER"` (`:296`) |
| 255 bytes, refused | yes | `modules/Messaging.lua:207`: `if #text > C.MESSAGE_MAX_LEN then return refuse("tooLong", #text) end`. `core/Constants.lua:654`: `C.MESSAGE_MAX_LEN = 255` |
| Lockdown and restriction | yes | `modules/Restrictions.lua:82`. A queued ask is shown (`locales/enUS.lua:685` `L["Queued"]`, `:493` `"%s · %d queued"`). A refusal is printed (`core/DropWatcher.lua:381`: `NS.Print(L["Not asked: %s"]:format(why))`) |
| No secret payload | yes, in code | Tokens come from the stored drop record. A link goes through `plainString` (`modules/Asks.lua:105-106`: `if NS.Compat.IsSecret(v) or type(v) ~= "string" …`) |
| Pace multi-line sends (SHOULD) | **no** | `core/DropWatcher.lua:618-619`: `for i, text in ipairs(lines) do` / `local state, reason = NS.Asks.Request("announce", nil, …)` |
| Print under test mode and sim | yes | `modules/Asks.lua:318`: `if a.test then return NS.Print(L["Test mode, not sent: %s"]:format(a.text)) end`. `core/SimSetup.lua:76` |

Conformance cases in `tests/test_asks.lua`:

- raising sender: `:228`, `m.C_ChatInfo.SendChatMessage = function() error("throttled", 0) end`;
- 256 bytes: `:173-174`, `{ text = string.rep("x", 256) }` … `assertEqual(reason, "tooLong")`;
- lockdown: `:379`, `m.chatLockdown = true`;
- test mode: `:506`, `assertEqual(printed(m, "Test mode, not sent: Hi Seta,"), 1)`;
- secret: `:191`, `assertEqual(select(2, A.Request("ask", T.secret("Brakk"), id)), "noTarget")`.
  This covers only the recipient, and nothing is printed at that level (DRW-22).

## §S Stand-down (slash-commands-§7)

```
$ <loadlist> | xargs grep -n 'C_Timer.After'
core/ItemSetup.lua:51:        if cb and C_Timer and C_Timer.After then C_Timer.After(0.4, cb) end
$ grep -rn 'LoadItem(' core modules settings | grep -v 'LoadItem = function'
modules/SimPool.lua:203:            NS.Item.LoadItem(id)          (no cb: the After never arms)
$ <loadlist> | xargs grep -nE 'RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript|RegisterSkin'
core/Compat.lua:414:    hooksecurefunc("NotifyInspect", fn)
core/CompatLoot.lua:343/344:    f:HookScript("OnShow"/"OnHide", …)      (Blizzard roll popups)
core/DropWatcher.lua:744-746: self.db.RegisterCallback(self, "OnProfileChanged"/"OnProfileCopied"/"OnProfileReset", …)
modules/TipGrid.lua:86: tip:HookScript("OnTooltipCleared", release)   (release writes, prints and shows nothing)
… every other HookScript is on the addon's own frames
```

- The latch: `core/LifecycleSetup.lua:62-63` (`NS.HOLD_DISABLED = "disabled"`,
  `NS.HOLD_PERF = "perf"`). `core/DropWatcher.lua:140-141` reads `function NS.StandDown()` /
  `for _, event in ipairs(NS.FeatureEventNames()) do DW:UnregisterEvent(event) end`.
- The gates: `modules/Inspect.lua:576` reads `if notifying or stoodDown() then return end`.
  `modules/RollPopup.lua:473-474` and `:480-481` read `local function onShow(i)` / `if stoodDown() then
  return end`, and the same for `onHide`.
- The AceDB callbacks are kept by slash-commands-§7 *What stays* (`slash-commands.md:226`).

`tests/test_disabled.lua`, listed at `tests/run.lua:437`, walked step by step:

| Step | Line | Covered |
|---|---|---|
| 1 baseline | `:111` (`disabled 1: …registers exactly the events it declares`), `:154-159` (`F_on`, non-empty) | yes |
| 2 through the seam | `NS.addon:OnSlashCommand("disable")` (`:187`) | yes |
| 3 registration set empty | `:169-170` (`-- red under: drop the UnregisterEvent loop…`, `assertEqual(registered(m), "", …)`) | yes |
| 4 no timer | `:172` (`-- red under: queue the window's bus repaint through C_Timer.After again`) | yes |
| 5 every `F_on` frame hidden | `:161-164` | yes (DRW-04 closed) |
| 6 unconditional fires | `:185-202`, `__fireUnconditional(...) >= 1` (`:197`), with the red-under at `:195` and `:199` | events yes; **one-way registrations not fired** (DRW-20) |
| 7 slash surface | `:223` (every reserved verb), `:249` (every feature verb) | yes |
| 8 launcher and key | `:294-336` | yes |
| 9 re-enable | `:272` | yes |
| 10 latch, both orders | `:406-416` (`T.assertLatchHoldOrder`, red-under at `:408`) | yes |

Partial coverage elsewhere: `tests/test_roll_popup.lua:350`, `test("roll popup: disabled, the hook
draws nothing"`, and `:360`, `"the one-way hook gates on the disabled state"`.
`tests/test_inspect.lua:690`: `assertNil(NS.State.inspect, "the hook does nothing while stood down")`.

## §H Hooks (events-frames-taint-§9, §10)

```
$ gh api repos/Gethe/wow-ui-source/branches/live --jq .commit.sha
440c243e015489ff216f2f57a92530ee10643c2d
```

- `wow-ui-source@440c243e:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/GroupLootFrame.xml:652-655`
  defines `GroupLootFrame1` to `GroupLootFrame4`, which `core/CompatLoot.lua:319`
  (`_G["GroupLootFrame" .. i]`) hooks. Their `OnShow`/`OnHide` are at `:486-487`.
- `wow-ui-source@440c243e:Interface/AddOns/Blizzard_APIDocumentationGenerated/PlayerScriptDocumentation.lua:1526`
  reads `Name = "NotifyInspect",`, which is the C function `core/Compat.lua:414` hooks.
- §10: neither hook body calls a Blizzard handler. The addon's click handlers call
  `ChatFrameUtil.InsertLink`/`ChatEdit_InsertLink` (`core/Compat.lua:719-720`),
  `DressUpItemLink` (`:731`) and `InitiateTrade` (`:619`), each on the player's click. Their callees
  were **not read** in the UI source this run. They are recorded unverified rather than passed, and
  are left for the next run.

## §M Mechanical greps (code only, `libs/` and `tests/` excluded unless noted)

These came back with no hit in addon code:

- `SetFrameStrata("`
- `SetFrameLevel\([0-9]`
- `Create("Keybinding")|SetBinding(|SaveBindings|KeybindListener`
- `LSM30_` (and `libs/AceGUI-3.0-SharedMediaWidgets` is absent)
- `SettingsPanel|HideUIPanel|ToggleGameMenu|OpenToCategory`
- `DevTools_Dump`
- `EllesmereUIDB`
- `stockDefault`
- `ScrollUp-Up|ScrollDown-Up`
- `"(Sample|Mock)[a-z]+`
- `ANCHOR_CURSOR`
- `(Send|Register)Message\("Ka0s_`, which finds no literal at any call site

Other results:

- `grep -rn 'MakeCloseButton('` outside `libs/` and `tests/` gives `core/CoreSetup.lua:131`
  (`return lib.MakeCloseButton(parent, onClick, addonName)`) and `modules/WindowTitleBar.lua:368`
  (`hb.close = spec.close ~= false and NS.MakeCloseButton(bar, spec.close) or nil`).
- The message names are 11 `"Ka0s_DropWatcher_<PascalCase>"` strings.
- `WOW_PROJECT_|GetBuildInfo` hits only `core/Compat.lua:44-51`, the client stub. `:47` reads
  `return WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT`.
- `NS.SafeRegisterEvent` is called at `core/DropWatcher.lua:122`
  (`NS.SafeRegisterEvent(self, event, method, NS.rejectedEvents)`). `core/CoreSetup.lua:105` reads
  `NS.SafeRegisterEvent     = lib.SafeRegisterEvent`.
- `Bindings.xml` is
  `<Binding name="CLICK DropWatcherToggleWindow:LeftButton" category="BINDING_HEADER_DROPWATCHER"/>`.
  `grep -n Bindings DropWatcher.toc .pkgmeta` finds nothing.
- `git ls-files '*.py' '*.sh'` minus `libs/` and `tests/_kit/` gives `tools/seeds/seeds.py`,
  `tools/seeds/test_seeds.py`, and 22 `docs/superpowers/plans/**/resume-state.sh` /
  `checkpoint.sh` scripts in the frozen store.
- TGA header: `od -An -tu1 -N18 media/logos/dropwatcher.logo.128.tga` gives
  `0 0 2 0 0 0 0 0 0 0 0 0 128 0 128 0 32 8`.
- Compat count: `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` gives
  `99` (Compat 42, CompatClient 10, CompatCollect 3, CompatItem 4, CompatJournal 5, CompatLoot 17,
  CompatWorld 18). That matches `docs/ARCHITECTURE.md:545`.

## §P Prior findings closed

| ID | Closed by | Evidence now |
|---|---|---|
| DRW-04 | B4 `d247938` | `tests/test_disabled.lua:154-164`: `F_on` captured, each frame asserted off-screen, with a red-under line |
| DRW-07 | A1, RV124A | `docs/ARCHITECTURE.md:545` reads "answered 99 on 2026-12-02", which equals today's run |
| DRW-10, DRW-19 | D1 `ea1a553` | Bundle `20261129-013617` at `d2ae01b`, clean. `RESULTS.md:147-148` reads "ruled again 2026-11-29 … DRW-19". LootFeed was split by C1 `e938c31` |
| DRW-11 | A1 | `docs/ARCHITECTURE.md:585` reads "Re-checked 2026-11-28 against v2.119.0 and v2.122.0 (audit DRW-11)" |
| DRW-12 | A1 | The TOC clauses now name `core\VerdictSetup.lua`. `test_toc_paths` is green (`tests/run.lua:450`) |
| DRW-14 | A1 | `README.md:49` reads "…Ka0s Drop Watcher, or Settings › General › Keybindings" |
| DRW-15 | B4 | `modules/RollPopup.lua:516`: `f:SetToplevel(true)   -- a movable window: …` |
| DRW-16 | A1 | §V: 38 vendored, 38 recorded |
| DRW-17 | A1, plus v2.124.0/v2.127.0 | §G is clean |
| DRW-18 | relabel | `gh` lists #19 as `CLOSED … state:done` |
