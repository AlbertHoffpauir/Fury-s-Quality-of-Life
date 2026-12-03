-- Fury's Quality of Life - chest and heavy sack callout
-- Idea from Lockpick Notifier by Rednas (credited in the settings, README and ESOUI page), with
-- heavy sacks added. Our own code.
--
-- Addons can't send chat by themselves, so this only fills the group chat box: you press Enter
-- to send it, or Escape to drop it.
--   Chests: when you finish picking a chest's lock (opened, or the time ran out), the group chat
--           box opens with "Chest found (Advanced)". In group dungeons and trials, and with its
--           own switch also everywhere else while you are in a group. It waits for the
--           lockpicking screen to close, so typing never gets in the way of the pick.
--   Sacks:  when your crosshair lands on a Heavy Sack while you are in a group, the box opens
--           with "Heavy sack here". Reads the English name, so it needs the game in English.
-- Never while you are already typing, and once per chest or sack.
-- 1.0.18 (Albert: "it keeps calling out the same heavy sack every time I glance at one"): a sack
-- used to be remembered by the exact spot you stood on, and only for a minute, so one step or a
-- look away called it out again. Now every spot where a sack was called out is remembered until
-- the next loading screen, and a sack seen from within SACK_SAME_CM of one is the same sack.
-- 1.0.10: never during a fight either. The chat box opening mid-fight sent your next key presses
-- into chat instead of to your skills. A sack you look at in a fight is called out when the fight
-- is over, if your crosshair is still (or again) on it.

local QOL = FurysQualityOfLife

local EVENT_NAME = QOL.name .. "Callouts"
local SACK_UPDATE = QOL.name .. "SackWatch"
-- You can target a sack from about 7 m on any side of it, so two looks at the same sack can be
-- up to about 14 m apart. World positions are in centimeters.
local SACK_SAME_CM = 1600

local lockQuality = nil
local calledSacks = {}   -- { x, y, z } of where you stood for each sack called out since the last loading screen

local function InGroupContent()
    return IsPlayerInRaid() or GetCurrentZoneDungeonDifficulty() ~= DUNGEON_DIFFICULTY_NONE
end

local function CanFill()
    return IsUnitGrouped("player") and not CHAT_SYSTEM:IsTextEntryOpen()
end

local function Fill(text)
    StartChatInput(text, CHAT_CHANNEL_PARTY)
end

------------------------------------------------------------------------------
-- Chests
------------------------------------------------------------------------------
local function QualityWord(quality)
    local word = GetString("SI_LOCKQUALITY", quality)
    if word == nil or word == "" then return "?" end
    return word
end

local function OnBeginLockpick()
    lockQuality = GetLockQuality()
end

local function OnLockpickDone()
    local quality = lockQuality
    lockQuality = nil
    if quality == nil or quality == LOCK_QUALITY_PRACTICE then return end
    local sv = QOL.SV()
    if not (InGroupContent() or sv.chestOverland) then return end
    -- the lockpicking screen is closing: open the chat box a moment later
    zo_callLater(function()
        if not CanFill() or IsUnitInCombat("player") then return end
        local text = sv.chestText
        if text == nil or text == "" then text = QOL.CHEST_TEXT end
        local message = string.gsub(text, "%%s", QualityWord(quality), 1)
        Fill(message)
    end, 600)
end

------------------------------------------------------------------------------
-- Heavy sacks
------------------------------------------------------------------------------
local function SackAlreadyCalled(x, y, z)
    for _, spot in ipairs(calledSacks) do
        local dx, dy, dz = x - spot.x, y - spot.y, z - spot.z
        if dx * dx + dy * dy + dz * dz < SACK_SAME_CM * SACK_SAME_CM then return true end
    end
    return false
end

local function WatchSack()
    if not IsUnitGrouped("player") or IsUnitInCombat("player") then return end
    local _, name = GetGameCameraInteractableActionInfo()
    if name == nil or zo_strlower(name) ~= "heavy sack" then return end
    local _, x, y, z = GetUnitRawWorldPosition("player")
    if SackAlreadyCalled(x, y, z) then return end
    if not CanFill() then return end
    calledSacks[#calledSacks + 1] = { x = x, y = y, z = z }
    local text = QOL.SV().sackText
    if text == nil or text == "" then text = QOL.SACK_TEXT end
    Fill(text)
end

-- A loading screen (new zone, new instance, a wayshrine): the sacks ahead are new ones.
local function OnSackZoneChange()
    calledSacks = {}
end

------------------------------------------------------------------------------
QOL.CHEST_TEXT = "Chest found (%s)"
QOL.SACK_TEXT = "Heavy sack here"

function QOL.RefreshCallouts()
    local sv = QOL.SV()
    EVENT_MANAGER:UnregisterForEvent(EVENT_NAME, EVENT_BEGIN_LOCKPICK)
    EVENT_MANAGER:UnregisterForEvent(EVENT_NAME, EVENT_LOCKPICK_SUCCESS)
    EVENT_MANAGER:UnregisterForEvent(EVENT_NAME, EVENT_LOCKPICK_FAILED)
    EVENT_MANAGER:UnregisterForUpdate(SACK_UPDATE)
    EVENT_MANAGER:UnregisterForEvent(SACK_UPDATE, EVENT_PLAYER_ACTIVATED)
    if sv.chestCallout then
        EVENT_MANAGER:RegisterForEvent(EVENT_NAME, EVENT_BEGIN_LOCKPICK, OnBeginLockpick)
        EVENT_MANAGER:RegisterForEvent(EVENT_NAME, EVENT_LOCKPICK_SUCCESS, OnLockpickDone)
        EVENT_MANAGER:RegisterForEvent(EVENT_NAME, EVENT_LOCKPICK_FAILED, OnLockpickDone)
    end
    if sv.sackCallout then
        EVENT_MANAGER:RegisterForUpdate(SACK_UPDATE, 300, WatchSack)
        EVENT_MANAGER:RegisterForEvent(SACK_UPDATE, EVENT_PLAYER_ACTIVATED, OnSackZoneChange)
    end
end

function QOL.InitCallouts()
    QOL.RefreshCallouts()
end
