# Skins — Ka0s Drop Watcher

How the addon's surfaces take the player's skin, and where every tooltip it places opens. Both
sections spilled from [`ARCHITECTURE.md`](ARCHITECTURE.md) (documentation-§3), which keeps a pointer
to each; frame layering stays in the hub.

## Skins

The window and every surface around it are painted from the skin the player picks (LibKa0s-Skin-1.0,
skinning-§4): `core/SkinSetup.lua` registers the owner `DropWatcher` with its owner tokens (`dw.*`) and
publishes the facade `NS.Skin`. No look value is typed at a call site (anti-pattern #107): a color is
read from a library or owner token, a face from the skin, the monospace glyphs from `font.mono`. Under
Ka0s Default each is the pixel the addon drew before skins. The drop tables' tones keep their shape,
`NS.Constants.TONE[key]`, refilled from the tokens `C.TONE_TOKEN` names at load and first on every skin
switch; what the addon paints itself at build goes through `NS.SkinPaint`, which repaints it on a switch,
and the window, the Offer panel and every toast on screen repaint on `NS.Skin.OnLooksChanged`.
`tests/test_skin_chrome.lua` pins the chrome. The kit gates typed colors and textures (`test_skin_values`) and proves each declared surface changes on a skin switch (`test_skin_switch`, `tests/skin_switch_facts.lua`).

- **The choice.** The player picks on Settings → General → **Skin**, the library's own tab
  (`O.AppearanceTab` over `NS.SkinChoice` / `NS.WriteSkinChoice`, `settings/Panel.lua`): the skin
  source (the Ka0s skins, or EllesmereUI's when it can skin this addon), the skin, the Font and
  texture overrides, the Font outline (`skin.outline`, LibKa0s v1.82.0: HUD text only by default since
  v1.83.0, all text or off, applied with `Skin:SetOutline`) and the Scope (Ignore settings panel, Ignore fonts). The eight `skin.*` rows are
  `skipRender` rows of the one seam, so `/dw get|set` reaches the same values, and a pick calls
  `Skin:SetChoice` first: the repaint is live, with no reload. A profile switch, copy or reset applies
  the incoming profile's skin, scope, overrides and outline (`reloadProfile`). `tests/test_skin_setup.lua`,
  `tests/test_skin_outline.lua` and `tests/test_skin_settings.lua` pin the seam and the rows.
- **The HUD.** Drop Watcher's HUD is the item icon's border (Window › Icons). While **Use the skin's
  border** (`icons.borderStyleFromSkin`, the composer's `fromSkin = "icon"`, on by default) is on,
  the border's style and thickness are the skin's icon border family (`icon.borderStyle`,
  `icon.borderSize`); every skin's is Solid 1px since LibKa0s v1.85.0's R3-FIX. The thickness is
  physical pixels at the button's effective scale (LibKa0s-Core-1.0's `PixelSize`, as the library's
  `S.IconBorder`), re-snapped on a Scale row's write and on `UI_SCALE_CHANGED` and `DISPLAY_SIZE_CHANGED` (`NS.IconStyle.Resnap`), and its color is a window's `icon.outline` (Ka0s Default's #4D4D57), the toast's
  icon alone keeping the HUD's `icon.border` (`WG.ItemButton`'s `hud`; R5-ICON, the library's icon
  rule in its docs/api). Show border and the zoom stay the player's. Migration step 10 (`NS.ResetIconBorderToSkin`) turned the companion on once per stored
  profile (the rollout's O2) and kept the stored style. `tests/test_skin_hud.lua`.
- **The colors and the shadow (FS-DW-FLIP, causes D4, D5, D6; the owner's rulings of 2026-11-01).** A
  *Use the skin's ...* companion, on by default, stands in front of each stored value:
  `icons.borderColorFromSkin` (`icon.outline` in a window, `icon.border` on the toast, R5-ICON), `glow.<g>.colorFromSkin` (`dw.glowMain`,
  `dw.glowOffSpec`) and `window.tableFontShadowFromSkin` (`dw.tableShadow`). A class or quality color
  comes first and has no companion. The three owner tokens keep this addon's pixels under Ka0s
  Default, whose `glow.color` is gold and whose `hud.shadow` is none. Every shipped skin answers one
  `glow.color`, `sem.warband` and `icon.border` today, so the border's color and the glows move only
  once, leaving Ka0s Default; the shadow varies by skin. Migration step 11
  (`NS.ResetProfileToSkin`, `Skin.FollowOnce`) moves stored profiles once, recorded per profile in
  `skin.fullSkinReset`. `tests/test_skin_flip.lua`.
- **A tradeable quest item's kind word is gold (DW-26A, DropWatcher#26).** `dw.questItem` (the tone
  `questItem`) is #FFD100 under Ka0s Default, as the owner approved it on 2026-12-28, and follows
  `gtip.title` in every other skin. The other kind words (Lockbox, Container, Reagent, Item) keep
  `dw.plain`. `tests/test_skin_setup.lua`.
- **The row washes clear the library's floors (AD-82-DW, LibKa0s#82 and #84).** LibKa0s v1.105.0 raised
  Ka0s Default's rows (stripe white .08, hover gold .16, selection gold .26) and seven skins'
  `icon.hot`. This addon defines no `*.hot` owner token, and its fallback copy's `icon.hot` and
  `list.stripe` are the library's (held by `test_surface_parity`). Its one list alias, `dw.rowOpen`
  (an expanded row's or card's wash, following `list.hover`), kept its own gold .08 under Ka0s
  Default, which then stood 7 L* off the window and no further than a striped row; its default is
  now gold .16, Ka0s Default's `list.hover`, which stands 12 or more off the window and 3 or more
  off a striped row, as the library's floors ask. `tests/test_skin_setup.lua`. From SD-SK-DW (the
  owner's U-18 of 2026-11-20) `dw.rowOpen` follows the skin's selection, `list.sel`, Ka0s Default's
  gold .26, so an open row stands apart from a hovered one in every skin (ruling Q2, skinning-§4).
- **The Edit message box's typed text follows the skin (SD-SK-DW, the owner's U-19 of 2026-11-20).**
  Its EditBox takes the skin's body face through `S.Font` (Ignore fonts gives chat's `ChatFontNormal`
  back) and the skin's `input.text` color, repainted on a switch. Until then it kept chat's face
  (the rollout's call D6, a lead's call the owner overturned).
- **The window's own surfaces (FS-DW-FIX, causes A1, L4, L8, L9).** The flat button is `S.Button`,
  its box remapped to `dw.btnBg` and `dw.btnBorder`; the library does not reach `b.label` or `b.art`,
  which carry a state tone (decision D1), so `NS.WindowTitleBar.PaintButtonLook` draws an untoned one
  in `btn.text`, `btn.hover` and `btn.icon`. The detail boxes are `S.Card` (their
  fill and edge remapped to `dw.cardBg` and `dw.cardBorder`; the header's chips are not, next), the tabs `S.Tab` (decision
  D11 reversed: they gain the skin's backing, and an idle label reads `tab.text`), the column heads
  `S.SortHeaderBar`, the title bar `S.TitleBar` with `place` (the one `title.bg`
  layer: the window's `S.Shell` takes `noTopBar`), and a row takes `list.hover` through `S.ListRow`,
  from a cell or an item button inside it too (`NS.WindowRows.WashRowOf`). Without the
  library the tabs keep their text roles and underline. `tests/test_skin_host.lua`.
- **Figure boxes (the owner's ruling of 2026-12-26).** A small box showing a figure looks the same in
  every Ka0s addon, as Loot History's Farm Session boxes do: the skin's Card with no token remap, the
  label muted, the figure in `text.highlight` under it, or the value in `text.body` after it in a
  one-line box. Here they are the detail card's and the History card's header chips (`Hero 2/6 · 311`,
  `ilvl 311`, `Collected 2/3`, `Makes: Head`, and the plain words beside them in the same row): a chip's
  `value` names the part of its text that is not label, and `DetailCard.PaintChip` draws the rest in
  `text.muted`. A value keeps a color of its own only where it means something (`New look`, a pet not
  yet collected, a History outcome). Not figure boxes, so they keep the owner tokens and their looks:
  the card itself, the trade box (a sentence), the comparison and Rolls boxes (lists) and the verdict
  badges. Insights' cards are the library's (`ctx:card`). `tests/test_skin_chrome.lua`,
  `tests/test_detail_card.lua`.
- **Headers on the band (R5-WIN, LibKa0s v1.85.0's `S.Band` and `S.Header`).** Every window's header
  sits on the title band S.Shell lays, flush inside the edge at its inset (`win.borderSize` in from
  a flat edge, else 1) and `title.height` high, as Ka0s Loot History's. The main window's title bar
  takes the band's rect (`S.Header` `bars`), so its title, mode words, lock button (RX-08, in the
  right-hand cluster since RX-14), badge and controls, anchored to the bar at y 0, sit on the band's
  middle; minimized, the window is the band and its two edges. The Offer panel and the Edit message
  box keep the band S.Shell draws, put their title (by `title.align`) and their title-bar marks
  (settings and close, the Edit message box's close alone; AD-86-DW) on it through `S.Header`, and start their content `POPOVER_TOP` (36) down. The detail card is an expanded row
  with no header, and the toast opts out of the band. Without the library the builders' own anchors
  stand. `tests/test_header_band.lua`.
- **The first-run picker.** `NS.MaybeShowSkinPicker` shows the library's picker (`O.SkinPicker`)
  while the profile's `skin.pickerSeen` is false: two seconds after login, at a stand-up, and after a
  profile event; never while stood down, and a start in combat waits for combat's end. Its preview
  is test mode (`spec.preview`, LibKa0s OptionsSkinPicker 11, round 6): shown with the window hidden
  and test mode off, the picker turns test mode on through `NS.SetTestMode`, the seam `/dw test`, the
  launcher and the Master controls checkbox share; its eye toggles it (lit on, dimmed off); every
  close (Apply, Apply to all, the gear, the close control, Escape, `NS.HideSkinPicker`) puts back what
  the picker and the eye moved, and test mode's end closes the window only if its start opened it. A
  window already shown, or test mode already on, is left alone. Its gear opens General → Skin. Its title is the library's "Choose a
  skin", the addon's name on its own line above the dropdown (LibKa0s v1.81.0). Only the player's
  close writes `pickerSeen`. `/dw skin` (`NS.RunSkinVerb`, `O.SkinVerb`) opens it on demand, whatever
  `pickerSeen` says. `tests/test_skin_picker.lua`, `tests/test_skin_verb.lua`.
- **The skin notice.** `NS.MaybeShowSkinNotice` asks the library's account-wide notice
  (`O.SkinNotice`, `db.global.skinNotice`). A notice the library refuses in combat is held, with no
  timer, for the `PLAYER_REGEN_ENABLED` edge (`NS.SkinPickerCombatEnd`), which asks again; the
  stand-down (`NS.HideSkinPicker`) drops the hold, so a disabled addon has nothing armed (review
  2026-11-28-2 F-001). `tests/test_skin_picker.lua`.
- **The settings panel.** Every AceGUI widget the pages acquire themselves is painted for this owner
  (`NS.SkinPaintAce`, restored on release), the Situations table's session-held cells repaint on a
  switch, and the Profiles page paints the tree AceConfigDialog draws (`NS.SkinPaintAceTree`).
  Nothing in the panel is painted while Ignore settings panel is on (a new profile's default): the
  cells go back stock, and the table's own headers, labels and stripes read `NS.SkinPanelColor`, which
  answers the Ka0s Default value while the panel is ignored.
- **What Ka0s Default changes.** Ka0s Default keeps every color, but three things look new under it:
  every string reads in Prototype (the library's Ka0s Default face since LibKa0s v1.82.0; Oxanium before) instead of Friz Quadrata, the title
  bar wears the shell's darker band, and the four scroll bars are the library's corridor and flat
  knob instead of the stock art (the rollout's DropWatcher calls D3 and D2). The smoke checks in `smoke-tests.md` → Skins say so.
- **Fonts, outline and widths (LibKa0s v1.82.0, the default moved in v1.83.0).** Window text is
  unoutlined by default (*HUD text only*, D-10); the Skin tab's Font outline (`skin.outline`) puts it
  on all text (*All text*) or takes it off everywhere (*Off*), and a stored mode stays. Every string outside the drop tables takes the skin's face and flags through `S.Font` /
  `S.Text`, its color from the skin's tokens and the verdict tones, and the verdict glyphs the mono
  role, which the skin never outlines. The drop tables' text is the one font setting (D-07, the lead's
  ruling on DW-01's review): Window › Layout › Tables carries the library's composed font block
  (`H.FontGroup` with `fromSkin` and `flagsFromSkin`, `settings/ComposedRows.lua`): Font
  (`window.tableFont`, read only while Use the skin's font, `window.tableFontFromSkin`, is off), Font
  size (`window.fontSize`, 0 Default as before), Font color and Use class color
  (`window.tableFontColor`, `window.tableFontClassColor`, with Use the skin's color,
  `window.tableFontColorFromSkin`, the composer's from LibKa0s v1.108.0), Font flags (`window.tableFontFlags`, From
  skin by default, resolved by `S.FontFlags(v, "window")` through the Font outline; a picked flag wins)
  and Font shadow (`window.tableFontShadow`, with Use the skin's shadow). `NS.WindowRows` draws it on
  both tabs and both layouts through `S.HudFont`: one named font object per string (a 12.0.7 client
  draws a font object's shadow, not a runtime one),
  the color on the tables' plain text only (`WR.SetTone`; verdicts, qualities and classes keep theirs),
  read as the skin's plain color while Use the skin's color is on, so the defaults keep the look the
  tables had (`tests/test_table_font.lua`; migration step 14 turned the companion off once where a
  profile stored a pick, so it still draws). The glyphs keep their face and flags and take the size. No
  flag was stored before the block, so none migrates; and the addon draws no HUD text, so
  `S.HudFontSize` (D-09) reaches nothing. Each skin's
  body and title sizes are the library's, measured so every skin's text is as wide as Ka0s Default's.
- **Characters every face draws.** `tests/test_locale.lua` runs the kit's display-glyph guard
  (`T.assertDisplayGlyphs`, kit revision 45): a string outside the safe set fails unless it is drawn
  in the mono role and marked `glyph: mono` (the verdict glyphs ▲ ≈ ▼ and ⊘).

### Intentional exceptions

What stays out of the skin, each for its reason (the literal gate's allow-list carries the chat ones):

| What | Why |
|---|---|
| Chat output: the `[DW]` prefix, the command highlights, debug ON / OFF, the schema validator's errors | printed into the client's chat frame, not a frame this addon draws |
| `NS.GroupRoster.Colored`'s escape format | it writes the color its caller hands it (a token's, a class's) |
| The four secondary stats' name colors (`C.TONE.stat*`) | identity by hue: each stat is told from the others by its color |
| The upgrade glows' default colors (`C.TONE.glowMain`, `glowOffSpec`) | Ka0s Default's values of `dw.glowMain` and `dw.glowOffSpec`, and of the swatches a player sees with the companion off; the two hues mean main spec against off-spec |
| Item quality and class colors | game meaning; a quality reads the skin's `q.*` (Ka0s Default's are the client's own colors byte for byte since LibKa0s v1.81.0), and a quality the schema does not name the client's |
| GameTooltip's frame, StaticPopups, the launcher's button and menu | Blizzard or third-party frames (skinning-§7); the tooltip LINES this addon writes take skin colors |
| The icon border's `IS.SOLID_EDGE` (WHITE8X8) and `IS.BORDER_FALLBACK` (UI-Tooltip-Border) in `modules/IconStyle.lua` | LibSharedMedia key resolution for the border's edge file, not a color: what a style name draws when LSM has no path for it |

The resize grips are not on this list: every one, the main window's and the four tool windows', is
LibKa0s's grip given this addon as its skin owner (Core minor 14, `opts.owner`), so it follows the
skin's `icon.grip`, tinted under a skin that sets it and the client's own art under Ka0s Default and
WoW Default.

## Tooltip placement

Every tooltip the addon places itself goes through `LibKa0s-Tooltip-1.0` (LibKa0s#92, AD-92-DW;
WowAddonStandards standalone-windows, *Tooltip placement*), by where the hovered element sits and
never by where the pointer is. `modules/RowTooltip.lua` is the one seam onto it; `Window.AttachTooltip`
(`modules/Window.lua`) owns `GameTooltip` at `ANCHOR_NONE`, fills it, shows it, then places it by the
widget's class:

- **Body** (no `place`): a table row and every cell, button and item icon in it, a group header, a
  column label, a compact card, the detail cards' lines and chips, the History card's actions, the
  Pending box, the Offer panel's candidate rows, column labels and item header, the Rolls panel's
  roller rows, folded lines and item headers, the toast and a roll popup's side card.
  `RowTooltip.Place` calls `PlaceBeside` on the row the element sits in (its nearest ancestor marked
  `tipRow`, else the element) with the **window group** `RowTooltip.GroupOf` builds: the outermost
  frame under UIParent and every frame it names in `tipDocks` (the Offer panel `offer`, the Rolls
  panel `rolls`) that is docked beside it. The tooltip opens outside the group's right edge, else its
  left, top level with the row, 2 px off; a docked panel's own rows prefer its side away from the
  window; with room on neither side it is attached above the row. A **window** row's tooltip first
  tries flush beside the window alone (the same rule over the window's own edges) and keeps that spot
  unless it would overlap a shown docked panel (`RowTooltip.FlushOverlaps`), so a tooltip from a row
  below a short Rolls panel sits against the window rather than beyond the panel (AF-DW-TIP, a
  documented deviation in [`ARCHITECTURE.md`](ARCHITECTURE.md#documented-deviations)). The item
  tooltips (`WindowGroup`'s
  item buttons and the Rolls panel's item headers) take the same path, so their comparison tooltips
  open further out on the same side.
- **Chrome** (`place = "chrome"`): the title bar's controls, mode word, badge and new-drops chip; the
  TEST and SIM strips on the window, the Offer panel and the Rolls panel; the tabs; every filter-bar
  control (the compact Filters button included); the footer's left line and its marks; the Offer
  panel's footer note and Announce mark; the Edit message box's Send and Cancel (a modal's controls).
  `RowTooltip.PlaceChrome` calls `PlaceAttached`: centered on the control, 2 px above it, below only
  without room above.
- **The Insights charts**: `NS.ChartsHost()` (`core/ChartsSetup.lua`) keeps the library's default
  tooltip and names `host.group` (Charts minor 2) as `RowTooltip.WindowGroup`, so a mark's tooltip
  opens beside the window and its docked panels through `ctx:PlaceTip`.

When the library is absent or a geometry read is not a plain number, both paths attach the tooltip
centered above the element (`BOTTOM` on its `TOP`, 2 px), never at the pointer and never at a corner.
No addon file names `ANCHOR_CURSOR`, a corner anchor or `GetCursorPosition` for a tooltip
(`tests/test_tooltip_placement.lua` holds the source to it).

**Left out, and why** (standalone-windows, *What it does not bind*):

| Tooltip | Who places it | Why it stays |
|---|---|---|
| Every tooltip on the Settings pages (`settings/*.lua`, the library's Options widgets through `h.AttachTooltip`) | LibKa0s-Options-1.0 | Settings canvas pages: options-ui governs them |
| The minimap button's tooltip | LibKa0s-Launcher (`PlaceLauncher`, Launcher minor 11) on LibDBIcon-1.0's button | The library's launcher placer (launcher-§7); no host code |
| A LibDataBroker display's bar tooltip (Titan Panel, ChocolateBar) | The display | The display draws the frame and places the tooltip |
| The History row menu's entries (`NS.ContextMenu`, `{ cursor = true }`) and every other client `MenuUtil` menu | The client's menu system, or LibKa0s-Widgets' menu | A menu the client draws (its entries' tooltips are `MenuUtil`'s); the library's own menus are the library's to place. The menu opening at the pointer is a menu, not a tooltip |
| The library's own windows (debug console, perf, sim and step panels, skin picker, icon browser, Copy window, dropdown menus, drag handles) | LibKa0s, since v1.105.0 | A window the library draws is the library's to move |
| The game's own tooltips over Blizzard frames (the group-loot roll frame the popup's side card sits beside) | The client | Blizzard's frames; the addon writes no lines onto them |
