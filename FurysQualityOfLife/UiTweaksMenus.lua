-- Fury's Quality of Life - UI tweaks: quick menus, the smaller key bar, no camera turn. The game fades its windows
-- in and out over a fifth of a second. Each fading part of each menu keeps its own time, so this goes
-- through them once and sets a shorter one. The key bar at the bottom gets lower through the game's
-- own style table for it. Turning a switch off puts the game's own values back.

local QOL = FurysQualityOfLife

local FADE = "FadeSceneAnimation"
local timed = false
local GAME_BAR, SMALL_BAR = 55, 30
local GAME_BAR_ART = 128
local GAME_NAME_FONT, GAME_KEY_FONT, GAME_PADDING = "ZoFontKeybindStripDescription", "ZoFontKeybindStripKey", 40
local SMALL_NAME_FONT = "$(BOLD_FONT)|$(KB_18)|soft-shadow-thick"
local SMALL_KEY_FONT = "$(MEDIUM_FONT)|$(KB_15)|soft-shadow-thin"
local SMALL_PADDING = 26
local smallBar, barHooked = false, false
-- The game's scene names of the bag, the skills and the journal.
local TURN_SCENES = { "inventory", "skills", "questJournal" }
local PREVIEW_ENDED = "EndCurrentPreview"
local noTurn, turnHooked = false, false
local turns = {}
local keepActions = false
local softEnd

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


-- A key's button is as high as the bar, so that it takes no clicks above it.
local function FitButton(_, button)
    local height = smallBar and SMALL_BAR or GAME_BAR
    button:SetDimensionConstraints(0, height, 0, height)
end

local function StyleBar(style)
    style.nameFont = smallBar and SMALL_NAME_FONT or GAME_NAME_FONT
    style.keyFont = smallBar and SMALL_KEY_FONT or GAME_KEY_FONT
    style.resizeToFitPadding = smallBar and SMALL_PADDING or GAME_PADDING
end

local function FitKeyBar()
    local height = smallBar and SMALL_BAR or GAME_BAR
    StyleBar(KEYBIND_STRIP_STANDARD_STYLE)
    StyleBar(KEYBIND_STRIP_CHAMPION_KEYBOARD_STYLE)
    ZO_KeybindStripControl:SetHeight(height)
    local back = ZO_KeybindStripMungeBackground
    back:SetHeight(height)
    back:GetNamedChild("Texture"):SetHeight(GAME_BAR_ART * height / GAME_BAR)
    -- The keys on screen right now take the new look at once; the rest take it when they come.
    for _, button in pairs(KEYBIND_STRIP.keybinds) do
        if type(button) == "userdata" then KEYBIND_STRIP:SetUpButton(button) end
    end
    KEYBIND_STRIP:UpdateAnchors()
end

-- How much lower the key bar is than the game's: the taller lists use that room.
function QOL.KeyBarSaving()
    return smallBar and GAME_BAR - SMALL_BAR or 0
end

function QOL.RefreshUiKeyBar()
    local want = QOL.SV().uiSmallBar == true
    if want == smallBar or IsInGamepadPreferredMode() then return end
    smallBar = want
    if not barHooked then
        barHooked = true
        SecurePostHook(KEYBIND_STRIP, "SetUpButton", FitButton)
    end
    FitKeyBar()
    QOL.RefitUiLists()
end

-- The camera turn is one part of the scene. Only a scene that had it from the game gets it back.
local function FitTurn(scene, want)
    local has = scene:HasFragment(FRAME_PLAYER_FRAGMENT)
    turns[scene] = turns[scene] or has
    if not turns[scene] or has == want then return end
    if want then
        scene:AddFragment(FRAME_PLAYER_FRAGMENT)
    else
        scene:RemoveFragment(FRAME_PLAYER_FRAGMENT)
    end
end

local function FitTurns(previewing)
    local want = previewing or not noTurn
    for _, name in ipairs(TURN_SCENES) do
        local scene = SCENE_MANAGER:GetScene(name)
        if scene then FitTurn(scene, want) end
    end
end

-- An item shown on the character needs the turn, or the player looks at their own back.
local function OnPreview()
    if noTurn and GetPreviewModeEnabled() then FitTurns(true) end
end

local function OnPreviewEnd()
    if noTurn then FitTurns(false) end
end

function QOL.RefreshUiTurn()
    local want = QOL.SV().uiNoTurn == true
    if want == noTurn then return end
    noTurn = want
    -- Without the game's preview object (a test game) the switch still works, previews get no turn.
    if not turnHooked and ITEM_PREVIEW_KEYBOARD then
        turnHooked = true
        SecurePostHook(ITEM_PREVIEW_KEYBOARD, "SharedPreviewSetup", OnPreview)
        ITEM_PREVIEW_KEYBOARD:RegisterCallback(PREVIEW_ENDED, OnPreviewEnd)
    end
    FitTurns(false)
end

-- The game's part that stops fishing, gathering and siege weapons when a menu opens also ends an
-- interaction that has not begun. This one does only the second, so a key press is not left hanging.
local function SoftEnd()
    if softEnd then return softEnd end
    softEnd = ZO_SceneFragment:New()
    function softEnd:Show()
        EndPendingInteraction()
        self:OnShown()
    end
    return softEnd
end

local function Swap(scene, from, to)
    if not scene:HasFragment(from) then return end
    scene:RemoveFragment(from)
    scene:AddFragment(to)
end

function QOL.RefreshUiActions()
    local want = QOL.SV().uiKeepActions == true
    if want == keepActions then return end
    keepActions = want
    local from, to = END_IN_WORLD_INTERACTIONS_FRAGMENT, SoftEnd()
    if not want then from, to = to, from end
    for _, scene in pairs(SCENE_MANAGER.scenes) do Swap(scene, from, to) end
end

function QOL.InitUiMenus()
    local sv = QOL.SV()
    if sv.uiKeepActions then QOL.RefreshUiActions() end
    if sv.uiNoTurn then QOL.RefreshUiTurn() end
    if sv.uiQuickMenus then QOL.RefreshUiMenus() end
    if sv.uiSmallBar then QOL.RefreshUiKeyBar() end
end
