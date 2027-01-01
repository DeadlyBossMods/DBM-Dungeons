local mod	= DBM:NewMod(429, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(12203)
mod:SetEncounterID(426)
mod:SetModelID(12293)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	if DBM:IsRetail() then
		mod:RegisterEventsInCombat(
			"SPELL_CAST_START 21808",
			"SPELL_CAST_SUCCESS 110762 11130 5568"
		)
	else
		mod:RegisterEventsInCombat(
			"SPELL_CAST_START 21808",
			"SPELL_CAST_SUCCESS 11130 5568"
		)
	end

	--TODO, verify classic knock away spellID
	--Regular Warnings
	local warningLandSlide				= mod:Warning({type = "spell", spellId = 21808, color = 1, legacyOption = "announce21808spell"})
	local warningKnockAway				= mod:Warning({type = "spell", spellId = 11130, color = 1, legacyOption = "announce11130spell"})
	local warningTrample				= mod:Warning({type = "spell", spellId = 5568, color = 1, legacyOption = "announce5568spell"})

	--Special Warnings
	--local warnWrath					= mod:Warning({type = "interrupt", spellId = 21807, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn21807interrupt"})--Not Used?

	local timerLandslideCD				= mod:NewAITimer(180, 21808, nil, nil, 2, 1)
	local timerKnockAwayCD				= mod:NewCDTimer(15.9, 11130, nil, nil, nil, 2)
	local timerTrampleCD				= mod:NewCDTimer(13.4, 5568, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerTrampleCD:Start(6-delay)--6
		timerKnockAwayCD:Start(9-delay)--9
		timerLandslideCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(21808) then
			warningLandSlide:Show()
			timerLandslideCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(110762, 11130) then--Retail, Classic (not confirmed, no actual data yet)
			warningKnockAway:Show()
			timerKnockAwayCD:Start()
		elseif args:IsSpell(5568) and args:IsSrcTypeHostile() then
			warningTrample:Show()
			timerTrampleCD:Start()
		end
	end
end
