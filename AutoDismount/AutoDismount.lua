local f = CreateFrame("Frame")

f:RegisterEvent("TAXIMAP_OPENED")
f:RegisterEvent("UI_ERROR_MESSAGE")

local function DismountIfNeeded()
    -- Mounts
    for i = 0, 31 do
        local b = GetPlayerBuff(i, "HELPFUL|CANCELABLE")
        if b and b >= 0 then
            local t = GetPlayerBuffTexture(b)
            if t and t:find("Mount") then
                CancelPlayerBuff(b)
                break
            end
        end
    end

    -- Ghost Wolf / active shapeshift
    local num = GetNumShapeshiftForms() or 0
    for i = 1, num do
        local _, name, isActive = GetShapeshiftFormInfo(i)
        if isActive then
            CastShapeshiftForm(i)
            break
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
        or string.find(m, "ghost wolf") then   -- in case the error mentions the form
            DismountIfNeeded()
        end
    end
end)
--Add Shapeshift support
