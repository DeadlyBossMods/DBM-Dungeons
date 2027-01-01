local mod	= DBM:NewMod(2455, "DBM-Party-Shadowlands", 9, 1194)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(177269)
mod:SetEncounterID(2442)
mod:SetHotfixNoticeRev(20220405000000)
mod:SetZone(2441)

mod:RegisterCombat("combat")

--TODO, add 351057/599 if it has a blizzard bar
--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(350796, true, 2)--Hyperlight Spark
mod:AddCustomAlertSoundOption(351124, "Dps", 1)--Summon Ass
mod:AddCustomAlertSoundOption(353632, false, 1)--Collapsing Star
mod:AddCustomAlertSoundOption(351064, true, 2)--Power Overwhelming
mod:AddCustomAlertSoundOption(351096, true, 2)--Energy Fragmentation
mod:AddCustomAlertSoundOption(351646, true, 2)--Hyperlight Nova
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(350796, true, 5, 0)
mod:AddCustomTimerOptions(351124, true, 1, 0)
mod:AddCustomTimerOptions(353632, true, 5, 0)
mod:AddCustomTimerOptions(351064, true, 6, 0)
mod:AddCustomTimerOptions(351096, true, 3, 0)
mod:AddCustomTimerOptions(351646, true, 3, 0)

function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(350796, 595, "specialsoon", 2)
	self:EnableAlertOptions(351124, 596, "mobsoon", 2)
	self:EnableAlertOptions(353632, 597, "helpsoak", 1)
	self:EnableAlertOptions(351064, 598, "specialsoon", 2)
	self:EnableAlertOptions(351096, 600, "watchwave", 2)
	self:EnableAlertOptions(351646, 601, "watchstep", 2)

	self:EnableTimelineOptions(350796, 595)
	self:EnableTimelineOptions(351124, 596)
	self:EnableTimelineOptions(353632, 597)
	self:EnableTimelineOptions(351064, 598)
	self:EnableTimelineOptions(351096, 600)
	self:EnableTimelineOptions(351646, 601)
end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 350796 355922 353635 351119 350875 351096 351646",
	"SPELL_CAST_SUCCESS 181089 351124",
	"SPELL_AURA_APPLIED 357190 350804 351086",
	"SPELL_AURA_APPLIED_DOSE 350804",
	"SPELL_AURA_REMOVED 350804 351086"
)
--]]

--TODO, figure out right P1 hyperlight id
--TODO, verify the kind of mechanics that nova and fragmentation are
--[[
(ability.id = 350796 or ability.id = 355922 or ability.id = 353635 or ability.id = 350875 or ability.id = 351096) and type = "begincast"
 or ability.id = 351646 and source.id = 180863 and type = "begincast"
 or (ability.id = 181089 or ability.id = 351124) and type = "cast"
 or ability.id = 351086 and (type = "applybuff" or type = "removebuff")
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or ability.id = 351119 and type = "begincast"
--]]
--[[
--Stage One: Final Preparations
mod:AddTimerLine(DBM:EJ_GetSectionInfo(23344))
local warnCollapsingStar			= mod:Warning({type = "count", spellId = 353635, color = 2, legacyOption = "announce353635count"})
local warnCollapsingEnergy			= mod:Warning({type = "stack", spellId = 353635, color = 1, legacyOption = "announce353635stack"})
local warnCollapsingEnergyOver		= mod:Warning({type = "fades", spellId = 353635, color = 0, legacyOption = "announce353635fades"})

local warnHyperlightSpark		= mod:Warning({type = "count", spellId = 350796, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn350796count"})
local warnSummonAssassins		= mod:Warning({type = "switch", spellId = 351124, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn351124switch"})
local warnShurikenBlitz			= mod:Warning({type = "interruptcount", spellId = 351119, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kick2r", legacyOption = "SpecWarn351119interruptcount"})

local timerHyperlightSparkCD		= mod:NewCDTimer(15.7, 350796, nil, nil, nil, 3)
local timerCollapsingStarCD			= mod:NewNextTimer(60, 353635, nil, nil, nil, 5)
local timerSummonAssassinsCD		= mod:NewCDTimer(41.1, 351124, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

mod:AddInfoFrameOption(357190, true)
--Stage Two: Power Overwhelming
mod:AddTimerLine(DBM:EJ_GetSectionInfo(23340))
local warnPhase2					= mod:Warning({type = "stage", spellId = 2, color = 1, voiceVersion = 2, legacyOption = "announce2stage"})
local warnPowerOverwhelmingEnded	= mod:Warning({type = "ends", spellId = 351086, color = 0, legacyOption = "announce351086ends"})
local warnHyperlightJolt			= mod:Warning({type = "count", spellId = 350875, color = 2, legacyOption = "announce350875count"})

local warnPowerOverwhelming		= mod:Warning({type = "spell", spellId = 351086, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn351086spell"})
local warnEnergyFragmentation	= mod:Warning({type = "dodge", spellId = 351096, color = 2, special = true, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn351096dodge"})
local warnHyperlightNova		= mod:Warning({type = "dodge", spellId = 351646, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn351646dodge"})

local timerPowerOverwhelmingCD		= mod:NewNextTimer(65, 351086, nil, nil, nil, 6)
local timerEnergyFragmentationCD	= mod:NewCDTimer(38.8, 351096, nil, nil, nil, 3)
local timerHyperlightNovaCD			= mod:NewCDTimer(38.8, 351646, nil, nil, nil, 3)

mod.vb.hyperlightCount = 0
mod.vb.starCount = 0
local castsPerGUID = {}

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.hyperlightCount = 0
	self.vb.starCount = 0
	table.wipe(castsPerGUID)
	timerSummonAssassinsCD:Start(6.0-delay)
	timerHyperlightSparkCD:Start(11.1-delay)
	timerCollapsingStarCD:Start(20.2-delay)
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 350796 or spellId == 355922 then--350796 confirmed, maybe 355922 used on heroic or hard mode?
		self.vb.hyperlightCount = self.vb.hyperlightCount + 1
		warnHyperlightSpark:Show(self.vb.hyperlightCount)
		warnHyperlightSpark:Play("specialsoon")
		timerHyperlightSparkCD:Start()
	elseif spellId == 353635 then
		self.vb.starCount = self.vb.starCount + 1
		warnCollapsingStar:Show(self.vb.starCount)
		if self:GetStage(1) then
			timerCollapsingStarCD:Start(60)
		end
	elseif spellId == 351119 then
		if not castsPerGUID[args.sourceGUID] then
			castsPerGUID[args.sourceGUID] = 0
		end
		castsPerGUID[args.sourceGUID] = castsPerGUID[args.sourceGUID] + 1
		local count = castsPerGUID[args.sourceGUID]
		if self:CheckInterruptFilter(args.sourceGUID, false, false) then
			warnShurikenBlitz:Show(args.sourceName, count)
			if count == 1 then
				warnShurikenBlitz:Play("kick1r")
			elseif count == 2 then
				warnShurikenBlitz:Play("kick2r")
			elseif count == 3 then
				warnShurikenBlitz:Play("kick3r")
			elseif count == 4 then
				warnShurikenBlitz:Play("kick4r")
			elseif count == 5 then
				warnShurikenBlitz:Play("kick5r")
			else
				warnShurikenBlitz:Play("kickcast")
			end
		end
	elseif spellId == 350875 then
		self.vb.hyperlightCount = self.vb.hyperlightCount + 1
		warnHyperlightJolt:Show(self.vb.hyperlightCount)
	elseif spellId == 351096 then
		warnEnergyFragmentation:Show()
		warnEnergyFragmentation:Play("watchwave")--wave or orb?
		timerEnergyFragmentationCD:Start()
	elseif spellId == 351646 and self:AntiSpam(3, 2) then
		warnHyperlightNova:Show()
		warnHyperlightNova:Play("watchstep")
		timerHyperlightNovaCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 181089 then
		self:SetStage(2)
		self.vb.starCount = 0
		warnPhase2:Show()
		warnPhase2:Play("ptwo")
		timerHyperlightSparkCD:Stop()
		timerCollapsingStarCD:Stop()
		timerSummonAssassinsCD:Stop()
		timerEnergyFragmentationCD:Stop()
		timerHyperlightNovaCD:Stop()

		timerEnergyFragmentationCD:Start(19.4)
		timerHyperlightNovaCD:Start(40)
	elseif spellId == 351124 then
		warnSummonAssassins:Show()
		warnSummonAssassins:Play("mobsoon")
		timerSummonAssassinsCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 357190 then
		if self.Options.InfoFrame and not DBM.InfoFrame:IsShown() then
			DBM.InfoFrame:SetHeader(args.spellName)
			DBM.InfoFrame:Show(5, "playerbaddebuff", 357190)
		end
	elseif spellId == 350804 then
		if args:IsPlayer() then
			warnCollapsingEnergy:Show(args.destName, args.amount or 1)
		end
	elseif spellId == 351086 then
		self.vb.hyperlightCount = 0
		warnPowerOverwhelming:Show()
		warnPowerOverwhelming:Play("specialsoon")
		--Below timers are 38 unless overwhelming happens, then at least 12 seconds added to both because of the two 6 second jolt casts
		--However there is still a 50-57 variance once time is added. This is just spell queuing
		--Could probably further correct by detecting when either of these will collide with collapsing star, but it's a 5 man boss so meh
		timerEnergyFragmentationCD:AddTime(12)
		timerHyperlightNovaCD:AddTime(12)
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 350804 and args:IsPlayer() then
		warnCollapsingEnergyOver:Show()
	elseif spellId == 351086 then
		warnPowerOverwhelmingEnded:Show()
		timerCollapsingStarCD:Start(25)
		timerPowerOverwhelmingCD:Start(65.2)
	end
end
--]]
