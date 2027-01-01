local mod	= DBM:NewMod("GhamooRa", "DBM-Party-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4887)
mod:SetEncounterID(2761, 2916)--2916 is Forever
mod:SetModelID(5027)
mod:SetZone(48)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 5568"
	)

	local warningTrample			= mod:Warning({type = "spell", spellId = 5568, color = 1, legacyOption = "announce5568spell"})

	local timerTrampleCD			= mod:NewAITimer(180, 5568, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		timerTrampleCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(5568) then
			warningTrample:Show()
			timerTrampleCD:Start()
		end
	end
end
