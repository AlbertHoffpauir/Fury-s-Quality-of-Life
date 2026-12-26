local saved
local function Load()
    saved = ZO_SavedVars:NewAccountWide("CodeRules_Data", 1, GetWorldName(), { list = {} })
    for key in pairs(saved) do CodeRules[key] = true end -- hit
    for key in pairs(saved.list) do CodeRules[key] = true end -- near
end
local function Count()
    local saved = { 1, 2 }
    for key in pairs(saved) do CodeRules[key] = true end -- near
end
CodeRules.Load = Load
CodeRules.Count = Count
