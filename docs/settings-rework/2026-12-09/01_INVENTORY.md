# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework` (dev-copilot 2.13.1), run on branch
`feat/2026-12-09-addon-polish`. It was read-only on addon code. This is the first settings-rework bundle in this repo, so
there is no earlier one to build on.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**, fetched from
  `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master` on 2026-12-09: `STANDARDS.md`,
  then `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`, `localization`,
  `testing`, `documentation` and `anti-patterns`, reached through its Sections list.
- **Library:** LibKa0s v1.129.0 as vendored (`CLAUDE.md` provenance line). The renderer's rules
  below come from `libs/LibKa0s/OptionsTabbed.lua` (minor 3) and `libs/LibKa0s/OptionsFlow.lua`
  (minor 3).
- **Rows:** measured by loading the addon in the headless kit (`tests/loader.lua`) and walking the
  schema: **191 rows on Retail, 144 on WoW Forever**. Of those 47 rows, 46 are Retail-only and
  `char.role` is Forever-only.
- **Inputs read:** `settings/*.lua`, `defaults/Profile.lua`, `locales/enUS*.lua`,
  `docs/settings-panel.md`, `docs/ARCHITECTURE.md` → `## Documented deviations`, the audit of
  2026-12-08 (`docs/audits/2026-12-08/`) and the review of 2026-12-08.

## 1.1 The row inventory

**Read by** names the files outside `settings/SchemaRows.lua`, `settings/ComposedRows.lua` and
`settings/Panel.lua` where the path appears (a grep under `core/`, `modules/` and `settings/`). A family
written `<key>` is built by a loop. Its readers come from the loop's prefix.

### General (key `general`)

| Path | Tab (`group`) | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `enabled` | Master controls | none | bool | composed | Diagnostics, Glow, LauncherSetup, Schema, Slash, Toast | the whole addon (the stand-down) |
| `visibility` | Master controls | none | string | composed | Window | the window |
| `scale` | Master controls | none | number | composed | Window | the window |
| `alpha` | Master controls | none | number | composed (*Master opacity*) | Window | the window |
| `locked` | Master controls | none | bool | composed | DropWatcher, LauncherSetup, Schema, Window | the window, the launcher |
| `state.debugConsole` | Master controls | none | bool | composed, session | Schema | the debug console |
| `global.minimap.shown` | Master controls | none | bool | composed, global closure | Schema | the minimap button |
| `state.testMode` | Master controls | none | bool | composed, session | Schema | every display (test mode) |
| `state.sim` | Master controls | none | bool | composed, session, `isSimMode`/`toggleSim` | DropWatcher, LauncherSetup, Sim (via `NS.IsSimMode`) | the simulator |
| `char.role` (Forever only) | **Role** | none | string | per-character closure | Role (`NS.Compat` role override) | **a decision**: the verdict's role, and on a Druid the Feral Pawn scale |
| `sim.stepDelay` | Simulator | none | number | none | SimScenario | the simulator |
| `skin.source`, `skin.skin`, `skin.ignorePanel`, `skin.ignoreFonts`, `skin.font`, `skin.texture`, `skin.outline`, `skin.pickerSeen` | Appearance (the **Skin** host tab) | none | mixed | `skipRender` (8) | SkinSetup | every frame's look, the panel's look |

Host tabs and hooks: `Helpers.AppearanceTab` keyed `Appearance` takes the place of its group in the strip.
`Helpers.KeybindingsTab` is last, with no `before`. The composer's reset pair is the `afterGroup`
of `Master controls` (`settings/Panel.lua:74-75`, `:102`). The Defaults button is the global reset, and its tooltip is
`O.ResetAllTooltip(O.KEYBINDS_UNCHANGED)` (`settings/Panel.lua:113-115`). The General page registers even
without the library, and its stub draws no tab.

### Drops (key `feed`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `autoOpen` | Situations | none | bool | none | Editors, PageEditors, Situations, Window, WindowAutoClose | **the window** (opens it), and gates every situation's Auto-open |
| `window.autoClose.enabled` | Situations | none | bool | `startsLine`, `disabledIf` autoOpen | WindowAutoClose | **the window** (closes it) |
| `window.autoClose.seconds` | Situations | none | number | `disabledIf` | WindowAutoClose | **the window** |
| `situations.<key>.track` ×10 Retail / ×5 Forever | Situations | none | bool | `skipRender` (drawn by the table) | Editors, PageEditors, Situations | the feed (where loot is watched) |
| `situations.<key>.autoOpen` ×10 / ×5 | Situations | none | bool | `skipRender`, `disabledIf` | Editors, Situations | the window |
| `situations.<key>.quality` ×10 / ×5 | Situations | none | string | `skipRender`, `disabledIf` | Editors, Situations, LootFeed (via Quality) | the feed (a quality filter) |
| `trade.rules.<key>` ×10 (Retail only) | Situations | none | string | `skipRender`, `disabledIf`, `clients` | TradeRules, LootFeed, Editors, PageEditors | a decision (whether a drop can be traded) |
| `feed.quality.mode` | Quality | none | string | none | LootFeed, WindowFilterBar | the feed filter |
| `feed.quality.upgradeOverride` | Quality | none | bool | none | LootFeed | the feed filter |
| `feed.quality.fixed` | Quality | none | number | `shownWhen` | LootFeed, WindowFilterBar | the feed filter |
| `feed.quality.floor` | Quality | none | number | `shownWhen` | LootFeed, WindowFilterBar | the feed filter |
| `feed.categories.<key>` ×11 | Items | **Item kinds** | bool | none | LootFeed, FeedFilter, Diagnostics | the feed filter |
| `feed.minIlvlMode` | Items | Item level | string | `solo` | LootFeed | the feed filter |
| `feed.minIlvl` | Items | Item level | number | `shownWhen` | LootFeed | the feed filter |
| `feed.relativeIlvl` | Items | Item level | number | `shownWhen` | LootFeed | the feed filter |
| `feed.whitelist`, `feed.blacklist` | Item lists | none | map | `skipRender`, `resetExempt` | ItemLists, LootFeed, Schema | the feed filter |
| `global.history.retentionDays` | Retention | History | number | global closure | HistoryRetention, Schema | the stored history |
| `feed.clearOnBossKill` | Retention | Session | bool | none | LootFeed | the live feed (the Drops tab's session list) |
| `rolls.show` | Rolls | Window, history and popup | bool | none | DetailCard, RowTooltip, WindowHistory, WindowPending | the window (Rolling now, the detail card), the Rolls panel |
| `rolls.keep` | Rolls | Window, history and popup | bool | none | History | the stored history |
| `rolls.popupMark` | Rolls | Window, history and popup | bool | none | RollPopup | the game's roll popup |
| `rolls.panel.enabled` | Rolls | Panel | bool | `solo`, `disabledIf` rolls.show | RollsPanel | the Rolls panel |
| `rolls.panel.side`, `.linger`, `.foldInRaid` | Rolls | Panel | mixed | `disabledIf` | RollsPanel | the Rolls panel |

Host tabs and hooks (`settings/Pages.lua:41-54`). The host tab `Item lists` is keyed by its group. Two
`afterGroup` hooks: `Situations` draws the per-situation table and `Quality` the *In force now* readout. One `pairWith`:
*Clear history* is Keep history for's right half. The `beforeClear` parks the table. The Defaults
tooltip lists situations, quality, item kinds and item level, how long drops are kept, and rolls, and says
the item lists are kept.

### Comparison (key `comparison`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `comparison.scorer`, `.sidegradeBand`, `.compareOwned`, `.heirloomProtect` | Scoring | none | mixed | library rows (`VS.Rows`) | LootFeed, Diagnostics, VerdictSetup | a decision (the verdict) |
| `comparison.weights` | Weights | none | map | library host tab | LootFeed (via the verdict) | a decision (costly user data: per-spec weights, imported Pawn scales) |
| `comparison.undesired` | Unwanted types | none | map | library host tab | LootFeed | a decision |

The page's tab words, rows and editors come from **LibKa0s-Verdict-1.0** (`VS.Rows`, `VS.Tabs`). They
are drawn through this addon's `NS.L` and written through the seam (`settings/Pages.lua:30-38`, `:55-59`).

### Messages (key `messages`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `messages.oneAsk`, `.editFirst`, `.announceChannel` | Sending | none | mixed | none | Asks, DropWatcher | the whispers and the announce |
| `messages.transmogAsk` (Retail) | Sending | none | bool | `clients` | Asks, CompactGroup, DetailCard, WindowGroup | the window's ask buttons and the whispers |
| `messages.autoAsk.enabled` | Auto-ask | none | bool | `solo` | AutoAsk | the auto-ask prompt (shown as a toast) |
| `messages.autoAsk.delay`, `.minGain` | Auto-ask | none | number | `disabledIf` | AutoAsk | the auto-ask prompt |
| `messages.templates.<key>` ×6 Retail / ×4 Forever | Templates (host tab) | none | string | `wide` | Asks, Messaging, PageEditors | the whispers |

### Window (key `window`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `window.mode` | Layout | Mode | string | none | DropWatcher, WindowCompact | the window |
| `window.compactInRuns` | Layout | Mode | bool | none | WindowCompact, Diagnostics | the window, **only when it auto-opened** (`autoOpen`, Drops › Situations) |
| `window.rowHeight` | Layout | Tables | number | none | WindowRows | the window's tables |
| `window.tableFont`, `.fontSize`, `.tableFontColor`, `.tableFontClassColor`, `.tableFontFlags`, `.tableFontShadow`, `.tableFontFromSkin`, `.tableFontColorFromSkin`, `.tableFontShadowFromSkin` | Layout | Tables | mixed | composed `FontGroup` (`settings/ComposedRows.lua`) | WindowRows, CompactGroup, RollsPanel | the window's tables, the compact cards, the Rolls panel width |
| `window.columns.<key>` ×9 Retail / ×8 Forever | Columns | **Shown columns** | bool | none | WindowGroup | the window's Drops table |
| `trade.warnAt` (Retail) | Columns | Trade window | number | `clients` | TradeTimer | the window's Trade window column |
| `feed.view.<key>` ×5 | Starting view | **View** | bool | none | WindowFilterBar | the window's filter bar (a fresh tab) |
| `feed.content`, `feed.sort` | Starting view | Content and sort | string | none | WindowFilterBar, CompactChrome | the window's filter bar |
| `icons.zoom` | Icons | Zoom | number | none | IconStyle | every item icon |
| `icons.borderShow`, `.borderStyle`, `.borderSize`, `.borderColor`, `.useClassColorBorder`, `.borderStyleFromSkin`, `.borderColorFromSkin`, `.borderQuality` | Icons | Border | mixed | composed `BorderGroup` | IconStyle | every item icon (window, cards, toast, Offer panel, History) |

Hooks: the page `chrome` draws the Columns note on that tab only (`settings/Pages.lua:63-65`). The
Defaults tooltip lists layout, columns, starting view and icons.

### Alerts (key `alerts`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `toast.enabled` | Toast | none | bool | `solo` | Toast, Diagnostics | the toast |
| `toast.minGain`, `.duration`, `.inCombat`, `.sound`, `.stack`, `.stackGrow`, `.scale` | Toast | none | mixed | `disabledIf` toast.enabled | Toast | the toast |
| `glow.<main/offSpec>.enabled`, `.type`, `.color`, `.useClassColor`, `.colorFromSkin` | Upgrade glow | Effect | mixed | `clients` (off-spec Retail), `classColorSource = "player"` | Glow, SkinSetup | the upgrade glow on the window's icons |
| `glow.<g>.xOffset`, `.yOffset` | Upgrade glow | Offset | number | `disabledIf` | Glow | the upgrade glow |
| `glow.<g>.<knob>` ×10 per glow | Upgrade glow | Pixel border / Auto cast sparkles / Button (rotating rays) / Proc (flipbook) | mixed | `shownWhen` any, `disabledIf` | Glow | the upgrade glow |

### Profiles

AceDBOptions through AceConfigDialog (`settings/Profiles.lua`). It has no schema rows and is out of scope (options-ui-§3).

### Duplicates

The panel draws no control twice. Lock frame has two more surfaces, the window's title-bar lock and the
launcher menu. Show window has its key binding and the launcher entry. Those are other surfaces, not
second panel controls, and they write one path through one seam.

### Location strings and dependent-row tails

- ` > ` paths: `Settings > Messages > Auto-ask` (`locales/enUS.lua:230`).
  `Drops > Rolls > Panel` and `Drops > Rolls > Window, history and popup` (`locales/enUS.lua:1049-1053`).
  `Window > Layout > Mode` (`locales/enUS_Tooltips.lua:119`), `Settings > Drops > Situations`
  (`:177`) and `General > Master controls` (`:601`). Every one of them resolves today.
- Prose pointers: "the Quality column on the Situations tab" (`locales/enUS_Settings.lua:398`) and "the
  Situations tab still decides where drops are watched" (`:407`).
- `Needs <row>.` tails: Auto-close (both rows) and the four Rolls panel rows carry one.
  The toast's seven knobs, Auto-ask's Delay and Least gain, the two glow Style rows and
  `window.compactInRuns` do not. That last row is the only one whose parent sits on another page.

## 1.2 The renderer's rules (read from the vendored library)

- **Tab order.** `partition` (`OptionsTabbed.lua:45-56`) buckets rows by `group` in declaration
  order across every row registered for the page. A host tab whose `key` is a group takes that group's
  place. Any other host tab goes before its `before`, or last (`:83-113`). For this addon, the
  General page's order is decided by `settings/Panel.lua`'s `AddRows(MASTER_ROWS, 1)` and then
  `settings/SchemaRows.lua:830-840`, whose makers run in page order (`role`, `simulation`, `skin`, then
  `situations`, `feed`, ...). The composed blocks in `settings/ComposedRows.lua` append later and fall into their
  groups' existing places.
- **Subsection headings.** `startSubgroup` (`OptionsFlow.lua:107-112`) draws a heading whenever a row's
  `subgroup` differs from the last one drawn, so a subgroup split by another draws its heading twice.
  The tracker resets at each group boundary (`:86-91`). **It runs for `skipRender` rows too** (`:367-368`
  run before the `skipRender` test at `:370`), so a `skipRender` row with a `subgroup` draws its
  heading, and an `afterGroup` editor lands under it.
- **Rows with no subgroup.** These draw no heading and leave the tracker alone. That is how a master
  switch leads a tab unheaded.
- **Hooks.** `endSubgroup` and then `endGroup` run for **every** row, `skipRender` included (`:384-385`),
  so a `skipRender` last row still fires `afterGroup`. The Situations table depends on that. `pairWith`
  attaches only to a lone widget on its line.
- **`shownWhen`** drops a row before the loop (`switchedRows`, `:349`), so a hidden subsection draws no
  heading.
- **Host tabs** without a matching group go last unless `before` names a tab.

## 1.3 Diagnosis: where a player gets lost

**D1. One decision's inputs split across pages: `char.role` (WoW Forever).** The Role dropdown is the
General page's second tab on WoW Forever (`settings/SchemaRows.lua:763-767`). What it decides is
the verdict: on a Druid it picks the cat or bear Pawn scale (its own tooltip, `:736`). That scale is
the one Comparison › Weights edits, on another page. A Feral tank asking "why does it call
this an upgrade?" finds the weights on Comparison and the role that picks between them on
General. It is also a **one-line tab** (options-ui-§13, *A tab holds at least two lines*), and it is the
one tab whose presence differs between the clients' General strips (`tests/test_settings_pages.lua:18-21`).

**D2. A tab mixing two subjects with no subsection headings: Drops › Situations.** The tab holds
the window's own opening and closing (Auto-open the window; Auto-close the window | Close after) and,
under it, the per-situation table (Track, Auto-open, Quality, Loot rule). Neither part has a heading
(`settings/SchemaRows.lua:268-303`). Auto-open the window is not a master switch for everything below it.
Track, Quality and Loot rule are unaffected by it, so the unheaded exemption in options-ui-§7 does not
reach the auto-close pair or the table.

**D3. Subsection names that restate their tab** (options-ui-§7: a `subgroup` MUST NOT restate its tab's
name, stems included):
- Window › Columns › **Shown columns** (`settings/SchemaRows.lua:502`).
- Window › Starting view › **View** (`:517`).
- Drops › Items › **Item kinds** (`:351`). Drops › Items › *Item level* is a borderline case: "item level" is the
  game's compound term for ilvl, not a restatement of "Items". I keep it, and say so as a judgment call.

**D4. The history act's wording: Drops › Retention.** *Clear history* opens a confirmation
(`NS.History.AskClear`) and has no ellipsis (`settings/PageEditors.lua:96`). options-ui-§21 requires one,
and its data-lifetime family names the act *Purge history…*, last on a tab named *History*, after a
storage readout. The tab here is *Retention*. It holds a second lifetime as well, *Clear this session's
drops on boss kill*, and it has no readout.

**D5. A dependent row on another page with no location tail.** Window › Layout › Mode › *Compact view
when it auto-opens in a run* acts only on a window that opened by itself, and that is Drops › Situations'
*Auto-open the window*. Its tooltip names neither (`settings/SchemaRows.lua:484-488`, options-ui-§21,
*Dependent rows*).

**Checked and not a problem:**
- **Tab counts:** General has 4 (5 on Forever), Drops 6, Comparison 3, Messages 3, Window 4 and Alerts 2.
  Every page is within the eight-tab ceiling.
- **Page count:** seven sub-pages including Profiles, already past options-ui-§4's five. No page is added.
- **Drops › Rolls:** the three switches reach three surfaces (the window, History and the game's popup),
  and their subsection name says so. The owner's call of 2026-11-13 keeps Mark the roll popup there.
- **Alerts:** each of its two tabs is one surface.
- **The Comparison page:** library-owned and coherent.
- **Window › Icons › Zoom:** a one-row subsection, but the tab has two subjects, so options-ui-§7's heading
  MUST outranks the one-row merge SHOULD. The same holds for Window › Columns › Trade window and for
  Drops › Retention › Session, whose *Session* heading is the standard's own exemption.
- **Simulator:** a one-line tab on General. options-ui-§21 names a tab or heading *Simulator*, and General has no
  schema tab to host it as a heading (`Master controls` is composed and `Skin` is the library's). The
  standard does not say where it goes (gap recorded).
