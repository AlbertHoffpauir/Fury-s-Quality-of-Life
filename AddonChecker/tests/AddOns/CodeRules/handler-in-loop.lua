local function Build(rows)
    for i = 1, #rows do
        rows[i]:SetHandler("OnMouseEnter", function() end) -- hit
    end
    for i = 1, #rows do
        rows[i]:SetHandler("OnMouseExit", nil) -- lean-ok
    end
    while #rows > 10 do
        table.remove(rows):SetHandler("OnMouseUp", nil) -- hit
    end
end
local function One(row)
    row:SetHandler("OnMouseEnter", function() end) -- near
end
for i = 1, 3 do
    local function Make(row)
        row:SetHandler("OnMouseUp", function() end) -- near
    end
    CodeRules[i] = Make
end
CodeRules.Build = Build
CodeRules.One = One
