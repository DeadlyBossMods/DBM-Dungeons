local mod	= DBM:NewMod("MrSmite", "DBM-Party-Vanilla", DBM:IsRetail() and 18 or 5)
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
mod:SetCreatureID(646)
mod:SetEncounterID(2970, 2745)--Retail Encounter ID (2745 is Forever)
mod:SetModelID(2026)
mod:SetZone(36)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 6432",
		"SPELL_AURA_APPLIED 6435 6264"
	)

	local warningSmiteSlam		= mod:Warning({type = "target", spellId = 6435, color = 1, noFilter = true, legacyOption = "announce6435target"})
	local warningNimbleReflexes	= mod:Warning({type = "target", spellId = 6264, color = 1, noFilter = true, legacyOption = "announce6264target"})

	local timerSmiteStomp		= mod:NewBuffFadesTimer(10, 6432, nil, nil, nil, 2)

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(6432) then
			timerSmiteStomp:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(6435) then
			warningSmiteSlam:Show(args.destName)
		elseif args:IsSpell(6264) then
			warningNimbleReflexes:Show(args.destName)
		end
	end
end
