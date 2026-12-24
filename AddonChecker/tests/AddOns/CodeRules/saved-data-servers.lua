local function Load()
    local a = ZO_SavedVars:NewAccountWide("CodeRules_Data", 1, nil, {}) -- hit
    local b = ZO_SavedVars:NewAccountWide("CodeRules_Data", 1, nil, {}, GetWorldName()) -- near
    local c = ZO_SavedVars:NewCharacterIdSettings("CodeRules_Data", 1, nil, {}, -- near
        GetWorldName())
    local d = ZO_SavedVars:NewAccountWide("CodeRules_Data", 1, "$AllAccounts", {}, GetWorldName()) -- hit
    CodeRules_Data = CodeRules_Data or {} -- hit
    return a, b, c, d
end
CodeRules.Load = Load
