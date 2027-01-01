local mod	= DBM:NewMod(427, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(12236)
mod:SetEncounterID(424)
mod:SetModelID(12334)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 7964"
	)

	local warningSmokeBomb				= mod:Warning({type = "spell", spellId = 7964, color = 1, legacyOption = "announce7964spell"})

	local timerSmokeBombCD				= mod:NewCDTimer(14.6, 7964, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
	--	timerSmokeBombCD:Start(1-delay)--Used near instant on pull
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(7964) and args:IsSrcTypeHostile() then
			warningSmokeBomb:Show()
			timerSmokeBombCD:Start()
		end
	end
end
