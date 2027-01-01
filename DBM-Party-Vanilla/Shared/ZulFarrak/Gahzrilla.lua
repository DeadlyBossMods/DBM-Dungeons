local mod	= DBM:NewMod(483, "DBM-Party-Vanilla", DBM:IsPostCata() and 15 or 20, 241)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7273)
mod:SetEncounterID(594)
mod:SetModelID(7271)
mod:SetZone(209)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 11836",
		"SPELL_CAST_SUCCESS 11902",
		"SPELL_AURA_APPLIED 11836"
	)

	--TODO, no indication she actually has a heal, only lightning bolt and throns
	local warningFreezeSolid			= mod:Warning({type = "target", spellId = 11836, color = 1, noFilter = true, legacyOption = "announce11836target"})
	local warningSlam					= mod:Warning({type = "spell", spellId = 11902, color = 1, legacyOption = "announce11902spell"})

	local timerFreezeSolidCD			= mod:NewAITimer(180, 11836, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerSlamCD					= mod:NewAITimer(180, 11902, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerFreezeSolidCD:Start(1-delay)
		timerSlamCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(11836) and args:IsSrcTypeHostile() then
			timerFreezeSolidCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(11902) and args:IsSrcTypeHostile() then
			warningSlam:Show()
			timerSlamCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(11836) and args:IsDestTypePlayer() then
			warningFreezeSolid:Show(args.destName)
		end
	end
end
