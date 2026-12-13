-- Fury's Quality of Life - side panel (2026.12.12.01, one Assistant and one Companion button 2026.12.12.02,
-- load fix 2026.12.12.03)
-- Idea from Bandits User Interface by secretrob and Hoft (credited on the ESOUI page and in the
-- README). Our own code.
--
-- A small upright bar of four buttons on the game screen: Assistant (a menu of the kinds you own:
-- banker, merchant, ragpicker, armorer, smuggler), Companion (a menu of the companions you own),
-- your group finder role (click to pick another), and normal or veteran (click to switch, when
-- you are allowed to).
-- The buttons work with the mouse cursor out (the game's "show cursor" key, or any menu key).
-- Nothing runs while it is off.

local QOL = FurysQualityOfLife

local NAME = QOL.name .. "SidePanel"
local PREFIX = "FurysQualityOfLife_SidePanel"

local SIZE = 31                  -- 2026.12.12.06: 30% smaller (was 44, gap 6, pad 7)
local GAP = 4
local PAD = 5
local DIM = 0.35
local PLAYER = GAMEPLAY_ACTOR_CATEGORY_PLAYER

local piece
local buttons = {}
local listening = false

local function Bold(text)
    return "|c5CC2FF" .. text .. "|r"
end

------------------------------------------------------------------------------
-- Buttons
------------------------------------------------------------------------------
local function MakeButton(index, onClick, tip)
    local T = QOL.Theme
    local name = PREFIX .. "Button" .. index
    local button = WINDOW_MANAGER:CreateControl(name, piece.body, CT_BUTTON)
    button:SetDimensions(SIZE, SIZE)
    button:SetAnchor(TOP, piece.body, TOP, 0, PAD + (index - 1) * (SIZE + GAP))
    local frame = T.Rect(name .. "Frame", button, T.EDGE, DL_BACKGROUND, 1)
    frame:SetAnchorFill(button)
    local back = T.Rect(name .. "Back", button, T.PANEL, DL_BACKGROUND, 2)
    back:SetAnchor(TOPLEFT, button, TOPLEFT, 1, 1)
    back:SetAnchor(BOTTOMRIGHT, button, BOTTOMRIGHT, -1, -1)
    local icon = WINDOW_MANAGER:CreateControl(name .. "Icon", button, CT_TEXTURE)
    icon:SetAnchor(TOPLEFT, button, TOPLEFT, 3, 3)
    icon:SetAnchor(BOTTOMRIGHT, button, BOTTOMRIGHT, -3, -3)
    icon:SetDrawLevel(3)
    local entry = { control = button, frame = frame, icon = icon }
    button:SetHandler("OnMouseEnter", function(self)
        T.Paint(frame, T.VIOLET)
        T.ShowTip(self, tip(entry))
    end)
    button:SetHandler("OnMouseExit", function()
        T.Paint(frame, T.EDGE)
        T.HideTip()
    end)
    button:SetHandler("OnClicked", function(self)
        if piece.Moving() then return end
        onClick(entry, self)
    end)
    piece.DragFrom(button)
    buttons[#buttons + 1] = entry
    return entry
end

-- Assistant and Companion buttons (2026.12.12.02): the icon of the one you have out; click for a
-- menu of every one you own (read from the game's collections, so new ones show up by
-- themselves). Pick one to summon it; picking the one that is out sends it away. The game says
-- why when one can't be summoned where you are.
-- After a pick, put the cursor away and go back to the game (as the game's own summon does).
-- Not while Move my windows is on: that keeps the cursor for dragging.
local function BackToGame()
    if QOL.IsMoving and QOL.IsMoving() then return end
    QOL.Theme.BackToGame()
end

local function Picker(categoryType, title, noneIcon, noneText)
    local picker = {}
    function picker.Out()
        if categoryType == COLLECTIBLE_CATEGORY_TYPE_COMPANION then
            if not (HasActiveCompanion() or HasPendingCompanion()) then return 0 end
            local id = GetCompanionCollectibleId(GetActiveCompanionDefId())
            if id ~= 0 then return id end
        end
        return GetActiveCollectibleByType(categoryType, PLAYER)
    end
    function picker.Owned()
        local list = {}
        for i = 1, GetTotalCollectiblesByCategoryType(categoryType) do
            local id = GetCollectibleIdFromType(categoryType, i)
            if id and id ~= 0 and IsCollectibleUnlocked(id) then
                list[#list + 1] = { id = id, name = zo_strformat("<<1>>", GetCollectibleName(id)) }
            end
        end
        table.sort(list, function(a, b) return zo_strlower(a.name) < zo_strlower(b.name) end)   -- A to Z
        return list
    end
    function picker.Paint(entry)
        local out = picker.Out()
        entry.icon:SetTexture(out ~= 0 and GetCollectibleIcon(out) or noneIcon)
        entry.control:SetAlpha(#picker.Owned() > 0 and 1 or DIM)
    end
    function picker.Tip()
        local out = picker.Out()
        local text = Bold(title)
        if out ~= 0 then
            text = text .. "\nOut now: " .. zo_strformat("<<1>>", GetCollectibleName(out)) .. "."
        else
            text = text .. "\nNone out."
        end
        if #picker.Owned() == 0 then return text .. "\n" .. noneText end
        return text .. "\nClick to pick one. Picking the one that is out sends it away."
    end
    function picker.Click(_, control)
        local list = picker.Owned()
        if #list == 0 then return end
        QOL.Theme.HideTip()
        local out = picker.Out()
        ClearMenu()
        for _, item in ipairs(list) do
            local label = zo_iconTextFormat(GetCollectibleIcon(item.id), 24, 24, item.name)
            if item.id == out then label = label .. " (send away)" end
            AddMenuItem(label, function() UseCollectible(item.id, PLAYER); BackToGame() end)
        end
        ShowMenu(control)
    end
    return picker
end

-- Assistant button: the menu lists the KINDS you own (banker, merchant, ...). Picking a kind
-- summons your assistant of that kind (the one picked in the settings, else the first you own);
-- picking the kind that is out sends it away. An assistant the game added after these lists
-- were made still shows, under its own name.
QOL.ASSISTANTS = {   -- A to Z (2026.12.12.07)
    { key = "armorer",   title = "Armorer",   ids = { 9745, 10618, 11876, 13518 } },
    { key = "banker",    title = "Banker",    ids = { 267, 6376, 8994, 9743, 11097, 12413 } },
    { key = "merchant",  title = "Merchant",  ids = { 301, 6378, 8995, 9744, 11059, 12414 } },
    { key = "ragpicker", title = "Ragpicker (deconstruction)", ids = { 10184, 10617, 11877, 14018 } },
    { key = "smuggler",  title = "Smuggler (fence and launder)", ids = { 300, 14204 } },
}

local function OwnedOfKind(kind)
    local picked = QOL.SV()["panel_" .. kind.key]
    if picked and picked ~= 0 and IsCollectibleUnlocked(picked) then return picked end
    for _, id in ipairs(kind.ids) do
        if IsCollectibleUnlocked(id) then return id end
    end
    return nil
end

local ASSISTANT = Picker(COLLECTIBLE_CATEGORY_TYPE_ASSISTANT, "Assistant", "/esoui/art/icons/mapkey/mapkey_bank.dds",
    "You don't own an assistant yet. They come from the Crown Store and some events.")

-- The menu: one line per kind you own, then any owned assistant that is in none of the kinds.
function ASSISTANT.Click(_, control)
    local known, lines = {}, {}
    for _, kind in ipairs(QOL.ASSISTANTS) do
        for _, id in ipairs(kind.ids) do known[id] = true end
        local id = OwnedOfKind(kind)
        if id then lines[#lines + 1] = { id = id, name = kind.title } end
    end
    for _, item in ipairs(ASSISTANT.Owned()) do
        if not known[item.id] then lines[#lines + 1] = item end
    end
    if #lines == 0 then return end
    table.sort(lines, function(a, b) return zo_strlower(a.name) < zo_strlower(b.name) end)   -- A to Z
    QOL.Theme.HideTip()
    local out = ASSISTANT.Out()
    ClearMenu()
    for _, line in ipairs(lines) do
        local label = zo_iconTextFormat(GetCollectibleIcon(line.id), 24, 24, line.name)
        if line.id == out then label = label .. " (send away)" end
        AddMenuItem(label, function() UseCollectible(line.id, PLAYER); BackToGame() end)
    end
    ShowMenu(control)
end

local assistantTip = ASSISTANT.Tip
function ASSISTANT.Tip()
    return assistantTip() .. "\nWhich banker, merchant and so on: Quality of Life settings > Side panel."
end

local COMPANION = Picker(COLLECTIBLE_CATEGORY_TYPE_COMPANION, "Companion", "EsoUI/Art/Companion/Keyboard/companion_character_up.dds",
    "You don't have a companion yet.")

-- Group finder role: the role's own icon; click for a short menu.
local ROLES = { LFG_ROLE_TANK, LFG_ROLE_HEAL, LFG_ROLE_DPS }

local function PaintRole(entry)
    local role = GetSelectedLFGRole()
    entry.icon:SetTexture(ZO_GetKeyboardRoleIcon(role) or ZO_GetKeyboardRoleIcon(LFG_ROLE_DPS))
    entry.control:SetAlpha(CanUpdateSelectedLFGRole() and 1 or DIM)
end

local function RoleTip()
    local text = Bold("Group finder role") .. "\nNow: " .. GetString("SI_LFGROLE", GetSelectedLFGRole()) .. ". Click to pick another."
    if not CanUpdateSelectedLFGRole() then text = text .. "\nIt can't be changed right now (for example while you are queued)." end
    return text
end

local function ClickRole(entry, control)
    if not CanUpdateSelectedLFGRole() then return end
    QOL.Theme.HideTip()
    ClearMenu()
    for _, role in ipairs(ROLES) do
        local label = zo_iconTextFormat(ZO_GetKeyboardRoleIcon(role), 24, 24, GetString("SI_LFGROLE", role))
        AddMenuItem(label, function()
            UpdateSelectedLFGRole(role)
            PaintRole(entry)
            BackToGame()
        end)
    end
    ShowMenu(control)
end

-- Normal or veteran: the game's own difficulty icon.
local function IsVeteran()
    return ZO_GetEffectiveDungeonDifficulty() == DUNGEON_DIFFICULTY_VETERAN
end

local function CanSwitch()
    local can = CanPlayerChangeGroupDifficulty()
    return can and CanUnitGainChampionPoints("player")
end

local function PaintDifficulty(entry)
    entry.icon:SetTexture(ZO_GetKeyboardDungeonDifficultyIcon(ZO_GetEffectiveDungeonDifficulty()))
    entry.control:SetAlpha(CanSwitch() and 1 or DIM)
end

local function DifficultyTip()
    local now = IsVeteran() and "Veteran" or "Normal"
    local other = IsVeteran() and "Normal" or "Veteran"
    local text = Bold("Dungeon difficulty") .. "\nNow: " .. now .. ". Click for " .. other .. "."
    if not CanUnitGainChampionPoints("player") then
        text = text .. "\nVeteran needs level 50."
    elseif not CanPlayerChangeGroupDifficulty() then
        text = text .. "\nOnly the group leader can change it, and not inside a dungeon."
    end
    return text
end

local function ClickDifficulty(entry)
    if not CanSwitch() then return end
    SetVeteranDifficulty(not IsVeteran())
    PaintDifficulty(entry)
    BackToGame()
end

------------------------------------------------------------------------------
-- The panel
------------------------------------------------------------------------------
local function PaintAll()
    for _, entry in ipairs(buttons) do entry.paint(entry) end
end

local function Make()
    piece = QOL.HudPiece(PREFIX, { x = "panelX", y = "panelY", move = "panelMove" }, { RIGHT, RIGHT, -18, -60 })
    local count = 4
    piece.win:SetDimensions(SIZE + 2 * PAD, PAD * 2 + count * SIZE + (count - 1) * GAP)
    piece.DragFrom(piece.body)
    local assistant = MakeButton(1, function(...) ASSISTANT.Click(...) end, function() return ASSISTANT.Tip() end)
    assistant.paint = ASSISTANT.Paint
    local companion = MakeButton(2, COMPANION.Click, COMPANION.Tip)
    companion.paint = COMPANION.Paint
    local role = MakeButton(3, ClickRole, RoleTip)
    role.paint = PaintRole
    local difficulty = MakeButton(4, ClickDifficulty, DifficultyTip)
    difficulty.paint = PaintDifficulty
    -- a light back behind the buttons, so the bar reads as one piece
    local back = QOL.Theme.Rect(PREFIX .. "Back", piece.body, QOL.Theme.PANEL, DL_BACKGROUND, 0)
    back:SetAnchorFill(piece.body)
    back:SetAlpha(0.6)
end

-- 2026.12.12.08: no event fires when you change your role outside a group, so the call that
-- changes it is watched (once, the first time this turns on; it does nothing while off).
local roleHooked = false

local function Listen(on)
    if on == listening then return end
    listening = on
    local E = EVENT_MANAGER
    if on and not roleHooked then
        roleHooked = true
        SecurePostHook(_G, "UpdateSelectedLFGRole", function()
            if listening then PaintAll() end
        end)
    end
    if on then
        E:RegisterForEvent(NAME, EVENT_COLLECTIBLE_UPDATED, PaintAll)
        E:RegisterForEvent(NAME, EVENT_VETERAN_DIFFICULTY_CHANGED, PaintAll)
        E:RegisterForEvent(NAME, EVENT_GROUP_VETERAN_DIFFICULTY_CHANGED, PaintAll)
        E:RegisterForEvent(NAME, EVENT_GROUP_MEMBER_ROLE_CHANGED, PaintAll)
        E:RegisterForEvent(NAME, EVENT_GROUP_UPDATE, PaintAll)
        E:RegisterForEvent(NAME, EVENT_LEADER_UPDATE, PaintAll)
        E:RegisterForEvent(NAME, EVENT_PLAYER_ACTIVATED, PaintAll)
        E:RegisterForEvent(NAME, EVENT_ACTIVE_COMPANION_STATE_CHANGED, PaintAll)
        ZO_ACTIVITY_FINDER_ROOT_MANAGER:RegisterCallback("OnActivityFinderStatusUpdate", PaintAll)
    else
        for _, event in ipairs({ EVENT_COLLECTIBLE_UPDATED, EVENT_VETERAN_DIFFICULTY_CHANGED,
            EVENT_GROUP_VETERAN_DIFFICULTY_CHANGED, EVENT_GROUP_MEMBER_ROLE_CHANGED, EVENT_GROUP_UPDATE,
            EVENT_LEADER_UPDATE, EVENT_PLAYER_ACTIVATED, EVENT_ACTIVE_COMPANION_STATE_CHANGED }) do
            E:UnregisterForEvent(NAME, event)
        end
        ZO_ACTIVITY_FINDER_ROOT_MANAGER:UnregisterCallback("OnActivityFinderStatusUpdate", PaintAll)
    end
end

function QOL.RefreshSidePanel()
    local sv = QOL.SV()
    Listen(sv.panelOn)
    if not sv.panelOn then
        if piece then piece.Show(false) end
        return
    end
    if not piece then Make() end
    piece.Place()
    piece.body:SetMouseEnabled(piece.Moving())
    PaintAll()
    piece.Show(true)
end

function QOL.InitSidePanel()
    if QOL.SV().panelOn then QOL.RefreshSidePanel() end
end

-- The settings' "which one" lists (2026.12.12.05): only the ones you own. The lists are shared
-- tables, filled again each time the settings open (the game only knows what you own after login).
-- With one or none of a kind, its list is greyed out: there is nothing to choose.
QOL.assistantChoices = {}
for _, kind in ipairs(QOL.ASSISTANTS) do
    QOL.assistantChoices[kind.key] = { names = { "First one I own" }, values = { 0 } }
end

function QOL.FillAssistantChoices()
    for _, kind in ipairs(QOL.ASSISTANTS) do
        local list = QOL.assistantChoices[kind.key]
        for i = #list.names, 2, -1 do list.names[i] = nil; list.values[i] = nil end
        local owned = {}
        for _, id in ipairs(kind.ids) do
            if IsCollectibleUnlocked(id) then
                owned[#owned + 1] = { id = id, name = zo_strformat("<<1>>", GetCollectibleName(id)) }
            end
        end
        -- "First one I own" stays on top, the rest A to Z
        table.sort(owned, function(a, b) return zo_strlower(a.name) < zo_strlower(b.name) end)
        for _, item in ipairs(owned) do
            list.names[#list.names + 1] = item.name
            list.values[#list.values + 1] = item.id
        end
    end
end
