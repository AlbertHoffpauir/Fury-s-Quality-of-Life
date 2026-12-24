-- Fury's Addon Checker: the window (/fchecker). The Code check view lists what the helper found.

local C = FurysQualityOfLifeChecker
local S = C.S

local NAME = "FurysQualityOfLifeChecker_Window"
local PAD = 20
local ROW_H = 26
local HEAD_Y = 136
local DETAIL_H = 150
local FOOT_H = 34
local MAX_ROWS = 2000

local win, list, header, emptyNone, emptyClean
local drops, buttons, detail, foot = {}, {}, {}, {}
local heads = {}
local search, counts, info
local allRows, shownRows, chosen = {}, {}, nil
local builtFor               -- the results table the rows were made from

-- The columns; the last one takes the room that is left.
local COLS = {
    { id = "level", w = 100 },
    { id = "file", w = 220 },
    { id = "line", w = 60, num = true },
    { id = "rule", w = 210 },
    { id = "fix" },
}
local COL_TITLES = { level = "COL_LEVEL", file = "COL_FILE", line = "COL_LINE", rule = "COL_RULE", fix = "COL_FIX" }
local LEVEL_KEYS = { "MUST_FIX", "SHOULD_FIX", "TIDY" }
local COUNT_KEYS = { "N_MUST_FIX", "N_SHOULD_FIX", "N_TIDY" }

local function LevelColor(level)
    local T = C.Theme
    return level == 1 and T.BAD or (level == 2 and T.WARN or T.SUB)
end

local function LevelWord(level) return S[LEVEL_KEYS[level] or "TIDY"] end

-- Text from addon files is shown as written: a single | would start a color or a picture in a label.
local function Shown(text) return (string.gsub(text, "|", "||")) end

-- One row per finding: { rule, level, file, line, code, args... } in the results file. args stay as
-- written for the fix list; the window shows them through Shown.
local function MakeRows(results)
    local rows = {}
    for _, addon in ipairs(results.addons) do
        for _, f in ipairs(type(addon.findings) == "table" and addon.findings or {}) do
            local args, shown = {}, {}
            for i = 6, #f do
                args[#args + 1] = tostring(f[i])
                shown[#shown + 1] = Shown(args[#args])
            end
            local level = zo_clamp(tonumber(f[2]) or 3, 1, 3)
            local row = { addon = tostring(addon.name or "?"), rule = tostring(f[1] or ""), level = level,
                          file = tostring(f[3] or ""), line = tonumber(f[4]) or 0, args = args }
            row.code = Shown(tostring(f[5] or ""))
            row.name = C.RuleText(row.rule, "name")
            row.fix = C.Fill(C.RuleText(row.rule, "fix"), shown)
            row.found = C.Fill(C.RuleText(row.rule, "found"), shown)
            rows[#rows + 1] = row
        end
    end
    return rows
end

local function Cell(row, id)
    if id == "level" then return LevelWord(row.level) end
    if id == "line" then return row.line > 0 and tostring(row.line) or "-" end
    if id == "rule" then return row.name end
    return row[id] or ""
end

-- How a column sorts: level and line as numbers, the rest as text.
local function SortValue(row, id)
    if id == "level" then return LevelWord(row.level), row.level end
    if id == "line" then return row.line end
    return Cell(row, id)
end

local function Addons(results)
    local names, seen = {}, {}
    for _, addon in ipairs(results.addons) do
        local n = tostring(addon.name or "?")
        if not seen[n] then
            seen[n] = true
            names[#names + 1] = n
        end
    end
    table.sort(names, function(a, b) return zo_strlower(a) < zo_strlower(b) end)
    return names
end

-- The list
local function PlaceCells(control, width)
    local x = 0
    for i, col in ipairs(COLS) do
        local label = control:GetNamedChild("C" .. i)
        local w = col.w or math.max(120, width - x)
        label:ClearAnchors()
        label:SetAnchor(LEFT, control, LEFT, x + 6, 0)
        label:SetDimensions(w - 12, ROW_H)
        label:SetHorizontalAlignment(col.num and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT)
        x = x + w
    end
end

local function SetupRow(control, data)
    local T = C.Theme
    local row = data.row
    control.furyRow = row
    if not control.furyReady then
        control.furyReady = true
        T.Paint(control:GetNamedChild("Back"), T.STRIPE)
        T.Paint(control:GetNamedChild("Chosen"), T.SELECT)
        T.Paint(control:GetNamedChild("Highlight"), T.HOVER)
        for i = 2, 5 do control:GetNamedChild("C" .. i):SetFont(T.Font(LibFury.FONT_16)) end
        control:GetNamedChild("C1"):SetFont(T.Font(T.FONT_BOLD))
    end
    local width = list:GetWidth() - 16
    control:SetWidth(width)
    PlaceCells(control, width)
    control:GetNamedChild("Back"):SetHidden(data.index % 2 == 0)
    control:GetNamedChild("Chosen"):SetHidden(row ~= chosen)
    control:GetNamedChild("Highlight"):SetHidden(true)
    for i, col in ipairs(COLS) do
        local label = control:GetNamedChild("C" .. i)
        label:SetText(Cell(row, col.id))
        T.Paint(label, i == 1 and LevelColor(row.level) or (col.id == "fix" and T.TEXT or T.SUB))
    end
end

-- The detail pane: rule and place, the code line, what was found, why it matters and the fix.
local function ShowDetail(row)
    local T = C.Theme
    for _, label in pairs(detail) do label:SetHidden(row == nil) end
    if not row then return end
    local place = row.line > 0 and string.format(S.FILE_LINE, row.file, row.line) or row.file
    if #(Addons(builtFor)) > 1 then place = row.addon .. " / " .. place end
    detail.title:SetText(LevelColor(row.level):Colorize(LevelWord(row.level)) .. "  " .. row.name .. "  ·  " .. place)
    detail.code:SetText(zo_strtrim(row.code) ~= "" and zo_strtrim(row.code) or "-")
    detail.found:SetText(row.found)
    detail.why:SetText(T.MUTED:Colorize(S.WHY) .. " " .. C.RuleText(row.rule, "why"))
    detail.fix:SetText(T.MUTED:Colorize(S.FIX) .. " " .. row.fix)
end

function C.RowEnter(control)
    control:GetNamedChild("Highlight"):SetHidden(false)
    local row = control.furyRow
    if row and row.found ~= "" then C.Theme.ShowTip(control, row.found) end
end

function C.RowExit(control)
    control:GetNamedChild("Highlight"):SetHidden(true)
    C.Theme.HideTip()
end

function C.RowClick(control, button, upInside)
    if not upInside or button ~= MOUSE_BUTTON_INDEX_LEFT or not control.furyRow then return end
    chosen = control.furyRow
    ZO_ScrollList_RefreshVisible(list)
    ShowDetail(chosen)
end

function C.HeadClick(label, button, upInside)
    if not upInside or button ~= MOUSE_BUTTON_INDEX_LEFT then return end
    local col = COLS[label.furyIndex]
    local s = C.SV().sort
    if s.col == col.id then s.desc = not s.desc else s.col, s.desc = col.id, false end
    C.Refresh()
end

local function LayoutHeads()
    local width = list:GetWidth() - 16
    local s = C.SV().sort
    local x = 0
    for i, col in ipairs(COLS) do
        local head = heads[i]
        local w = col.w or math.max(120, width - x)
        head:ClearAnchors()
        head:SetAnchor(LEFT, header, LEFT, x + 6, 0)
        head:SetDimensions(w - 12, ROW_H)
        head:SetHorizontalAlignment(col.num and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT)
        head:SetText(C.Theme.HeadText(S[COL_TITLES[col.id]], col.id == s.col, s.desc))
        x = x + w
    end
end

-- Building
local function Label(name, parent, font, color)
    local T = C.Theme
    local label = WINDOW_MANAGER:CreateControl(name, parent, CT_LABEL)
    label:SetFont(T.Font(font or T.FONT_BODY))
    T.Paint(label, color or T.TEXT)
    return label
end

local function OpenHelperPage() RequestOpenUnsafeURL(C.HELPER_URL) end

function C.ReadNewResults()
    C.Theme.Confirm(S.READ_TITLE, S.READ_TEXT, S.READ_YES, function() ReloadUI("ingame") end)
end

local function BuildBars()
    local T = C.Theme
    local bar = WINDOW_MANAGER:CreateControl(NAME .. "Bar", win, CT_CONTROL)
    bar:SetAnchor(TOPLEFT, win, TOPLEFT, PAD, 58)
    bar:SetAnchor(TOPRIGHT, win, TOPRIGHT, -PAD, 58)
    bar:SetHeight(30)
    win.furyBar = bar
    drops.view = T.DropDown(NAME .. "View", bar)
    drops.addon = T.DropDown(NAME .. "Addon", bar)
    drops.level = T.DropDown(NAME .. "Level", bar)
    drops.rule = T.DropDown(NAME .. "Rule", bar)
    buttons.read = T.Button(NAME .. "Read", bar, S.READ_NEW, C.ReadNewResults, S.READ_NEW_TIP)
    buttons.copy = T.Button(NAME .. "Copy", bar, S.COPY_FIX_LIST, function() C.CopyFixList(shownRows) end,
        S.COPY_FIX_LIST_TIP, "main")
    T.FitButton(buttons.read)
    T.FitButton(buttons.copy)

    local bar2 = WINDOW_MANAGER:CreateControl(NAME .. "Bar2", win, CT_CONTROL)
    bar2:SetAnchor(TOPLEFT, bar, BOTTOMLEFT, 0, 8)
    bar2:SetAnchor(TOPRIGHT, bar, BOTTOMRIGHT, 0, 8)
    bar2:SetHeight(30)
    search = T.SearchBox(NAME .. "Search", bar2, 220, GetString(SI_LIBFURY_W_SEARCH), function() C.Refresh() end, S.SEARCH_TIP)
    search:SetAnchor(LEFT, bar2, LEFT, 0, 0)
    counts = Label(NAME .. "Counts", bar2, T.FONT_BODY, T.TEXT)
    counts:SetAnchor(LEFT, search, RIGHT, 16, 0)
    info = Label(NAME .. "Info", bar2, T.FONT_SMALL, T.MUTED)
    info:SetAnchor(RIGHT, bar2, RIGHT, 0, 0)
end

local function BuildList()
    local T = C.Theme
    header = WINDOW_MANAGER:CreateControl(NAME .. "Header", win, CT_CONTROL)
    header:SetAnchor(TOPLEFT, win, TOPLEFT, PAD, HEAD_Y)
    header:SetAnchor(TOPRIGHT, win, TOPRIGHT, -PAD, HEAD_Y)
    header:SetHeight(ROW_H)
    local line = T.Rect(NAME .. "HeaderLine", header, T.EDGE, DL_CONTROLS, 0)
    line:SetAnchor(BOTTOMLEFT, header, BOTTOMLEFT, 0, 0)
    line:SetAnchor(BOTTOMRIGHT, header, BOTTOMRIGHT, 0, 0)
    line:SetHeight(1)
    for i = 1, #COLS do
        local head = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "Head" .. i, header, "FurysQualityOfLifeChecker_Head")
        head:SetFont(T.Font(T.FONT_HEADER))
        T.Paint(head, T.BLUE)
        head.furyIndex = i
        heads[i] = head
    end
    list = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "List", win, "ZO_ScrollList")
    list:SetAnchor(TOPLEFT, header, BOTTOMLEFT, 0, 2)
    list:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -PAD, -(DETAIL_H + FOOT_H))
    ZO_ScrollList_AddDataType(list, 1, "FurysQualityOfLifeChecker_Row", ROW_H, SetupRow)
end

local function BuildDetail()
    local T = C.Theme
    local pane = WINDOW_MANAGER:CreateControl(NAME .. "Detail", win, CT_CONTROL)
    pane:SetAnchor(TOPLEFT, list, BOTTOMLEFT, 0, 8)
    pane:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -PAD, -FOOT_H)
    local edge = T.Rect(NAME .. "DetailLine", pane, T.EDGE, DL_CONTROLS, 0)
    edge:SetAnchor(TOPLEFT, pane, TOPLEFT, 0, 0)
    edge:SetAnchor(TOPRIGHT, pane, TOPRIGHT, 0, 0)
    edge:SetHeight(1)
    local spec = { { "title", T.FONT_BOLD, T.TEXT, 8 }, { "code", T.FONT_SMALL, T.MUTED, 4 }, { "found", T.FONT_BODY, T.TEXT, 4 },
                   { "why", T.FONT_BODY, T.SUB, 2 }, { "fix", T.FONT_BODY, T.TEXT, 2 } }
    local previous
    for _, s in ipairs(spec) do
        local label = Label(NAME .. "Detail" .. s[1], pane, s[2], s[3])
        label:SetAnchor(TOPLEFT, previous or pane, previous and BOTTOMLEFT or TOPLEFT, 0, s[4])
        label:SetAnchor(TOPRIGHT, previous or pane, previous and BOTTOMRIGHT or TOPRIGHT, 0, s[4])
        label:SetMaxLineCount(s[1] == "code" and 1 or 2)
        label:SetWrapMode(TEXT_WRAP_MODE_ELLIPSIS)
        detail[s[1]] = label
        previous = label
    end
end

local function BuildFoot()
    local T = C.Theme
    foot.versions = Label(NAME .. "Versions", win, T.FONT_SMALL, T.MUTED)
    foot.versions:SetAnchor(BOTTOMLEFT, win, BOTTOMLEFT, PAD, -10)
    foot.get = T.Button(NAME .. "Get", win, S.GET_IT, OpenHelperPage, S.GET_IT_TIP)
    T.FitButton(foot.get)
    foot.get:SetAnchor(BOTTOMRIGHT, win, BOTTOMRIGHT, -PAD, -6)
    foot.newer = Label(NAME .. "Newer", win, T.FONT_SMALL, T.BLUE)
    foot.newer:SetAnchor(RIGHT, foot.get, LEFT, -10, 0)
end

local function Layout()
    if not win then return end
    LayoutHeads()
    ZO_ScrollList_RefreshVisible(list)
end

local function Build()
    local T = C.Theme
    win = FurysQualityOfLifeChecker_Window
    T.Window(win)
    SCENE_MANAGER:RegisterTopLevel(win, false)
    T.SetTitle(win, C.title, C.version)
    local close = win:GetNamedChild("Close")
    T.CloseTip(close)
    local start = T.StartButton(win, C.ShowGuide, S.START_TIP)
    T.TitleIcons(win, close, start)
    BuildBars()
    BuildList()
    BuildDetail()
    BuildFoot()
    emptyNone = T.EmptyState(NAME .. "EmptyNone", win, S.GET_IT, OpenHelperPage, S.GET_IT_TIP)
    emptyNone.label:SetWidth(560)
    emptyClean = T.EmptyState(NAME .. "EmptyClean", win)
    T.KeepSize(win, { onSize = Layout })
end

-- Filling
local function FillDrops(results, rows)
    local T = C.Theme
    local sv = C.SV()
    T.SetDrop(drops.view, { prefix = S.VIEW_PREFIX, choices = { { id = "code", label = S.VIEW_CODE } }, value = "code",
        allId = false, tip = S.VIEW_TIP, onPick = function() C.Refresh() end })

    local addonChoices = { { id = "all", label = S.ALL_ADDONS } }
    for _, n in ipairs(Addons(results)) do addonChoices[#addonChoices + 1] = { id = n, label = n } end
    T.SetDrop(drops.addon, { prefix = S.ADDON_PREFIX, choices = addonChoices, value = sv.addon, allId = "all",
        tip = S.ADDON_TIP, onPick = function(id) sv.addon = id C.Refresh() end })

    local levelChoices = { { id = 0, label = S.ALL_LEVELS } }
    for level = 1, 3 do levelChoices[#levelChoices + 1] = { id = level, label = LevelWord(level) } end
    T.SetDrop(drops.level, { prefix = S.SHOW_PREFIX, choices = levelChoices, value = sv.level, allId = 0,
        tip = S.SHOW_TIP, onPick = function(id) sv.level = id C.Refresh() end })

    local ruleChoices, seen = {}, {}
    for _, row in ipairs(rows) do
        if not seen[row.rule] then
            seen[row.rule] = true
            ruleChoices[#ruleChoices + 1] = { id = row.rule, label = row.name }
        end
    end
    table.sort(ruleChoices, function(a, b) return zo_strlower(a.label) < zo_strlower(b.label) end)
    table.insert(ruleChoices, 1, { id = "all", label = S.ALL_RULES })
    T.SetDrop(drops.rule, { prefix = S.RULE_PREFIX, choices = ruleChoices, value = sv.rule, allId = "all",
        tip = S.RULE_TIP, onPick = function(id) sv.rule = id C.Refresh() end })
end

-- The count line counts every finding of the chosen addons, whatever the other filters show.
local function FillCounts(results, rows)
    local T = C.Theme
    local sv = C.SV()
    local n = { 0, 0, 0 }
    for _, row in ipairs(rows) do
        if sv.addon == "all" or row.addon == sv.addon then n[row.level] = n[row.level] + 1 end
    end
    local parts = {}
    for level = 1, 3 do
        parts[level] = LevelColor(level):Colorize(string.format(S[COUNT_KEYS[level]], T.Num(n[level])))
    end
    local files, lines, more = 0, 0, 0
    for _, addon in ipairs(results.addons) do
        if sv.addon == "all" or tostring(addon.name) == sv.addon then
            files = files + (tonumber(addon.files) or 0)
            lines = lines + (tonumber(addon.lines) or 0)
            more = more + (tonumber(addon.more) or 0)
        end
    end
    local text = table.concat(parts, "  ·  ")
    if more > 0 then text = text .. "  " .. T.MUTED:Colorize(string.format(S.N_MORE, T.Num(more))) end
    counts:SetText(text)
    local when = tonumber(results.checked) and T.DateTime(tonumber(results.checked)) or "?"
    info:SetText(string.format(S.INFO_LINE, T.Num(files), T.Num(lines), when))
end

local function FillFoot(results)
    local newer = results and C.Newer(C.NEWEST_HELPER, results.helper)
    if results then
        foot.versions:SetText(string.format(S.VERSIONS, tostring(results.helper or "?"), tostring(results.rules or "?")))
    else
        foot.versions:SetText("")
    end
    foot.newer:SetText(newer and string.format(S.NEWER_HELPER, C.NEWEST_HELPER) or "")
    foot.newer:SetHidden(not newer)
    foot.get:SetHidden(not newer)
end

local function Filtered(rows)
    local sv = C.SV()
    local kept = {}
    for _, row in ipairs(rows) do
        if (sv.addon == "all" or row.addon == sv.addon) and (sv.level == 0 or row.level == sv.level)
            and (sv.rule == "all" or row.rule == sv.rule) then
            kept[#kept + 1] = row
        end
    end
    kept = C.Theme.SearchRows(kept, search:GetSearch(), function(row)
        return table.concat({ row.addon, row.file, row.name, row.found, row.fix, row.code }, " ")
    end)
    local s = sv.sort
    kept = C.Theme.SortRows(kept, function(row) return SortValue(row, "line") end, false)
    kept = C.Theme.SortRows(kept, function(row) return row.file end, false)
    return C.Theme.SortRows(kept, function(row) return SortValue(row, s.col) end, s.desc)
end

local function ShowParts(hasResults, empty)
    for _, d in pairs(drops) do d:SetHidden(not hasResults) end
    for _, b in pairs(buttons) do b:SetHidden(not hasResults) end
    search:SetHidden(not hasResults)
    counts:SetHidden(not hasResults)
    info:SetHidden(not hasResults)
    header:SetHidden(not hasResults or empty)
    list:SetHidden(not hasResults or empty)
end

function C.Refresh()
    if not win or win:IsHidden() then return end
    local T = C.Theme
    local results = C.Results()
    FillFoot(results)
    if not results then
        ShowParts(false, true)
        ShowDetail(nil)
        T.ShowEmpty(emptyClean, nil)
        T.ShowEmpty(emptyNone, S.EMPTY_STEPS)
        return
    end
    T.ShowEmpty(emptyNone, nil)
    if builtFor ~= results then
        allRows, builtFor, chosen = MakeRows(results), results, nil
    end
    local sv = C.SV()
    if sv.addon ~= "all" and not ZO_IsElementInNumericallyIndexedTable(Addons(results), sv.addon) then
        sv.addon = "all"
    end
    FillDrops(results, allRows)
    FillCounts(results, allRows)
    shownRows = Filtered(allRows)
    ShowParts(true, #shownRows == 0)
    T.ShowEmpty(emptyClean, #shownRows == 0 and (#allRows == 0 and S.NOTHING_FOUND or S.NOTHING_SHOWN) or nil)
    T.LayoutBar(win.furyBar, { drops.view, drops.addon, drops.level, drops.rule }, { buttons.read, buttons.copy })
    LayoutHeads()

    local stillThere = false
    for _, row in ipairs(shownRows) do if row == chosen then stillThere = true end end
    if not stillThere then chosen = shownRows[1] end
    ZO_ScrollList_Clear(list)
    local data = ZO_ScrollList_GetDataList(list)
    for i, row in ipairs(shownRows) do
        if i > MAX_ROWS then break end
        data[#data + 1] = ZO_ScrollList_CreateDataEntry(1, { row = row, index = i })
    end
    ZO_ScrollList_Commit(list)
    ShowDetail(chosen)
end

-- Showing
function C.ShowWindow()
    if not win then Build() end
    if win:IsHidden() then SCENE_MANAGER:ShowTopLevel(win) end
    C.Theme.OnTop(win)
    C.Refresh()
end

function C.HideWindow()
    if win then SCENE_MANAGER:HideTopLevel(win) end
end

function C.ToggleWindow()
    if win and not win:IsHidden() then C.HideWindow() else C.ShowWindow() end
end

function C.ShowGuide()
    C.Theme.StartPage(FurysQualityOfLifeChecker_StartHere, S.GUIDE_INTRO, {
        { title = S.GUIDE_GET_TITLE, lines = { S.GUIDE_GET_1, S.GUIDE_GET_2 } },
        { title = S.GUIDE_READ_TITLE, lines = { S.GUIDE_READ_1, S.GUIDE_READ_2, S.GUIDE_READ_3 } },
        { title = S.GUIDE_LIMITS_TITLE, lines = { S.GUIDE_LIMITS_1, S.GUIDE_LIMITS_2 } },
    })
end
