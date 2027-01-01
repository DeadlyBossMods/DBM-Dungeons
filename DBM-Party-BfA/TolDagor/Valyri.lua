local mod	= DBM:NewMod(2099, "DBM-Party-BfA", 9, 1002)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(127490)
mod:SetEncounterID(2103)
mod:SetZone(1771)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 257028",
	"SPELL_CAST_START 256955 256970",
	"SPELL_CAST_SUCCESS 257028"
)

local warnCinderflame			= mod:Warning({type = "dodge", spellId = 256955, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn256955dodge"})
local warnFuselighter			= mod:Warning({type = "you", spellId = 257028, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn257028you"})
local yellFuselighter				= mod:NewYell(257028, nil, false)
local warnFuselighterOther		= mod:Warning({type = "dispel", spellId = 257028, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn257028dispel2"})
local warnIgnition				= mod:Warning({type = "spell", spellId = 256970, color = 1, special = true, voiceVersion = 2, voice = "firecircle", legacyOption = "SpecWarn256970spell"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 238028, color = 1, special = true, voiceVersion = 8})

local timerCinderflameCD			= mod:NewCDTimer(20.5, 256955, nil, nil, nil, 3)
local timerFuselighterCD			= mod:NewCDTimer(14.7, 257028, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--14.7-23, health based?
local timerIgnitionCD				= mod:NewCDTimer(32.7, 256970, nil, nil, nil, 5)--Health based?

function mod:OnCombatStart(delay)
	timerIgnitionCD:Start(6.1-delay)
	timerFuselighterCD:Start(14.2-delay)--SUCCESS
	timerCinderflameCD:Start(18.2-delay)--START
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 257028 then
		if args:IsPlayer() then
			warnFuselighter:Show()
			warnFuselighter:Play("targetyou")
			yellFuselighter:Yell()
		elseif self:CheckDispelFilter("magic") then
			warnFuselighterOther:Show(args.destName)
			warnFuselighterOther:Play("helpdispel")
		end
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 256955 then
		warnCinderflame:Show()
		warnCinderflame:Play("shockwave")
		timerCinderflameCD:Start()
	elseif spellId == 256970 then
		warnIgnition:Show()
		warnIgnition:Play("firecircle")--Doesn't really say what to do, but at leat accurate description!
		timerIgnitionCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 257028 then
		timerFuselighterCD:Start()
	end
end
