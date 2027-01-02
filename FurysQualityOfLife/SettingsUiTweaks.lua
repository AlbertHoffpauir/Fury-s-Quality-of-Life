-- Fury's Quality of Life - settings page, the group "UI tweaks": one function per box.
-- SettingsParts.lua has the building blocks, Settings.lua the order.

local QOL = FurysQualityOfLife
local P, B = QOL.SettingsParts, QOL.SettingsBoxes
local Text = GetString
local Box, On, Note, OtherAddons = P.Box, P.On, P.Note, P.OtherAddons
local Tick, Saved, Under = P.Tick, P.Saved, P.Under

local ROW_MIN, ROW_MAX, ROW_DEFAULT = 28, 52, 42
local FADE_MAX, FADE_STEP, FADE_DEFAULT = 200, 10, 20
local DARK_MAX, DARK_STEP, DARK_DEFAULT = 100, 5, 90

-- A box with one switch: its title is the switch's name.
local function OneSwitch(key, title, about, tip, refresh)
    return Box(Text(title), On(key), {
        Note(Text(about)),
        Tick(key, Text(title), Text(tip), refresh),
        OtherAddons(),
    })
end

function B.UiLists()
    return Box(Text(SI_FURYSQUALITYOFLIFE_UI_LISTS), On("uiTallLists", "uiSlimRows", "uiIconStill", "uiShortTop"), {
        Note(Text(SI_FURYSQUALITYOFLIFE_UI_LISTS_ABOUT)),
        Tick("uiTallLists", Text(SI_FURYSQUALITYOFLIFE_UI_TALL), Text(SI_FURYSQUALITYOFLIFE_UI_TALL_TIP), QOL.RefreshUiLists),
        Tick("uiSlimRows", Text(SI_FURYSQUALITYOFLIFE_UI_SLIM), Text(SI_FURYSQUALITYOFLIFE_UI_SLIM_TIP), QOL.RefreshUiLists),
        Under("uiSlimRows", Saved("uiRowHeight", { type = "slider", name = Text(SI_FURYSQUALITYOFLIFE_UI_ROW_HEIGHT),
            tooltip = Text(SI_FURYSQUALITYOFLIFE_UI_ROW_HEIGHT_TIP), min = ROW_MIN, max = ROW_MAX, step = 1,
            default = ROW_DEFAULT }, QOL.RefreshUiLists)),
        Tick("uiIconStill", Text(SI_FURYSQUALITYOFLIFE_UI_ICON_STILL), Text(SI_FURYSQUALITYOFLIFE_UI_ICON_STILL_TIP),
            QOL.RefreshUiLists),
        Tick("uiShortTop", Text(SI_FURYSQUALITYOFLIFE_UI_SHORT_TOP), Text(SI_FURYSQUALITYOFLIFE_UI_SHORT_TOP_TIP),
            QOL.RefreshUiLists),
        OtherAddons(),
    })
end

function B.UiMenus()
    return Box(Text(SI_FURYSQUALITYOFLIFE_UI_MENUS), On("uiQuickMenus"), {
        Note(Text(SI_FURYSQUALITYOFLIFE_UI_MENUS_ABOUT)),
        Tick("uiQuickMenus", Text(SI_FURYSQUALITYOFLIFE_UI_MENUS), Text(SI_FURYSQUALITYOFLIFE_UI_QUICK_TIP), QOL.RefreshUiMenus),
        Under("uiQuickMenus", Saved("uiMenuFade", { type = "slider", name = Text(SI_FURYSQUALITYOFLIFE_UI_FADE),
            tooltip = Text(SI_FURYSQUALITYOFLIFE_UI_FADE_TIP), min = 0, max = FADE_MAX, step = FADE_STEP,
            default = FADE_DEFAULT }, QOL.RefreshUiMenus)),
        OtherAddons(),
    })
end

function B.UiTurn()
    return OneSwitch("uiNoTurn", SI_FURYSQUALITYOFLIFE_UI_TURN, SI_FURYSQUALITYOFLIFE_UI_TURN_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_TURN_TIP, QOL.RefreshUiTurn)
end

function B.UiActions()
    return OneSwitch("uiKeepActions", SI_FURYSQUALITYOFLIFE_UI_ACTIONS, SI_FURYSQUALITYOFLIFE_UI_ACTIONS_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_ACTIONS_TIP, QOL.RefreshUiActions)
end

function B.UiAddons()
    return OneSwitch("uiTallAddons", SI_FURYSQUALITYOFLIFE_UI_ADDONS, SI_FURYSQUALITYOFLIFE_UI_ADDONS_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_ADDONS_TIP, QOL.RefreshUiAddons)
end

function B.UiLoot()
    return OneSwitch("uiLootFit", SI_FURYSQUALITYOFLIFE_UI_LOOT, SI_FURYSQUALITYOFLIFE_UI_LOOT_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_LOOT_TIP, QOL.RefreshUiLoot)
end

function B.UiKeyBar()
    return OneSwitch("uiSmallBar", SI_FURYSQUALITYOFLIFE_UI_KEYBAR, SI_FURYSQUALITYOFLIFE_UI_KEYBAR_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_KEYBAR_TIP, QOL.RefreshUiKeyBar)
end

function B.UiOpen()
    return Box(Text(SI_FURYSQUALITYOFLIFE_UI_OPEN), On("uiOpenQuests", "uiOpenSkills"), {
        Note(Text(SI_FURYSQUALITYOFLIFE_UI_OPEN_ABOUT)),
        Tick("uiOpenQuests", Text(SI_FURYSQUALITYOFLIFE_UI_OPEN_QUESTS), Text(SI_FURYSQUALITYOFLIFE_UI_OPEN_QUESTS_TIP),
            QOL.RefreshUiTrees),
        Tick("uiOpenSkills", Text(SI_FURYSQUALITYOFLIFE_UI_OPEN_SKILLS), Text(SI_FURYSQUALITYOFLIFE_UI_OPEN_SKILLS_TIP),
            QOL.RefreshUiTrees),
        OtherAddons(),
    })
end

function B.UiCompass()
    return OneSwitch("uiCompassRed", SI_FURYSQUALITYOFLIFE_UI_COMPASS, SI_FURYSQUALITYOFLIFE_UI_COMPASS_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_COMPASS_TIP, QOL.RefreshUiCompass)
end

function B.UiDark()
    return Box(Text(SI_FURYSQUALITYOFLIFE_UI_DARK), On("uiDarkBacks"), {
        Note(Text(SI_FURYSQUALITYOFLIFE_UI_DARK_ABOUT)),
        Tick("uiDarkBacks", Text(SI_FURYSQUALITYOFLIFE_UI_DARK), Text(SI_FURYSQUALITYOFLIFE_UI_DARK_TIP), QOL.RefreshUiDark),
        Under("uiDarkBacks", Saved("uiDarkLevel", { type = "slider", name = Text(SI_FURYSQUALITYOFLIFE_UI_DARK_LEVEL),
            tooltip = Text(SI_FURYSQUALITYOFLIFE_UI_DARK_LEVEL_TIP), min = 0, max = DARK_MAX, step = DARK_STEP,
            default = DARK_DEFAULT }, QOL.RefreshUiDark)),
        OtherAddons(),
    })
end

function B.UiShort()
    return OneSwitch("uiShortFooter", SI_FURYSQUALITYOFLIFE_UI_SHORT, SI_FURYSQUALITYOFLIFE_UI_SHORT_ABOUT,
        SI_FURYSQUALITYOFLIFE_UI_SHORT_TIP, QOL.RefreshUiShort)
end

-- The color sets by name, between the game's colors and the player's own.
local function QualitySets()
    local sets = { { "blueBlind", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_BLUE) }, { "generic", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_GENERIC) },
        { "greenBlind", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_GREEN) }, { "noColor", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_NO_COLOR) },
        { "redBlind", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_RED) } }
    table.sort(sets, function(a, b) return a[2] < b[2] end)
    table.insert(sets, 1, { "game", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_GAME) })
    table.insert(sets, { "own", Text(SI_FURYSQUALITYOFLIFE_IQ_SET_OWN) })
    return P.SoundList(sets)
end

local function QualityPicker(quality)
    return Under("itemQuality", { type = "colorpicker",
        name = Text("SI_ITEMDISPLAYQUALITY", quality) .. " (" .. QOL.QUALITY_NUMERALS[quality] .. ")",
        tooltip = Text(SI_FURYSQUALITYOFLIFE_IQ_COLOR_TIP), getFunc = function() return QOL.QualityColor(quality) end,
        setFunc = function(r, g, b) QOL.SetQualityColor(quality, r, g, b) end })
end

function B.ItemQuality()
    local sets, setKeys = QualitySets()
    local box = Box(Text(SI_FURYSQUALITYOFLIFE_IQ), On("itemQuality"), {
        Note(Text(SI_FURYSQUALITYOFLIFE_IQ_ABOUT)),
        Tick("itemQuality", Text(SI_FURYSQUALITYOFLIFE_IQ), Text(SI_FURYSQUALITYOFLIFE_IQ_TIP), QOL.RefreshItemQuality),
        Under("itemQuality", Saved("itemQualityMark", { type = "dropdown", name = Text(SI_FURYSQUALITYOFLIFE_IQ_MARK),
            tooltip = Text(SI_FURYSQUALITYOFLIFE_IQ_MARK_TIP), default = "roman",
            choices = { Text(SI_FURYSQUALITYOFLIFE_IQ_ROMAN), Text(SI_FURYSQUALITYOFLIFE_IQ_NUMBER),
                Text(SI_FURYSQUALITYOFLIFE_IQ_STARS), Text(SI_FURYSQUALITYOFLIFE_IQ_NONE) },
            choicesValues = { "roman", "number", "stars", "none" } }, QOL.RefreshItemQuality)),
        Under("itemQuality", Saved("itemQualityPlace", { type = "dropdown", name = Text(SI_FURYSQUALITYOFLIFE_IQ_PLACE),
            tooltip = Text(SI_FURYSQUALITYOFLIFE_IQ_PLACE_TIP), default = "before",
            choices = { Text(SI_FURYSQUALITYOFLIFE_IQ_BEFORE), Text(SI_FURYSQUALITYOFLIFE_IQ_AFTER) },
            choicesValues = { "before", "after" } }, QOL.RefreshItemQuality)),
        Under("itemQuality", P.TickOn("itemQualityTip", Text(SI_FURYSQUALITYOFLIFE_IQ_TOOLTIP),
            Text(SI_FURYSQUALITYOFLIFE_IQ_TOOLTIP_TIP), QOL.RefreshItemQuality)),
        Under("itemQuality", Saved("itemQualitySet", { type = "dropdown", name = Text(SI_FURYSQUALITYOFLIFE_IQ_SET),
            tooltip = Text(SI_FURYSQUALITYOFLIFE_IQ_SET_TIP), choices = sets, choicesValues = setKeys, default = "game" },
            QOL.RefreshItemQuality)),
    })
    for quality = ITEM_DISPLAY_QUALITY_TRASH, ITEM_DISPLAY_QUALITY_MYTHIC_OVERRIDE do box[#box + 1] = QualityPicker(quality) end
    box[#box + 1] = OtherAddons()
    return box
end
