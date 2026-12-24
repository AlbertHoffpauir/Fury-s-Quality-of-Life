SLASH_COMMANDS["/coderules"] = function() end -- hit
local function Setup()
    SLASH_COMMANDS["/coderules2"] = function() end -- near
end
local run = SLASH_COMMANDS["/coderules"] -- near
CodeRules.slash = { Setup, run }
