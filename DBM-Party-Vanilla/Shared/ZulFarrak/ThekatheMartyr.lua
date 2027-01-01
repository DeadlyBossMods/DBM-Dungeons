local mod	= DBM:NewMod(485, "DBM-Party-Vanilla", DBM:IsPostCata() and 15 or 20, 241)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7272)
mod:SetEncounterID(596)
mod:SetModelID(6696)
mod:SetZone(209)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 11089",
		"SPELL_AURA_APPLIED 8600"
	)

	local warningFeveredPlague			= mod:Warning({type = "target", spellId = 8600, color = 1, optionDefault = "RemoveDisease", noFilter = true, legacyOption = "announce8600target"})
	local warningThekaTransoform		= mod:Warning({type = "spell", spellId = 11089, color = 1, legacyOption = "announce11089spell"})

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(11089) then
			warningThekaTransoform:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8600) and args:IsDestTypePlayer() and self:CheckDispelFilter("disease") then
			warningFeveredPlague:Show(args.destName)
		end
	end
end
