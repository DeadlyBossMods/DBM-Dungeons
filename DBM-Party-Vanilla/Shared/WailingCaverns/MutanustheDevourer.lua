local mod	= DBM:NewMod(481, "DBM-Party-Vanilla", DBM:IsPostCata() and 14 or 19, 240)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(3654)
mod:SetEncounterID(592)
mod:SetModelID(4088)
mod:SetZone(43)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 7967",
		"SPELL_CAST_SUCCESS 7399 8150",
		"SPELL_AURA_APPLIED 7399"
	)

	--Regular Warnings
	local warningNaralexsNightmare		= mod:Warning({type = "target", spellId = 7967, color = 1, noFilter = true, legacyOption = "announce7967target"})
	local warningTerrify				= mod:Warning({type = "target", spellId = 7399, color = 1, noFilter = true, legacyOption = "announce7399target"})

	--Special Warnings
	local warnNaralexsNightmare		= mod:Warning({type = "interrupt", spellId = 7967, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn7967interrupt"})

	local timerNaralexsNightmareCD		= mod:NewAITimer(180, 7967, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON..DBM_COMMON_L.MAGIC_ICON)
	local timerTerrifyCD				= mod:NewAITimer(180, 7399, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerThundercrackCD			= mod:NewAITimer(180, 8150, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)

	function mod:OnCombatStart(delay)
		timerNaralexsNightmareCD:Start(1-delay)
		timerTerrifyCD:Start(1-delay)
		timerThundercrackCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(7967) then
			timerNaralexsNightmareCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnNaralexsNightmare:Show(args.sourceName)
				warnNaralexsNightmare:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(7399) then
			timerTerrifyCD:Start()
		elseif args:IsSpell(8150) then
			timerThundercrackCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(7399) then
			warningTerrify:Show(args.destName)
		end
	end
end
