local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Rank cap warning
--
-- When the skill reaches the top of the current rank (75, 150 or 225),
-- every further gather is a lost skill-up: say so once, with the rank to
-- learn and the trainers of the player's faction. Said again after 10
-- minutes if the player keeps gathering at the cap (NodeMap calls
-- ns.CheckRankCap(true) after each gather). Setting: capAlert.
----------------------------------------------------------------------

local REPEAT = 600
local lastWarn = {}

function ns.CheckRankCap(fromGather)
    if not ns.db or ns.db.capAlert == false then
        return
    end
    local ok, skill, maxSkill = pcall(ns.GetProfessionSkill)
    if not ok or type(skill) ~= "number" or type(maxSkill) ~= "number" then
        return
    end
    if maxSkill >= ns.MAX_SKILL or maxSkill <= 0 or skill < maxSkill then
        return
    end
    local now = GetTime()
    local last = lastWarn[maxSkill]
    if last and (now - last < REPEAT or not fromGather) then
        return
    end
    lastWarn[maxSkill] = now
    local rank = ns.NextRankHint and ns.NextRankHint(skill, maxSkill)
    local text = string.format(L["CAP_REACHED"], skill, maxSkill)
    if rank then
        text = text .. " " .. string.format(L["RANK_HINT"], L[rank.key], rank.max)
        local trainers = ns.TrainerText and ns.TrainerText(2, rank.max <= 75) or ""
        if trainers ~= "" then
            text = text .. " " .. string.format(L["TRAINERS"], trainers)
        end
    end
    ns.Print(text)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, string.format(L["CAP_SHORT"], maxSkill), 1, 0.82, 0)
    end
    if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then
        pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master")
    end
end

local frame = CreateFrame("Frame")
pcall(frame.RegisterEvent, frame, "SKILL_LINES_CHANGED")
pcall(frame.RegisterEvent, frame, "CHAT_MSG_SKILL")
frame:RegisterEvent("PLAYER_LOGIN")
local pending = false
frame:SetScript("OnEvent", function(_, event)
    if pending then
        return
    end
    pending = true
    C_Timer.After(event == "PLAYER_LOGIN" and 5 or 0.5, function()
        pending = false
        pcall(ns.CheckRankCap, false)
    end)
end)
