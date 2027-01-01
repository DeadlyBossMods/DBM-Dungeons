local mod	= DBM:NewMod(463, "DBM-Party-Vanilla", DBM:IsPostCata() and 12 or 17, 237)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(5709)
mod:SetEncounterID(493, 3584)--TODO: Verify 3584; may belong to a Forever version of the Season of Discovery Sunken Temple raid, not the dungeon.
mod:SetModelID(7806)
mod:SetZone(109)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 12890 12533 24375",
		"SPELL_AURA_APPLIED 12890"
	)

	local warningDeepSlumber			= mod:Warning({type = "target", spellId = 12890, color = 1, noFilter = true, legacyOption = "announce12890target"})
	local warningAcidBreath				= mod:Warning({type = "spell", spellId = 12533, color = 1, legacyOption = "announce12533spell"})
	local warningWarStomp				= mod:Warning({type = "spell", spellId = 24375, color = 1, legacyOption = "announce24375spell"})

	local timerDeepSlumberCD			= mod:NewAITimer(180, 12890, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerAcidBreathCD				= mod:NewAITimer(180, 12533, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerWarStompCD				= mod:NewAITimer(180, 24375, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerDeepSlumberCD:Start(1-delay)
		timerAcidBreathCD:Start(1-delay)
		timerWarStompCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12890) then
			timerDeepSlumberCD:Start()
		elseif args:IsSpell(12533) then
			warningAcidBreath:Show()
			timerAcidBreathCD:Start()
		elseif args:IsSpell(24375) then
			warningWarStomp:Show()
			timerWarStompCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(12890) then
			warningDeepSlumber:Show(args.destName)
		end
	end
end
