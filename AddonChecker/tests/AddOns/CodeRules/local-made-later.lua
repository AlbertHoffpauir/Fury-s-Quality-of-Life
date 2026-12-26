local Refresh
local function Open()
    Refresh() -- near
    Close() -- hit
end
function Refresh() end
local function Close() end
CodeRules.Open = Open
CodeRules.Close = Close -- near
