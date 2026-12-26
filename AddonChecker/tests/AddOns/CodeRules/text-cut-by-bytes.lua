local text = CodeRules.text
local short = string.sub(text, 1, 20) .. "..." -- hit
local cut = text:sub(1, 20) .. "..." -- hit
local first = string.sub(text, 1, 1) -- near
local rest = string.sub(text, 5) .. "..." -- near
local function Cut(size)
    while size > 0 and string.byte(text, size + 1) >= 128 do size = size - 1 end
    return string.sub(text, 1, size) .. "..." -- near
end
CodeRules.cuts = { short, cut, first, rest, Cut }
