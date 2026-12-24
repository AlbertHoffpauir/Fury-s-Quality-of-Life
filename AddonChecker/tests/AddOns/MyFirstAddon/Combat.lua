local addon = MyFirstAddon
local NAME = "MyFirstAddon_Combat"

local OnCombat
local hits = 0
local lastHit = 0

local function CountHit()
    hits = hits + 1
    lastHit = GetGameTimeMilliseconds()
end

local function ResetHits()
    hits = 0
end

local function OnCombatState(_, inCombat)
    if not inCombat then
        ResetHits()
    end
    addon.FadeBars(inCombat)
end



function addon.StartCombat()
    EVENT_MANAGER:RegisterForEvent(NAME, EVENT_COMBAT_EVENT, OnCombat)
    EVENT_MANAGER:RegisterForEvent(NAME, EVENT_PLAYER_COMBAT_STATE, OnCombatState)
end

function addon.StopCombat()
    EVENT_MANAGER:UnregisterForEvent(NAME, EVENT_COMBAT_EVENT)
    EVENT_MANAGER:UnregisterForEvent(NAME, EVENT_PLAYER_COMBAT_STATE)
end

local function HitsText()
    return zo_strformat("<<1>> hits", hits)
end

function addon.HitsText()
    return HitsText()
end

local function PlayHitSound()
    if addon.settings.sound then
        PlaySound(SOUNDS.DEFAULT_CLICK)
    end
end

function addon.OnPowerUpdate()
    UpdateBar()
end

function addon.StartPower()
    EVENT_MANAGER:RegisterForEvent(NAME, EVENT_POWER_UPDATE, addon.OnPowerUpdate)
    EVENT_MANAGER:AddFilterForEvent(NAME, EVENT_POWER_UPDATE, REGISTER_FILTER_UNIT_TAG, "player")
end

function addon.StopPower()
    EVENT_MANAGER:UnregisterForEvent(NAME, EVENT_POWER_UPDATE)
end

function addon.HitsPerMinute(seconds)
    if seconds <= 0 then
        return 0
    end
    return hits * 60 / seconds
end















function addon.ShowHits()
    local seconds = (GetGameTimeMilliseconds() - lastHit) / 1000
    local text = HitsText()
    PlayHitSound()
    d("here 2")
    return text, seconds
end

function addon.LastHit()
    return lastHit
end

function addon.ClearHits()
    ResetHits()
    lastHit = 0
end

function addon.IsHitRecent()
    return GetGameTimeMilliseconds() - lastHit < 3000
end

function addon.HitCount()
    return hits
end
































function OnCombat(...)
    local _, result, _, _, _, _, sourceName = ...
    if result == ACTION_RESULT_DAMAGE then
        if sourceName ~= "" then
            for i = 1, 3 do
                if addon.settings.flash then
                    while addon.busy do
                        if addon.queue then
                            addon.busy = false
                        end
                    end
                    addon.FlashBar(i)
                end
            end
            CountHit()
        end
    end
end
