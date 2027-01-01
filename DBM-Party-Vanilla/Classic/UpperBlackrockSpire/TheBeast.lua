local mod	= DBM:NewMod("TheBeast", "DBM-Party-Vanilla", DBM:IsCata() and 18 or 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10430)
mod:SetEncounterID(3068)
mod:SetZone(229)
mod:SetModelID(10193)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 14100"
	)

	local warnRoar		= mod:Warning({type = "spell", spellId = 14100, color = 1, legacyOption = "announce14100spell"})

	local timerRoarCD		= mod:NewAITimer(180, 14100, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerRoarCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(14100) then
			warnRoar:Show()
			timerRoarCD:Start()
	    end
	end
end
