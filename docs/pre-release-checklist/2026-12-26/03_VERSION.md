# DropWatcher: version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release).

Proposed: **2.2.0 (minor)**, the owner confirms it. The bump (9511248 "Release 2.2.0") wrote 2.2.0.

**Owner ruling (2026-12-26):** every roster addon is released as 2.2.0 ("for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now"; Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/00_PLAN.md`, *Later rulings*). For DropWatcher the releasing-§3 reading below gives the same number, so the ruling changes nothing here.

- **Set by 7e1a09e** "LN-AD-DropWatcher: announce load-time indexing in chat": a new General › Chat switch, "Announce load-time indexing in chat" (`announce.indexing`, default on). A new setting row: minor.
- The helper also ranked 6bcd6be "README: Usage in feature sub-sections" minor from its words; lowered (README prose restructure, no surface).
- Everything else is patch (icon crop c68d669, titles 46bc1f7, VirtualBand d0d411c/fabbcd1, caches and steps PL-R-*, search boxes' clear mark d740445, re-vendors v1.137.0 to v1.142.0, the sample History on first read 848c233, the complexity split 27a803b with behavior unchanged, fixes) or none (docs, smoke records, the bump 9511248, the record 083197d).
- No major: no stored setting removed or renamed (the defaults diff only adds `announce.indexing`), no verb removed, migrations unchanged (19). `proposal.flags`: none.
