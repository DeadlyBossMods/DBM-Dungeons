local mod	= DBM:NewMod(470, "DBM-Party-Vanilla", DBM:IsPostCata() and 13 or 18, 239)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7206)
mod:SetEncounterID(551)
mod:SetModelID(10798)
mod:SetZone(70)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 10132 10094"
	)

	local warningSandStorms				= mod:Warning({type = "spell", spellId = 10132, color = 1, legacyOption = "announce10132spell"})

	local timerSandStormsCD				= mod:NewAITimer(180, 10132, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		timerSandStormsCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(10132, 10094) then
			warningSandStorms:Show()
			timerSandStormsCD:Start()
		end
	end
end
