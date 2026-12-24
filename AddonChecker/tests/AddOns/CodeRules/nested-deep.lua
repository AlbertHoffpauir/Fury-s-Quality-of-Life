local function Fine(list)
    for i = 1, #list do
        if list[i] then
            while list[i] > 10 do
                list[i] = list[i] - 1
            end
        end
    end
end
local function TooDeep(list) -- hit
    for i = 1, #list do
        if list[i] then
            while list[i] > 10 do
                if list[i] == 50 then
                    list[i] = 0
                end
                list[i] = list[i] - 1
            end
        end
    end
end
local function Allowed(list) -- lean-ok
    for i = 1, #list do
        if list[i] then
            while list[i] > 10 do
                if list[i] == 50 then
                    list[i] = 0
                end
                list[i] = list[i] - 1
            end
        end
    end
end
CodeRules.nested = { Fine, TooDeep, Allowed }
