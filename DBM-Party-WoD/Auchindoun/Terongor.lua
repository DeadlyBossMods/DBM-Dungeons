local mod	= DBM:NewMod(1225, "DBM-Party-WoD", 1, 547)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(77734)
mod:SetEncounterID(1714)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 156965 156842 156921 157168 164841 156856 156964",
	"SPELL_AURA_REMOVED 156921 157168",
	"SPELL_CAST_SUCCESS 156854 156974",
	"SPELL_CAST_START 157039 157001 156975 156857",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, get timers for other forms besides demonic, form chosen is RNG based so may take a few logs.
--Basic Abilities
local warnDrainLife				= mod:Warning({type = "target", spellId = 156854, color = 3, legacyOption = "announce156854target"})
local warnFixate				= mod:Warning({type = "target", spellId = 157168, color = 1, optionVersion = 2, noFilter = true, legacyOption = "announce157168target2"})
--Affliction Abilities
local warnSeedOfMalevolence		= mod:Warning({type = "target", spellId = 156921, color = 2, legacyOption = "announce156921target"})
--Demonic Abilities
local warnDemonForm				= mod:Warning({type = "spell", spellId = 156919, color = 2, legacyOption = "announce156919spell"})
local warnDemonicLeap			= mod:Warning({type = "target", spellId = 157039, color = 2, legacyOption = "announce157039target"})
local warnChaosWave				= mod:Warning({type = "target", spellId = 157001, color = 2, legacyOption = "announce157001target"})
local warnDoom					= mod:Warning({type = "target", spellId = 156965, color = 2, optionDefault = "Healer", noFilter = true, legacyOption = "announce156965target"})

--Basic Abilities
local warnDrainLifeInterrupt			= mod:Warning({type = "interrupt", spellId = 156854, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn156854interrupt"})
local warnCorruption		= mod:Warning({type = "dispel", spellId = 156842, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn156842dispel2"})
local warnRainOfFire		= mod:Warning({type = "spell", spellId = 156857, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn156857spell"})--156856 fires SUCCESS but do not use, it fires for any player walking in or out of it
local warnRainOfFireMove	= mod:Warning({type = "gtfo", spellId = 156857, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn156857gtfo"})
--Unknown Abilities
local warnFixateRun			= mod:Warning({type = "run", spellId = 157168, color = 4, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn157168run2"})
--Affliction Abilities
--TODO : Maybe need shit warning.
local warnSeedOfMelevolence	= mod:Warning({type = "moveaway", spellId = 156921, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn156921moveaway"})
local warnExhaustion		= mod:Warning({type = "dispel", spellId = 164841, color = 1, special = true, optionDefault = "RemoveCurse", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn164841dispel2"})
--Destruction Abilities
local warnChaosBolt			= mod:Warning({type = "interrupt", spellId = 156975, color = 3, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "helpkick", legacyOption = "SpecWarn156975interrupt"})
local warnImmolate			= mod:Warning({type = "dispel", spellId = 156964, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn156964dispel2"})
--Demonic Abilities
local warnDemonicLeapYou		= mod:Warning({type = "you", spellId = 157039, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn157039you"})
local yellDemonicLeap			= mod:NewYell(157039)
local warnChaosWaveYou			= mod:Warning({type = "you", spellId = 157001, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn157001you"})
local yellWarnChaosWave			= mod:NewYell(157001)

--Basic Abilities
local timerDrainLifeCD			= mod:NewCDTimer(15, 156854, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--15~18 variation
local timerFixate				= mod:NewTargetTimer(12, 157168, nil, "-Tank", 3, 3)
local timerRainOfFireCD			= mod:NewCDTimer(12, 156857, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--12-22sec variation phase 2. Unknown Phase 1 repeat timer
--Destruction Abilities
local timerChaosBoltCD			= mod:NewCDTimer(20.5, 156975, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--20-25 variation.
local timerImmolateCD			= mod:NewCDTimer(12, 156964, nil, "Healer", nil, 5, nil, DBM_COMMON_L.HEALER_ICON)--Only timer that's probably not variable
--Affliction Abilities
local timerSeedOfMelevolence	= mod:NewTargetTimer(18, 156921, nil, "-Tank")
local timerSeedOfMelevolenceCD	= mod:NewCDTimer(22, 156921, nil, nil, nil, 3)--22-25
--local timerExhaustionCD		= mod:NewCDTimer(14, 164841)--14~24 variation. Large variation, seems useless.
--Demonic Abilities
local timerChaosWaveCD			= mod:NewCDTimer(13, 157001, nil, nil, nil, 3)--13-17 variation
local timerDemonicLeapCD		= mod:NewCDTimer(20, 157039, nil, nil, nil, 3)


local seedDebuff = DBM:GetSpellName(156921)
local DebuffFilter
do
	DebuffFilter = function(uId)
		return DBM:UnitDebuff(uId, seedDebuff)
	end
end

mod.vb.seedCount = 0

function mod:LeapTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnDemonicLeapYou:Show()
		warnDemonicLeapYou:Play("targetyou")
		yellDemonicLeap:Yell()
	else
		warnDemonicLeap:Show(targetname)
	end
end

function mod:ChaosWaveTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnChaosWaveYou:Show()
		warnChaosWaveYou:Play("runaway")
		yellWarnChaosWave:Yell()
	else
		warnChaosWave:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	self.vb.seedCount = 0
	self:SetStage(1)
	timerRainOfFireCD:Start(15-delay)
end


function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 156965 then
		warnDoom:Show(args.destName)
	elseif spellId == 156842 and self:CheckDispelFilter("magic") then
		warnCorruption:Show(args.destName)
		warnCorruption:Play("dispelnow")
	elseif spellId == 156921 and args:IsDestTypePlayer() then--This debuff can be spread to the boss. bugged?
		self.vb.seedCount = self.vb.seedCount + 1
		warnSeedOfMalevolence:Show(args.destName)
		--timerSeedOfMelevolenceCD:Start()
		timerSeedOfMelevolence:Start(args.destName)
		if args:IsPlayer() then
			warnSeedOfMelevolence:Show()
			warnSeedOfMelevolence:Play("runout")
		end
	elseif spellId == 157168 then
		timerFixate:Start(args.destName)
		if args:IsPlayer() then
			warnFixateRun:Show()
			warnFixateRun:Play("justrun")
		else
			warnFixate:Show(args.destName)
		end
	elseif spellId == 164841 and self:CheckDispelFilter("curse") then
		warnExhaustion:Show(args.destName)
		warnExhaustion:Play("dispelnow")
		--timerExhaustionCD:Start()
	elseif spellId == 156964 and self:CheckDispelFilter("magic") then--Base version cast only in phase 1
		warnImmolate:Show(args.destName)
		timerImmolateCD:Start()
		warnImmolate:Play("dispelnow")
	elseif spellId == 156856 and args:IsPlayer() then
		warnRainOfFireMove:Show(args.spellName)
		warnRainOfFireMove:Play("watchfeet")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 156921 and args:IsDestTypePlayer() then
		self.vb.seedCount = self.vb.seedCount - 1
		timerSeedOfMelevolence:Cancel(args.destName)
	elseif spellId == 157168 then
		timerFixate:Cancel(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 157039 then
		timerDemonicLeapCD:Start()
		self:BossTargetScanner(77734, "LeapTarget", 0.1, 16)--Timing not verified, but Boss DOES look at leap target
	elseif spellId == 157001 then
		timerChaosWaveCD:Start()
		self:BossTargetScanner(77734, "ChaosWaveTarget", 0.1, 16)--Timing not verified, but Boss DOES look at leap target
	elseif spellId == 156975 then
		timerChaosBoltCD:Start()--TODO, verify it's 20 on heroic and normal too. it's definitely 20 on CM
		warnChaosBolt:Show(args.sourceName)
		if self:IsTank() then
			warnChaosBolt:Play("kickcast")
		else
			warnChaosBolt:Play("helpkick")
		end
	elseif spellId == 156857 then--Base version cast only in phase 1
		warnRainOfFire:Show()
		warnRainOfFire:Play("watchstep")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 156854 then
		warnDrainLife:Show(args.destName)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDrainLifeInterrupt:Show(args.sourceName)
			warnDrainLifeInterrupt:Play("kickcast")
		end
		timerDrainLifeCD:Start()
	elseif spellId == 156974 then--Instant cast version from destro
		warnRainOfFire:Show()
		warnRainOfFire:Play("watchstep")
		timerRainOfFireCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 156919 then--Demonology Transformation
		self:SetStage(2)
		timerDrainLifeCD:Cancel()
		timerRainOfFireCD:Cancel()
		timerChaosWaveCD:Start(10)
		timerDemonicLeapCD:Start(23)
	elseif spellId == 156863 then--Affliction Transformation
		self:SetStage(2)
		timerRainOfFireCD:Cancel()
		--timerSeedOfMelevolenceCD:Start(5)
		--timerDrainLifeCD:Start()--Update timer here
		--no timers. need logs.
	elseif spellId == 156866 then--Destruction Transformation
		self:SetStage(2)
		timerDrainLifeCD:Cancel()
		if self:IsDifficulty("challenge5") then-- (in CM, it says he goes into this form but it's a lie)
			timerSeedOfMelevolenceCD:Start(5)
			timerRainOfFireCD:Start(13)
			timerChaosBoltCD:Start(15)
			timerImmolateCD:Start(22)--Debuff timer, not cast. you don't interrupt, so timer for healer dispel, not cast
		else--Actual heroic/normal destro form
			--no timers. need logs.
			--timerRainOfFireCD:Start(13)
			--timerChaosBoltCD:Start(15)
			--timerImmolateCD:Start(22)
		end
	elseif spellId == 114268 then
		DBM:EndCombat(self)
	end
end
