local _, addonTable = ...
local Paladin = addonTable.Paladin
local MaxDps = _G.MaxDps
if not MaxDps then return end

local sealOfCommand = 20375
local sealOfRighteousness = 20154
local judgement = 20271
local sealDuration = 30
local activeSeal
local sealCastTime = 0
local echoSeal
local echoWasActive = false

local sealTracker = CreateFrame("Frame")
sealTracker:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
sealTracker:RegisterEvent("PLAYER_DEAD")
sealTracker:SetScript("OnEvent", function(_, event, _, _, spellId)
    if event == "PLAYER_DEAD" then
        activeSeal, echoSeal, echoWasActive = nil, nil, false
    elseif MaxDps:issecretvalue(spellId) then
        activeSeal, echoSeal = nil, nil
    else
        local name = spellId and C_Spell.GetSpellName(spellId)
        if name and name == C_Spell.GetSpellName(sealOfCommand) then
            activeSeal = sealOfCommand
            if echoSeal ~= activeSeal then echoSeal = nil end
            sealCastTime = GetTime()
        elseif name and name == C_Spell.GetSpellName(sealOfRighteousness) then
            activeSeal = sealOfRighteousness
            if echoSeal ~= activeSeal then echoSeal = nil end
            sealCastTime = GetTime()
        elseif name and name == C_Spell.GetSpellName(judgement) then
            echoSeal = activeSeal
        end
    end
end)

function Paladin:Retribution()
    if activeSeal and GetTime() - sealCastTime >= sealDuration then
        activeSeal = nil
    end
    local echoActive = MaxDps.IsTrackedAuraActive(1311703) or MaxDps.IsTrackedAuraActive(1311704)
    -- Both Echo IDs share a viewer entry, so remember the seal when it first appears.
    if echoActive and not echoWasActive then
        echoSeal = activeSeal
    elseif not echoActive then
        echoSeal = nil
    end
    echoWasActive = not not echoActive

    if not activeSeal and (echoSeal or not C_Spell.IsSpellUsable(judgement)) then
        local seal = not echoActive and sealOfCommand
            or echoSeal == sealOfCommand and sealOfRighteousness
            or echoSeal == sealOfRighteousness and sealOfCommand
        if seal and not MaxDps.IsSpellOnCooldown(seal, true) then return seal end
    end
    if not MaxDps.IsSpellOnCooldown(judgement, true) then return judgement end
    if echoSeal and echoSeal == activeSeal and MaxDps.Power("mana") >= 15 then
        local seal = activeSeal == sealOfCommand and sealOfRighteousness or sealOfCommand
        if not MaxDps.IsSpellOnCooldown(seal, false) then return seal end
    end
    if not activeSeal and not echoActive and not MaxDps.IsTrackedAuraActive(sealOfCommand) and not MaxDps.IsTrackedAuraActive(sealOfRighteousness) and not MaxDps.IsSpellOnCooldown(sealOfRighteousness, true) then return sealOfRighteousness end
    if not MaxDps.IsSpellOnCooldown(24275, true) then return 24275 end --  Hammer of Wrath
    if not MaxDps.IsSpellOnCooldown(679, true) then return 679 end --  Holy Strike
    if ((MaxDps.Power("mana") >= 70)) and not MaxDps.IsSpellOnCooldown(26573, true) then return 26573 end --  Consecration
end
