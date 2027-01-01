local mod	= DBM:NewMod(2454, "DBM-Party-Shadowlands", 9, 1194)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(176556, 176555, 176705)
mod:SetEncounterID(2441)
mod:SetUsedIcons(1)
mod:SetHotfixNoticeRev(20220405000000)
mod:SetZone(2441)

mod:RegisterCombat("combat")

--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(349663, true, 4)--Grip of Hunger
mod:AddCustomAlertSoundOption(349797, true, 2)--Grand Consumption
mod:AddCustomAlertSoundOption(349987, true, 2)--Venting Protocol
mod:AddCustomAlertSoundOption(350086, true, 4)--Whirling Annihilation
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(349663, true, 2, 0)
mod:AddCustomTimerOptions(349797, true, 3, 0)
mod:AddCustomTimerOptions(349987, true, 3, 0)
mod:AddCustomTimerOptions(349934, true, 2, 0)--Flagellation Protocol
mod:AddCustomTimerOptions(349954, true, 3, 0)--Purification Protocol
mod:AddCustomTimerOptions(350086, true, 2, 0)
mod:AddCustomTimerOptions(350101, true, 3, 0)
--Custom Aura Sounds
mod:AddAuraSoundOption(349627, true, 349627, 1, 1, "debuffyou", 17)--Gluttony
mod:AddAuraSoundOption(350101, true, 350101, 1, 1, "targetyou", 2)--Chains of Damnation

function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(349663, 567, "justrun", 2)
	self:EnableAlertOptions(349797, 568, "watchorb", 2)
	self:EnableAlertOptions(349987, 569, "watchorb", 2)
	self:EnableAlertOptions(350086, 572, "justrun", 2)

	self:EnableTimelineOptions(349663, 567)
	self:EnableTimelineOptions(349797, 568)
	self:EnableTimelineOptions(349987, 569)
	self:EnableTimelineOptions(349934, 570)
	self:EnableTimelineOptions(349954, 571)
	self:EnableTimelineOptions(350086, 572)
	self:EnableTimelineOptions(350101, 573)

end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 349663 349797 349987 349934 349954 350086 350101",
	"SPELL_CAST_SUCCESS 181089",
	"SPELL_AURA_APPLIED 349627 349933 349954 350037",
	"SPELL_AURA_REMOVED 349627 349933",
	"UNIT_DIED",
	"RAID_BOSS_WHISPER",
	"CHAT_MSG_MONSTER_SAY"
)
--]]

--TODO, find way of detecting hard mode timers
--[[
(ability.id = 349663 or ability.id = 349797 or ability.id = 349987 or ability.id = 349934 or ability.id = 349954 or ability.id = 350086 or ability.id = 350101) and type = "begincast"
 or ability.id = 181089 and type = "cast"
 or ability.id = 350037 and type = "applybuff"
 or target.id = 176556 and type = "death"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--[[
--Alcruux
mod:AddTimerLine(DBM:EJ_GetSectionInfo(23159))
local warnGluttony					= mod:Warning({type = "target", spellId = 349627, color = 1, noFilter = true, legacyOption = "announce349627target"})

local warnGluttonyYou				= mod:Warning({type = "you", spellId = 349627, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn349627you"})
local yellGluttony					= mod:NewYell(349627)
local yellGluttonyFades				= mod:NewShortFadesYell(349627)
local warnGripofHunger			= mod:Warning({type = "run", spellId = 349663, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn349663run"})
local warnGrandConsumption		= mod:Warning({type = "dodge", spellId = 349797, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn349797dodge"})

local timerGripofHungerCD			= mod:NewCDTimer(23, 349663, nil, nil, nil, 2)--23-30
local timerGrandconsumptionCD		= mod:NewCDTimer(30, 349797, nil, nil, nil, 3)

mod:AddSetIconOption("SetIconOnGluttony", 349627, true, 0, {1})
--Achillite
mod:AddTimerLine(DBM:EJ_GetSectionInfo(23231))
local warnVentingProtocol		= mod:Warning({type = "dodge", spellId = 349987, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn349987dodge"})
local warnPurificationProtocol	= mod:Warning({type = "dispel", spellId = 349954, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn349954dispel"})

local timerAchilliteCD				= mod:NewNextTimer(23, -23231, nil, nil, nil, 1, "132349")
local timerVentingProtocolCD		= mod:NewCDTimer(26.6, 349987, nil, nil, nil, 3)
local timerFlagellationProtocolCD	= mod:NewCDTimer(23, 349934, nil, nil, nil, 3)
local timerPurificationProtocolCD	= mod:NewCDTimer(18.2, 349954, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)

mod:AddInfoFrameOption(349934, true)
--Venza Goldfuse
mod:AddTimerLine(DBM:EJ_GetSectionInfo(23241))
local warnWhirlingAnnihilation	= mod:Warning({type = "run", spellId = 350086, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn350086run"})
local warnChainsofDamnation		= mod:Warning({type = "switch", spellId = 350101, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn350101switch"})
local yellChainsofDamnation			= mod:NewYell(350101, nil, nil, nil, "YELL")

local timerVenzaCD					= mod:NewNextTimer(23, -23241, nil, nil, nil, 1, "132349")
local timerWhirlingAnnihilationCD	= mod:NewCDTimer(30.3, 350086, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerChainsofDamnationCD		= mod:NewCDCountTimer(30.3, 350101, nil, nil, nil, 1)

local activeBossGUIDS = {}
mod.vb.chainsCast = 0

function mod:OnCombatStart(delay)
	--Alcruux timers
	timerGripofHungerCD:Start(11.6-delay)
	timerGrandconsumptionCD:Start(24.2-delay)
	--if hardmode stuff then
		--timerAchilliteCD:Start(28-delay)
		--timerVenzaCD:Start(65-delay)
	--end
end

function mod:OnCombatEnd()
	table.wipe(activeBossGUIDS)
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 349663 then
		warnGripofHunger:Show()
		warnGripofHunger:Play("justrun")
		timerGripofHungerCD:Start()
	elseif spellId == 349797 then
		warnGrandConsumption:Show()
		warnGrandConsumption:Play("watchorb")
		timerGrandconsumptionCD:Start()
	elseif spellId == 349987 then
		warnVentingProtocol:Show()
		warnVentingProtocol:Play("watchorb")
		timerVentingProtocolCD:Start()
	elseif spellId == 349934 then
		timerFlagellationProtocolCD:Start()
	elseif spellId == 349954 then
		timerPurificationProtocolCD:Start()
	elseif spellId == 350086 then
		warnWhirlingAnnihilation:Show()
		warnWhirlingAnnihilation:Play("justrun")
		warnWhirlingAnnihilation:ScheduleVoice(1, "keepmove")
		timerWhirlingAnnihilationCD:Start()
	elseif spellId == 350101 then
		self.vb.chainsCast = self.vb.chainsCast + 1
		warnChainsofDamnation:Show()
		warnChainsofDamnation:Play("targetchange")
		timerChainsofDamnationCD:Start(self.vb.chainsCast == 1 and 21.8 or 29.1, self.vb.chainsCast+1)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 181089 then--Encounter Event
		local cid = self:GetCIDFromGUID(args.sourceGUID)
		if cid == 176555 then--Achillite
			timerPurificationProtocolCD:Start(2.4)
			timerFlagellationProtocolCD:Start(13.3)
			timerVentingProtocolCD:Start(19.5)
		elseif cid == 176705 then--Venza Gldfuse
			self.vb.chainsCast = 0
			timerChainsofDamnationCD:Start(4.8, 1)
			timerWhirlingAnnihilationCD:Start(15.7)
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 349627 then
		if args:IsPlayer() then
			warnGluttonyYou:Show()
			warnGluttonyYou:Play("targetyou")
			yellGluttony:Yell()
			yellGluttonyFades:Countdown(spellId)
		else
			warnGluttony:Show(args.destName)
		end
		if self.Options.SetIconOnGluttony then
			self:SetIcon(args.destName, 1)
		end
	elseif spellId == 349933 then
		if self.Options.InfoFrame then
			local bossUnitID = self:GetUnitIdFromGUID(args.destGUID)
			DBM.InfoFrame:SetHeader(args.spellName)
			DBM.InfoFrame:Show(2, "enemyabsorb", nil, args.amount, bossUnitID)
		end
	elseif spellId == 349954 then
		warnPurificationProtocol:CombinedShow(0.3, args.destName)
		warnPurificationProtocol:ScheduleVoice(0.3, "helpdispel")
	elseif spellId == 350037 then--Achillite "dying" (doesn't fire UNIT_DIED)
		timerVentingProtocolCD:Stop()
		timerFlagellationProtocolCD:Stop()
		timerPurificationProtocolCD:Stop()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 349627 then
		if args:IsPlayer() then
			yellGluttonyFades:Cancel()
		end
		if self.Options.SetIconOnGluttony then
			self:SetIcon(args.destName, 0)
		end
	elseif spellId == 349933 then
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 176556 then--Alcruux
		timerGripofHungerCD:Stop()
		timerGrandconsumptionCD:Stop()
	end
end

function mod:RAID_BOSS_WHISPER(msg)
	if msg:find("350101") then
		yellChainsofDamnation:Yell()
	end
end

function mod:CHAT_MSG_MONSTER_SAY(msg)
	--"<457.34 22:32:38> [CHAT_MSG_MONSTER_SAY] Are rampaging beasts ruining your day? We have the solution!#Xy'noc###Omegal##0#0##0#1027#nil#0#false#false#false#false", -- [6130]
	--"<480.65 22:33:01> [INSTANCE_ENCOUNTER_ENGAGE_UNIT] Fake Args:#boss1#true#true#true#Achillite#Creature-0-4228-2441-29407-176555-00002A9633#elite#1982340#bo
	--"<481.86 22:33:02> [CLEU] SPELL_CAST_SUCCESS#Creature-0-4228-2441-29407-176555-00002A9633#Achillite##nil#181089#Encounter Event#nil#nil", -- [6420]
	if (msg == L.AchilliteRPTrigger or msg:find(L.AchilliteRPTrigger)) then
		self:SendSync("AchilliteRP")
	--"<506.68 22:33:27> [CHAT_MSG_MONSTER_SAY] Now's my chance! That axe is mine!#Venza Goldfuse###Omegal##0#0##0#1039#nil#0#false#false#false#false", -- [6741]
	--"<530.43 22:33:51> [INSTANCE_ENCOUNTER_ENGAGE_UNIT] Fake Args:#boss1#true#true#true#Achillite#Creature-0-4228-2441-29407-176555-00002A9633#elite#43829#boss2#true#true#true#Venza Goldfuse#Creature-0-4228-2441-29407-176705-00002A
	--"<530.43 22:33:51> [CLEU] SPELL_CAST_SUCCESS#Creature-0-4228-2441-29407-176705-00002A9633#Venza Goldfuse##nil#181089#Encounter Event#nil#nil", -- [7113]
	elseif (msg == L.VenzaRPTrigger or msg:find(L.VenzaRPTrigger)) then
		self:SendSync("VenzaRP")
	end
end

function mod:OnSync(msg)
	if not self:IsInCombat() then return end
	if msg == "AchilliteRP" then
		timerAchilliteCD:Start(23.3)
	elseif msg == "VenzaRP" then
		timerVenzaCD:Start(23.7)
	end
end
--]]
