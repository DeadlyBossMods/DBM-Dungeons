local mod	= DBM:NewMod(446, "DBM-Party-Vanilla", DBM:IsPostCata() and 10 or 16, 236)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10997)
mod:SetEncounterID(475)
mod:SetModelID(10674)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 17279"
	)

	--TODO, see if adds are actually every 5 seconds, if so, leave announce off by default
	local warningSummonRisenRifleman		= mod:Warning({type = "spell", spellId = 17279, color = 1, optionDefault = false, legacyOption = "announce17279spell"})

	local timerSummonRisenRiflemanCD		= mod:NewAITimer(180, 17279, nil, nil, nil, 1)

	function mod:OnCombatStart(delay)
		timerSummonRisenRiflemanCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(17279) then
			warningSummonRisenRifleman:Show()
			timerSummonRisenRiflemanCD:Start()
		end
	end
end
