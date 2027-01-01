local mod	= DBM:NewMod(475, "DBM-Party-Vanilla", DBM:IsPostCata() and 14 or 19, 240)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(3669)
mod:SetEncounterID(586)
mod:SetModelID(4213)
mod:SetZone(43)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8040 23381",
		"SPELL_CAST_SUCCESS 7965 17330",
		"SPELL_AURA_APPLIED 8040 17330"
	)

	--Regular Warnings
	local warningDruidSlumber			= mod:Warning({type = "target", spellId = 8040, color = 1, noFilter = true, legacyOption = "announce8040target"})
	local warningHealingTouch			= mod:Warning({type = "cast", spellId = 23381, color = 1, legacyOption = "announce23381cast"})
	local warningPoison					= mod:Warning({type = "target", spellId = 17330, color = 1, optionDefault = "RemovePoison", noFilter = true, legacyOption = "announce17330target"})

	--Special Warnings
	local warnDruidsSlumber			= mod:Warning({type = "interrupt", spellId = 8040, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn8040interrupt"})

	local timerDruidsSlumberCD			= mod:NewAITimer(180, 8040, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON..DBM_COMMON_L.MAGIC_ICON)
	local timerHealingTouchCD			= mod:NewAITimer(180, 23381, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerPoisonCD					= mod:NewAITimer(180, 23381, nil, "RemovePoison", nil, 5, nil, DBM_COMMON_L.POISON_ICON)

	function mod:OnCombatStart(delay)
		timerDruidsSlumberCD:Start(1-delay)
		timerHealingTouchCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8040) and args:IsSrcTypeHostile() then
			timerDruidsSlumberCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnDruidsSlumber:Show(args.sourceName)
				warnDruidsSlumber:Play("kickcast")
			end
		elseif args:IsSpell(23381) and args:IsSrcTypeHostile() then
			warningHealingTouch:Show()
			timerHealingTouchCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(7965) then
			timerDruidsSlumberCD:Stop()
			timerHealingTouchCD:Stop()
			timerPoisonCD:Start(1)
		elseif args:IsSpell(17330) and args:IsSrcTypeHostile() then
			timerPoisonCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8040) and args:IsDestTypePlayer() then
			warningDruidSlumber:Show(args.destName)
		elseif args:IsSpell(17330) and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") then
			warningPoison:Show(args.destName)
		end
	end
end
