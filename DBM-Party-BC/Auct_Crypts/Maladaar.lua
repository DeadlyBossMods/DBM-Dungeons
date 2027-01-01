local mod	= DBM:NewMod(524, "DBM-Party-BC", 7, 247)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(18373)
mod:SetEncounterID(1889)
mod:SetZone(558)

if not mod:IsRetail() then
	mod:SetModelID(17715)
	mod:SetModelScale(0.85)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 32424",
	"SPELL_AURA_APPLIED 32346"
)

local warningSoul		= mod:Warning({type = "target", spellId = 32346, color = 1, legacyOption = "announce32346target"})
local warningAvatar		= mod:Warning({type = "spell", spellId = 32424, color = 2, legacyOption = "announce32424spell"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 32424 then
		warningAvatar:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 32346 then
		warningSoul:Show(args.destName)
	end
end
