# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing Drop Watcher sees. Toast 6 draws and sounds exactly as at
minor 5 when a descriptor passes neither `alpha` nor `channel` (`docs/api/Toast/version-6-docs.md`), and
the toast's close mark now ignores the toast's alpha (PBR-LK-4), which only matters once an opacity is set.

**Blocker (not a candidate):** the degradation stub's `SetAlpha` (3g), fixed in the re-vendor commit.

**Class B (host change required), deferred:**

1. **Toast opacity** (`d.alpha` getter + `SetAlpha` from a settings row). Evidence: LibKa0s v1.142.0
   `CHANGELOG.md`, *The toast's opacity and sound channel*; `docs/api/Toast/version-6-docs.md:32-35`,
   `:168`. Would touch `modules/Toast.lua` (the descriptor), `settings/SchemaRows.lua` (a row beside
   `toast.scale`, line 593), its default (`toast.alpha = 1`, a new key, no
   migration), docs and a smoke row. Additive. Recommendation: deferred to the addon's next settings
   coverage pass (`/dev-copilot:wow-settings-coverage`), where it is ruled with the rest of the toast's
   look.
2. **Toast sound channel** (`d.channel` getter, one of `CHANNELS`). Evidence: same changelog block;
   `version-6-docs.md:36-38`, `:145-146`. Would touch `modules/Toast.lua`, `settings/SchemaRows.lua`
   (a dropdown under `toast.sound`, line 581), the defaults (`"Master"`), docs and a smoke row. Additive.
   Recommendation: deferred to the next settings coverage pass, as above.

**Class C (whole-module):** none new. Callout 9 (opacity, tag line size, fade-out), WaypointArrow 6
(opacity) and Feed 6 (opacity) are settings on majors Drop Watcher does not consume; nothing to offer
until one is adopted.
