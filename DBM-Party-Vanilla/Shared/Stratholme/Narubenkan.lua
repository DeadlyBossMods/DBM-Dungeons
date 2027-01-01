local mod	= DBM:NewMod(452, "DBM-Party-Vanilla", DBM:IsPostCata() and 10 or 16, 236)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10437)
mod:SetEncounterID(480)
mod:SetModelID(9793)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 17235",
		"SPELL_CAST_SUCCESS 6016",
		"SPELL_AURA_APPLIED 6016"
	)

	--TODO, add https://www.wowhead.com/spell=4962/encasing-webs if annoying enough
	local warningRaiseUndeadScarab		= mod:Warning({type = "spell", spellId = 17235, color = 1, legacyOption = "announce17235spell"})
	local warningPierceArmor			= mod:Warning({type = "target", spellId = 6016, color = 1, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce6016target"})

	local timerRaiseUndeadScarabCD		= mod:NewAITimer(180, 17235, nil, nil, nil, 1)
	local timerPierceArmorCD			= mod:NewAITimer(180, 6016, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerRaiseUndeadScarabCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(17235) then
			warningRaiseUndeadScarab:Show()
			timerRaiseUndeadScarabCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(6016) then
			timerPierceArmorCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(6016) then
			warningPierceArmor:Show(args.destName)
		end
	end
end
