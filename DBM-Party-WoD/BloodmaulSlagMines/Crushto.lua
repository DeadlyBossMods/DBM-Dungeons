local mod	= DBM:NewMod(888, "DBM-Party-WoD", 2, 385)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74787)
mod:SetEncounterID(1653)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 150751",
	"SPELL_CAST_START 150759 150801 153679 150753"
)

--Regular Warnings
local warnCrushingLeap			= mod:Warning({type = "target", spellId = 150751, color = 2, noFilter = true, legacyOption = "announce150751target"})

--Special Warnings
local warnFerociousYell		= mod:Warning({type = "interrupt", spellId = 150759, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn150759interrupt2"})
local warnRaiseMiners		= mod:Warning({type = "switch", spellId = 150801, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn150801switch"})
local warnEarthCrush		= mod:Warning({type = "spell", spellId = 153679, color = 2, special = true, optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn153679spell2"})--avoidable.
local warnWildSlam			= mod:Warning({type = "spell", spellId = 150753, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn150753spell"})--not avoidable. large aoe damage and knockback

--local timerFerociousYellCD--12~18. large variable?
--local timerRaiseMinersCD--14~26. large variable. useless.
local timerCrushingLeapCD		= mod:NewCDTimer(23, 150751, nil, nil, nil, 3)--23~25 variable.
--local timerEarthCrushCD--13~21. large variable. useless.
local timerWildSlamCD			= mod:NewCDTimer(23, 150753, nil, nil, nil, 2)--23~24 variable.

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 150751 then
		warnCrushingLeap:Show(args.destName)
		timerCrushingLeapCD:Start()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 150759 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFerociousYell:Show(args.sourceName)
		warnFerociousYell:Play("kickcast")
	elseif spellId == 150801 then
		warnRaiseMiners:Show()
		warnRaiseMiners:Play("mobsoon")
	elseif spellId == 153679 then
		warnEarthCrush:Show()
		warnEarthCrush:Play("shockwave")
	elseif spellId == 150753 then
		warnWildSlam:Show()
		warnWildSlam:Play("carefly")
		timerWildSlamCD:Start()
	end
end
