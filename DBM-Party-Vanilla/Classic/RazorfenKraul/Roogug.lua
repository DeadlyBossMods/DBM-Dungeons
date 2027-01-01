local mod	= DBM:NewMod("Roogug", "DBM-Party-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(6168)
mod:SetEncounterID(2773)
mod:SetModelID(6110)
mod:SetZone(47)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 8270"
	)

	--Rumbler spawned on engage
	local warningSummonEarthRumbler		= mod:Warning({type = "spell", spellId = 8270, color = 1, legacyOption = "announce8270spell"})

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(8270) then
			warningSummonEarthRumbler:Show()
		end
	end
end
