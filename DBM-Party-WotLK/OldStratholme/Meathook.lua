local mod	= DBM:NewMod(611, "DBM-Party-WotLK", 3, 279)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(26529)
mod:SetEncounterID(2002)
mod:SetZone(279)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 52696 58823"
)

local warningChains		= mod:Warning({type = "target", spellId = 52696, color = 3, noFilter = true, legacyOption = "announce52696target"})

local timerChains		= mod:NewTargetTimer(5, 52696, nil, nil, nil, 3)
local timerChainsCD		= mod:NewCDTimer(15, 52696, nil, nil, nil, 3)

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(52696, 58823) then
		warningChains:Show(args.destName)
		timerChains:Start(args.destName)
		timerChainsCD:Start()
	end
end
