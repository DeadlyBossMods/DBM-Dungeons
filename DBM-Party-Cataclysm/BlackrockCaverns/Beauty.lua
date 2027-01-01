local mod	= DBM:NewMod(108, "DBM-Party-Cataclysm", 1, 66)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39700)
mod:SetEncounterID(1037)
mod:SetZone(645)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 76031",
	"SPELL_CAST_SUCCESS 76028"
)

local warnTerrifyingRoar	= mod:Warning({type = "spell", spellId = 76028, color = 1, legacyOption = "announce76028spell"})
local warnMagmaSpit			= mod:Warning({type = "target", spellId = 76031, color = 2, noFilter = true, legacyOption = "announce76031target"})

local timerTerrifyingRoarCD	= mod:NewCDTimer(30, 76028)
local timerMagmaSpit		= mod:NewTargetTimer(9, 76031)

function mod:OnCombatStart(delay)
	timerTerrifyingRoarCD:Start(-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 76031 then
		warnMagmaSpit:Show(args.destName)
		timerMagmaSpit:Start(args.destName)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 76028 then
		warnTerrifyingRoar:Show()
		timerTerrifyingRoarCD:Start()
	end
end
