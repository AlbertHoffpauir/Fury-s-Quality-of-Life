-- Fury's Quality of Life - UI tweaks: taller lists and slimmer rows. The game's bag, bank, store and
-- crafting windows all hang on one shared background, so making that one taller makes all of them
-- taller. Rows get slimmer through the game's own "row height" call. Off means off: nothing is
-- changed until a switch is on, and turning it off puts the game's own sizes back.

local QOL = FurysQualityOfLife

local EVENT_NAME = QOL.name .. "UiLists"
local GAME_ROW = 52
local GAME_PANEL_HEIGHT, GAME_PANEL_Y = 750, 20
local ART_SIZE, ART_X, ART_Y = 1024, -65, -75
local ROOM_ABOVE, ROOM_BELOW = 140, 120
local ICON_MAX, ICON_MARGIN, ICON_X = 40, 8, 70
local STATUS_SIZE = 32
local GAME_FONT, SLIM_FONT = "ZoFontGameShadow", "$(BOLD_FONT)|$(KB_15)|soft-shadow-thin"
local SLIM_FONT_UNDER = 48

local rowHeight = GAME_ROW
local watched = {}
local tall, resizing, stillIcons = false, false, false
local MENU_ROW, MENU_X = ZO_SCENE_MENU_HEIGHT, -40
local shortTop = false

-- The shared background
local function FitPanel()
    local panel = ZO_SharedRightPanelBackground
    local height = GuiRoot:GetHeight() - ROOM_ABOVE - ROOM_BELOW
    local grow = tall and height > GAME_PANEL_HEIGHT
    panel:ClearAnchors()
    if grow then
        panel:SetAnchor(TOPRIGHT, GuiRoot, TOPRIGHT, 0, ROOM_ABOVE)
        panel:SetAnchor(BOTTOMRIGHT, GuiRoot, BOTTOMRIGHT, 0, -ROOM_BELOW)
    else
        height = GAME_PANEL_HEIGHT
        panel:SetAnchor(RIGHT, GuiRoot, RIGHT, 0, GAME_PANEL_Y)
        panel:SetHeight(height)
    end
    local stretch = height / GAME_PANEL_HEIGHT
    local art = panel:GetNamedChild("Left")
    art:SetDimensions(ART_SIZE, ART_SIZE * stretch)
    art:ClearAnchors()
    art:SetAnchor(TOPLEFT, panel, TOPLEFT, ART_X, ART_Y * stretch)
end

local function WatchScreenSize(on)
    if on == resizing then return end
    resizing = on
    if on then
        EVENT_MANAGER:RegisterForEvent(EVENT_NAME, EVENT_SCREEN_RESIZED, FitPanel)
    else
        EVENT_MANAGER:UnregisterForEvent(EVENT_NAME, EVENT_SCREEN_RESIZED)
    end
end

-- One row: the icon, the status icon and the name follow the row's height.
local function FitRow(row)
    if (row.furyRowHeight or GAME_ROW) == rowHeight then return end
    row.furyRowHeight = rowHeight
    row:SetHeight(rowHeight)
    local icon = row:GetNamedChild("Button")
    if icon then
        local size = zo_min(ICON_MAX, rowHeight - ICON_MARGIN)
        icon:SetDimensions(size, size)
        icon:ClearAnchors()
        icon:SetAnchor(CENTER, row, TOPLEFT, ICON_X, rowHeight / 2)
    end
    local status = row:GetNamedChild("Status")
    if status then
        status:ClearAnchors()
        status:SetAnchor(TOPLEFT, row, TOPLEFT, 0, (rowHeight - STATUS_SIZE) / 2)
    end
    local name = row:GetNamedChild("Name")
    if name then name:SetFont(rowHeight < SLIM_FONT_UNDER and SLIM_FONT or GAME_FONT) end
end

-- A list's row type is watched once: from then on each row is fitted when the game fills it.
local function Watch(list, typeId)
    local dataType = ZO_ScrollList_GetDataTypeTable(list, typeId)
    if not dataType or dataType.furyWatched then return end
    dataType.furyWatched = true
    local fill = dataType.setupCallback
    dataType.setupCallback = function(row, ...)
        fill(row, ...)
        FitRow(row)
    end
    watched[#watched + 1] = { list = list, typeId = typeId }
end

local function WatchGameRows(list)
    -- A game window that builds its list at its first opening has none yet.
    if not list then return end
    for typeId, dataType in pairs(list.dataTypes) do
        if dataType.height == GAME_ROW then Watch(list, typeId) end
    end
end

-- The quickslot window builds its list the first time it opens: its rows are watched then.
local function WatchQuickslots()
    if QUICKSLOT_KEYBOARD.list then
        WatchGameRows(QUICKSLOT_KEYBOARD.list)
        return
    end
    SecurePostHook(QUICKSLOT_KEYBOARD, "OnDeferredInitialize", function(window)
        local first = #watched + 1
        WatchGameRows(window.list)
        if rowHeight == GAME_ROW then return end
        for i = first, #watched do
            ZO_ScrollList_UpdateDataTypeHeight(window.list, watched[i].typeId, rowHeight)
        end
    end)
end

-- In the bag lists only the game's own item rows: other addons add rows of their own there.
local function WatchAll()
    for _, inventory in pairs(PLAYER_INVENTORY.inventories) do
        if inventory.listView then Watch(inventory.listView, inventory.listDataType) end
    end
    local windows = { STORE_WINDOW, BUY_BACK_WINDOW, REPAIR_WINDOW, ENCHANTING.inventory,
        SMITHING.refinementPanel.inventory, SMITHING.improvementPanel.inventory, SMITHING.deconstructionPanel.inventory,
        UNIVERSAL_DECONSTRUCTION.deconstructionPanel.inventory }
    for _, window in ipairs(windows) do WatchGameRows(window.list) end
    WatchQuickslots()
end

local function SetRowHeight(height)
    if height == rowHeight then return end
    if #watched == 0 then WatchAll() end
    rowHeight = height
    for _, entry in ipairs(watched) do
        ZO_ScrollList_UpdateDataTypeHeight(entry.list, entry.typeId, height)
        ZO_ScrollList_Commit(entry.list)
    end
end

-- The game grows an item's icon while the mouse is on it. This sets it straight back.
local function KeepIconsStill()
    if stillIcons then return end
    stillIcons = true
    SecurePostHook("ZO_InventorySlot_SetControlScaledUp", function(control, scaledUp)
        if scaledUp and control and QOL.SV().uiIconStill then
            ZO_InventorySlot_SetControlScaledUp(control, false, true)
        end
    end)
end

-- The bag's title row (ITEMS and its tabs) sits inside the window, above the filter icons. This lifts it
-- to just above the window and moves the rest up into its place, through the game's own layout values.
local function FitTop()
    local lift = shortTop and MENU_ROW or 0
    local layout = BACKPACK_MENU_BAR_LAYOUT_FRAGMENT
    layout:SetLayoutValue("inventoryTopOffsetY", MENU_ROW - lift)
    layout:SetLayoutValue("inventoryFilterDividerTopOffsetY", DEFAULT_INVENTORY_FILTER_DIVIDER_TOP_OFFSET_Y - lift)
    ZO_PlayerInventoryMenu:ClearAnchors()
    ZO_PlayerInventoryMenu:SetAnchor(TOPRIGHT, ZO_SharedRightPanelBackground, TOPRIGHT, MENU_X, -lift)
    -- The game lays the bag out again only when it thinks the layout is new.
    PLAYER_INVENTORY.appliedLayout = nil
end

function QOL.RefreshUiLists()
    local sv = QOL.SV()
    local wantTall = sv.uiTallLists == true
    if wantTall ~= tall then
        tall = wantTall
        FitPanel()
        WatchScreenSize(tall)
    end
    SetRowHeight(sv.uiSlimRows and sv.uiRowHeight or GAME_ROW)
    if sv.uiIconStill then KeepIconsStill() end
    if (sv.uiShortTop == true) ~= shortTop then
        shortTop = sv.uiShortTop == true
        FitTop()
    end
end

-- Waits for the first loading screen to end, so that every addon has set up its own rows first.
function QOL.InitUiLists()
    local sv = QOL.SV()
    if not (sv.uiTallLists or sv.uiSlimRows or sv.uiIconStill or sv.uiShortTop) then return end
    EVENT_MANAGER:RegisterForEvent(EVENT_NAME .. "Start", EVENT_PLAYER_ACTIVATED, function()
        EVENT_MANAGER:UnregisterForEvent(EVENT_NAME .. "Start", EVENT_PLAYER_ACTIVATED)
        QOL.RefreshUiLists()
    end)
end
