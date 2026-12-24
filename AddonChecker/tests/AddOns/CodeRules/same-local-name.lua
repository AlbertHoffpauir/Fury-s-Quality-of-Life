local count = 1
local function Show() end
local count = 2 -- hit
local function Show() end -- hit
local function Run()
    local count = 3 -- near
    return count
end
local total, count = 4, 5 -- hit
CodeRules.same = { count, Show, Run, total }
