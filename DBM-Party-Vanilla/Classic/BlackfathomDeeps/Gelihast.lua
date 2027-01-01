local mod	= DBM:NewMod("Gelihast", "DBM-Party-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(6243)
mod:SetEncounterID(2763, 2914)--2914 is Forever
mod:SetModelID(1773)
mod:SetZone(48)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 6533",
		"SPELL_AURA_APPLIED 6533"
	)

	local warningNet			= mod:Warning({type = "target", spellId = 6533, color = 1, noFilter = true, legacyOption = "announce6533target"})

	local timerNetCD			= mod:NewAITimer(180, 6533, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerNetCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(6533) then
			timerNetCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(6533) then
			warningNet:Show(args.destName)
		end
	end
end
