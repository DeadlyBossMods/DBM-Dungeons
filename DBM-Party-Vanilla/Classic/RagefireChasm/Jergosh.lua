local mod	= DBM:NewMod("Jergosh", "DBM-Party-Vanilla", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11518)
mod:SetEncounterID(2734)
mod:SetModelID(11429)
mod:SetZone(389)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 18267 20800",
		"SPELL_AURA_APPLIED 18267 20800"
	)

	local warningCurseofWeakness			= mod:Warning({type = "target", spellId = 18267, color = 1, noFilter = true, legacyOption = "announce18267target"})
	local warningImmolate					= mod:Warning({type = "target", spellId = 20800, color = 1, optionDefault = "Healer|RemoveMagic", noFilter = true, legacyOption = "announce20800target"})

	local timerCurseofWeaknessCD			= mod:NewAITimer(180, 18267, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerImmolateCD					= mod:NewAITimer(180, 20800, nil, "Healer|RemoveMagic", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)

	function mod:OnCombatStart(delay)
		timerCurseofWeaknessCD:Start(1-delay)
		timerImmolateCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(18267) and args:IsSrcTypeHostile() then
			timerCurseofWeaknessCD:Start()
		elseif args:IsSpell(20800) and args:IsSrcTypeHostile() then
			timerImmolateCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(18267) and args:IsDestTypePlayer() then
			warningCurseofWeakness:Show(args.destName)
		elseif args:IsSpell(20800) and args:IsDestTypePlayer() then
			warningImmolate:Show(args.destName)
		end
	end
end
