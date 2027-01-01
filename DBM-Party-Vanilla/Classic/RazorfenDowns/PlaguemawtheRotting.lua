local mod	= DBM:NewMod("PlaguemawtheRotting", "DBM-Party-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7356)
mod:SetEncounterID(2781)
mod:SetModelID(6124)
mod:SetZone(129)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 12946",
		"SPELL_AURA_APPLIED 12946 11442"
	)

	--Regular Warnings
	local warningWitheredTouch			= mod:Warning({type = "target", spellId = 11442, color = 1, optionDefault = "RemoveDisease", noFilter = true, legacyOption = "announce11442target"})

	--Special Warnings
	local warnPutridStench			= mod:Warning({type = "dispel", spellId = 12946, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn12946dispel"})

	local timerPutridStenchCD			= mod:NewAITimer(180, 12946, nil, nil, nil, 5, nil, DBM_COMMON_L.DISEASE_ICON)

	function mod:OnCombatStart(delay)
		timerPutridStenchCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12946) then
			timerPutridStenchCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(12946) and self:CheckDispelFilter("disease") then
			warnPutridStench:Show(args.destName)
			warnPutridStench:Play("helpdispel")
		elseif args:IsSpell(11442) and self:CheckDispelFilter("disease") then
			warningWitheredTouch:Show(args.destName)
		end
	end
end
