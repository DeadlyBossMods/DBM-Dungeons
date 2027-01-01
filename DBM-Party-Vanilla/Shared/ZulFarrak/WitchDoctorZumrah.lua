local mod	= DBM:NewMod(486, "DBM-Party-Vanilla", DBM:IsPostCata() and 15 or 20, 241)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7271)
mod:SetEncounterID(597)
mod:SetModelID(6434)
mod:SetZone(209)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 12491 15245",
		"SPELL_CAST_SUCCESS 11086"
	)

	--Regular Warnings
	local warningWardZumrah				= mod:Warning({type = "spell", spellId = 11086, color = 1, legacyOption = "announce11086spell"})

	--Special Warnings
	local warnHealingWave			= mod:Warning({type = "interrupt", spellId = 12491, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12491interrupt"})
	local warnShadowBoltVolley		= mod:Warning({type = "interrupt", spellId = 15245, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn15245interrupt"})

	local timerWardZumrahCD				= mod:NewAITimer(180, 11086, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerHealingWaveCD			= mod:NewAITimer(180, 12491, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerShadowBoltVolleyCD		= mod:NewAITimer(180, 15245, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	function mod:OnCombatStart(delay)
		timerWardZumrahCD:Start(1-delay)
		timerHealingWaveCD:Start(1-delay)
		timerShadowBoltVolleyCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(12491) and args:IsSrcTypeHostile() then
			timerHealingWaveCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHealingWave:Show(args.sourceName)
				warnHealingWave:Play("kickcast")
			end
		elseif args:IsSpell(15245) and args:IsSrcTypeHostile() then
			timerShadowBoltVolleyCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnShadowBoltVolley:Show(args.sourceName)
				warnShadowBoltVolley:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(11086) then
			warningWardZumrah:Show()
			timerWardZumrahCD:Start()
		end
	end
end
