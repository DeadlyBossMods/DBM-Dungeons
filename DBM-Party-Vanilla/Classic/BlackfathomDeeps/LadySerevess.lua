local mod	= DBM:NewMod("LadySerevess", "DBM-Party-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4831)
mod:SetEncounterID(2762, 2915)--2915 is Forever
mod:SetModelID(4979)
mod:SetZone(48)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 246",
		"SPELL_AURA_APPLIED 246"
	)

	local warningSlow			= mod:Warning({type = "target", spellId = 246, color = 1, noFilter = true, legacyOption = "announce246target"})

	local timerSlowCD			= mod:NewAITimer(180, 246, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)

	function mod:OnCombatStart(delay)
		timerSlowCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(246) and args:IsSrcTypeHostile() then
			timerSlowCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(246) and args:IsDestTypePlayer() then
			warningSlow:Show(args.destName)
		end
	end
end
