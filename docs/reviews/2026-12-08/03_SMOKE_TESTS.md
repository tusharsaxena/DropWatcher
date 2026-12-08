# In-client smoke tests — Ka0s Drop Watcher review 2026-12-08

Run these after the changes in `02_PROPOSED_CHANGES.md` land. Headless suites are not repeated here; the one
pre-flight line covers them.

## Pre-flight

1. Headless gate, from the repo root, must be green before going in game:
   `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`,
   `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, `python3 -m pytest -q tools/seeds`.
2. Clients: Retail 12.1.5 (`## Interface: 120105`) and WoW Forever 1.60.1 (`16001`). Run each section on
   Retail; the sections marked **(both)** on Forever too.
3. `/console scriptErrors 1`, then `/reload`. Keep `/dw debug on` for the sections that read the log
   (`/dw debug` opens the console).
4. A second character or a friend in a party for the messaging sections; a target dummy for combat.

## C-01 — A raising sink or stand-down step is reported, and the rest still run (both)

- **Setup:** `/dw debug on`. In a party, test mode off.
- **Note:** the raise path itself (a sink or a stand-down step that raises) is proven by the headless
  cases C-01 adds; the client has no shipped hook to plant one, so this section checks that the normal
  path is unchanged.
- **Steps:**
  1. `/dw debug on`, then confirm the console shows no `sink failed` or `stand step failed` line at login.
  2. Loot any item (or have the party member loot one); confirm the drop appears in the Drops tab.
  3. Disable the addon from Settings (Master controls, *Enabled* off), then re-enable it.
- **Expected:** step 2: drop listed, no Lua error. Step 3: no Lua error; after disable, `/dw diagnostics`
  shows `stoodDown=true` and no ticker/timer counts; after enable the window and its tickers come back.
- **Pass:** drop listed; disable/enable produces no error popup and the diagnostics agree.

## C-02 — Insights settles during loot (Retail)

- **Setup:** a character whose History holds several hundred drops (or `/dw test` sample data with the
  simulator's log). Open the window on the **Insights** tab. For the capture, follow the `/dw perf` capture
  protocol (performance-§7: clean arm first, the suspend arm second, no `/reload` between arms).
- **Steps:**
  1. Run a dungeon boss or `/dw sim start` a scenario that produces 5+ drops in a few seconds.
  2. Watch the tab while drops arrive; then click a filter dropdown and pick a value.
  3. Finish the capture and record it as a frozen bundle with `/dev-copilot:wow-perf-analysis`.
- **Expected:** the tab repaints once ~1.5 s after the last drop, not on each; the filter click repaints at
  once. In the capture, the `insights.compute` bucket's count per loot burst is ~1 (before the change: one
  per drop/roll update). Read the **bucket figures**, not the frame-time delta.
- **Pass:** one recompute per burst in the bucket count; the filter click is immediate.

## C-03 — Failed sends are worded (both)

- **Setup:** in a five-player party (not a raid). Settings › Messages › *Announce channel* = **Raid**.
  Have one of your own tradeable drops in the feed (or `/dw test` for a test drop — but test mode prints
  instead of sending, so use a real drop for steps 1-2).
- **Steps:**
  1. Open the Offer panel on your drop; click **Announce to group**.
  2. Hover the button (now *Retry*).
  3. With three or more tradeable drops, click **Post my tradeables**.
  4. Set *Announce channel* back to **Automatic**; click Announce again.
- **Expected:** 1: one chat line, tagged, reading that the announce channel is Raid and you are not in a
  raid (no `noChannel`, no file path). 2: tooltip `Not sent: <the same sentence>`. 3: **one** summary
  line, not one per line. 4: the line posts to Party; a confirmation line prints; with several lines they
  go out about a second apart.
- **Pass:** no raw key (`noChannel`, `noApi`, `throttled`) or Lua path appears anywhere; one line per action.

## C-04 — Inspect resumes after combat (Retail)

- **Setup:** party of 3+, members out of range or in combat so their inspects queue. `/dw debug on`.
- **Steps:**
  1. Pull a target dummy; while in combat, `/dw scan`.
  2. Leave combat; wait 10 s without anything else happening.
  3. Open `/dw diagnostics` and read the inspect queue line.
- **Expected:** the console shows `queue resumed after combat`, then one inspect per member ~2 s apart;
  the queue drains to 0 without a new drop or click.
- **Pass:** queued count reaches 0 within ~(2 s × members) of combat end.

## Regression suite (both)

1. `/reload` cleanly; login → first-time defaults on a new character; no error between `ADDON_LOADED`,
   `PLAYER_LOGIN` and `PLAYER_ENTERING_WORLD`.
2. Combat enter/leave with the window shown: test mode ends on combat, the window follows its visibility rule.
3. Profile switch, copy and reset (Settings › Profiles): skin re-applies, the window re-lays, no error.
4. Settings panel: open each page and toggle one option per page; `/dw config` and Esc › Options both open it.
5. Ask a party member for a drop (Retail), and on Forever press *Ask* on a master-loot pending item: chat
   confirmation line prints once.
6. Disable from the launcher menu, then `/dw`, `/dw config`, `/dw diagnostics` still answer; a feature verb
   (`/dw scan`) prints the one refusal line.

## Cross-addon (in-client half; both)

Load the roster addons you have together (at least Drop Watcher, Ka0s Loot History and Ka0s TradeCraft):

1. Type each addon's root (`/dw`, `/dropwatcher`, and each sibling's) and confirm it reaches its own addon.
2. Open Settings › AddOns: each addon appears exactly once; each multi-page addon's pages once each.
3. `/dw diagnostics`: the identity header's running LibKa0s minors read the higher set (Feed 5, ForeverDB 5)
   while LootHistory or TradeCraft is loaded (F-008) — and Drop Watcher's window, feed and Insights still work.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| Regression | | | |
| Cross-addon | | | |
