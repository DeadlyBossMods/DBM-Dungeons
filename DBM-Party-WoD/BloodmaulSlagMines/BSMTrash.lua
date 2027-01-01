if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("BSMTrash", "DBM-Party-WoD", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_AURA_APPLIED 164597 151548 151697 151965",
	"SPELL_CAST_START 152298 151447 151545 151558 151581"
)
--Regular Warnings
local warnCinderSplash					= mod:Warning({type = "spell", spellId = 152298, color = 2, legacyOption = "announce152298spell"})

--Special Warnings
local warnCrush						= mod:Warning({type = "dodge", spellId = 151447, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn151447dodge"})
local warnRoar						= mod:Warning({type = "interrupt", spellId = 151545, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn151545interrupt2"})--Maybe healer need warning too, if interrupt gets off, healer can't heal for 5 seconds
local warnLavaBurst					= mod:Warning({type = "interrupt", spellId = 151558, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn151558interrupt2"})
local warnSuppressionField			= mod:Warning({type = "interrupt", spellId = 151581, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn151581interrupt2"})--Maybe healer need warning too, if interrupt gets off, healer can't heal for 5 seconds
local warnStoneBulwark				= mod:Warning({type = "dispel", spellId = 164597, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn164597dispel"})
local warnBloodRage					= mod:Warning({type = "dispel", spellId = 151548, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn151548dispel"})
local warnSubjugate					= mod:Warning({type = "dispel", spellId = 151697, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn151697dispel2"})
local warnSlaversRage				= mod:Warning({type = "dispel", spellId = 151965, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn151965dispel"})

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 164597 and not args:IsDestTypePlayer() then
		warnStoneBulwark:Show(args.destName)
		warnStoneBulwark:Play("helpdispel")
	elseif spellId == 151548 and not args:IsDestTypePlayer() and self:IsValidWarning(args.sourceGUID) then--Antispam
		warnBloodRage:Show(args.destName)
		warnBloodRage:Play("helpdispel")
	elseif spellId == 151697 and self:CheckDispelFilter("magic") then
		warnSubjugate:Show(args.destName)
		warnSubjugate:Play("helpdispel")
	elseif spellId == 151965 then
		warnSlaversRage:Show(args.destName)
		warnSlaversRage:Play("enrage")
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 152298 and self:AntiSpam(5, 1) then
		warnCinderSplash:Show()
	elseif spellId == 151447 then
		warnCrush:Show()
		warnCrush:Play("shockwave")
	elseif spellId == 151545 and self:IsValidWarning(args.sourceGUID) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRoar:Show(args.sourceName)
		warnRoar:Play("kickcast")
	elseif spellId == 151558 and self:IsValidWarning(args.sourceGUID) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnLavaBurst:Show(args.sourceName)
		warnLavaBurst:Play("kickcast")
	elseif spellId == 151581 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSuppressionField:Show(args.sourceName)
		warnSuppressionField:Play("kickcast")
	end
end
