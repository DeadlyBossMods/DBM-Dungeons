local mod	= DBM:NewMod("MordreshFireEye", "DBM-Party-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7357)
mod:SetEncounterID(2782)
mod:SetModelID(8055)
mod:SetZone(129)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 12466",
		"SPELL_CAST_SUCCESS 12470"
	)

	--Regular Warnings
	local warningFireNova			= mod:Warning({type = "spell", spellId = 12470, color = 1, legacyOption = "announce12470spell"})

	--Special Warnings
	local warnFireball			= mod:Warning({type = "interrupt", spellId = 12466, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12466interrupt"})

	local timerFireballCD			= mod:NewAITimer(180, 12466, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerFireNovaCD			= mod:NewAITimer(180, 12470, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)

	function mod:OnCombatStart(delay)
		timerFireballCD:Start(1-delay)
		timerFireNovaCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(12466) and args:IsSrcTypeHostile() then
			timerFireballCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFireball:Show(args.sourceName)
				warnFireball:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12470) then
			warningFireNova:Show()
			timerFireNovaCD:Start()
		end
	end
end
