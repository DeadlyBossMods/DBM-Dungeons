local mod	= DBM:NewMod(1469, "DBM-Party-Legion", 10, 707)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(95887)
mod:SetEncounterID(1817)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 193443 194942",
	"SPELL_PERIODIC_DAMAGE 194945",
	"SPELL_PERIODIC_MISSED 194945"
)

--TODO, maybe voice for mirrors to bounce beam back into boss? But how do you say this short
--Regular Warnings
local warnGaze						= mod:Warning({type = "spell", spellId = 194942, color = 1, legacyOption = "announce194942spell"})

--Special Warnings
local warnFocused				= mod:Warning({type = "spell", spellId = 194289, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn194289spell"})
local warnGazeGTFO				= mod:Warning({type = "gtfo", spellId = 194945, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn194945gtfo"})

local timerGazeCD					= mod:NewCDTimer(15.8, 194942, nil, nil, nil, 3)

function mod:OnCombatStart(delay)
	timerGazeCD:Start(11.8-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 193443 then--194289 backup if energize stops working.
		timerGazeCD:Stop()
		warnFocused:Show()
		warnFocused:Play("specialsoon")
	elseif spellId == 194942 then
		warnGaze:Show()
		timerGazeCD:Start()
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 194945 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnGazeGTFO:Show()
		warnGazeGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
