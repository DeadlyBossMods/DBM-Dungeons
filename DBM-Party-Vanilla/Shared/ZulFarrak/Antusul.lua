local mod	= DBM:NewMod(484, "DBM-Party-Vanilla", DBM:IsPostCata() and 15 or 20, 241)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(8127)
mod:SetEncounterID(595)
mod:SetModelID(7353)
mod:SetZone(209)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 11895 15982 4971 8376",
		"SPELL_CAST_SUCCESS 11894"
	)

	--TODO, Totems on shared timer?
	--TODO, tone down special warnings if they are too much. They might be more than people are used to/want in classic
	--Regular Warnings
	local warningEarthgrabTotem			= mod:Warning({type = "spell", spellId = 8376, color = 1, legacyOption = "announce8376spell"})
	local warningHealingWard			= mod:Warning({type = "spell", spellId = 4971, color = 3, legacyOption = "announce4971spell"})

	--Special Warnings
	local warnHealingWaveSelf			= mod:Warning({type = "interrupt", spellId = 11895, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn11895interrupt"})
	local warnHealingWaveAlly			= mod:Warning({type = "interrupt", spellId = 15982, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn15982interrupt"})
	local warnMinions					= mod:Warning({type = "switch", spellId = 11894, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn11894switch"})

	local timerHealingWaveSelfCD			= mod:NewAITimer(180, 11895, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerHealingWaveAllyCD			= mod:NewAITimer(180, 15982, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerMinionsCD					= mod:NewAITimer(180, 11894, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

	function mod:OnCombatStart(delay)
		timerHealingWaveSelfCD:Start(1-delay)
		timerHealingWaveAllyCD:Start(1-delay)
		timerMinionsCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(11895) then
			timerHealingWaveSelfCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHealingWaveSelf:Show(args.sourceName)
				warnHealingWaveSelf:Play("kickcast")
			end
		elseif args:IsSpell(15982) and args:IsSrcTypeHostile() then
			timerHealingWaveAllyCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHealingWaveAlly:Show(args.sourceName)
				warnHealingWaveAlly:Play("kickcast")
			end
		elseif args:IsSpell(8376) and args:IsSrcTypeHostile() then
			warningEarthgrabTotem:Show()
		elseif args:IsSpell(4971) and args:IsSrcTypeHostile() then
			warningHealingWard:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(11894) then
			warnMinions:Show()
			warnMinions:Play("killmob")
			timerMinionsCD:Start()
		end
	end
end
