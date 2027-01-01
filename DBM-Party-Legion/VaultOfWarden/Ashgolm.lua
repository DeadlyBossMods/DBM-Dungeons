local mod	= DBM:NewMod(1468, "DBM-Party-Legion", 10, 707)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(95886)
mod:SetEncounterID(1816)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 192522 192631 192621"
)

--Regular Warnings
local warnVolcano					= mod:Warning({type = "spell", spellId = 192621, color = 2, voiceVersion = 2, legacyOption = "announce192621spell"})

--Special Warnings
local warnLavaWreath			= mod:Warning({type = "dodge", spellId = 192631, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn192631dodge"})
local warnFissure				= mod:Warning({type = "spell", spellId = 192522, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn192522spell"})--Not dogable, just so we aim it correctly

local timerVolcanoCD				= mod:NewCDTimer(20, 192621, nil, nil, nil, 1)--20-22 unless delayed by brittle
local timerLavaWreathCD				= mod:NewCDTimer(42.5, 192631, nil, nil, nil, 3)--42 unless delayed by brittle
local timerFissureCD				= mod:NewCDTimer(42.5, 192522, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--42 unless delayed by brittle

function mod:OnCombatStart(delay)
	timerVolcanoCD:Start(10-delay)
	timerLavaWreathCD:Start(25-delay)
	timerFissureCD:Start(40-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 192522 then
		warnFissure:Show()
		warnFissure:Play("shockwave")
		timerFissureCD:Start()
	elseif spellId == 192631 then
		warnLavaWreath:Show()
		warnLavaWreath:Play("watchstep")
		timerLavaWreathCD:Start()
	elseif spellId == 192621 then
		warnVolcano:Show()
		warnVolcano:Play("mobsoon")
		timerVolcanoCD:Start()
	end
end
