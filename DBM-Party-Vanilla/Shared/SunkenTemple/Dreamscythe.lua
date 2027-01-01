local mod	= DBM:NewMod("Dreamscythe", "DBM-Party-Vanilla", DBM:IsPostCata() and 12 or 17)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(5721)
mod:SetEncounterID(486, 3588)--TODO: Verify 3588; may belong to a Forever version of the Season of Discovery Sunken Temple raid, not the dungeon.
mod:SetModelID(7553)
mod:SetZone(109)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 12882 12884"
	)

	--TODO, Change timers to sourcename timers when not AI
	local warnWingFlap						= mod:Warning({type = "spell", spellId = 12882, color = 1, legacyOption = "announce12882spell"})
	local warnAcidBreath					= mod:Warning({type = "spell", spellId = 12884, color = 1, legacyOption = "announce12884spell"})

	local timerWingFlapCD					= mod:NewAITimer(180, 12882, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerAcidBreathCD					= mod:NewAITimer(180, 12884, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerWingFlapCD:Start(1-delay)
		timerAcidBreathCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12882) then
			warnWingFlap:Show()
			timerWingFlapCD:Start()
		elseif args:IsSpell(12884) then
			warnAcidBreath:Show()
			timerAcidBreathCD:Start()
		end
	end
end
