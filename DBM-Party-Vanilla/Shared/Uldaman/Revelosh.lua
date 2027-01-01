local mod	= DBM:NewMod(467, "DBM-Party-Vanilla", DBM:IsPostCata() and 13 or 18, 239)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(6910)
mod:SetEncounterID(547)
mod:SetModelID(5945)
mod:SetZone(70)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 16006 15801"
	)

	local warnChainLightning			= mod:Warning({type = "interrupt", spellId = 16006, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn16006interrupt"})
	local warnLightningBolt				= mod:Warning({type = "interrupt", spellId = 15801, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn15801interrupt"})

	local timerChainLightningCD				= mod:NewAITimer(180, 16006, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerLightningBoltCD				= mod:NewAITimer(180, 15801, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	function mod:OnCombatStart(delay)
		timerChainLightningCD:Start(1-delay)
		timerLightningBoltCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(16006) and args:IsSrcTypeHostile() then
			timerChainLightningCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnChainLightning:Show(args.sourceName)
				warnChainLightning:Play("kickcast")
			end
		elseif args:IsSpell(15801) and args:IsSrcTypeHostile() then
			timerLightningBoltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnLightningBolt:Show(args.sourceName)
				warnLightningBolt:Play("kickcast")
			end
		end
	end
end
