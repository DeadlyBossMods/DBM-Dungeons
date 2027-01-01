local mod	= DBM:NewMod(117, "DBM-Party-Cataclysm", 5, 69)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(44577)
mod:SetEncounterID(1052)
mod:SetZone(755)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 83445 91263",
	"SPELL_CAST_SUCCESS 83113"
)

--Regular Warnings
local warnShockwave 	= mod:Warning({type = "cast", spellId = 83445, color = 2, legacyOption = "announce83445cast"})
local warnIntentions	= mod:Warning({type = "target", spellId = 83113, color = 2, legacyOption = "announce83113target"})

--Special Warnings
local warnDetonate	= mod:Warning({type = "dodge", spellId = 91263, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn91263dodge"})

local timerShockwaveCD	= mod:NewCDTimer(36, 83445, nil, nil, nil, 2)
local timerShockwave	= mod:NewCastTimer(5, 83445)
local timerIntentions	= mod:NewNextTimer(25.4, 83113, nil, nil, nil, 3)-- First one seems health based, after that it's every 25-26

function mod:OnCombatStart(delay)
	timerShockwaveCD:Start(18-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 83445 then
		warnShockwave:Show()
		timerShockwave:Start()
		timerShockwaveCD:Start()
	elseif spellId == 91263 and self:AntiSpam(5) then
		warnDetonate:Show()
		warnDetonate:Play("watchstep")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 83113 then
		warnIntentions:Show(args.destName)
		timerIntentions:Start()
	end
end
