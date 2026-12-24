local name = GetUnitName("player") or "" -- hit
local who = GetDisplayName() or "@nobody" -- hit
local same = GetUnitName("player") == "x" or false -- near
local fight = IsUnitInCombat("player") or false -- near
local text = zo_strformat("<<1>>", name) or "" -- near
CodeRules.names = { name, who, same, fight, text }
