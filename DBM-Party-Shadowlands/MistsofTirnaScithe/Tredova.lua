local mod	= DBM:NewMod(2405, "DBM-Party-Shadowlands", 3, 1184)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(164517)
mod:SetEncounterID(2393)
mod:SetHotfixNoticeRev(20240808000000)
mod:SetUsedIcons(1, 2, 3, 4, 5)--Probably doesn't use all 5, unsure number of mind link targets at max inteligence/energy
mod:SetZone(2290)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 322550 322614 337235 337249 337255 463602",
	"SPELL_CAST_SUCCESS 322614 322654",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 322527 331172 322648 322563",
	"SPELL_AURA_REMOVED 322450 322527 331172 322648",
	"SPELL_PERIODIC_DAMAGE 326309",
	"SPELL_PERIODIC_MISSED 326309"
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Timers can't be fixed until numerous transcriptor logs, without boss energy can't start mark prey timer up mid fight or update CD on other abilities cast more often at higher energy
--[[
(ability.id = 463602 or ability.id = 322550) and type = "begincast"
 or (ability.id = 322614 or ability.id = 322654 or ability.id = 322563) and type = "cast"
 or (ability.id = 322527 or ability.id = 322450) and (type = "applybuff" or type = "removebuff" or type = "applydebuff" or type = "removedebuff")
 or (ability.id = 337235 or ability.id = 337249 or ability.id = 337255) and type = "begincast"
 or blockedAbility.id = 322450
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnMarkedPrey				= mod:Warning({type = "target", spellId = 322563, color = 2, noFilter = true, legacyOption = "announce322563target"})
--local warnInfestor					= mod:Warning({type = "text", text = "warnInfestor", color = 3, icon = 337235, spellId = 337235})

--Special Warnings
local warnConsumption			= mod:Warning({type = "dodge", spellId = 322450, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn322450dodge"})
--local warnConsumptionKick		= mod:Warning({type = "interrupt", spellId = 322450, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, legacyOption = "SpecWarn322450interrupt2"})
local warnAcceleratedIncubation	= mod:Warning({type = "switchcount", spellId = 322550, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn322550switchcount"})
local warnMindLink				= mod:Warning({type = "moveaway", spellId = 322648, color = 1, special = true, voiceVersion = 11, voice = "lineapart", legacyOption = "SpecWarn322648moveaway"})
local yellMindLink					= mod:NewYell(322648)
local warnMarkedPreyYou			= mod:Warning({type = "you", spellId = 322563, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn322563you"})
local warnAcidExpulsion			= mod:Warning({type = "dodgecount", spellId = 322654, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn322654dodgecount"})
local warnCoalescingPoison		= mod:Warning({type = "runcount", spellId = 463602, color = 4, special = true, voiceVersion = 12, difficulty = 4, voice = "pullin", legacyOption = "SpecWarn463602runcount"})
--local warnParasiticInfesterKick	= mod:Warning({type = "text", text = "specWarnParasiticInfesterKick", spellId = 337235, color = 1, special = true, voiceVersion = 2, difficulty = 4, icon = 337235})
--ocal yellParasiticInfester			= mod:NewYell(337235, L.Infester, true, "yellParasiticInfester")
local warnGTFO					= mod:Warning({type = "gtfo", spellId = 326309, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn326309gtfo"})

--All timers are now 35 and all reset to pull timers on shield interrupt
local timerAcceleratedIncubationCD	= mod:NewCDCountTimer(35, 322550, nil, nil, nil, 1)
local timerMindLinkCD				= mod:NewCDCountTimer(35, 322648, nil, nil, nil, 3)
local timerAcidExpulsionCD			= mod:NewCDCountTimer(35, 322654, nil, nil, nil, 3)
local timerCoalescingPoisonCD		= mod:NewCDCountTimer(35, 463602, nil, nil, nil, 1)
local timerMarkedPreyCD				= mod:NewCDCountTimer(35, 322563, nil, nil, nil, 3)
--local timerParasiticInfesterCD		= mod:NewTimer(23, "timerParasiticInfesterCD", 337235, nil, nil, 4, DBM_COMMON_L.MYTHIC_ICON..DBM_COMMON_L.INTERRUPT_ICON, true)--23-26.3 (mostly 25-26)

mod:AddInfoFrameOption(322527, true)
mod:AddSetIconOption("SetIconOnMindLink", 322648, true, 0, {1, 2, 3, 4, 5})

mod.vb.mindLinkIcon = 1
mod.vb.inubationCount = 0
mod.vb.mindlinkCount = 0
mod.vb.expulsionCount = 0
mod.vb.poisonCount = 0
--mod.vb.parasiteCount = 0

--[[
function mod:InfesterTarget(targetname, uId)
	if not targetname then return end
	warnInfestor:Show(targetname)
	if targetname == UnitName("player") then
		yellParasiticInfester:Yell()
	end
end
--]]

--Sometimes boss skips first accelerated incubation after shield interrupt
--So we have to detect this and restart timer for 2nd cast
local function FixBlizzardBug(self)
	self.vb.inubationCount = self.vb.inubationCount + 1
	--"Accelerated Incubation-322550-npc:164517-00006F8E89 = pull:11.0, 40.3, 52.6, 35.0",
	timerAcceleratedIncubationCD:Start(30, self.vb.inubationCount+1)
end

function mod:OnCombatStart(delay)
	self.vb.mindLinkIcon = 1
	self.vb.inubationCount = 0
	self.vb.mindlinkCount = 0
	self.vb.expulsionCount = 0
	self.vb.poisonCount = 0
	--self.vb.parasiteCount = 0
	timerAcidExpulsionCD:Start(6.9-delay, 1)
	timerAcceleratedIncubationCD:Start(10.9-delay, 1)
	timerMindLinkCD:Start(24.9-delay, 1)
	if self:IsMythic() then
		timerCoalescingPoisonCD:Start(26-delay, 1)
	end
	--if self:IsMythic() then
	--	timerParasiticInfesterCD:Start(11.7-delay, 1)
	--end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 322550 then
		self:Unschedule(FixBlizzardBug)
		self.vb.inubationCount = self.vb.inubationCount + 1
		warnAcceleratedIncubation:Show(self.vb.inubationCount)
		warnAcceleratedIncubation:Play("killmob")
		timerAcceleratedIncubationCD:Start(nil, self.vb.inubationCount+1)
	elseif spellId == 322614 then
		self.vb.mindLinkIcon = 2
	elseif spellId == 463602 then
		self.vb.poisonCount = self.vb.poisonCount + 1
		warnCoalescingPoison:Show(self.vb.poisonCount)
		warnCoalescingPoison:Play("pullin")
		warnCoalescingPoison:ScheduleVoice(2, "justrun")
		timerCoalescingPoisonCD:Start(nil, self.vb.poisonCount+1)
	--elseif spellId == 337235 or spellId == 337249 or spellId == 337255 then
	--	self.vb.parasiteCount = self.vb.parasiteCount + 1
	--	self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "InfesterTarget", 0.1, 8)
	--	timerParasiticInfesterCD:Start(nil, self.vb.parasiteCount)
	--	if self:CheckInterruptFilter(args.sourceGUID, false, true) then
	--		warnParasiticInfesterKick:Show(args.sourceName, self.vb.parasiteCount)
	--		warnParasiticInfesterKick:Play("kickcast")
	--	end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 322614 then
		self.vb.mindLinkIcon = 2
		self.vb.mindlinkCount = self.vb.mindlinkCount + 1
		timerMindLinkCD:Start(nil, self.vb.mindlinkCount+1)
	elseif spellId == 322654 and self:AntiSpam(3, 1) then
		self.vb.expulsionCount = self.vb.expulsionCount + 1
		warnAcidExpulsion:Show(self.vb.expulsionCount)
		warnAcidExpulsion:Play("watchstep")
		timerAcidExpulsionCD:Start(nil, self.vb.expulsionCount+1)
	end
end

function mod:SPELL_INTERRUPT(args)
	if type(args.extraSpellId) == "number" and (args.extraSpellId == 337235 or args.extraSpellId == 337249 or args.extraSpellId == 337255) then
		self:UnscheduleMethod("BossTargetScanner")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 322527 then--Gorging Shield (Consumption starting)
		self:Unschedule(FixBlizzardBug)
		timerMindLinkCD:Stop()
		timerAcidExpulsionCD:Stop()
		timerMarkedPreyCD:Stop()
		timerAcceleratedIncubationCD:Stop()
		timerCoalescingPoisonCD:Stop()
		if self:AntiSpam(3, 1) then
			warnConsumption:Show()
			warnConsumption:Play("watchstep")
		end
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(args.spellName)
			DBM.InfoFrame:Show(2, "enemyabsorb", nil, args.amount, "boss1")
		end
	elseif spellId == 331172 or spellId == 322648 then
		if self.Options.SetIconOnMindLink then
			--Always set Star on parent link
			self:SetIcon(args.destName, spellId == 322648 and 1 or self.vb.mindLinkIcon)
		end
		if args:IsPlayer() then
			warnMindLink:Show()
			warnMindLink:Play("lineapart")
			yellMindLink:Yell()
		end
		if spellId == 331172 then
			self.vb.mindLinkIcon = self.vb.mindLinkIcon + 1
			--if self.vb.mindLinkIcon == 6 then
			--	self.vb.mindLinkIcon = 2
			--end
		end
	elseif spellId == 322563 then
		if args:IsPlayer() then
			warnMarkedPreyYou:Show()
			warnMarkedPreyYou:Play("targetyou")
		else
			warnMarkedPrey:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 322450 then--Consumption ended
		--TODO, maybe update timers that are all spell queued at this point, which will
		timerAcidExpulsionCD:Start(6.9, self.vb.expulsionCount+1)
		timerAcceleratedIncubationCD:Start(10.9, self.vb.inubationCount+1)
		self:Unschedule(FixBlizzardBug)
		self:Schedule(15.9, FixBlizzardBug, self)
		timerMarkedPreyCD:Start(14.5, self.vb.mindlinkCount+1)
		timerMindLinkCD:Start(24.9, self.vb.mindlinkCount+1)
		if self:IsMythic() then
			timerCoalescingPoisonCD:Start(26, self.vb.poisonCount+1)
		end
	elseif spellId == 322527 then--Gorging Shield
--		warnConsumptionKick:Show(args.destName)
--		warnConsumptionKick:Play("kickcast")
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 326309 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

--[[
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 257453  then

	end
end
--]]
