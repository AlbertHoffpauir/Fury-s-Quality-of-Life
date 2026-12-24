local function OnHit(eventCode, result, isError, abilityName)
    if result == ACTION_RESULT_DAMAGE then
        return abilityName
    end
end
local function OnAny(eventCode, result)
    return eventCode, result
end
local function Start()
    EVENT_MANAGER:RegisterForEvent("CodeRulesHit", EVENT_COMBAT_EVENT, OnHit) -- hit
    EVENT_MANAGER:AddFilterForEvent("CodeRulesHit", EVENT_COMBAT_EVENT, REGISTER_FILTER_IS_ERROR, false)
    EVENT_MANAGER:RegisterForEvent("CodeRulesHit2", EVENT_COMBAT_EVENT, OnHit) -- near
    EVENT_MANAGER:AddFilterForEvent("CodeRulesHit2", EVENT_COMBAT_EVENT, REGISTER_FILTER_COMBAT_RESULT, ACTION_RESULT_DAMAGE)
    EVENT_MANAGER:RegisterForEvent("CodeRulesAny", EVENT_COMBAT_EVENT, OnAny) -- near
    EVENT_MANAGER:AddFilterForEvent("CodeRulesAny", EVENT_COMBAT_EVENT, REGISTER_FILTER_IS_ERROR, false)
end
CodeRules.StartHits = Start
