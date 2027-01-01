local mod	= DBM:NewMod("ArchmageArugal", "DBM-Party-Vanilla", 14)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4275)
mod:SetEncounterID(2755)
mod:SetZone(33)
mod:SetModelID(2353)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 7621 7587",
		"SPELL_AURA_APPLIED 7621"
	)

	local warningArugalsCurse			= mod:Warning({type = "target", spellId = 7621, color = 1, noFilter = true, legacyOption = "announce7621target"})
	local warningShadowPort				= mod:Warning({type = "spell", spellId = 7587, color = 1, legacyOption = "announce7587spell"})

	local timerArugalsCurseCD			= mod:NewAITimer(180, 7621, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerShadowPortCD				= mod:NewAITimer(180, 7587, nil, nil, nil, 6)

	function mod:OnCombatStart(delay)
		timerArugalsCurseCD:Start(1-delay)
		timerShadowPortCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(7621) then
			timerArugalsCurseCD:Start()
		elseif args:IsSpell(7587) then
			warningShadowPort:Show()
			timerShadowPortCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(7621) then
			warningArugalsCurse:Show(args.destName)
		end
	end
end
