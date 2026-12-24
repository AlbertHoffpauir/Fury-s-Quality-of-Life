-- My First Addon
-- Shows three bars for health, magicka and stamina near the middle of the screen.
-- The bars follow the player's own values and fade out when nothing changes.
--
-- How it works:
-- Settings.lua loads the saved settings and keeps the defaults.
-- Bars.lua makes the three bars and keeps them up to date.
-- Combat.lua listens to combat events and flashes a bar when the player is hit.
--
-- The bars can be moved with the mouse once they are unlocked in the settings.
-- Their size is kept per account, so every character shows the same layout.
--
-- Slash command:
-- /myfirst lock     locks the bars in place
-- /myfirst unlock   lets the bars be moved
--
-- Files:
-- MyFirstAddon.lua  this file, the start
-- Settings.lua      saved settings
-- Bars.lua          the bars
-- Combat.lua        combat events
-- End of the overview.

MyFirstAddon = {}
local addon = MyFirstAddon
addon.name = "MyFirstAddon"
addon.locked = true

local function Lock()
    addon.locked = true
    addon.Lock(true)
end

local function Unlock()
    addon.locked = false
    addon.Lock(false)
end

addon.commands = { lock = Lock, unlock = Unlock }


function UpdateBar()
    addon.RefreshBars()
end

local function OnLoaded(_, name)
    if name ~= addon.name then
        return
    end
    EVENT_MANAGER:UnregisterForEvent(addon.name, EVENT_ADD_ON_LOADED)
    addon.LoadSettings()
    addon.CreateBars()
    addon.StartCombat()
    SLASH_COMMANDS["/myfirst"] = function(text)
        local command = addon.commands[text]
        if command then
            command()
        end
    end
end

EVENT_MANAGER:RegisterForEvent(addon.name, EVENT_ADD_ON_LOADED, OnLoaded)
