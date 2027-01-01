if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("OperationFloodgateTrash", "DBM-Party-WarWithin", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true
mod:SetZone(2773)
mod:RegisterZoneCombat(2773)

mod:RegisterEvents(
	"SPELL_CAST_START 465754 474337 1216039 465682 462771 469818 1217496 469721 465827 463058 1214468 465666 465408 471733 461796 468726 468631",
	"SPELL_CAST_SUCCESS 462771 463058 1214468 469799 471733 471736 465120 465682",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 462771 463061 469799",
--	"SPELL_AURA_APPLIED_DOSE",
--	"SPELL_AURA_REMOVED",
	"UNIT_DIED",
	"RAID_BOSS_WHISPER",
	"UNIT_SPELLCAST_INTERRUPTED_UNFILTERED"
)

--TODO, Darkfuse Soldier Black Blood Wound stack counter?
--TODO, EZ-Thro Dynamite III general announce? (Venture Co Surveyor)
--[[
ability.id = 469818 and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 469818
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 231197) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 231197)
--]]
--local warnHorrifyingshrill					= mod:Warning({type = "cast", spellId = 434802, color = 3, legacyOption = "announce434802cast"})--High Prio Off interrupt
--Regular Warnings
local warnWarpBlood							= mod:Warning({type = "spell", spellId = 465827, color = 2, legacyOption = "announce465827spell"})
local warnRapidReconstruction				= mod:Warning({type = "spell", spellId = 465408, color = 1, legacyOption = "announce465408spell"})--Cast by Venture Co Architect when construction platform is destoryed
local warnJettisonkelp						= mod:Warning({type = "spell", spellId = 471736, color = 3, voiceVersion = 2, legacyOption = "announce471736spell"})
local warnWindUp							= mod:Warning({type = "spell", spellId = 465120, color = 2, legacyOption = "announce465120spell"})

--Special Warnings
local warnZepBarrage					= mod:Warning({type = "dodge", spellId = 1213704, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1213704dodge"})
local warnFlamethrower					= mod:Warning({type = "dodge", spellId = 465754, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn465754dodge"})
local warnShreddation					= mod:Warning({type = "dodge", spellId = 474337, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn474337dodge"})
local warnRPGG							= mod:Warning({type = "dodge", spellId = 1216039, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1216039dodge"})
local warnSurpriseInspection			= mod:Warning({type = "dodge", spellId = 465682, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn465682dodge"})
--local warnBubbleBurp					= mod:Warning({type = "dodge", spellId = 469818, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn469818dodge"})--Bubbles got retired (for now, jr is lurking so these may return next time?)
--local warnSplishSplash				= mod:Warning({type = "dodge", spellId = 1217496, color = 2, special = true, voiceVersion = 15, legacyOption = "SpecWarn1217496dodge"})--Bubbles got retired (for now, jr is lurking so these may return next time?)
local warnPlantSeaBombs					= mod:Warning({type = "dodge", spellId = 468726, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn468726dodge"})--Not enough data to add timers
local warnSparkslam						= mod:Warning({type = "defensive", spellId = 465666, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn465666defensive"})
--local warnBackwash					= mod:Warning({type = "spell", spellId = 469721, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn469721spell"})--Bubbles got retired (for now, jr is lurking so these may return next time?)
local warnSurveyingBeamFailure			= mod:Warning({type = "run", spellId = 462771, color = 4, special = true, voiceVersion = 2, voice = "laserrun", legacyOption = "SpecWarn462771run"})
--local yellChainLightning					= mod:NewYell(387127)
local warnOverchargeDispel				= mod:Warning({type = "dispel", spellId = 469799, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn469799dispel"})
local warnBloodthirstyCackle			= mod:Warning({type = "dispel", spellId = 463058, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn463058dispel"})
local warnBloodthirstyCackleKick		= mod:Warning({type = "interrupt", spellId = 463058, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn463058interrupt"})
local warnSurveyingBeam					= mod:Warning({type = "interrupt", spellId = 462771, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn462771interrupt"})
local warnTrickShot						= mod:Warning({type = "interrupt", spellId = 1214468, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1214468interrupt"})
local warnRestorativeAlgae				= mod:Warning({type = "interrupt", spellId = 471733, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn471733interrupt"})
local warnHarpoon						= mod:Warning({type = "interrupt", spellId = 468631, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn468631interrupt"})

local timerFlamethrowerCD					= mod:NewCDNPTimer(25.5, 465754, nil, nil, nil, 3)--(might also be 18-25 if it lives long enough?)
local timerShreddationCD					= mod:NewCDNPTimer(18.2, 474337, nil, nil, nil, 3)--18.2-25.4 (delayed by flamethrower most likely
local timerRPGGCD							= mod:NewCDNPTimer(14.5, 1216039, nil, nil, nil, 3)
local timerSurpriseInspectionCD				= mod:NewCDNPTimer(3.7, 465682, nil, nil, nil, 3)--6.2-9.7 (then 2.5 subtracted)
--local timerBubbleBurpCD					= mod:NewCDNPTimer(21.5, 469818, nil, nil, nil, 3)
--local timerSplishSplashCD					= mod:NewCDNPTimer(21.8, 1217496, nil, nil, nil, 3)
--local timerBackwashCD						= mod:NewCDNPTimer(21.8, 469721, nil, nil, nil, 2)
local timerWarpBloodCD						= mod:NewCDNPTimer(20.6, 465827, nil, nil, nil, 2)
local timerSparkslamCD						= mod:NewCDNPTimer(10.9, 465666, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerJettisonkelpCD					= mod:NewCDNPTimer(15.8, 471736, nil, nil, nil, 5)
local timerOverchargeCD						= mod:NewCDNPTimer(8.6, 469799, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)--8.6-15
local timerSurveyingBeamCD					= mod:NewCDNPTimer(20.2, 462771, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBloodthirstyCackleCD				= mod:NewCDNPTimer(18, 463058, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--18-22
local timerTrickShotCD						= mod:NewCDNPTimer(10.9, 1214468, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--10.9-14 (seems to be buggy/random in some cases, inconsistent behaviors)
local timerRestorativeAlgaeCD				= mod:NewCDNPTimer(18.1, 471733, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerPlantSeaBombsCD				= mod:NewCDNPTimer(20.6, 468726, nil, nil, nil, 3)--Not enough data, these mobs are skipped by more skilled groups
--local timerHarpoonCD						= mod:NewCDNPTimer(20.6, 468631, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Not enough data, these mobs are skipped by more skilled groups
local timerWindUpCD							= mod:NewCDNPTimer(18.2, 465120, nil, nil, nil, 3)

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

--[[
function mod:CLTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		if self:AntiSpam(4, 5) then
			specWarnChainLightning:Show()
			specWarnChainLightning:Play("runout")
		end
		yellChainLightning:Yell()
	end
end
--]]

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 465754 then
		timerFlamethrowerCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnFlamethrower:Show()
			warnFlamethrower:Play("frontal")
		end
	elseif spellId == 474337 then
		timerShreddationCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnShreddation:Show()
			warnShreddation:Play("watchstep")
		end
	elseif spellId == 1216039 then
		if self:AntiSpam(3, 2) then
			warnRPGG:Show()
			warnRPGG:Play("watchstep")
		end
	elseif spellId == 465682 then
		if self:AntiSpam(3, 2) then
			warnSurpriseInspection:Show()
			warnSurpriseInspection:Play("frontal")
		end
	elseif spellId == 462771 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSurveyingBeam:Show(args.sourceName)
			warnSurveyingBeam:Play("kickcast")
		end
	elseif spellId == 463058 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBloodthirstyCackleKick:Show(args.sourceName)
			warnBloodthirstyCackleKick:Play("kickcast")
		end
	elseif spellId == 1214468 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTrickShot:Show(args.sourceName)
			warnTrickShot:Play("kickcast")
		end
	elseif spellId == 468631 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHarpoon:Show(args.sourceName)
			warnHarpoon:Play("kickcast")
		end
	elseif spellId == 471733 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRestorativeAlgae:Show(args.sourceName)
			warnRestorativeAlgae:Play("kickcast")
		end
--	elseif spellId == 469818 then
--		timerBubbleBurpCD:Start(nil, args.sourceGUID)
--		if self:AntiSpam(3, 2) then
--			warnBubbleBurp:Show()
--			warnBubbleBurp:Play("watchstep")
--		end
--	elseif spellId == 1217496 then
--		timerSplishSplashCD:Start(nil, args.sourceGUID)
--		if self:AntiSpam(3, 2) then
--			warnSplishSplash:Show()
--			warnSplishSplash:Play("frontal")
--		end
--	elseif spellId == 469721 then
--		timerBackwashCD:Start(nil, args.sourceGUID)
--		if self:AntiSpam(3, 4) then
--			warnBackwash:Show()
--			warnBackwash:Play("aesoon")
--		end
	elseif spellId == 465827 then
		timerWarpBloodCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnWarpBlood:Show()
		end
	elseif spellId == 465666 then
		timerSparkslamCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnSparkslam:Show()
			warnSparkslam:Play("defensive")
		end
	elseif spellId == 465408 then
		if self:AntiSpam(3, 6) then
			warnRapidReconstruction:Show()
		end
	elseif spellId == 461796 then--Reload (required to fire RPGG)
		timerRPGGCD:Start(9, args.sourceGUID)--Reload cast time + 2
	elseif spellId == 468726 then
		--timerPlantSeaBombsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnPlantSeaBombs:Show()
			warnPlantSeaBombs:Play("watchstep")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 462771 and self:AntiSpam(5, args.sourceGUID) then
		timerSurveyingBeamCD:Start(18.7, args.sourceGUID)--20.2-1.5
	elseif spellId == 463058 then
		timerBloodthirstyCackleCD:Start(18.9, args.sourceGUID)
	elseif spellId == 1214468 then
		timerTrickShotCD:Start(7.4, args.sourceGUID)--10.9-3.5
	elseif spellId == 469799 then
		timerOverchargeCD:Start(nil, args.sourceGUID)
	elseif spellId == 471733 then
		timerRestorativeAlgaeCD:Start(16.1, args.sourceGUID)--18.1-2
	elseif spellId == 471736 then
		timerJettisonkelpCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(5, 6) then
			warnJettisonkelp:Show()
		end
	elseif spellId == 465120 then
		timerWindUpCD:Start(16.2, args.sourceGUID)--18.2-2
		--Only warn when it goes off
		if self:AntiSpam(3, 6) then
			warnWindUp:Show()
		end
	elseif spellId == 465682 then
		timerSurpriseInspectionCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if args.extraSpellId == 462771 and self:AntiSpam(5, args.destGUID) then
		timerSurveyingBeamCD:Start(18.7, args.destGUID)--20.2-1.5
	elseif args.extraSpellId == 463058 then
		timerBloodthirstyCackleCD:Start(18.9, args.destGUID)
	elseif args.extraSpellId == 1214468 then
		timerTrickShotCD:Start(7.4, args.destGUID)--10.9-3.5
	elseif args.extraSpellId == 471733 then
		timerRestorativeAlgaeCD:Start(16.1, args.destGUID)--18.1-2
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 462771 then
		if args:IsPlayer() then
			warnSurveyingBeamFailure:Show()
			warnSurveyingBeamFailure:Play("laserrun")
		end
	elseif spellId == 463061 and self:AntiSpam(3, 5) then
		warnBloodthirstyCackle:Show(args.destName)
		warnBloodthirstyCackle:Play("enrage")
	elseif spellId == 469799 and self:CheckDispelFilter("magic") then
		warnOverchargeDispel:Show(args.destName)
		warnOverchargeDispel:Play("helpdispel")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 230740 then--Shredinator 3000
		timerFlamethrowerCD:Stop(args.destGUID)
		timerShreddationCD:Stop(args.destGUID)
	elseif cid == 229212 then--Darkfuse Demolitionist
		timerRPGGCD:Stop(args.destGUID)
	elseif cid == 231385 then--Darkfuse Inspector
		timerSurpriseInspectionCD:Stop(args.destGUID)
	elseif cid == 229686 then--Venture Co. Surveyor
		timerSurveyingBeamCD:Stop(args.destGUID)
--	elseif cid == 231197 then--Bubbles
--		timerBubbleBurpCD:Stop(args.destGUID)
--		timerSplishSplashCD:Stop(args.destGUID)
--		timerBackwashCD:Stop(args.destGUID)
	elseif cid == 230748 then--Darkfuse Bloodwarper
		timerWarpBloodCD:Stop(args.destGUID)
	elseif cid == 229252 then--Darkfuse Hyena
		timerBloodthirstyCackleCD:Stop(args.destGUID)
	elseif cid == 229069 then--Mechadrone Sniper
		timerTrickShotCD:Stop(args.destGUID)
	elseif cid == 231325 then--darkfuse jumpstarter
		timerSparkslamCD:Stop(args.destGUID)
	elseif cid == 231312 then--Venture Co. Electrician
		timerOverchargeCD:Stop(args.destGUID)
	elseif cid == 231223 then--Disturbed Kelp
		timerRestorativeAlgaeCD:Stop(args.destGUID)
		timerJettisonkelpCD:Stop(args.destGUID)
	elseif cid == 231496 then--Venture Co. Diver
		--timerPlantSeaBombsCD:Stop(args.destGUID)
		--timerHarpoonCD:Stop(args.destGUID)
	elseif cid == 231014 then--Loaderbot
		timerWindUpCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.1-1 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 230740 then--Shredinator 3000
		timerShreddationCD:Start(2.4-delay, guid)
		timerFlamethrowerCD:Start(6.6-delay, guid)
	elseif cid == 229212 then--Darkfuse Demolitionist
		timerRPGGCD:Start(2-delay, guid)
	elseif cid == 231385 then--Darkfuse Inspector
		timerSurpriseInspectionCD:Start(5.8-delay, guid)
	elseif cid == 229686 then--Venture Co. Surveyor
		timerSurveyingBeamCD:Start(7-delay, guid)
--	elseif cid == 231197 then--Bubbles
--		timerBubbleBurpCD:Start(4.3-delay, guid)
--		timerSplishSplashCD:Start(9-delay, guid)
--		timerBackwashCD:Start(15-delay, guid)
	elseif cid == 230748 then--Darkfuse Bloodwarper
		timerWarpBloodCD:Start(6-delay, guid)
--	elseif cid == 229252 then--Darkfuse Hyena
--		timerBloodthirstyCackleCD:Start(5-delay, guid)--Used instantly on engage
	elseif cid == 229069 then--Mechadrone Sniper
		timerTrickShotCD:Start(5.5-delay, guid)
	elseif cid == 231325 then--darkfuse jumpstarter
		timerSparkslamCD:Start(6-delay, guid)
	elseif cid == 231312 then--Venture Co. Electrician
		timerOverchargeCD:Start(3.9-delay, guid)
	elseif cid == 231223 then--Disturbed Kelp
		timerJettisonkelpCD:Start(5.6-delay, guid)
--		timerRestorativeAlgaeCD:Start(13-delay, guid)--Probably health based for first cast
	elseif cid == 231496 then--Venture Co. Diver
		--timerPlantSeaBombsCD:Start(7-delay, guid)
		--timerHarpoonCD:Start(7-delay, guid)
	elseif cid == 231014 then--Loaderbot
		timerWindUpCD:Start(6.4-delay, guid)
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end

function mod:RAID_BOSS_WHISPER(msg)
	if msg:find("spell:1213704") then
		warnZepBarrage:Show()
		warnZepBarrage:Play("watchstep")
	end
end

function mod:UNIT_SPELLCAST_INTERRUPTED_UNFILTERED(uId, _, spellId)
	if spellId == 461796 then--Reload
		local guid = UnitGUID(uId)
		timerRPGGCD:Stop(guid)
	end
end
