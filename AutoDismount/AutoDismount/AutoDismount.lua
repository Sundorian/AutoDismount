-- AutoDismount by Fastshot / Sundorian
-- Form and mount cancel for Emberveil (1.12.1)
-- Written from scratch.

local addonFrame = CreateFrame("Frame")

local settings = {
    enabled = true,
    merchant = true,
    taxi = true,
    npc = true,
    forms = true,
    debug = false,
}

local function EnsureSettings()
    if type(AutoDismountDB) ~= "table" then
        AutoDismountDB = {}
    end
    for key, value in pairs(settings) do
        if AutoDismountDB[key] == nil then
            AutoDismountDB[key] = value
        end
    end
end
EnsureSettings()

local function Log(message)
    if AutoDismountDB.debug then
        DEFAULT_CHAT_FRAME:AddMessage("|cffaaaaaa[AutoDismount]|r " .. message)
    end
end

-- Map of texture pieces to the spell that toggles the form
local formLookup = {
    SpiritWolf = "Ghost Wolf",
    BearForm = "Bear Form",
    CatForm = "Cat Form",
    AquaticForm = "Aquatic Form",
    TravelForm = "Travel Form",
    Moonkin = "Moonkin Form",
    ForceOfNature = "Moonkin Form",
    Shadowform = "Shadowform",
}

local function SpellForTexture(texturePath)
    if not texturePath then return nil end
    local lowered = string.lower(texturePath)
    for piece, spellName in pairs(formLookup) do
        if string.find(lowered, string.lower(piece), 1, true) then
            return spellName
        end
    end
    return nil
end

local function TextureIsMount(texturePath)
    return texturePath and string.find(string.lower(texturePath), "mount", 1, true)
end

-- Simple memory of the last form we saw
local rememberedSpell = nil
local rememberedAt = 0

local function RememberForm()
    for index = 0, 31 do
        local buffIndex = GetPlayerBuff(index, "HELPFUL|CANCELABLE")
        if buffIndex and buffIndex >= 0 then
            local texture = GetPlayerBuffTexture(buffIndex)
            local spell = SpellForTexture(texture)
            if spell then
                rememberedSpell = spell
                rememberedAt = GetTime()
                return
            end
        end
    end
end

local function RecalledSpell()
    if rememberedSpell and (GetTime() - rememberedAt) < 4 then
        return rememberedSpell
    end
    return nil
end

local function PerformCancel()
    -- Clear mounts with CancelPlayerBuff
    for index = 0, 31 do
        local buffIndex = GetPlayerBuff(index, "HELPFUL|CANCELABLE")
        if buffIndex and buffIndex >= 0 then
            local texture = GetPlayerBuffTexture(buffIndex)
            if TextureIsMount(texture) then
                CancelPlayerBuff(buffIndex)
                Log("Mount removed")
            end
        end
    end

    if not AutoDismountDB.forms then return end

    -- Find one form spell and cast it once
    local spellName = nil

    for index = 0, 31 do
        local buffIndex = GetPlayerBuff(index, "HELPFUL|CANCELABLE")
        if buffIndex and buffIndex >= 0 then
            local texture = GetPlayerBuffTexture(buffIndex)
            spellName = SpellForTexture(texture)
            if spellName then break end
        end
    end

    if not spellName then
        spellName = RecalledSpell()
    end

    if not spellName then
        local formCount = GetNumShapeshiftForms() or 0
        for slot = 1, formCount do
            local texture, name, active = GetShapeshiftFormInfo(slot)
            if active and name then
                spellName = name
                break
            end
        end
    end

    if spellName then
        local success = pcall(CastSpellByName, spellName)
        if success then
            Log("Form cancelled by casting " .. spellName)
        else
            Log("Could not cast " .. spellName)
        end
    end
end

local function RunAction(keepTarget)
    if not AutoDismountDB.enabled then return end

    local restore = false
    if keepTarget and UnitExists("target") and UnitIsFriend("player", "target") and not UnitIsPlayer("target") then
        restore = true
    end

    PerformCancel()

    if restore then
        local timer = CreateFrame("Frame")
        local waited = 0
        timer:SetScript("OnUpdate", function()
            waited = waited + (arg1 or 0)
            if waited > 0.12 then
                TargetLastTarget()
                Log("Target put back")
                timer:SetScript("OnUpdate", nil)
                timer:Hide()
            end
        end)
    end

    RememberForm()
end

-- Background form memory
local memoryFrame = CreateFrame("Frame")
local memoryTick = 0
memoryFrame:SetScript("OnUpdate", function()
    memoryTick = memoryTick + (arg1 or 0)
    if memoryTick >= 0.6 then
        memoryTick = 0
        if AutoDismountDB.enabled then
            RememberForm()
        end
    end
end)

-- Event responses
addonFrame:RegisterEvent("ADDON_LOADED")
addonFrame:RegisterEvent("TAXIMAP_OPENED")
addonFrame:RegisterEvent("MERCHANT_SHOW")
addonFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
addonFrame:RegisterEvent("UI_ERROR_MESSAGE")

addonFrame:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 == "AutoDismount" then
        EnsureSettings()
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount|r by Fastshot / Sundorian ready. Use |cffFFD700/ad|r.")
        return
    end

    if not AutoDismountDB.enabled then return end

    if event == "TAXIMAP_OPENED" and AutoDismountDB.taxi then
        Log("Taxi opened")
        RunAction(false)

    elseif event == "MERCHANT_SHOW" and AutoDismountDB.merchant then
        Log("Merchant opened")
        RunAction(false)

    elseif event == "PLAYER_TARGET_CHANGED" and AutoDismountDB.npc then
        if UnitExists("target") and UnitIsFriend("player", "target") and not UnitIsPlayer("target") then
            Log("NPC targeted")
            RunAction(true)
        end

    elseif event == "UI_ERROR_MESSAGE" then
        local text = string.lower(tostring(arg1 or arg2 or ""))
        if string.find(text, "mounted") or string.find(text, "shapeshift")
        or string.find(text, "wrong form") or string.find(text, "incorrect form")
        or string.find(text, "ghost wolf") or string.find(text, "not while mounted") then
            Log("Blocked action: " .. text)
            RunAction(false)
        end
    end
end)

-- Commands
SLASH_AUTODISMOUNT1 = "/ad"
SLASH_AUTODISMOUNT2 = "/autodismount"

SlashCmdList["AUTODISMOUNT"] = function(input)
    input = string.lower(input or "")

    if input == "toggle" then
        AutoDismountDB.enabled = not AutoDismountDB.enabled
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r " .. (AutoDismountDB.enabled and "on" or "off"))

    elseif input == "merchant" then
        AutoDismountDB.merchant = not AutoDismountDB.merchant
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r Merchant " .. (AutoDismountDB.merchant and "on" or "off"))

    elseif input == "taxi" then
        AutoDismountDB.taxi = not AutoDismountDB.taxi
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r Taxi " .. (AutoDismountDB.taxi and "on" or "off"))

    elseif input == "npc" then
        AutoDismountDB.npc = not AutoDismountDB.npc
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r NPC " .. (AutoDismountDB.npc and "on" or "off"))

    elseif input == "forms" then
        AutoDismountDB.forms = not AutoDismountDB.forms
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r Forms " .. (AutoDismountDB.forms and "on" or "off"))

    elseif input == "debug" then
        AutoDismountDB.debug = not AutoDismountDB.debug
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r Debug " .. (AutoDismountDB.debug and "on" or "off"))

    elseif input == "test" then
        RunAction(false)
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount:|r Triggered")

    elseif input == "scan" then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount|r current buffs:")
        local any = false
        for index = 0, 31 do
            local buffIndex = GetPlayerBuff(index, "HELPFUL|CANCELABLE")
            if buffIndex and buffIndex >= 0 then
                local texture = GetPlayerBuffTexture(buffIndex)
                if texture then
                    DEFAULT_CHAT_FRAME:AddMessage("  " .. index .. ": " .. texture)
                    any = true
                end
            end
        end
        if not any then DEFAULT_CHAT_FRAME:AddMessage("  none") end
        DEFAULT_CHAT_FRAME:AddMessage("Remembered form: " .. tostring(RecalledSpell() or "none"))

    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00AutoDismount|r by Fastshot / Sundorian")
        DEFAULT_CHAT_FRAME:AddMessage("  /ad toggle  merchant  taxi  npc  forms  debug  test  scan")
    end
end
