local mod	= DBM:NewMod("RhahkZor", "DBM-Party-Vanilla", DBM:IsRetail() and 18 or 5)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "timewalker"
else
	mod.statTypes = "normal"
end

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(644)
mod:SetEncounterID(2967, 2741)--Retail Encounter ID (2741 is Forever)
mod:SetModelID(14403)
mod:SetZone(36)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 6304",
		"SPELL_AURA_APPLIED 6304"
	)

	local warningSlam			= mod:Warning({type = "target", spellId = 6304, color = 1, noFilter = true, legacyOption = "announce6304target"})

	local timerSlamCD			= mod:NewAITimer(180, 6304, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerSlamCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(6304) then
			timerSlamCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(6304) then
			warningSlam:Show(args.destName)
		end
	end
end
