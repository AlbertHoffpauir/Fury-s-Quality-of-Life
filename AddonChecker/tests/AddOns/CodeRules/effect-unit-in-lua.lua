local function OnEffect(eventCode, changeType, effectSlot, effectName, unitTag)
    if unitTag ~= "player" then
        return
    end
    return effectName
end
local function Start()
    EVENT_MANAGER:RegisterForEvent("CodeRulesFx", EVENT_EFFECT_CHANGED, OnEffect) -- hit
    EVENT_MANAGER:AddFilterForEvent("CodeRulesFx", EVENT_EFFECT_CHANGED, REGISTER_FILTER_ABILITY_ID, 61665)
    EVENT_MANAGER:RegisterForEvent("CodeRulesFx2", EVENT_EFFECT_CHANGED, OnEffect) -- near
    EVENT_MANAGER:AddFilterForEvent("CodeRulesFx2", EVENT_EFFECT_CHANGED, REGISTER_FILTER_UNIT_TAG, "player")
end
CodeRules.StartEffects = Start
