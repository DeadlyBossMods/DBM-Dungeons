local mod	= DBM:NewMod(473, "DBM-Party-Vanilla", DBM:IsPostCata() and 13 or 18, 239)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(2748)
mod:SetEncounterID(554)
mod:SetModelID(5988)
mod:SetZone(70)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 10252 10258",
		"SPELL_CAST_SUCCESS 6524"
	)

	local warningAwakenEarthenGuardians		= mod:Warning({type = "spell", spellId = 10252, color = 1, legacyOption = "announce10252spell"})
	local warningAwakenVaultWarder			= mod:Warning({type = "spell", spellId = 10258, color = 1, legacyOption = "announce10258spell"})
	local warningGroundTremor				= mod:Warning({type = "spell", spellId = 6524, color = 2, legacyOption = "announce6524spell"})

	local timerAwakenEarthenGuardiansCD		= mod:NewAITimer(180, 10252, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerGroundTremorCD				= mod:NewAITimer(180, 6524, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerAwakenEarthenGuardiansCD:Start(1-delay)
		timerGroundTremorCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(10252) then
			warningAwakenEarthenGuardians:Show()
			timerAwakenEarthenGuardiansCD:Start()
		elseif args:IsSpell(10258) then
			warningAwakenVaultWarder:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(6524) then
			warningGroundTremor:Show()
			timerGroundTremorCD:Start()
		end
	end
end
