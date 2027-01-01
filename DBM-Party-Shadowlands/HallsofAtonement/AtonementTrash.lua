if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("AtonementTrash", "DBM-Party-Shadowlands", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2287)
mod:RegisterZoneCombat(2287)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 326409 326450 325523 325700 1235762 326441 338003 1237071 326997 1235326 1235766 326794 326847 1236614",
	"SPELL_CAST_SUCCESS 325876 326450 1237071 326997 1235326 325701 326638 326879",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 326450 326891 325876 1235762 1236614",
	"SPELL_AURA_REMOVED 325876 1236614",--326409
	"UNIT_DIED"
)

--[[
(ability.id = 341902) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 341902
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 174197) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 174197)
--]]
--TODO, anglebiters have a diff version of wicked bolt? can't really confirm it
--TODO, ideal warning for Dark Communion
--TODO, worth warning https://www.wowhead.com/ptr-2/spell=340446/mark-of-envy ?
--Regular Warnings
local warnHurlGlaive					= mod:Warning({type = "target", spellId = 326638, color = 1, noFilter = true, legacyOption = "announce326638target"})
local warnMortalStrike					= mod:Warning({type = "cast", spellId = 1235766, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce1235766cast"})
local warnDarkCommunion					= mod:Warning({type = "spell", spellId = 326794, color = 1, legacyOption = "announce326794spell"})
local warnDisperseSins					= mod:Warning({type = "spell", spellId = 326847, color = 2, legacyOption = "announce326847spell"})
local warnDisplayOfPower				= mod:Warning({type = "spell", spellId = 1236614, color = 1, legacyOption = "announce1236614spell"})--activation

--Special Warnings
local warnThrash					= mod:Warning({type = "spell", spellId = 326409, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn326409spell"})
local warnSinQuake					= mod:Warning({type = "dodge", spellId = 326441, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn326441dodge"})
local warnDeadlyThrust				= mod:Warning({type = "dodge", spellId = 325523, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn325523dodge"})--Removed?
local warnPowerfulSwipe				= mod:Warning({type = "dodge", spellId = 326997, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn326997dodge"})
local warnTurntoStone				= mod:Warning({type = "dodge", spellId = 1235762, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1235762dodge"})
local warnDisplayOfPowerMoveAway			= mod:Warning({type = "moveaway", spellId = 1236614, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn1236614moveaway"})--spread alert toward the end of debuff
local warnMarkofObliteration		= mod:Warning({type = "moveaway", spellId = 325876, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn325876moveaway"})--backup if no dispel
local yellMarkofObliterationFades		= mod:NewShortFadesYell(325876)
local warnStoneFist					= mod:Warning({type = "defensive", spellId = 1237071, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn1237071defensive"})
local warnDisruptingScreech			= mod:Warning({type = "stopcast", spellId = 1235326, color = 2, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn1235326cast"})
local warnLoyalBeastsInterrupt		= mod:Warning({type = "interrupt", spellId = 326450, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn326450interrupt"})
local warnCollectSins				= mod:Warning({type = "interrupt", spellId = 325700, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn325700interrupt"})
local warnSiphonLife				= mod:Warning({type = "interrupt", spellId = 325701, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn325701interrupt"})
local warnWickedBolt				= mod:Warning({type = "interrupt", spellId = 338003, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn338003interrupt"})--No CD, just spammed
local warnLoyalBeasts				= mod:Warning({type = "dispel", spellId = 326450, color = 1, special = true, optionDefault = "RemoveEnrage|Tank", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn326450dispel"})--Target because it's hybrid warning
local warnTurnToStoneDispel			= mod:Warning({type = "dispel", spellId = 1235762, color = 2, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn1235762dispel"})--326607 old version
local warnMarkofObliterationDispel	= mod:Warning({type = "dispel", spellId = 325876, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn325876dispel"})

local timerMarkofObliterationCD			= mod:NewCDNPTimer(22.2, 325876, nil, nil, nil, 3)
local timerLoyalBeastsCD				= mod:NewCDNPTimer(23.7, 326450, nil, nil, nil, 4)
local timerStoneFistCD					= mod:NewCDPNPTimer(15.2, 1237071, nil, "Tank|Healer", nil, 5)--18.2 minus cast time
local timerPowerfulSwipeCD				= mod:NewCDPNPTimer(21.5, 326997, nil, nil, nil, 2)--23 minus cast time
local timerDisruptingScreechCD			= mod:NewCDPNPTimer(29.7, 1235326, nil, "SpellCaster", nil, 2)--32.7 minus cast time
local timerSiphonLifeCD					= mod:NewCDNPTimer(15.8, 325701, nil, nil, nil, 4)--15.8-21.8
local timerThrashCD						= mod:NewCDNPTimer(22.2, 326409, nil, nil, nil, 2)
local timerSinQuakeCD					= mod:NewCDNPTimer(23, 326441, nil, nil, nil, 3)--always 11 seconds after thrash (thrash is 10 sec + 1 sec)
local timerHurlGlaiveCD					= mod:NewCDNPTimer(16.7, 326638, nil, nil, nil, 3)--16.7-20.7
local timerMortalStrikeCD				= mod:NewCDNPTimer(14.2, 1235766, nil, "Tank|Healer", nil, 5)--14.6-21.9
local timerTurntoStoneCD				= mod:NewCDNPTimer(23.9, 1235762, nil, nil, nil, 3)
local timerAnkleBiterCD					= mod:NewCDNPTimer(10.1, 326879, nil, nil, nil, 5)--10.1-12.1
local timerDarkCommunionCD				= mod:NewCDNPTimer(31.6, 326794, nil, nil, nil, 1)
local timerDisperseSinsCD				= mod:NewCDNPTimer(10.9, 326847, nil, nil, nil, 3)--10.9-21.8
local timerDisplayOfPowerCD				= mod:NewCDNPTimer(32.8, 1236614, nil, nil, nil, 3)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 generalized

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 326409 then
		timerThrashCD:Start(nil, args.sourceGUID)
		timerSinQuakeCD:Start(11, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnThrash:Show()
			warnThrash:Play("aesoon")
		end
	elseif spellId == 326450 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnLoyalBeastsInterrupt:Show(args.sourceName)
			warnLoyalBeastsInterrupt:Play("kickcast")
		end
	elseif spellId == 325523 and self:AntiSpam(3, 2) then
		warnDeadlyThrust:Show()
		warnDeadlyThrust:Play("shockwave")
	elseif spellId == 326441 and self:AntiSpam(3, 2) then
		warnSinQuake:Show()
		warnSinQuake:Play("watchstep")
	elseif spellId == 325700 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnCollectSins:Show(args.sourceName)
		warnCollectSins:Play("kickcast")
	elseif spellId == 338003 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnWickedBolt:Show(args.sourceName)
		warnWickedBolt:Play("kickcast")
	elseif spellId == 1235762 then
		timerTurntoStoneCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnTurntoStone:Show()
			warnTurntoStone:Play("watchstep")
		end
	elseif spellId == 1237071 and self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
		warnStoneFist:Show()
		warnStoneFist:Play("carefly")
	elseif spellId == 326997 then
		if self:AntiSpam(3, 2) then
			warnPowerfulSwipe:Show()
			warnPowerfulSwipe:Play("frontal")
		end
	elseif spellId == 1235326 and self:AntiSpam(3, 6) then
		warnDisruptingScreech:Show()
		warnDisruptingScreech:Play("stopcast")
	elseif spellId == 1235766 then
		timerMortalStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnMortalStrike:Show()
		end
	elseif spellId == 326794 then
		timerDarkCommunionCD:Start(nil, args.sourceGUID)
		warnDarkCommunion:Show()
	elseif spellId == 326847 then
		warnDisperseSins:Show()
		timerDisperseSinsCD:Start(nil, args.sourceGUID)
	elseif spellId == 1236614 then
		warnDisplayOfPower:Show()
		timerDisplayOfPowerCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 325876 then
		timerMarkofObliterationCD:Start(nil, args.sourceGUID)
	elseif spellId == 326450 then
		timerLoyalBeastsCD:Start(nil, args.sourceGUID)
	elseif spellId == 1237071 then
		timerStoneFistCD:Start(nil, args.sourceGUID)
	elseif spellId == 326997 then
		timerPowerfulSwipeCD:Start(nil, args.sourceGUID)
	elseif spellId == 1235326 then
		timerDisruptingScreechCD:Start(nil, args.sourceGUID)
	elseif spellId == 325701 then
		timerSiphonLifeCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSiphonLife:Show(args.sourceName)
			warnSiphonLife:Play("kickcast")
		end
	elseif spellId == 326638 then
		timerHurlGlaiveCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnHurlGlaive:Show(args.destName)
		end
	elseif spellId == 326879 then
		timerAnkleBiterCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 326450 then
		timerLoyalBeastsCD:Start(nil, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 326450 and self:AntiSpam(3, 3) then
		warnLoyalBeasts:Show(args.destName)
		warnLoyalBeasts:Play("enrage")
	elseif spellId == 325876 then
		if args:IsPlayer() then
			warnMarkofObliteration:Schedule(8)
			warnMarkofObliteration:ScheduleVoice(8, "runout")
			yellMarkofObliterationFades:Countdown(spellId, 4)
		end
		if self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
			warnMarkofObliterationDispel:Show(args.destName)
			warnMarkofObliterationDispel:Play("dispelnow")
		end
	elseif spellId == 1235762 then
		if self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
			warnTurnToStoneDispel:Show(args.destName)
			warnTurnToStoneDispel:Play("dispelnow")
		end
	elseif spellId == 1236614 and args:IsPlayer() then
		warnDisplayOfPowerMoveAway:Schedule(12)
		warnDisplayOfPowerMoveAway:ScheduleVoice(12, "scatter")
	end
end

--This is faster but in reality it's actually too fast. it results in almost 4-5 seconds before damage goes out.
--"<185.37 23:03:18> [CLEU] SPELL_AURA_REMOVED#Creature-0-2085-2287-9145-164557-000126FD07#Shard of Halkias#Creature-0-2085-2287-9145-164557-000126FD07#Shard of Halkias#326409#Thrash#BUFF#nil", -- [1273]
--"<186.29 23:03:19> [CLEU] SPELL_CAST_START#Creature-0-2085-2287-9145-164557-000126FD07#Shard of Halkias##nil#326441#Sin Quake#nil#nil", -- [1286]
function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 325876 then
		if args:IsPlayer() then
			warnMarkofObliteration:Cancel()
			warnMarkofObliteration:CancelVoice()
			yellMarkofObliterationFades:Cancel()
		end
	elseif spellId == 1236614 and args:IsPlayer() then
		warnDisplayOfPowerMoveAway:Cancel()
		warnDisplayOfPowerMoveAway:CancelVoice()
	--elseif spellId == 326409 then
	--	warnSinQuake:Show()
	--	warnSinQuake:Play("watchstep")
	end
end

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 165414 then--Depraved Obliterator
		timerMarkofObliterationCD:Stop(args.destGUID)
	elseif cid == 164562 then--Depraved Houndmaster
		timerLoyalBeastsCD:Stop(args.destGUID)
	elseif cid == 167607 then--Stoneborn Slasher
		timerStoneFistCD:Stop(args.destGUID)
		timerPowerfulSwipeCD:Stop(args.destGUID)
		timerDisruptingScreechCD:Stop(args.destGUID)
	elseif cid == 165529 then--Depraved Collector
		timerSiphonLifeCD:Stop(args.destGUID)
	elseif cid == 164557 then--Shard of Halkias
		timerThrashCD:Stop(args.destGUID)
		timerSinQuakeCD:Stop(args.destGUID)
	elseif cid == 167611 then--Stoneborn Eviscerator
		timerHurlGlaiveCD:Stop(args.destGUID)
	elseif cid == 167612 then--Stoneborn Reaver
		timerMortalStrikeCD:Stop(args.destGUID)
		timerTurntoStoneCD:Stop(args.destGUID)
	elseif cid == 167610 then--Stonefiend Anklebiter
		timerAnkleBiterCD:Stop(args.destGUID)
	elseif cid == 167876 then--Inquisitor Sigar
		timerDarkCommunionCD:Stop(args.destGUID)
		timerDisperseSinsCD:Stop(args.destGUID)
		timerDisplayOfPowerCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
--Most timers need adjustment, had bad logs
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 165414 then--Depraved Obliterator
		timerMarkofObliterationCD:Start(6.6-delay, guid)--6.6-10
	elseif cid == 164562 then--Depraved Houndmaster
		timerLoyalBeastsCD:Start(15-delay, guid)--Can be as early as 2.5, but is almost always massively delayed so gonna use delayed timer here
	elseif cid == 167607 then--Stoneborn Slasher
		timerStoneFistCD:Start(5-delay, guid)--Iffy
		timerPowerfulSwipeCD:Start(10-delay, guid)--Iffy
		timerDisruptingScreechCD:Start(15.8-delay, guid)--Iffy
	elseif cid == 165529 then--Depraved Collector
		timerSiphonLifeCD:Start(2.4-delay, guid)
	elseif cid == 164557 then--Shard of Halkias
		timerThrashCD:Start(6-delay, guid)
		--No need to start Sin Quake here, it'll be started by Thrash
	elseif cid == 167611 then--Stoneborn Eviscerator
		timerHurlGlaiveCD:Start(4.4-delay, guid)
	elseif cid == 167612 then--Stoneborn Reaver
		timerMortalStrikeCD:Start(4.5-delay, guid)
		timerTurntoStoneCD:Start(20.2-delay, guid)
	elseif cid == 167610 then--Stonefiend Anklebiter
		timerAnkleBiterCD:Start(2-delay, guid)
	elseif cid == 167876 then--Inquisitor Sigar
		timerDarkCommunionCD:Start(4.9-delay, guid)
		timerDisperseSinsCD:Start(10.5-delay, guid)--Iffy
		timerDisplayOfPowerCD:Start(15.6-delay, guid)
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end
