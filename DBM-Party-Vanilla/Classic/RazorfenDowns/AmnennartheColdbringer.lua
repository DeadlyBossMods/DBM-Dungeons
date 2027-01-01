local mod	= DBM:NewMod("AmnennartheColdbringer", "DBM-Party-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7358)
mod:SetEncounterID(2785)
mod:SetModelID(7971)
mod:SetZone(129)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 12675",
		"SPELL_CAST_SUCCESS 13009 12642"
	)

	--TODO, check/fix frostbolt spellId
	--Regular Warnings
	local warningAmnennarsWrath			= mod:Warning({type = "spell", spellId = 13009, color = 1, legacyOption = "announce13009spell"})

	--Special Warnings
	local warnFrostbolt				= mod:Warning({type = "interrupt", spellId = 12675, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12675interrupt"})
	local warnFrostSpectres			= mod:Warning({type = "switch", spellId = 13322, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn13322switch"})

	local timerAmnennarsWrathCD			= mod:NewAITimer(180, 13009, nil, nil, nil, 2)
	local timerFrostboltCD				= mod:NewAITimer(180, 12675, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON..DBM_COMMON_L.MAGIC_ICON)
	local timerSummonFrostSpectresCD	= mod:NewAITimer(180, 13322, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

	function mod:OnCombatStart(delay)
		timerAmnennarsWrathCD:Start(1-delay)
		timerFrostboltCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(12675) and args:IsSrcTypeHostile()  then
			timerFrostboltCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFrostbolt:Show(args.sourceName)
				warnFrostbolt:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(13009) then
			warningAmnennarsWrath:Show()
			timerAmnennarsWrathCD:Start()
		elseif args:IsSpell(12642) then
			warnFrostSpectres:Show()
			warnFrostSpectres:Play("killmob")
			timerSummonFrostSpectresCD:Start()
		end
	end
end
