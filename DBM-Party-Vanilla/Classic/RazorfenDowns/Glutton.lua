local mod	= DBM:NewMod("Glutton", "DBM-Party-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(8567)
mod:SetEncounterID(2784)
mod:SetModelID(7864)
mod:SetZone(129)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 12795"
	)

	--TODO, add Disease Cloud when data is known
	local warningEnrage					= mod:Warning({type = "spell", spellId = 12795, color = 1, legacyOption = "announce12795spell"})

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12795) and args:IsSrcTypeHostile() then
			warningEnrage:Show()
		end
	end
end
