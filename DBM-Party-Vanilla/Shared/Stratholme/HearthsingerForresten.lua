local mod	= DBM:NewMod(443, "DBM-Party-Vanilla", DBM:IsPostCata() and 10 or 16, 236)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10558)
mod:SetEncounterID(473)
mod:SetModelID(10482)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 16798",
		"SPELL_AURA_APPLIED 16798"
	)

	--Regular Warnings
	local warningEnchantingLullaby		= mod:Warning({type = "target", spellId = 16798, color = 1, noFilter = true, legacyOption = "announce16798target"})

	--Special Warnings
	local warnEnchantingLullaby		= mod:Warning({type = "interrupt", spellId = 16798, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn16798interrupt"})

	local timerEnchantingLullabyCD		= mod:NewAITimer(180, 16798, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON..DBM_COMMON_L.MAGIC_ICON)


	function mod:OnCombatStart(delay)
		timerEnchantingLullabyCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(16798) then
			timerEnchantingLullabyCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnEnchantingLullaby:Show(args.sourceName)
				warnEnchantingLullaby:Play("kickcast")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(16798) then
			warningEnchantingLullaby:Show(args.destName)
		end
	end
end
