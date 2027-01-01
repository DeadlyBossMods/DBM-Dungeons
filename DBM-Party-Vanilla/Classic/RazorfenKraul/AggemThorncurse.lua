local mod	= DBM:NewMod("AggemThorncurse", "DBM-Party-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4424)
mod:SetEncounterID(2774)
mod:SetModelID(6097)
mod:SetZone(47)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 14900",
		"SPELL_CAST_SUCCESS 8286"
	)

	--Regular Warnings
	local warningSummonBoar		= mod:Warning({type = "spell", spellId = 8286, color = 1, legacyOption = "announce8286spell"})

	--Special Warnings
	local warnHeal			= mod:Warning({type = "interrupt", spellId = 14900, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn14900interrupt"})

	local timerSummonBoarCD		= mod:NewAITimer(180, 8286, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerHealCD			= mod:NewAITimer(180, 14900, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	function mod:OnCombatStart(delay)
		--timerSummonBoarCD:Start(7-delay)
		--timerHealCD:Start(9.5-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(14900) and args:IsSrcTypeHostile() then
			timerHealCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHeal:Show(args.sourceName)
				warnHeal:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(8286) then
			warningSummonBoar:Show()
			timerSummonBoarCD:Start()
		end
	end
end
