local addon = MyFirstAddon

local bars = {}
local row = {}

local POWER_TYPES = {
    COMBAT_MECHANIC_FLAGS_HEALTH,
    COMBAT_MECHANIC_FLAGS_MAGICKA,
    COMBAT_MECHANIC_FLAGS_STAMINA,
}

local COLORS = {
    { 0.8, 0.2, 0.2 },
    { 0.2, 0.4, 0.9 },
    { 0.2, 0.8, 0.3 },
}

local function ShowTip(control)
    InitializeTooltip(InformationTooltip, control, BOTTOM, 0, -5)
    SetTooltipText(InformationTooltip, control.tip)
end

local function MakeBar(index)
    local name = "MyFirstAddonBar" .. index
    local bar = WINDOW_MANAGER:CreateControl(name, MyFirstAddonWindow, CT_STATUSBAR)
    local color = COLORS[index]
    bar:SetDimensions(300, 20)
    bar:SetAnchor(TOP, MyFirstAddonWindow, TOP, 0, (index - 1) * 24)
    bar:SetColor(color[1], color[2], color[3], 1)
    bar:SetMinMax(0, 1)
    bar.powerType = POWER_TYPES[index]
    return bar
end

local function MakeWindow()
    local window = WINDOW_MANAGER:CreateTopLevelWindow("MyFirstAddonWindow")
    window:SetDimensions(300, 72)
    window:SetAnchor(CENTER, GuiRoot, CENTER, 0, 200)
    window:SetMovable(not addon.locked)
    window:SetMouseEnabled(true)
    return window
end

local function UpdateOne(bar)
    local current, maximum = GetUnitPower("player", bar.powerType)
    if maximum > 0 then
        bar:SetValue(current / maximum)
    end
end

function addon.RefreshBars()
    for i = 1, #bars do
        UpdateOne(bars[i])
    end
end







local function WatchBar(bar)
    bar:SetHandler("OnUpdate", function()
        bar:SetAlpha(addon.settings.showBars and 1 or 0)
    end)
end

function addon.CreateBars()
    MakeWindow()
    for i = 1, #POWER_TYPES do
        local bar = MakeBar(i)
        bars[i] = bar
        WatchBar(bar)
    end
    addon.RefreshBars()
end

local function FadeOut(bar)
    bar:SetAlpha(0.4)
end

local function FadeIn(bar)
    bar:SetAlpha(1)
end

function addon.FadeBars(visible)
    for i = 1, #bars do
        if visible then
            FadeIn(bars[i])
        else
            FadeOut(bars[i])
        end
    end
end

function addon.SetScale(scale)
    for i = 1, #bars do
        bars[i]:SetScale(scale)
    end
end

function addon.FlashBar(index)
    local bar = bars[index]
    if not bar then
        return
    end
    bar:SetAlpha(1)
    zo_callLater(function()
        FadeOut(bar)
    end, 500)
end



local function HealthText()
    -- The share of health left, as a whole number.
    local pct = GetUnitHealthPercent("player")
    return zo_strformat("<<1>>%", pct)
end

function addon.ShowHealthText(label)
    label:SetText(HealthText())
end

local TIPS = {
    "Health",
    "Magicka",
    "Stamina",
}

local function SetTips()
    for i = 1, #bars do
        bars[i].tip = TIPS[i]
    end
end

function addon.Lock(locked)
    MyFirstAddonWindow:SetMovable(not locked)
    MyFirstAddonWindow:SetMouseEnabled(not locked)
end

function addon.SavePosition()
    addon.settings.left = MyFirstAddonWindow:GetLeft()
    addon.settings.top = MyFirstAddonWindow:GetTop()
end

function addon.LoadPosition()
    local left = addon.settings.left
    local top = addon.settings.top
    if left and top then
        MyFirstAddonWindow:ClearAnchors()
        MyFirstAddonWindow:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, left, top)
    end
end

function addon.ResetPosition()
    addon.settings.left = nil
    addon.settings.top = nil
    MyFirstAddonWindow:ClearAnchors()
    MyFirstAddonWindow:SetAnchor(CENTER, GuiRoot, CENTER, 0, 200)
end

addon.SetTips = SetTips






local function SetLabel(label, current, maximum)
    local share = zo_round(current / maximum * 100)
    label:SetText(zo_strformat("<<1>> <<2>> / <<3>> (<<4>>%) of the bar, kept up to date while the fight lasts.", addon.labels[label.index], ZO_CommaDelimitNumber(current), ZO_CommaDelimitNumber(maximum), share))
end

function addon.UpdateLabels(labels)
    for i = 1, #bars do
        local current, maximum = GetUnitPower("player", bars[i].powerType)
        SetLabel(labels[i], current, maximum)
    end
end

function addon.HideBars()
    MyFirstAddonWindow:SetHidden(true)
end

function addon.ShowBars()
    MyFirstAddonWindow:SetHidden(false)
end

function addon.MakeRows(parent)
    for i = 1, 40 do
        row[i] = WINDOW_MANAGER:CreateControl(nil, parent, CT_CONTROL)
    end
end




local function HookRows()
    for i = 1, 40 do row[i]:SetHandler("OnMouseEnter", ShowTip) end
end

addon.HookRows = HookRows
