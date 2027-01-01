local mod	= DBM:NewMod(1827, "DBM-Party-Legion", 11, 860)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(114329, 114522, 114330, 114328)
mod:SetEncounterID(1957)--Shared (so not used for encounter START since it'd fire 3 mods)
mod:DisableESCombatDetection()--However, with ES disabled, EncounterID can be used for BOSS_KILL/ENCOUNTER_END
mod:SetUsedIcons(1)
--mod:SetHotfixNoticeRev(14922)
mod:SetBossHPInfoToHighest()
--mod.respawnTime = 30

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 228025 228019 227987 232153",
	"SPELL_AURA_APPLIED 228013 228221 228225 227985",
	"SPELL_AURA_REMOVED 232156 228221",
	"SPELL_PERIODIC_DAMAGE 228200",
	"SPELL_PERIODIC_MISSED 228200",
	"UNIT_DIED"
)

--TODO: Timers
--Babblet
local warnSevereDusting				= mod:Warning({type = "target", spellId = 228221, color = 2, legacyOption = "announce228221target"})
--Cogglestone
local warnKaraKazham				= mod:Warning({type = "spell", spellId = 232153, color = 1, legacyOption = "announce232153spell"})

--Luminore
local warnBurningBlaze			= mod:Warning({type = "move", spellId = 228193, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn228193move"})
local warnHeatWave				= mod:Warning({type = "interrupt", spellId = 228025, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn228025interrupt"})
--Mrs.Cauldrons
local warnDrenched				= mod:Warning({type = "moveto", spellId = 228013, color = 1, special = true, legacyOption = "SpecWarn228013moveto"})--Voice?
local warnLeftovers				= mod:Warning({type = "interrupt", spellId = 228019, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn228019interrupt"})
--Babblet
local warnSevereDustingRun			= mod:Warning({type = "run", spellId = 228221, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn228221run"})
local warnSultryheat			= mod:Warning({type = "dispel", spellId = 228225, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn228225dispel"})
--Coggleston
local warnDentArmor				= mod:Warning({type = "defensive", spellId = 227985, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn227985defensive"})
local warnDinnerBell			= mod:Warning({type = "interrupt", spellId = 227987, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn227987interrupt"})

--Luminore
local timerHeatWaveCD				= mod:NewCDTimer(26, 228025, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--Mrs.Cauldrons
local timerLeftoversCD				= mod:NewCDTimer(17, 228019, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--Babblet
local timerSevereDustingCD			= mod:NewCDTimer(12, 228221, nil, nil, nil, 3)
--Coggleston
local timerDentArmorCD				= mod:NewCDTimer(20, 227985, nil, "Tank|Healer", nil, 5)
local timerDinnerBellCD				= mod:NewCDTimer(10.9, 227987, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

--local berserkTimer				= mod:NewBerserkTimer(300)

mod:AddSetIconOption("SetIconOnDusting", 228221, true, 0, {1})
--mod:AddInfoFrameOption(198108, false)

local burningBlaze = DBM:GetSpellName(228193)

function mod:OnCombatStart(delay)
	self:SetStage(1)
	timerLeftoversCD:Start(7.3-delay)
	timerHeatWaveCD:Start(31.6-delay)
end

function mod:OnCombatEnd()

end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 228025 then
		timerHeatWaveCD:Start()
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHeatWave:Show(args.sourceName)
			warnHeatWave:Play("kickcast")
		end
	elseif spellId == 228019 then
		timerLeftoversCD:Start()
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnLeftovers:Show(args.sourceName)
			warnLeftovers:Play("kickcast")
		end
	elseif spellId == 227987 then
		timerDinnerBellCD:Start()
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDinnerBell:Show(args.sourceName)
			warnDinnerBell:Play("kickcast")
		end
	elseif spellId == 232153 then
		warnKaraKazham:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 228013 then
		if args:IsPlayer() then
			warnDrenched:Show(burningBlaze)
		end
	elseif spellId == 228221 then
		timerSevereDustingCD:Update(0, 12)
		if args:IsPlayer() then
			warnSevereDustingRun:Show()
			warnSevereDustingRun:Play("justrun")
			warnSevereDustingRun:ScheduleVoice(1, "keepmove")
		else
			warnSevereDusting:Show(args.destName)
		end
		if self.Options.SetIconOnDusting then
			self:SetIcon(args.destName, 1)
		end
	elseif spellId == 228225 and not args:IsDestTypePlayer() then
		warnSultryheat:Show(args.destName)
		warnSultryheat:Play("dispelnow")
	elseif spellId == 227985 then
		timerDentArmorCD:Start()
		if args:IsPlayer() then
			warnDentArmor:Show()
			warnDentArmor:Play("defensive")
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 232156 then--Spectral Service
		self:SetStage(2)
		timerDinnerBellCD:Start(8)
		timerDentArmorCD:Start(15.5)
	elseif spellId == 228221 and self.Options.SetIconOnDusting then
		self:SetIcon(args.destName, 0)
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 228200 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnBurningBlaze:Show()
		warnBurningBlaze:Play("runaway")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 114329 then--Luminore
		timerHeatWaveCD:Stop()
	elseif cid == 114522 then--Mrs.Cauldrons
		timerLeftoversCD:Stop()
	elseif cid == 114330 then--Babblet
		timerSevereDustingCD:Stop()
	elseif cid == 114328 then--Coggleston (Needed, pretty sure fight is over here)

	end
end

--[[
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 206341 then

	end
end
--]]
