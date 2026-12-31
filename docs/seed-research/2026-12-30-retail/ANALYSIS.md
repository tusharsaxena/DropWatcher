# Analysis: Retail seed validation, 2026-12-30 (build 12.1.7.71586)

The first Retail run since the class lists moved to LibKa0s, so it checks only this repo's own rows:
the enum fallback literals in `core/Constants.lua`, `C.RECIPE_SKILL_LINE`, and `PROFESSION` in
`modules/CollectCells.lua`. The build is wago.tools product `wow`, 12.1.7.71586; the previous run was
on 12.1.5.70783. The bundle was derived on 2026-12-30 and closed on 2026-12-31, after the owner ruled
on its one flag.

## What the build says

| Check | Shipped rows | Result |
| --- | --- | --- |
| Enum fallback literals | 55 | 1 flag |
| Recipe skill lines and profession names | 20 | no flag |

Compared with the tables frozen on 2026-11-15, `ItemClass` and `ItemSubClass` are identical. In
`SkillLine` no line was removed or renamed, and one was added: First Aid (129). It raises no flag,
because the check starts from the rows this repo ships and `C.RECIPE_SKILL_LINE` leaves First Aid out
on purpose, as a retired profession (`core/Constants.lua`).

## The one flag, kept

`C.ITEM_CLASS.TRADEGOODS` is `Tradegoods = 7` in the literal and `Tradeskill` in the build. The owner
ruled `keep` on 2026-12-31: the id is the same on both clients, and only the display name differs
(Forever's build says `Trade Goods`). The build already said `Tradeskill` on 12.1.5; the flag is new
only because the row was added after the 2026-11-15 run. None of Drop Watcher's own code reads the row.

`apply` had nothing to write, and no hand edit or smoke check is owed.

## What a later run should re-check

- Whether item class 7 keeps its id. A new name alone changes nothing, and the ruling covers it.
- Whether First Aid (129) turns out to be a profession players can learn again on Retail. The data only
  shows that the row exists, and the map would then need it.
