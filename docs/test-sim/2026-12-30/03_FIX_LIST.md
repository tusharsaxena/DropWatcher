# Test and sim mode re-look 2026-12-30: 03 Fix list (Ka0s Drop Watcher)

No P1. Three P2 and one P3, all closed in this run (`04_PLAN.md`); one old carry-over stays open.

| ID | Priority | What | Kind | Clients |
|---|---|---|---|---|
| TS-1 | P2 | Test mode never draws Insights' weekly strips, which the 90-day default now leads to | data | Both |
| TS-2 | P2 | Test mode shows `Darkmoon card` on Retail, where no drop can read that, and never `Quest item` | data | Both |
| TS-3 | P2 | The sample History has no lockbox, container, reagent, quest item or catch-all entry | data | Both |
| TS-4 | P3 | The simulator cannot drop a tradeable quest item | scenario verb, curated id | WoW Forever |

- **TS-1.** Closes W-a, pins W-c. `modules/InsightsStats.lua:43`; the oldest sample was 27 days old. Three groups
  at 45, 57 and 70 days, left out when Keep history for is shorter than their age. Test: `History reaches past
  the weekly strips' limit, and no further back than a shorter Keep history for`, and the window's hand-over in
  `the start leaves the sample History for its first read`. Smoke: INSIGHT-5.
- **TS-2.** Closes Q-a and Q-b (Retail). `modules/TestData.lua`, the sixth boss. Test: the sixth-boss case, the word
  per client. Smoke: STATE-13, COLL-12.
- **TS-3.** Closes H-a. `modules/TestData.lua`, a raid boss 22 days back. Test: `History holds the five kind words, as
  NS.History keeps them`. Smoke: INSIGHT-5.
- **TS-4.** Closes Q-c on WoW Forever. `modules/SimPool.lua`, `settings/SimVerbs.lua`. Test: `a tradeable quest item is
  WoW Forever's curated Darkmoon card, asked for when the pool is built`. Smoke: SIM-21.

## Left as they are

- **Q-b on WoW Forever** (the plain `Quest item`): test mode shows one tradeable quest item, and the card is the
  common one there. The same cell draws both words.
- **Q-d**: a class-locked quest item looks like any other.

## Side findings

None in the addon. `tests/perf_budgets.lua` keeps about 327 KB of spare room on `page_comparison_Unwantedtypes` and
`page_messages_Templates`, whose growth now lands on other pages. Left, because it moves with any new string.

## Upstream items

None.

## Deferred carry-overs

| ID | Question id | What | Why it waits |
|---|---|---|---|
| C-1 | `SIM:2026-12-09:C-1` | The curated samples of the other kinds (tier token, mount, pet, toy, recipe, cosmetic, lockbox, container, reagent; on Retail the quest item) ship empty (`modules/SimPool.lua`, COLLECTIBLE_SAMPLES) | Each id has to be seen in the client as that kind first (COLL-8). Until then `/dw sim drop <kind>` says there is none where the journal lists none, and test mode draws the kind on a stand-in item. P3 |
