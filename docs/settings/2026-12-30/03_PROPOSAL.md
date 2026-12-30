# 03 Proposal: Ka0s Drop Watcher settings (2026-12-30)

Nothing here is built. Each decision waits for the owner's ruling, saved as a question in `docs/pre-release-checklist/attempt.json` under the id beside it.

## Target panel

With every decision taken. Pages and tabs not named here do not change.

- **General** > Master controls (the notice added at the end, moved), Simulator, Window, Skin, Keybindings. No Chat tab.
- **Drops** > Situations: Auto-close delay (reworded). Rolls: Panel close delay (reworded).
- **Comparison**: the same rows; Defaults asks first.
- **Messages** > Auto-ask: Prompt delay, Gain threshold (reworded).
- **Window** > Columns: Ending soon threshold (reworded).
- **Alerts** > Toast: Show a toast; Gain threshold and Toast duration; Show in combat; Play a sound; Toast sound and Sound channel (new); Maximum toasts and Growth direction; Toast scale and Toast opacity (new). Upgrade glow: reworded.
- **Profiles**: unchanged.

```
Alerts > Toast
[x] Show a toast
Gain threshold (item levels) [10]   Toast duration (seconds) [8]
[ ] Show in combat                  [ ] Play a sound
Toast sound [Epic loot      v]      Sound channel [Master  v]     (new)
Maximum toasts [3]                  Growth direction [Down v]
Toast scale [100%]                  Toast opacity [100%]          (opacity new)

General > Master controls, last lines
[ ] Test mode                       [ ] Sim mode
[x] Announce load-time indexing in chat                           (moved)
```

## Decisions

### D-1 (`SETTINGS:move:general/Chat`)

Should the indexing notice move from its own Chat tab to the end of General > Master controls?

- **Today:** General has a Chat tab with one checkbox on it: Announce load-time indexing in chat.
- **After:** The checkbox is the last one on Master controls, where Search Master and TradeCraft have it, and the Chat tab is gone. Your choice is kept.
- **Recommendation:** Yes: one less tab, and the same place in every addon.
- **Evidence:** `settings/SchemaRows.lua:836`

### D-2 (`SETTINGS:gap:modules/Toast.lua:opacity`)

Should the upgrade toast get an opacity setting?

- **Today:** The toast is always fully opaque. Master opacity changes the window and its side panels only.
- **After:** A Toast opacity slider on Alerts > Toast, 10% to 100%, starting at 100%. It changes a toast on screen at once.
- **Recommendation:** Yes: the toast appears over play, and the window already has this.
- **Evidence:** `modules/Toast.lua:560`

### D-3 (`SETTINGS:gap:modules/Toast.lua:sound`)

Should you be able to pick the toast's sound and its volume channel?

- **Today:** Play a sound is only on or off. It always plays the game's epic loot sound on the Master channel.
- **After:** Two new dropdowns on Alerts > Toast: Toast sound (starts on the same epic loot sound) and Sound channel (starts on Master). Both need Play a sound.
- **Recommendation:** Yes: today the only way to change or quiet the sound is to turn it off.
- **Evidence:** `modules/Toast.lua:105`

### D-4 (`SETTINGS:gap:settings/Pages.lua:comparison-defaults`)

Should the Defaults button on the Comparison page ask before it clears your stat weights?

- **Today:** One click clears the stat weights and unwanted types of every spec, with no question.
- **After:** The button asks first, Yes or No, and names both. Its tooltip names them first too.
- **Recommendation:** Yes: typed weights cannot be brought back, and the standard asks for this question.
- **Evidence:** `settings/Pages.lua:85`

### D-5 (`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`)

Do you agree with the list of things that stay fixed on purpose, and should it go into the settings doc?

- **Today:** Nothing records which sizes, limits and timings have no setting on purpose, so each review raises them again.
- **After:** docs/settings-panel.md ends with a Fixed by design table of 18 rows. The draft is in docs/settings/2026-12-30/03_PROPOSAL.md.
- **Recommendation:** Yes: documentation only.
- **Evidence:** `docs/settings-panel.md:1`

### D-6 (`SETTINGS:words:all/defaults`)

Should every setting's tooltip say its default value?

- **Today:** About 150 settings do not say it, most of them on Drops, Messages, Window and Alerts.
- **After:** All of them do, taken from the setting itself so it cannot go out of date.
- **Recommendation:** Yes: tooltip text only.
- **Evidence:** `libs/LibKa0s/OptionsDefaultLine.lua:12`

### D-7 (`SETTINGS:words:general/Master controls`)

Should the Reset all settings question warn that things you added are discarded too?

- **Today:** "Everything you have configured in it is discarded"
- **After:** "Everything you have configured or added in it is discarded", which covers your weights, item lists and message templates.
- **Recommendation:** Yes: it is the wording every Ka0s addon must use.
- **Evidence:** `settings/Schema.lua:370`

### D-8 (`SETTINGS:words:feed/Rolls`)

Rename two delay settings on the Drops page?

- **Today:** Close after (seconds), on Situations, and Keep the panel open after the last roll (seconds, 0 = at once), on Rolls. The second is too long for its line.
- **After:** Auto-close delay (seconds) and Panel close delay (seconds, 0 = at once). The exact words are in docs/settings/2026-12-30/03_PROPOSAL.md.
- **Recommendation:** Yes: names only.
- **Evidence:** `settings/SchemaRows.lua:292`

### D-9 (`SETTINGS:words:window/Columns`)

Rename the trade window warning, and say that it also prints a chat line?

- **Today:** Mark a trade window ending within (seconds). Its tooltip speaks only of the color, but a line such as "[item]: 10 min left to trade it." is printed too.
- **After:** Ending soon threshold (seconds, 0 = off), with the chat line in the tooltip and the docs corrected.
- **Recommendation:** Yes: the chat line is a surprise today.
- **Evidence:** `modules/TradeTimer.lua:171`

### D-10 (`SETTINGS:words:messages/Auto-ask`)

Reword two auto-ask settings and one template tooltip on the Messages page?

- **Today:** Delay (seconds) and Least gain (item levels). The Ask for transmog template does not say it is unused until Offer transmog asks is on.
- **After:** Prompt delay (seconds) and Gain threshold (item levels). The template's tooltip ends "Needs Offer transmog asks (Messages > Sending)."
- **Recommendation:** Yes: names and tooltip text only.
- **Evidence:** `settings/SchemaRows.lua:472`

### D-11 (`SETTINGS:words:alerts/Toast`)

Rename five toast settings to the names the other Ka0s addons use?

- **Today:** Least gain (item levels), Duration (seconds), Toasts at once, Stack direction, Scale (%).
- **After:** Gain threshold (item levels), Toast duration (seconds), Maximum toasts, Growth direction, Toast scale.
- **Recommendation:** Yes: names only.
- **Evidence:** `settings/SchemaRows.lua:566`

### D-12 (`SETTINGS:words:alerts/Upgrade glow`)

Reword the Upgrade glow settings, and make the sparkle speed slider finer?

- **Today:** The speed sliders say Frequency and one label is too long. Nothing says the settings need their glow on, or that only drops with a Yes or Likely trade estimate glow. The sparkle speed starts at 0.125, which the slider cannot return to.
- **After:** They say Speed, the tooltips say both things, and the sparkle slider moves in steps of 0.025. No glow changes. The exact words are in docs/settings/2026-12-30/03_PROPOSAL.md.
- **Recommendation:** Yes: nothing on the page explains today why some upgrades do not glow.
- **Evidence:** `settings/SchemaRows.lua:644`

### D-13 (`SETTINGS:words:all/page-defaults`)

Should the tooltips of the pages' Defaults buttons follow the shared pattern, and two pointers drop "Settings >"?

- **Today:** "Reset the Alerts page's settings (toast and upgrade glow) to their defaults.", and pointers such as "Settings > Messages > Auto-ask".
- **After:** "Restore every Alerts setting on this profile to its default: the toast and the upgrade glow.", and "Messages > Auto-ask".
- **Recommendation:** Yes: text only, the same form in every Ka0s addon.
- **Evidence:** `settings/Pages.lua:43`

## New settings in full

| Field | Toast opacity (D-2) | Toast sound (D-3) | Sound channel (D-3) |
|---|---|---|---|
| Element | the upgrade toast | the upgrade toast | the upgrade toast |
| Kind, control | number, slider | string, the library's sound picker | string, dropdown |
| Tooltip | How solid the toast is. Default: 100%. Needs Show a toast. | The sound a toast plays. Default: Epic loot. Needs Play a sound. | The volume slider the sound follows. Default: Master. Needs Play a sound. |
| Default | 1, today's value | Epic loot: the shell's own pick, today's sound | Master, today's channel |
| Range, units | 0.1 to 1 by 0.05, percent | Epic loot, then the SharedMedia sounds | Master, SFX, Dialog |
| Scope | profile | profile | profile |
| Placement | Alerts > Toast, right of Toast scale | Alerts > Toast, own line under Play a sound | right of Toast sound |
| Hot path | no, read as a toast shows | no | no |
| Apply | `SetAlpha` on what is on screen | next toast | next toast |
| Stored key | `toast.opacity` | `toast.soundFile` | `toast.soundChannel` |
| Test | default, range and the live call | the default plays what today plays | the channel handed to the shell |
| Smoke | one new row | one new row | same row |
| Clients | both | both | both |
| Follow-ups | schema doc, settings doc, README | the same, and the picker's entry for the game's own sound | the same |

The Epic loot entry stores an empty value, so the shell keeps its own fallback.

## Words, today and proposed (D-7 to D-13)

| Where | Today | Proposed |
|---|---|---|
| Reset question | Everything you have configured in it is discarded | Everything you have configured or added in it is discarded |
| Drops > Situations | Close after (seconds) | Auto-close delay (seconds) |
| Drops > Rolls | Keep the panel open after the last roll (seconds, 0 = at once) | Panel close delay (seconds, 0 = at once) |
| Window > Columns | Mark a trade window ending within (seconds) | Ending soon threshold (seconds, 0 = off) |
| its tooltip | Your own drop's Trade window countdown turns to its warning color this many seconds before the item stops being tradeable. 0 turns the mark off. | When your own drop has this many seconds left to trade, its Trade window countdown turns to the warning color and one line is printed in chat. 0 turns both off. Default: 600 seconds. |
| Messages > Auto-ask | Delay (seconds) | Prompt delay (seconds) |
| Messages > Auto-ask | Least gain (item levels) | Gain threshold (item levels) |
| Messages > Templates, Ask for transmog | no needs line | Needs Offer transmog asks (Messages > Sending). |
| Alerts > Toast | Least gain (item levels) | Gain threshold (item levels) |
| Alerts > Toast | Duration (seconds) | Toast duration (seconds) |
| Alerts > Toast | Toasts at once | Maximum toasts |
| Alerts > Toast | Stack direction | Growth direction |
| Alerts > Toast | Scale (%) | Toast scale |
| Alerts > Upgrade glow | Main spec frequency, Off-spec frequency (three pairs) | Main spec speed, Off-spec speed |
| Alerts > Upgrade glow | Main spec line length (px, 0 = automatic), and its pair | Main spec length (px, 0 = automatic), and its pair |
| Alerts > Upgrade glow, every knob | no needs line | Needs Main spec glow. or Needs Off-spec glow. |
| Main spec glow and Off-spec glow, one more sentence | | Only a drop whose trade estimate is Yes or Likely glows. |
| Chat notice of auto-ask | Turn it off in Settings > Messages > Auto-ask | Turn it off in Messages > Auto-ask |
| Footer tooltip | Settings > Drops > Situations | Drops > Situations |

### Page Defaults tooltips (D-13)

| Page | Tooltip proposed |
|---|---|
| Drops | Restore every Drops setting on this profile to its default: situations, quality, item kinds and item level, how long drops are kept, and rolls. The item lists are kept. |
| Comparison | Restore every Comparison setting on this profile to its default: every spec's stat weights and unwanted types, and the scoring. On WoW Forever it adds: Your role is kept. |
| Messages | Restore every Messages setting on this profile to its default: your templates, sending and auto-ask. |
| Window | Restore every Window setting on this profile to its default: layout, columns, starting view and icons. |
| Alerts | Restore every Alerts setting on this profile to its default: the toast and the upgrade glow. |

### Comparison's question (D-4)

> Reset the Comparison page to its defaults? Every spec's stat weights and unwanted types are discarded, with the scoring settings.

Yes and No, refused in combat on the press and on the accept.

## Fixed by design, draft (D-5)

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Least window size | `core/Constants.lua:39` | 1080 by 260; compact 400 to 520 wide | Below it the columns or the cards do not fit | A column leaves the table for good | pending |
| Window layers | `core/Constants.lua:153` | medium, panels and alerts above | The window has to sit under the game's dialogs | A player reports it covered | pending |
| Detail card, message editor and Offer panel sizes | `core/Constants.lua:95` | 248 high, 380 and 440 wide | Laid out for their content; Master scale covers their size | Their content changes | pending |
| Rolls panel width | `modules/RollsPanel.lua:93` | 290 | It follows the window's scale and the table font | A player asks for a wider panel | pending |
| Roll popup card size | `modules/RollPopup.lua:86` | 150 wide at the least | It has to line up with the game's own popup | A player cannot read it | pending |
| Toast size and waiting line | `modules/Toast.lua:120` | laid for its rows, 5 waiting | Toast scale covers the size; more waiting toasts would be stale | The toast gains a row | pending |
| Which drops glow | `modules/Glow.lua:57` | trade estimate Yes or Likely | A glow means you can act on the drop | A player asks for a glow on every upgrade | pending |
| Lines in the row tooltip and detail card | `modules/RowTooltip.lua:41` | all that apply | They are the full account the table shortens | A player asks to hide some | pending |
| Insights cards, sections and top 10 | `modules/InsightsRows.lua:229` | fixed order, 10 rows | A report read as a whole; the period filter is its control | A player asks for a longer list | pending |
| Insights thresholds | `modules/InsightsStats.lua:43` | weeks after 62 days, 2 visits, 50% green | They keep the charts readable | The charts change | pending |
| Inspect pacing | `modules/Inspect.lua:70` | 2 seconds apart, 10 minutes fresh | The game limits inspects; Track turns them off | The game changes its limit | pending |
| Space between sends | `core/Constants.lua:676` | 1.5 seconds | The game drops messages sent faster | The game changes its limit | pending |
| Extra wait of an off-spec ask | `modules/AutoAsk.lua:62` | 5 seconds | Main spec players ask first | A player asks for it | pending |
| Time an all-passed roll stays | `modules/Pending.lua:58` | 60 seconds | Long enough to be read, then out of the way | A player misses one | pending |
| Time an unassigned master loot item is held | `modules/PendingML.lua:39` | 15 minutes | A forgotten item has to leave the list | Raids are seen to take longer | pending |
| Most drops kept | `modules/LootFeed.lua:92` | 200 in the feed, 50 in a History group, 5000 in History | They bound memory and drawing; Keep history for is the player's control | A player reaches a limit | pending |
| Length of the trade window | `core/Constants.lua:622` | four hours | The game's rule | The game changes it | pending |
| Clocks and small waits | `core/Constants.lua:66` | footer 5 seconds, countdown 1 second, skin picker 2 seconds after login | They mean nothing to a player | The performance budgets change | pending |

Stat hues and roll glyphs are already in `Kit.skinValues` (`tests/run.lua:288`) and are not repeated.

## Standards check

- options-ui-§16: the notice goes through the composer's `extra` slot, after the last canonical row, on its own line.
- options-ui-§25 to §30: both new settings start at today's value and are stored in the profile.
- options-ui-§31 and §34: Toast goes from 8 rows to 11, under the ceiling of 12.
- options-ui-§32 and §33: every drawn row says its default and its needs, in the glossary's words. Labels stay at 40 characters or fewer.
- options-ui-§13 and §12: the question before Comparison's Defaults and the wording of the global one.
- Stored paths do not move. A sparkle speed already stored stays valid under the finer step.

## Trade-offs

- D-2 and D-3 take the Toast tab to 11 rows, so the next row there needs headings.
- D-8 to D-12 change names that the README, the docs, the slash help and the smoke rows quote.
- Leaving D-6 and D-8 to D-13 costs a player clarity only. D-4 and D-7 are the two where data could be lost without a warning.
