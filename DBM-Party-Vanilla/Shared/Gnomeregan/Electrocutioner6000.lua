local mod	= DBM:NewMod(421, "DBM-Party-Vanilla", DBM:IsPostCata() and 4 or 7, 231)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(6235)
mod:SetEncounterID(mod:IsClassic() and 2770 or 380)
mod:SetModelID(6915)
mod:SetZone(90)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 11082 11085",
		"SPELL_CAST_SUCCESS 11084"
	)

	--Regular Warnings
	local warningShock				= mod:Warning({type = "spell", spellId = 11084, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce11084spell"})

	--Special Warnings
	local warnMegavolt			= mod:Warning({type = "interrupt", spellId = 11082, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn11082interrupt"})
	local warnChainBolt			= mod:Warning({type = "interrupt", spellId = 11085, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn11085interrupt"})

	local timerMegavoltCD			= mod:NewAITimer(180, 11082, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerChainBoltCD			= mod:NewAITimer(180, 11085, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerShockCD				= mod:NewAITimer(180, 11084, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerMegavoltCD:Start(1-delay)
		timerChainBoltCD:Start(1-delay)
		timerShockCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(11082) then
			timerMegavoltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnMegavolt:Show(args.sourceName)
				warnMegavolt:Play("kickcast")
			end
		elseif args:IsSpell(11085) then
			timerChainBoltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnChainBolt:Show(args.sourceName)
				warnChainBolt:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(11084) then
			warningShock:Show()
			timerShockCD:Start()
		end
	end
end
