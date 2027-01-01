local mod	= DBM:NewMod(749, "DBM-Party-Vanilla", DBM:IsPostCata() and 10 or 16, 236)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11032)
mod:SetEncounterID(476)
mod:SetModelID(10458)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 15245",
		"SPELL_CAST_SUCCESS 12734"
	)

	--Regular Warnings
	local warningGroundSmash				= mod:Warning({type = "spell", spellId = 12734, color = 1, legacyOption = "announce12734spell"})

	--Special Warnings
	local warnShadowBoltVolley			= mod:Warning({type = "interrupt", spellId = 15245, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn15245interrupt"})

	local timerShadowBoltVolleyCD			= mod:NewAITimer(180, 15245, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerGroundSmashCD				= mod:NewAITimer(180, 12734, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerShadowBoltVolleyCD:Start(1-delay)
		timerGroundSmashCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(15245) then
			timerShadowBoltVolleyCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnShadowBoltVolley:Show(args.sourceName)
				warnShadowBoltVolley:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12734) then
			warningGroundSmash:Show()
			timerGroundSmashCD:Start()
		end
	end
end
