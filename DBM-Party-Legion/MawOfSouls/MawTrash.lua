if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("MawTrash", "DBM-Party-Legion", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetEncounterID(1823)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 198405 195031"
)

local warnScream			= mod:Warning({type = "interrupt", spellId = 198405, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn198405interrupt"})
local warnDefiantStrike		= mod:Warning({type = "dodge", spellId = 195031, color = 1, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn195031dodge"})

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 198405 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnScream:Show(args.sourceName)
		warnScream:Play("kickcast")
	elseif spellId == 195031 and self:AntiSpam(3, 1) then
		warnDefiantStrike:Show()
		warnDefiantStrike:Play("chargemove")
	end
end
