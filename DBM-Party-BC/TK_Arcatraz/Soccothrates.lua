local mod = DBM:NewMod(550, "DBM-Party-BC", 15, 254)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:SetCreatureID(20886)
mod:SetEncounterID(1915)
mod:SetZone(552)

if not mod:IsRetail() then
	mod:SetModelID(19977)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 36512",
	"SPELL_AURA_APPLIED 35759 39006"
)

--Regular Warnings
local warnKnockaway			= mod:Warning({type = "spell", spellId = 36512, color = 1, voiceVersion = 2, legacyOption = "announce36512spell"})

--Special Warnings
local warnFelFireShock	= mod:Warning({type = "dispel", spellId = 35759, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn35759dispel2"})

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 36512 then
		warnKnockaway:Show()
		warnKnockaway:Play("carefly")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(35759, 39006) and self:CheckDispelFilter("magic") then
		warnFelFireShock:Show(args.destName)
		warnFelFireShock:Play("dispelnow")
	end
end
