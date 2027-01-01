local mod	= DBM:NewMod(585, "DBM-Party-WotLK", 2, 272)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(28684)
mod:SetEncounterID(1971)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 52592 59368"
)

local warningCurse	= mod:Warning({type = "spell", spellId = 52592, color = 1, legacyOption = "announce52592spell"})

local timerCurseCD	= mod:NewCDTimer(20, 52592, nil, nil, nil, 2)

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(52592, 59368) then
		warningCurse:Show()
		timerCurseCD:Start()
	end
end
