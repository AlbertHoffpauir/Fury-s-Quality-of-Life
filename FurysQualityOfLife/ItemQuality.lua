-- Fury's Quality of Life - UI tweaks: item quality. A mark beside the item names in the game's lists, a quality
-- line in item tooltips, and other quality colors with a set for each type of color blindness. Off means off:
-- no list, tooltip or color is touched until the switch is on.

local QOL = FurysQualityOfLife
local Text = GetString

local EVENT_NAME = QOL.name .. "ItemQuality"
local START_WAIT_MS = 100
local LOWEST, HIGHEST = ITEM_DISPLAY_QUALITY_TRASH, ITEM_DISPLAY_QUALITY_MYTHIC_OVERRIDE
local ROMAN = { [0] = "0", "I", "II", "III", "IV", "V", "VI" }
local STAR, LIST_STAR, TIP_STAR = "EsoUI/Art/Collections/Favorite_StarOnly.dds", 14, 20
-- How far the game's bright and dim quality colors are from the plain one.
local BRIGHTER, DIMMER = 0.15, -0.25

-- Worn, normal, fine, superior, epic, legendary, mythic. false: the game's own color. Chosen by how far apart they
-- stay in a simulation of that type of color blindness (docs/CODE-NOTES.md).
local SETS = {
    blueBlind = { "9A9A9A", "FFFFFF", "29846E", "7CE1C8", "AF28EC", "FFC814", "E94046" },
    generic = { false, false, false, false, "008038", "FF2121", false },
    greenBlind = { "888888", "FFFFFF", "1A7D33", "82C7FF", "8A5EE0", "FFF570", "EE6420" },
    noColor = { "6D6D6D", "828282", "28B10D", "73B2FF", "E2B6FF", "F4DE7B", "FFF5EC" },
    redBlind = { "8D8D8D", "FFFFFF", "169F1C", "92A7FF", "C92EAA", "FFF52C", "CA3C39" },
}

QOL.QUALITY_NUMERALS = ROMAN

local lists, hooked = {}, {}
local listsWatched, tipsWatched, painted = false, false, false
local gameShades = {}

-- Colors

local function SetHex(quality)
    local sv = QOL.SV()
    if sv.itemQualitySet == "own" then return sv.itemQualityOwn and sv.itemQualityOwn[quality] end
    local set = SETS[sv.itemQualitySet]
    return set and set[quality + 1]
end

-- The color of a quality in the chosen set, whether the feature is on or not.
function QOL.QualityColor(quality)
    local hex = SetHex(quality)
    if hex then return ZO_ColorDef:New(hex):UnpackRGB() end
    local r, g, b = GetInterfaceColor(INTERFACE_COLOR_TYPE_ITEM_QUALITY_COLORS, quality)
    return r, g, b
end

-- A color picked by hand: the set on show becomes the player's own, with this one color changed.
function QOL.SetQualityColor(quality, r, g, b)
    local hex = ZO_ColorDef:New(r, g, b):ToHex()
    if hex == ZO_ColorDef:New(QOL.QualityColor(quality)):ToHex() then return end
    local sv = QOL.SV()
    local own = {}
    for each = LOWEST, HIGHEST do own[each] = SetHex(each) or nil end
    own[quality] = hex
    sv.itemQualityOwn, sv.itemQualitySet = own, "own"
    QOL.RefreshItemQuality()
end

local function Shade(color, r, g, b, by)
    color:SetRGB(zo_saturate(r + by), zo_saturate(g + by), zo_saturate(b + by))
end

local function KeepGameShades()
    for quality = LOWEST, HIGHEST do
        gameShades[quality] = { plain = { GetItemQualityColor(quality):UnpackRGB() },
            bright = { GetBrightItemQualityColor(quality):UnpackRGB() }, dim = { GetDimItemQualityColor(quality):UnpackRGB() } }
    end
end

-- The game keeps one color object per quality and every list, store and addon reads that one: changing the
-- object is enough, and the game's own functions stay as they are.
local function PaintQuality(quality, on)
    local plain, bright, dim = GetItemQualityColor(quality), GetBrightItemQualityColor(quality), GetDimItemQualityColor(quality)
    if on and SetHex(quality) then
        local r, g, b = QOL.QualityColor(quality)
        plain:SetRGB(r, g, b)
        Shade(bright, r, g, b, BRIGHTER)
        Shade(dim, r, g, b, DIMMER)
        return
    end
    local game = gameShades[quality]
    plain:SetRGB(unpack(game.plain))
    bright:SetRGB(unpack(game.bright))
    dim:SetRGB(unpack(game.dim))
end

local function PaintColors()
    local sv = QOL.SV()
    local on = sv.itemQuality and sv.itemQualitySet ~= "game"
    if not (on or painted) then return end
    if not painted then KeepGameShades() end
    painted = true
    for quality = LOWEST, HIGHEST do PaintQuality(quality, on) end
end

-- Marks in lists

local function MarkOf(quality, starSize)
    local kind = QOL.SV().itemQualityMark
    if kind == "roman" then return ROMAN[quality] end
    if kind == "number" then return tostring(quality) end
    if kind == "stars" and quality > 0 then
        return string.rep(zo_iconFormatInheritColor(STAR, starSize, starSize), quality)
    end
end

local function Marked(text, quality)
    local sv = QOL.SV()
    local mark = sv.itemQuality and quality and MarkOf(quality, LIST_STAR)
    if not mark then return text end
    if sv.itemQualityPlace == "after" then return text .. "  " .. mark end
    return mark .. "  " .. text
end

-- Quest items, leads, collectibles and money have no item quality, even when their row says so.
local function IsItem(list, data)
    if data.isQuest or data.questIndex or data.entryType == STORE_ENTRY_TYPE_ANTIQUITY_LEAD then
        return false
    end
    if list == LOOT_WINDOW.list and data.itemType ~= LOOT_TYPE_ITEM then return false end
    return type(data.filterData) ~= "table" or data.filterData[1] ~= ITEMFILTERTYPE_COLLECTIBLE
end

local function RowQuality(list, data)
    if type(data) ~= "table" or not IsItem(list, data) then return end
    local quality = data.displayQuality or data.quality
    if type(quality) == "number" and quality >= LOWEST and quality <= HIGHEST then return quality end
end

-- A row is used for one item after another, and it may still show our own text when a setting changes.
local function MarkRow(list, row, data)
    local name = row:GetNamedChild("Name")
    if not name or name:GetType() ~= CT_LABEL then return end
    local quality = RowQuality(list, data)
    if not (quality or name.furyMarked) then return end
    local text = name:GetText()
    if text == name.furyMarked then text = name.furyPlain end
    name:SetText(Marked(text, quality))
    name.furyPlain, name.furyMarked = text, name:GetText()
    return name, quality
end

local function RepaintRow(list, row, data)
    local name, quality = MarkRow(list, row, data)
    if quality then name:SetColor(GetItemQualityColor(quality):UnpackRGBA()) end
end

local function WatchList(list)
    -- A game window that builds its list at its first opening has none yet.
    if not list then return end
    lists[list] = true
    for _, dataType in pairs(list.dataTypes) do
        if not hooked[dataType] and dataType.setupCallback then
            hooked[dataType] = true
            SecurePostHook(dataType, "setupCallback", function(row, data) MarkRow(list, row, data) end)
        end
    end
end

local function WatchGuildStore()
    WatchList(TRADING_HOUSE.searchResultsList)
    WatchList(TRADING_HOUSE.postedItemsList)
end

local function WatchLists()
    if listsWatched then return end
    listsWatched = true
    for _, inventory in pairs(PLAYER_INVENTORY.inventories) do WatchList(inventory.listView) end
    local windows = { LOOT_WINDOW, STORE_WINDOW, BUY_BACK_WINDOW, REPAIR_WINDOW, QUICKSLOT_KEYBOARD, COMPANION_EQUIPMENT_KEYBOARD,
        ENCHANTING.inventory, ALCHEMY.inventory, SMITHING.refinementPanel.inventory, SMITHING.improvementPanel.inventory,
        SMITHING.deconstructionPanel.inventory, UNIVERSAL_DECONSTRUCTION.deconstructionPanel.inventory,
        PROVISIONER.filletPanel.inventory }
    for _, window in ipairs(windows) do WatchList(window.list) end
    WatchGuildStore()
    SecurePostHook(TRADING_HOUSE, "RunInitialSetup", WatchGuildStore)
    SecurePostHook(QUICKSLOT_KEYBOARD, "OnDeferredInitialize", function(window) WatchList(window.list) end)
end

-- Only our own marks and the color: the game's own row code is not run from here.
local function RefreshRows()
    for list in pairs(lists) do
        ZO_ScrollList_RefreshVisible(list, nil, function(row, data) RepaintRow(list, row, data) end)
    end
end

-- The line in tooltips

local function AddQualityLine(tooltip, link)
    local sv = QOL.SV()
    if not (sv.itemQuality and sv.itemQualityTip) or link == "" or GetLinkType(link) ~= LINK_TYPE_ITEM then
        return
    end
    local quality = GetItemLinkDisplayQuality(link)
    local words = Text("SI_ITEMDISPLAYQUALITY", quality)
    local mark = MarkOf(quality, TIP_STAR)
    if mark then words = words .. "  " .. mark end
    local r, g, b = GetItemQualityColor(quality):UnpackRGB()
    tooltip:AddLine(zo_strformat(Text(SI_FURYSQUALITYOFLIFE_IQ_LINE), words), "ZoFontWinH4", r, g, b, CENTER,
        MODIFY_TEXT_TYPE_NONE, TEXT_ALIGN_CENTER, true)
end

local function SameLink(link) return link end
local function WornLink(slot, bag) return GetItemLink(bag or BAG_WORN, slot) end

-- Each way the game fills an item tooltip, and how to get the item's link from the same values.
local TIPS = {
    SetLink = SameLink, SetItemSetCollectionPieceLink = SameLink, SetBagItem = GetItemLink, SetWornItem = WornLink,
    SetLootItem = GetLootItemLink, SetStoreItem = GetStoreItemLink, SetBuybackItem = GetBuybackItemLink,
    SetTradeItem = GetTradeItemLink, SetAttachedMailItem = GetAttachedItemLink, SetQuestReward = GetQuestRewardItemLink,
    SetTradingHouseItem = GetTradingHouseSearchResultItemLink, SetTradingHouseListing = GetTradingHouseListingItemLink,
    SetGuildSpecificItem = GetGuildSpecificItemLink, SetPlacedFurniture = GetPlacedFurnitureLink,
}
-- The link functions take the link style after these: anything more the game passes on must stay out.
local VALUES = { SetBagItem = 2, SetTradeItem = 2, SetAttachedMailItem = 2, SetWornItem = 2 }

local function WatchTip(tooltip, method, linkOf)
    local two = VALUES[method] == 2
    ZO_PostHook(tooltip, method, function(self, first, second)
        if two then
            AddQualityLine(self, linkOf(first, second))
        else
            AddQualityLine(self, linkOf(first))
        end
    end)
end

local function WatchStationTips()
    ZO_PostHook(ZO_SmithingTopLevelCreationPanelResultTooltip, "SetPendingSmithingItem", function(self, ...)
        AddQualityLine(self, GetSmithingPatternResultLink(...))
    end)
    ZO_PostHook(ZO_SmithingTopLevelImprovementPanelResultTooltip, "SetSmithingImprovementResult", function(self, bag, slot, craft)
        AddQualityLine(self, GetSmithingImprovedItemLink(bag, slot, craft))
    end)
    ZO_PostHook(ZO_ProvisionerTopLevelTooltip, "SetProvisionerResultItem", function(self, list, recipe)
        AddQualityLine(self, GetRecipeResultItemLink(list, recipe))
    end)
end

-- The game fills the tooltips of your worn gear itself and only tells them the slot. The line goes in once both are done.
local function WatchCompareTips()
    local worn = {}
    local tooltips = { ComparativeTooltip1, ComparativeTooltip2 }
    local function Remember(tooltip, kind, slot, who)
        if kind ~= TOOLTIP_GAME_DATA_EQUIPPED_INFO then return end
        local bag = who == GAMEPLAY_ACTOR_CATEGORY_COMPANION and BAG_COMPANION_WORN or BAG_WORN
        -- check-ok slot-without-id: read and dropped again in the same moment
        worn[tooltip] = { bag = bag, slot = slot }
    end
    local function Forget(tooltip) worn[tooltip] = nil end
    ZO_PostHookHandler(ComparativeTooltip1, "OnCleared", Forget)
    ZO_PostHookHandler(ComparativeTooltip2, "OnCleared", Forget)
    ZO_PostHookHandler(ComparativeTooltip1, "OnAddGameData", Remember)
    ZO_PostHookHandler(ComparativeTooltip2, "OnAddGameData", Remember)
    ZO_PostHook(ItemTooltip, "ShowComparativeTooltips", function()
        for _, tooltip in ipairs(tooltips) do
            local item = worn[tooltip]
            worn[tooltip] = nil
            if item then AddQualityLine(tooltip, GetItemLink(item.bag, item.slot)) end
        end
    end)
end

local function WatchTips()
    if tipsWatched then return end
    tipsWatched = true
    for method, linkOf in pairs(TIPS) do WatchTip(ItemTooltip, method, linkOf) end
    WatchTip(PopupTooltip, "SetLink", SameLink)
    WatchStationTips()
    WatchCompareTips()
end

function QOL.RefreshItemQuality()
    local sv = QOL.SV()
    PaintColors()
    if sv.itemQuality then
        WatchLists()
        if sv.itemQualityTip then WatchTips() end
    end
    RefreshRows()
end

-- Waits for the first loading screen and one moment more, so that addons that change the same rows are done.
function QOL.InitItemQuality()
    if not QOL.SV().itemQuality then return end
    EVENT_MANAGER:RegisterForEvent(EVENT_NAME, EVENT_PLAYER_ACTIVATED, function()
        EVENT_MANAGER:UnregisterForEvent(EVENT_NAME, EVENT_PLAYER_ACTIVATED)
        zo_callLater(QOL.RefreshItemQuality, START_WAIT_MS)
    end)
end
