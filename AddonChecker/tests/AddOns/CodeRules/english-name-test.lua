local isBank = GetZoneNameById(1) == "Vault" -- hit
local name = GetAbilityName(2)
CodeRules.isBoss = GetUnitName("boss1") == "Rakkhat" -- near
CodeRules.hasName = name ~= "" -- near
CodeRules.isFood = GetAbilityName(3) == name -- near
CodeRules.isBank = isBank
