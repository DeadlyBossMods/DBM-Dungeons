local mod	= DBM:NewMod(423, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(13282)
mod:SetEncounterID(422)
mod:SetModelID(11172)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 10966 21707"
	)

	--TODO, spawns affect uppercut timer?
	local warningSpawns					= mod:Warning({type = "spell", spellId = 21707, color = 1, legacyOption = "announce21707spell"})
	local warningUppercut				= mod:Warning({type = "spell", spellId = 10966, color = 1, legacyOption = "announce10966spell"})

	local timerSpawnsCD					= mod:NewAITimer(180, 21707, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerUppercutCD				= mod:NewAITimer(180, 10966, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerSpawnsCD:Start(1-delay)--6
		timerUppercutCD:Start(1-delay)--18
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(10966) then
			warningUppercut:Show()
			timerUppercutCD:Start()
		elseif args:IsSpell(21707) then
			warningSpawns:Show()
			timerSpawnsCD:Start()
		end
	end
end
