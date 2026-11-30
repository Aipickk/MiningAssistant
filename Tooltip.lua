local _, ns = ...
local L = ns.L

-- Adds to the tooltip of a mining vein its color for the player (orange,
-- yellow, green, gray, or too high) and what it gives. Veins are found by
-- the name on the first line of the tooltip (English and French names,
-- variants included).

local added = false

local function IsSecret(value)
    return issecretvalue and issecretvalue(value) or false
end

local function AddLines(tooltip)
    if added or not ns.db or not ns.db.tooltip then
        return
    end
    local line = _G[tooltip:GetName() .. "TextLeft1"]
    local ok, title = pcall(function() return line and line:GetText() end)
    if not ok or not title or IsSecret(title) or type(title) ~= "string" then
        return
    end
    local key = ns.VEIN_NAMES[title]
    local vein = key and ns.VEIN_BY_KEY[key]
    if not vein then
        return
    end
    added = true
    local skill, _, bonus = ns.GetProfessionSkill()
    if skill then
        local mine = skill + (bonus or 0)
        local color = ns.VeinColor(vein, mine)
        tooltip:AddLine(string.format(L["TIP_SKILL"], vein.skill, ns.ColorWord(color), mine), 0.82, 0.70, 0.45)
    else
        tooltip:AddLine(string.format(L["TIP_SKILL_UNKNOWN"], vein.skill), 0.82, 0.70, 0.45)
    end
    tooltip:AddLine(string.format(L["GIVES"], ns.LootText(vein, 4)), 0.72, 0.68, 0.58, true)
    tooltip:Show()
end

local hooked = false

function ns.SetupTooltip()
    if hooked or not GameTooltip then
        return
    end
    hooked = true
    GameTooltip:HookScript("OnShow", AddLines)
    GameTooltip:HookScript("OnHide", function()
        added = false
    end)
    if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipCleared") then
        GameTooltip:HookScript("OnTooltipCleared", function()
            added = false
        end)
    end
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType
        and Enum.TooltipDataType.Object then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Object, function(tooltip)
            if tooltip == GameTooltip then
                AddLines(tooltip)
            end
        end)
    end
end
