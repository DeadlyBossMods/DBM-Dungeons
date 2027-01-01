local mod	= DBM:NewMod("Cookie", "DBM-Party-Vanilla", DBM:IsRetail() and 18 or 5)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "timewalker"
else
	mod.statTypes = "normal"
end

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
else
	mod:RequiresTimeWalking()
end
mod:SetCreatureID(645)
mod:SetEncounterID(2986, 2746)--Retail Encounter ID (2746 is Forever)
mod:SetModelID(1305)
mod:SetZone(36)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 5174"
	)

	local warnHeal			= mod:Warning({type = "interrupt", spellId = 5174, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn5174interrupt"})

	local timerHealCD			= mod:NewAITimer(180, 5174, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	function mod:OnCombatStart(delay)
		timerHealCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(5174) then
			timerHealCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHeal:Show(args.sourceName)
				warnHeal:Play("kickcast")
			end
		end
	end
end
