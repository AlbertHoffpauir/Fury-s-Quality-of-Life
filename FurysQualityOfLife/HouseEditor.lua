-- Fury's Quality of Life - House editor, the work (2026.12.23.01, Albert's ask)
-- Moves placed furniture exactly: one item, a group, a layout pattern, the helpers quick setup,
-- and backups of where everything stands. The window is in HouseEditorWindow.lua.
-- Nothing here runs or is registered until the feature is on and you are in a house where you
-- may edit (HouseEditorWindow.lua starts it).
--
-- Game facts used:
--   HousingEditorGetFurnitureWorldPosition(id) -> x, y, z in cm, y is up
--   HousingEditorGetFurnitureOrientation(id) -> pitch, yaw, roll in radians
--   HousingEditorGetFurnitureLocalBounds(id) -> min/max x, y, z in METERS, from the item's own spot
--   HousingEditorRequestChangePositionAndOrientation(id, x, y, z, pitch, yaw, roll)
-- Yaw turns around the up axis: a spot (x, z) turned by a becomes
-- (x cos a + z sin a, -x sin a + z cos a), and an item turned with it gets yaw + a. Your view
-- heading h looks toward (-sin h, -cos h); your right is (cos h, -sin h).

local QOL = FurysQualityOfLife
local HE = {}
QOL.HE = HE

local NAME = QOL.name .. "HouseEditorWork"
local PACE = 150            -- ms between two moves (the game takes about one move every 130 ms)
local KEEP_AUTO = 3         -- automatic backups kept per house
local KEEP_UNDO = 20        -- undo steps kept (this visit only)
local AUTO_GAP = 5 * 60     -- seconds: at most one automatic backup this often
local CLOSE_CM, CLOSE_RAD = 1, math.rad(0.2)
local TWO_PI = 2 * math.pi
local HALF_PI = math.pi / 2

HE.group = {}               -- furniture ids, in the order picked
HE.undo, HE.redo = {}, {}

------------------------------------------------------------------------------
-- Items
------------------------------------------------------------------------------
function HE.Key(id) return Id64ToString(id) end

function HE.HouseKey()
    local houseId = GetCurrentZoneHouseId()
    if houseId == 0 then return nil end
    return houseId .. GetCurrentHouseOwner()
end

function HE.CanEdit()
    if GetCurrentZoneHouseId() == 0 then return false end
    return IsOwnerOfCurrentHouse() or HasAnyEditingPermissionsForCurrentHouse()
end

function HE.Placed(id)
    if not id then return false end
    local name = GetPlacedHousingFurnitureInfo(id)
    return name ~= nil and name ~= ""
end

function HE.Name(id)
    local name = GetPlacedHousingFurnitureInfo(id)
    return zo_strformat(SI_TOOLTIP_ITEM_NAME, name or "")
end

function HE.Spot(id)
    local x, y, z = HousingEditorGetFurnitureWorldPosition(id)
    local p, yw, r = HousingEditorGetFurnitureOrientation(id)
    return { id = id, x = x, y = y, z = z, p = p, yw = yw, r = r }
end

-- The item's size in cm, and the middle of its box seen from its own spot.
function HE.Size(id)
    local x1, y1, z1, x2, y2, z2 = HousingEditorGetFurnitureLocalBounds(id)
    local w, h, d = (x2 - x1) * 100, (y2 - y1) * 100, (z2 - z1) * 100
    if w <= 1 or d <= 1 then
        return { w = 100, h = 100, d = 100, cx = 0, cy = 0, cz = 0 }
    end
    return { w = w, h = h, d = d, cx = (x1 + x2) * 50, cy = y1 * 100, cz = (z1 + z2) * 50 }
end

function HE.AllPlaced()
    local list = {}
    local id = GetNextPlacedHousingFurnitureId()
    while id do
        list[#list + 1] = id
        id = GetNextPlacedHousingFurnitureId(id)
    end
    return list
end

-- The item you look at in the housing editor, or the one you have picked up there.
function HE.Target()
    local id = HousingEditorGetSelectedFurnitureId()
    if HE.Placed(id) then return id end
    id = HousingEditorGetTargetInfo()
    if HE.Placed(id) then return id end
    return nil
end

local function Angle(a)
    a = a % TWO_PI
    if a < 0 then a = a + TWO_PI end
    return a
end

local function SameAngle(a, b)
    local diff = math.abs(Angle(a) - Angle(b))
    return diff < CLOSE_RAD or TWO_PI - diff < CLOSE_RAD
end

local function InPlace(now, to)
    return math.abs(now.x - to.x) <= CLOSE_CM and math.abs(now.y - to.y) <= CLOSE_CM
        and math.abs(now.z - to.z) <= CLOSE_CM and SameAngle(now.p, to.p)
        and SameAngle(now.yw, to.yw) and SameAngle(now.r, to.r)
end

------------------------------------------------------------------------------
-- Moves: one request at a time, paced, with undo
------------------------------------------------------------------------------
local queue, at, moved, failed, missing, onFinish

function HE.Busy() return queue ~= nil end

local function Finish()
    EVENT_MANAGER:UnregisterForUpdate(NAME .. "Move")
    local done = onFinish
    local a, b, c = moved, failed, missing
    queue, onFinish = nil, nil
    if HE.OnProgress then HE.OnProgress() end
    if done then done(a, b, c) end
end

local function Step()
    if not queue then return end
    while true do
        at = at + 1
        local m = queue[at]
        if not m then
            Finish()
            return
        end
        if not HE.Placed(m.id) then
            missing = missing + 1
        elseif not InPlace(HE.Spot(m.id), m) then
            local result = HousingEditorRequestChangePositionAndOrientation(m.id, zo_round(m.x), zo_round(m.y),
                zo_round(m.z), m.p, m.yw, m.r)
            if result == HOUSING_REQUEST_RESULT_SUCCESS then moved = moved + 1 else failed = failed + 1 end
            if HE.OnProgress then HE.OnProgress(at, #queue) end
            return
        end
    end
end

-- moves = { { id, x, y, z, p, yw, r }, ... }. kind "undo" / "redo" leaves the history alone.
function HE.Run(moves, kind, finished)
    if queue or #moves == 0 then return false end
    if kind ~= "undo" and kind ~= "redo" then
        local batch = {}
        for _, m in ipairs(moves) do
            if HE.Placed(m.id) then batch[#batch + 1] = { before = HE.Spot(m.id), after = m } end
        end
        HE.undo[#HE.undo + 1] = batch
        if #HE.undo > KEEP_UNDO then table.remove(HE.undo, 1) end
        HE.redo = {}
    end
    queue, at, moved, failed, missing, onFinish = moves, 0, 0, 0, 0, finished
    EVENT_MANAGER:RegisterForUpdate(NAME .. "Move", PACE, Step)
    Step()
    return true
end

function HE.Stop()
    if queue then Finish() end
end

function HE.Undo(finished)
    if queue then return false end
    local batch = table.remove(HE.undo)
    if not batch then return false end
    HE.redo[#HE.redo + 1] = batch
    local moves = {}
    for i = #batch, 1, -1 do moves[#moves + 1] = batch[i].before end
    return HE.Run(moves, "undo", finished)
end

function HE.Redo(finished)
    if queue then return false end
    local batch = table.remove(HE.redo)
    if not batch then return false end
    HE.undo[#HE.undo + 1] = batch
    local moves = {}
    for i = 1, #batch do moves[#moves + 1] = batch[i].after end
    return HE.Run(moves, "redo", finished)
end

-- Leaving the house: the history belongs to the house you were in.
function HE.Forget()
    HE.Stop()
    HE.group, HE.undo, HE.redo = {}, {}, {}
end

------------------------------------------------------------------------------
-- Backups: one packed text per backup ("id,x,y,z,pitch,yaw,roll;..."), so they load fast.
-- The last KEEP_AUTO automatic ones per house, plus the ones you save with a name.
------------------------------------------------------------------------------
local function Store()
    local sv = QOL.SV()
    sv.heBackups = sv.heBackups or {}
    local key = HE.HouseKey()
    if not key then return nil end
    sv.heBackups[key] = sv.heBackups[key] or { auto = {}, named = {} }
    return sv.heBackups[key]
end

local function Pack()
    local parts = {}
    for _, id in ipairs(HE.AllPlaced()) do
        local s = HE.Spot(id)
        parts[#parts + 1] = string.format("%s,%d,%d,%d,%.4f,%.4f,%.4f", HE.Key(id), zo_round(s.x),
            zo_round(s.y), zo_round(s.z), s.p, s.yw, s.r)
    end
    return table.concat(parts, ";"), #parts
end

-- name = nil: an automatic backup (skipped when the last one is less than AUTO_GAP old).
function HE.SaveBackup(name)
    local store = Store()
    if not store then return nil end
    local now = GetTimeStamp()
    if not name then
        local last = store.auto[#store.auto]
        if last and now - last.t < AUTO_GAP then return nil end
    end
    local data, count = Pack()
    local entry = { t = now, n = count, d = data, name = name }
    if name then
        store.named[#store.named + 1] = entry
    else
        store.auto[#store.auto + 1] = entry
        while #store.auto > KEEP_AUTO do table.remove(store.auto, 1) end
    end
    return entry
end

-- Newest first: { entry, auto = true/false }
function HE.Backups()
    local list = {}
    local store = Store()
    if not store then return list end
    for _, entry in ipairs(store.named) do list[#list + 1] = { entry = entry, auto = false } end
    for _, entry in ipairs(store.auto) do list[#list + 1] = { entry = entry, auto = true } end
    table.sort(list, function(a, b) return a.entry.t > b.entry.t end)
    return list
end

function HE.DeleteBackup(entry)
    local store = Store()
    if not store then return end
    for _, list in ipairs({ store.auto, store.named }) do
        for i = #list, 1, -1 do
            if list[i] == entry then table.remove(list, i) end
        end
    end
end

-- The moves that put every item of the backup that is still placed back; and how many are gone.
function HE.RestoreMoves(entry)
    local moves, gone = {}, 0
    for record in string.gmatch(entry.d, "[^;]+") do
        local key, x, y, z, p, yw, r = string.match(record, "^([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)$")
        if key then
            local id = StringToId64(key)
            if HE.Placed(id) then
                moves[#moves + 1] = { id = id, x = tonumber(x), y = tonumber(y), z = tonumber(z),
                    p = tonumber(p), yw = tonumber(yw), r = tonumber(r) }
            else
                gone = gone + 1
            end
        end
    end
    return moves, gone
end

------------------------------------------------------------------------------
-- The group
------------------------------------------------------------------------------
function HE.InGroup(id)
    for i, other in ipairs(HE.group) do
        if AreId64sEqual(other, id) then return i end
    end
    return nil
end

function HE.Add(id)
    if not HE.Placed(id) or HE.InGroup(id) then return false end
    HE.group[#HE.group + 1] = id
    return true
end

function HE.Remove(id)
    local i = id and HE.InGroup(id)
    if i then table.remove(HE.group, i) end
    return i ~= nil
end

-- Items picked up since they were added drop out of the group.
function HE.Clean()
    for i = #HE.group, 1, -1 do
        if not HE.Placed(HE.group[i]) then table.remove(HE.group, i) end
    end
end

function HE.AddMatching(test)
    local added = 0
    for _, id in ipairs(HE.AllPlaced()) do
        if test(id) and HE.Add(id) then added = added + 1 end
    end
    return added
end

function HE.AddNear(cm)
    local px, py, pz = GetPlayerWorldPositionInHouse()
    return HE.AddMatching(function(id)
        local x, y, z = HousingEditorGetFurnitureWorldPosition(id)
        local dx, dy, dz = x - px, y - py, z - pz
        return dx * dx + dy * dy + dz * dz <= cm * cm
    end)
end

function HE.AddKind(target)
    local _, _, dataId = GetPlacedHousingFurnitureInfo(target)
    return HE.AddMatching(function(id)
        local _, _, other = GetPlacedHousingFurnitureInfo(id)
        return other == dataId
    end)
end

function HE.AddCategory(target)
    local _, _, dataId = GetPlacedHousingFurnitureInfo(target)
    local category, sub = GetFurnitureDataCategoryInfo(dataId)
    if not category then return 0 end
    return HE.AddMatching(function(id)
        local _, _, other = GetPlacedHousingFurnitureInfo(id)
        local c, s = GetFurnitureDataCategoryInfo(other)
        return c == category and s == sub
    end)
end

function HE.AddNamed(text)
    text = zo_strlower(zo_strtrim(text or ""))
    if text == "" then return 0 end
    return HE.AddMatching(function(id)
        return zo_plainstrfind(zo_strlower(HE.Name(id)), text)
    end)
end

-- The middle of the group (x, z), and the lowest bottom of its items (y).
function HE.Center(list)
    local sx, sz, low, n = 0, 0, nil, 0
    for _, id in ipairs(list) do
        local x, _, z = HousingEditorGetFurnitureWorldPosition(id)
        local _, bottom = HousingEditorGetFurnitureWorldBounds(id)
        sx, sz, n = sx + x, sz + z, n + 1
        if not low or bottom < low then low = bottom end
    end
    if n == 0 then return nil end
    return sx / n, low, sz / n
end

------------------------------------------------------------------------------
-- Moving relative to your view
------------------------------------------------------------------------------
function HE.Heading()
    return GetPlayerCameraHeading()
end

-- right, forward and up steps (cm) -> world dx, dy, dz
function HE.ViewStep(right, forward, up)
    local h = HE.Heading()
    local s, c = math.sin(h), math.cos(h)
    return right * c - forward * s, up, -right * s - forward * c
end

-- Moves every item by dx, dy, dz and turns them all by a (radians) around their middle.
function HE.ShiftMoves(list, dx, dy, dz, a)
    local cx, _, cz = HE.Center(list)
    local moves = {}
    if not cx then return moves end
    local s, c = math.sin(a or 0), math.cos(a or 0)
    for _, id in ipairs(list) do
        local spot = HE.Spot(id)
        local ox, oz = spot.x - cx, spot.z - cz
        moves[#moves + 1] = { id = id, x = cx + ox * c + oz * s + dx, y = spot.y + dy,
            z = cz - ox * s + oz * c + dz, p = spot.p, yw = spot.yw + (a or 0), r = spot.r }
    end
    return moves
end

-- Every item's bottom at the height of the lowest one.
function HE.LevelMoves(list)
    local _, low = HE.Center(list)
    local moves = {}
    for _, id in ipairs(list) do
        local spot = HE.Spot(id)
        local _, bottom = HousingEditorGetFurnitureWorldBounds(id)
        spot.y = spot.y - (bottom - low)
        moves[#moves + 1] = spot
    end
    return moves
end

-- Every item turned like the first one.
function HE.FaceMoves(list)
    local moves = {}
    local first = list[1] and HE.Spot(list[1])
    if not first then return moves end
    for _, id in ipairs(list) do
        local spot = HE.Spot(id)
        spot.p, spot.yw, spot.r = first.p, first.yw, first.r
        moves[#moves + 1] = spot
    end
    return moves
end

------------------------------------------------------------------------------
-- Layout patterns. Each one gives, per item, a spot in "your frame": x to your right, z away
-- from you, y up (the item's bottom), a = its turn (0 = facing you, like the game's own
-- placement), p = tilt (bridge only).
------------------------------------------------------------------------------
HE.PATTERNS = { "floor", "wall", "room", "row", "stairs", "circle", "spiral", "stack", "scatter", "arc" }
HE.MORE = { "bridge", "cube", "pyramid", "cone", "dome", "sphere" }
-- which boxes each pattern shows
HE.NEEDS = {
    floor = { perRow = true, gap = true, checker = true },
    wall = { perRow = true, gap = true },
    room = { shape = true, layers = true, door = true, gap = true },
    row = { gap = true },
    stairs = { gap = true, rise = true },
    circle = { radius = true, gap = true },
    spiral = { radius = true, gap = true, rise = true, perRow = true },
    stack = { gap = true },
    scatter = { radius = true },
    arc = { radius = true, gap = true },
    bridge = { gap = true, height = true },
    cube = { gap = true },
    pyramid = { gap = true },
    cone = { radius = true, gap = true },
    dome = { radius = true },
    sphere = { radius = true },
}
-- fewer than this and the shape won't read
HE.FEWEST = { room = 4, circle = 3, spiral = 4, arc = 3, bridge = 3, cube = 8, pyramid = 5, cone = 6, dome = 10, sphere = 12 }

local function Ceil(n) return math.ceil(n - 1e-9) end

local function Biggest(sizes)
    local m = { w = 1, h = 1, d = 1 }
    for _, s in ipairs(sizes) do
        m.w, m.h, m.d = math.max(m.w, s.w), math.max(m.h, s.h), math.max(m.d, s.d)
    end
    return m
end

-- Points around a polygon of sides: { { normal angle, panels } }, apothems per side.
local function Ring(sides, width, door)
    local slots = {}
    for _, side in ipairs(sides) do
        local alpha, count, apothem = side[1], side[2], side[3]
        local nx, nz = math.cos(alpha), math.sin(alpha)
        local tx, tz = -nz, nx
        for i = 1, count do
            local t = (i - (count + 1) / 2) * width
            slots[#slots + 1] = { x = nx * apothem + tx * t, z = nz * apothem + tz * t, a = alpha - HALF_PI,
                front = side.front and i == Ceil(count / 2) }
        end
    end
    if door then
        for i, slot in ipairs(slots) do
            if slot.front then table.remove(slots, i) break end
        end
    end
    return slots
end

local function RoomSlots(shape, perLayer, width, door)
    local need = perLayer + (door and 1 or 0)
    local sides = {}
    if shape == "round" then
        local count = math.max(need, 3)
        local apothem = width / (2 * math.tan(math.pi / count))
        for j = 0, count - 1 do
            sides[#sides + 1] = { -HALF_PI + TWO_PI * j / count, 1, apothem, front = j == 0 }
        end
    elseif shape == "octagon" then
        local k = math.max(1, Ceil(need / 8))
        local apothem = k * width / (2 * math.tan(math.pi / 8))
        for j = 0, 7 do sides[#sides + 1] = { -HALF_PI + TWO_PI * j / 8, k, apothem, front = j == 0 } end
    elseif shape == "rectangle" then
        local k = math.max(1, Ceil(need / 6))
        sides = {
            { -HALF_PI, 2 * k, k * width / 2, front = true }, { 0, k, k * width },
            { HALF_PI, 2 * k, k * width / 2 }, { math.pi, k, k * width },
        }
    else
        local k = math.max(1, Ceil(need / 4))
        for j = 0, 3 do sides[#sides + 1] = { -HALF_PI + HALF_PI * j, k, k * width / 2, front = j == 0 } end
    end
    return Ring(sides, width, door)
end

-- opt: the Layout tab's choices. Returns { { x, y, z, a, p } } in your frame.
function HE.Pattern(kind, sizes, opt)
    local n = #sizes
    local m = Biggest(sizes)
    local gap = opt.gap or 0
    local out = {}
    local function Put(i, x, y, z, a, p) out[i] = { x = x, y = y, z = z, a = a or 0, p = p or 0 } end
    if kind == "floor" or kind == "wall" then
        local cols = (opt.perRow or 0) > 0 and opt.perRow or math.max(1, Ceil(math.sqrt(n)))
        for i = 1, n do
            local r, c = zo_floor((i - 1) / cols), (i - 1) % cols
            local x = (c - (cols - 1) / 2) * (m.w + gap)
            if kind == "floor" then
                local turn = opt.checker and (r + c) % 2 == 1 and HALF_PI or 0
                Put(i, x, 0, r * (m.d + gap), turn)
            else
                Put(i, x, r * (m.h + gap), 0)
            end
        end
    elseif kind == "room" then
        local layers = math.max(1, opt.layers or 1)
        local perLayer = Ceil(n / layers)
        local slots = RoomSlots(opt.shape, perLayer, m.w + gap, opt.door)
        for i = 1, n do
            local layer = zo_floor((i - 1) / perLayer)
            local slot = slots[(i - 1) % perLayer + 1]
            if slot then Put(i, slot.x, layer * m.h, slot.z, slot.a) end
        end
    elseif kind == "row" then
        local total = gap * (n - 1)
        for _, s in ipairs(sizes) do total = total + s.w end
        local x = -total / 2
        for i, s in ipairs(sizes) do
            Put(i, x + s.w / 2, 0, 0)
            x = x + s.w + gap
        end
    elseif kind == "stairs" then
        for i = 1, n do Put(i, 0, (i - 1) * (opt.rise or 30), (i - 1) * (m.d + gap)) end
    elseif kind == "stack" then
        local y = 0
        for i, s in ipairs(sizes) do
            Put(i, 0, y, 0)
            y = y + s.h + gap
        end
    elseif kind == "circle" or kind == "spiral" or kind == "arc" then
        local per = n
        if kind == "spiral" then per = (opt.perRow or 0) > 0 and opt.perRow or 12 end
        local span = kind == "arc" and math.pi or TWO_PI
        local radius = (opt.radius or 0) > 0 and opt.radius
            or math.max(100, per * (m.w + gap) / span)
        for i = 1, n do
            local alpha
            if kind == "arc" then
                alpha = n == 1 and HALF_PI or math.pi - math.pi * (i - 1) / (n - 1)
            else
                alpha = -HALF_PI + TWO_PI * (i - 1) / per
            end
            local y = kind == "spiral" and (i - 1) * (opt.rise or 30) or 0
            -- an arc bends toward you; a circle or spiral sits wholly in front of you
            local cz = kind == "arc" and 0 or radius
            Put(i, radius * math.cos(alpha), y, cz + radius * math.sin(alpha), alpha - HALF_PI)
        end
    elseif kind == "scatter" then
        local radius = (opt.radius or 0) > 0 and opt.radius or math.max(200, math.sqrt(n) * m.w)
        for i = 1, n do
            local r, alpha = radius * math.sqrt(math.random()), TWO_PI * math.random()
            Put(i, r * math.cos(alpha), 0, radius + r * math.sin(alpha), TWO_PI * math.random())
        end
    elseif kind == "bridge" then
        local length = n * (m.d + gap)
        local height = (opt.height or 0) > 0 and opt.height or length / 4
        for i = 1, n do
            local t = ((i - 0.5) / n) * 2 - 1
            local slope = -height * HALF_PI * math.sin(t * HALF_PI) * 2 / length
            Put(i, 0, height * math.cos(t * HALF_PI), (t + 1) * length / 2, 0, math.atan(slope))
        end
    elseif kind == "cube" then
        local k = math.max(1, Ceil(n ^ (1 / 3)))
        for i = 1, n do
            local j = i - 1
            local x, z, y = j % k, zo_floor(j / k) % k, zo_floor(j / (k * k))
            Put(i, (x - (k - 1) / 2) * (m.w + gap), y * (m.h + gap), z * (m.d + gap))
        end
    elseif kind == "pyramid" then
        local base, sum = 1, 1
        while sum < n do base = base + 1; sum = sum + base * base end
        local i, size, y = 1, base, 0
        while i <= n and size >= 1 do
            for z = 0, size - 1 do
                for x = 0, size - 1 do
                    if i <= n then
                        Put(i, (x - (size - 1) / 2) * (m.w + gap), y,
                            (z - (size - 1) / 2) * (m.d + gap) + (base - 1) / 2 * (m.d + gap))
                        i = i + 1
                    end
                end
            end
            size, y = size - 1, y + m.h + gap
        end
    elseif kind == "cone" then
        local levels = math.max(1, Ceil(math.sqrt(n)))
        local radius = (opt.radius or 0) > 0 and opt.radius or math.max(100, n * (m.w + gap) / (TWO_PI * 1.5))
        local total = levels * (levels + 1) / 2
        local counts, used = {}, 0
        for j = 1, levels do
            counts[j] = math.max(1, zo_floor(n * (levels - j + 1) / total))
            used = used + counts[j]
        end
        counts[1] = counts[1] + (n - used)
        local i = 1
        for j = 1, levels do
            local r = radius * (levels - j + 1) / levels
            local count = counts[j]
            for k = 1, count do
                if i <= n then
                    local alpha = -HALF_PI + TWO_PI * (k - 1) / math.max(1, count)
                    Put(i, r * math.cos(alpha), (j - 1) * (m.h + gap), radius + r * math.sin(alpha), alpha - HALF_PI)
                    i = i + 1
                end
            end
        end
    elseif kind == "dome" or kind == "sphere" then
        local area = kind == "dome" and 2 or 4
        local radius = (opt.radius or 0) > 0 and opt.radius or math.max(100, m.w * math.sqrt(n / (area * math.pi)))
        local golden = math.pi * (3 - math.sqrt(5))
        for i = 1, n do
            local f = (i - 0.5) / n
            local up = kind == "dome" and (1 - f) or (1 - 2 * f)
            local ring = math.sqrt(math.max(0, 1 - up * up))
            local alpha = (i - 1) * golden
            local y = kind == "dome" and radius * up or radius + radius * up
            Put(i, radius * ring * math.cos(alpha), y, radius + radius * ring * math.sin(alpha), alpha - HALF_PI)
        end
    end
    return out
end

-- Sorts the list for the layout: "picked", "az" or "shuffle".
function HE.Ordered(list, order)
    local copy = {}
    for i, id in ipairs(list) do copy[i] = id end
    if order == "az" then
        local names = {}
        for _, id in ipairs(copy) do names[HE.Key(id)] = zo_strlower(HE.Name(id)) end
        table.sort(copy, function(a, b) return names[HE.Key(a)] < names[HE.Key(b)] end)
    elseif order == "shuffle" then
        for i = #copy, 2, -1 do
            local j = math.random(i)
            copy[i], copy[j] = copy[j], copy[i]
        end
    end
    return copy
end

-- Your frame -> the game's spots. place "front": in front of you; "here": where the group is.
local function FrameMoves(list, sizes, spots, place, turn)
    local h = HE.Heading()
    local px, py, pz = GetPlayerWorldPositionInHouse()
    -- the layout's own extent in your frame
    local minX, maxX, minZ, maxZ
    for i, spot in ipairs(spots) do
        local half = math.max(sizes[i].w, sizes[i].d) / 2
        minX = math.min(minX or spot.x - half, spot.x - half)
        maxX = math.max(maxX or spot.x + half, spot.x + half)
        minZ = math.min(minZ or spot.z - half, spot.z - half)
        maxZ = math.max(maxZ or spot.z + half, spot.z + half)
    end
    if not minX then return {} end
    local shiftX, shiftZ = -(minX + maxX) / 2, 0
    local ox, oy, oz = px, py, pz
    if place == "here" then
        local cx, low, cz = HE.Center(list)
        ox, oy, oz = cx, low, cz
        shiftZ = -(minZ + maxZ) / 2
    else
        shiftZ = 150 - minZ
    end
    local s, c = math.sin(h), math.cos(h)
    local moves = {}
    for i, id in ipairs(list) do
        local spot = spots[i]
        if spot then
            local lx, lz = spot.x + shiftX, spot.z + shiftZ
            local tx, tz = ox + lx * c - lz * s, oz - lx * s - lz * c
            local yaw = h + spot.a + (turn and math.pi or 0)
            local size = sizes[i]
            -- the spot is the middle of the item's box: take its own offset off
            local offX = size.cx * math.cos(yaw) + size.cz * math.sin(yaw)
            local offZ = -size.cx * math.sin(yaw) + size.cz * math.cos(yaw)
            moves[#moves + 1] = { id = id, x = tx - offX, y = oy + spot.y - size.cy, z = tz - offZ,
                p = spot.p, yw = yaw, r = 0 }
        end
    end
    return moves
end

function HE.LayoutMoves(kind, opt)
    HE.Clean()
    local list = HE.Ordered(HE.group, opt.order)
    local sizes = {}
    for i, id in ipairs(list) do sizes[i] = HE.Size(id) end
    local spots = HE.Pattern(kind, sizes, opt)
    return FrameMoves(list, sizes, spots, opt.place, opt.turn)
end

------------------------------------------------------------------------------
-- Helpers quick setup: every placed assistant (banker, merchant, fence, armory and the rest),
-- every storage chest and coffer, the Furniture Vault, and any kind you added yourself (an
-- Armory station, ...), in a horseshoe around you. They stay there (Undo puts them back).
------------------------------------------------------------------------------
function HE.FindHelpers()
    local vault = GetFurnitureVaultCollectibleId()
    local extra = QOL.SV().heHelperKinds or {}
    local assistants, storage = {}, {}
    for _, id in ipairs(HE.AllPlaced()) do
        local collectible = GetCollectibleIdFromFurnitureId(id)
        local kind
        if collectible ~= 0 then
            local category = GetCollectibleCategoryType(collectible)
            if category == COLLECTIBLE_CATEGORY_TYPE_ASSISTANT then
                kind = assistants
            elseif category == COLLECTIBLE_CATEGORY_TYPE_HOUSE_BANK or collectible == vault then
                kind = storage
            end
        end
        if not kind then
            local _, _, dataId = GetPlacedHousingFurnitureInfo(id)
            if extra[dataId] then kind = storage end
        end
        if kind then kind[#kind + 1] = id end
    end
    local function AZ(a, b) return zo_strlower(HE.Name(a)) < zo_strlower(HE.Name(b)) end
    table.sort(assistants, AZ)
    table.sort(storage, AZ)
    return assistants, storage
end

function HE.HelperMoves()
    local assistants, storage = HE.FindHelpers()
    -- storage on both ends, assistants in the middle
    local list, isAssistant = {}, {}
    local half = Ceil(#storage / 2)
    for i = 1, half do list[#list + 1] = storage[i] end
    for _, id in ipairs(assistants) do
        list[#list + 1] = id
        isAssistant[HE.Key(id)] = true
    end
    for i = half + 1, #storage do list[#list + 1] = storage[i] end
    if #list == 0 then return {}, 0, 0 end
    local sizes, total = {}, 0
    for i, id in ipairs(list) do
        sizes[i] = HE.Size(id)
        total = total + math.max(sizes[i].w, 60) + 60
    end
    -- a horseshoe of about 200 degrees, at least 250 cm away
    local span = math.rad(200)
    local radius = math.max(250, total / span)
    local h = HE.Heading()
    local px, py, pz = GetPlayerWorldPositionInHouse()
    local s, c = math.sin(h), math.cos(h)
    local moves = {}
    local alpha = HALF_PI + (total / radius) / 2
    for i, id in ipairs(list) do
        local step = (math.max(sizes[i].w, 60) + 60) / radius
        local mid = alpha - step / 2
        alpha = alpha - step
        local lx, lz = radius * math.cos(mid), radius * math.sin(mid)
        -- an assistant's face is on the other side of its spot than a chest's
        local a = isAssistant[HE.Key(id)] and (mid + HALF_PI) or (mid - HALF_PI)
        local yaw = h + a
        local size = sizes[i]
        local offX = size.cx * math.cos(yaw) + size.cz * math.sin(yaw)
        local offZ = -size.cx * math.sin(yaw) + size.cz * math.cos(yaw)
        moves[#moves + 1] = { id = id, x = px + lx * c - lz * s - offX, y = py - size.cy,
            z = pz - lx * s - lz * c - offZ, p = 0, yw = yaw, r = 0 }
    end
    return moves, #assistants, #storage
end

-- Remember a kind of item (by its furniture id) as a helper, for every house.
function HE.AddHelperKind(id)
    local name, _, dataId = GetPlacedHousingFurnitureInfo(id)
    if not dataId or dataId == 0 then return nil end
    local sv = QOL.SV()
    sv.heHelperKinds = sv.heHelperKinds or {}
    sv.heHelperKinds[dataId] = zo_strformat(SI_TOOLTIP_ITEM_NAME, name)
    return sv.heHelperKinds[dataId]
end

function HE.ForgetHelperKinds()
    QOL.SV().heHelperKinds = nil
end
