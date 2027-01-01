local mod	= DBM:NewMod("Taragaman", "DBM-Party-Vanilla", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11520)
mod:SetEncounterID(2733)
mod:SetModelID(7970)
mod:SetZone(389)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 18072 11970"
	)

	local warningUppercut			= mod:Warning({type = "spell", spellId = 18072, color = 2, optionDefault = "Tank", optionVersion = 2, legacyOption = "announce18072spell2"})
	local warningFireNova			= mod:Warning({type = "spell", spellId = 11970, color = 2, legacyOption = "announce11970spell"})

	local timerUppercutCD			= mod:NewAITimer(180, 18072, nil, "Tank", 2, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerFireNovaCD			= mod:NewAITimer(180, 11970, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)

	function mod:OnCombatStart(delay)
		timerUppercutCD:Start(1-delay)
		timerFireNovaCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(18072) then
			warningUppercut:Show()
			timerUppercutCD:Start()
		elseif args:IsSpell(11970) then
			warningFireNova:Show()
			timerFireNovaCD:Start()
		end
	end
end
