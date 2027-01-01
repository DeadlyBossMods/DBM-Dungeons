local mod	= DBM:NewMod(2452, "DBM-Party-Shadowlands", 9, 1194)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(176564)
mod:SetEncounterID(2440)
mod:SetHotfixNoticeRev(20220405000000)
mod:SetZone(2441)

mod:RegisterCombat("combat")

--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(359028, true, 2)--Security Slam
mod:AddCustomAlertSoundOption(350919, true, 2)--Crowd Control
mod:AddCustomAlertSoundOption(350922, false, 1)--Menacing Shout (off by default since no way to filter interrupts by target or CD anymore)
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(359028, true, 5, 0)
mod:AddCustomTimerOptions(350919, true, 3, 0)
mod:AddCustomTimerOptions(350922, true, 4, 0)
mod:AddCustomTimerOptions(353835, true, 3, 0)--Suppression Spark
--Custom Aura Sounds
mod:AddAuraSoundOption(353835, true, 353835, 1, 1, "debuffyou", 17)
mod:AddAuraSoundOption(355439, true, 355439, 1, 1, "range5", 2)

function mod:OnLimitedCombatStart()
	if self:IsTank() then
		self:EnableAlertOptions(359028, 578, "defensive", 2)
	end
	self:EnableAlertOptions(350919, 579, "frontal", 15)
	self:EnableAlertOptions(350922, 580, "kickcast", 2)

	self:EnableTimelineOptions(359028, 578)
	self:EnableTimelineOptions(350919, 579)
	self:EnableTimelineOptions(350922, 580)
	self:EnableTimelineOptions(353835, 581)

end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 350916 350922 355438 350919 359028 357404 357513 357436 357542 359222",
	"SPELL_CAST_SUCCESS 181089 1244630",
	"SPELL_AURA_APPLIED 353706 353835",
	"SPELL_AURA_REMOVED 353706",
	"UNIT_DIED"
)
--]]

--https://ptr.wowhead.com/spell=348566/throw-drink target scanable/worth adding chat yell to?
--https://ptr.wowhead.com/spell=353826/carrying-drink can be used to detect Brawling Patron spawns?
--[[
(ability.id = 350916 or ability.id = 359028 or ability.id = 350916 or ability.id = 350922 or ability.id = 355438 or ability.id = 350919 or ability.id = 357404 or ability.id = 357513 or ability.id = 357436 or ability.id = 357542 or ability.id = 359222) and type = "begincast"
 or ability.id = 181089 and type = "cast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--[[
--Stage One: Unruly Patrons
local warnRottenFood				= mod:Warning({type = "spell", spellId = 359222, color = 1, legacyOption = "announce359222spell"})
local warnSuppression				= mod:Warning({type = "target", spellId = 353835, color = 1, noFilter = true, legacyOption = "announce353835target"})
local warnSoundblast				= mod:Warning({type = "target", spellId = 1244630, color = 1, optionDefault = "Healer", noFilter = true, legacyOption = "announce1244630target"})--Hard Mode
--Stage Two: Closing Time

--Hard Mode
local warnDrumroll					= mod:Warning({type = "spell", spellId = 357513, color = 1, legacyOption = "announce357513spell"})
local warnRipChord					= mod:Warning({type = "spell", spellId = 357542, color = 1, legacyOption = "announce357542spell"})

--Stage One: Unruly Patrons
local warnSecuritySlam			= mod:Warning({type = "defensive", spellId = 350916, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn350916defensive"})--Reused for boss too
local warnMenacingShout			= mod:Warning({type = "interrupt", spellId = 350922, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn350922interrupt"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 320366, color = 1, special = true, voiceVersion = 8})
--Stage Two: Closing Time
local warnSupressionSpark		= mod:Warning({type = "moveaway", spellId = 350916, color = 2, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn350916moveaway"})
local warnCrowdControl			= mod:Warning({type = "dodge", spellId = 350919, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn350919dodge"})
--Hard Mode Mechanics
local warnDischordantSong		= mod:Warning({type = "interrupt", spellId = 357404, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn357404interrupt"})
local warnInfectiousSolo		= mod:Warning({type = "run", spellId = 357436, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn357436run"})

--Stage One: Unruly Patrons
--Oasis Security
local timerRottenFoodCD					= mod:NewNextTimer(10, 359222, nil, nil, nil, 3)
local timerSecuritySlamCD				= mod:NewCDTimer(13.7, 350916, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Reused for boss too
local timerMenacingShoutCD				= mod:NewCDTimer(15.8, 350922, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Reused for boss too
--Stage Two: Closing Time
local timerSupressionSparkCD			= mod:NewCDTimer(37.6, 355438, nil, nil, nil, 2, nil, DBM_COMMON_L.TANK_ICON)
local timerCrowdControlCD				= mod:NewCDTimer(21.8, 350919, nil, nil, nil, 3)
--Hard Mode Timers
local timerDischordantSongCD			= mod:NewCDNPTimer(18.2, 357404, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerDrumrollCD					= mod:NewCDNPTimer(27.4, 357513, nil, nil, nil, 2)
local timerInfectiousSoloCD				= mod:NewCDNPTimer(20.2, 357436, nil, nil, nil, 2)
local timerRipChordCD					= mod:NewCDNPTimer(16.6, 357542, nil, nil, nil, 3)
local timerSoundblastCD					= mod:NewCDNPTimer(18.2, 1244630, nil, nil, nil, 3)

mod:AddNamePlateOption("NPAuraOnRowdy", 353706)

local activeBossGUIDS = {}

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self:RegisterZoneCombat(2441)
	timerRottenFoodCD:Start(20.5-delay)
	if self.Options.NPAuraOnRowdy then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
	end
end

function mod:OnCombatEnd()
	if not DBM:IsRestricted() then
		self:UnregisterZoneCombat(2441)
	end
	table.wipe(activeBossGUIDS)
	if self.Options.NPAuraOnRowdy then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 350916 or spellId == 359028 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 1) then
			warnSecuritySlam:Show()
			warnSecuritySlam:Play("defensive")
		end
		if spellId == 350916 then--Security Guards
			timerSecuritySlamCD:Start(13.7, args.sourceGUID)
		else--Boss (stage 2)
			timerSecuritySlamCD:Start(14.6, args.sourceGUID)--14.6-15.8 but lowest spell priority, meaming it's often queued a long time
		end
	elseif spellId == 350922 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMenacingShout:Show(args.sourceName)
			warnMenacingShout:Play("kickcast")
		end
		if args:GetSrcCreatureID() == 176563 then--Main boss
			timerMenacingShoutCD:Start(21.5, args.sourceGUID)
		else
			timerMenacingShoutCD:Start(23.1, args.sourceGUID)
		end
	elseif spellId == 355438 then
		warnSupressionSpark:Show()
		warnSupressionSpark:Play("scatter")
		timerSupressionSparkCD:Start()--Insufficient data to determine lowest time, only know FIRST and second usually 37-39 apart
	elseif spellId == 350919 then
		warnCrowdControl:Show()
		warnCrowdControl:Play("shockwave")
		timerCrowdControlCD:Stop()--Boss can stutter cast, no desire to get debug about it
		timerCrowdControlCD:Start()--21.8
	elseif spellId == 357404 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDischordantSong:Show(args.sourceName)
			warnDischordantSong:Play("kickcast")
		end
		timerDischordantSongCD:Start(nil, args.sourceGUID)
	elseif spellId == 357513 then
		warnDrumroll:Show()
		timerDrumrollCD:Start(nil, args.sourceGUID)
	elseif spellId == 357436 then
		warnInfectiousSolo:Show()
		warnInfectiousSolo:Play("justrun")
		timerInfectiousSoloCD:Start(nil, args.sourceGUID)
	elseif spellId == 357542 then
		warnRipChord:Show()
		timerRipChordCD:Start(nil, args.sourceGUID)
	elseif spellId == 359222 and self:AntiSpam(4, 2) then
		warnRottenFood:Show()
		timerRottenFoodCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 181089 then
		self:SetStage(2)
		timerSecuritySlamCD:Start(6.4, args.sourceGUID)--Boss version 6.4-8.6
		timerMenacingShoutCD:Start(12.1, args.sourceGUID)--Boss version
		timerSupressionSparkCD:Start(18.5)
		timerCrowdControlCD:Start(27.1)
	elseif spellId == 1244630 then
		warnSoundblast:Show(args.destName)
		timerSoundblastCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 353706 then
		if self.Options.NPAuraOnRowdy then
			DBM.Nameplate:Show(true, args.destGUID, spellId)
		end
	elseif spellId == 353835 then
		warnSuppression:CombinedShow(0.5, args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 353706 then
		if self.Options.NPAuraOnRowdy then
			DBM.Nameplate:Hide(true, args.destGUID, spellId)
		end
	end
end

--https://ptr.wowhead.com/npc=176565/disruptive-patron
--https://ptr.wowhead.com/npc=180159/brawling-patron
--https://ptr.wowhead.com/npc=176562/brawling-patron
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 179269 then--Oasis Security
		timerSecuritySlamCD:Stop(args.destGUID)
		timerMenacingShoutCD:Stop(args.destGUID)
	elseif cid == 180399 then--Evaile
		timerDischordantSongCD:Stop(args.destGUID)
	elseif cid == 180485 then--Hips
		timerDrumrollCD:Stop(args.destGUID)
	elseif cid == 180470 then--Verethian
		timerInfectiousSoloCD:Stop(args.destGUID)
	elseif cid == 180484 then--Vilt
		timerRipChordCD:Stop(args.destGUID)
	elseif cid == 180486 then--Dirtwhistle
		timerSoundblastCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 180470 then--Verethian
		timerInfectiousSoloCD:Start(9.4-delay, guid)
	elseif cid == 180399 then--Evaile
		timerDischordantSongCD:Start(16.1-delay, guid)
	elseif cid == 180485 then--Hips
		timerDrumrollCD:Start(5-delay, guid)
	elseif cid == 180484 then--Vilt
		timerRipChordCD:Start(16.4-delay, guid)
	elseif cid == 180486 then--Dirtwhistle
		timerSoundblastCD:Start(6-delay, guid)
	end
end
--]]
