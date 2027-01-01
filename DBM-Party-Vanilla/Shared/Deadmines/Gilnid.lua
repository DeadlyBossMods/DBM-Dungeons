local mod	= DBM:NewMod("Gilnid", "DBM-Party-Vanilla", DBM:IsRetail() and 18 or 5)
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
mod:SetCreatureID(1763)
mod:SetEncounterID(2969, 2743)--Retail Encounter ID (2743 is Forever)
mod:SetModelID(7124)
mod:SetZone(36)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 5213",
		"SPELL_AURA_APPLIED 5213"
	)

	local warningMoltenMetal	= mod:Warning({type = "target", spellId = 5213, color = 1, noFilter = true, legacyOption = "announce5213target"})

	local timerMoltenMetalCD	= mod:NewAITimer(180, 5213, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		timerMoltenMetalCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(5213) then
			timerMoltenMetalCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(5213) then
			warningMoltenMetal:Show(args.destName)
		end
	end
end
