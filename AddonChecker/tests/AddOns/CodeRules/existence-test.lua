local power = 0
local function Check()
    if GetUnitPower then -- hit
        return 1
    end
    if type(GetUnitName) == "function" then -- hit
        return 2
    end
    if ZO_SavedVars ~= nil then -- hit
        return 3
    end
    if LibraryThing then -- near
        return 4
    end
    if power then -- near
        return 5
    end
    if CodeRules.handlers then -- near
        return 6
    end
    return 0
end
CodeRules.Check = Check
