local function Find(list, wanted)
    for i = 1, #list do
        for j = 1, #wanted do -- hit
            if list[i] == wanted[j] then
                return i
            end
        end
    end
end
local function FindElse(list, wanted)
    for i = 1, #list do
        for j = 1, #wanted do -- near
            if list[i] == wanted[j] then
                return i
            else
                list[i] = false
            end
        end
    end
end
local function FindOne(list, wanted)
    for i = 1, #list do -- near
        if list[i] == wanted then
            return i
        end
    end
end
local function FindBoth(list, wanted)
    for i = 1, #list do
        for j = 1, #wanted do -- near
            if list[i] == wanted[j] and j > 1 then
                return i
            end
        end
    end
end
local function FindMarked(list, wanted)
    for i = 1, #list do
        for j = 1, #wanted do -- lean-ok
            if list[i] == wanted[j] then
                return i
            end
        end
    end
end
CodeRules.find = { Find, FindElse, FindOne, FindBoth, FindMarked }
