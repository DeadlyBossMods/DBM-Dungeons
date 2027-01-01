local mod	= DBM:NewMod(119, "DBM-Party-Cataclysm", 5, 69)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(43612)
mod:SetEncounterID(1053)
mod:SetZone(755)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 82622 82506 82255 88814 82320",
	"SPELL_AURA_REMOVED 82622 82506",
	"SPELL_DAMAGE 81942",
	"SPELL_MISSED 81942"
)

--TODO, verify how soul sever stuff works, i don't remember it completely
--Regular Warnings
local warnPlagueAges			= mod:Warning({type = "target", spellId = 82622, color = 2, optionDefault = "Healer", optionVersion = 2, legacyOption = "announce82622target2"})
local warnLashings				= mod:Warning({type = "target", spellId = 82506, color = 2, optionDefault = "Tank|Healer", optionVersion = 2, legacyOption = "announce82506target2"})--I think it's tank debuff? review
local warnRepentance			= mod:Warning({type = "spell", spellId = 82320, color = 1, legacyOption = "announce82320spell"})	-- kind of add phase
local warnSoulSever				= mod:Warning({type = "target", spellId = 82255, color = 3, legacyOption = "announce82255target"})

--Special Warnings
local warnHeavenFury		= mod:Warning({type = "move", spellId = 81942, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn81942move"})
local warnHallowedGround 	= mod:Warning({type = "move", spellId = 88814, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn88814move"})
local warnSoulSeverYou			= mod:Warning({type = "you", spellId = 82255, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn82255you"})
local warnSoulSeverDps		= mod:Warning({type = "switch", spellId = 82255, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn82255switch"})

local timerPlagueAges			= mod:NewTargetTimer(9, 82622, nil, "Healer", 2, 5)
local timerLashings				= mod:NewTargetTimer(20, 82506, nil, "Tank|Healer", 2, 5)
local timerSoulSever			= mod:NewTargetTimer(4, 82255, nil, nil, nil, 1)
local timerSoulSeverCD			= mod:NewCDTimer(11, 82255, nil, nil, nil, 3)

local spamSIS = 0--We use custom updating so don't use prototype
local BlazeHeavens = DBM:EJ_GetSectionInfo(2459)
local HarbringerDarkness = DBM:EJ_GetSectionInfo(2473)

function mod:OnCombatStart(delay)
	spamSIS = 0
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 82622 then
		warnPlagueAges:Show(args.destName)
		timerPlagueAges:Start(args.destName)
	elseif spellId == 82506 then
		warnLashings:Show(args.destName)
		timerLashings:Start(args.destName)
	elseif spellId == 82320 and args.destName == L.name then
		warnRepentance:Show()
		spamSIS = GetTime()
	elseif spellId == 82255 then
		if args:IsPlayer() then
			warnSoulSeverYou:Show()
			warnSoulSeverYou:Play("targetyou")
		else
			warnSoulSever:Show(args.destName)
		end
		warnSoulSeverDps:Schedule(4)
		warnSoulSeverDps:ScheduleVoice(4, "killmob")
		timerSoulSever:Start(args.destName)
		timerSoulSeverCD:Start()
	elseif spellId == 88814 and args:IsPlayer() and GetTime() - spamSIS > 5.5 then
		spamSIS = GetTime()
		warnHallowedGround:Show()
		warnHallowedGround:Play("runaway")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 82622 then
		timerPlagueAges:Cancel(args.destName)
	elseif spellId == 82506 then
		timerLashings:Cancel(args.destName)
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 81942 and destGUID == UnitGUID("player") and GetTime() - spamSIS > 3 then
		spamSIS = GetTime()
		warnHeavenFury:Show()
		warnHeavenFury:Play("runaway")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
