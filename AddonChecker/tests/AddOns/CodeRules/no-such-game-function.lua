local function Show() end
Show() -- near
CodeRules.Start() -- near
GetUnitPower("player", COMBAT_MECHANIC_FLAGS_HEALTH) -- near
GetUnitHealthPercent("player") -- hit
local value = MakeItUp() -- hit
MakeItUp() -- near
if SomeNewApi then
    SomeNewApi() -- near
end
CodeRulesLib_Do() -- near
Refresh() -- near
string.format("%d", value) -- near
print(value) -- near
local text = "GetFake()" -- near
CodeRules.text = text
