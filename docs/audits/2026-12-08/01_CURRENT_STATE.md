# Current state: Ka0s Drop Watcher (standards audit, 2026-12-08)

**Audited against standard v2.127.0 (2026-12-07).** Source: the sibling checkout
`../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. It passed all three
"provably current" checks: `git status --porcelain` printed nothing, `git rev-parse HEAD` equals
`git ls-remote origin refs/heads/master` (`969d90b8…`), and there was no fetched copy to compare. The
files read were `AUDIT.md`, `standards/STANDARDS.md`, the section files its Sections list links,
`standards/ADDONS.md` and `standards/CHANGELOG.md` (the v2.123.0 to v2.126.0 entries, to see what
changed since the last audit).

**Tree measured:** `DropWatcher` on branch `feat/2026-12-08-collection-sweep` at `868832c`, clean at
the start of the run. **Kind:** Addon. `dev-copilot-profile` printed `profile=wow`, `kind=addon` and
`reason=toc:## Interface`, and that matches `ADDONS.md:24`, an addon row. The whole addon rule set
applies. **Roster row** (`ADDONS.md:24`): Clients `Retail · Forever`; launcher menu entries `Enabled ·
Locked · Test mode · Sim mode · Show window (the drop feed)`; skin picker preview `test`; Sim mode `next
to Test mode`. **Prefix:** `DRW`, kept from the 2026-10-11, 2026-10-14 and 2026-11-28 runs.

**Since the last audit** (2026-11-28, v2.122.0, measured at `c7b9bbc`): 39 commits. They include
the fix run for that audit and review (A1, A2, B1 to B5, C1, C2, D1), re-vendors to LibKa0s v1.124.0
and v1.124.1 with their adoption follow-through, and two quirks-block restamps (v2.124.0, then
v2.127.0). The standard moved five minor versions. The ones that bear on this addon:

- v2.124.0: the README H1 may drop the brand; the per-client table spills with *Module Map*; a
  self-ignoring tool cache owes no ignore line.
- v2.125.0: `test_toc_paths`, and the HUD anchor rules (owed at adoption).
- v2.127.0: events-frames-taint-§11, addon-sent chat; callback stand-down; the `probe` verb;
  `docs/forever-probes.md` as a Tier 2 doc; the packaging and lint changes.

## Layout and census (layout-§1)

- `git ls-files '*.lua' | grep -v -e '^libs/' -e '^tests/_kit/'` lists **266** authored `.lua` files,
  `tests/` included. The TOC loads **133** of them (the load list below).
- Nothing is over the 1500-line cap. The largest file is `tests/test_window_shell.lua` at 1298.
  **Ten** files are in the 1000-1500 band, the same ten the watch list records. The census heading
  is `docs/ARCHITECTURE.md:588` (*Files over the 1500-line cap*, "Nothing is over the cap today"),
  and the kit gate is wired (`tests/run.lua:444`, `test_layout_cap`).
- Root files: the TOC, `Bindings.xml` (one `CLICK DropWatcherToggleWindow:LeftButton` line with
  `category="BINDING_HEADER_DROPWATCHER"`, not in the TOC or `.pkgmeta`), `README.md`,
  `CLAUDE.md` (50 lines), `DEPENDENCIES.md` (116 lines), `LICENSE` and the dotfiles.
- One authored generator, `tools/seeds/seeds.py`, sits under `tools/`, which is `.pkgmeta`-ignored.
  The tracked `.sh` files are all `resume-state.sh` and `checkpoint.sh` scripts inside the frozen
  `docs/superpowers/plans/` store. They write no tracked content, so they are not generators.

## TOC (toc-file, clients)

- `## Interface: 120105, 16001` with no load-gating line, which is the dual-client shape.
- `## Title: Ka0s Drop Watcher`.
- `## IconTexture: Interface\AddOns\DropWatcher\media\logos\dropwatcher.logo.128.tga`. Its TGA
  header bytes are `0 0 2 … 128 0 128 0 32`: type 2 (uncompressed), 128x128, 32 bpp.
- `## X-Standard` is present, `## X-Curse-Project-ID: 1748054`, and `EllesmereUI` is in
  `## OptionalDeps`.
- `libs\LibKa0s\LibKa0s.xml` is listed once, after Ace3.
- The two new modules from the LootFeed split (`modules\FeedJudge.lua`, `modules\FeedRejudge.lua`)
  carry `# LOAD-BEARING` annotations. The three stale `modules\Gear.lua` clauses (DRW-12) now name
  `core\VerdictSetup.lua`. The kit's `test_toc_paths` is declared (`tests/run.lua:450`) and green.

## Libraries (library-stack)

- **LibKa0s v1.124.1.** The provenance line is `CLAUDE.md:48` and the icon declaration is on the next
  line (`CLAUDE.md:49`, 32 icons). There is no `LibKa0s sounds:` line, which means `none`. The
  provenance line is not in `README.md`.
- `diff -r` against tag `v1.124.1`, read by `git archive`:
  - The ship folder differs only by `Only in <tag>/LibKa0s/media/icons` lines for undeclared icons
    and one `Only in <tag>/LibKa0s/media/sounds: callout` line, which is correct for `none`.
  - `testkit` against `tests/_kit` is **empty**, at kit revision **68**.
- `libs/LibKa0s/media/icons/` holds exactly the 32 declared icons plus the attribution files of the
  three sets it ships (Open Iconic, Phosphor, Game-icons). Every icon name the addon passes is
  declared.
- There is one setup file per major (`core/CoreSetup.lua`, `core/DebugLogSetup.lua`,
  `settings/OptionsSetup.lua`, `settings/Slash.lua`, `core/PerfSetup.lua`, `core/LifecycleSetup.lua`,
  `core/LauncherSetup.lua`, `core/SkinSetup.lua`, `core/SimSetup.lua`, `core/VerdictSetup.lua` and
  others).
- The Options stub gained the v1.123.0 icon-chooser members (`settings/OptionsSetup.lua`,
  `H.IconChooser` … `H.IconChooserIsStoodDown`).
- The close-button wrapper is defined once (`core/CoreSetup.lua:131`) and called once
  (`modules/WindowTitleBar.lua:368`).
- Tooltip placement is on `LibKa0s-Tooltip-1.0` (`modules/RowTooltip.lua:54-60`), including minor 2's
  `PlaceOrFallback` and `FollowGrowth` (`modules/RollsPanel.lua:343-344`).
- Four host-owned pieces stay outside the library under ratified register rows: the chat sender, the
  tooltip reader and decoder, the loot parser and the restriction tracker.

## Clients (clients)

The addon is dual-client. Detection goes through the Compat family. The only `WOW_PROJECT_*` reads are
the client stub arm at `core/Compat.lua:47-51`, which lint scopes to that file (`.luacheckrc`, the
`files["core/Compat.lua"]` stanza). The per-client feature table is `docs/ARCHITECTURE.md:143`
(*Per-client features (clients-§4)*). The suite is green under both kit profiles (below).

## Patterns: events, stand-down, chat

- **Events.** Events register through `NS.SafeRegisterEvent` (`core/DropWatcher.lua:122`), which is
  the library's `SafeRegisterEvent` (`core/CoreSetup.lua:105`, with a `pcall` stub at `:83-97`).
  Rejected names go to `NS.rejectedEvents`.
- **Bus.** There are 11 `Ka0s_DropWatcher_<PascalCase>` messages and no literal at any call site.
- **Stand-down.** It is built on `LibKa0s-Lifecycle-1.0` with two holds, `disabled` and `perf`
  (`core/LifecycleSetup.lua:62-68`). `NS.StandDown` unregisters every feature event
  (`core/DropWatcher.lua:140-141`). The skin notice's combat retry is a held flag now, not a
  `C_Timer.After` (B1, `core/SkinSetup.lua`). The one `C_Timer.After` left is in the load list at
  `core/ItemSetup.lua:51`, behind an optional `cb` that no caller passes
  (`modules/SimPool.lua:203` calls `LoadItem(id)` alone).
- **One-way registrations.** `hooksecurefunc("NotifyInspect")` (`core/Compat.lua:414`), and the roll
  popup's `HookScript` OnShow/OnHide (`core/CompatLoot.lua:343-344`). Both bodies gate on the latch
  (`modules/Inspect.lua:576`, `modules/RollPopup.lua:473-481`).
- **AceDB profile callbacks.** They stay registered (`core/DropWatcher.lua:744-746`), as
  slash-commands-§7 *What stays* requires.
- **Chat sent as the player (events-frames-taint-§11, new in v2.127.0).** One sender, `modules/Asks.lua`:
  - It goes through the Compat seam `Compat.ChatSender` (`core/Compat.lua:121-124`), called in
    `pcall` (`modules/Asks.lua:306`).
  - It never uses SAY, YELL or CHANNEL (`modules/Asks.lua:86`).
  - It refuses anything over 255 bytes (`modules/Messaging.lua:207`, `core/Constants.lua:654`).
  - It queues under the chat lockdown and restrictions (`modules/Restrictions.lua:82`), and the UI
    shows the queue (`locales/enUS.lua:685`, `"Queued"`).
  - It prints instead of sending under test mode (`modules/Asks.lua:318`) and under the simulator
    (`core/SimSetup.lua:76`).
  - It drains the queue on a cancelable `C_Timer.NewTimer` (`modules/Asks.lua:493`).
  - **Auto-ask** (`modules/AutoAsk.lua`) sends without a click when its opt-in setting is on (DRW-21).

## Settings, slash, launcher, skins

None of these files changed in a way that touches the panel structure, the launcher or the slash
table since `c7b9bbc`. The only settings-side edits are the Options stub members above,
`settings/Schema.lua` (+1/−1) and `settings/SchemaSetup.lua` (+1/−1).

- `NS.COMMANDS` holds 35 rows (`settings/Slash.lua:28-102`). There is no `probe` verb, and the addon
  ships no in-game client probe: its Forever probes are `/dump` lines on a sheet, so the `probe`
  rule has nothing to apply to.
- The mechanical greps for frame layering, the close button, key bindings, `LSM30_`, `SettingsPanel`
  and the open function, `DevTools_Dump`, `EllesmereUIDB`, `stockDefault`, the scroll arrows and
  host-typed sample names all came back clean in the addon's own code (`03_EVIDENCE.md` §M).

## Tests, lint, complexity

- `luacheck .` reports **0 warnings / 0 errors in 266 files** (exit 0). `exclude_files` narrows to
  `tests/_kit/` plus the frozen stores, and there is no top-level `ignore`
  (`.luacheckrc:11`, `:13`).
- `lua tests/run.lua` (Retail): **2618 passed, 0 failed, 6 skipped** (exit 0).
  `KA0S_KIT_CLIENT=forever`: **2506 passed, 0 failed, 113 skipped** (exit 0).
- The complexity suite, run verbatim: **pass**, 0 warnings, max CCN 15, 8998 functions.
- The newest bundle, `20261129-013617`, measured `d2ae01b` on a clean tree, 16 commits behind HEAD.
  It recorded 0 `blindFiles` and 0 `crashedFiles`.
- `tests/test_disabled.lua` is listed in the suite (`tests/run.lua:437`) and covers slash-commands-§7
  steps 1 to 10. The one exception is the v2.127.0 one-way-registration half of step 6 (DRW-20).

## Packaging and line endings

- `.pkgmeta`: checks (a), (b) and (c) print nothing. `CLAUDE.md` and `DEPENDENCIES.md` are ignored,
  and the two self-ignoring caches carry optional lines.
- `.gitattributes`: the CRLF client-bound body, byte-identical to line-endings-§5's 84 lines once CR
  bytes are stripped. It has no tail, the `*.sh`/`*.py` carve-outs, and 20 `binary` lines. Working
  tree check (e): **0** files disagree with the pin. The kit gate `test_eol` is wired
  (`tests/run.lua:442`).

## Docs (documentation)

- The root has the three docs plus `LICENSE`.
- README:
  - The badge is bare (`README.md:6`) and there is no logo image.
  - There is no library inventory, no numbered list and no font licence text.
  - `## Usage` names `/dw skin` (`:73`) and both keybinding places (`:49`).
  - `## Reporting a bug` sits between Troubleshooting and Issues (`:118`).
  - `## Credits` covers Open Iconic, Phosphor and Game-icons, with the author, licence, link and a
    modified-marks statement (`:141`).
- 26 live `.md` files under `docs/`, outside the frozen stores. The map covers each exactly once
  across the four tables (the hub's own row is a MAY and is not filed). `forever-probes.md` is
  registered in the Tier 3 table (DRW-24).
- The two quirks files are vendored whole: both blocks match the v2.127.0 section files byte for byte
  after CR stripping (`03_EVIDENCE.md` §D).
- Hub: `docs/ARCHITECTURE.md` is 597 lines. *Module Map* has spilled its inventory but still carries
  the 147-line per-client table (DRW-03).
- No retired docs, no `docs/pending/` and no `docs/perf-runs/`.
- `docs/superpowers/`: the only files newer than 2026-11-28 are the
  `2026-11-28-audit-review-fixes` spec and plan pair, which follows the naming shape. Nothing to file.

## Register (`docs/ARCHITECTURE.md` → `## Documented deviations`, `:570-586`)

Ten rows. Their state:

- Three library-stack-§7 rows: the chat sender plus tooltip reader, the loot parser, and the
  restriction tracker.
- The "(no rule yet)" chat row. Its rule now exists: events-frames-taint-§11, v2.127.0 (DRW-21).
- Two localization-§4 rows.
- The tooltip-placement row and the side-card row.
- The options-ui-§17 row, re-checked 2026-11-28.
- The documentation-§1 item 1 H1 row. Its trigger fired in v2.124.0 (DRW-13).

The chat-sender row's trigger fired at the 2026-12-07 harvest (DRW-25). Every evidence id resolves
(`03_EVIDENCE.md` §R). The issue store has 21 issues, none `state:will-not-do`. No decline lives only
in an issue.
