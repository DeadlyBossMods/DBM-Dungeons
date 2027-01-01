local mod	= DBM:NewMod(283, "DBM-Party-Cataclysm", 12, 184)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(54544)
mod:SetEncounterID(1884)
mod:SetZone(938)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 102472",
	"SPELL_AURA_APPLIED_DOSE 102472",
	"SPELL_CAST_START 102472 102173"
)

--Regular Warnings
local warnGuidance		= mod:Warning({type = "spell", spellId = 102472, color = 2, legacyOption = "announce102472spell"})
local warnGuidanceStack	= mod:Warning({type = "count", spellId = 102472, color = 1, optionDefault = false, legacyOption = "announce102472count"})

--Special Warnings
local warnStardust	= mod:Warning({type = "interrupt", spellId = 102173, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn102173interrupt"})

local timerGuidance		= mod:NewCDTimer(8.4, 102472)--Iffy, and might be worth removing

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 102472 then
		warnGuidanceStack:Show(args.amount or 1)
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_CAST_START(args)
	if args.spellId == 102472 then
		warnGuidance:Show()
		timerGuidance:Start()
	elseif args.spellId == 102173 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnStardust:Show(args.sourceName)
		warnStardust:Play("kickcast")
	end
end
