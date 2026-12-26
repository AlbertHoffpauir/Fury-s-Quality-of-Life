local on = CodeRules.ok == 1
local zone = on and GetUnitZone("player") or "" -- hit
local plain = on and "yes" or "no" -- near
local shown = on and zo_strformat("<<1>>", zone) or "" -- near
CodeRules.zone = { zone, plain, shown }
