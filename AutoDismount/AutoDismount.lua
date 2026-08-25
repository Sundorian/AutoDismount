local f = CreateFrame("Frame")

f:RegisterEvent("TAXIMAP_OPENED")
f:RegisterEvent("UI_ERROR_MESSAGE")

local function DismountIfNeeded()
    for i = 0, 31 do
        local b = GetPlayerBuff(i, "HELPFUL|CANCELABLE")
        if b and b >= 0 then
            local t = GetPlayerBuffTexture(b)
            if t then
                if t:find("Mount") or t:find("SpiritWolf") then
                    CancelPlayerBuff(b)
                end
            end
        end
    end
end

f:SetScript("OnEvent", function()
    local event = event
    local msg   = arg1

    if event == "TAXIMAP_OPENED" then
        DismountIfNeeded()
        return
    end

    if event == "UI_ERROR_MESSAGE" and msg then
        local m = string.lower(msg)
        if string.find(m, "mounted")
        or string.find(m, "while mounted")
        or string.find(m, "not while mounted")
        or string.find(m, "you are mounted")
        or string.find(m, "wrong form")
        or string.find(m, "incorrect form")
        or string.find(m, "not in that form")
        or string.find(m, "ghost wolf") then
            DismountIfNeeded()
        end
    end
end)
