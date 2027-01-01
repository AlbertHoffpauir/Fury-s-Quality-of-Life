-- Fury's Quality of Life - UI tweaks on the screen you play on. The compass at the top gets a red
-- frame while you are in combat. Out of combat, and with the switch off, it has the game's own color.

local QOL = FurysQualityOfLife

local EVENT_NAME = QOL.name .. "UiHud"
local FRAME_PARTS = { "Left", "Center", "Right" }
local RED = { 1, 0.25, 0.2 }
local PLAIN = { 1, 1, 1 }
local watching = false

local function ColorCompass(inCombat)
    local color = inCombat and RED or PLAIN
    for _, part in ipairs(FRAME_PARTS) do
        local art = ZO_CompassFrame:GetNamedChild(part)
        if art then art:SetColor(color[1], color[2], color[3]) end
    end
end

local function OnCombatState(_, inCombat)
    ColorCompass(inCombat)
end

function QOL.RefreshUiCompass()
    local want = QOL.SV().uiCompassRed == true
    if want == watching then return end
    watching = want
    if want then
        EVENT_MANAGER:RegisterForEvent(EVENT_NAME, EVENT_PLAYER_COMBAT_STATE, OnCombatState)
    else
        EVENT_MANAGER:UnregisterForEvent(EVENT_NAME, EVENT_PLAYER_COMBAT_STATE)
    end
    ColorCompass(want and IsUnitInCombat("player"))
end

function QOL.InitUiHud()
    if QOL.SV().uiCompassRed then QOL.RefreshUiCompass() end
end
