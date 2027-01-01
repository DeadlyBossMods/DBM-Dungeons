local mod	= DBM:NewMod(418, "DBM-Party-Vanilla", DBM:IsPostCata() and 4 or 7, 231)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(6229)
mod:SetEncounterID(mod:IsClassic() and 2771 or 381)
mod:SetModelID(6774)
mod:SetZone(90)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 10887 8374"
	)

	local warnCrowdPummel			= mod:Warning({type = "spell", spellId = 10887, color = 2, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn10887spell"})

	local timerCrowdPummelCD			= mod:NewAITimer(180, 10887, nil, nil, nil, 2)

	local timerArcingSmashD				= mod:NewAITimer(180, 8374, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerCrowdPummelCD:Start(1-delay)
		timerArcingSmashD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(10887) then
			warnCrowdPummel:Show()
			warnCrowdPummel:Play("carefly")
			timerCrowdPummelCD:Start()
		elseif args:IsSpell(8374) then
			timerArcingSmashD:Start()
		end
	end
end
