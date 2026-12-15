local addonName, NS = ...
-- core/WidgetsSetup.lua — NS.MakeDropdown / NS.ContextMenu / NS.CloseMenu / NS.MakeTestStrip /
-- NS.MakeSearchBox from LibKa0s-Widgets-1.0: the window's flat dropdowns (the filter bar's View,
-- Quality and Content, the tab's Sort), the shared menu opened on a host's rows (the compact Filters ▾
-- cascade, Widgets minor 23's `submenu` rows; the History row menu at the pointer, V89A-DWH), its mode strips (LibKa0s#48: the amber test-mode strip and, from Widgets minor 14,
-- the cyan simulation flavor) and the filter bar's search box (LibKa0s#52).
--
-- A seam, nothing else (library-stack-§7): one file leases the major, so the art the dropdown
-- draws is resolved once, here. The library is vendored and cannot know which folder it was copied
-- into, so the chevron and the tick arrive as resolved paths from the addon's own media seam
-- (core/MediaSetup.lua); NS.Icon answering nil is a real answer, and the library falls back to the
-- Blizzard chevron and tick. No option this addon builds carries a glyph, so no glyph face is
-- passed.
--
-- THE POPUP IS A PROCESS-WIDE SINGLETON parented to UIParent, so hiding the window does not reach
-- it. Every non-click close path the window has calls NS.CloseMenu(): its OnHide (also the Escape
-- path through UISpecialFrames), and the minimize, which hides the bar the menu dropped from.
--
-- DEGRADED (the library absent): NS.MakeDropdown answers nil and the window draws no dropdown at
-- all rather than a dead control that opens no menu. NS.ContextMenu answers nil (the compact Filters ▾
-- lists the dropdowns, so with none it is not shown either; the History row menu falls back to the
-- client's MenuUtil menu, core/Compat.lua's ContextMenu). NS.MakeSearchBox answers nil the same way: the
-- bar draws no search box and filters nothing by text (no hand-built fallback, which would be a
-- private copy of the library's box). NS.CloseMenu is a no-op, because there is no menu that could
-- be open. NS.MakeTestStrip answers nil and the window draws no strip and reserves no room for one;
-- the TEST MODE / SIM word in the title bar then marks the mode. The title words mark a mode
-- only where there is no strip, or while the window is minimized (the strip goes with the body).
--
-- THE SKIN OWNER (skinning-§1: every library factory that takes an owner is given one). Each
-- factory below names this addon's folder as the widget's skin `owner` (LibKa0s-Widgets-1.0 minor
-- 16): the library paints the dropdown and the menu it drops, the search box and the mode strips
-- for the owner core/SkinSetup.lua registered, so they wear the player's skin and follow a switch.
-- On Ka0s Default each is the widget it always was; without the Skin major the field is ignored.
--
-- THE FADE (LibKa0s#98, WidgetsFade minor 1): every window and HUD display this addon builds shows
-- and hides through NS.FadeShow / NS.FadeHide, which fade it in to its resting alpha and out before
-- the real Hide, for this addon's config (General › Window, `general.fade`, `general.fadeIn`,
-- `general.fadeOut`, registered below and read at every fade). NS.FadeShown is the LOGICAL state (false
-- from the start of a fade-out), which every toggle reads. Without the library each is the plain Show,
-- Hide or IsShown.

local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

--- One flat-skin dropdown, or nil when the library is absent. Nil is a real answer: the caller
--- draws no control.
--- @param parent table the frame to parent it to
--- @param width number the collapsed button's width
--- @return table|nil
function NS.MakeDropdown(parent, width)
    if not W then return nil end
    return W.Dropdown(parent, width, {
        chevron = NS.Icon("chevron-down"),
        check   = NS.Icon("confirm"),
        owner   = addonName,
    })
end

--- The flat filter-bar search box (the library's W.SearchBox: the dropdown's fill and line, the hint
--- while empty, the gold line while focused, Escape and Enter let go of the keys), or nil when the
--- library is absent. The caller extends it with HookScript, never SetScript. No icon is passed:
--- this addon declares no search mark.
--- @param parent table the frame to parent it to
--- @param width number|nil the box's width
--- @param opts table|nil { hint, onChange } (W.SearchBox's opts)
--- @return table|nil
function NS.MakeSearchBox(parent, width, opts)
    if not W then return nil end
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    o.owner = addonName
    return W.SearchBox(parent, width, o)
end

--- A window's title-bar marks (the library's W.HeaderButtons, WidgetsHeader minor 1, LibKa0s#86;
--- standalone-windows, *Title-bar controls*): right-aligned, left to right `spec.extras` · settings ·
--- close, 18 px and 6 px apart (a companion, `spec.companion` true, carries no settings mark: WidgetsHeader
--- minor 2, FB-DW-01). The `owner` is this addon's folder, which is the launcher's `name`
--- (core/LauncherSetup.lua), so the settings mark opens the opener the launcher registered; the close
--- goes through the one wrapper, NS.MakeCloseButton (standalone-windows' close-button rule). Nil when
--- the library is absent: NS.WindowTitleBar.Marks then lays the host's marks on the same pitch.
--- @param bar table the frame the marks are parented and anchored to
--- @param spec table W.HeaderButtons' spec; `owner` and `makeClose` are always this addon's
--- @return table|nil HeaderButtons' answer { close, settings, extras, order, offsets, right, optOut }
function NS.HeaderButtons(bar, spec)
    if not W or type(W.HeaderButtons) ~= "function" then return nil end
    local s = {}
    for k, v in pairs(spec or {}) do s[k] = v end
    s.owner, s.makeClose = addonName, NS.MakeCloseButton
    -- The settings mark's tooltip is this addon's string (localization-§1), not HEADER_STRINGS'. Its
    -- fallback glyph stays the library's: a symbol, not a word.
    s.settingsTip = s.settingsTip or NS.L["Open settings"]
    return W.HeaderButtons(bar, s)
end

--- A window's fold to its header and back (the library's W.Fold, WidgetsHeader minor 5, LibKa0s#137;
--- standalone-windows v2.132.0, *The minimize mark*): `spec` is W.Fold's (body, grip, gripShown, get,
--- set, resize, onFold). Nil when the library, or a Widgets without Fold, is absent: the window then
--- lays its minimize by hand (modules/Window.lua).
--- @param frame table the window
--- @param spec table W.Fold's spec
--- @return table|nil the fold: IsFolded, Apply, Set, Toggle
function NS.Fold(frame, spec)
    if not W or type(W.Fold) ~= "function" then return nil end
    return W.Fold(frame, spec)
end

--- Whether the dropdown seam can build anything at all.
--- @return boolean
function NS.HasWidgets()
    return W ~= nil
end

--- A mode strip (the library's W.TestStrip, born hidden): the amber test-mode flavor, or the cyan
--- simulation flavor for kind "sim". Nil when the library is absent. `dock` is the strip's docking
--- (Widgets minor 27, preview-mode's *Where the strip sits*): `{ titleBar, window, onOffset }` puts
--- it directly under that title bar, full width, and the library places it again on every show,
--- hide and resize; the host moves its body by `strip:BodyOffset()` and never anchors the strip.
--- `{ target, gap }` instead docks it on a HUD display's top edge, outside it (`dock = "hud"`): it
--- takes no mouse, so it has no tooltip and no menu, and it flips under the display's bottom edge
--- while the top would leave the screen.
--- The caller tips it and shows it. Its art is host-passed: the catalog's info mark, resolved here.
--- The title bar's mode word stands in for it only where it is nil, or while minimized.
--- @param parent table the frame to parent it to
--- @param text string the localized line it says
--- @param kind string|nil "sim" for the simulation flavor; anything else is the test flavor
--- @param dock table|nil { titleBar, window, onOffset } (dock = "title") or { target, gap } (dock = "hud")
--- @return table|nil
function NS.MakeTestStrip(parent, text, kind, dock)
    if not W then return nil end
    -- sim / onEnd (LibKa0s Widgets minor 21, SF-F1): the strip's right-click menu ends the mode.
    local isSim = kind == "sim"
    local opts = { text = text, icon = NS.Icon("info"), kind = kind, owner = addonName,
        sim = isSim and NS.Sim or nil,
        onEnd = (not isSim) and function() NS.SetTestMode(false) end or nil }
    if type(dock) == "table" and dock.target then
        opts.dock, opts.target, opts.gap = "hud", dock.target, dock.gap
    elseif type(dock) == "table" then
        opts.dock, opts.titleBar, opts.window, opts.onOffset = "title", dock.titleBar, dock.window, dock.onOffset
    end
    return W.TestStrip(parent, opts)
end

--- The mode strip's height (W.TEST_STRIP.HEIGHT), read where the library publishes it; 0 with no
--- library, which draws no strip.
--- @return number
function NS.TestStripHeight()
    return W and W.TEST_STRIP and W.TEST_STRIP.HEIGHT or 0
end

--- A window footer (the library's W.Footer, Widgets minor 27; standalone-windows' *The footer*): no
--- fill, a hairline in the skin's `divider` along its top, `FOOTER.HEIGHT` tall across `parent`'s
--- bottom edge, born shown, painted for this addon's skin owner. Nil when the library is absent.
--- @param parent table the frame whose bottom edge it spans
--- @param opts table|nil W.Footer's opts; `owner` is always this addon
--- @return table|nil
function NS.MakeFooter(parent, opts)
    if not W or type(W.Footer) ~= "function" then return nil end
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    o.owner = addonName
    return W.Footer(parent, o)
end

-- What a footer measures with no library: the published figures at Widgets minor 27, so a degraded
-- window lays its rows out the same (it draws no hairline and no grip).
local FOOTER_FALLBACK = { HEIGHT = 24, PAD = 8, GRIP = 22, MARK = 16, MARK_ART = 12, MARK_GAP = 4 }

-- One bare mark: a Button FOOTER.MARK square with its art centered, pressing `spec.onClick`.
local function bareMark(foot, spec)
    local F = FOOTER_FALLBACK
    local b = CreateFrame("Button", nil, foot)
    b:SetSize(F.MARK, F.MARK)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(F.MARK_ART, F.MARK_ART)
    b.icon:SetPoint("CENTER", b, "CENTER", 0, 0)
    if spec.icon ~= nil then b.icon:SetTexture(spec.icon) end
    local onClick = spec.onClick
    b:SetScript("OnClick", function(self, button)
        if type(onClick) == "function" then onClick(self, button) end
    end)
    return b
end

--- Lay the bare footer's marks right to left from the corner, a hidden mark taking no slot, then its
--- right line left of the last shown mark and its left line up to the right line: W.Footer's own
--- layout from Widgets minor 30 (LibKa0s#94, SD-DW-94).
local function layBare(foot)
    local pad = FOOTER_FALLBACK.PAD
    local anchor, point, x = foot, "RIGHT", -pad
    for _, b in ipairs(foot.marks) do
        b:ClearAllPoints()
        b:SetPoint("RIGHT", anchor, point, x, 0)
        if b:IsShown() then anchor, point, x = b, "LEFT", -FOOTER_FALLBACK.MARK_GAP end
    end
    if anchor ~= foot then x = -pad end
    foot.right:ClearAllPoints()
    foot.right:SetPoint("RIGHT", anchor, point, x, 0)
    foot.left:ClearAllPoints()
    foot.left:SetPoint("LEFT", foot, "LEFT", pad, 0)
    foot.left:SetPoint("RIGHT", foot.right, "LEFT", -pad, 0)
end

--- A footer with no library (a degraded install only; with the library every footer is W.Footer,
--- anti-pattern #118): a bare frame of the same height across `parent`'s bottom edge with W.Footer's
--- two lines and setters and its marks (`opts.marks`, the same specs, laid right to left from the
--- corner at the published size and pitch, the right line left of them; RX-30), and no hairline and
--- no grip corner, so a host's paint runs unchanged and its controls stay in reach. As W.Footer
--- does from Widgets minor 30, a hidden mark takes no slot: each mark's show and hide, and the
--- footer's own show, lay it again (`layBare`).
--- @param parent table
--- @param opts table|nil { marks = { { icon, onClick(btn, button) }, ... } }
--- @return table { left, right, marks, SetLeft, SetRight, SetGrip }
function NS.BareFooter(parent, opts)
    local foot = CreateFrame("Frame", nil, parent)
    foot:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    foot:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    foot:SetHeight(FOOTER_FALLBACK.HEIGHT)
    foot.marks = {}
    for _, spec in ipairs(type(opts) == "table" and type(opts.marks) == "table" and opts.marks or {}) do
        foot.marks[#foot.marks + 1] = bareMark(foot, spec)
    end
    foot.right = foot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    foot.left = foot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    local function relay() layBare(foot) end
    for _, b in ipairs(foot.marks) do
        b:HookScript("OnShow", relay)
        b:HookScript("OnHide", relay)
    end
    foot:HookScript("OnShow", relay)
    layBare(foot)
    for _, fs in ipairs({ foot.left, foot.right }) do
        fs:SetWordWrap(false)
        NS.Skin.Text(fs, "text.muted")
    end
    foot.left:SetJustifyH("LEFT")
    foot.right:SetJustifyH("RIGHT")
    foot.SetLeft = function(self, text) self.left:SetText(type(text) == "string" and text or "") end
    foot.SetRight = function(self, text) self.right:SetText(type(text) == "string" and text or "") end
    foot.SetGrip = function() end
    return foot
end

--- A footer figure (`HEIGHT`, `PAD`, `GRIP`), read from W.FOOTER, the library's published geometry.
--- @param key string
--- @return number
function NS.FooterMetric(key)
    local F = W and W.FOOTER
    return F and F[key] or FOOTER_FALLBACK[key]
end

--- Open the shared popup menu on `rows` from `anchor` (W.ContextMenu, Widgets minor 21; `submenu`,
--- `radio` and `selected` rows minor 23), in this addon's skin. A second call on the same anchor
--- closes it, as a dropdown's second click does. Nil when the library is absent: the caller draws no
--- menu.
--- @param anchor table the control the menu drops from (a press on it is no outside press)
--- @param rows table the menu's rows
--- @param opts table|nil W.ContextMenu's opts; `owner` is always this addon
--- @return table|nil the menu
function NS.ContextMenu(anchor, rows, opts)
    if not W then return nil end
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    o.owner = addonName
    o.check = o.check or NS.Icon("confirm")
    return W.ContextMenu(anchor, rows, o)
end

--- Close the shared popup menu behind every dropdown in the process, if one is open. Safe when none
--- ever opened, and a no-op on a degraded install.
function NS.CloseMenu()
    if W then W.CloseMenu() end
end

-- ── the fade ────────────────────────────────────────────────────────────────────────────────

-- This addon's fade config: the profile's `general` table (General › Window's three rows), read at
-- every show and hide, so a settings write or a profile switch needs nothing more. Before the store
-- exists it answers nil and the library's defaults apply.
if W and W.RegisterFade then
    W.RegisterFade(addonName, function()
        local db = NS.addon and NS.addon.db
        return db and db.profile and db.profile.general
    end)
end

--- Attach (or update) `frame`'s fader for this addon: `spec` is W.Fader's (`alpha`, the resting alpha
--- or fn(host) -> it, which a window with an opacity setting states; `secure`; `host`). Nil without
--- the library.
--- @param frame table
--- @param spec table|nil
--- @return table|nil
function NS.Fader(frame, spec)
    if not (W and W.Fader) then return nil end
    local s = { owner = addonName }
    for k, v in pairs(spec or {}) do s[k] = v end
    return W.Fader(frame, s)
end

--- Show `frame` with a fade-in (a fade-out under way reverses from its alpha now).
--- @param frame table
function NS.FadeShow(frame)
    if W and W.FadeShow then return W.FadeShow(frame, addonName) end
    frame:Show()
end

--- Hide `frame` after a fade-out (the real Hide at its end).
--- @param frame table
function NS.FadeHide(frame)
    if W and W.FadeHide then return W.FadeHide(frame, addonName) end
    frame:Hide()
end

--- NS.FadeShow when `on`, else NS.FadeHide.
--- @param frame table
--- @param on boolean
function NS.FadeSetShown(frame, on)
    if on then return NS.FadeShow(frame) end
    return NS.FadeHide(frame)
end

--- Whether `frame` is LOGICALLY shown: shown and not fading out.
--- @param frame table|nil
--- @return boolean
function NS.FadeShown(frame)
    if frame == nil then return false end
    if W and W.FadeShown then return W.FadeShown(frame) end
    return frame:IsShown() == true
end

--- "in" or "out" while `frame` fades, else nil.
--- @param frame table|nil
--- @return string|nil
function NS.FadeIsFading(frame)
    if frame == nil or not (W and W.FadeIsFading) then return nil end
    return W.FadeIsFading(frame)
end
