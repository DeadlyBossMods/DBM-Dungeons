local mod	= DBM:NewMod(437, "DBM-Party-Vanilla", 1, 227)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74728)
mod:SetEncounterID(1671)
mod:SetZone(48)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 150020"
)

local warningWaters			= mod:Warning({type = "spell", spellId = 150020, color = 2, legacyOption = "announce150020spell"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 150020 then
		warningWaters:Show()
	end
end
