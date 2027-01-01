local mod	= DBM:NewMod(697, "DBM-Party-Vanilla", 7, 226)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(61528)
mod:SetEncounterID(1446)
mod:SetZone(389)

mod:RegisterCombat("combat")

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START",
	"SPELL_AURA_APPLIED"
)

local warningSoul	= mod:Warning({type = "target", spellId = 32346, color = 1, legacyOption = "announce32346target"})
local warningAvatar	= mod:Warning({type = "spell", spellId = 32424, color = 2, legacyOption = "announce32424spell"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 32424 then
		warningAvatar:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 32346 then
		warningSoul:Show(args.destName)
	end
end--]]
