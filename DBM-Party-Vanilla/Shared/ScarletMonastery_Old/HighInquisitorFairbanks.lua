local mod	= DBM:NewMod("Fairbanks", "DBM-Party-Vanilla", DBM:IsPostCata() and 17 or 12)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4542)
mod:SetEncounterID(449)
mod:SetModelID(2605)
mod:SetZone(189)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 8282"
	)

	local warningCurseofBlood			= mod:Warning({type = "target", spellId = 8282, color = 1, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce8282target"})

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8282) then
			warningCurseofBlood:Show(args.destName)
		end
	end
end
