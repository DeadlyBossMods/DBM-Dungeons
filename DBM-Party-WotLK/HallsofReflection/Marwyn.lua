local mod = DBM:NewMod(602, "DBM-Party-WotLK", 16, 276)
local L = mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(38113)
mod:SetEncounterID(1993)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 72362 72363",
	"SPELL_CAST_SUCCESS 72362"
)

--Regular Warnings
local warnWellCorruption		= mod:Warning({type = "spell", spellId = 72362, color = 2, legacyOption = "announce72362spell"})
local warnCorruptedFlesh		= mod:Warning({type = "spell", spellId = 72363, color = 2, legacyOption = "announce72363spell"})

--Special Warnings
local warnWellCorruptionMove	= mod:Warning({type = "move", spellId = 72362, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn72362move"})

local timerWellCorruptionCD		= mod:NewCDTimer(13, 72362, nil, nil, nil, 3)
local timerCorruptedFlesh		= mod:NewBuffActiveTimer(8, 72363, nil, nil, nil, 5)
local timerCorruptedFleshCD		= mod:NewCDTimer(20, 72363, nil, nil, nil, 2)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 72362 and args:IsPlayer() then
		warnWellCorruptionMove:Show()
		warnWellCorruptionMove:Play("watchfeet")
	elseif args.spellId == 72363 then
		if self:AntiSpam(5) then
			warnCorruptedFlesh:Show()
			timerCorruptedFlesh:Start()
			timerCorruptedFleshCD:Start()
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 72362 then
		warnWellCorruption:Show()
		timerWellCorruptionCD:Start()
	end
end
