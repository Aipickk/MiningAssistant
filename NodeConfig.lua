local _, ns = ...
local L = ns.L

-- What NodeMap.lua records for Mining: every vein, recognised by its
-- object number (Veins.lua) or by its name in the tooltip. Pins have the
-- ore's icon and a border in the vein's color for the player's skill.

local BY_OBJECT = {}
for _, vein in ipairs(ns.VEINS) do
    if vein.object then
        BY_OBJECT[vein.object] = vein.key
    end
    for _, id in ipairs(vein.objects or {}) do
        BY_OBJECT[id] = vein.key
    end
end

local function Hex(code)
    local r = tonumber(code:sub(3, 4), 16) or 0
    local g = tonumber(code:sub(5, 6), 16) or 0
    local b = tonumber(code:sub(7, 8), 16) or 0
    return r / 255, g / 255, b / 255
end

local function PlayerSkill()
    local ok, skill, _, bonus = pcall(ns.GetProfessionSkill)
    if ok and skill then
        return skill + (bonus or 0)
    end
    return nil
end

ns.NODEMAP = {
    dbKey = "nodes",
    merge = 12,
    optMap = "nodesMap",
    optMinimap = "nodesMinimap",
    keyFromObject = function(id)
        return BY_OBJECT[id]
    end,
    keyFromName = function(title)
        return ns.VEIN_NAMES and ns.VEIN_NAMES[title]
    end,
    lootCheck = function(key, items)
        local vein = ns.VEIN_BY_KEY[key]
        if not vein then
            return false
        end
        if items[vein.ore] then
            return true
        end
        for _, entry in ipairs(vein.loot or {}) do
            if items[entry[1]] then
                return true
            end
        end
        return false
    end,
    info = function(key)
        local vein = ns.VEIN_BY_KEY[key]
        if not vein then
            return key, nil, 0, 0, 0
        end
        local color = ns.VeinColor(vein, PlayerSkill())
        local r, g, b = Hex(ns.COLOR_CODES[color] or "ff000000")
        return ns.VeinName(vein), ns.GetItemIcon(vein.ore), r, g, b
    end,
    extraLines = function(tooltip, key)
        local vein = ns.VEIN_BY_KEY[key]
        local skill = PlayerSkill()
        if vein and skill then
            tooltip:AddLine(string.format(L["TIP_SKILL"], vein.skill, ns.ColorWord(ns.VeinColor(vein, skill)), skill), 0.82, 0.70, 0.45)
        end
    end,
    onRecord = function()
        if ns.CheckRankCap then
            ns.CheckRankCap(true)
        end
    end,
}
