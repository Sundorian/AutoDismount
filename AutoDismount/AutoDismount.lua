local f = CreateFrame("Frame")

-- Flight masters only (keep mounted for quests/gossip)
f:RegisterEvent("TAXIMAP_OPENED")

-- When the game refuses an action because you are mounted
-- (skinning, herbing, mining, many world objects, etc.)
f:RegisterEvent("UI_ERROR_MESSAGE")

local function DismountIfNeeded()
    for i = 0, 31 do
        local b = GetPlayerBuff(i, "HELPFUL|CANCELABLE")
        if b and b >= 0 then
            local t = GetPlayerBuffTexture(b)
            if t and t:find("Mount") then
                CancelPlayerBuff(b)
                return
            end
        end
    end
end

f:SetScript("OnEvent", function()
    local event = event          -- 1.12 style
    local msg   = arg1

    if event == "TAXIMAP_OPENED" then
        DismountIfNeeded()
        return
    end

    if event == "UI_ERROR_MESSAGE" and msg then
        local m = string.lower(msg)
        -- Common vanilla-style messages
        if string.find(m, "mounted")
        or string.find(m, "while mounted")
        or string.find(m, "not while mounted")
        or string.find(m, "you are mounted") then
            DismountIfNeeded()
        end
    end
end)