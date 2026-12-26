local function Refresh(force) CodeRules.force = force end
local function Tick() CodeRules.tick = true end
local function Later(_, extra) CodeRules.extra = extra end
zo_callLater(Refresh, 100) -- hit
zo_callLater(function() Refresh() end, 100) -- near
zo_callLater(Tick, 100) -- near
zo_callLater(Later, 100) -- near
