local mod	= DBM:NewMod(430, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(13596)
mod:SetEncounterID(428)
mod:SetModelID(13589)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 16495"
	)

	--Puncture too random, and not important enough, so removed. Fatal bite was never seen?
	local warningFatalBite				= mod:Warning({type = "spell", spellId = 16495, color = 2, legacyOption = "announce16495spell"})

	local timerFatalBiteCD				= mod:NewAITimer(180, 16495, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerFatalBiteCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(16495) then
			warningFatalBite:Show()
			timerFatalBiteCD:Start()
		end
	end
end
