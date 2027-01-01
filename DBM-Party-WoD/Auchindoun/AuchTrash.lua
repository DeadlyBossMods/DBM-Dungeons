if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("AuchTrash", "DBM-Party-WoD", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 157173 157797 154527 154623 160312"
)

--Regular Warnings
local warnVoidShell					= mod:Warning({type = "spell", spellId = 160312, color = 2, legacyOption = "announce160312spell"})

--Special Warnings
local warnBendWill				= mod:Warning({type = "interrupt", spellId = 154527, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn154527interrupt2"})
local warnVoidShellDispel				= mod:Warning({type = "dispel", spellId = 160312, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn160312dispel"})
local warnVoidMending			= mod:Warning({type = "interrupt", spellId = 154623, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn154623interrupt2"})
local warnFelStomp				= mod:Warning({type = "dodge", spellId = 157173, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn157173dodge"})
local warnArbitersHammer		= mod:Warning({type = "interrupt", spellId = 157797, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn157797interrupt2"})

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled or self:IsDifficulty("normal5") or self:IsTrivial() then return end
	local spellId = args.spellId
	if spellId == 157173 then
		warnFelStomp:Show()
		warnFelStomp:Play("shockwave")
	elseif spellId == 157797 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnArbitersHammer:Show(args.sourceName)
		warnArbitersHammer:Play("kickcast")
	elseif spellId == 154527 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBendWill:Show(args.sourceName)
		warnBendWill:Play("kickcast")
	elseif spellId == 154623 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnVoidMending:Show(args.sourceName)
		warnVoidMending:Play("kickcast")
	elseif spellId == 160312 then
		if (warnVoidShellDispel.option and self.Options[warnVoidShellDispel.option]) then
			warnVoidShellDispel:Schedule(2, SPELL_TARGET_TYPE13_DESC)--"enemies"
			warnVoidShellDispel:ScheduleVoice(2, "helpdispel")
		else
			warnVoidShell:Schedule(2)
		end
	end
end
