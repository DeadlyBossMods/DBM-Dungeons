local mod	= DBM:NewMod("DeathSpeakerJargba", "DBM-Party-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4428)
mod:SetEncounterID(2775)
mod:SetModelID(4644)
mod:SetZone(47)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 14515",
		"SPELL_CAST_SUCCESS 14515",
		"SPELL_AURA_APPLIED 14515"
	)

	local warningMCCast			= mod:Warning({type = "cast", spellId = 14515, color = 2, legacyOption = "announce14515cast"})
	local warningMC				= mod:Warning({type = "target", spellId = 14515, color = 3, optionDefault = false, optionVersion = 2, noFilter = true, legacyOption = "announce14515target2"})--Don't want to announce the MC cast AND the target, 2 second apart warnings for same thing is not agreeable in classic (by default)

	local timerMCCD				= mod:NewAITimer(180, 14515, nil, nil, nil, 3)--Uses success, because start can be interrupted by CC, evem though normal interrupts don't work, but boss recasts immediately on CC break

	function mod:OnCombatStart(delay)
		--timerMCCD:Start(6-delay)--Cast Start
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(14515) then
			warningMCCast:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(14515) then
			timerMCCD:Start()--From Success to start when final, but while AI, success to success :\
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(14515) then
			warningMC:Show(args.destName)
		end
	end
end
