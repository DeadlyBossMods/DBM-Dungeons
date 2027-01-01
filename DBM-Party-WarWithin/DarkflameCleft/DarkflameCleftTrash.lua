if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("DarkflameCleftTrash", "DBM-Party-WarWithin", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true
mod:SetZone(2651)
mod:RegisterZoneCombat(2651)

mod:RegisterEvents(
	"SPELL_CAST_START 425536 423501 430171 426883 426261 426295 426619 440652 424322 428066 423479 428563 1218117 422541 426260",--422414
	"SPELL_CAST_SUCCESS 422541 424322 428019 425536 426883 426295 1218131",--426295 422414
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 425555 428019 424650",
	"SPELL_AURA_APPLIED_DOSE 425555",
--	"SPELL_AURA_REMOVED",
	"UNIT_DIED"
)

--TODO, longer trash pulls for missing CD timers for: Mole Frenzy, Quenching Blast, Bonk!, Flaming Tether, Drain Light, Surging Wax
--TODO, add https://www.wowhead.com/spell=426260/pyro-pummel for https://www.wowhead.com/npc=212411/torchsnarl ? It's not in combat log?
--TODO, fine tune crude weapons if it feels too spammy
--TODO, spreadsheet suggests https://www.wowhead.com/ptr-2/spell=427929/nasty-nibble but can't find it in any logs
--TODO, add optional candleflame bolt interrupt warning? it's a very spammed tank only firebolt
--TODO, warn when Skittering Darkness is low on health if melee (Unstable Shadows)?
--[[
(ability.id = 422414) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 422414
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 208456) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 208456)
--]]
--Regular Warnings
local warnCrudeWeapons						= mod:Warning({type = "stack", spellId = 425555, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce425555stack"})
local warnQuenchingBlast					= mod:Warning({type = "spell", spellId = 430171, color = 1, legacyOption = "announce430171spell"})
local warnMoleFrenzy						= mod:Warning({type = "cast", spellId = 425536, color = 2, legacyOption = "announce425536cast"})--High Prio Interrupt
local warnFlamingTether						= mod:Warning({type = "cast", spellId = 426295, color = 2, legacyOption = "announce426295cast"})--High Prio Interrupt
local warnExplosiveFlame					= mod:Warning({type = "cast", spellId = 424322, color = 2, legacyOption = "announce424322cast"})--High Prio Interrupt
local warnBonk								= mod:Warning({type = "cast", spellId = 426883, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce426883cast"})
local warnOverpoweringRoar					= mod:Warning({type = "cast", spellId = 428066, color = 2, legacyOption = "announce428066cast"})
local warnDrainLight						= mod:Warning({type = "cast", spellId = 422541, color = 2, legacyOption = "announce422541cast"})--High Prio Interrupt
local warnOHHeadlock						= mod:Warning({type = "target", spellId = 426619, color = 3, noFilter = true, legacyOption = "announce426619target"})

--Special Warnings
local warnMassiveStomp					= mod:Warning({type = "spell", spellId = 1218117, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn1218117spell"})
local warnWildWallop					= mod:Warning({type = "dodge", spellId = 423501, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn423501dodge"})
local warnCeaselessFlame				= mod:Warning({type = "dodge", spellId = 426261, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn426261dodge"})
local yellCeaselessFlame					= mod:NewYell(426261)
--local warnShadowSmash					= mod:Warning({type = "dodge", spellId = 422414, color = 2, special = true, voiceVersion = 15, legacyOption = "SpecWarn422414dodge"})
local warnSurgingFlame					= mod:Warning({type = "dodge", spellId = 440652, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn440652dodge"})
local warnBurningCandles				= mod:Warning({type = "dodge", spellId = 1218131, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1218131dodge"})
local warnPyroPummel					= mod:Warning({type = "dodge", spellId = 426260, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn426260dodge"})--Not CD based, conditional based, so no NP timer
local warnOHHeadlockYou					= mod:Warning({type = "you", spellId = 426619, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn426619you"})
--local warnStormshield					= mod:Warning({type = "dispel", spellId = 386223, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2})
local warnMoleFrenzyInterrupt					= mod:Warning({type = "interrupt", spellId = 425536, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn425536interrupt"})--High Prio Interrupt
local warnFlamingTetherInterrupt					= mod:Warning({type = "interrupt", spellId = 426295, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn426295interrupt"})--High Prio Interrupt
local warnExplosiveFlameInterrupt				= mod:Warning({type = "interrupt", spellId = 424322, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn424322interrupt"})--High Prio Interrupt
local warnWicklighterBolt				= mod:Warning({type = "interrupt", spellId = 423479, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn423479interrupt"})--Spammed ability, so off by default
local warnFlamebolt						= mod:Warning({type = "interrupt", spellId = 428563, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn428563interrupt"})--Spammed ability, so off by default
local warnDrainLightInterrupt					= mod:Warning({type = "interrupt", spellId = 422541, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn422541interrupt"})--High Prio Interrupt
local warnFlashpoint					= mod:Warning({type = "dispel", spellId = 428019, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn428019dispel"})
local warnPanicked						= mod:Warning({type = "dispel", spellId = 424650, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn424650dispel"})

local timerWildWallopCD						= mod:NewCDNPTimer(21, 423501, nil, nil, nil, 3)--S2 value
local timerOverpoweringRoarCD				= mod:NewCDNPTimer(23, 428066, nil, nil, nil, 2)--S2 value
local timerQuenchingBlastCD					= mod:NewCDNPTimer(15.5, 430171, nil, nil, nil, 2)--15.5-18.3 usually 18.2
local timerSurgingFlameCD					= mod:NewCDNPTimer(24.4, 440652, nil, nil, nil, 3)
local timerMoleFrenzyCD						= mod:NewCDPNPTimer(25.8, 425536, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBonkCD							= mod:NewCDNPTimer(17, 426883, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--15-24
local timerCeaselessFlameCD					= mod:NewCDPNPTimer(36.2, 426261, nil, nil, nil, 3)
local timerFlamingTetherCD					= mod:NewCDPNPTimer(36.7, 426295, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerOHHeadlockCD						= mod:NewCDNPTimer(36.4, 426619, nil, nil, nil, 3)
local timerMassiveStompCD					= mod:NewCDNPTimer(18.2, 1218117, nil, nil, nil, 2)
local timerDrainLightCD						= mod:NewCDPNPTimer(16.2, 422541, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerShadowSmashCD					= mod:NewCDPNPTimer(12, 422414, nil, nil, nil, 3)
local timerExplosiveFlameCD					= mod:NewCDPNPTimer(22.8, 424322, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Possibly even higher CD
local timerFlashPointCD						= mod:NewCDNPTimer(13.6, 428019, nil, nil, nil, 5)
local timerBurningCandlesCD					= mod:NewCDNPTimer(17, 1218131, nil, nil, nil, 3)

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

function mod:CeaseTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		yellCeaselessFlame:Yell()
	end
end

function mod:OHHeadlockTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnOHHeadlockYou:Show()
		warnOHHeadlockYou:Play("targetyou")
	else
		warnOHHeadlock:Show(targetname)
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 425536 then
		if (warnMoleFrenzyInterrupt.option and self.Options[warnMoleFrenzyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMoleFrenzyInterrupt:Show(args.sourceName)
			warnMoleFrenzyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnMoleFrenzy:Show()
		end
	elseif spellId == 426295 then
		if (warnFlamingTetherInterrupt.option and self.Options[warnFlamingTetherInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFlamingTetherInterrupt:Show(args.sourceName)
			warnFlamingTetherInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnFlamingTether:Show()
		end
	elseif spellId == 424322 then
		if (warnExplosiveFlameInterrupt.option and self.Options[warnExplosiveFlameInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnExplosiveFlameInterrupt:Show(args.sourceName)
			warnExplosiveFlameInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnExplosiveFlame:Show()
		end
	elseif spellId == 423479 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnWicklighterBolt:Show(args.sourceName)
		warnWicklighterBolt:Play("kickcast")
	elseif spellId == 430171 then
		if self:AntiSpam(3, 4) then
			warnQuenchingBlast:Show()
		end
		timerQuenchingBlastCD:Start(nil, args.sourceGUID)
	elseif spellId == 426883 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			if self:AntiSpam(3, 5) then
				warnBonk:Show()
			end
		end
	elseif spellId == 423501 then
		timerWildWallopCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnWildWallop:Show()
			warnWildWallop:Play("watchstep")
		end
	elseif spellId == 426261 then
		timerCeaselessFlameCD:Start(nil, args.sourceGUID)
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "CeaseTarget", 0.1, 6)
		if self:AntiSpam(3, 2) then
			warnCeaselessFlame:Show()
			warnCeaselessFlame:Play("frontal")
		end
	elseif spellId == 426619 then
		timerOHHeadlockCD:Start(nil, args.sourceGUID)
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "OHHeadlockTarget", 0.1, 6)
	--elseif spellId == 422414 then
	--	if self:AntiSpam(3, 2) then
	--		warnShadowSmash:Show()
	--		warnShadowSmash:Play("frontal")
	--	end
	elseif spellId == 440652 then
		timerSurgingFlameCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnSurgingFlame:Show()
			warnSurgingFlame:Play("watchstep")
		end
	elseif spellId == 428066 then
		timerOverpoweringRoarCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnOverpoweringRoar:Show()
		end
	elseif spellId == 428563 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFlamebolt:Show(args.sourceName)
		warnFlamebolt:Play("kickcast")
	elseif spellId == 1218117 then
		timerMassiveStompCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnMassiveStomp:Show()
			warnMassiveStomp:Play("carefly")
		end
	elseif spellId == 422541 then
		if (warnDrainLightInterrupt.option and self.Options[warnDrainLightInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDrainLightInterrupt:Show(args.sourceName)
			warnDrainLightInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnDrainLight:Show()
		end
	elseif spellId == 426260 then
		if self:AntiSpam(3, 2) then
			warnPyroPummel:Show()
			warnPyroPummel:Play("frontal")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 422541 then
		timerDrainLightCD:Start(16.2, args.sourceGUID)
	--elseif spellId == 422414 then
	--	timerShadowSmashCD:Start(12, args.sourceGUID)
	elseif spellId == 424322 then
		timerExplosiveFlameCD:Start(22.8, args.sourceGUID)
	elseif spellId == 428019 then
		timerFlashPointCD:Start(14.1, args.sourceGUID)
	elseif spellId == 425536 then
		timerMoleFrenzyCD:Start(23.8, args.sourceGUID)--25.8-2
	elseif spellId == 426883 then
		timerBonkCD:Start(14.6, args.sourceGUID)--17-2
	elseif spellId == 426295 then
		timerFlamingTetherCD:Start(36.7, args.sourceGUID)
	elseif spellId == 1218131 and self:AntiSpam(3, 9) then
		if self:AntiSpam(3, 2) then
			warnBurningCandles:Show()
			warnBurningCandles:Play("watchstep")
		end
		timerBurningCandlesCD:Start(17, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	local spellId = args.extraSpellId
	if spellId == 426295 then
		timerFlamingTetherCD:Start(36.7, args.destGUID)
	elseif spellId == 424322 then
		timerExplosiveFlameCD:Start(22.8, args.destGUID)
	elseif spellId == 425536 then
		timerMoleFrenzyCD:Start(23.8, args.destGUID)--25.8-2
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 425555 then
		local amount = args.amount or 1
		if (amount >= 5) and self:AntiSpam(3, 5) then
			warnCrudeWeapons:Show(args.destName, amount)
		end
	elseif spellId == 428019 and self:CheckDispelFilter("magic") then
		warnFlashpoint:Show(args.destName)
		warnFlashpoint:Play("dispelnow")
	elseif spellId == 424650 then
		warnPanicked:Show(args.destName)
		warnPanicked:Play("enrage")
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 210818 then--Lowly Moleherd
		timerMoleFrenzyCD:Stop(args.destGUID)
	elseif cid == 211121 then--Rank Overseeer
		timerWildWallopCD:Stop(args.destGUID)
		timerOverpoweringRoarCD:Stop(args.destGUID)
	elseif cid == 208450 then--Wandering Candle
		timerQuenchingBlastCD:Stop(args.destGUID)
		timerSurgingFlameCD:Stop(args.destGUID)
	elseif cid == 212383 then--Kobold Taskworker
		timerBonkCD:Stop(args.destGUID)
	elseif cid == 212412 then--Sootsnout
		timerCeaselessFlameCD:Stop(args.destGUID)
		timerFlamingTetherCD:Stop(args.destGUID)
		timerBurningCandlesCD:Stop(args.destGUID)
	elseif cid == 212411 then--Torchsnarl
		timerOHHeadlockCD:Stop(args.destGUID)
		timerMassiveStompCD:Stop(args.destGUID)
	elseif cid == 208456 then--Shuffling Horror
		--timerShadowSmashCD:Stop(args.destGUID)
		timerDrainLightCD:Stop(args.destGUID)
	elseif cid == 211228 or cid == 220815 or cid == 223770 or cid == 223772 or cid == 223773 or cid == 223774 or cid == 223775 or cid == 223776 or cid == 223777 then--Blazing Fiend
		timerExplosiveFlameCD:Stop(args.destGUID)
	elseif cid == 210812 then--Royal Wicklighter
		timerFlashPointCD:Stop(args.destGUID)
	end
end

--TEMP, most of these timers are set high on purpose due to poor debug on PTR, so idea is to force trigger debug prints with them
--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 210818 then--Lowly Moleherd
		timerMoleFrenzyCD:Start(5.9-delay, guid)
	elseif cid == 211121 then--Rank Overseeer
		timerWildWallopCD:Start(8.4-delay, guid)--8.8-14.5
		timerOverpoweringRoarCD:Start(10.2-delay, guid)--10.2-14.5
	elseif cid == 208450 then--Wandering Candle
		timerQuenchingBlastCD:Start(4.7-delay, guid)
		timerSurgingFlameCD:Start(10.7-delay, guid)
	elseif cid == 212383 then--Kobold Taskworker
		timerBonkCD:Start(4.2-delay, guid)
	elseif cid == 212412 then--Sootsnout
		timerCeaselessFlameCD:Start(6.2-delay, guid)
		timerBurningCandlesCD:Start(9.9-delay, guid)
		timerFlamingTetherCD:Start(21.5-delay, guid)
	elseif cid == 212411 then--Torchsnarl
--		timerOHHeadlockCD:Start(2-delay, guid)--Used near instantly
		timerMassiveStompCD:Start(5.0-delay, guid)
	elseif cid == 208456 then--Shuffling Horror
	--	timerShadowSmashCD:Start(12-delay, guid)
		timerDrainLightCD:Start(2.2-delay, guid)
	--elseif cid == 211228 or cid == 220815 or cid == 223770 or cid == 223772 or cid == 223773 or cid == 223774 or cid == 223775 or cid == 223776 or cid == 223777 then--Blazing Fiend
	--	timerExplosiveFlameCD:Start(20.4-delay, guid)--Used instantly on engage, no initial CD
	elseif cid == 210812 then--Royal Wicklighter
		timerFlashPointCD:Start(3.7-delay, guid)
	end
end

function mod:LeavingZoneCombat()
	self:Stop(true)
end
