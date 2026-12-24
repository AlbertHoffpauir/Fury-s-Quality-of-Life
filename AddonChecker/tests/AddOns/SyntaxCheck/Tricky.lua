local s = [==[ a ]] b ]==]
local t = { [1] = "x"; "y", f = function(...) return ... end }
local n = 0x1F + 1e3 + .5 + 3.
local m = #t .. "" .. -n ^ 2
local function v(...)
    local a, b = ...
    return a, b
end
local x = ("abc"):upper()
local y = t.f { 1 } .. t.f "a" .. t.f [[b]]
repeat
    local z = 1
until z == 1
for k, w in pairs(t) do
    break
end
while false do
end
do
    local q = 1
end
if n then
    m = 1
elseif m then
    n = 2
else
    n = 3
end
local esc = "\"\\\n\065 -- not a comment"
--[==[ a long
comment ]==]
local p = 1; local r = 2
SyntaxCheck.tricky = { s, t, n, m, v, x, y, esc, p, r }
