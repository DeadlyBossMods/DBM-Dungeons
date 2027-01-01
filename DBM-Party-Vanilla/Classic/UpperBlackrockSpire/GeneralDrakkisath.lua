local mod	= DBM:NewMod("GeneralDrakkisath", "DBM-Party-Vanilla", DBM:IsCata() and 18 or 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10363)
mod:SetEncounterID(3069)
mod:SetZone(229)
mod:SetModelID(10115)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 16805",
		"SPELL_AURA_REMOVED 16805"
	)

	local warnConflagration		= mod:Warning({type = "target", spellId = 16805, color = 1, noFilter = true, legacyOption = "announce16805target"})

	local timerConflagration	= mod:NewTargetTimer(10, 16805, nil, nil, nil, 3)

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(16805) then
			warnConflagration:Show(args.destName)
			timerConflagration:Start(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(16805) then
			timerConflagration:Stop(args.destName)
		end
	end
end
