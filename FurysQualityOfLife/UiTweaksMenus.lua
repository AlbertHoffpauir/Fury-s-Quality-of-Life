-- Fury's Quality of Life - UI tweaks: quick menus. The game fades its windows in and out over a fifth
-- of a second. Each fading part of each menu keeps its own time, so this goes through them once and
-- sets a shorter one; turning it off puts the game's own times back.

local QOL = FurysQualityOfLife

local FADE = "FadeSceneAnimation"
local timed = false

local function Retime(fragment, ms)
    if fragment.animationTemplate == FADE and fragment.duration then
        fragment.furyDuration = fragment.furyDuration or fragment.duration
        fragment.duration = ms or fragment.furyDuration
    elseif fragment.showDuration and fragment.hideDuration then
        fragment.furyShow = fragment.furyShow or fragment.showDuration
        fragment.furyHide = fragment.furyHide or fragment.hideDuration
        fragment.showDuration = ms or fragment.furyShow
        fragment.hideDuration = ms or fragment.furyHide
    end
end

-- ms nil = the game's own times.
local function RetimeAll(ms)
    for _, scene in pairs(SCENE_MANAGER.scenes) do
        for _, fragment in ipairs(scene.fragments) do Retime(fragment, ms) end
    end
end

function QOL.RefreshUiMenus()
    local sv = QOL.SV()
    if sv.uiQuickMenus then
        timed = true
        RetimeAll(sv.uiMenuFade)
    elseif timed then
        timed = false
        RetimeAll(nil)
    end
end

function QOL.InitUiMenus()
    if QOL.SV().uiQuickMenus then QOL.RefreshUiMenus() end
end
