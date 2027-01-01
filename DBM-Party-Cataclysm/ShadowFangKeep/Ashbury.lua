local mod	= DBM:NewMod(96, "DBM-Party-Cataclysm", 6, 64)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(46962)
mod:SetEncounterID(1069)
mod:SetZone(33)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 93581",
	"SPELL_CAST_START 93757 93468",
	"SPELL_CAST_SUCCESS 93423 93720"
)

--Regular Warnings
local warnPain				= mod:Warning({type = "target", spellId = 93581, color = 2, legacyOption = "announce93581target"})
local warnWracking			= mod:Warning({type = "spell", spellId = 93720, color = 1, legacyOption = "announce93720spell"})
local warnArchangel			= mod:Warning({type = "spell", spellId = 93757, color = 3, legacyOption = "announce93757spell"})

--Special Warnings
local warnStayExec		= mod:Warning({type = "interrupt", spellId = 93468, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn93468interrupt"})

local timerAsphyxiate		= mod:NewCDTimer(45, 93423, nil, nil, nil, 2)

function mod:OnCombatStart(delay)
	timerAsphyxiate:Start(18-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 93581 then
		warnPain:Show(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 93757 then
		warnArchangel:Show()
	elseif args.spellId == 93468 and self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
		warnStayExec:Show(args.sourceName)
		warnStayExec:Play("kickcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 93423 then
		timerAsphyxiate:Start()
	elseif args.spellId == 93720 then
		warnWracking:Show()
	end
end
