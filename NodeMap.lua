local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Gathering memory on the maps
--
-- Every time the player loots a gathering node (herb, vein, fishing
-- school), its place is saved: the node is recognised by the object
-- number in the loot source (GetLootSourceInfo, same in every language),
-- or, failing that, by the name of the node the mouse was on just before.
-- The saved nodes are drawn on the world map and around the minimap.
--
-- ns.NODEMAP (set by NodeConfig.lua) tells what to record:
--   dbKey          saved table in ns.db: [mapID] = { { p, k, n, d }, ... }
--                  p = x * 10000 (4 digits) and y (4 digits) as one number,
--                  k = node kind, n = times looted, d = last day
--   merge          yards: a node of the same kind closer than this is the
--                  same node
--   accept()       optional: false to skip this loot (fishing: not fishing)
--   keyFromObject(objectID), keyFromName(tooltipTitle)
--   lootCheck(key, items)  optional: true when the loot fits that kind
--                  (used only when the node is found by its name)
--   info(key)      name, icon, r, g, b (border color) or nil
--   keepLoot       true to add up what each kind gave (fishing schools)
--   extraLines(tooltip, key)  optional: more lines in the pin tooltip
--   optMap, optMinimap        settings names (true by default)
--   onRecord(key)  optional: called after each saved gather
----------------------------------------------------------------------

local C = ns.NODEMAP
if not C then
    return
end

local DEDUP = 3              -- seconds: the same loot fires two events
local HOVER_TIME = 20        -- seconds: a hovered node still counts
local DEFAULT_SIZE = 3000    -- yards, when the game gives no map size
local MAX_PER_MAP = 3000     -- nodes kept per map
local MINIMAP_TICK = 0.2
local MINIMAP_MAX = 60       -- pins shown at once around the minimap

local function Call(fn, ...)
    if not fn then
        return nil
    end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then
        return nil
    end
    if issecretvalue and (issecretvalue(a) or issecretvalue(b) or issecretvalue(c) or issecretvalue(d)) then
        return nil
    end
    return a, b, c, d
end

local function DB()
    if not ns.db then
        return nil
    end
    ns.db[C.dbKey] = ns.db[C.dbKey] or {}
    return ns.db[C.dbKey]
end

local function LootDB()
    ns.db[C.dbKey .. "Loot"] = ns.db[C.dbKey .. "Loot"] or {}
    return ns.db[C.dbKey .. "Loot"]
end

local function Enabled(option)
    return ns.db and ns.db[option] ~= false
end

local sizes = {}
local function MapSize(mapID)
    local size = sizes[mapID]
    if not size then
        local w, h = Call(C_Map and C_Map.GetMapWorldSize, mapID)
        if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then
            w, h = DEFAULT_SIZE, DEFAULT_SIZE
        end
        size = { w, h }
        sizes[mapID] = size
    end
    return size[1], size[2]
end

local function Pack(x, y)
    local ix = math.max(0, math.min(9999, math.floor(x * 10000 + 0.5)))
    local iy = math.max(0, math.min(9999, math.floor(y * 10000 + 0.5)))
    return ix * 10000 + iy
end

local function Unpack(p)
    return math.floor(p / 10000) / 10000, (p % 10000) / 10000
end
ns.NodeUnpack = Unpack

local function InDungeon()
    local inside, kind = Call(IsInInstance)
    return inside and (kind == "party" or kind == "raid") or false
end

local function PlayerPosition()
    if InDungeon() then
        return nil
    end
    local mapID = Call(C_Map and C_Map.GetBestMapForUnit, "player")
    if type(mapID) ~= "number" then
        return nil
    end
    local pos = Call(C_Map.GetPlayerMapPosition, mapID, "player")
    if not pos then
        return nil
    end
    local x, y = Call(pos.GetXY, pos)
    if type(x) ~= "number" or type(y) ~= "number" or x <= 0 or y <= 0 or x >= 1 or y >= 1 then
        return nil
    end
    return mapID, x, y
end

ns.nodeVersion = 0

----------------------------------------------------------------------
-- Recording
----------------------------------------------------------------------

-- Saves one looted node of kind "key" where the player stands.
function ns.RecordNode(key, items)
    local mapID, x, y = PlayerPosition()
    local db = DB()
    if not mapID or not db then
        return false
    end
    local list = db[mapID]
    if not list then
        list = {}
        db[mapID] = list
    end
    local w, h = MapSize(mapID)
    local today = date("%Y-%m-%d")
    local found
    for _, node in ipairs(list) do
        if node.k == key then
            local nx, ny = Unpack(node.p)
            local dx, dy = (nx - x) * w, (ny - y) * h
            if dx * dx + dy * dy <= C.merge * C.merge then
                found = node
                break
            end
        end
    end
    if found then
        found.n = (found.n or 1) + 1
        found.d = today
    elseif #list < MAX_PER_MAP then
        list[#list + 1] = { p = Pack(x, y), k = key, n = 1, d = today }
    else
        return false
    end
    if C.keepLoot and items then
        local loot = LootDB()
        local byKind = loot[key] or {}
        loot[key] = byKind
        byKind.casts = (byKind.casts or 0) + 1
        for itemID, count in pairs(items) do
            byKind[itemID] = (byKind[itemID] or 0) + count
        end
    end
    ns.nodeVersion = ns.nodeVersion + 1
    if ns.RefreshNodeMap then
        ns.RefreshNodeMap(true)
    end
    if C.onRecord then
        pcall(C.onRecord, key)
    end
    return true
end

local hoverKey, hoverTime

local function NoteHover(tooltip)
    if not C.keyFromName or not tooltip or not tooltip.GetName then
        return
    end
    local line = _G[tooltip:GetName() .. "TextLeft1"]
    local ok, title = pcall(function() return line and line:GetText() end)
    if not ok or type(title) ~= "string" or (issecretvalue and issecretvalue(title)) then
        return
    end
    local key = C.keyFromName(title)
    if key then
        hoverKey, hoverTime = key, GetTime()
    end
end

local function ObjectFromGUID(guid)
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) then
        return nil
    end
    if guid:sub(1, 10) ~= "GameObject" then
        return nil
    end
    local _, _, _, _, _, id = strsplit("-", guid)
    return tonumber(id)
end

local lastGUID, lastTime = nil, 0

local function OnLoot()
    if not DB() then
        return
    end
    if C.accept and not C.accept() then
        return
    end
    local count = Call(GetNumLootItems) or 0
    local key, guid
    local items = {}
    local otherSource = false
    for slot = 1, count do
        local link = Call(GetLootSlotLink, slot)
        local itemID = type(link) == "string" and tonumber(link:match("item:(%d+)"))
        if itemID then
            local _, _, quantity = Call(GetLootSlotInfo, slot)
            items[itemID] = (items[itemID] or 0) + (tonumber(quantity) or 1)
        end
        if not key and GetLootSourceInfo then
            local sources = { pcall(GetLootSourceInfo, slot) }
            if sources[1] then
                for i = 2, #sources, 2 do
                    local id = ObjectFromGUID(sources[i])
                    local k = id and C.keyFromObject(id)
                    if k then
                        key, guid = k, sources[i]
                        break
                    elseif type(sources[i]) == "string" and not id then
                        otherSource = true -- a monster, an item...
                    end
                end
            end
        end
    end
    if not key and not otherSource and hoverKey and GetTime() - (hoverTime or 0) <= HOVER_TIME
        and (not C.lootCheck or C.lootCheck(hoverKey, items)) then
        key, guid = hoverKey, "hover:" .. hoverKey
    end
    if not key then
        return
    end
    local now = GetTime()
    if guid == lastGUID and now - lastTime < DEDUP then
        return
    end
    lastGUID, lastTime = guid, now
    if guid:sub(1, 6) == "hover:" then
        hoverKey = nil
    end
    ns.RecordNode(key, items)
end

-- What one kind of node gave: { casts = n, [itemID] = count, ... } or nil.
function ns.NodeLoot(key)
    local loot = ns.db and ns.db[C.dbKey .. "Loot"]
    return loot and loot[key]
end

function ns.ClearNodes()
    if ns.db then
        ns.db[C.dbKey] = {}
        if C.keepLoot then
            ns.db[C.dbKey .. "Loot"] = {}
        end
    end
    ns.nodeVersion = ns.nodeVersion + 1
    if ns.RefreshNodeMap then
        ns.RefreshNodeMap(true)
    end
end

function ns.CountNodes(mapID)
    local db = DB()
    if not db then
        return 0
    end
    if mapID then
        return db[mapID] and #db[mapID] or 0
    end
    local total = 0
    for _, list in pairs(db) do
        total = total + #list
    end
    return total
end

----------------------------------------------------------------------
-- Pins
----------------------------------------------------------------------

local function DayText(day)
    if type(day) ~= "string" then
        return "?"
    end
    local y, m, d = day:match("^(%d+)-(%d+)-(%d+)$")
    if not y then
        return day
    end
    if L["NODE_DAY_FIRST"] == "yes" then
        return d .. "/" .. m .. "/" .. y
    end
    return m .. "/" .. d .. "/" .. y
end

local function ShowPinTooltip(pin)
    local node = pin.node
    if not node then
        return
    end
    local name = C.info(node.k)
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    GameTooltip:SetText(name or node.k, 1, 1, 1)
    GameTooltip:AddLine(string.format(L["NODE_TIMES"], node.n or 1, DayText(node.d)), 0.82, 0.82, 0.82)
    if C.extraLines then
        pcall(C.extraLines, GameTooltip, node.k)
    end
    GameTooltip:AddLine(L["TITLE"], 0.55, 0.55, 0.55)
    GameTooltip:Show()
end

local function NewPin(parent)
    local pin = CreateFrame("Frame", nil, parent)
    pin:SetSize(12, 12)
    pin.border = pin:CreateTexture(nil, "BORDER")
    pin.border:SetAllPoints()
    pin.border:SetColorTexture(0, 0, 0, 1)
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.icon:SetPoint("TOPLEFT", 1, -1)
    pin.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    pin.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if pin.EnableMouse then
        pin:EnableMouse(true)
    end
    pin:SetScript("OnEnter", ShowPinTooltip)
    pin:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return pin
end

local function DressPin(pin, node, size)
    local _, icon, r, g, b = C.info(node.k)
    pin.node = node
    pin:SetSize(size, size)
    pin.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    pin.border:SetColorTexture(r or 0, g or 0, b or 0, 1)
end

----------------------------------------------------------------------
-- World map
----------------------------------------------------------------------

local overlay
local mapPins = {}
local drawnVersion, drawnMap, drawnScale = -1, nil, nil

local function ShownMap()
    local id = WorldMapFrame and Call(WorldMapFrame.GetMapID, WorldMapFrame)
    return type(id) == "number" and id or nil
end

local function DrawMap()
    local mapID = ShownMap()
    local w, h = overlay:GetWidth(), overlay:GetHeight()
    local used = 0
    local db = DB()
    if mapID and db and db[mapID] and w and w > 0 and h and h > 0 and Enabled(C.optMap) then
        local scale = Call(WorldMapFrame.GetCanvasScale, WorldMapFrame) or 1
        if type(scale) ~= "number" or scale <= 0 then
            scale = 1
        end
        local size = 13 / scale
        for _, node in ipairs(db[mapID]) do
            used = used + 1
            local pin = mapPins[used]
            if not pin then
                pin = NewPin(overlay)
                mapPins[used] = pin
            end
            DressPin(pin, node, size)
            local x, y = Unpack(node.p)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", overlay, "TOPLEFT", x * w, -y * h)
            pin:Show()
        end
    end
    for i = used + 1, #mapPins do
        mapPins[i]:Hide()
    end
end

function ns.RefreshNodeMap(force)
    if not overlay or not overlay:IsVisible() then
        return
    end
    local mapID = ShownMap()
    local scale = Call(WorldMapFrame.GetCanvasScale, WorldMapFrame)
    if not force and drawnVersion == ns.nodeVersion and drawnMap == mapID and drawnScale == scale then
        return
    end
    drawnVersion, drawnMap, drawnScale = ns.nodeVersion, mapID, scale
    if not pcall(DrawMap) then
        for _, pin in ipairs(mapPins) do
            pin:Hide()
        end
    end
end

local function AttachWorldMap()
    if overlay or not WorldMapFrame then
        return
    end
    local canvas = Call(WorldMapFrame.GetCanvas, WorldMapFrame)
        or (WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer.Child)
    if not canvas or not canvas.GetFrameLevel then
        return
    end
    overlay = CreateFrame("Frame", nil, canvas)
    overlay:SetAllPoints(canvas)
    local level
    local manager = Call(WorldMapFrame.GetPinFrameLevelsManager, WorldMapFrame)
    if manager and manager.GetValidFrameLevel then
        level = Call(manager.GetValidFrameLevel, manager, "PIN_FRAME_LEVEL_AREA_POI")
    end
    if type(level) ~= "number" then
        level = (canvas:GetFrameLevel() or 1) + 2000
    end
    overlay:SetFrameLevel(math.min(9000, level))
    if overlay.EnableMouse then
        overlay:EnableMouse(false)
    end
    overlay:SetScript("OnShow", function()
        ns.RefreshNodeMap(true)
    end)
    overlay:SetScript("OnSizeChanged", function()
        ns.RefreshNodeMap(true)
    end)
    local elapsed = 0
    overlay:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed >= 0.5 then
            elapsed = 0
            ns.RefreshNodeMap(false)
        end
    end)
    if WorldMapFrame.OnMapChanged then
        hooksecurefunc(WorldMapFrame, "OnMapChanged", function()
            ns.RefreshNodeMap(true)
        end)
    end
    ns.RefreshNodeMap(true)
end

----------------------------------------------------------------------
-- Minimap
----------------------------------------------------------------------

-- Minimap diameter in yards for each zoom level (indoors and outdoors).
local MINIMAP_YARDS = {
    indoor = { 300, 240, 180, 120, 80, 50 },
    outdoor = { 466 + 2 / 3, 400, 333 + 1 / 3, 266 + 2 / 3, 200, 133 + 1 / 3 },
}

local function MinimapRadius()
    local r = Call(C_Minimap and C_Minimap.GetViewRadius)
    if type(r) == "number" and r > 0 then
        return r
    end
    local zoom = Call(Minimap.GetZoom, Minimap) or 0
    local cvar = tonumber(Call(GetCVar, "minimapZoom"))
    local kind = (cvar == zoom) and "outdoor" or "indoor"
    local list = MINIMAP_YARDS[kind]
    return (list[zoom + 1] or list[1]) / 2
end

local miniPins = {}

local function HideMini(from)
    for i = from, #miniPins do
        miniPins[i]:Hide()
    end
end

local function UpdateMinimap()
    if not Minimap or not Enabled(C.optMinimap) then
        HideMini(1)
        return
    end
    local mapID, px, py = PlayerPosition()
    local db = DB()
    local list = mapID and db and db[mapID]
    if not list or #list == 0 then
        HideMini(1)
        return
    end
    local w, h = MapSize(mapID)
    local radius = MinimapRadius()
    local halfW, halfH = Minimap:GetWidth() / 2, Minimap:GetHeight() / 2
    local facing = 0
    if Call(GetCVar, "rotateMinimap") == "1" then
        facing = Call(GetPlayerFacing)
        if type(facing) ~= "number" then
            HideMini(1)
            return
        end
    end
    local cosf, sinf = math.cos(facing), math.sin(facing)
    local used = 0
    for _, node in ipairs(list) do
        if used >= MINIMAP_MAX then
            break
        end
        local nx, ny = Unpack(node.p)
        local east, north = (nx - px) * w, (py - ny) * h
        if east * east + north * north <= radius * radius then
            local sx = east * cosf + north * sinf
            local sy = -east * sinf + north * cosf
            used = used + 1
            local pin = miniPins[used]
            if not pin then
                pin = NewPin(Minimap)
                pin:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 5)
                miniPins[used] = pin
            end
            DressPin(pin, node, 12)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", Minimap, "CENTER", sx / radius * halfW, sy / radius * halfH)
            pin:Show()
        end
    end
    HideMini(used + 1)
end

function ns.SetNodeOption(option, value)
    ns.db[option] = value and true or false
    ns.nodeVersion = ns.nodeVersion + 1
    ns.RefreshNodeMap(true)
    pcall(UpdateMinimap)
end

----------------------------------------------------------------------
-- Start
----------------------------------------------------------------------

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ADDON_LOADED")
pcall(frame.RegisterEvent, frame, "LOOT_READY")
pcall(frame.RegisterEvent, frame, "LOOT_OPENED")
frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "LOOT_READY" or event == "LOOT_OPENED" then
        pcall(OnLoot)
    elseif event == "PLAYER_LOGIN" then
        if ns.db then
            if ns.db[C.optMap] == nil then
                ns.db[C.optMap] = true
            end
            if ns.db[C.optMinimap] == nil then
                ns.db[C.optMinimap] = true
            end
        end
        pcall(AttachWorldMap)
        if GameTooltip and GameTooltip.HookScript then
            GameTooltip:HookScript("OnShow", NoteHover)
        end
        if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType
            and Enum.TooltipDataType.Object then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Object, function(tooltip)
                if tooltip == GameTooltip then
                    NoteHover(tooltip)
                end
            end)
        end
        if C_Timer and C_Timer.NewTicker then
            C_Timer.NewTicker(MINIMAP_TICK, function()
                pcall(UpdateMinimap)
            end)
        end
    elseif event == "ADDON_LOADED" and arg1 == "Blizzard_WorldMap" then
        pcall(AttachWorldMap)
    end
end)
