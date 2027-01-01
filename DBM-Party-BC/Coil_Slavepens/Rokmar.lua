local mod	= DBM:NewMod(571, "DBM-Party-BC", 4, 260)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17991)
mod:SetEncounterID(1941)
mod:SetZone(547)

if not mod:IsRetail() then
	mod:SetModelID(17729)
	mod:SetModelOffset(-3, 0, -0.8)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 31956 38801 34970"
)

--Regular Warnings
local WarnFrenzy	= mod:Warning({type = "target", spellId = 34970, color = 2, noFilter = true, legacyOption = "announce34970target"})

--Special Warnings
local warnWound	= mod:Warning({type = "target", spellId = 38801, color = 1, special = true, optionDefault = "Healer", voiceVersion = 7, voice = "healfull", legacyOption = "SpecWarn38801target"})

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(31956, 38801) then
		warnWound:Show(args.destName)
		warnWound:Play("healfull")
	elseif args.spellId == 34970 then
		WarnFrenzy:Show(args.destName)
	end
end
