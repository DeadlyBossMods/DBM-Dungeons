local mod	= DBM:NewMod(453, "DBM-Party-Vanilla", DBM:IsPostCata() and 10 or 16, 236)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10438)
mod:SetEncounterID(481)
mod:SetModelID(10546)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 16869",
		"SPELL_AURA_APPLIED 16869"
	)

	local warningIceTomb				= mod:Warning({type = "target", spellId = 16869, color = 2, noFilter = true, legacyOption = "announce16869target"})

	local timerIceTombCD				= mod:NewAITimer(180, 16869, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)

	function mod:OnCombatStart(delay)
		timerIceTombCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(16869) then
			timerIceTombCD:Start()
		end
	end


	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(16869) then
			warningIceTomb:Show(args.destName)
		end
	end
end
