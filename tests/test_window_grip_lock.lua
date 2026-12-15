-- tests/test_window_grip_lock.lua — a locked main window hides its resize grip, through the library
-- (R8B-GRIP of Ka0sAddonsCommonTasks docs/2026-12-15-OWNER_FEEDBACK_ROUND8/, the owner's ruling of
-- 2026-12-16; standalone-windows v2.134.0, *Locking*; anti-pattern #135; LibKa0s v1.135.0's Core minor
-- 22 `MakeResizable` `isLocked`, `grip:Sync()`, `Core.SyncResizeGrips` and WidgetsHeader minor 7).
--
-- The main window is the addon's one resizable window, and it has a lock (`locked`, Lock frame, the
-- lock mark, `/dw lock`, the launcher's Locked). The first cases are the characterization, green on
-- the host's own lock plumbing before the move (the fold's `gripShown`, the lock in `canResize`): a
-- locked grip is hidden and a press is refused, an unlock gives it back, a fold and an expand while
-- locked keep it hidden, a lock taken while the window is closed holds when it opens, and a profile
-- switch to a locked profile hides it. The last three pin the move: the grip is built lock-aware,
-- answers the library's own re-sync, and the fold no longer carries a lock of its own.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function shown()
    local NS, _, m = T.enableAddon{ skin = "ka0s" }
    NS.ShowWindow()
    return NS, NS.Window.Frame(), m
end

-- A corner press and release, the frame sized in between as the client would.
local function press(f)
    local n = f.__sizingCount
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    f:SetSize(700, 420)
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    return f.__sizingCount > n
end

-- ── characterization ─────────────────────────────────────────────────────────────────────────

test("grip lock: locked, the grip is hidden and a corner press is refused; unlocked, it is back and sizes", function()
    local NS, f = shown()
    assertTrue(f.resizeGrip:IsShown())
    NS.SetLocked(true)
    assertFalse(f.resizeGrip:IsShown(), "locked: no grip")
    assertFalse(press(f), "locked: the press starts no sizing")
    assertTrue(NS.addon.db.profile.window.geometry == nil or NS.addon.db.profile.window.geometry.full == nil
        or NS.addon.db.profile.window.geometry.full.width ~= 700, "locked: nothing saved")
    NS.SetLocked(false)
    assertTrue(f.resizeGrip:IsShown(), "unlocked: the grip is back")
    assertTrue(press(f), "unlocked: the press sizes")
end)

test("grip lock: every lock route hides it: the lock mark, the slash verbs and the launcher's toggle", function()
    local NS, f = shown()
    f.lockButton:__fire("OnClick", "LeftButton")
    assertFalse(f.resizeGrip:IsShown(), "the lock mark")
    f.lockButton:__fire("OnClick", "LeftButton")
    assertTrue(f.resizeGrip:IsShown())
    NS.addon:OnSlashCommand("lock")
    assertFalse(f.resizeGrip:IsShown(), "/dw lock")
    NS.addon:OnSlashCommand("unlock")
    assertTrue(f.resizeGrip:IsShown(), "/dw unlock")
    NS.ToggleLock()
    assertFalse(f.resizeGrip:IsShown(), "the launcher's Locked (NS.ToggleLock)")
    NS.ToggleLock()
    assertTrue(f.resizeGrip:IsShown())
end)

test("grip lock: a fold and an expand while locked keep the grip hidden", function()
    local NS, f = shown()
    NS.SetLocked(true)
    NS.Window.SetMinimized(true)
    assertFalse(f.resizeGrip:IsShown(), "folded")
    NS.Window.SetMinimized(false)
    assertFalse(f.resizeGrip:IsShown(), "expanded but locked")
    NS.Window.Refresh()
    assertFalse(f.resizeGrip:IsShown(), "a repaint keeps it hidden")
    NS.SetLocked(false)
    assertTrue(f.resizeGrip:IsShown(), "unlocked and expanded")
end)

test("grip lock: an unlock while folded keeps the grip hidden until the expand", function()
    local NS, f = shown()
    NS.SetLocked(true)
    NS.Window.SetMinimized(true)
    NS.SetLocked(false)
    assertFalse(f.resizeGrip:IsShown(), "folded: still no grip")
    NS.Window.SetMinimized(false)
    assertTrue(f.resizeGrip:IsShown())
end)

test("grip lock: a lock taken while the window is closed holds when it opens", function()
    local NS, f = shown()
    NS.HideWindow()
    assertFalse(f:IsShown())
    NS.SetLocked(true)
    NS.ShowWindow()
    assertTrue(f:IsShown())
    assertFalse(f.resizeGrip:IsShown(), "opened locked: no grip")
    assertFalse(press(f))
end)

test("grip lock: a profile switch to a locked profile hides the grip, and back shows it", function()
    local NS, f = shown()
    local sv = NS.addon.db.sv
    NS.addon.db.global.skinNotice = 1e6
    sv.profiles = sv.profiles or {}
    sv.profiles.GripLocked = { locked = true, skin = { pickerSeen = true } }
    local was = NS.addon.db:GetCurrentProfile()
    NS.addon.db:SetProfile("GripLocked")
    assertFalse(f.resizeGrip:IsShown(), "the locked profile")
    NS.addon.db:SetProfile(was)
    assertTrue(f.resizeGrip:IsShown(), "back on the unlocked one")
end)

test("grip lock: the footer gives the grip's corner back while it is hidden", function()
    local NS, f = shown()
    local foot = f.footerHost
    assertEqual(foot.marks[1].__points[1][4], -NS.FooterMetric("GRIP"))
    NS.SetLocked(true)
    assertEqual(foot.marks[1].__points[1][4], -NS.FooterMetric("PAD"), "locked: the corner mark at the padding")
    NS.SetLocked(false)
    assertEqual(foot.marks[1].__points[1][4], -NS.FooterMetric("GRIP"), "unlocked: clear of the grip again")
end)

-- ── through the library (Core minor 22, WidgetsHeader minor 7) ──────────────────────────────

test("grip lock: the grip is built lock-aware, answering the stored lock", function()
    local NS, f = shown()
    -- red under: MakeResizable without `isLocked` (the hand plumbing): IsLocked answers false locked
    assertFalse(f.resizeGrip:IsLocked())
    NS.SetLocked(true)
    assertTrue(f.resizeGrip:IsLocked(), "the grip reads `locked` itself")
    NS.SetLocked(false)
    assertFalse(f.resizeGrip:IsLocked())
end)

test("grip lock: the library's re-sync alone hides and shows it, by the addon's owner", function()
    local NS, f, m = shown()
    local Core = m.LibStub("LibKa0s-Core-1.0")
    -- A lock written under the seam, with no repaint: only the library's sync can turn the grip.
    NS.addon.db.profile.locked = true
    -- red under: the grip built without `isLocked`, so it is never registered and the sync is a no-op
    Core.SyncResizeGrips("DropWatcher")
    assertFalse(f.resizeGrip:IsShown(), "SyncResizeGrips(addon) hides it")
    NS.addon.db.profile.locked = false
    f.resizeGrip:Sync()
    assertTrue(f.resizeGrip:IsShown(), "grip:Sync() shows it")
end)

test("grip lock: the fold carries no lock of its own, and the lock is not canResize's", function()
    local NS, f = shown()
    -- red under: the fold's `gripShown = function() return not isLocked() end`
    assertTrue(f.fold.spec.gripShown == nil, "the library fold keeps a locked grip hidden by itself")
    -- Locked, the library refuses the press before canResize is asked: the compact fit's sizing
    -- flag (raised only by an allowed canResize) is never raised.
    NS.SetLocked(true)
    local raised = false
    local set = NS.WindowCompact.SetSizing
    NS.WindowCompact.SetSizing = function(on) if on then raised = true end; return set(on) end
    press(f)
    NS.WindowCompact.SetSizing = set
    assertFalse(raised, "no sizing begun")
end)
