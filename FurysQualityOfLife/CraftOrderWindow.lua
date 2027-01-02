-- Crafting order: its window, with the New order and Accepted orders tabs. See CraftOrder.lua.

local QOL = FurysQualityOfLife
local I = QOL.orderInner
local NAME, Ready, Line, Refresh, Orders, SentCount = I.NAME, I.Ready, I.Line, I.Refresh, I.Orders, I.SentCount
local CraftedIn, TakeMatch, ShareOut, TabTexts, Add = I.CraftedIn, I.TakeMatch, I.ShareOut, I.TabTexts, I.Add
local PieceWords, StopWaiting = I.PieceWords, I.StopWaiting

local SCENE = "FurysQualityOfLifeCraftOrder"
local W, H = 760, 740
local MAX_MISSING = 20   -- pieces the "Missing pieces" pop-up names

local ShowOrders   -- draws the Accepted orders tab (below)

local function Label(name, parent, font, color)
    local label = WINDOW_MANAGER:CreateControl(name, parent, CT_LABEL)
    label:SetFont(QOL.Theme.Font(font))
    label:SetColor(color:UnpackRGBA())
    return label
end

-- A list of pieces with links to click. An order can have 30 pieces and more, so it scrolls.
-- The caller anchors .scroll.
local function PieceList(name, page, font)
    local T = QOL.Theme
    local scroll = WINDOW_MANAGER:CreateControlFromVirtual(name .. "Scroll", page, "ZO_ScrollContainer")
    local child = scroll:GetNamedChild("ScrollChild")
    local label = Label(name, child, font, T.TEXT)
    label:SetAnchor(TOPLEFT, child, TOPLEFT, 0, 0)
    label:SetWidth(W - 64)   -- leaves room for the scroll bar
    label:SetMouseEnabled(true)
    label:SetLinkEnabled(true)
    label:SetHandler("OnLinkMouseUp", function(_, _, link, button)
        ZO_LinkHandler_OnLinkMouseUp(link, button, label)
    end)
    label.scroll = scroll
    return label
end

-- The Accepted orders tab
local ROW_H = 28
local COLUMNS = {
    { key = "name", width = 210, text = SI_FURYSQUALITYOFLIFE_CRAFT_COL_FOR },
    { key = "level", width = 70, text = SI_FURYSQUALITYOFLIFE_CRAFT_COL_LEVEL },
    { key = "made", width = 100, text = SI_FURYSQUALITYOFLIFE_CRAFT_COL_MADE },
    { key = "tip", width = 90, text = SI_FURYSQUALITYOFLIFE_CRAFT_COL_TIP },
    { key = "time", width = 105, text = SI_FURYSQUALITYOFLIFE_CRAFT_COL_ACCEPTED },
    { key = "status", width = 115, text = SI_FURYSQUALITYOFLIFE_CRAFT_COL_STATUS },
}

-- What a row shows: the order, the slots of its finished pieces, and its cells.
local function RowData(order, mine)
    local T = QOL.Theme
    local sent, inBag, total = SentCount(order), 0, #order.links
    for _ in pairs(mine) do inBag = inBag + 1 end
    local status, color
    if order.done then
        status, color = SI_FURYSQUALITYOFLIFE_CRAFT_DONE, T.MUTED
    elseif sent + inBag == total then
        status, color = SI_FURYSQUALITYOFLIFE_CRAFT_READY, T.GOOD
    elseif order.paused then
        status, color = SI_FURYSQUALITYOFLIFE_CRAFT_STOPPED, T.MUTED
    elseif sent > 0 then
        status, color = SI_FURYSQUALITYOFLIFE_CRAFT_PART_SENT, T.BLUE
    else
        status, color = SI_FURYSQUALITYOFLIFE_CRAFT_MAKING, T.WARN
    end
    return { order = order, mine = mine, made = sent + inBag, ready = I.IsReady(order, mine), inBag = inBag, color = color, cells = {
        name = order.name, level = order.level, tip = LibFury.Num(order.tip), time = T.Date(order.time),
        made = zo_strformat(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_N_OF_N), sent + inBag, total),
        status = GetString(status) } }
end

local function SortValue(row, key)
    local order = row.order
    if key == "made" then return row.cells.made, row.made end
    if key == "tip" then return row.cells.tip, order.tip end
    if key == "time" then return row.cells.time, order.time end
    if key == "level" then
        -- champion levels after the plain ones
        local cp = string.match(order.level, "^CP(%d+)$")
        return order.level, cp and 1000 + tonumber(cp) or tonumber(order.level)
    end
    return row.cells[key]
end

local function SearchWords(row)
    local words = { row.order.name, row.cells.status }
    for _, link in ipairs(row.order.links) do words[#words + 1] = PieceWords(link) end
    return table.concat(words, " ")
end

local function Remove(order)
    QOL.Theme.Confirm(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_REMOVE),
        zo_strformat(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_REMOVE_ASK), order.name),
        GetString(SI_FURYSQUALITYOFLIFE_CRAFT_REMOVE), function()
            local orders = Orders()
            for i, other in ipairs(orders) do
                if other == order then
                    table.remove(orders, i)
                    break
                end
            end
            if I.mailing and I.mailing.order == order then StopWaiting() end
            if I.win.picked == order then I.win.picked = nil end
            I.OrdersChanged()
            ShowOrders()
        end, nil, "danger")
end

local function Pick(order)
    I.win.picked = order
    ShowOrders()
    ZO_Scroll_ResetToTop(I.win.pieces.scroll)
end

-- Marks an order done. Pieces that are neither mailed nor in the backpack are named first,
--  with a word when one is in the bank.
local function MarkDone(order)
    local function Close()
        order.done = true
        I.OrdersChanged()
        ShowOrders()
    end
    local mine, lines, bank = ShareOut(order)[order], {}, nil
    for i, link in ipairs(order.links) do
        if not order.sent[i] and not mine[i] then
            bank = bank or CraftedIn(BAG_BANK, BAG_SUBSCRIBER_BANK)
            local text = i .. ". " .. PieceWords(link)
            if TakeMatch(bank, link) then
                text = text .. " (" .. GetString(SI_FURYSQUALITYOFLIFE_CRAFT_IN_BANK) .. ")"
            end
            lines[#lines + 1] = text
        end
    end
    if #lines == 0 then
        Close()
        return
    end
    if #lines > MAX_MISSING then   -- the pop-up must fit on the screen
        local more = #lines - MAX_MISSING
        for i = #lines, MAX_MISSING + 1, -1 do lines[i] = nil end
        lines[#lines + 1] = zo_strformat(GetString(SI_FURYSQUALITYOFLIFE_HE_AND_MORE), more)
    end
    QOL.Theme.Confirm(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MISSING),
        zo_strformat(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MISSING_TEXT), order.name) .. "\n\n" .. table.concat(lines, "\n"),
        GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MARK_DONE), Close)
end

-- After a choice that changes the order: the list shows it at once.
local function Then(job)
    return function()
        job()
        ShowOrders()
    end
end

local function CraftPicks(row)
    local order = row.order
    if not I.CanCraft(order) or row.ready then return {} end
    local picks = {}
    if I.InWork(order) then
        picks[1] = { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_SHOW_STOP), tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_SHOW_STOP_TIP),
            run = function()
                SCENE_MANAGER:Hide(SCENE)
                I.PanelOn()
            end }
        picks[2] = { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_STOP), tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_STOP_TIP),
            run = Then(function() I.PauseOrder(order) end) }
    else
        picks[1] = { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MAKE), tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MAKE_TIP),
            run = Then(function() I.StartOrder(order) end) }
    end
    if #I.LostPieces(order, row.mine) > 0 then
        picks[#picks + 1] = { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_AGAIN), tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_AGAIN_TIP),
            run = Then(function() I.MakeLostAgain(order, row.mine) end) }
    end
    return picks
end

-- What can be done with an order at its stage: the buttons under the list, and the right-click menu.
local function Picks(row)
    local order = row.order
    local remove = { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_REMOVE), tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_REMOVE_TIP),
        run = function() Remove(order) end, kind = "danger" }
    if order.done then
        return { { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MARK_OPEN), tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MARK_OPEN_TIP),
            run = Then(function()
                order.done = false
                I.OrdersChanged()
            end) }, remove }
    end
    local picks = CraftPicks(row)
    -- Orders whose pieces this addon can't make are mailed with a list to attach by hand, as before.
    if row.inBag > 0 or not I.CanCraft(order) then
        for _, pick in ipairs(I.MailPicks(order)) do picks[#picks + 1] = pick end
    end
    if picks[1] then picks[1].kind = "main" end
    picks[#picks + 1] = { text = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MARK_DONE),
        tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MARK_DONE_TIP),
        run = function() MarkDone(order) end }
    picks[#picks + 1] = remove
    return picks
end

local function RowMenu(row)
    ClearMenu()
    for _, pick in ipairs(Picks(row.data)) do AddMenuItem(pick.text, pick.run) end
    ShowMenu(row.control)
end

local function MakeRow(index)
    local T = QOL.Theme
    local name = NAME .. "Row" .. index
    local control = WINDOW_MANAGER:CreateControl(name, I.win.child, CT_CONTROL)
    control:SetDimensions(W - 60, ROW_H)
    control:SetAnchor(TOPLEFT, I.win.child, TOPLEFT, 0, (index - 1) * ROW_H)
    control:SetMouseEnabled(true)
    local light = T.Rect(name .. "Highlight", control, T.VIOLET, DL_BACKGROUND, 1)
    light:SetAnchorFill(control)
    light:SetHidden(true)
    local row = { control = control, light = light, cells = {} }
    local x = 6
    for _, column in ipairs(COLUMNS) do
        local cell = Label(name .. column.key, control, T.FONT_BODY, T.TEXT)
        cell:SetDimensions(column.width - 6, ROW_H)
        cell:SetAnchor(TOPLEFT, control, TOPLEFT, x, 0)
        cell:SetVerticalAlignment(TEXT_ALIGN_CENTER)
        cell:SetWrapMode(TEXT_WRAP_MODE_ELLIPSIS)
        cell:SetMaxLineCount(1)
        row.cells[column.key] = cell
        x = x + column.width
    end
    T.Tip(control, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_ROW_TIP))
    control:SetHandler("OnMouseUp", function(_, button, upInside)
        if not upInside then return end
        T.HideTip()
        if button == MOUSE_BUTTON_INDEX_RIGHT then RowMenu(row) else Pick(row.data.order) end
    end)
    I.win.rows[index] = row
    return row
end

-- The Status cell of a ready order is a button: with C.O.D. when the order has a tip left.
local function MailButton(row)
    local T = QOL.Theme
    row.mail = T.Button(row.control:GetName() .. "Mail", row.control, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_MAIL_IT), function()
        T.HideTip()
        I.MailPicks(row.data.order)[1].run()
    end, function() return I.MailPicks(row.data.order)[1].tip end, "main")
    row.mail:SetHeight(ROW_H - 4)
    row.mail:SetAnchor(LEFT, row.cells.status, LEFT, 0, 0)
    T.FitButton(row.mail)
end

local function FillRow(row, data)
    row.data = data
    for key, cell in pairs(row.cells) do cell:SetText(data.cells[key]) end
    row.cells.status:SetColor(data.color:UnpackRGBA())
    row.cells.status:SetHidden(data.ready)
    if data.ready and not row.mail then MailButton(row) end
    if row.mail then row.mail:SetHidden(not data.ready) end
    row.light:SetHidden(data.order ~= I.win.picked)
    row.light:SetAlpha(0.25)
    row.control:SetHidden(false)
end

-- Under the list: the pieces of the order you clicked, each with where it stands.
local function FillPieces(row)
    local T = QOL.Theme
    if not row then
        I.win.piecesHead:SetText(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_PICK_ONE))
        I.win.pieces:SetText("")
        I.FillButtons(I.win.picks, {}, W - 32)
        return
    end
    local order, lines = row.order, {}
    I.FillButtons(I.win.picks, Picks(row), W - 32)
    I.win.piecesHead:SetText(zo_strformat(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_PIECES_OF), order.name))
    for i, link in ipairs(order.links) do
        local state = T.WARN:Colorize(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_P_TO_MAKE))
        if order.sent[i] then
            state = T.BLUE:Colorize(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_P_MAILED))
        elseif row.mine[i] then
            state = T.GOOD:Colorize(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_P_IN_BAG))
        elseif order.done then
            state = T.MUTED:Colorize(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_DONE))
        end
        lines[i] = i .. ". " .. Line({ link = link }) .. "  ·  " .. state
    end
    I.win.pieces:SetText(table.concat(lines, "\n"))
end

local function Heads()
    local sv, T = QOL.SV(), QOL.Theme
    for _, column in ipairs(COLUMNS) do
        I.win.heads[column.key]:SetText(T.HeadText(GetString(column.text), sv.craftSort == column.key, sv.craftDown))
    end
end

function ShowOrders()
    local sv, T = QOL.SV(), QOL.Theme
    TabTexts()
    Heads()
    T.SetDrop(I.win.view, { prefix = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_VIEW) .. " ", value = sv.craftView,
        choices = {
            { id = "all", label = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_VIEW_ALL) },
            { id = "done", label = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_DONE) },
            { id = "open", label = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_VIEW_OPEN) },
        },
        tip = GetString(SI_FURYSQUALITYOFLIFE_CRAFT_VIEW_TIP),
        onPick = function(value)
            QOL.SV().craftView = value
            ShowOrders()
        end })
    local shares, list, picked = ShareOut(), {}, nil
    for _, order in ipairs(Orders()) do
        local row = RowData(order, shares[order])
        if order == I.win.picked then picked = row end
        if sv.craftView == "all" or (sv.craftView == "done") == (order.done == true) then
            list[#list + 1] = row
        end
    end
    list = T.SearchRows(list, I.win.search:GetSearch(), SearchWords)
    list = T.SortRows(list, function(row) return SortValue(row, sv.craftSort) end, sv.craftDown)
    for i, data in ipairs(list) do FillRow(I.win.rows[i] or MakeRow(i), data) end
    for i = #list + 1, #I.win.rows do I.win.rows[i].control:SetHidden(true) end
    I.win.child:SetHeight(#list * ROW_H)
    I.win.empty:SetHidden(#list > 0)
    I.win.empty:SetText(GetString(#Orders() == 0 and SI_FURYSQUALITYOFLIFE_CRAFT_NONE_YET or SI_FURYSQUALITYOFLIFE_CRAFT_NONE_HERE))
    FillPieces(picked)
end

local function SortBy(key)
    local sv = QOL.SV()
    if sv.craftSort == key then
        sv.craftDown = not sv.craftDown
    else
        sv.craftSort, sv.craftDown = key, false
    end
    ShowOrders()
end

local function MakeOrdersPage(page)
    local T = QOL.Theme
    I.win.rows, I.win.heads = {}, {}
    I.win.view = T.DropDown(NAME .. "View", page)
    I.win.view:SetAnchor(TOPLEFT, page, TOPLEFT, 0, 0)
    I.win.search = T.SearchBox(NAME .. "Search", page, 250, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_SEARCH),
        function() ShowOrders() end)
    I.win.search:SetAnchor(TOPRIGHT, page, TOPRIGHT, 0, 0)
    local x = 6
    for _, column in ipairs(COLUMNS) do
        local key = column.key
        local head = LibFury.Make(NAME .. "Head" .. key, page, "Button", { OnClicked = function() SortBy(key) end })
        head:SetFont(T.Font(T.FONT_SMALL))
        head:SetNormalFontColor(T.SUB:UnpackRGBA())
        head:SetMouseOverFontColor(T.TEXT:UnpackRGBA())
        head:SetDimensions(column.width - 6, 24)
        head:SetHorizontalAlignment(TEXT_ALIGN_LEFT)
        head:SetAnchor(TOPLEFT, page, TOPLEFT, x, 40)
        T.Tip(head, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_SORT_TIP))
        I.win.heads[key] = head
        x = x + column.width
    end
    local scroll = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "Scroll", page, "ZO_ScrollContainer")
    scroll:SetAnchor(TOPLEFT, page, TOPLEFT, 0, 66)
    scroll:SetAnchor(TOPRIGHT, page, TOPRIGHT, 0, 66)
    scroll:SetHeight(ROW_H * 8)
    I.win.child = scroll:GetNamedChild("ScrollChild")
    I.win.empty = Label(NAME .. "Empty", page, T.FONT_BODY, T.MUTED)
    I.win.empty:SetAnchor(TOPLEFT, page, TOPLEFT, 6, 74)
    I.win.empty:SetAnchor(TOPRIGHT, page, TOPRIGHT, -6, 74)
    I.win.piecesHead = Label(NAME .. "PiecesHead", page, T.FONT_BODY, T.WARN)
    I.win.piecesHead:SetAnchor(TOPLEFT, scroll, BOTTOMLEFT, 6, 10)
    I.win.picks = WINDOW_MANAGER:CreateControl(NAME .. "Picks", page, CT_CONTROL)
    I.win.picks:SetWidth(W - 32)
    I.win.picks:SetAnchor(TOPLEFT, I.win.piecesHead, BOTTOMLEFT, 0, 6)
    I.win.pieces = PieceList(NAME .. "Pieces", page, T.FONT_SMALL)
    I.win.pieces.scroll:SetAnchor(TOPLEFT, I.win.picks, BOTTOMLEFT, 0, 8)
    I.win.pieces.scroll:SetAnchor(BOTTOMRIGHT, page, BOTTOMRIGHT, 0, 0)
end

-- The window
local function ShowTab(key)
    for name, tab in pairs(I.win.tabs) do
        QOL.Theme.TabActive(tab.button, name == key)
        tab.control:SetHidden(name ~= key)
    end
    I.win.tab = key
    if key == "orders" then
        I.win.box:LoseFocus()
        ShowOrders()
    else
        Refresh()
    end
end

local function MakeTabs(top)
    local T = QOL.Theme
    local bar = WINDOW_MANAGER:CreateControl(NAME .. "Tabs", top, CT_CONTROL)
    bar:SetAnchor(TOPLEFT, top, TOPLEFT, 20, 54)
    bar:SetAnchor(TOPRIGHT, top, TOPRIGHT, -20, 54)
    bar:SetHeight(32)
    I.win.tabs = {}
    local last
    for _, key in ipairs({ "new", "orders" }) do
        local button = T.Tab(NAME .. "Tab" .. key, bar, { OnClicked = function() ShowTab(key) end })
        button:SetHeight(32)
        if last then
            button:SetAnchor(LEFT, last, RIGHT, 4, 0)
        else
            button:SetAnchor(LEFT, bar, LEFT, 0, 0)
        end
        last = button
        local control = WINDOW_MANAGER:CreateControl(NAME .. "Page" .. key, top, CT_CONTROL)
        control:SetAnchor(TOPLEFT, top, TOPLEFT, 16, 98)
        control:SetAnchor(BOTTOMRIGHT, top, BOTTOMRIGHT, -16, -16)
        I.win.tabs[key] = { button = button, control = control }
    end
    T.TabLine(NAME .. "TabLine", bar)
    local first = I.win.tabs.new.button
    first:SetText(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_TAB_NEW))
    first:SetWidth(first:GetLabelControl():GetTextWidth() + 28)
    TabTexts()
    T.Tip(first, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_HINT))
    T.Tip(I.win.tabs.orders.button, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_TAB_ORDERS_TIP))
end

local function MakeNewPage(page)
    local T = QOL.Theme
    local hint = Label(NAME .. "Hint", page, T.FONT_SMALL, T.MUTED)
    -- check-ok text-under-text: the hint is one short line in all 7 languages (the window is 760 wide, never resized)
    hint:SetAnchor(TOPLEFT, page, TOPLEFT, 4, 0)
    hint:SetAnchor(TOPRIGHT, page, TOPRIGHT, -4, 0)
    hint:SetText(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_HINT))

    local boxBg = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "BoxBg", page, "ZO_MultiLineEditBackdrop_Keyboard")
    boxBg:SetAnchor(TOPLEFT, page, TOPLEFT, 0, 26)
    boxBg:SetAnchor(TOPRIGHT, page, TOPRIGHT, 0, 26)
    boxBg:SetHeight(110)
    local box = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "Box", boxBg, "ZO_DefaultEditMultiLineForBackdrop")
    box:SetFont(T.Font(T.FONT_SMALL))
    box:SetMultiLine(true)
    box:SetNewLineEnabled(true)
    box:SetMaxInputChars(5000)
    box:SetHandler("OnTextChanged", function() Refresh() end)
    T.SkinEdit(boxBg, box)
    I.win.box = box

    I.win.who = Label(NAME .. "Who", page, T.FONT_BODY, T.WARN)
    I.win.who:SetAnchor(TOPLEFT, boxBg, BOTTOMLEFT, 4, 12)
    I.win.who:SetAnchor(TOPRIGHT, boxBg, BOTTOMRIGHT, -4, 12)

    I.win.list = PieceList(NAME .. "List", page, T.FONT_BODY)
    I.win.list.scroll:SetAnchor(TOPLEFT, I.win.who, BOTTOMLEFT, 0, 10)
    I.win.list.scroll:SetAnchor(BOTTOMRIGHT, page, BOTTOMRIGHT, 0, -46)   -- ends above the buttons

    I.win.add = T.Button(NAME .. "Add", page, zo_strformat(GetString(SI_FURYSQUALITYOFLIFE_CRAFT_ADD), 0), Add,
        GetString(SI_FURYSQUALITYOFLIFE_CRAFT_ADD_TIP))
    I.win.add:SetAnchor(BOTTOMLEFT, page, BOTTOMLEFT, 4, 0)
    local clear = T.Button(NAME .. "Clear", page, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_CLEAR), function()
        I.win.box:SetText("")
    end, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_CLEAR_TIP))
    clear:SetAnchor(LEFT, I.win.add, RIGHT, 10, 0)
end

local function Make()
    if I.win then return end
    local T = QOL.Theme
    I.win = {}
    local top = WINDOW_MANAGER:CreateTopLevelWindow(NAME)
    I.win.top = top
    top:SetDimensions(W, H)
    top:SetAnchor(CENTER, GuiRoot, CENTER, 0, 0)
    top:SetMouseEnabled(true)
    top:SetMovable(true)
    top:SetClampedToScreen(true)
    top:SetHidden(true)
    WINDOW_MANAGER:CreateControl(NAME .. "Bg", top, CT_BACKDROP):SetAnchorFill(top)
    local title = Label(NAME .. "Title", top, T.FONT_TITLE, T.TEXT)
    title:SetAnchor(TOPLEFT, top, TOPLEFT, 20, 12)
    local close = WINDOW_MANAGER:CreateControlFromVirtual(NAME .. "Close", top, "ZO_CloseButton")
    close:SetAnchor(TOPRIGHT, top, TOPRIGHT, -12, 12)
    close:SetHandler("OnClicked", function() SCENE_MANAGER:Hide(SCENE) end)
    T.CloseTip(close)
    T.Window(top)
    T.SetTitle(top, GetString(SI_FURYSQUALITYOFLIFE_CRAFT_ORDER), QOL.version)
    T.NotMain(top)
    T.TitleIcons(top, close)

    MakeTabs(top)
    MakeNewPage(I.win.tabs.new.control)
    MakeOrdersPage(I.win.tabs.orders.control)

    local fragment = ZO_SimpleSceneFragment:New(top)
    fragment:RegisterCallback("StateChange", function(_, newState)
        if newState == SCENE_FRAGMENT_SHOWING then
            ShowTab(I.win.tab or "new")
        elseif newState == SCENE_FRAGMENT_HIDDEN then
            I.win.box:LoseFocus()
            T.HideTip()
        end
    end)
    local scene = ZO_Scene:New(SCENE, SCENE_MANAGER)
    scene:AddFragmentGroup(FRAGMENT_GROUP.MOUSE_DRIVEN_UI_WINDOW)
    scene:AddFragment(fragment)
end

function QOL.ToggleCraftOrder()
    Make()
    if SCENE_MANAGER:IsShowing(SCENE) then
        SCENE_MANAGER:Hide(SCENE)
    else
        SCENE_MANAGER:Show(SCENE)
        if I.win.tab ~= "orders" then I.win.box:TakeFocus() end
    end
end

function QOL.InitCraftOrder()
    QOL.Theme.Slash(function() QOL.ToggleCraftOrder() end, "/fcraftorder")
    I.OrdersChanged()
end
