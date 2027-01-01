local mod	= DBM:NewMod(1216, "DBM-Party-WoD", 1, 547)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(75927)
mod:SetEncounterID(1678)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 153392 153234",
	"SPELL_AURA_REMOVED 153392 153764",
	"SPELL_CAST_START 153764 154221 157173",
	"SPELL_CAST_SUCCESS 153396",
	"SPELL_PERIODIC_DAMAGE 153616 153726",
	"SPELL_ABSORBED 153616 153726",
	"SPELL_SUMMON 164081",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Regular Warnings
local warnCurtainOfFlame			= mod:Warning({type = "target", spellId = 153396, color = 3, legacyOption = "announce153396target"})
local warnFelLash					= mod:Warning({type = "target", spellId = 153234, color = 2, optionDefault = "Tank|Healer", optionVersion = 2, legacyOption = "announce153234target2"})
local warnFelPool					= mod:Warning({type = "spell", spellId = 153616, color = 0, legacyOption = "announce153616spell"})

--Special Warnings
local warnCurtainOfFlameMoveAway		= mod:Warning({type = "moveaway", spellId = 153396, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn153396moveaway"})
local yellWarnCurtainOfFlame		= mod:NewYell(153396)
local warnFelLashYou				= mod:Warning({type = "you", spellId = 153234, color = 1, special = true, optionVersion = 2, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn153234you2"})
local warnFelStomp				= mod:Warning({type = "dodge", spellId = 157173, color = 1, special = true, optionDefault = "Melee", optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn157173dodge2"})
local warnClawsOfArgus			= mod:Warning({type = "spell", spellId = 153764, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn153764spell"})
local warnClawsOfArgusEnd		= mod:Warning({type = "ends", spellId = 153764, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn153764ends"})
local warnSummonFelguard		= mod:Warning({type = "switch", spellId = 164081, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "bigmob", legacyOption = "SpecWarn164081switch"})
local warnFelblast				= mod:Warning({type = "interrupt", spellId = 154221, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "helpkick", legacyOption = "SpecWarn154221interrupt2"})--Very spammy
local warnFelPoolMove				= mod:Warning({type = "move", spellId = 153616, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn153616move"})
local warnFelSpark				= mod:Warning({type = "move", spellId = 153726, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn153726move"})

local timerCurtainOfFlameCD			= mod:NewNextTimer(20, 153396, nil, nil, nil, 3, nil, nil, nil, 2, 4)--20sec cd but can be massively delayed by adds phases
local timerFelLash					= mod:NewTargetTimer(7.5, 153234, nil, "Tank|Healer", 2, 5)
local timerClawsOfArgus				= mod:NewBuffActiveTimer(20, 153764, nil, nil, nil, 6)
local timerClawsOfArgusCD			= mod:NewNextTimer(70, 153764, nil, nil, nil, 6, nil, nil, nil, 1, 4)


mod.vb.debuffCount = 0
mod.vb.flamesCast = 2
local curtainDebuff = DBM:GetSpellName(153396)

function mod:OnCombatStart(delay)
	self.vb.debuffCount = 0
	self.vb.flamesCast = 2--Set to 2 on pull to offset first argus
	timerCurtainOfFlameCD:Start(16-delay)
	timerClawsOfArgusCD:Start(34-delay)
	warnClawsOfArgus:ScheduleVoice(27.5-delay, "mobsoon")
end


function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 153396 then--if claws of argus is less than 20 seconds away, don't start CurtainOfFlame timer
		self.vb.flamesCast = self.vb.flamesCast + 1
		if self.vb.flamesCast < 3 then
			timerCurtainOfFlameCD:Start()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 153392 then
		self.vb.debuffCount = self.vb.debuffCount + 1
		local targetname = args.destName
		warnCurtainOfFlame:CombinedShow(0.5, targetname)
		if args:IsPlayer() then
			warnCurtainOfFlameMoveAway:Show()
			yellWarnCurtainOfFlame:Yell()
			warnCurtainOfFlameMoveAway:Play("runout")
		end
	elseif spellId == 153234 then
		timerFelLash:Start(args.destName)
		if args:IsPlayer() then
			warnFelLashYou:Show()
			warnFelLashYou:Play("targetyou")
		else
			warnFelLash:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 153392 then
		self.vb.debuffCount = self.vb.debuffCount - 1
	elseif spellId == 153764 then--Claws of Argus ending
		self.vb.flamesCast = 0
		warnClawsOfArgusEnd:Show()
		warnClawsOfArgusEnd:Play("phasechange")
		timerCurtainOfFlameCD:Start(7)
		timerClawsOfArgusCD:Start()
		warnClawsOfArgus:ScheduleVoice(63.5, "mobsoon")
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 153764 then
		warnClawsOfArgus:Show()
		warnClawsOfArgus:Play("killmob")
		timerClawsOfArgus:Start()
	elseif spellId == 154221 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFelblast:Show(args.sourceName)
		if self:IsTank() then
			warnFelblast:Play("kickcast")
		else
			warnFelblast:Play("helpkick")
		end
	elseif spellId == 157173 then
		warnFelStomp:Show()
		warnFelStomp:Play("shockwave")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 153616 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnFelPoolMove:Show()
		warnFelPoolMove:Play("watchfeet")
	elseif spellId == 153726 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnFelSpark:Show()
		warnFelSpark:Play("watchfeet")
	end
end
mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE

function mod:SPELL_SUMMON(args)
	if args.spellId == 164081 then
		warnSummonFelguard:Show()
		warnSummonFelguard:Play("bigmob")
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 153500 then
		warnFelPool:Show()
	end
end
