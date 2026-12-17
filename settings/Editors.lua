local _, NS = ...
-- settings/Editors.lua — the pure halves of the settings pages' own editors (design spec §12.2).
--
-- Every page draws its rows through the library's flow engine. Three things on them are not its to
-- draw (the Comparison page's two editors are LibKa0s-Verdict-1.0's Settings): Drops › Situations' table (the per-situation rows, `skipRender`, one table row
-- per situation), the Messages page's template editors (their live counters, the token chips and
-- the preview) and the Drops page's "in force now" readout. Their widgets are
-- settings/PageEditors.lua's; what they show and what they write is decided here, with no widget
-- and no client call, so the suites can pin it. A map write is always a fresh table: the seam
-- stores what it is handed, and an edit made in place on the stored table would skip the seam's
-- check and its announce.

local DW       = NS.addon
local Settings = DW.Settings
local L        = NS.L
local K        = NS.Constants

local E = {}
Settings.Editors = E

local function isTable(v) return type(v) == "table" end

-- ── Messages › Templates ────────────────────────────────────────────────────────────────────

-- What each token fills in, for the chip's tooltip (design spec §9.1).
E.TOKEN_TIPS = {
    player = L["The player's name: the looter for an ask, the candidate for an offer, the master looter for a master-loot ask."],
    item   = L["The item's link."],
    ilvl   = L["The item's level."],
    slot   = L["The slot the item goes in."],
    track  = L["The item's upgrade track."],
    gain   = L["The item levels the looter, or the candidate, would gain."],
    mygain = L["The item levels you would gain."],
}

-- Each template's editor label (design spec §9.1, board 08).
E.TEMPLATE_LABEL = {
    ask      = L["Ask (whisper to the looter)"],
    transmog = L["Ask for transmog (whisper to the looter)"],
    askOffSpec = L["Ask for off-spec (whisper to the looter)"],
    askML    = L["Ask the master looter (whisper to the master looter)"],
    offer    = L["Offer (whisper to a candidate)"],
    announce = L["Announce (group, raid or instance)"],
}

-- A refusal in the skin's alternate bad red (`sem.badAlt`, Ka0s Default ff4040), read at each use so
-- it follows a skin switch.
local function red(text) return (NS.SkinEscape("sem.badAlt") or "") .. text .. "|r" end

-- A template's short name, for the preview's header.
E.KIND_NAME = {
    ask = L["Ask"], transmog = L["Ask for transmog"], askOffSpec = L["Ask for off-spec"],
    askML = L["Ask the master looter"], offer = L["Offer"], announce = L["Announce"],
}


--- An editor's label with its live counter: `Ask (whisper to the looter)   104 / 255`, the
--- count red past the chat limit. Counted in bytes, which is what the limit counts.
--- @param kind string
--- @param text string|nil
--- @return string label, boolean over
function E.CounterLabel(kind, text)
    local n = type(text) == "string" and #text or 0
    local count = ("%d / %d"):format(n, K.MESSAGE_MAX_LEN)
    local over = n > K.MESSAGE_MAX_LEN
    if over then count = red(count) end
    return ("%s   %s"):format(E.TEMPLATE_LABEL[kind] or kind, count), over
end

local function isMine(rec)
    return rec.isMine == true or (isTable(rec.looter) and rec.looter.isSelf == true)
end

-- The candidate an offer preview is written to: the one who gains most, ties by name.
local function bestCandidate(rec)
    local best, bestGain
    for guid, c in pairs(isTable(rec.candidates) and rec.candidates or {}) do
        local gain = isTable(c.eval) and type(c.eval.ilvlDelta) == "number" and c.eval.ilvlDelta or nil
        if gain and gain > 0 and (not best or gain > bestGain or (gain == bestGain and tostring(c.name) < tostring(best.name))) then
            best, bestGain = { name = c.name, guid = guid }, gain
        end
    end
    return best
end

local function myGain(rec)
    local d = isTable(rec.me) and rec.me.ilvlDelta or nil
    return type(d) == "number" and d or nil
end

-- Per kind, who a drop's preview is written to, or nil when the drop does not fit. `strict` asks for
-- the drop the message is written for (an ask: an upgrade for you); the second pass takes any.
local function lookMissing(rec)
    return isTable(rec.facts) and rec.facts.transmogKnown == false
end

local OFF_GAIN = { upgrade = true, sidegrade = true }

local function offSpecGain(rec)
    local off = NS.OffSpec.Of(rec.me)
    return off ~= nil and OFF_GAIN[off.verdict] == true
end

local SAMPLE = {
    ask = function(rec, strict)
        if isMine(rec) or not isTable(rec.looter) then return nil end
        if strict and (myGain(rec) or 0) <= 0 then return nil end
        return { name = rec.looter.name, guid = rec.looter.guid }
    end,
    -- A drop whose look you have not collected, when there is one.
    transmog = function(rec, strict)
        if isMine(rec) or not isTable(rec.looter) then return nil end
        if strict and not lookMissing(rec) then return nil end
        return { name = rec.looter.name, guid = rec.looter.guid }
    end,
    -- A drop your spec can't use but another of your specs gains from, when there is one.
    askOffSpec = function(rec, strict)
        if isMine(rec) or not isTable(rec.looter) then return nil end
        if strict and not offSpecGain(rec) then return nil end
        return { name = rec.looter.name, guid = rec.looter.guid }
    end,
    -- No pending item lives in the feed: another member's drop, an upgrade for you when there is
    -- one, stands in for it, its looter for the master looter.
    askML = function(rec, strict)
        if isMine(rec) or not isTable(rec.looter) then return nil end
        if strict and (myGain(rec) or 0) <= 0 then return nil end
        return { name = rec.looter.name, guid = rec.looter.guid }
    end,
    offer = function(rec)
        if not isMine(rec) then return nil end
        return bestCandidate(rec)
    end,
    announce = function(rec)
        if not isMine(rec) then return nil end
        return {}
    end,
}

--- The drop a template's preview is written for, newest first: for an ask another member's drop
--- and its looter (one that is an upgrade for you when there is one; for the transmog ask one whose
--- look you have not collected; for the off-spec ask one another of your specs gains from), for an offer your own drop and the candidate who gains most, for an announce your
--- own drop. Nil when no drop in `drops` fits.
--- @param kind string
--- @param drops table drop records, oldest first
--- @return table|nil rec, table|nil who { name, guid }
function E.PreviewSample(kind, drops)
    local pick = SAMPLE[kind]
    if not (pick and isTable(drops)) then return nil, nil end
    for _, strict in ipairs({ true, false }) do
        for i = #drops, 1, -1 do
            local rec = drops[i]
            local who = isTable(rec) and pick(rec, strict) or nil
            if who then return rec, who end
        end
    end
    return nil, nil
end

--- The preview's three lines for a template over a sample: the header (`Preview: Ask, to Séta`),
--- the text as it would be sent (`To Séta: …`), and the status (its length against the limit, any
--- unknown token, `too long to send`).
--- @param kind string
--- @param template string
--- @param ctx table the token values (NS.Asks.TokenContext)
--- @param to string|nil who it goes to: a name, or the channel's name for an announce
--- @return table { header, body, status, tooLong, unknown }
function E.PreviewLines(kind, template, ctx, to)
    local p = NS.Messaging.Preview(template, ctx)
    local who = to or L["the group"]
    local parts = { ("%d / %d"):format(p.length, K.MESSAGE_MAX_LEN) }
    if p.tooLong then parts[#parts + 1] = red(L["too long to send"]) end
    if #p.unknown > 0 then
        local names = {}
        for i, n in ipairs(p.unknown) do names[i] = "{" .. n .. "}" end
        parts[#parts + 1] = red(L["unknown tokens, sent as typed: %s"]:format(table.concat(names, " ")))
    end
    return {
        header  = L["Preview: %s, to %s"]:format(E.KIND_NAME[kind] or kind, who),
        body    = L["To %s: %s"]:format(who, p.text),
        status  = table.concat(parts, "  \194\183  "),
        tooLong = p.tooLong, unknown = p.unknown,
    }
end

-- ── Situations ──────────────────────────────────────────────────────────────────────────────

--- The table's setting columns, in order: three fields of `situations.<key>`, then (Retail's alone,
--- C.FEATURE_CLIENTS.tradeRuleRows) the situation's loot rule, `trade.rules.<key>` (Trade › Rules
--- until feedback-24). WoW Forever has one rule, `soulbound`, so no column (Forever port design §4.4).
E.SITUATION_FIELDS = { "track", "autoOpen", "quality" }
if K.FEATURE.tradeRuleRows then E.SITUATION_FIELDS[#E.SITUATION_FIELDS + 1] = "rule" end
local SITUATION_PATH = { rule = "trade.rules.%s" }

-- One cell: its schema row, the value stored at its path, and whether it is live. Live unless the
-- row's own `disabledIf` says otherwise (settings/SchemaRows.lua), so the table dims exactly what
-- the row dims and the rule has one home.
local function situationCell(findRow, read, path)
    local row = findRow(path)
    local off = row and type(row.disabledIf) == "function" and row.disabledIf() or false
    return { path = path, row = row, value = read(path), enabled = not off }
end

--- The Situations table: one entry per situation, in K.SITUATIONS order, carrying its
--- key, its label, whether it is tracked (`active`: an untracked row's label dims) and a cell per
--- E.SITUATION_FIELDS field.
--- @param findRow function path -> schema row (NS.SchemaRuntime.FindRow)
--- @param read function path -> stored value (NS.Setting)
--- @param labelOf function situation key -> display name (WindowFooter.SituationLabel)
--- @return table
function E.SituationRows(findRow, read, labelOf)
    local out = {}
    for _, s in ipairs(K.SITUATIONS) do
        local entry = { key = s.key, label = labelOf(s.key) }
        for _, field in ipairs(E.SITUATION_FIELDS) do
            local path = SITUATION_PATH[field] and SITUATION_PATH[field]:format(s.key)
                or ("situations.%s.%s"):format(s.key, field)
            entry[field] = situationCell(findRow, read, path)
        end
        entry.active = entry.track.value == true
        out[#out + 1] = entry
    end
    return out
end

-- ── Drops › Quality ─────────────────────────────────────────────────────────────────────────

--- The "in force now" line under the Quality tab: the threshold the feed applies where you are,
--- naming the situation when its own setting overrides the feed's mode.
--- @param label string the filter bar's label (WindowFilterBar.QualityReadout's third answer)
--- @param situationLabel string|nil the current situation's name when it overrides, else nil
--- @return string
function E.ReadoutText(label, situationLabel)
    if situationLabel then
        return L["In force now: %s (%s's own setting)"]:format(label, situationLabel)
    end
    return L["In force now: %s"]:format(label)
end


-- ── Window › Layout › Cards: the preview's sample drops (DW-9) ──────────────────────────────

-- The mockup's two items (issue #9's canvas), standing in when you wear nothing in the slot. A
-- sample names no item to the client (preview-mode: never an invented id; docs/test-sim/2026-12-14
-- TS-2): no link, only its own name and the client's stock picture of the slot, which every client
-- ships. Its item button draws that picture and a text tooltip of the name and level
-- (WindowGroup.SetItem's `sample`).
local PREVIEW_RING = { name = "Signet of the Hidden Door", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Finger" }
local PREVIEW_LEGS = { name = "Greaves of Quiet Water", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Legs" }

-- The preview's two looters (docs/test-sim/2026-12-14 TS-1): people of the library's seeded crowd,
-- Sim.SampleCrowd at test mode's seed (preview-mode, *Sample characters*, rules 1 and 6), never a
-- name of this addon's. The ring's is the crowd's first person who wears no plate, the legs' its
-- first plate wearer (Warrior, Paladin, Death Knight; WoW Forever has the first two), so "an upgrade
-- for them" stays true. Named in the client's shape: `First Surname` on WoW Forever, the one word on
-- Retail. Without the library nobody is named: the looter keeps a class and no name.
local PLATE = { WARRIOR = true, PALADIN = true, DEATHKNIGHT = true }

local function crowdLooter(row, client, classFile)
    if not row then return { classFile = classFile } end
    local name = (client == "forever" and row.surname) and (row.name .. " " .. row.surname) or row.name
    return { name = name, classFile = row.classFile }
end

local function previewLooters()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    local client = NS.Compat.ClientKey() == "forever" and "forever" or "retail"
    local seed = NS.TestData and NS.TestData.CROWD_SEED or 1
    local crowd = (Sim and Sim.SampleCrowd) and Sim.SampleCrowd(client, Sim.CROWD_MAX, seed) or {}
    local ring, legs
    for _, row in ipairs(crowd) do
        if PLATE[row.classFile] then legs = legs or row else ring = ring or row end
    end
    return crowdLooter(ring, client, "MAGE"), crowdLooter(legs, client, "WARRIOR")
end

-- The levels a character wearing nothing draws, per client (docs/test-sim/2026-12-14 TS-4): Retail's
-- season (the mockup's), WoW Forever's a level-60 character's dungeon blue and raid epic. Anyone
-- wearing something draws the average of their worn levels instead (avgLevel).
E.PREVIEW_LEVELS = { retail = { ring = 626, legs = 640 }, forever = { ring = 60, legs = 66 } }

-- The average of your snapshot's worn levels, rounded, or nil when nothing is worn.
local function avgLevel(equipped)
    local sum, n = 0, 0
    for _, e in pairs(isTable(equipped) and equipped or {}) do
        if isTable(e) and type(e.ilvl) == "number" and e.ilvl > 0 then sum, n = sum + e.ilvl, n + 1 end
    end
    if n == 0 then return nil end
    return math.floor(sum / n + 0.5)
end

local function wornOf(equipped, slot)
    local e = isTable(equipped) and equipped[slot] or nil
    if isTable(e) and type(e.link) == "string" and type(e.ilvl) == "number" then return e end
    return nil
end

-- CardPreviewDrops' first drop: the ring someone else looted, an upgrade for you, likely tradeable.
-- `ring` is your worn ring (or nil) and `base` the level it is judged against.
local function previewRingDrop(now, ring, base, looter)
    local S = K.SLOT
    local ringIlvl = base + 13
    local ringLink = ring and ring.link or nil
    local myRings = { [S.FINGER1] = { link = ringLink, ilvl = base }, [S.FINGER2] = { link = ringLink, ilvl = base - 7 } }
    return { id = "dwPreview1", test = true, at = now - 120, isMine = false, sources = { chat = 1 },
          link = ringLink, sample = not ringLink and PREVIEW_RING or nil,
          looter = looter,
          facts = { ilvl = ringIlvl, equipLoc = "INVTYPE_FINGER", quality = 4 },
          me = { verdict = "upgrade", ilvlDelta = 20, either = true, baseline = myRings[S.FINGER2], reasons = {} },
          them = { verdict = "downgrade", ilvlDelta = -3, reasons = {} },
          trade = { state = "likely", reasonKey = "notUpgrade", basis = "inspect", age = 120 },
          inspect = { status = "fresh", at = now - 120 },
          testInspect = { status = "fresh", at = now - 120, gear = { [S.FINGER1] = { ilvl = ringIlvl + 3 } } },
          testGear = myRings }
end

-- CardPreviewDrops' second drop: plate legs a plate wearer looted, a downgrade for you, untradeable.
-- `legs` is your worn legs (or nil) and `legBase` the level they are judged against.
local function previewLegsDrop(now, legs, legBase, looter)
    local S = K.SLOT
    local legIlvl = legBase - 4
    local legsLink = legs and legs.link or nil
    return { id = "dwPreview2", test = true, at = now - 300, isMine = false, sources = { chat = 1 },
          link = legsLink, sample = not legsLink and PREVIEW_LEGS or nil,
          looter = looter,
          facts = { ilvl = legIlvl, equipLoc = "INVTYPE_LEGS", quality = 3, classID = K.ITEM_CLASS.ARMOR,
                    subClassID = K.ARMOR_SUBCLASS.PLATE },
          me = { verdict = "downgrade", ilvlDelta = -4, reasons = {} },
          them = { verdict = "upgrade", ilvlDelta = 24, reasons = {} },
          trade = { state = "no", reasonKey = K.FEATURE.bonusRollSim and "bonusRoll" or "soulbound", basis = "bind" },
          inspect = { status = "fresh", at = now - 300 },
          testInspect = { status = "fresh", at = now - 300, gear = { [S.LEGS] = { ilvl = math.max(1, legIlvl - 24) } } },
          testGear = { [S.LEGS] = { link = legsLink, ilvl = legBase } } }
end

--- The preview's two sample drops, in the window's drop shape (test mode's: `test`, with their own
--- inspect, worn gear and no ask state): a ring someone else looted, an upgrade for you and likely
--- tradeable, and plate legs a plate wearer looted, a downgrade for you that can't be traded. Both
--- looters are the library's sample crowd (previewLooters). Your worn ring and legs lend their
--- items and levels when you wear them (so the icons are real). A slot you wear nothing in draws the
--- mockup's sample (`sample`, no link), and the worn gear it is judged against carries a level alone.
--- Its level is the average of what you wear, or the client's PREVIEW_LEVELS on a character wearing
--- nothing; the legs' trade reason is the client's own (Retail's bonus roll, WoW Forever's soulbound).
--- @param now number GetTime()
--- @param equipped table|nil your gear snapshot's `equipped`, keyed by inventory slot
--- @return table drops
function E.CardPreviewDrops(now, equipped)
    local S = K.SLOT
    local ring, legs = wornOf(equipped, S.FINGER1), wornOf(equipped, S.LEGS)
    local client = NS.Compat.ClientKey() == "forever" and "forever" or "retail"
    local own, bare = avgLevel(equipped), E.PREVIEW_LEVELS[client]
    local base = ring and ring.ilvl or own or bare.ring
    local legBase = legs and legs.ilvl or own or bare.legs
    local ringLooter, legsLooter = previewLooters()
    return {
        previewRingDrop(now, ring, base, ringLooter),
        previewLegsDrop(now, legs, legBase, legsLooter),
    }
end
