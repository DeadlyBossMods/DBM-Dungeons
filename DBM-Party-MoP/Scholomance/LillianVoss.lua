local mod	= DBM:NewMod(666, "DBM-Party-MoP", 7, 246)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(58722)--58722 is Body, 58791 is soul. Body is engaged first
mod:SetEncounterID(1429)
mod:SetReCombatTime(180, 15)
mod:SetZone(1007)

mod:RegisterCombat("combat")
mod:RegisterKill("yell", L.Kill)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 111585 111649 115350",
	"SPELL_CAST_START 111570 111775 114262",
	"SPELL_CAST_SUCCESS 111585",
	"SPELL_DAMAGE 111628",
	"SPELL_MISSED 111628"
)

--TODO, perfect phase transitions and how they effect ability timers. Find out what happens if you kill BODY first in phase 3, does it get rezzed again?
--Regular Warnings
local warnShadowShiv		= mod:Warning({type = "spell", spellId = 111775, color = 1, legacyOption = "announce111775spell"})
local warnUnleashedAnguish	= mod:Warning({type = "spell", spellId = 111649, color = 1, legacyOption = "announce111649spell"})
local warnFixateAnger		= mod:Warning({type = "target", spellId = 115350, color = 3, legacyOption = "announce115350target"})
local warnReanimateCorpse	= mod:Warning({type = "spell", spellId = 114262, color = 2, legacyOption = "announce114262spell"})

--Special Warnings
local warnDeathsGrasp	= mod:Warning({type = "spell", spellId = 111570, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn111570spell"})
local warnDarkBlaze		= mod:Warning({type = "gtfo", spellId = 111585, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn111585gtfo"})
local warnFixateAngerRun	= mod:Warning({type = "run", spellId = 115350, color = 4, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn115350run2"})

local timerShadowShivCD		= mod:NewCDTimer(12.5, 111775, nil, nil, nil, 3)--every 12.5-15.5 sec
local timerDeathsGraspCD	= mod:NewCDTimer(34, 111570, nil, nil, nil, 2)
local timerFixateAngerCD	= mod:NewCDTimer(12, 115350, nil, nil, nil, 3)
local timerFixateAnger		= mod:NewTargetTimer(10, 115350, nil, nil, nil, 5)
local timerDarkBlaze		= mod:NewBuffActiveTimer(8, 111585)

function mod:OnCombatStart(delay)
	timerShadowShivCD:Start(12-delay)
	timerDeathsGraspCD:Start(30-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 111585 and args:IsPlayer() and self:AntiSpam(3, 1) then
		warnDarkBlaze:Show()
		warnDarkBlaze:Play("watchfeet")
	elseif args.spellId == 111649 and self:AntiSpam(3, 2) then--Soul released and body becomes inactive, phase 2.
		timerShadowShivCD:Cancel()
		timerDeathsGraspCD:Cancel()
		warnUnleashedAnguish:Show()
		timerFixateAngerCD:Start()
	elseif args.spellId == 115350 then
		timerFixateAnger:Start(args.destName)
		timerFixateAngerCD:Start()
		if args:IsPlayer() then
			warnFixateAngerRun:Show()
			warnFixateAngerRun:Play("justrun")
		else
			warnFixateAnger:Show(args.destName)
		end
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 111570 then
		warnDeathsGrasp:Show()
		warnDeathsGrasp:Play("specialsoon")
		timerDeathsGraspCD:Start()
		timerShadowShivCD:Start()--Resets CD when she casts Grasp
	elseif args.spellId == 111775 then
		warnShadowShiv:Show()
		timerShadowShivCD:Start()
	elseif args.spellId == 114262 then--Phase 3, body rezzed and you have soul and body up together.
		warnReanimateCorpse:Show()
		timerDeathsGraspCD:Start(9)
		timerShadowShivCD:Start(20.5)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 111585 then
		timerDarkBlaze:Start()
	end
end

-- he dies before health 1, so can't use overkill hack.
function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName, _, _, overkill)
	if spellId == 111628 and destGUID == UnitGUID("player") and self:AntiSpam(3, 3) then
		warnDarkBlaze:Show(spellName)
		warnDarkBlaze:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
