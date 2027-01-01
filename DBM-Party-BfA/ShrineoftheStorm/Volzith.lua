local mod	= DBM:NewMod(2156, "DBM-Party-BfA", 4, 1036)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(134069)
mod:SetEncounterID(2133)
mod:SetZone(1864)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_REMOVED 267444",
	"SPELL_CAST_START 269399 267299 267385 267360",
	"SPELL_ENERGIZE 267310"
)

--TODO, verify/fix SPELL_ENERGIZE 267310
--Regular Warnings
local warnTentacleSlam				= mod:Warning({type = "cast", spellId = 267385, color = 1, legacyOption = "announce267385cast"})

--Special Warnings
local warnYawningGate			= mod:Warning({type = "run", spellId = 269399, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn269399run"})
local warnCalltheAbyss			= mod:Warning({type = "move", spellId = 267299, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn267299move"})
local warnGrasp					= mod:Warning({type = "spell", spellId = 267360, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn267360spell"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 238028, color = 1, special = true, voiceVersion = 8})

local timerYawningGateCD			= mod:NewCDTimer(21, 269399, nil, nil, nil, 3)
local timerCalltheAbyssCD			= mod:NewNextTimer(90, 267299, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerGraspCD					= mod:NewNextTimer(50, 267360, nil, nil, nil, 6, nil, nil, nil, 1, 4)


function mod:OnCombatStart(delay)
	timerYawningGateCD:Start(12.1-delay)
	timerGraspCD:Start(20.5-delay)
	--if not self:IsNormal() then
		--timerCalltheAbyssCD:Start(73-delay)
	--end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 267444 then
		timerYawningGateCD:Start(3)
		if not self:IsNormal() then
			timerCalltheAbyssCD:Start(5.5)
		end
		timerGraspCD:Start()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 269399 then
		warnYawningGate:Show()
		warnYawningGate:Play("justrun")
		timerYawningGateCD:Start()
	elseif spellId == 267299 then
		warnCalltheAbyss:Show()
		warnCalltheAbyss:Play("moveboss")
		timerCalltheAbyssCD:Start()
	elseif spellId == 267385 and self:AntiSpam(1.5, 2) then
		warnTentacleSlam:Show()
	elseif spellId == 267360 then
		warnGrasp:Show()
		warnGrasp:Play("phasechange")
		timerYawningGateCD:Stop()
		timerCalltheAbyssCD:Stop()
	end
end

function mod:SPELL_ENERGIZE(_, _, _, _, destGUID, _, _, _, spellId, _, _, amount)
	if spellId == 267310 and destGUID == UnitGUID("boss1") then
		--TODO, even more complex marked for death checks here to factor that into energy updating.
		DBM:Debug("SPELL_ENERGIZE fired. Amount: "..amount)
		local bossPower = UnitPower("boss1")
		bossPower = bossPower / 2--2 energy per second, grasp every 50 seconds there abouts.
		local remaining = 50-bossPower
		if remaining > 0 then
			local newTimer = 50-remaining
			timerGraspCD:Update(newTimer, 50)
		else
			timerGraspCD:Stop()
		end
	end
end
