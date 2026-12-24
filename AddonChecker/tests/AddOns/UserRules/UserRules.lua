UserRules = {}
print("hello") -- hit
local printer = "print(" -- near
-- TODO: tidy this up
d("debug") -- near
local wide = "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww"
SharedThing = 1 -- near
OtherThing = 2 -- hit
local warn = "|cFFFFFFwhite|r" -- near
local red = "|cFF0000red|r" -- hit
local function Deep(list) -- hit
    for i = 1, #list do
        if list[i] then
            while list[i] > 10 do
                list[i] = list[i] - 1
            end
        end
    end
end
UserRules.all = { printer, wide, warn, red, Deep }
