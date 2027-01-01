local addonName, NS = ...
-- core/SkinSetup.lua — the LibKa0s-Skin-1.0 seam: which skin this addon wears (skinning-§1 to §3).
--
-- ── WHAT IT PUBLISHES ────────────────────────────────────────────────────────────────────────
--
--   NS.Skin                 the owner's facade, `Skin:For("DropWatcher")`: the painting vocabulary
--                           (Shell, TitleBar, Button, ...) and Token / Color / Resolve /
--                           OnLooksChanged. Every surface that draws reads its colors here.
--   NS.SKIN_TOKENS          this addon's owner tokens (LibKa0s v1.81.0, skinning-§1): each a color
--                           no library token holds exactly, named `dw.<name>`, with its Ka0s Default
--                           value (the pixel the addon drew before skins, X1) and the library ROLE
--                           token every other skin draws it in (X2).
--   NS.DEFAULT_SKIN         the skin a new profile wears, `Skin:DefaultSkin()` (skinning-§2, Skin
--                           minor 18): Ka0s Default on Retail, WoW Forever on the Forever client;
--                           "ka0s" with the library absent. defaults/Profile.lua's skin.skin reads it.
--   NS.SkinChoice()         the stored (source, skin) pair, read through NS.SchemaRuntime.Get;
--                           "ka0s", NS.DEFAULT_SKIN before AceDB has built the profile store.
--   NS.WriteSkinChoice(s,k,i,m) the write seam: every half through NS.SchemaRuntime.Set, the one
--                           seam `/dw set` and the panel already write through (architecture-§5);
--                           `i`, the Scope's `{ panel, fonts }`, writes the two exceptions, and `m`,
--                           the Font and texture section's `{ font, texture }`, the two overrides,
--                           "" for false (the skin's own); its `outline`, when not nil, writes
--                           skin.outline (LibKa0s v1.82.0).
--   NS.ApplySkinChoice(s,k) moves the applied skin: `Skin:SetChoice`, which resolves, repaints every
--                           frame recorded for this owner and THEN fires OnLooksChanged. No argument
--                           applies the stored pair (DW:OnInitialize, the profile events), and with
--                           it the stored exceptions and overrides; a nil half keeps that half (each
--                           Skin tab row's onChange).
--   NS.ApplySkinIgnore(p,f) moves the applied exceptions: `Skin:SetIgnore`, live; no argument
--                           applies the stored pair, a nil half keeps that half.
--   NS.SkinOverride()       the stored overrides: font, texture, each an LSM key or false for the
--                           skin's own; false, false before AceDB.
--   NS.ApplySkinOverride(f,t) moves the applied overrides: `Skin:SetOverride`, live; no argument
--                           applies the stored pair, a nil half keeps that half, false or "" clears.
--   NS.SkinOutline()        the stored Font outline, "all", "hud" or "off"; "hud" before AceDB.
--   NS.ApplySkinOutline(m)  moves the applied Font outline: `Skin:SetOutline`, live; no argument
--                           applies the stored mode (LibKa0s v1.82.0, Skin minor 9, ruling D-06).
--   NS.SKIN_OUTLINE_OPTIONS the outline row's values: "all", "hud", "off", the library's order.
--   NS.SKIN_SOURCE_OPTIONS  the source row's values, and NS.SKIN_OPTIONS the skin row's (every
--   NS.SKIN_OPTIONS         registered skin, in the library's order). settings/SchemaRows.lua reads
--                           both at file load.
--   NS.SKIN_FALLBACK        the host copy of the Ka0s Default library tokens the degraded facade
--                           answers (the owner tokens answer their own defaults there).
--   NS.SkinColor(name)      a color token as a call site writes it (three components when opaque),
--                           so a literal that became a token keeps its arity on Ka0s Default.
--   NS.SkinEscape(name)     a color token as a "|cffrrggbb" escape, rounded to the byte, so markup
--                           written as a literal keeps its bytes on Ka0s Default.
--   NS.SkinPanelColor(name) NS.SkinColor for a raw surface on the settings panel: Ka0s Default
--   NS.SkinPanelIgnored()   while the Scope's Ignore settings panel is on (SkinPanelIgnored).
--   NS.RefillPalette()      core/Constants.lua's C.TONE filled from the tokens C.TONE_TOKEN names, in
--                           place, at load and first on every OnLooksChanged.
--   NS.SkinPaint(t, fn)     a surface the addon paints itself from a token: painted now and again on
--   NS.SkinRepaint()        every skin switch (after the palette), weak-keyed. SkinRepaint re-runs all.
--   NS.SkinMonoFont()       the skin's `font.mono` as a path; NS.SkinMono(fs, size) sets it on a glyph
--   NS.SkinMono(fs, size)   string and keeps it there on a skin switch.
--   NS.ScaledFontString(p, layer, font, scale) a FontString in `font` at `scale` times its height
--   NS.ScaledFont(font, s)  (NS.FONT_SIZE), on a named copy of the font object (NS.ScaledFont) so
--   NS.FONT_SIZE            the skin's face and its Ignore fonts both keep the scale: the upgrade
--                           toast, drawn as tall as DpsRace's new-best toast (DW-05).
--   NS.QualityColor(q)      an item quality's r, g, b: the skin's q.* token where it sets one (a
--                           legibility override), else the client's ITEM_QUALITY_COLORS; nil for none.
--   NS.SkinPaintAce(w)      an AceGUI widget this addon acquired itself, painted for this owner:
--   NS.SkinPaintAceTree(c)  `Skin:PaintAce` / `Skin:PaintAceTree` with the owner bound (the facade
--                           carries neither). Release restores stock.
--   NS.SkinOnRelease(w, fn) host release work chained onto the widget's own OnRelease
--                           (`Skin:OnRelease`), so it and the skin's restore both run.
--   NS.MaybeShowSkinPicker() the first-run skin picker (LibKa0s OptionsSkinPicker 1): `O.SkinPicker`
--                           while the profile's `skin.pickerSeen` is false and the addon stands up,
--                           held through combat. NS.HideSkinPicker() takes it down unmarked;
--   NS.SkinPickerSpec()     the spec it hands O.SkinPicker; NS.ArmSkinPicker(on) the login fuse;
--                           NS.SkinPickerCombatEnd() the combat edge of a held start or notice.
--   NS.RunSkinVerb()        the reserved `/dw skin` verb's act (LibKa0s v1.82.0, O.SkinVerb): the
--                           picker on demand, whatever `skin.pickerSeen` says.
--
-- ── WHERE IT LOADS ───────────────────────────────────────────────────────────────────────────
--
-- After core/CoreSetup.lua, whose NS.ApplySkin the degraded facade's Shell routes to and whose
-- NS.Print the reload line uses, and before core/WidgetsSetup.lua, every module that builds a frame
-- and settings/SchemaRows.lua, which reads NS.SKIN_OPTIONS at file load. Nothing here reads the
-- profile at load: RegisterOwner calls `get` once, before AceDB exists, and it answers Ka0s Default;
-- the profile's choice is applied by NS.ApplySkinChoice right after AceDB (core/DropWatcher.lua).
--
-- ── WHY A ROW'S onChange PASSES ONE HALF ─────────────────────────────────────────────────────
--
-- The Skin tab and another addon's "Copy to every Ka0s addon" both call Skin:SetChoice FIRST and
-- write the store after, one half at a time. A row reaction that re-applied the whole stored pair
-- would apply the half-written one in between: a second repaint, to a skin the player never
-- picked. Applying only the row's own half against the applied choice makes each write a no-op
-- (SetChoice is idempotent), so a pick is ONE effective SetChoice and one repaint, while a bare
-- `/dw set skin.skin obsidian` still repaints.
--
-- Nothing skin-related keys off SettingsChanged. A surface that has to rebuild on a skin change
-- (markup built once, a pooled row) subscribes to NS.Skin.OnLooksChanged, which fires after the new
-- skin is resolved and the recorded frames are repainted.

local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)

local SOURCE_PATH, SKIN_PATH = "skin.source", "skin.skin"
local PANEL_PATH, FONTS_PATH = "skin.ignorePanel", "skin.ignoreFonts"
local FONT_PATH, TEXTURE_PATH = "skin.font", "skin.texture"
local OUTLINE_PATH, OUTLINE_DEFAULT = "skin.outline", "hud"
-- The source is the Ka0s skins on both clients; the skin is the client's (Skin:DefaultSkin, which
-- answers only a registered skin and else Ka0s Default).
local SOURCE_DEFAULT = "ka0s"
NS.DEFAULT_SKIN = Skin and type(Skin.DefaultSkin) == "function" and Skin:DefaultSkin() or "ka0s"
local DEFAULT = NS.DEFAULT_SKIN
local TONE = NS.Constants.TONE

-- The owner tokens (LibKa0s-Skin-1.0 minor 7; Ka0sAddonsCommonTasks docs/2026-10-29-SKINNING_ROLLOUT,
-- the DW-G gaps). Each `default` is the value core/Constants.lua's palette (or the chrome literal the
-- gap names) drew under Ka0s Default, exactly (X1: never snapped to the nearest library token, which
-- would move a pixel); each `follow` is the nearest library ROLE token, so every other skin, and the
-- eui source, draws it in its own palette (X2). tests/test_skin_setup.lua holds each default to the
-- palette value it was cut from.
NS.SKIN_TOKENS = {
    -- DW-G1: the verdict and action-state tones (the drop tables, cards, toast, tooltip marks).
    ["dw.upgrade"]    = { default = { 0.30, 0.85, 0.40, 1 }, follow = "sem.good" },       -- C.TONE.good
    ["dw.sidegrade"]  = { default = { 1.00, 0.96, 0.42, 1 }, follow = "sem.statusWarn" }, -- C.TONE.yellow
    ["dw.downgrade"]  = { default = { 1.00, 0.36, 0.32, 1 }, follow = "sem.bad" },        -- C.TONE.red
    ["dw.offer"]      = { default = { 0.35, 0.82, 0.95, 1 }, follow = "sem.info" },       -- C.TONE.cyan
    -- An off-spec verdict follows the Warband blue, not Offer's sem.info, so the two the owner kept
    -- apart under Ka0s Default stay apart in every skin.
    ["dw.offSpec"]    = { default = { 0.30, 0.85, 0.85, 1 }, follow = "sem.warband" },    -- C.TONE.offspec
    ["dw.cantUse"]    = { default = { 0.72, 0.36, 0.34, 1 }, follow = "sem.badAlt" },     -- C.TONE.redMuted
    ["dw.notWanted"]  = { default = { 0.55, 0.55, 0.58, 1 }, follow = "sem.neutral" },    -- C.TONE.bad
    -- DW-26A: a tradeable quest item's kind word, gold as the owner approved it.
    ["dw.questItem"]  = { default = { 1.00, 0.82, 0.00, 1 }, follow = "gtip.title" },     -- C.TONE.questItem
    -- DW-G2: a trade window ending soon.
    ["dw.urgent"]     = { default = { 1.00, 0.65, 0.15, 1 }, follow = "sem.warn" },       -- C.TONE.warn
    -- DW-G3: a stat gained on the detail card's Stats row.
    ["dw.statGain"]   = { default = { 0.42, 0.74, 0.46, 1 }, follow = "sem.good" },       -- C.TONE.greenMuted
    -- DW-G4: the tables' plain text, the default of every setTone.
    ["dw.plain"]      = { default = { 0.92, 0.92, 0.92, 1 }, follow = "text.body" },      -- C.TONE.plain
    -- DW-G5: the idle gray (idle tab labels, the footer, side titles, Offer column heads, the
    -- compact separator); G5b its tooltip half, a token of its own (D7).
    ["dw.idle"]       = { default = { 0.62, 0.62, 0.64, 1 }, follow = "text.muted" },     -- C.IDLE
    ["dw.tipHint"]    = { default = { 0.62, 0.62, 0.64, 1 }, follow = "gtip.muted" },     -- C.IDLE
    -- DW-G6: an expanded (selected) row's or card's wash: the skin's selection, `list.sel`, and Ka0s
    -- Default's own gold .26 (the owner's U-18 of 2026-11-20, SD-SK-DW). Until then it followed
    -- `list.hover`, so an open row drew the hover wash in every skin, where ruling Q2 (skinning-§4)
    -- holds the selection apart from the hover; AD-82-DW (LibKa0s#82/#84) had raised it from .08 to
    -- the hover's .16 for the library's row floors (12 L* off the window, 3 off a striped row;
    -- tests/test_skin_setup.lua), which .26 clears further.
    ["dw.rowOpen"]    = { default = { 1.00, 0.82, 0.00, 0.26 }, follow = "list.sel" },
    -- DW-G7: a drop row's chevron.
    ["dw.chevron"]    = { default = { 1.00, 1.00, 1.00, 0.55 }, follow = "icon.tint" },   -- was C.CHEVRON_ROW, before the skins
    -- DW-G9: the restriction badge (lock icon and text).
    ["dw.restricted"] = { default = { 1.00, 0.60, 0.20, 1 }, follow = "sem.warn" },
    -- DW-G10: the flat text button's fill and edge (TB.TextButton).
    ["dw.btnBg"]      = { default = { 0.12, 0.12, 0.14, 1 }, follow = "btn.bg" },
    ["dw.btnBorder"]  = { default = { 0.24, 0.24, 0.27, 0.85 }, follow = "btn.border" },
    -- DW-G12: the Drops and History bottom strips' top rule.
    ["dw.rule"]       = { default = { 1.00, 1.00, 1.00, 0.10 }, follow = "divider" },
    -- DW-G13: the detail card, its titled boxes and verdict badges, and the editor's text box. The
    -- header's chips are figure boxes and take the skin's own card.bg and card.border.
    ["dw.cardBg"]     = { default = { 0.08, 0.08, 0.10, 0.9 }, follow = "card.bg" },
    ["dw.cardBorder"] = { default = { 0.24, 0.24, 0.27, 0.85 }, follow = "card.border" },
    -- DW-G15: a tooltip row's label and bullet.
    ["dw.tipLabel"]   = { default = { 0.80, 0.68, 0.36, 1 }, follow = "gtip.title" },     -- C.TONE.mutedGold
    -- FS-DW-FLIP, cause D5: the upgrade glows. Ka0s Default keeps this addon's two hues (owner ruling
    -- D-18), not its `glow.color`; the off-spec glow follows the Warband blue dw.offSpec follows, so
    -- the main spec and the off-spec stay apart in every skin (ruling E6: the hues tell them apart).
    ["dw.glowMain"]    = { default = { TONE.glowMain.r, TONE.glowMain.g, TONE.glowMain.b, 1 }, follow = "glow.color" },
    ["dw.glowOffSpec"] = { default = { TONE.glowOffSpec.r, TONE.glowOffSpec.g, TONE.glowOffSpec.b, 1 },
                           follow = "sem.warband" },
    -- FS-DW-FLIP, cause D6: the tables' text shadow. Ka0s Default keeps the black the tables drew,
    -- where its `hud.shadow` is none; every other skin draws its own, or none where it states none.
    ["dw.tableShadow"] = { default = { 0, 0, 0, 1 }, follow = "hud.shadow" },
}

-- The Ka0s Default library tokens the DEGRADED facade answers, copied from the library and limited
-- to the ones this addon reads. Both arms publish the table, so tests/test_surface_parity.lua can
-- hold each entry to the live library's Ka0s Default value: a copy that drifts goes red there. A
-- surface converted to a token adds the token here in the same change.
NS.SKIN_FALLBACK = {
    ["win.bg"]     = { 0.06, 0.06, 0.08, 0.92 },
    ["win.border"] = { 0, 0, 0, 1 },
    ["win.inner"]  = { 0.24, 0.24, 0.27, 0.85 },
    ["title.text"] = { 1, 0.82, 0, 1 },
    ["divider"]    = { 0.24, 0.24, 0.27, 0.85 },
    -- The detail card's header chips (modules/DetailCard.lua).
    ["card.bg"]     = { 0.1, 0.1, 0.12, 0.85 },
    ["card.border"] = { 0.24, 0.24, 0.27, 0.9 },
    -- The window's own surfaces (DW-02): its text roles, lists, tabs, controls and tooltip lines.
    ["text.body"]        = { 0.9, 0.9, 0.9, 1 },
    ["text.muted"]       = { 0.7, 0.7, 0.72, 1 },
    ["text.heading"]     = { 1, 0.82, 0, 1 },
    ["text.headingAlt"]  = { 0.91, 0.77, 0.42, 1 },
    ["text.accent"]      = { 1, 0.82, 0, 1 },
    ["text.disabled"]    = { 0.5, 0.5, 0.5, 1 },
    ["text.bodyAlt"]     = { 0.86, 0.86, 0.86, 1 },
    ["text.highlight"]   = { 1, 1, 1, 1 },
    ["gtip.title"]       = { 1, 0.82, 0, 1 },
    ["gtip.value"]       = { 1, 1, 1, 1 },
    ["list.header.text"] = { 1, 0.82, 0, 1 },
    ["list.header.bg"]   = { 0, 0, 0, 0.35 },
    ["list.stripe"]      = { 1, 1, 1, 0.08 },
    ["list.box"]         = { 1, 1, 1, 0.06 },
    ["list.boxEdge"]     = { 1, 1, 1, 0.12 },
    ["tab.onLine"]       = { 1, 0.82, 0, 1 },
    ["icon.hot"]         = { 1, 1, 1, 1 },
    ["icon.tint"]        = { 0.7, 0.7, 0.72, 1 },
    ["text.link"]        = { 1, 0.5, 0, 1 },
    ["btn.text"]         = { 1, 1, 1, 1 },
    ["btn.icon"]         = { 0.85, 0.85, 0.85, 1 },
    ["btn.hover"]        = { 1, 0.82, 0, 1 },
    ["input.bg"]         = { 0.1, 0.1, 0.12, 0.9 },
    ["input.border"]     = { 0.24, 0.24, 0.27, 0.9 },
    ["sem.modeTest"]     = { 1, 0.15, 0.15, 1 },
    ["sem.badAlt"]       = { 1, 0.25, 0.25, 1 },
    ["strip.sim"]        = { 0.35, 0.8, 1, 0.12 },
    ["strip.test"]       = { 1, 0.65, 0.15, 0.12 },   -- TS2-1: the no-fold title word's amber
    -- Insights' kept drops (modules/InsightsRows.lua), with the skin's own answering nil.
    ["chart.other"]      = { 0.55, 0.62, 0.72, 1 },
    -- The Edit message box's typed text (modules/DetailCard.lua; the owner's U-19, SD-SK-DW).
    ["input.text"]       = { 0.9, 0.9, 0.9, 1 },
}

--- A color token's components AS A CALL SITE WRITES THEM: r, g, b for an opaque color and r, g, b,
--- a otherwise (the library's own text and vertex rule), so a site that passed three components
--- before it read a token still passes three on Ka0s Default. nil for a token the skin leaves alone.
--- Read through NS.Skin at call time, so it answers the live skin, or the host copy degraded.
function NS.SkinColor(name)
    local r, g, b, a = NS.Skin.Color(name)
    if r == nil then return nil end
    if a == nil or a == 1 then return r, g, b end
    return r, g, b, a
end

--- True while the Scope's Ignore settings panel is applied for this owner (`Skin:GetIgnore`), so
--- a raw frame the settings pages paint themselves (the Situations table's headers, labels and
--- stripes) stays as the client's panel does. False without the library or the member.
function NS.SkinPanelIgnored()
    if not Skin or type(Skin.GetIgnore) ~= "function" then return false end
    return (Skin:GetIgnore(addonName)) == true
end

--- NS.SkinColor for a surface ON THE SETTINGS PANEL: the live skin's color while the panel is
--- skinned, the Ka0s Default value (NS.SKIN_FALLBACK, same arity rule) while it is ignored. A
--- token missing from the host copy answers the skin's, as NS.SkinColor would.
function NS.SkinPanelColor(name)
    local c = NS.SkinPanelIgnored() and NS.SKIN_FALLBACK[name]
    if not c then return NS.SkinColor(name) end
    if c[4] == nil or c[4] == 1 then return c[1], c[2], c[3] end
    return c[1], c[2], c[3], c[4]
end

--- A color token as a "|cffrrggbb" escape, each channel rounded to the nearest byte, so markup a
--- call site wrote as a literal keeps its bytes on Ka0s Default. nil for a token the skin leaves
--- alone.
function NS.SkinEscape(name)
    local r, g, b = NS.Skin.Color(name)
    if r == nil then return nil end
    local function byte(v) return math.floor(v * 255 + 0.5) end
    return ("|cff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

-- The six qualities the skin schema names (q.poor .. q.legendary); every other quality (artifact,
-- heirloom, token) is the client's color under every skin.
local QUALITY_TOKEN = { [0] = "q.poor", "q.common", "q.uncommon", "q.rare", "q.epic", "q.legendary" }

--- An item quality's r, g, b: the skin's q.* token. Ka0s Default's are the client's own colors byte
--- for byte (LibKa0s v1.81.0, SkinDefs minor 16), so the pixel is the one the addon drew before
--- skins (X1); a skin may override them for legibility (skinning-§4: the hue keeps its meaning).
--- A quality outside q.poor .. q.legendary, and the degraded facade (which carries no q.*), draw
--- the client's ITEM_QUALITY_COLORS. nil for a quality the client has no color for and no skin
--- answers, so a caller keeps its own fallback (an item link's own color code).
function NS.QualityColor(q)
    local name = QUALITY_TOKEN[q]
    if name then
        local r, g, b = NS.Skin.Color(name)
        if r ~= nil then return r, g, b end
    end
    local c = ITEM_QUALITY_COLORS and q ~= nil and ITEM_QUALITY_COLORS[q]
    if c then return c.r, c.g, c.b end
    return nil
end

--- Fill the drop tables' tones (core/Constants.lua's C.TONE) from the tokens C.TONE_TOKEN names, IN
--- PLACE: the r, g, b of each entry is its token's in the live skin, so a surface that indexes
--- C.TONE[key] at paint time draws the skin's color, and a table a file took at load stays the one
--- refilled. Run at load (both arms) and first on every OnLooksChanged, so the listeners after it,
--- every surface's repaint, read the new skin's tones. A token the skin leaves alone keeps the last.
function NS.RefillPalette()
    local C = NS.Constants
    if not (C and C.TONE_TOKEN and C.TONE) then return end
    for key, token in pairs(C.TONE_TOKEN) do
        local t = C.TONE[key]
        local r, g, b = NS.Skin.Color(token)
        if t and r ~= nil then t.r, t.g, t.b = r, g, b end
    end
end

-- Surfaces this addon paints itself (a texture, a backdrop or a string colored from a token at build),
-- each with the function that paints it: weak-keyed, so a frame the client collects drops out.
local painted = setmetatable({}, { __mode = "k" })

--- Paint `target` with `paint(target)` now, and again after every skin switch (OnLooksChanged, after
--- the palette is refilled), so a color an addon surface took at build follows the skin with no walk
--- of its own. The library's primitives record and replay themselves; this is the same for the host's
--- own calls (`tex:SetColorTexture(NS.SkinColor("list.stripe"))`). A second call on one target
--- replaces its paint. Answers `target`.
function NS.SkinPaint(target, paint)
    if type(target) ~= "table" or type(paint) ~= "function" then return target end
    painted[target] = paint
    paint(target)
    return target
end

--- Re-run every recorded host paint: the OnLooksChanged listener (live arm), and a suite's handle.
function NS.SkinRepaint()
    for target, paint in pairs(painted) do paint(target) end
end

--- The skin's monospace face as a font path: its `font.mono` key through LibSharedMedia (or the
--- shipped face of that name), else core/Constants.lua's FONT_MONO, which is that same face (Ka0s
--- Default's "JetBrains Mono") or the client's own when the library is absent. Every Ka0s skin's
--- `font.mono` carries the verdict glyphs ▲ ≈ ▼.
function NS.SkinMonoFont()
    local key = NS.Skin.Token("font.mono")
    local path
    if type(key) == "string" and key ~= "" then
        local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
        path = (LSM and LSM:Fetch("font", key, true)) or (NS.MediaFont and NS.MediaFont(key))
    end
    return path or NS.Constants.FONT_MONO
end

--- A glyph string in the skin's monospace face at `size` points, kept on a skin switch (NS.SkinPaint).
--- @param fs table a FontString
--- @param size number
function NS.SkinMono(fs, size)
    return NS.SkinPaint(fs, function(f) f:SetFont(NS.SkinMonoFont(), size, "") end)
end

-- ── a surface drawn larger (the upgrade toast, DW-05) ────────────────────────────────────────

--- The pixel height of each font object a scaled surface draws at a multiple of, as enUS defines
--- them. NS.ScaledFont scales the client object's own height when it reads one; this table is the
--- fallback (the harness, no CreateFont) and the list of faces that are scaled at all.
NS.FONT_SIZE = {
    GameFontNormalSmall    = 10,
    GameFontHighlight      = 12,
    GameFontHighlightSmall = 10,
}

-- The scaled copies, by "<font>@<scale>": the copy's global name, or false where the client has no
-- CreateFont or `font` has no NS.FONT_SIZE height (the string then carries the size itself).
local scaledFonts = {}

--- A named copy of the font object `font` at `scale` times its height (the client object's own,
--- else NS.FONT_SIZE's), made once; nil
--- when there is none. Named, so the skin's Ignore fonts puts a string back on THIS object, at the
--- scaled size, rather than on the stock one (LibKa0s-Skin-1.0 hands back a named font object).
--- @param font string a font object's global name
--- @param scale number
--- @return string|nil
function NS.ScaledFont(font, scale)
    local key = font .. "@" .. scale
    if scaledFonts[key] == nil then
        scaledFonts[key] = false
        local size = NS.FONT_SIZE[font]
        if size and type(CreateFont) == "function" then
            local name = ("%s_%s_%d"):format(addonName, font, math.floor(scale * 100 + 0.5))
            local obj = CreateFont(name)
            if type(obj) == "table" then
                local base = rawget(_G, font)
                local path, flags
                if type(base) == "table" and base.GetFont then
                    if obj.CopyFontObject then obj:CopyFontObject(base) end
                    local p, h, f = base:GetFont()
                    path, flags = p, f
                    -- The client's own height (a locale's font files may set another one).
                    if type(h) == "number" and h > 0 then size = h end
                end
                obj:SetFont(path or STANDARD_TEXT_FONT, size * scale, flags or "")
                scaledFonts[key] = name
            end
        end
    end
    return scaledFonts[key] or nil
end

--- A FontString on `parent` in `font` at `scale` times its height: on NS.ScaledFont's copy, else
--- (no CreateFont) on `font` with the scaled size set on the string. The skin's NS.Skin.Font reads
--- the size off the string, so its face keeps the scale. A nil or 1 scale is the plain FontString.
--- @param parent table
--- @param layer string
--- @param font string a font object's global name
--- @param scale number|nil
--- @return table
function NS.ScaledFontString(parent, layer, font, scale)
    if not scale or scale == 1 then return parent:CreateFontString(nil, layer, font) end
    local obj = NS.ScaledFont(font, scale)
    local fs = parent:CreateFontString(nil, layer, obj or font)
    local size = NS.FONT_SIZE[font]
    if not obj and size then
        local path, _, flags = fs:GetFont()
        fs:SetFont(path or STANDARD_TEXT_FONT, size * scale, flags or "")
    end
    return fs
end

-- The Font outline modes (LibKa0s-Skin-1.0 minor 9's OUTLINE_MODES), with the Skin tab's words.
NS.SKIN_OUTLINE_OPTIONS = {
    { value = "all", text = NS.L["All text"] },
    { value = "hud", text = NS.L["HUD text only"] },
    { value = "off", text = NS.L["Off"] },
}

NS.SKIN_SOURCE_OPTIONS = {
    { value = "ka0s", text = NS.L["Ka0s skins"] },
    { value = "eui",  text = NS.L["EllesmereUI"] },
}

-- The skin row's values: every registered skin, Ka0s Default first. Without the library the one
-- skin the degraded facade can draw.
NS.SKIN_OPTIONS = {}
if Skin and type(Skin.Skins) == "function" then
    for _, def in ipairs(Skin:Skins()) do
        NS.SKIN_OPTIONS[#NS.SKIN_OPTIONS + 1] = { value = def.key, text = def.label or def.key }
    end
end
if #NS.SKIN_OPTIONS == 0 then NS.SKIN_OPTIONS[1] = { value = DEFAULT, text = "Ka0s Default" } end

--- The schema's read, nil-safely: nil until AceDB has built the profile store.
local function stored(path)
    local S = NS.SchemaRuntime
    if not (NS.db and S and S.Get) then return nil end
    return S.Get(path)
end

--- The stored pair, lazily and nil-safely: the client's default skin until the profile store exists.
function NS.SkinChoice()
    return stored(SOURCE_PATH) or SOURCE_DEFAULT, stored(SKIN_PATH) or DEFAULT
end

--- A stored override as the profile keeps it: the LSM key, or "" for the skin's own (false, nil, "").
local function storedKey(v)
    if type(v) == "string" and v ~= "" then return v end
    return ""
end

--- The write seam: every half through NS.SchemaRuntime.Set (validate, store, the [Set] line,
--- onChange). `media` is `{ font = key|false, texture = key|false }`: the Skin tab's Font and
--- texture pick and another addon's copy both hand it here, after Skin:SetOverride moved the applied
--- pair, so each row's onChange re-applies its own half as a no-op.
function NS.WriteSkinChoice(source, skin, ignore, media)
    local S = NS.SchemaRuntime
    if not (NS.db and S and S.Set) then return end
    if source ~= nil then S.Set(SOURCE_PATH, source) end
    if skin ~= nil then S.Set(SKIN_PATH, skin) end
    if type(ignore) == "table" then
        S.Set(PANEL_PATH, ignore.panel == true)
        S.Set(FONTS_PATH, ignore.fonts == true)
    end
    if type(media) == "table" then
        S.Set(FONT_PATH, storedKey(media.font))
        S.Set(TEXTURE_PATH, storedKey(media.texture))
        if media.outline ~= nil then S.Set(OUTLINE_PATH, media.outline) end
    end
end

--- The stored Font outline, nil-safely: "hud" until the profile store exists.
function NS.SkinOutline()
    local v = stored(OUTLINE_PATH)
    return type(v) == "string" and v or OUTLINE_DEFAULT
end

--- The stored overrides, nil-safely: each an LSM key, or false for the skin's own; false, false
--- until the profile store exists.
function NS.SkinOverride()
    local font, texture = storedKey(stored(FONT_PATH)), storedKey(stored(TEXTURE_PATH))
    return font ~= "" and font or false, texture ~= "" and texture or false
end

--- The stored exceptions, nil-safely: the defaults' (the settings panel left the client's, the
--- fonts skinned) until the profile store exists.
local function storedIgnore()
    if not NS.db then return true, false end
    return stored(PANEL_PATH) == true, stored(FONTS_PATH) == true
end

-- ── the first-run skin picker (LibKa0s OptionsSkinPicker 1, LibKa0s#64; the rollout's O3) ───
--
-- WHEN. Once a session, LOGIN_DELAY seconds after OnEnable (off the login spike), on a fuse
-- NS.ArmSkinPicker lights and the stand-down puts out; a session that started stood down lights it
-- at the stand-up instead. And again after every profile event (core/DropWatcher.lua's
-- reloadProfile), because a new, copied or reset profile carries its own `skin.pickerSeen`. Never
-- while the addon stands down (either hold: `disabled` or the perf capture), and never in combat: a
-- start in combat is held for core/DropWatcher.lua's PLAYER_REGEN_ENABLED edge (DW.OnCombatEnd, a
-- feature event, so it too is down while stood down), one start at most. The window's own
-- auto-open in an instance is not a trigger.
--
-- SEEN. The library calls `onClose` once per showing, by any route the player takes (Apply, its
-- close control, the gear, Escape), and once for a picker still queued behind another Ka0s addon's
-- when that addon's "Apply to all Ka0s addons" dismisses it unshown; that is the one write of
-- `skin.pickerSeen`, through NS.SchemaRuntime.Set. A close this addon makes itself
-- (NS.HideSkinPicker: the stand-down, a profile event) is not the player's and writes nothing.
--
-- PREVIEW. A pick only previews (the Skin major moves and the addon repaints); `set`
-- (NS.WriteSkinChoice) runs only on Apply, the gear or Apply to all. The close control and Escape
-- put back the stored choice as `get` reads it at the close, so the host re-applies nothing. A
-- profile event takes the picker down FIRST, before the new profile's skin is applied, so the new
-- profile's whole pair is what stays worn. The preview is test mode (spec.preview, below): the
-- picker shown with the window hidden turns it on, the eye toggles it, and every close (Apply, the
-- close control, Escape, the gear, NS.HideSkinPicker) puts it back as it was at open; the library
-- raises its DIALOG window after each, so the HIGH window cannot cover it.
--
-- QUEUED. One picker is up at a time across every Ka0s addon: while another addon's is up,
-- O.SkinPicker queues this one and answers nil, "queued", which NS.MaybeShowSkinPicker passes
-- through; it shows when the other closes.

local PICKER_PATH = "skin.pickerSeen"
local LOGIN_DELAY = 2
local pickerHeld = false   -- a start made in combat waits for the PLAYER_REGEN_ENABLED edge
local noticeHeld = false   -- so does a skin notice O.SkinNotice refused in combat (no timer)
local pickerFuse           -- the login fuse while it is lit
local pickerLoginDone = false
local quietClose = false   -- true while NS.HideSkinPicker takes the picker down

-- The Options instance (settings/OptionsSetup.lua), read at call time: it is built after this file.
local function options()
    local S = NS.addon and NS.addon.Settings
    return S and S.Helpers
end

--- The picker's preview (LibKa0s OptionsSkinPicker 11, spec.preview; the owner's rule, round 6):
--- test mode, through NS.SetTestMode, the one seam /dw test, the launcher and the Master controls
--- checkbox share, so all of them stay in step and its refusals (stood down, combat, a running
--- simulation) print their own line and move nothing. The library enters it when the picker shows
--- with the window hidden and test mode off, the eye toggles it, and every close puts back what
--- the picker and its eye moved; test mode's end closes the window only when its start opened it
--- (modules/Window.lua openedByTestMode), so the window comes back as it was too.
local PREVIEW = {
    mode = "test",
    isActive = function() return NS.State ~= nil and NS.State.testMode == true end,
    isShown = function() return NS.IsWindowShown ~= nil and NS.IsWindowShown() end,
    enter = function() if NS.SetTestMode then NS.SetTestMode(true) end end,
    exit = function() if NS.SetTestMode then NS.SetTestMode(false) end end,
}

--- The player's close: the picker seen, and nothing else (the library's put-back wears the stored
--- choice already).
local function pickerClosed()
    if quietClose then return end
    local S = NS.SchemaRuntime
    if not (NS.db and S and S.Set) then return end
    S.Set(PICKER_PATH, true)
end

--- The spec NS.MaybeShowSkinPicker hands O.SkinPicker: this owner, its read and write seams, the
--- page key settings/Panel.lua registered and its Skin tab's key (the gear's default opens them),
--- the preview (the eye) and the close.
function NS.SkinPickerSpec()
    return {
        owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice,
        page = "general", tab = "Appearance",
        preview = PREVIEW, onClose = pickerClosed,
    }
end

--- True while this profile has not closed the picker and the addon stands up.
local function pickerDue()
    if not NS.db then return false end
    if NS.IsStoodDown and NS.IsStoodDown() then return false end
    return stored(PICKER_PATH) == false
end

-- The picker down, unmarked, with a start held for combat. A queued picker leaves the queue.
local function dropPicker()
    pickerHeld = false
    local O = options()
    if not (O and type(O.HideSkinPicker) == "function") then return end
    quietClose = true
    local ok, err = NS.Rethrowable(O.HideSkinPicker)
    quietClose = false
    if not ok then error(err, 0) end
end

--- Take the picker down, unmarked, with any start or notice held for combat: the stand-down and a
--- profile event. A queued picker leaves the queue.
function NS.HideSkinPicker()
    noticeHeld = false
    dropPicker()
end

--- Show the picker when this profile has not seen it: answers O.SkinPicker's frame, or nil,
--- "queued" while another Ka0s addon's picker is up (it shows when that one closes), or nil. A
--- profile that has seen it takes a shown picker down; a start in combat is held for its end.
function NS.MaybeShowSkinPicker()
    local O = options()
    if not (O and type(O.SkinPicker) == "function") then return nil end
    if not pickerDue() then
        -- A seen profile's picker goes down; a notice held a moment ago by the same ask stays held.
        dropPicker()
        return nil
    end
    if NS.Compat and NS.Compat.InCombatLockdown() then
        if not pickerHeld then NS.Debug("Skin", "picker held: in combat") end   -- once per hold
        pickerHeld = true
        return nil
    end
    pickerHeld = false
    return O.SkinPicker(NS.SkinPickerSpec())
end

-- ── the one-time skin notice (LibKa0s OptionsSkinPicker minor 9, SG-L3) ────────────────────────
-- A release that wants every account to learn skins exist raises lib.SKIN_NOTICE_VERSION. The first
-- addon to ask in a session claims the notice and shows the picker; every other addon records the
-- version and stays quiet. The record is `db.global.skinNotice`, a number: account-wide, so a profile
-- switch never shows it twice. In combat nothing is claimed; noticeHeld waits for the
-- PLAYER_REGEN_ENABLED edge (NS.SkinPickerCombatEnd, a feature event), which asks again. No timer:
-- the stand-down (NS.HideSkinPicker) drops the hold, so a disabled addon has nothing armed
-- (slash-commands-§7, the library's O.SkinNotice contract).

local function noticeGlobal()
    local d = NS.db or (NS.addon and NS.addon.db)
    return d and d.global or nil
end

local noticeStore = {
    get = function() local g = noticeGlobal(); return g and g.skinNotice or nil end,
    set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,
}

function NS.MaybeShowSkinNotice()
    local O = options()
    if not (O and type(O.SkinNotice) == "function" and noticeGlobal()) then return nil, "unavailable" end
    if NS.IsStoodDown and NS.IsStoodDown() then
        -- A stood-down addon shows nothing, but a seen record still silences the rest (SG-L3).
        noticeHeld = false
        O.SkinNotice(nil, noticeStore, true)
        return nil, "standdown"
    end
    local spec = NS.SkinPickerSpec()
    local frame, why = O.SkinNotice(spec, noticeStore)
    local hold = why == "combat"
    if hold and not noticeHeld then NS.Debug("Skin", "notice held: in combat") end   -- once per hold
    noticeHeld = hold
    return frame, why
end

local pickerFirstRun = NS.MaybeShowSkinPicker
function NS.MaybeShowSkinPicker()
    local frame, why = NS.MaybeShowSkinNotice()
    if frame or why == "queued" then return frame, why end
    return pickerFirstRun()
end

--- The reserved `/dw skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker minor 3, ruling D-16):
--- O.SkinVerb with the spec the first-run start builds, so it shows the picker a new profile shows
--- whatever skin.pickerSeen says. The library prints its own lines (combat on every call, queued,
--- unavailable); without LibKa0s the stub answers nil, "absent" and this prints the library-absent
--- line. The dispatcher refuses the verb while the addon is disabled. Answers the picker's frame, or
--- nil and the reason.
function NS.RunSkinVerb()
    local O = options()
    local win, why
    if O and type(O.SkinVerb) == "function" then win, why = O.SkinVerb(NS.SkinPickerSpec()) end
    if win == nil and (why == nil or why == "absent") then
        why = "absent"
        if NS.Print then
            NS.Print(NS.L["%s is unavailable: the LibKa0s library did not load."]:format(NS.SLASH .. " skin"))
        end
    end
    return win, why
end

--- The PLAYER_REGEN_ENABLED edge (DW.OnCombatEnd): a start or a notice held through combat asks
--- again now (the notice first, then the picker).
function NS.SkinPickerCombatEnd()
    if not (pickerHeld or noticeHeld) then return nil end
    pickerHeld, noticeHeld = false, false
    return NS.MaybeShowSkinPicker()
end

--- Light (`on`) or put out the session's login fuse. Lit at OnEnable and at the stand-up, once
--- a session: a fuse that already burned is not lit again. Put out at the stand-down.
function NS.ArmSkinPicker(on)
    if pickerFuse then pickerFuse:Cancel(); pickerFuse = nil end
    if not on or pickerLoginDone or not (C_Timer and C_Timer.NewTimer) then return end
    pickerFuse = C_Timer.NewTimer(LOGIN_DELAY, function()
        pickerFuse = nil
        pickerLoginDone = true
        NS.MaybeShowSkinPicker()
    end)
end

-- AceGUI keeps ONE callback per event name (options-ui-§19). Without the library's chain there is
-- no skin restore to share the release with, so the host's work takes the callback, as it did
-- before the skin engine.
local function releaseByCallback(widget, fn)
    if type(widget) ~= "table" or type(fn) ~= "function" or type(widget.SetCallback) ~= "function" then
        return nil
    end
    widget:SetCallback("OnRelease", function(w) fn(w) end)
    return fn
end

-- ── the degraded arm ─────────────────────────────────────────────────────────────────────────

if not Skin then
    local function color(name)
        local c = NS.SKIN_FALLBACK[name] or (NS.SKIN_TOKENS[name] and NS.SKIN_TOKENS[name].default)
        if c then return c[1], c[2], c[3], c[4] or 1 end
    end
    local function noop() end
    local S = { owner = addonName, apiVersion = 3, FROM_SKIN = "@skin" }
    -- Every vocabulary name answers, and a primitive with no host meaning is a no-op that never
    -- raises. The list is LibKa0s-Skin-1.0's VOCAB; tests/test_surface_parity.lua holds this table
    -- to the live facade key for key.
    for _, name in ipairs({
        "Shell", "Panel", "Inset", "FadeRegions", "FadeNineSlice", "Button", "WhiteButtonLabel",
        "StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection",
        "CloseButton", "PageButton", "SquareIcon", "SortHeaderBar", "Font", "White", "ApplyBarFill",
        "GetAccentColor", "GetPanelColor", "GetFont",
        "TitleBar", "Divider", "Footer", "Card", "Slider", "NavItem", "Drawer", "ListRow", "MenuFrame",
        "Tooltip", "Strip", "Cover", "Text", "ChartStyle", "BarStyle", "IconBorder", "GlowColor",
        "BarTexture", "FontFlags", "HudFontSize", "Mark",
        -- LibKa0s v1.85.0: nil is each getter's degraded answer, so the stored value draws, and
        -- BarGloss draws nothing: no skin, no gloss.
        "HudTextColor", "HudLabelColor", "BarFillColor", "HudShadow", "BarGloss", "HoverArt",
        -- R5-L3: with no library there is no band, so Band answers nil and Header places nothing;
        -- the header children keep the anchors their builders gave them.
        "Band", "Header",
    }) do S[name] = noop end

    S.Token = function(name)
        return NS.SKIN_FALLBACK[name] or (NS.SKIN_TOKENS[name] and NS.SKIN_TOKENS[name].default)
    end
    S.Color = color
    -- LibKa0s v1.129.0 (Skin minor 19, LIB-TC-35): `text` in the token's Ka0s Default color as an
    -- inline escape, each channel clamped and rounded as the library's Escape does; tostring(text)
    -- alone for a token with no color. Nothing in this addon calls it; the parity case holds the
    -- facade to the live one key for key.
    S.Escape = function(token, text)
        local r, g, b = color(token)
        if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return tostring(text) end
        local function byte(v) return math.floor(math.min(math.max(v, 0), 1) * 255 + 0.5) end
        return ("|cff%02x%02x%02x%s|r"):format(byte(r), byte(g), byte(b), tostring(text))
    end
    -- A text role (or a color token's name) as its Ka0s Default color, the face left the template's:
    -- the strings the window colors once at build keep today's colors without the library.
    local ROLE = { body = "text.body", muted = "text.muted", heading = "text.heading",
        headingAlt = "text.headingAlt", accent = "text.accent", disabled = "text.disabled", title = "title.text" }
    S.Text = function(fs, role)
        local r, g, b = color(ROLE[role] or role)
        if r ~= nil and type(fs) == "table" and fs.SetTextColor then fs:SetTextColor(r, g, b) end
    end
    -- The filter bar's flat box (modules/CompactChrome.lua): 1px WHITE8X8 in the input colors.
    S.Inset = function(f)
        if type(f) ~= "table" or not f.SetBackdrop then return end
        local white = "Interface\\Buttons\\WHITE8X8"
        f:SetBackdrop({ bgFile = white, edgeFile = white, edgeSize = 1,
                        insets = { left = 1, right = 1, top = 1, bottom = 1 } })
        f:SetBackdropColor(color("input.bg"))
        f:SetBackdropBorderColor(color("input.border"))
    end
    S.Resolve = function(kind, value, fromSkin)
        if fromSkin or value == S.FROM_SKIN then return S.Token(kind) end
        return value
    end
    S.OnLooksChanged = function(fn) return fn end   -- the skin never changes without the library
    S.IsEnabled = function() return false end
    S.GetStyle = function() return "ka0s:" .. DEFAULT end

    -- The window edge is core/CoreSetup.lua's, which degrades to nothing without the library.
    S.Shell = function(frame) if NS.ApplySkin then NS.ApplySkin(frame) end end
    S.GetPanelColor = function() return color("win.bg") end
    S.GetFont = function() return STANDARD_TEXT_FONT end
    S.ChartStyle = function() return {} end
    S.BarStyle = function() return {} end
    -- LibKa0s v1.82.0 (SkinPaintExtras minor 7): never nil, which SetFont would read as no flags or
    -- refuse as a height. A picked flag as stored; From skin answers the default Font outline, HUD
    -- text only (LibKa0s v1.83.0, D-10), so "" for window text and "OUTLINE" for the HUD; a positive
    -- size as stored, else 12.
    S.FontFlags = function(v, where)
        if type(v) == "string" and v ~= S.FROM_SKIN then return v end
        return where == "window" and "" or "OUTLINE"
    end
    S.HudFontSize = function(size)
        local n = tonumber(size)
        return (n and n > 0) and n or 12
    end
    -- The re-cut v1.85.0: the stored three as they came, or a host would lose its stored border. This
    -- addon draws no bar border; the facade answers it because parity holds every member.
    S.BarBorder = function(style, show, size) return style, show, size end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 9): a string a caller concatenates, so never nil. The
    -- same markup in the art's own color, there being no tint to read.
    S.MarkText = function(path, size)
        size = size or 14
        return ("|T%s:%d:%d|t"):format(path, size, size)
    end
    -- The re-cut v1.85.0 (SkinPaintExtras minor 14): the one member that must draw, or a string has
    -- no face. Flags pass S.FontFlags, so "@skin" never reaches SetFont; both shadow arms are
    -- written, so turning the row off clears it. A stored shadow does not draw here on a 12.0.7
    -- client, which draws only a font object's, and that is accepted (Options doc, Moving to, 7).
    S.HudFont = function(fs, opts)
        opts = type(opts) == "table" and opts or {}
        local face = opts.face
        if type(face) ~= "string" or face == "" then face = STANDARD_TEXT_FONT end
        if type(face) ~= "string" then return nil end
        fs:SetFont(face, S.HudFontSize(opts.size), S.FontFlags(opts.flags))
        local on = opts.shadow and true or false
        fs:SetShadowColor(0, 0, 0, on and 1 or 0)
        fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
    end

    NS.Skin = S
    function NS.ApplySkinChoice() return false, false end
    function NS.ApplySkinIgnore() return false, false end
    function NS.ApplySkinOverride() return false end
    function NS.ApplySkinOutline() return false end
    -- Nothing to paint an AceGUI row with: stock AceGUI, as the client draws it.
    function NS.SkinPaintAce() return false end
    function NS.SkinPaintAceTree() return 0 end
    NS.SkinOnRelease = releaseByCallback
    NS.RefillPalette()
    return
end

-- ── the live seam ────────────────────────────────────────────────────────────────────────────

NS.Skin = Skin:For(addonName)
Skin:RegisterOwner(addonName, {
    label  = NS.BRAND,
    get    = NS.SkinChoice,
    set    = NS.WriteSkinChoice,
    tokens = NS.SKIN_TOKENS,
})
-- The palette first: every surface's OnLooksChanged listener registers after this file loads, so
-- each reads the refilled tones (the library fires listeners in registration order).
NS.RefillPalette()
NS.Skin.OnLooksChanged(function()
    NS.RefillPalette()
    NS.SkinRepaint()
end)

-- The one line a reload request earns on the path that has no popup of its own (a profile event
-- or a bare `/dw set` leaving an EllesmereUI that painted this session). The Skin tab raises the
-- library's popup for its own picks.
local RELOAD_LINE = NS.L["Reload your interface (/reload) to finish changing the skin."]

-- The AceGUI rows (SkinAce.lua). Each guards on the member, so a copy whose SkinAce secondary did
-- not attach paints nothing.
function NS.SkinPaintAce(widget)
    if type(Skin.PaintAce) ~= "function" then return false end
    return Skin:PaintAce(addonName, widget)
end

function NS.SkinPaintAceTree(container)
    if type(Skin.PaintAceTree) ~= "function" then return 0 end
    return Skin:PaintAceTree(addonName, container)
end

function NS.SkinOnRelease(widget, fn)
    if type(Skin.OnRelease) ~= "function" then return releaseByCallback(widget, fn) end
    return Skin:OnRelease(widget, fn)
end

function NS.ApplySkinIgnore(panel, fonts)
    if type(Skin.SetIgnore) ~= "function" then return false, false end
    if panel == nil and fonts == nil then panel, fonts = storedIgnore() end
    local changed, reload = Skin:SetIgnore(addonName, panel, fonts)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    return changed, reload
end

--- No argument applies the stored overrides; a nil half keeps that half, false or "" clears it
--- (the skin's own). A copy without SetOverride moves nothing.
function NS.ApplySkinOverride(font, texture)
    if type(Skin.SetOverride) ~= "function" then return false end
    if font == nil and texture == nil then font, texture = NS.SkinOverride() end
    return Skin:SetOverride(addonName, font, texture)
end

--- The applied Font outline: Skin:SetOutline, live. No argument applies the stored mode; the library
--- reads an unknown mode as "hud". A copy without SetOutline (before Skin minor 9) moves nothing.
function NS.ApplySkinOutline(mode)
    if type(Skin.SetOutline) ~= "function" then return false end
    if mode == nil then mode = NS.SkinOutline() end
    return Skin:SetOutline(addonName, mode)
end

--- No argument applies the stored pair AND the stored exceptions, overrides and outline (DW:OnInitialize,
--- the profile events); a nil half keeps that half and leaves the rest alone (each Skin tab row).
function NS.ApplySkinChoice(source, skin)
    local whole = source == nil and skin == nil
    if whole then source, skin = NS.SkinChoice() end
    local changed, reload = Skin:SetChoice(addonName, source, skin)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    if whole then
        NS.ApplySkinIgnore()
        NS.ApplySkinOverride()
        NS.ApplySkinOutline()
    end
    return changed, reload
end
