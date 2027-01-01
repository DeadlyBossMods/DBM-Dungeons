local mod	= DBM:NewMod(570, "DBM-Party-BC", 4, 260)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17941)
mod:SetEncounterID(1939)
mod:SetZone(547)

if not mod:IsRetail() then
	mod:SetModelID(17728)
	mod:SetModelOffset(-0.4, 0, -0.3)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_SUMMON 31991 31985 34980"
)

--TODO, add a switch warning for the totem you actually want to kill (healing one probably)
--Regular Warnings
local WarnStoneskinTotem		= mod:Warning({type = "spell", spellId = 31985, color = 1, legacyOption = "announce31985spell"})
local WarnHealingWard			= mod:Warning({type = "spell", spellId = 34980, color = 2, legacyOption = "announce34980spell"})

--Special Warnings
local warnCorruptedNova		= mod:Warning({type = "move", spellId = 31991, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn31991move"})

function mod:SPELL_SUMMON(args)
	if args.spellId == 31991 then
		warnCorruptedNova:Show()
		warnCorruptedNova:Play("runaway")
	elseif args.spellId == 31985 then
		WarnStoneskinTotem:Show()
	elseif args.spellId == 34980 then
		WarnHealingWard:Show()
	end
end
