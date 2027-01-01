local mod	= DBM:NewMod(458, "DBM-Party-Vanilla", DBM:IsPostCata() and 12 or 17, 237)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(5710)--5711 Ogom the Wretched
mod:SetEncounterID(488, 3589)--TODO: Verify 3589; may belong to a Forever version of the Season of Discovery Sunken Temple raid, not the dungeon.
mod:SetModelID(6708)
mod:SetZone(109)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 12492 12468 8376 12471",
		"SPELL_CAST_SUCCESS 12479",
		"SPELL_AURA_APPLIED 12479 11639 12493",
		"SPELL_AURA_REMOVED 12479",
		"UNIT_DIED"
	)

	local warningHealingWave				= mod:Warning({type = "cast", spellId = 12492, color = 1, legacyOption = "announce12492cast"})
	local warningEarthgrabTotem				= mod:Warning({type = "spell", spellId = 8376, color = 1, legacyOption = "announce8376spell"})
	local warningFlamestrike				= mod:Warning({type = "cast", spellId = 12468, color = 1, legacyOption = "announce12468cast"})
	local warningHexofJammalan				= mod:Warning({type = "target", spellId = 12479, color = 1, noFilter = true, legacyOption = "announce12479target"})
	--Ogom
	--Regular Warnings
	local warningCurseofWeakness			= mod:Warning({type = "target", spellId = 12493, color = 1, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce12493target"})
	local warningShadowWordPain				= mod:Warning({type = "target", spellId = 11639, color = 1, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce11639target"})

	--Special Warnings
	local warnHexofJammalan				= mod:Warning({type = "you", spellId = 12479, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn12479you"})
	local yellHexofJammalan					= mod:NewYell(12479)
	local yellHexofJammalanFades			= mod:NewShortFadesYell(12479)--Requires BC and later, to distinquish 12479 vs 12480
	--Ogom
	local warnShadowBolt				= mod:Warning({type = "interrupt", spellId = 12471, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12471interrupt"})

	--local timerHealingWaveCD				= mod:NewAITimer(180, 12492, nil, nil, nil, 3)
	local timerEarthgrabTotemCD				= mod:NewAITimer(180, 8376, nil, nil, nil, 1)
	local timerHexofJammalanCD				= mod:NewAITimer(180, 12479, nil, nil, nil, 3)
	--Ogom
	local timerShadowBoltCD					= mod:NewAITimer(180, 12479, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	function mod:OnCombatStart(delay)
	--	timerHealingWaveCD:Start(1-delay)
		timerEarthgrabTotemCD:Start(1-delay)
		timerHexofJammalanCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(12492) and not args:IsSrcTypePlayer() then
			warningHealingWave:Show()
			--timerHealingWaveCD:Start()
		elseif args:IsSpell(12468) and not args:IsSrcTypePlayer() then
			warningFlamestrike:Show()
		elseif args:IsSpell(8376) and not args:IsSrcTypePlayer() then
			warningEarthgrabTotem:Show()
			timerEarthgrabTotemCD:Start()
		elseif args:IsSpell(12471) and not args:IsSrcTypePlayer() then
			timerShadowBoltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnShadowBolt:Show(args.sourceName)
				warnShadowBolt:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12479) then
			timerHexofJammalanCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(12479) then--12480 is debuff ID after initial 10 seconds
			if args:IsPlayer() then
				warnHexofJammalan:Show()
				warnHexofJammalan:Play("targetyou")
				yellHexofJammalan:Yell()
				if not self:IsClassic() then--Requires BC plus, to distinquish 12479 vs 12480
					yellHexofJammalanFades:Countdown(12479)--Valid in retail, in classic we can't tell what version of debuff is so disabled
				end
			else
				warningHexofJammalan:Show(args.destName)
			end
		elseif args:IsSpell(11639) and not args:IsSrcTypePlayer() then
			warningShadowWordPain:Show(args.destName)
		elseif args:IsSpell(12493) and not args:IsSrcTypePlayer() then
			warningCurseofWeakness:Show(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(12479) then
			if args:IsPlayer() then
				yellHexofJammalanFades:Cancel()
			end
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 5711 then--Ogom the Wretched
			timerShadowBoltCD:Stop()
		end
	end
end
