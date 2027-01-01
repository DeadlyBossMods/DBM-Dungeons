local mod	= DBM:NewMod("BloodmageThalnos", "DBM-Party-Vanilla", DBM:IsPostCata() and 17 or 12)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4543)
mod:SetEncounterID(mod:IsClassic() and 2779 or mod:IsRetail() and 2818 or 445)--445 in TBC and Wrath
mod:SetModelID(11396)
mod:SetZone(189)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8814",
		"SPELL_CAST_SUCCESS 12470"
	)

	--TODO, still can't use CD timer yet because only have initial timers from a single log, Fire nova timer too variable (8.5, 21 wtf?) to be useful
	local warningFlameSpike				= mod:Warning({type = "spell", spellId = 8814, color = 1, legacyOption = "announce8814spell"})
	local warningFireNova				= mod:Warning({type = "spell", spellId = 12470, color = 1, legacyOption = "announce12470spell"})

	local timerFlameSpikeCD				= mod:NewAITimer(180, 8814, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		--timerFlameSpikeCD:Start(15.8-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8814) then
			warningFlameSpike:Show()
			timerFlameSpikeCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12470) then
			warningFireNova:Show()
		end
	end
end
