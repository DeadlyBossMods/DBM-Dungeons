local mod	= DBM:NewMod("DarkmasterGandling", "DBM-Party-Vanilla", DBM:IsPostCata() and 16 or 13)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(1853)
mod:SetEncounterID(mod:IsClassic() and 2801 or 463)
mod:SetModelID(11070)
mod:SetZone(289)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 17950"
	)

	local warningShadowPortal		= mod:Warning({type = "spell", spellId = 17950, color = 1, legacyOption = "announce17950spell"}) -- Target seems unreliable

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(17950) then
			warningShadowPortal:Show()
		end
	end
end
