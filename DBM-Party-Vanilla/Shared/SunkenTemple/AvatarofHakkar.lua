local mod	= DBM:NewMod(457, "DBM-Party-Vanilla", DBM:IsPostCata() and 12 or 17, 237)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(8443)
mod:SetEncounterID(492, 3583)--TODO: Verify 3583; may belong to a Forever version of the Season of Discovery Sunken Temple raid, not the dungeon.
mod:SetModelID(8053)
mod:SetZone(109)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 12889 12888",
		"SPELL_AURA_APPLIED 12889 12888"
	)

	local warningCurseofTongues			= mod:Warning({type = "target", spellId = 12889, color = 1, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce12889target"})
	local warningCauseInsanity			= mod:Warning({type = "target", spellId = 12888, color = 3, noFilter = true, legacyOption = "announce12888target"})

	local timerCurseofTonguesCD			= mod:NewAITimer(180, 12889, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerCauseInsanityCD			= mod:NewAITimer(180, 12888, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		timerCurseofTonguesCD:Start(1-delay)
		timerCauseInsanityCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12889) and not args:IsSrcTypePlayer() then
			timerCurseofTonguesCD:Start()
		elseif args:IsSpell(12888) then
			timerCauseInsanityCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(12889) and not args:IsSrcTypePlayer() then
			warningCurseofTongues:Show(args.destName)
		elseif args:IsSpell(12888) then
			warningCauseInsanity:Show(args.destName)
		end
	end
end
