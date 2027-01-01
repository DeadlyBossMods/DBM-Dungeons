local mod	= DBM:NewMod(1491, "DBM-Party-Legion", 3, 716)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(91797)
mod:SetEncounterID(1812)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 193152 193093 193018",
	"SPELL_CAST_SUCCESS 193051"
)

--TODO: Info frame that shows all player name and sheild remaining for Gaseous Bubbles
local warnQuake					= mod:Warning({type = "spell", spellId = 193152, color = 2, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn193152spell"})
local warnCallSeas				= mod:Warning({type = "dodge", spellId = 193051, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn193051dodge"})
local warnGroundSlam			= mod:Warning({type = "dodge", spellId = 193093, color = 3, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn193093dodge"})
local warnBubbles				= mod:Warning({type = "spell", spellId = 193018, color = 1, special = true, optionDefault = "-Tank", voiceVersion = 6, voice = "takedamage", legacyOption = "SpecWarn193018spell"})

local timerQuakeCD					= mod:NewCDTimer(21.8, 193152, nil, nil, nil, 2)--21-25
local timerCallSeasCD				= mod:NewNextTimer(30, 193051, nil, nil, nil, 2)
local timerGroundSlamCD				= mod:NewCDTimer(18.2, 193093, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--18.2-30
local timerBubblesCD				= mod:NewNextTimer(32, 193018, nil, "-Tank", nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)


function mod:OnCombatStart(delay)
--	timerGroundSlamCD:Start(6-delay)--More data, 6-32? pssht
	timerBubblesCD:Start(10-delay)
	timerQuakeCD:Start(15-delay)
	timerCallSeasCD:Start(20-delay)
end


function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 193152 then
		warnQuake:Show()
		warnQuake:Play("range5")
		timerQuakeCD:Start()
	elseif spellId == 193093 then
		warnGroundSlam:Show()
		warnGroundSlam:Play("shockwave")
		timerGroundSlamCD:Start()
	elseif spellId == 193018 then
		warnBubbles:Show()
		warnBubbles:Play("takedamage")
		timerBubblesCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 193051 then
		warnCallSeas:Show()
		warnCallSeas:Play("watchstep")
		timerCallSeasCD:Start()
	end
end
