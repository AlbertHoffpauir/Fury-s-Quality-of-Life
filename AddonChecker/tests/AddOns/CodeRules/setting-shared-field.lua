local saved = CodeRules.saved
local function Switch(field, name)
    local function Set(value) saved[field] = value end
    return { type = "checkbox", name = name, setFunc = Set }
end
CodeRules.options = {
    Switch("sets", "Gear sets"),
    Switch("bags", "Bags"),
    { type = "checkbox", name = "Short sets", setFunc = function(value) saved.sets = value end }, -- hit
    { type = "checkbox", name = "Glow", setFunc = function(value) saved.glow = value end }, -- near
}
CodeRules.guide = {
    Switch("bags", "Bags"), -- near
    { type = "checkbox", name = "Glow", tooltip = "In the guide", setFunc = function(value) saved.glow = value end }, -- near
}
