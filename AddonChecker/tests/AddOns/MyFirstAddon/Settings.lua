local addon = MyFirstAddon

local sv
local defaults = {
    showBars = true,
    scale = 1,
    flash = true,
}

function addon.LoadSettings()
    -- Settings are kept for the whole account.
    sv = ZO_SavedVars:NewAccountWide("MyFirstAddon_SV", 1, nil, defaults)
    addon.settings = sv
end
