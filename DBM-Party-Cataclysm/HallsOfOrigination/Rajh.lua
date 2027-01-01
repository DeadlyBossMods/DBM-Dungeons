local mod	= DBM:NewMod(130, "DBM-Party-Cataclysm", 4, 70)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39378)
mod:SetEncounterID(1078)
mod:SetZone(644)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 76355",
	"SPELL_CAST_START 87653",
	"SPELL_CAST_SUCCESS 73872 80352"
)

--Regular Warnings
local warnBlessing		= mod:Warning({type = "spell", spellId = 76355, color = 2, legacyOption = "announce76355spell"})
local warnLeap			= mod:Warning({type = "spell", spellId = 87653, color = 1, legacyOption = "announce87653spell"})
local warnSunStrike		= mod:Warning({type = "spell", spellId = 73872, color = 2, legacyOption = "announce73872spell"})

--Special Warnings
local warnSunOrb	= mod:Warning({type = "interrupt", spellId = 80352, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn80352interrupt"})

local timerBlessing		= mod:NewBuffActiveTimer(23, 76355, nil, nil, nil, 5)
local timerSunStrike	= mod:NewCDTimer(27, 73872, nil, nil, nil, 3)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 76355 and self:AntiSpam(5) then
		warnBlessing:Show()
		timerBlessing:Start()
		timerSunStrike:Start(50)	-- or hack it into SPELL_AURA_REMOVED
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 87653 then
		warnLeap:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 80352 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSunOrb:Show(args.sourceName)
		warnSunOrb:Play("kickcast")
	elseif args.spellId == 73872 then
		warnSunStrike:Show()
		timerSunStrike:Start()
	end
end
