local mod	= DBM:NewMod("Ragglesnout", "DBM-Party-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7354)
mod:SetEncounterID(2783)
mod:SetModelID(11382)
mod:SetZone(129)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 12039 7645",
		"SPELL_AURA_APPLIED 7645"
	)

	--Regular Warnings
	local warningDominateMind			= mod:Warning({type = "target", spellId = 7645, color = 1, noFilter = true, legacyOption = "announce7645target"})

	--Special Warnings
	local warnHeal					= mod:Warning({type = "interrupt", spellId = 12039, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12039interrupt"})

	local timerHealCD					= mod:NewAITimer(180, 12039, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerDominateMindCD			= mod:NewAITimer(180, 7645, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		timerHealCD:Start(1-delay)
		timerDominateMindCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(12039) and args:IsSrcTypeHostile() then
			timerHealCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHeal:Show(args.sourceName)
				warnHeal:Play("kickcast")
			end
		elseif args:IsSpell(7645) then
			timerDominateMindCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(7645) then
			warningDominateMind:Show(args.destName)
		end
	end
end
