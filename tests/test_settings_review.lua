-- tests/test_settings_review.lua — what the settings review of 2026-12-30 (docs/settings/2026-12-30/) added
-- and changed: the toast's opacity, sound and sound channel, each starting on what a toast did
-- before it had them.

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
