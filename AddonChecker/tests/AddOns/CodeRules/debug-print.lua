local function Log() end
d("checking") -- hit
df("%d items", 3) -- hit
CodeRules.d = Log
CodeRules.d("x") -- near
local text = "d(nothing)" -- near
-- d("old")
CodeRules.Log = text
