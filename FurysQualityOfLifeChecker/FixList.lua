-- Fury's Addon Checker: the texts to copy. Copy fix list = the same text as the helper's fix list (always English,
-- tabs between the columns) for the rows the list shows now. Copy errors = the errors shown, with their stacks, with
-- account and character names left out. A long text comes in parts: the game's text box holds only so much.

local C = FurysQualityOfLifeChecker
local S = C.S

local PART_CHARS = 20000
local LEVEL_WORDS = { "MUST", "SHOULD", "TIDY" }
local INTRO = {
    "For an AI assistant: fix every line below, in the file and at the line given. Change nothing else.",
    "Keep what the addon does the same unless a fix says otherwise. Do the MUST lines first.",
    "When done, list what you changed per file. This list comes from reading the code, not from running it:",
    "the addon still has to be tried in game.",
}

local function Cell(text) return (string.gsub(text or "", "[\t\r\n]", " ")) end

local function FileName(row, several)
    if not several then return row.file end
    if row.file == "(folder)" then return row.addon .. "/" end
    return row.addon .. "/" .. row.file
end

local function Row(row, several)
    local found = C.Fill(C.EnglishText(row.rule, "found"), row.args)
    local fix = C.Fill(C.EnglishText(row.rule, "fix"), row.args)
    return table.concat({ LEVEL_WORDS[row.level], Cell(FileName(row, several)), row.line > 0 and tostring(row.line) or "-",
        row.rule, Cell(found), Cell(fix) }, "\t")
end

function C.FixListText(rows)
    local results = C.Results()
    if not results then return "" end
    local several = #results.addons > 1
    local versions, names, seen = {}, {}, {}
    for _, addon in ipairs(results.addons) do versions[tostring(addon.name)] = tostring(addon.version or "") end
    local n, lines = { 0, 0, 0 }, {}
    for _, row in ipairs(rows) do
        n[row.level] = n[row.level] + 1
        if not seen[row.addon] then
            seen[row.addon] = true
            names[#names + 1] = zo_strtrim(row.addon .. " " .. (versions[row.addon] or ""))
        end
        lines[#lines + 1] = Row(row, several)
    end
    local checked = tonumber(results.checked) and os.date("%Y-%m-%d %H:%M", tonumber(results.checked)) or "?"
    local out = { "FIX LIST: " .. table.concat(names, ", "),
        string.format("Checked %s by Fury's Addon Checker %s, rules %s. %d must fix, %d should fix, %d tidy.", checked,
            tostring(results.helper or "?"), tostring(results.rules or "?"), n[1], n[2], n[3]), "" }
    for _, line in ipairs(INTRO) do out[#out + 1] = line end
    out[#out + 1] = ""
    out[#out + 1] = "LEVEL\tFILE\tLINE\tRULE\tFOUND\tFIX"
    for _, line in ipairs(lines) do out[#out + 1] = line end
    return table.concat(out, "\n") .. "\n"
end

-- Names stay out of copied errors: every @account name, and the character names of this account.
function C.NoNames(text)
    text = string.gsub(text, "@[%w_%.%-']+", "@account")
    for i = 1, GetNumCharacters() do
        local name = zo_strformat(SI_UNIT_NAME, (GetCharacterInfo(i)))
        if name and #name > 2 then
            text = string.gsub(text, (string.gsub(name, "%p", "%%%0")), "(character)")
        end
    end
    return C.Theme.Scrub(text)
end

local function When(ts) return os.date("%Y-%m-%d %H:%M", ts) end

function C.ErrorsText(rows)
    local times = 0
    for _, row in ipairs(rows) do times = times + row.e.n end
    local out = { string.format("ERRORS SEEN IN GAME: %d different, %d times, caught by Fury's Addon Checker %s.", #rows,
            times, C.version),
        "Copied " .. When(GetTimeStamp()) .. ". Account and character names are left out.", "",
        "For an AI assistant: each block is one error the game reported, with the addon folder, the file and line,",
        "how often it came and when, then the error and its stack. Fix the cause at that line. Change nothing else.", "",
        "ADDON\tFILE\tLINE\tTIMES\tFIRST\tLAST" }
    for _, row in ipairs(rows) do
        local e = row.e
        out[#out + 1] = table.concat({ e.addon ~= "" and e.addon or "-", e.file ~= "" and e.file or "-",
            e.line > 0 and tostring(e.line) or "-", tostring(e.n), When(e.first), When(e.last) }, "\t")
        out[#out + 1] = e.text
        for _, line in ipairs(e.stack or {}) do out[#out + 1] = line end
        out[#out + 1] = ""
    end
    return C.NoNames(table.concat(out, "\n") .. "\n")
end

-- Whole lines, at most PART_CHARS in a part.
local function Parts(text)
    local parts, current, size = {}, {}, 0
    for line in string.gmatch(text, "([^\n]*)\n") do
        if size + #line + 1 > PART_CHARS and #current > 0 then
            parts[#parts + 1] = table.concat(current, "\n") .. "\n"
            current, size = {}, 0
        end
        current[#current + 1] = line
        size = size + #line + 1
    end
    if #current > 0 then parts[#parts + 1] = table.concat(current, "\n") .. "\n" end
    return parts
end

local copy

local function ShowPart()
    copy.edit:SetText(copy.parts[copy.index] or "")
    copy.part:SetText(string.format(S.PART_N_OF_N, copy.index, #copy.parts))
    copy.part:SetHidden(#copy.parts < 2)
    copy.previous:SetHidden(#copy.parts < 2)
    copy.next:SetHidden(#copy.parts < 2)
    copy.previous:SetEnabled(copy.index > 1)
    copy.next:SetEnabled(copy.index < #copy.parts)
    copy.edit:TakeFocus()
    copy.edit:SelectAll()
end

local function Step(delta)
    copy.index = zo_clamp(copy.index + delta, 1, #copy.parts)
    ShowPart()
end

local function BuildCopy()
    local T = C.Theme
    local cw = FurysQualityOfLifeChecker_Copy
    copy = { win = cw, parts = {}, index = 1 }
    T.Window(cw, { small = true })
    T.CloseTip(cw:GetNamedChild("Close"))
    SCENE_MANAGER:RegisterTopLevel(cw, false)
    local back = WINDOW_MANAGER:CreateControlFromVirtual(cw:GetName() .. "TextBack", cw, "ZO_EditBackdrop")
    back:SetAnchor(TOPLEFT, cw, TOPLEFT, 20, 56)
    back:SetAnchor(BOTTOMRIGHT, cw, BOTTOMRIGHT, -20, -56)
    copy.edit = WINDOW_MANAGER:CreateControlFromVirtual(cw:GetName() .. "Text", back, "ZO_DefaultEditMultiLineForBackdrop")
    T.SkinEdit(back, copy.edit, T.VIOLET)
    copy.edit:SetMaxInputChars(PART_CHARS + 2000)
    local hint = WINDOW_MANAGER:CreateControl(cw:GetName() .. "Hint", cw, CT_LABEL)
    hint:SetFont(T.Font(T.FONT_SMALL))
    T.Paint(hint, T.MUTED)
    hint:SetAnchor(BOTTOMLEFT, cw, BOTTOMLEFT, 20, -18)
    hint:SetText(S.COPY_HINT)
    local all = T.Button(cw:GetName() .. "All", cw, GetString(SI_LIBFURY_W_SELECT_ALL), function()
        copy.edit:TakeFocus()
        copy.edit:SelectAll()
    end, GetString(SI_LIBFURY_W_SELECTS_ALL_THE_TEXT_THEN_PRESS), "main")
    T.FitButton(all)
    all:SetAnchor(BOTTOMRIGHT, cw, BOTTOMRIGHT, -20, -14)
    copy.next = T.Button(cw:GetName() .. "Next", cw, S.NEXT_PART, function() Step(1) end)
    T.FitButton(copy.next)
    copy.next:SetAnchor(RIGHT, all, LEFT, -10, 0)
    copy.part = WINDOW_MANAGER:CreateControl(cw:GetName() .. "Part", cw, CT_LABEL)
    copy.part:SetFont(T.Font(T.FONT_SMALL))
    T.Paint(copy.part, T.SUB)
    copy.part:SetAnchor(RIGHT, copy.next, LEFT, -10, 0)
    copy.previous = T.Button(cw:GetName() .. "Previous", cw, S.PREVIOUS_PART, function() Step(-1) end)
    T.FitButton(copy.previous)
    copy.previous:SetAnchor(RIGHT, copy.part, LEFT, -10, 0)
    T.KeepSize(cw)
end

-- The copy window with `text`, selected for Ctrl+C.
function C.ShowCopy(title, text)
    if text == "" then return end
    if not copy then BuildCopy() end
    copy.win:GetNamedChild("Title"):SetText(title)
    copy.parts, copy.index = Parts(text), 1
    SCENE_MANAGER:ShowTopLevel(copy.win)
    C.Theme.OnTop(copy.win)
    ShowPart()
end

function C.CopyFixList(rows)
    C.ShowCopy(S.COPY_FIX_LIST, C.FixListText(rows or {}))
end

function C.CopyErrors(rows)
    if #rows > 0 then C.ShowCopy(S.COPY_ERRORS, C.ErrorsText(rows)) end
end
