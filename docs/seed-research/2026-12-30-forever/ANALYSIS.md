# Analysis: WoW Forever seed validation, 2026-12-30 (build 1.60.1.71619)

The first Forever run since the class lists moved to LibKa0s, so it checks only this repo's own rows:
the enum fallback literals in `core/Constants.lua`, `C.RECIPE_SKILL_LINE`, and `PROFESSION` in
`modules/CollectCells.lua`. The build is wago.tools product `wowf`, 1.60.1.71619; the previous run
was on 1.60.1.70938.

## What the build says

| Check | Shipped rows | Result |
| --- | --- | --- |
| Enum fallback literals | 55 | 4 flags |
| Recipe skill lines and profession names | 20 | 4 flags |

Compared with the tables frozen on 2026-11-15, no item class, item subclass or skill line was added,
removed or renamed. `SkillLine` did change in columns this check does not read.

## The 8 flags, all kept

Every flag was already ruled `keep` on 2026-11-15, and those rulings stand. No new ruling was made.

- Jewelcrafting and Inscription (recipe subclasses 10 and 11, skill lines 755 and 773 in both maps)
  and Mount Equipment (Miscellaneous subclass 6) are not on Forever. The tables are shared with Retail.
- Miscellaneous subclass 2 is `Pet` here and `CompanionPet` in the literal: the same id and meaning.

`apply` had nothing to write, and no hand edit or smoke check is owed.

## What a later run should re-check

- Whether a later build adds one of the absent rows. Its flag would then stop, or change its name.
- `C.ITEM_CLASS.TRADEGOODS` (7) raises no flag here, because this build names it `Trade Goods`. Retail
  names it `Tradeskill`, and the question that raises is with the owner (`../2026-12-30-retail/`).
