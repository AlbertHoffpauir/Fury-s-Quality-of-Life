-- Fury's Quality of Life - Chat times and copy. Puts the time in front of the lines of the game's chat, keeps them
-- for 14 days, brings the last day back at login and lets you right-click a line to copy it. The game still writes
-- the line itself. While another chat addon writes the lines, this one stays out of the way. Saved format: CODE-NOTES.

local QOL = FurysQualityOfLife
local N = QOL.ChatNotes

local NAME = QOL.name .. "OwnChat"
local KEEP_SECONDS = 14 * 24 * 3600
local MOST_LINES, MOST_TOGETHER = 10000, 25000   -- per account, and all accounts together
local TRIM_SLACK = 200          -- past the limit, lines go in steps of this many
local BACK_SECONDS, BACK_LINES = 24 * 3600, 1000 -- what comes back at login; a chat box holds 1,000 lines
local MOST_COPIED = 19000       -- bytes; the copy box takes 20,000 characters
local SETTLE_MS = 1000          -- other chat addons take over the lines as you arrive, a moment after us
local LINK_TYPE = "fqolchat"
local LINE = "^(%d+);(%w+);(%d*);([^;]*);([^;]*);(.*)$"
local SYSTEM = "S"

local GUILD_CHANNELS = { CHAT_CHANNEL_GUILD_1, CHAT_CHANNEL_GUILD_2, CHAT_CHANNEL_GUILD_3, CHAT_CHANNEL_GUILD_4,
    CHAT_CHANNEL_GUILD_5 }
local OFFICER_CHANNELS = { CHAT_CHANNEL_OFFICER_1, CHAT_CHANNEL_OFFICER_2, CHAT_CHANNEL_OFFICER_3, CHAT_CHANNEL_OFFICER_4,
    CHAT_CHANNEL_OFFICER_5 }
local NOT_SAVED = { [CHAT_CHANNEL_MONSTER_SAY] = true, [CHAT_CHANNEL_MONSTER_YELL] = true,
    [CHAT_CHANNEL_MONSTER_WHISPER] = true, [CHAT_CHANNEL_MONSTER_EMOTE] = true }

local S                         -- QOL.SV()
local gameLine = CHAT_ROUTER:GetRegisteredMessageFormatters()[EVENT_CHAT_MESSAGE_CHANNEL]
local installed, active = false, false
local wrapped = {}              -- [what the game calls a kind of line] = our function for it
local clickable = {}            -- the lines you can right-click since login
local savedBefore = 0           -- how many saved lines are from before this login

local function Saved()
    S.chatLines = S.chatLines or {}
    local account = GetDisplayName()
    S.chatLines[account] = S.chatLines[account] or {}
    return S.chatLines[account]
end

-- Drops the first lines of a list, in place.
local function DropFirst(list, drop)
    local count = #list
    for i = 1, count do list[i] = list[i + drop] end
end

local function TimeOf(line)
    return tonumber(string.match(line, "^%d+"))
end

local function DropOld(list, most)
    local drop, oldest = zo_max(#list - most, 0), GetTimeStamp() - KEEP_SECONDS
    while drop < #list do
        local time = TimeOf(list[drop + 1])
        if time and time >= oldest then break end
        drop = drop + 1
    end
    if drop > 0 then DropFirst(list, drop) end
end

-- All accounts together: the biggest histories are cut to the same length until the rest fits.
local function DropTogether()
    local sizes, total = {}, 0
    for _, list in pairs(S.chatLines) do
        sizes[#sizes + 1] = #list
        total = total + #list
    end
    if total <= MOST_TOGETHER then return end
    table.sort(sizes)
    local left, share = MOST_TOGETHER, 0
    for i, size in ipairs(sizes) do
        share = zo_floor(left / (#sizes - i + 1))
        if size > share then break end
        left = left - size
    end
    for _, list in pairs(S.chatLines) do DropOld(list, share) end
end

-- A long line is saved in pieces; every piece after the first starts with a "+".
local function Save(line)
    local list = Saved()
    local cut = N.CutAt(line)
    while cut < #line do
        list[#list + 1] = string.sub(line, 1, cut)
        line = "+" .. string.sub(line, cut + 1)
        cut = N.CutAt(line)
    end
    list[#list + 1] = line
    if #list > MOST_LINES + TRIM_SLACK then DropOld(list, MOST_LINES) end
end

-- The newest saved lines, newest first and whole, as long as Take returns true for them.
local function NewestFirst(list, from, Take)
    local rest = ""
    for i = from, 1, -1 do
        local piece = list[i]
        if string.sub(piece, 1, 1) == "+" then
            rest = string.sub(piece, 2) .. rest
        else
            if not Take(piece .. rest) then return end
            rest = ""
        end
    end
end

-- Guild chats: the game numbers the guilds, and the numbers change, so the guild itself is saved.
local function GuildOf(channel)
    for slot = 1, #GUILD_CHANNELS do
        if channel == GUILD_CHANNELS[slot] then return "G", GetGuildId(slot) end
        if channel == OFFICER_CHANNELS[slot] then return "O", GetGuildId(slot) end
    end
    return channel, ""
end

local function ChannelOf(kind, guild)
    if kind ~= "G" and kind ~= "O" then return tonumber(kind) end
    for slot = 1, GetNumGuilds() do
        if GetGuildId(slot) == tonumber(guild) then
            return kind == "G" and GUILD_CHANNELS[slot] or OFFICER_CHANNELS[slot]
        end
    end
end

local function CategoryOf(kind, guild)
    if kind == SYSTEM then return CHAT_CATEGORY_SYSTEM end
    local channel = ChannelOf(kind, guild)
    return channel and GetChannelCategoryFromChannel(channel)
end

-- Words you can right-click. Words with a color or picture in them stay as they are.
local function Clickable(words, id)
    if words == "" or not id or zo_plainstrfind(words, "|") then return words end
    return string.format("|H1:%s:%d|h%s|h", LINK_TYPE, id, words)
end

-- The links in a text keep working: only the words between them become ours.
local function ClickableText(text, id)
    local parts, at = {}, 1
    for first, link, after in string.gmatch(text, "()(|H.-|h.-|h)()") do
        parts[#parts + 1] = Clickable(string.sub(text, at, first - 1), id)
        parts[#parts + 1] = link
        at = after
    end
    parts[#parts + 1] = Clickable(string.sub(text, at), id)
    return table.concat(parts)
end

local function Stamp(time, id)
    return Clickable("[" .. os.date("%H:%M", time) .. "]", id) .. " "
end

-- A saved line as the chat shows it; nil when its guild is gone.
local function Shown(line, id)
    local time, kind, guild, from, account, text = string.match(line, LINE)
    if not time then return end
    local words = ClickableText(text, id)
    if kind ~= SYSTEM then
        local channel = ChannelOf(kind, guild)
        words = channel and gameLine(channel, from, words, false, account)
    end
    return words and Stamp(tonumber(time), id) .. words
end

-- Without links, colors and pictures. An item link has no name of its own.
local function Plain(text)
    text = string.gsub(text, "|H%d:(.-)|h(.-)|h", function(data, words)
        if words ~= "" then return words end
        return "[" .. (N.LinkName(data) or data) .. "]"
    end)
    text = string.gsub(text, "|t.-|t", "")
    text = string.gsub(text, "|c%x%x%x%x%x%x", "")
    return (string.gsub(text, "|r", ""))
end

-- New lines
local function OnChannel(channel, from, text, isCustomerService, account)
    if not active then return gameLine(channel, from, text, isCustomerService, account) end
    local id, time = #clickable + 1, GetTimeStamp()
    local message, target, shownAccount, _, narration, color =
        gameLine(channel, from, ClickableText(text, id), isCustomerService, account)
    if not message then return end
    local kind, guild = GuildOf(channel)
    local line = table.concat({ time, kind, guild, from, account or "", text }, ";")
    clickable[id] = line
    if not NOT_SAVED[channel] then Save(line) end
    return Stamp(time, id) .. message, target, shownAccount, text, narration, color
end

local function OnOther(message, target, account, raw, ...)
    if not active or not message or message == "" then return message, target, account, raw, ... end
    local id, time = #clickable + 1, GetTimeStamp()
    local line = table.concat({ time, SYSTEM, "", "", "", message }, ";")
    clickable[id] = line
    Save(line)
    if not raw or raw == "" then raw = message end
    return Stamp(time, id) .. ClickableText(message, id), target, account, raw, ...
end

-- System messages, friends, groups: whoever writes the line, the game or a library, the time goes in front.
local function WrapOthers()
    for kind, Write in pairs(CHAT_ROUTER:GetRegisteredMessageFormatters()) do
        if kind ~= EVENT_CHAT_MESSAGE_CHANNEL and wrapped[kind] ~= Write then
            wrapped[kind] = function(...) return OnOther(Write(...)) end
            CHAT_ROUTER:RegisterMessageFormatter(kind, wrapped[kind])
        end
    end
end

-- Copying
local function ShowCopy(title, text)
    N.CopyBox = N.CopyBox or LibFury.RoleBox.TextWindow(QOL.Theme, NAME .. "Copy")
    N.CopyBox(title, GetString(SI_LIBFURY_COPY_HINT), text, true)
end

local function CopyTab()
    local main = CHAT_SYSTEM.primaryContainer
    local tab = main.currentBuffer:GetParent().tab.index
    local list, lines, size = Saved(), {}, 0
    NewestFirst(list, #list, function(line)
        local _, kind, guild = string.match(line, LINE)
        local category = kind and CategoryOf(kind, guild)
        if not category or not IsChatContainerTabCategoryEnabled(main.id, tab, category) then return true end
        local text = Plain(Shown(line) or "")
        size = size + #text + 1
        if size > MOST_COPIED then return false end
        table.insert(lines, 1, text)
        return true
    end)
    ShowCopy(GetChatContainerTabInfo(main.id, tab), table.concat(lines, "\n"))
end

local function OnLink(_, button, _, _, linkType, id)
    if linkType ~= LINK_TYPE then return end
    local line = clickable[tonumber(id)]
    if button ~= MOUSE_BUTTON_INDEX_RIGHT or not line then return true end
    ClearMenu()
    AddMenuItem(GetString(SI_FURYSQUALITYOFLIFE_OWNCHAT_COPY_MESSAGE), function()
        local _, _, _, _, _, text = string.match(line, LINE)
        ShowCopy(GetString(SI_FURYSQUALITYOFLIFE_OWNCHAT_COPY_MESSAGE), Plain(text))
    end)
    AddMenuItem(GetString(SI_FURYSQUALITYOFLIFE_OWNCHAT_COPY_LINE), function()
        ShowCopy(GetString(SI_FURYSQUALITYOFLIFE_OWNCHAT_COPY_LINE), Plain(Shown(line) or ""))
    end)
    AddMenuItem(GetString(SI_FURYSQUALITYOFLIFE_OWNCHAT_COPY_TAB), CopyTab)
    ShowMenu()
    return true
end

-- History
local function PutBack(line)
    local _, kind, guild = string.match(line, LINE)
    local category = kind and CategoryOf(kind, guild)
    if not category then return end
    local id = #clickable + 1
    local text = Shown(line, id)
    if not text then return end
    clickable[id] = line
    for _, container in pairs(CHAT_SYSTEM.containers) do
        for tab, window in ipairs(container.windows) do
            if IsChatContainerTabCategoryEnabled(container.id, tab, category) then
                container:AddEventMessageToWindow(window, text, category)
            end
        end
    end
end

local function BringBack()
    local lines, oldest = {}, GetTimeStamp() - BACK_SECONDS
    NewestFirst(Saved(), savedBefore, function(line)
        if #lines >= BACK_LINES or (TimeOf(line) or 0) < oldest then return false end
        lines[#lines + 1] = line
        return true
    end)
    for i = #lines, 1, -1 do PutBack(lines[i]) end
end

-- Switches
local function Install()
    if installed then return end
    installed = true
    CHAT_ROUTER:RegisterMessageFormatter(EVENT_CHAT_MESSAGE_CHANNEL, OnChannel)
    WrapOthers()
    LINK_HANDLER:RegisterCallback(LINK_HANDLER.LINK_MOUSE_UP_EVENT, OnLink)
    LINK_HANDLER:RegisterCallback(LINK_HANDLER.LINK_CLICKED_EVENT, OnLink)
end

local function Writer()
    return CHAT_ROUTER:GetRegisteredMessageFormatters()[EVENT_CHAT_MESSAGE_CHANNEL]
end

-- Once you are in the world: another chat addon has taken the lines, or they are ours.
local function Settle()
    if not active then return end
    local list = Saved()
    if Writer() == OnChannel then
        WrapOthers()
        BringBack()
        return
    end
    active = false
    for i = #list, savedBefore + 1, -1 do list[i] = nil end
end

function QOL.RefreshOwnChat()
    active = false
    if not S.ownChat then return end
    local writer = Writer()
    if writer ~= gameLine and writer ~= OnChannel then
        QOL.Msg(GetString(SI_FURYSQUALITYOFLIFE_OWNCHAT_OTHER))
        return
    end
    Install()
    active = true
end

function QOL.InitOwnChat()
    S = QOL.SV()
    if S.chatLines then
        for _, list in pairs(S.chatLines) do DropOld(list, MOST_LINES) end
        DropTogether()
    end
    if not S.ownChat or Writer() ~= gameLine then return end
    savedBefore = #Saved()
    Install()
    active = true
    EVENT_MANAGER:RegisterForEvent(NAME, EVENT_PLAYER_ACTIVATED, function()
        EVENT_MANAGER:UnregisterForEvent(NAME, EVENT_PLAYER_ACTIVATED)
        zo_callLater(Settle, SETTLE_MS)
    end)
end
