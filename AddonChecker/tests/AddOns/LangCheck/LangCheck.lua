LangCheck = {}
local label = LangCheck.label
label:SetText("Guild bank") -- hit
label:SetText("Fury's Loot") -- near: every language keeps this name
label:SetText("Language tests") -- near: the addon's title
label:SetText(GetString(SI_LANGCHECK_HELLO)) -- near
label:SetText("%d / %d") -- near
LangCheckWindowSearch:SetDefaultText(GetString(SI_LANGCHECK_HELLO))
LangCheckWindowLineBox:SetDefaultText(GetString(SI_LANGCHECK_HELLO)) -- near
