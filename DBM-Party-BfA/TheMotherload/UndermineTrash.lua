if IsTestBuild() or IsBetaBuild() then
	--Test mod for the boss at entrance of motherload on test/beta servers
	local mod	= DBM:NewMod("TestDummyBoss", "DBM-Party-BfA", 7)

	mod:SetEncounterID(3463)
	mod:SetZone(1594)

	mod:RegisterCombat("combat")

	mod:AddCustomAlertSoundOption(1280960, true, 1)
	mod:AddCustomAlertSoundOption(1280958, true, 1)
	mod:AddCustomAlertSoundOption(1280946, true, 2)
	mod:AddCustomTimerOptions(1280960, true, 4, 0)
	mod:AddCustomTimerOptions(1280958, true, 5, 0)
	mod:AddCustomTimerOptions(1280946, true, 3, 1)

	function mod:OnLimitedCombatStart()
		self:EnableTimelineOptions(1280946, 421)
		self:EnableTimelineOptions(1280958, 422)
		self:EnableTimelineOptions(1280960, 423)
		self:EnableAlertOptions(1280946, 421, "watchstep", 2)
		self:EnableAlertOptions(1280958, 422, "kickcast", 2)
		self:EnableAlertOptions(1280960, 423, "kickcast", 2)
	end
end

if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("MotherloadTrash", "DBM-Party-BfA", 7)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(1594)
mod:RegisterZoneCombat(1594)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 268865 268797 262092 263202 267354 280604 268702 263215 269302 263628 473168 473304 269429 1214754 1217279",--262554, 263275, 268709 268129 263103 263066 262540 267433
	"SPELL_CAST_SUCCESS 280604 268702 263215 268797 269090 269302 1213893 473168 1214751 1213139 1217279",--262515
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 262092 263215 262377",--262540 262947
	"UNIT_DIED"
)

--TODO, add more spells that are less important from https://docs.google.com/spreadsheets/d/1TnrQeJbxvwhqsy_YEVYOMaTxvFg1QP2nwi4BLhJvkOE/edit?gid=2081207633#gid=2081207633
--[[
(ability.id = 263202) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 263202
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 130661) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 130661)
--]]
--Regular Warnings
local warnActivateMech						= mod:Warning({type = "spell", spellId = 1213893, color = 3, voiceVersion = 3, legacyOption = "announce1213893spell"})--267433 old
local warnFanOfKnives						= mod:Warning({type = "cast", spellId = 267354, color = 3, voiceVersion = 3, legacyOption = "announce267354cast"})
local warnChargedShield						= mod:Warning({type = "cast", spellId = 263628, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce263628cast"})
local warnRapidExtraction					= mod:Warning({type = "cast", spellId = 473168, color = 1, legacyOption = "announce473168cast"})--, nil, nil, nil, nil, nil, 3
local warnChargedShot						= mod:Warning({type = "cast", spellId = 269429, color = 1, legacyOption = "announce269429cast"})
local warnBrutalCharge						= mod:Warning({type = "target", spellId = 1214751, color = 1, noFilter = true, legacyOption = "announce1214751target"})
local warnOvertime							= mod:Warning({type = "spell", spellId = 1213139, color = 1, optionDefault = "Tank|Healer|RemoveEnrage", legacyOption = "announce1213139spell"})
local warnInhaleVapors						= mod:Warning({type = "target", spellId = 262092, color = 1, optionDefault = "Tank|RemoveEnrage", noFilter = true, legacyOption = "announce262092target"})

--Special Warnings
local warnForceCannon					= mod:Warning({type = "dodge", spellId = 268865, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn268865dodge"})
local warnArtilleryBarrage				= mod:Warning({type = "dodge", spellId = 269090, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn269090dodge"})
local warnBrainstorm					= mod:Warning({type = "dodge", spellId = 473304, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn473304dodge"})
local warnMassiveSlam					= mod:Warning({type = "dodge", spellId = 1214754, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1214754dodge"})
local warnSeekandDestroy				= mod:Warning({type = "run", spellId = 262377, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn262377run"})
local warnUppercut						= mod:Warning({type = "you", spellId = 1217280, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn1217280you"})
local yellUppercut							= mod:NewShortYell(1217280)
local warnRockLance						= mod:Warning({type = "interrupt", spellId = 263202, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn263202interrupt"})--No cooldown, just spell lock. spammed ability
local warnIcedSpritzer					= mod:Warning({type = "interrupt", spellId = 280604, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn280604interrupt"})--High Prio
local warnFuriousQuake					= mod:Warning({type = "interrupt", spellId = 268702, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268702interrupt"})--High Prio
local warnTectonicBarrier				= mod:Warning({type = "interrupt", spellId = 263215, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn263215interrupt"})--Off by default since furious quake is prio interrupt
local warnToxicBlades					= mod:Warning({type = "interrupt", spellId = 269302, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn269302interrupt"})
local warnTectonicBarrierDispel			= mod:Warning({type = "dispel", spellId = 263215, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn263215dispel"})
local warnEnemyToGoo					= mod:Warning({type = "interrupt", spellId = 268797, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268797interrupt"})--High Prio

local timerFanOfKnivesCD					= mod:NewCDNPTimer(20.6, 267354, nil, nil, nil, 3)
local timerIcedSpritzerCD					= mod:NewCDPNPTimer(24.0, 280604, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerFuriousQuakeCD					= mod:NewCDNPTimer(24.6, 268702, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Small sample, need more data
local timerTectonicBarrierCD				= mod:NewCDNPTimer(20.9, 263215, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--19.3-21.3?
local timerEnemyToGoosCD					= mod:NewCDPNPTimer(24.2, 268797, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerArtilleryBarrageCD				= mod:NewCDNPTimer(12.1, 269090, nil, nil, nil, 3)
local timerInhaleVaporsCD					= mod:NewCDNPTimer(21.9, 262092, nil, nil, nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
local timerToxicBladesCD					= mod:NewCDNPTimer(25.6, 269302, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerChargedShieldCD					= mod:NewCDNPTimer(20.9, 263628, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRapidExtractionCD				= mod:NewCDNPTimer(24.2, 473168, nil, nil, nil, 3)
local timerBrainstormCD						= mod:NewCDNPTimer(17, 473304, nil, nil, nil, 3)--17-18.2
local timerChargedShotCD					= mod:NewCDNPTimer(17, 269429, nil, nil, nil, 3)
local timerBrutalChargeCD					= mod:NewCDNPTimer(12.2, 1214751, nil, nil, nil, 3)--Massive SLam used immediate after, so no need for slam NP timer
local timerOvertimeCD						= mod:NewCDNPTimer(10.4, 1213139, nil, "Tank|Healer|RemoveEnrage", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
local timerUppercutCD						= mod:NewCDNPTimer(20.3, 1217280, nil, nil, nil, 3)

--Abilities removed in 11.1
--Regular Warnings
--local warnRepair							= mod:Warning({type = "cast", spellId = 262554, color = 3, legacyOption = "announce262554cast"})--Removed in 11.1?
--local warnAzeriteHeartseeker				= mod:Warning({type = "target", spellId = 262515, color = 2, noFilter = true, legacyOption = "announce262515target"})

--Special Warnings
--local warnCover						= mod:Warning({type = "move", spellId = 263275, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, legacyOption = "SpecWarn263275move"})
--local warnEarthShield					= mod:Warning({type = "interrupt", spellId = 268709, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn268709interrupt"})
--local warnCola						= mod:Warning({type = "interrupt", spellId = 268129, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn268129interrupt"})
--local warnBlowtorch					= mod:Warning({type = "interrupt", spellId = 263103, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn263103interrupt"})
--local warnTransSyrum					= mod:Warning({type = "interrupt", spellId = 263066, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn263066interrupt"})
--local warnOvercharge					= mod:Warning({type = "interrupt", spellId = 262540, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn262540interrupt"})
--local warnAzeriteInjection			= mod:Warning({type = "dispel", spellId = 262947, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn262947dispel"})
--local warnOverchargeDispel			= mod:Warning({type = "dispel", spellId = 262540, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn262540dispel"})

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 GTFO

local annoyingCasts = {}

function mod:UppercutTarget(targetname)
	if not targetname then return end
	if self:AntiSpam(3, targetname) then
		if targetname == UnitName("player") then
			warnUppercut:Show()
			warnUppercut:Play("carefly")
			yellUppercut:Yell()
		end
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 268797 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnEnemyToGoo:Show(args.sourceName)
		warnEnemyToGoo:Play("kickcast")
	elseif spellId == 262092 then
		timerInhaleVaporsCD:Start(nil, args.sourceGUID)--TODO, move if mob is stunable
	elseif spellId == 263202 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRockLance:Show(args.sourceName)
		warnRockLance:Play("kickcast")
	elseif spellId == 280604 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnIcedSpritzer:Show(args.sourceName)
		warnIcedSpritzer:Play("kickcast")
	elseif spellId == 268702 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFuriousQuake:Show(args.sourceName)
		warnFuriousQuake:Play("kickcast")
	elseif spellId == 263215 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTectonicBarrier:Show(args.sourceName)
		warnTectonicBarrier:Play("kickcast")
	elseif spellId == 269302 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnToxicBlades:Show(args.sourceName)
		warnToxicBlades:Play("kickcast")
	elseif spellId == 268865 and self:AntiSpam(3, 2) then
		warnForceCannon:Show()
		warnForceCannon:Play("shockwave")
	elseif spellId == 267354 then
		timerFanOfKnivesCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(4, 5) then
			warnFanOfKnives:Show()
			warnFanOfKnives:Play("crowdcontrol")
		end
	elseif spellId == 473168 then
		if self:AntiSpam(3, 5) then
			warnRapidExtraction:Show()
			--warnRapidExtraction:Play("crowdcontrol")
		end
	elseif spellId == 263628 then
		timerChargedShieldCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnChargedShield:Show()
		end
	elseif spellId == 473304 then
		timerBrainstormCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBrainstorm:Show()
			warnBrainstorm:Play("watchstep")
		end
	elseif spellId == 269429 then
		timerChargedShotCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnChargedShot:Show()
		end
	elseif spellId == 1214754 then
		if self:AntiSpam(3, 2) then
			warnMassiveSlam:Show()
			warnMassiveSlam:Play("watchstep")
		end
	elseif spellId == 1217279 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "UppercutTarget", 0.1, 6)
	--elseif spellId == 267433 and self:AntiSpam(4, 1) then--IsValidWarning removed because it caused most activate mechs not to announce. re-add if it becomes problem
	--	warnActivateMech:Show()
	--elseif spellId == 263275 and self:IsValidWarning(args.sourceGUID) then
	--	warnCover:Show()
	--	warnCover:Play("moveboss")
	--elseif spellId == 262554 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(4, 2) then
	--	warnRepair:Show()
	--elseif spellId == 268129 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
	--	warnCola:Show(args.sourceName)
	--	warnCola:Play("kickcast")
	--elseif spellId == 268709 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
	--	warnEarthShield:Show(args.sourceName)
	--	warnEarthShield:Play("kickcast")
	--elseif spellId == 263103 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
	--	warnBlowtorch:Show(args.sourceName)
	--	warnBlowtorch:Play("kickcast")
	--elseif spellId == 263066 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
	--	warnTransSyrum:Show(args.sourceName)
	--	warnTransSyrum:Play("kickcast")
	--elseif spellId == 262540 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
	--	warnOvercharge:Show(args.sourceName)
	--	warnOvercharge:Play("kickcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 280604 then
		if not annoyingCasts[args.sourceGUID] then
			annoyingCasts[args.sourceGUID] = true
			timerIcedSpritzerCD:Start(21.5, args.sourceGUID)
		end
	elseif spellId == 268702 then
		timerFuriousQuakeCD:Start(22.7, args.sourceGUID)
	elseif spellId == 263215 then
		timerTectonicBarrierCD:Start(20.9, args.sourceGUID)
	elseif spellId == 268797 then
		timerEnemyToGoosCD:Start(24.2, args.sourceGUID)
	elseif spellId == 269090 then
		timerArtilleryBarrageCD:Start(12.1, args.sourceGUID)
		if self:AntiSpam(2, 3) then
			warnArtilleryBarrage:Show()
			warnArtilleryBarrage:Play("watchstep")
		end
	elseif spellId == 269302 then
		timerToxicBladesCD:Start(25.7, args.sourceGUID)
	elseif spellId == 1213893 then
		warnActivateMech:Show()
	elseif spellId == 473168 then
		timerRapidExtractionCD:Start(24.2, args.sourceGUID)
	elseif spellId == 1214751 then
		timerBrutalChargeCD:Start(12.2, args.sourceGUID)
		warnBrutalCharge:Show(args.destName)
	elseif spellId == 1213139 then
		timerOvertimeCD:Start(10.9, args.sourceGUID)
		warnOvertime:Show()
	--elseif spellId == 262515 and self:AntiSpam(2.5, args.destName) then
	--	warnAzeriteHeartseeker:CombinedShow(0.5, args.destName)
	elseif spellId == 1217279 then
		timerUppercutCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 280604 then
		if not annoyingCasts[args.destGUID] then
			annoyingCasts[args.destGUID] = true
			timerIcedSpritzerCD:Start(21.5, args.destGUID)
		end
	elseif args.extraSpellId == 268702 then
		timerFuriousQuakeCD:Start(22.7, args.destGUID)
	elseif args.extraSpellId == 263215 then
		timerTectonicBarrierCD:Start(20.9, args.destGUID)
	elseif args.extraSpellId == 268797 then
		timerEnemyToGoosCD:Start(24.2, args.destGUID)
	elseif args.extraSpellId == 269302 then
		timerToxicBladesCD:Start(25.7, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 262092 and args:IsDestTypeHostile() and self:IsValidWarning(args.destGUID) and self:AntiSpam(3, 3) then
		warnInhaleVapors:Show(args.destName)
	elseif spellId == 263215 and args:IsDestTypeHostile() and self:IsValidWarning(args.destGUID) and self:AntiSpam(3, 3) then
		warnTectonicBarrierDispel:Show(args.destName)
		warnTectonicBarrierDispel:Play("helpdispel")
	elseif spellId == 262377 and args:IsPlayer() and self:AntiSpam(3, 1) then
		warnSeekandDestroy:Show()
		warnSeekandDestroy:Play("justrun")
	--elseif spellId == 262947 and args:IsDestTypeHostile() and self:AntiSpam(3, 3) then
	--	warnAzeriteInjection:Show(args.destName)
	--	warnAzeriteInjection:Play("helpdispel")
	--elseif spellId == 262540 and args:IsDestTypeHostile() and self:AntiSpam(3, 3) then
	--	warnOverchargeDispel:Show(args.destName)
	--	warnOverchargeDispel:Play("helpdispel")
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 134232 then--Hired Assassin
		timerFanOfKnivesCD:Stop(args.destGUID)
		timerToxicBladesCD:Stop(args.destGUID)
	elseif cid == 136470 then--Refreshment Vendor
		timerIcedSpritzerCD:Stop(args.destGUID)
		annoyingCasts[args.destGUID] = nil
	elseif cid == 130635 then--Stonefury
		timerFuriousQuakeCD:Stop(args.destGUID)
		timerTectonicBarrierCD:Stop(args.destGUID)
	elseif cid == 133432 then--Venture Co. Alchemist
		timerEnemyToGoosCD:Stop(args.destGUID)
	elseif cid == 137029 then--Ordnance Specialist
		timerArtilleryBarrageCD:Stop(args.destGUID)
	elseif cid == 130435 then--Addled Thug
		timerInhaleVaporsCD:Stop(args.destGUID)
		timerUppercutCD:Stop(args.destGUID)
	elseif cid == 136139 then--Mechanized Peacekeeper
		timerChargedShieldCD:Stop(args.destGUID)
	elseif cid == 136643 then--Azerite Extractor
		timerRapidExtractionCD:Stop(args.destGUID)
	elseif cid == 133430 then--Venture Co. Mastermind
		timerBrainstormCD:Stop(args.destGUID)
	elseif cid == 133463 then--Venture Co. War Machine
		timerChargedShotCD:Stop(args.destGUID)
	elseif cid == 134012 then--Taskmaster Askari
		timerBrutalChargeCD:Stop(args.destGUID)
		timerOvertimeCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 134232 then--Hired Assassin
		timerToxicBladesCD:Start(9.6-delay, guid)
		timerFanOfKnivesCD:Start(13.3-delay, guid)
	elseif cid == 136470 then--Refreshment Vendor
		timerIcedSpritzerCD:Start(10.9-delay, guid)
	elseif cid == 130635 then--Stonefury
		timerTectonicBarrierCD:Start(5-delay, guid)
		timerFuriousQuakeCD:Start(11.3-delay, guid)
	elseif cid == 133432 then--Venture Co. Alchemist
		timerEnemyToGoosCD:Start(7.9-delay, guid)--7.9-15
--	elseif cid == 137029 then--Ordnance Specialist
--		timerArtilleryBarrageCD:Start(1.5-delay, guid)--Used pretty much instantly on pull
	elseif cid == 130435 then--Addled Thug
		timerInhaleVaporsCD:Start(9.9-delay, guid)--3.6 (sus, it might have been caused by late detection)
		timerUppercutCD:Start(16.5-delay, guid)--Iffy 9.5, these mobs fire affecting combat before they're actually affecting combat so initial timers can be glitchy
	elseif cid == 136139 then--Mechanized Peacekeeper
		timerChargedShieldCD:Start(16.7-delay, guid)
	elseif cid == 136643 then--Azerite Extractor
		timerRapidExtractionCD:Start(15.7-delay, guid)
	elseif cid == 133430 then--Venture Co. Mastermind
		timerBrainstormCD:Start(5.4-delay, guid)
	elseif cid == 133463 then--Venture Co. War Machine
		timerChargedShotCD:Start(6.9-delay, guid)
	elseif cid == 134012 then--Taskmaster Askari
		timerOvertimeCD:Start(6.9-delay, guid)
		timerBrutalChargeCD:Start(10-delay, guid)
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end
