local NAME = "CodeRulesEvents"
EVENT_MANAGER:RegisterForEvent(NAME, EVENT_ADD_ON_LOADED, function() end) -- near
EVENT_MANAGER:RegisterForEvent(NAME, EVENT_PLAYER_ACTIVATED, function() end) -- hit
local function Start()
    EVENT_MANAGER:RegisterForEvent(NAME .. "2", EVENT_PLAYER_ACTIVATED, Start) -- near
end
CodeRules.StartEvents = Start
