local mod	= DBM:NewMod(472, "DBM-Party-Vanilla", DBM:IsPostCata() and 13 or 18, 239)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4854)
mod:SetEncounterID(553)
mod:SetModelID(11165)
mod:SetZone(70)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8292 12167",
		"SPELL_CAST_SUCCESS 6742",
		"SPELL_AURA_APPLIED 6742 9906 3636"
	)

	--Regular Warnings
	local warningBloodlust				= mod:Warning({type = "target", spellId = 6742, color = 2, noFilter = true, legacyOption = "announce6742target"})
	local warningReflection				= mod:Warning({type = "target", spellId = 9906, color = 3, noFilter = true, legacyOption = "announce9906target"})
	local warningCrystallineSlumber		= mod:Warning({type = "target", spellId = 3636, color = 3, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce3636target"})

	--Special Warnings
	local warnChainBolt				= mod:Warning({type = "interrupt", spellId = 8292, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn8292interrupt"})
	local warnLightningBolt			= mod:Warning({type = "interrupt", spellId = 12167, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12167interrupt"})

	local timerChainBoltCD				= mod:NewAITimer(180, 8292, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerLightningBoltCD			= mod:NewAITimer(180, 12167, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerBloodlustCD				= mod:NewAITimer(180, 6742, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)

	function mod:OnCombatStart(delay)
		timerChainBoltCD:Start(1-delay)
		timerLightningBoltCD:Start(1-delay)
		timerBloodlustCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8292) and args:IsSrcTypeHostile() then
			timerChainBoltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnChainBolt:Show(args.sourceName)
				warnChainBolt:Play("kickcast")
			end
		elseif args:IsSpell(12167) and args:IsSrcTypeHostile() then
			timerLightningBoltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnLightningBolt:Show(args.sourceName)
				warnLightningBolt:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(6742) and args:IsSrcTypeHostile() then
			timerBloodlustCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(6742) and args:IsDestTypeHostile() then
			warningBloodlust:Show(args.destName)
		elseif args:IsSpell(9906) then
			warningReflection:Show(args.destName)
		elseif args:IsSpell(3636) then
			warningCrystallineSlumber:Show(args.destName)
		end
	end
end
