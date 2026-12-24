local NAME = "CodeRulesFilter"
local function OnEvent() end
local function Start()
    EVENT_MANAGER:RegisterForEvent(NAME, EVENT_COMBAT_EVENT, OnEvent) -- hit
    EVENT_MANAGER:RegisterForEvent(NAME .. "Fx", EVENT_EFFECT_CHANGED, OnEvent) -- near
    EVENT_MANAGER:AddFilterForEvent(NAME .. "Fx", EVENT_EFFECT_CHANGED, REGISTER_FILTER_UNIT_TAG, "player")
    EVENT_MANAGER:RegisterForEvent(NAME, EVENT_PLAYER_ACTIVATED, OnEvent) -- near
end
CodeRules.StartFilter = Start
