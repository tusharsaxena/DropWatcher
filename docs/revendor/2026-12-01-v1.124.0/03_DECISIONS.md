# 03 — Decisions

No interview, by the run's design: the owner ruled upfront on 2026-12-01 and the lead settled the rest
(Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`, *Owner rulings*). Declines are recorded
here and in the run's `plan-data/declined.tsv`; no GitHub issue is filed (owner rulings of 2026-11-06 and 2026-12-01).

| Candidate | Decision | Source | Reason |
|---|---|---|---|
| `tooltip2-placeor-follow` | **adopt** (RV124A-DW) | *Clear-win adoptions*: both discovery passes rated it adopt, so the lead adopts it | Late-growing item tooltips stay beside the window group; the host's attach-above fallback retires into `PlaceOr` |
| `pixelsize` | **adopt** (RV124A-DW) | *Clear-win adoptions* | Same arithmetic, so the same edge; `Compat.PixelFactor` retires |
| `keybind-mock` | **adopt** (RV124A-DW) | *Clear-win adoptions* | Test-only; retires the global `LibStub` swap kit 68 was made for |
| `itemtip-refill-rows` | **decline** | Owner ruling, *TooltipBlock*: full port in ItemSearch and LootHistory only; "DropWatcher tip grid and refill hook ... are declined" | Not chosen by the owner. Unverified in the client that DW's item tooltips refill, and a global Item hook risks writing into other addons' tooltips |
| `tipgrid-tooltipblock` | **decline** | Same owner ruling | Not chosen by the owner. Small gain over about 20 working lines, with every grid tooltip at stake if the block's timing differs |

## Notes on the adoptions

- **PlaceOr and the library-absent arm.** The vendored Tooltip is minor 2, and LibStub keeps the highest minor, so
  whenever the library is loaded `PlaceOr` is there. The host keeps one attach-above for the library-absent install
  only (feature-detected on `type(Tip.PlaceOr) == "function"`), as the repo's convention degrades.
- **PixelSize and the library-absent arm.** Without LibKa0s-Core the edge draws its pixel count in UI units, which is
  what `Compat.PixelFactor`'s degraded answer (`nil`) drew. The cache key is the button's own effective scale.
- **FollowGrowth targets.** The two item tooltips: `WindowGroup`'s `itemEnter` (the button or the name that owns the
  tooltip) and `RollsPanel`'s `headerEnter`. `Window.showTooltip`'s text and grid tooltips are built with `SetText` and
  do not grow after placing, so they are not followed.
