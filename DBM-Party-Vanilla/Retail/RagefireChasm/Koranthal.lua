local mod	= DBM:NewMod(695, "DBM-Party-Vanilla", 7, 226)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(61412)
mod:SetEncounterID(1444)
mod:SetZone(389)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 119300"
)

local warnTwistedElements			= mod:Warning({type = "interrupt", spellId = 119300, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn119300interrupt"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 119300 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTwistedElements:Show(args.sourceName)
		warnTwistedElements:Play("kickcast")
	end
end

--[[
function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 32346 then
		warningSoul:Show(args.destName)
	end
end--]]
