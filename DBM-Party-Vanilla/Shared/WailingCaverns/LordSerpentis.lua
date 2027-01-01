local mod	= DBM:NewMod(479, "DBM-Party-Vanilla", DBM:IsPostCata() and 14 or 19, 240)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(3673)
mod:SetEncounterID(590)
mod:SetModelID(4215)
mod:SetZone(43)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8040 23381",
		"SPELL_AURA_APPLIED 8040"
	)

	--Regular Warnings
	local warningDruidSlumber			= mod:Warning({type = "target", spellId = 8040, color = 1, noFilter = true, legacyOption = "announce8040target"})
	local warningHealingTouch			= mod:Warning({type = "cast", spellId = 23381, color = 1, legacyOption = "announce23381cast"})

	--Special Warnings
	local warnDruidsSlumber			= mod:Warning({type = "interrupt", spellId = 8040, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn8040interrupt"})

	local timerDruidsSlumberCD			= mod:NewAITimer(180, 8040, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON..DBM_COMMON_L.MAGIC_ICON)
	local timerHealingTouchCD			= mod:NewAITimer(180, 23381, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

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

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8040) and args:IsDestTypePlayer() then
			warningDruidSlumber:Show(args.destName)
		end
	end
end
