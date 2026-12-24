-- Fury's Addon Checker: the in-game part of the addon checker in Fury's Quality of Life. It shows what the
-- Windows helper found in addon files (Data/Results.lua, written by the helper). This addon's code was written
-- with the assistance of AI, working from my designs and direction. License: PolyForm Noncommercial 1.0.0.

FurysQualityOfLifeChecker = {}
local C = FurysQualityOfLifeChecker
local S = LibFury:Texts("FurysQualityOfLifeChecker")
C.S = S
-- The name in the game's key bindings menu (Bindings.xml), in the game's language.
ZO_CreateStringId("SI_BINDING_NAME_FURYSQUALITYOFLIFECHECKER_WINDOW", S.BINDING_WINDOW)

C.name = "FurysQualityOfLifeChecker"
C.title = "Fury's Addon Checker"
C.version = "2026.12.24.01"
-- The newest helper on GitHub. The push gate checks it against AddonChecker/version.json, so results from
-- an older helper get a line that a newer one is out.
C.NEWEST_HELPER = "1.0.1"
C.HELPER_URL = "https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life/tree/main/AddonChecker"

local defaults = {
    welcomed = false,
    addon = "all",
    level = 0,       -- 0 every level, else 1 must fix, 2 should fix, 3 tidy
    rule = "all",
    sort = { col = "level", desc = false },
}

local sv
function C.SV() return sv end

-- "1.10.0" is newer than "1.9.2": the parts are compared as numbers.
function C.Newer(a, b)
    local x, y = {}, {}
    for n in string.gmatch(a or "", "%d+") do x[#x + 1] = tonumber(n) end
    for n in string.gmatch(b or "", "%d+") do y[#y + 1] = tonumber(n) end
    for i = 1, math.max(#x, #y) do
        if (x[i] or 0) ~= (y[i] or 0) then return (x[i] or 0) > (y[i] or 0) end
    end
    return false
end

-- The helper's results, or nil when the file holds none (or something this addon can't read).
function C.Results()
    local r = FurysQualityOfLifeChecker_Results
    if type(r) ~= "table" or type(r.addons) ~= "table" then return nil end
    return r
end

-- A rule's text: this addon's own wording (in the game's language) when it knows the rule, else the
-- English the helper sent with the results. field = name, found, why or fix.
function C.RuleText(id, field)
    local key = "R_" .. string.upper((string.gsub(id or "", "%-", "_"))) .. "_" .. string.upper(field)
    local own = rawget(S, key)
    if own then return own end
    local r = C.Results()
    local sent = r and type(r.texts) == "table" and r.texts[id]
    return type(sent) == "table" and sent[field] or (field == "name" and id or "")
end

-- The helper's English text of a rule, for the fix list (always English, for an AI assistant).
function C.EnglishText(id, field)
    local r = C.Results()
    local sent = r and type(r.texts) == "table" and r.texts[id]
    return type(sent) == "table" and sent[field] or ""
end

-- {1}, {2} ... in a rule's text become what the helper found (a name, a number).
function C.Fill(text, args)
    return (string.gsub(text or "", "{(%d)}", function(n) return args[tonumber(n)] or "" end))
end

local function Help()
    C.Theme.Chat(string.format(GetString(SI_LIBFURY_W_N_VN_COMMANDS_2), C.title, C.version))
    C.Theme.Chat(S.HELP_OPEN)
    C.Theme.SlashHelp("/fchecker", "start", "move")
end

local function Slash(args)
    local word = zo_strlower(zo_strtrim(args or ""))
    if word == "" then
        C.ToggleWindow()
    elseif word == "start" or word == "guide" then
        C.ShowGuide()
    elseif not C.Theme.SlashWord(word) then
        Help()
    end
end

local function OnPlayerActivated()
    EVENT_MANAGER:UnregisterForEvent(C.name, EVENT_PLAYER_ACTIVATED)
    C.Theme.Welcome(sv, "welcomed", S.WELCOME)
end

local function OnAddOnLoaded(_, name)
    if name ~= C.name then return end
    EVENT_MANAGER:UnregisterForEvent(C.name, EVENT_ADD_ON_LOADED)
    sv = C.Theme.SavedVars("FurysQualityOfLifeChecker_SV")
    for key, value in pairs(defaults) do
        if sv[key] == nil then sv[key] = type(value) == "table" and ZO_ShallowTableCopy(value) or value end
    end
    C.Theme.Slash(Slash, "/furychecker", "/fchecker")
    if not sv.welcomed then
        EVENT_MANAGER:RegisterForEvent(C.name, EVENT_PLAYER_ACTIVATED, OnPlayerActivated)
    end
end

EVENT_MANAGER:RegisterForEvent(C.name, EVENT_ADD_ON_LOADED, OnAddOnLoaded)
