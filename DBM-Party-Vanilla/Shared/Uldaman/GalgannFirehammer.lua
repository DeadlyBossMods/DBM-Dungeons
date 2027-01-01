local mod	= DBM:NewMod(471, "DBM-Party-Vanilla", DBM:IsPostCata() and 13 or 18, 239)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7291)
mod:SetEncounterID(552)
mod:SetModelID(6059)
mod:SetZone(70)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 6725 3356 11969"
	)

	--Regular Warnings
	local warningFireNova				= mod:Warning({type = "spell", spellId = 11969, color = 1, legacyOption = "announce11969spell"})

	--Special Warnings
	local warnFlameSpike			= mod:Warning({type = "interrupt", spellId = 6725, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn6725interrupt"})
	local warnFlameLash				= mod:Warning({type = "interrupt", spellId = 3356, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn3356interrupt"})

	local timerFireNovaCD				= mod:NewAITimer(180, 11969, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerFireNovaCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(6725) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFlameSpike:Show(args.sourceName)
				warnFlameSpike:Play("kickcast")
			end
		elseif args:IsSpell(3356) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFlameLash:Show(args.sourceName)
				warnFlameLash:Play("kickcast")
			end
		elseif args:IsSpell(11969) then
			warningFireNova:Show()
			timerFireNovaCD:Start()
		end
	end
end
