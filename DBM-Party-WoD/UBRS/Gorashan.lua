local mod	= DBM:NewMod(1226, "DBM-Party-WoD", 8, 559)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(76413)
mod:SetEncounterID(1761)

mod:RegisterCombat("combat")
mod.disableHealthCombat = true

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 154448",
	"SPELL_AURA_APPLIED 166168",
	"SPELL_AURA_APPLIED_DOSE 166168",
	"SPELL_AURA_REMOVED 166168",
	"SPELL_AURA_REMOVED_DOSE 166168"
)


--Regular Warnings
local warnPowerConduitLeft			= mod:Warning({type = "addsleft", spellId = 166168, color = 1, legacyOption = "announce166168addsleft"})

--Special Warnings
local warnPowerConduit			= mod:Warning({type = "spell", spellId = 166168, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn166168spell"})
local warnPowerConduitEnded		= mod:Warning({type = "ends", spellId = 166168, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn166168ends"})
local warnShrapnelNova			= mod:Warning({type = "run", spellId = 154448, color = 1, special = true, optionDefault = "-Tank", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn154448run"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 154448 then
		warnShrapnelNova:Show()
		warnShrapnelNova:Play("justrun")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 166168 and self:IsInCombat() then
		warnPowerConduit:Show()
		warnPowerConduit:Play("phasechange")
	end
end
function mod:SPELL_AURA_APPLIED_DOSE(args)
	if args.spellId == 166168 and self:IsInCombat() then
		warnPowerConduitLeft:Cancel()
		warnPowerConduitLeft:Schedule(0.5, args.amount)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 166168 and self:IsInCombat() then
		local amount = args.amount or 0
		if amount == 0 then
			warnPowerConduitEnded:Show()
			warnPowerConduitEnded:Play("phasechange")
		else
			warnPowerConduitLeft:Show(amount)
		end
	end
end
mod.SPELL_AURA_REMOVED_DOSE = mod.SPELL_AURA_REMOVED
