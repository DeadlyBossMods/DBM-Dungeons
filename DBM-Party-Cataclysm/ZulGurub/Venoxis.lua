local mod	= DBM:NewMod(175, "DBM-Party-Cataclysm", 11, 76)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52155)
mod:SetEncounterID(1178)
mod:SetUsedIcons(7, 8)
mod:SetZone(859)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 96842"
)

mod:RegisterEvents(
	"SPELL_AURA_APPLIED 96477 96509 96512 96466",
	"SPELL_AURA_REMOVED 96466 96477"
)

--Regular Warnings
local warnWordHethiss		= mod:Warning({type = "spell", spellId = 96560, color = 1, legacyOption = "announce96560spell"})
local warnBreathHethiss		= mod:Warning({type = "spell", spellId = 96509, color = 2, legacyOption = "announce96509spell"})
local warnToxicLink			= mod:Warning({type = "target", spellId = 96477, color = 3, noFilter = true, legacyOption = "announce96477target"})
local warnBlessing			= mod:Warning({type = "spell", spellId = 96512, color = 2, legacyOption = "announce96512spell"})

--Special Warnings
local warnWhisperHethiss= mod:Warning({type = "interrupt", spellId = 96466, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn96466interrupt"})
local warnToxicLinkYou		= mod:Warning({type = "you", spellId = 96477, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn96477you"})
local warnBloodvenom	= mod:Warning({type = "spell", spellId = 96842, color = 2, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn96842spell"})
local warnPoolAcridTears= mod:Warning({type = "move", spellId = 96521, color = 1, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn96521move"})
local warnEffusion		= mod:Warning({type = "move", spellId = 96680, color = 1, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn96680move"})

local timerWhisperHethiss	= mod:NewTargetTimer(8, 96466, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBreathHethiss	= mod:NewNextTimer(12, 96509, nil, nil, nil, 3)
local timerToxicLinkCD		= mod:NewNextTimer(14, 96477, nil, nil, nil, 3)--13-15 second variations, 14 will be a good medium

mod:AddSetIconOption("SetIconOnToxicLink", 96477, true, 0, {7, 8})

mod.vb.toxicLinkIcon = 8
local toxicLinkTargets = {}

local function warnToxicLinkTargets(self)
	warnToxicLink:Show(table.concat(toxicLinkTargets, "<, >"))
	table.wipe(toxicLinkTargets)
	self.vb.toxicLinkIcon = 8
end

function mod:OnCombatStart(delay)
	timerToxicLinkCD:Start(12-delay)
	self.vb.toxicLinkIcon = 8
	table.wipe(toxicLinkTargets)
	if not self:IsTrivial() then--Only warning that uses these events is remorseless winter and that warning is completely useless spam for level 90s.
		self:RegisterShortTermEvents(
			"SPELL_DAMAGE 96685 96521",
			"SPELL_MISSED 96685 96521"
		)
	end
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 96477 then
		toxicLinkTargets[#toxicLinkTargets + 1] = args.destName
		if self:IsInCombat() then--only start cd timer on boss fight, not when trash does it.
			timerToxicLinkCD:Start()
		end
		if args:IsPlayer() then
			warnToxicLinkYou:Show()
			warnToxicLinkYou:Play("targetyou")
		end
		if self.Options.SetIconOnToxicLink then
			self:SetIcon(args.destName, self.vb.toxicLinkIcon, 10)
		end
		self.vb.toxicLinkIcon = self.vb.toxicLinkIcon - 1
		self:Unschedule(warnToxicLinkTargets)
		self:Schedule(0.2, warnToxicLinkTargets, self)
	elseif args.spellId == 96509 then
		warnBreathHethiss:Show()
		timerBreathHethiss:Start()
	elseif args.spellId == 96512 then
		warnBlessing:Show()
	elseif args.spellId == 96466 and args:IsDestTypePlayer() then
		timerWhisperHethiss:Start(args.destName)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnWhisperHethiss:Show(args.sourceName)
			warnWhisperHethiss:Play("kickcast")
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 96466 then
		timerWhisperHethiss:Cancel(args.destName)
	elseif args.spellId == 96477 then
		if self.Options.SetIconOnToxicLink then
			self:SetIcon(args.destName, 0)
		end
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 96842 then
		warnBloodvenom:Show()
		warnBloodvenom:Play("runaway")
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 96685 and self:AntiSpam(3, 1) and destGUID == UnitGUID("player") then
		warnEffusion:Show()
		warnEffusion:Play("watchfeet")
	elseif spellId == 96521 and self:AntiSpam(3, 2) and destGUID == UnitGUID("player") then
		warnPoolAcridTears:Show()
		warnPoolAcridTears:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
