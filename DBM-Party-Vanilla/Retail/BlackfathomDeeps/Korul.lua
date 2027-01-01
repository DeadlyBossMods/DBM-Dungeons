local mod	= DBM:NewMod(426, "DBM-Party-Vanilla", 1, 227)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74565)
mod:SetEncounterID(1669)
mod:SetZone(48)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 151159",
	"SPELL_AURA_APPLIED 150634"
)

local warningGrip				= mod:Warning({type = "target", spellId = 150634, color = 1, legacyOption = "announce150634target"})
local warningDarknessCalls		= mod:Warning({type = "spell", spellId = 151159, color = 2, legacyOption = "announce151159spell"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 151159 then
		warningDarknessCalls:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 150634 then
		warningGrip:Show(args.destName)
	end
end
