-- Fury's Quality of Life - small look tweaks. The compass at the top gets a red frame and a soft
-- red glow while you are in combat. Tooltips, pop-up boxes, the frame rate meter and the list windows get a
-- dark back, so that what lies under them does not show through. The space line under the bag and the
-- fence's haggling bonus become short numbers. With a switch off, each has the game's own look.

local QOL = FurysQualityOfLife

local EVENT_NAME = QOL.name .. "UiHud"
local FRAME_PARTS = { "Left", "Center", "Right" }
local RED = { 1, 0.25, 0.2 }
local PLAIN = { 1, 1, 1 }
local GLOW_OUT, GLOW_ALPHA = 14, 0.6
local Glow
local watching = false
local TOOLTIPS = { "ItemTooltip", "PopupTooltip", "InformationTooltip", "GameTooltip", "AbilityTooltip", "SkillTooltip",
    "ComparativeTooltip1", "ComparativeTooltip2" }
-- The frame's border art is this thick: the sheet ends under it.
local FRAME_INSET, METER_INSET = 12, 10
local PERCENT = 100
-- The game's window backgrounds behind the bag, the banks, stores, crafting and the other list windows.
local PANELS = { "ZO_SharedRightPanelBackground", "ZO_SharedRightBackground", "ZO_SharedStatsBackground",
    "ZO_SharedWideRightBackground", "ZO_SharedThinRightBackground" }
local PANEL_INSET = 0
local backs = {}
local dark, dialogsHooked = false, false
local BAG_ICON, BANK_ICON = "EsoUI/Art/Tooltips/icon_bag.dds", "EsoUI/Art/Tooltips/icon_bank.dds"
local SPACE_ICONS = { [INVENTORY_BANK] = BANK_ICON, [INVENTORY_GUILD_BANK] = BANK_ICON, [INVENTORY_HOUSE_BANK] = BANK_ICON }
local SPACE_ICON = 24
local short, shortHooked = false, false

local function ColorCompass(inCombat)
    local color = inCombat and RED or PLAIN
    for _, part in ipairs(FRAME_PARTS) do
        local art = ZO_CompassFrame:GetNamedChild(part)
        if art then art:SetColor(color[1], color[2], color[3]) end
    end
    -- the soft glow around it is made with the first fight, not at login
    if not (inCombat or Glow) then return end
    Glow = Glow or QOL.Theme.Halo(QOL.name .. "Compass", ZO_CompassFrame, GLOW_OUT)
    Glow(inCombat and ZO_ColorDef:New(RED[1], RED[2], RED[3], GLOW_ALPHA) or nil)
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

-- A black sheet in the lowest layer: it lies under the frame's own see-through art, or right on it.
local function Back(host, frame, inset)
    local back = backs[host]
    if not back then
        back = WINDOW_MANAGER:CreateControl(host:GetName() .. "FuryBack", host, CT_TEXTURE)
        -- Taller lists stretches every other child of a window background: this one fills it by itself
        back.furyBack = true
        -- a tooltip sizes itself to what is in it: the sheet must not count, or the two chase each other
        back:SetExcludeFromResizeToFitExtents(true)
        back:SetDrawLayer(DL_BACKGROUND)
        back:SetAnchor(TOPLEFT, frame, TOPLEFT, inset, inset)
        back:SetAnchor(BOTTOMRIGHT, frame, BOTTOMRIGHT, -inset, -inset)
        backs[host] = back
    end
    back:SetColor(0, 0, 0, QOL.SV().uiDarkLevel / PERCENT)
    back:SetHidden(false)
end

local function FramedBack(host)
    local frame = host and host:GetNamedChild("BG")
    if frame then Back(host, frame, FRAME_INSET) end
end

-- A pop-up box is the game's shared one or a window of its own: it gets its back when it opens.
local function OnDialog(name)
    local info = ESO_Dialogs[name]
    if not dark or IsInGamepadPreferredMode() or type(info) ~= "table" then return end
    FramedBack(info.customControl and ZO_Eval(info.customControl) or ZO_Dialog1)
end

function QOL.RefreshUiDark()
    dark = QOL.SV().uiDarkBacks == true
    local level = QOL.SV().uiDarkLevel / PERCENT
    for _, back in pairs(backs) do
        back:SetHidden(not dark)
        back:SetColor(0, 0, 0, level)
    end
    if not dark then return end
    for _, name in ipairs(TOOLTIPS) do FramedBack(GetControl(name)) end
    Back(ZO_PerformanceMeters, ZO_PerformanceMeters, METER_INSET)
    for _, name in ipairs(PANELS) do
        local panel = GetControl(name)
        if panel then Back(panel, panel, PANEL_INSET) end
    end
    if dialogsHooked then return end
    dialogsHooked = true
    SecurePostHook("ZO_Dialogs_ShowDialog", OnDialog)
end

-- Short numbers under the bag and the banks: "(bag) 150 / 210" for the space line, "+10%" for the fence's
-- haggling bonus. The game fills both texts itself, so they are replaced right after it did.
local function SlotType(inventory, key)
    local kind = inventory[key]
    if type(kind) == "function" then return kind() end
    return kind
end

local function ShortSpace(label, manager, slotType)
    if not (label and slotType) then return end
    local used, all = manager:GetNumSlots(slotType)
    local text = string.format("%s %d / %d", zo_iconFormat(SPACE_ICONS[slotType] or BAG_ICON, SPACE_ICON, SPACE_ICON), used, all)
    label:SetText(used < all and text or ZO_ERROR_COLOR:Colorize(text))
end

local function OnFreeSlots(manager, inventoryType)
    local inventories = short and manager.inventories
    local inventory = inventories and inventories[inventoryType]
    if not inventory then return end
    ShortSpace(inventory.freeSlotsLabel, manager, SlotType(inventory, "freeSlotType"))
    ShortSpace(inventory.altFreeSlotsLabel, manager, SlotType(inventory, "altFreeSlotType"))
end

local function OnHaggling(_, skillLevel)
    local label = GetControl("ZO_PlayerInventoryInfoBar", "AltMoney")
    if short and label and skillLevel > 0 then label:SetText(string.format("+%d%%", skillLevel)) end
end

function QOL.RefreshUiShort()
    short = QOL.SV().uiShortFooter == true
    if not (short or shortHooked) then return end
    if not shortHooked then
        shortHooked = true
        SecurePostHook(PLAYER_INVENTORY, "UpdateFreeSlots", OnFreeSlots)
        SecurePostHook(FENCE_KEYBOARD, "UpdateHagglingLabel", OnHaggling)
    end
    -- the game writes its own text again, then the hook above shortens it or leaves it
    for inventoryType, inventory in pairs(PLAYER_INVENTORY.inventories or {}) do
        if inventory.freeSlotsLabel then PLAYER_INVENTORY:UpdateFreeSlots(inventoryType) end
    end
end

function QOL.InitUiHud()
    local sv = QOL.SV()
    if sv.uiCompassRed then QOL.RefreshUiCompass() end
    if sv.uiDarkBacks then QOL.RefreshUiDark() end
    if sv.uiShortFooter then QOL.RefreshUiShort() end
end
