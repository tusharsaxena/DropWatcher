-- tests/test_settings_review.lua — what the settings review of 2026-12-30 (docs/settings/2026-12-30/) added
-- and changed: the toast's opacity, sound and sound channel, each starting on what a toast did
-- before it had them, and the words, every drawn row saying its default at the hover. The review of
-- 2026-12-31 (docs/settings/2026-12-31/) added what the last grayed boxes need.

local T = _G.DW_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

-- A LibSharedMedia with the sounds named, registered before any source loads.
local function withSounds(sounds)
    return { mock = function(m)
        local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
        LSM.Register = function() return true end
        LSM.HashTable = function(_, kind) return kind == "sound" and sounds or {} end
        LSM.List = function() return {} end
        LSM.Fetch = function(_, kind, key) return kind == "sound" and sounds[key] or nil end
        LSM.IsValid = function() return true end
        LSM.RegisterCallback = function() end
    end }
end

-- An enabled addon whose feed answers two drops that toast.
local function toasting(opts)
    local NS, _, m = T.enableAddon(opts)
    NS.LootFeed.Get = function(id)
        if id ~= 1 and id ~= 2 then return nil end
        return { id = id, link = "|cffa335ee|Hitem:501::|h[Item 501]|h|r", itemID = 501, isMine = false,
            looter = { name = "Seta-Testrealm", guid = "Player-1-0000000A", classFile = "PRIEST" },
            facts = { ilvl = 311, equipLoc = "INVTYPE_HEAD", quality = 4 },
            me = { verdict = "upgrade", ilvlDelta = 19 },
            trade = { state = "likely", reasonKey = "notUpgrade", args = {} } }
    end
    m.files = {}
    m.PlaySoundFile = function(file, channel) m.files[#m.files + 1] = { file, channel } end
    return NS, m, NS.SchemaRuntime.Set
end

local function show(NS, id) NS.addon:SendMessage(NS.MSG.DROP_ADDED, id) end

-- ── the toast's opacity (SC-1, D-2) ─────────────────────────────────────────────────────────

test("toast opacity: solid by default, live on a toast on screen, read again on a profile switch", function()
    local NS, m, Set = toasting()
    local row = NS.SchemaRuntime.FindRow("toast.opacity")
    assertEqual(row.default, 1, "today's look"); assertTrue(row.isPercent == true)
    assertEqual(row.min, 0.1); assertEqual(row.max, 1); assertEqual(row.step, 0.05)
    show(NS, 1)
    local f = NS.Toast.Frame(1)
    assertEqual(f:GetAlpha(), 1, "drawn as it was before the setting")
    -- red under: no reaction on the row, or no `alpha` in the shell's descriptor
    assertTrue(Set("toast.opacity", 0.5))
    assertEqual(f:GetAlpha(), 0.5, "on screen, at once")
    show(NS, 2)
    assertEqual(NS.Toast.Frame(2):GetAlpha(), 0.5, "and the next one as it shows")
    NS.addon.db.profile.toast.opacity = 0.8
    NS.Toast.OnProfileReloaded()
    assertEqual(f:GetAlpha(), 0.8, "a profile switch brings its own")
    NS.addon:OnSlashCommand("set toast.opacity 0.05")
    assertTrue(NS.Setting("toast.opacity") >= 0.1, "the CLI cannot pass the range")
    assertFalse(Set("toast.opacity", 0))
    assertTrue(Set("toast.enabled", false)); assertTrue(row.disabledIf(), "dimmed with the toast off")
    assertEqual(#m.sounds, 0)
end)

-- ── the toast's sound and its channel (SC-2, D-3) ───────────────────────────────────────────

test("toast sound: Epic loot on Master by default, the sound a toast always played", function()
    local NS, m, Set = toasting(withSounds({ Bell = "bell.ogg" }))
    assertEqual(NS.C.PROFILE.toast.soundFile, ""); assertEqual(NS.C.PROFILE.toast.soundChannel, "Master")
    assertTrue(Set("toast.sound", true))
    show(NS, 1)
    -- red under: a default that names a file, or another channel
    assertEqual(#m.files, 0)
    assertEqual(#m.sounds, 1); assertEqual(m.sounds[1][1], m.SOUNDKIT.UI_EPICLOOT_TOAST); assertEqual(m.sounds[1][2], "Master")
end)

test("toast sound: a picked sound plays its file on the picked channel; one nothing registers plays Epic loot", function()
    local NS, m, Set = toasting(withSounds({ Bell = "bell.ogg" }))
    assertTrue(Set("toast.sound", true))
    assertTrue(Set("toast.soundFile", "Bell")); assertTrue(Set("toast.soundChannel", "Dialog"))
    show(NS, 1)
    -- red under: no `soundFile` or no `channel` in the shell's descriptor
    assertEqual(#m.sounds, 0); assertEqual(#m.files, 1)
    assertEqual(m.files[1][1], "bell.ogg"); assertEqual(m.files[1][2], "Dialog")
    assertTrue(Set("toast.soundFile", "Gone")); assertTrue(Set("toast.soundChannel", "SFX"))
    show(NS, 2)
    assertEqual(#m.files, 1); assertEqual(#m.sounds, 1, "a pack since removed: the shell's own alert")
    assertEqual(m.sounds[1][2], "SFX", "on the picked channel too")
end)

test("toast sound: the picker leads with Epic loot, then the shared sounds by name; three channels, the library's", function()
    local NS, m, Set = toasting(withSounds({ chime = "c.ogg", Bell = "b.ogg" }))
    local row, channel = NS.SchemaRuntime.FindRow("toast.soundFile"), NS.SchemaRuntime.FindRow("toast.soundChannel")
    assertEqual(row.dialogControl, "Ka0sMedia_Sound", "options-ui-§23")
    local got = {}
    for _, v in ipairs(row.values()) do got[#got + 1] = v.value .. "=" .. v.text end
    assertEqual(table.concat(got, "|"), "=Epic loot|Bell=Bell|chime=chime")
    local names = {}
    for i, v in ipairs(channel.values) do names[i] = v.value end
    -- red under: a channel the shell does not know, which it would play on Master in silence
    assertEqual(table.concat(names, "|"), table.concat(m.LibStub("LibKa0s-Toast-1.0").CHANNELS, "|"))
    assertFalse(Set("toast.soundChannel", "Music")); assertFalse(Set("toast.soundFile", 7))
    assertTrue(row.disabledIf() and channel.disabledIf(), "dimmed while Play a sound is off, its default")
    assertTrue(Set("toast.sound", true)); assertFalse(row.disabledIf() or channel.disabledIf())
    assertTrue(Set("toast.enabled", false)); assertTrue(row.disabledIf() and channel.disabledIf(), "and with the toast off")
end)

test("toast sound: without LibSharedMedia the picker holds Epic loot alone and nothing raises", function()
    local NS = toasting()
    assertEqual(#NS.Toast.SoundValues(), 1)
    NS.addon.db.profile.toast.soundFile = "Bell"
    assertNil(NS.Toast.SoundFile())
end)

-- ── every drawn row says its default (SC-3, D-6; options-ui-§32) ────────────────────────────

-- The tooltip body a hover over `path`'s own widget shows.
local function hovering(NS, m)
    local H = NS.addon.Settings.Helpers
    local ctx = H.__panelFor("general")
    return function(row)
        local w = H.RenderField(ctx, row, H.EnsureScroll(ctx))
        local tip, body = m.GameTooltip, nil
        local saved = rawget(tip, "AddLine")
        tip.AddLine = function(_, text) body = body or text end
        w:__fire("OnEnter")
        tip.AddLine = saved
        return body
    end
end

-- A map's rows are drawn by an editor, and the session rows and the library's own Skin tab are not this
-- addon's words. Every color here starts on the skin's, and says so.
local function sayable(row)
    if row.skipRender or row.type == "map" or row.type == "table" then return false end
    return not row.path:find("^state%.")
end

test("words: every drawn row's tooltip says its default once, before any Needs", function()
    local NS, _, m = T.enableAddon(withSounds({ Bell = "bell.ogg" }))
    local hover, missing, checked = hovering(NS, m), {}, 0
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if sayable(row) then
            local body = hover(row) or ""
            local _, n = body:gsub("Default: ", "")
            local at, needs = body:find("Default: ", 1, true), body:find(" Needs ", 1, true)
            if n ~= 1 or (needs and needs < at) then missing[#missing + 1] = row.path .. ": " .. body end
            checked = checked + 1
        end
    end
    -- red under: a row no `defaultAfter` stamps, or a Needs written into its words
    assertEqual(table.concat(missing, "\n"), "")
    assertTrue(checked > (T.forever and 80 or 110), "the panel's rows: " .. checked)
end)

test("words: a default reads as the panel draws it: a choice, a unit, a word at 0, three decimals, a message", function()
    local NS, _, m = T.enableAddon()
    local hover = hovering(NS, m)
    local want = {
        ["rolls.panel.side"] = "Default: Right. Needs Show the Rolls panel beside the window.",
        ["window.autoClose.seconds"] = " seconds. Needs Auto-close the window.",
        ["glow.main.pixelLength"] = "Pixel style only. Default: Automatic. Needs Main spec glow.",
        ["glow.main.autocastFrequency"] = "Auto cast style only. Default: 0.125. Needs Main spec glow.",
        ["glow.main.color"] = "which then applies. Default: the skin's color.",
        ["toast.scale"] = "Default: 100%. Needs Show a toast.",
        ["toast.soundFile"] = "The sound a toast plays. Default: Epic loot. Needs Play a sound.",
        ["feed.categories.questItem"] = "no gain for anyone. Default: on.",
        ["messages.templates.ask"] = 'Default: "' .. NS.C.PROFILE.messages.templates.ask .. '".',
    }
    if not T.forever then
        want["trade.warnAt"] = "When your own drop has this many seconds left to trade, its Trade window countdown turns to the warning color "
            .. "and one line is printed in chat. 0 turns both off. Default: 600 seconds."
        want["messages.templates.transmog"] = '". Needs Offer transmog asks (Messages > Sending).'
    end
    for path, tail in pairs(want) do
        local body = hover(NS.SchemaRuntime.FindRow(path))
        assertEqual(body:sub(-#tail), tail, path .. ": " .. body)
    end
end)

test("words: the Situations table's cells say their row's default too", function()
    local NS, _, m = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local seen, attach = {}, H.AttachTooltip
    H.AttachTooltip = function(w, label, body, ...) seen[#seen + 1] = tostring(label) .. ": " .. tostring(body); return attach(w, label, body, ...) end
    local ctx = H.__panelFor("feed")
    ctx.panel:Show(); ctx.panel:__fire("OnShow")
    H.AttachTooltip = attach
    local all = table.concat(seen, "\n")
    -- red under: tipOf handing the table the row's bare words
    assertTrue(all:find("nobody is inspected for them. Default: on.", 1, true) ~= nil, all)
    assertTrue(all:find("or one of its own. Default: Use global.", 1, true) ~= nil, all)
    assertTrue(all:find("Default: Use global. Needs Track.", 1, true) ~= nil, all)
    assertTrue(m.GameTooltip ~= nil)
end)

-- What the settings review of 2026-12-31 ruled (docs/settings/2026-12-31/, D-1 and D-2).
test("words: a grayed cell of the Situations table and Color by item quality say what they need", function()
    local NS, _, m = T.enableAddon()
    local hover = hovering(NS, m)
    local function ends(path, tail)
        local row = NS.SchemaRuntime.FindRow(path)
        local body = hover(row)
        assertEqual(body:sub(-#tail), tail, path .. ": " .. body)
        return row
    end
    for _, s in ipairs(NS.Constants.SITUATIONS) do
        local base = "situations." .. s.key .. "."
        -- red under: a row with no `needs`
        ends(base .. "autoOpen", ". Needs Track. Needs Auto-open the window.")
        ends(base .. "quality", ". Needs Track.")
        if not T.forever then ends("trade.rules." .. s.key, ". Needs Track.") end
        assertNil(NS.SchemaRuntime.FindRow(base .. "track").tooltip:find("Needs ", 1, true), "Track grays the others")
    end
    local row = ends("icons.borderQuality", "Default: off. Needs Show border.")
    assertTrue(NS.SchemaRuntime.Set("icons.borderShow", false)); assertTrue(row.disabledIf(), "grayed under the row it names")
end)

test("words: labels are 40 characters at the most, and both glow switches say which drops glow", function()
    local NS = T.newAddon()
    local long = {}
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if type(row.label) == "string" and #row.label > 40 and not row.skipRender then long[#long + 1] = row.label end
    end
    assertEqual(table.concat(long, "|"), "", "options-ui-§33")
    for _, key in ipairs(NS.Glow.KINDS) do
        local tip = NS.SchemaRuntime.FindRow("glow." .. key .. ".enabled").tooltip
        assertTrue(tip:find("Only a drop whose trade estimate is Yes or Likely glows.", 1, true) ~= nil, key)
    end
    -- The sparkle speed's default, 0.125, sits on its slider's grid.
    local row = NS.SchemaRuntime.FindRow("glow.main.autocastFrequency")
    local steps = (row.default - row.min) / row.step
    assertTrue(math.abs(steps - math.floor(steps + 0.5)) < 1e-6, "0.125 is a step")
end)
