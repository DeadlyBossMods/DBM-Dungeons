local mod	= DBM:NewMod(2093, "DBM-Party-BfA", 2, 1001)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(126845, 126847, 126848)--Captain Jolly, Captain Raoul, Captain Eudora
mod:SetEncounterID(2094)
mod:DisableRegenDetection()
mod:DisableFriendlyDetection()
mod:SetHotfixNoticeRev(20230922000000)
mod:SetMinSyncRevision(20230922000000)
mod:SetZone(1754)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 258338 256589 257117 267522 272884 267533 272902 265088 264608 265168 256979 281329",
	"SPELL_CAST_SUCCESS 258381",
	"SPELL_AURA_APPLIED 265085 265056 278467",
	"SPELL_DAMAGE 272397",
	"SPELL_MISSED 272397",
	"UNIT_DIED"
)

--TODO: target scan Blackout Barrel?
--TODO, rework brews if target scanning of which boss it's being casting toward is possible.
--[[
(ability.id = 258338 or ability.id = 256589 or ability.id = 257117 or ability.id = 267522 or ability.id = 272884 or ability.id = 267533 or ability.id = 272902 or ability.id = 265088 or ability.id = 264608 or ability.id = 265168 or ability.id = 256979 or ability.id = 281329) and type = "begincast"
 or ability.id = 258381 and type = "cast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 --]]
--General
----Announce Brews
--text, color, icon, optionDefault, optionName, soundOption, spellID
--Regular Warnings
local warnGoodBrew					= mod:Warning({type = "text", text = "warnGoodBrew", color = 0, spellId = 264605, icon = 265088})
local warnCausticBrew				= mod:Warning({type = "cast", spellId = 265168, color = 3, legacyOption = "announce265168cast"})
local warnCausticBrewOnBoss			= mod:Warning({type = "target", spellId = 278467, color = 0, noFilter = true, legacyOption = "announce278467target"})

--Special Warnings
local warnBrewOnBoss				= mod:Warning({type = "text", text = "specWarnBrewOnBoss", color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss"})

local timerTendingBarCD				= mod:NewNextTimer(8, 264605, nil, nil, nil, 3)

--mod:GroupSpells(264605, 265168)--Group good brew and bad brew with "tending Bar"
--Jolly
mod:AddTimerLine(DBM:EJ_GetSectionInfo(17025))
--Regular Warnings
local warnLuckySevens				= mod:Warning({type = "spell", spellId = 257117, color = 0, legacyOption = "announce257117spell"})

--Special Warnings
local warnCuttingSurge			= mod:Warning({type = "dodge", spellId = 267522, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn267522dodge"})
local warnWhirlpoolofBlades		= mod:Warning({type = "dodge", spellId = 267533, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn267533dodge"})
local warnGTFO					= mod:Warning({type = "gtfo", spellId = 272397, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn272397gtfo"})

----Hostile
local timerCuttingSurgeCD			= mod:NewCDTimer(22.7, 267522, nil, nil, nil, 3)
local timerWhirlpoolofBladesCD		= mod:NewCDTimer(22.7, 267533, nil, nil, nil, 3)
----Friendly
local timerLuckySevensCD			= mod:NewNextTimer(29.1, 257117, nil, nil, nil, 5)
local timerTradeWindsVigorCD		= mod:NewNextTimer(26.7, 281329, nil, nil, nil, 5)

--Raoul
mod:AddTimerLine(DBM:EJ_GetSectionInfo(17023))
--Regular Warnings
local warnTappedKeg					= mod:Warning({type = "spell", spellId = 272884, color = 0, legacyOption = "announce272884spell"})

--Special Warnings
local warnBarrelSmash			= mod:Warning({type = "run", spellId = 256589, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn256589run"})
local warnBlackoutBarrel		= mod:Warning({type = "switch", spellId = 258338, color = 1, special = true, optionDefault = "-Healer", optionVersion = 2, voiceVersion = 2, voice = "changetarget", legacyOption = "SpecWarn258338switch2"})

----Hostile
local timerBarrelSmashCD			= mod:NewCDTimer(22.9, 256589, nil, "Melee", nil, 3)--22.9-24.5
local timerBlackoutBarrelCD			= mod:NewCDTimer(46.1, 258338, nil, nil, nil, 3, nil, DBM_COMMON_L.DAMAGE_ICON)
----Friendly
local timerTappedKegCD				= mod:NewNextTimer(22.3, 272884, nil, nil, nil, 5)
--Eudora
mod:AddTimerLine(DBM:EJ_GetSectionInfo(17024))
--Regular Warnings
local warnChainShot					= mod:Warning({type = "spell", spellId = 272902, color = 0, legacyOption = "announce272902spell"})
local warnPowderShot				= mod:Warning({type = "target", spellId = 256979, color = 2, noFilter = true, legacyOption = "announce256979target"})

--Special Warnings
local warnGrapeShot				= mod:Warning({type = "dodge", spellId = 258381, color = 3, special = true, voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn258381dodge"})
local warnPowderShotYou			= mod:Warning({type = "you", spellId = 256979, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn256979you"})

----Hostile
local timerGrapeShotCD				= mod:NewNextTimer(30.2, 258381, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
----Friendly
local timerChainShotCD				= mod:NewNextTimer(15.3, 272902, nil, nil, nil, 5)

local function scanCaptains(self, isPull, delay)
	local foundOne, foundTwo, foundThree
	for i = 1, 3 do
		local unitID = "boss"..i
		if UnitExists(unitID) then
			local cid = self:GetUnitCreatureId(unitID)
			local bossGUID = UnitGUID(unitID)
			if not UnitIsFriend("player", unitID) then
				if not foundOne then foundOne = cid
				elseif not foundTwo then foundTwo = cid
				else foundThree = cid end
				--Set hostile timers
				if isPull then--Only do on pull, if recovery, these will be synced when vb table sent
					if cid == 126845 then--Jolly
						timerCuttingSurgeCD:Start(4.1-delay, bossGUID)
						timerWhirlpoolofBladesCD:Start(9.8-delay, bossGUID)
					elseif cid == 126847 then--Raoul
						timerBarrelSmashCD:Start(5-delay, bossGUID)
						timerBlackoutBarrelCD:Start(16.9-delay, bossGUID)
					else--Eudora
						timerGrapeShotCD:Start(7.3-delay, bossGUID)
					end
				end
			else--Friendly
				--Set friendly Timers
				if isPull then--Only do on pull, if recovery, these will be synced when vb table sent
					if cid == 126845 then--Jolly
						if not self:IsMythicPlus() then--On M+ he uses Trade Wind's Vigor 1 second into pull
							timerLuckySevensCD:Start(9.8-delay, bossGUID)
						end
					elseif cid == 126847 then--Raoul
						timerTappedKegCD:Start(12.2-delay, bossGUID)
					else--Eudora
						timerChainShotCD:Start(4.2-delay, bossGUID)
					end
				end
			end
		end
	end
	if foundTwo then
		if foundThree then
			self:SetCreatureID(foundOne, foundTwo, foundThree)
		else
			self:SetCreatureID(foundOne, foundTwo)
		end
	end
end

function mod:PowderShotTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnPowderShotYou:Show()
		warnPowderShotYou:Play("targetyou")
	else
		warnPowderShot:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	if not self:IsNormal() then
		timerTendingBarCD:Start(8-delay)
	end
	self:Schedule(1, scanCaptains, self, true, delay)--1 second delay to give IEEU time to populate boss unitIDs
end


function mod:OnTimerRecovery()
	scanCaptains(self)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 258338 then
		warnBlackoutBarrel:Show()
		warnBlackoutBarrel:Play("changetarget")
		timerBlackoutBarrelCD:Start(nil, args.sourceGUID)
	elseif spellId == 256589 then
		warnBarrelSmash:Show()
		warnBarrelSmash:Play("justrun")
		timerBarrelSmashCD:Start(nil, args.sourceGUID)
	elseif spellId == 257117 then
		warnLuckySevens:Show()
		timerLuckySevensCD:Start(nil, args.sourceGUID)
	elseif spellId == 281329 then

		timerTradeWindsVigorCD:Start(nil, args.sourceGUID)
	elseif spellId == 267522 then
		warnCuttingSurge:Show()
		warnCuttingSurge:Play("chargemove")
		timerCuttingSurgeCD:Start(nil, args.sourceGUID)
	elseif spellId == 272884 then
		warnTappedKeg:Show()
		timerTappedKegCD:Start(nil, args.sourceGUID)
	elseif spellId == 267533 then
		warnWhirlpoolofBlades:Show()
		warnWhirlpoolofBlades:Play("watchstep")
		timerWhirlpoolofBladesCD:Start(nil, args.sourceGUID)
	elseif spellId == 272902 then
		warnChainShot:Show()
		timerChainShotCD:Start(nil, args.sourceGUID)
	elseif spellId == 265088 or spellId == 264608 or spellId == 265168 then
		if spellId == 265168 then
			warnCausticBrew:Show()
		elseif spellId == 265088 then
			warnGoodBrew:Show(L.critBrew)
		else--264608
			warnGoodBrew:Show(L.hasteBrew)
		end
		timerTendingBarCD:Start()
	elseif spellId == 256979 and self:IsMythic() then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "PowderShotTarget", 0.1, 16, true, nil, nil, nil, true)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 258381 then
		warnGrapeShot:Show()
		warnGrapeShot:Play("stilldanger")
		timerGrapeShotCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if (spellId == 265085 or spellId == 265056) and self:AntiSpam(3, 2) then
		local unitId = self:GetUnitIdFromGUID(args.destGUID, true)
		if unitId and UnitIsEnemy("player", unitId) then
			warnBrewOnBoss:Show(args.destName)
			warnBrewOnBoss:Play("moveboss")
		end
	elseif spellId == 278467 and self:AntiSpam(3, 2) then
		local unitId = self:GetUnitIdFromGUID(args.destGUID, true)
		if unitId and UnitIsEnemy("player", unitId) then
			warnCausticBrewOnBoss:Show(args.destName)
		end
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 272397 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) and not self:IsTank() then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 126845 then--Captain Jolly
		timerCuttingSurgeCD:Stop(args.destGUID)
		timerWhirlpoolofBladesCD:Stop(args.destGUID)
		timerLuckySevensCD:Stop(args.destGUID)
		timerTradeWindsVigorCD:Stop(args.destGUID)
	elseif cid == 126847 then--Captain Raoul
		timerBarrelSmashCD:Stop(args.destGUID)
		timerBlackoutBarrelCD:Stop(args.destGUID)
		timerTappedKegCD:Stop(args.destGUID)
	elseif cid == 126848 then--Captain Eudora
		timerGrapeShotCD:Stop(args.destGUID)
		timerChainShotCD:Stop(args.destGUID)
	elseif cid == 133219 then--Rummy Mancomb (You bastard, you killed Rummy!)
		timerTendingBarCD:Stop()
	end
end
