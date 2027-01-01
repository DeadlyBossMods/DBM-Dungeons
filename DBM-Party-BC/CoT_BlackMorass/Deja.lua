local mod	= DBM:NewMod(552, "DBM-Party-BC", 12, 255)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17879)
mod:SetEncounterID(1920)
mod:SetZone(269)

if not mod:IsRetail() then
	mod:SetModelID(20513)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 38539 31472",
	"SPELL_AURA_APPLIED 31467"
)

--Regular Warnings
local warnArcaneDischarge		= mod:Warning({type = "spell", spellId = 38539, color = 1, legacyOption = "announce38539spell"})

--Special Warnings
local warnTimeLapse			= mod:Warning({type = "dispel", spellId = 31467, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn31467dispel2"})

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(38539, 31472) then
		warnArcaneDischarge:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 31467 and self:CheckDispelFilter("magic") then
		warnTimeLapse:Show(args.destName)
		warnTimeLapse:Play("dispelnow")
	end
end
