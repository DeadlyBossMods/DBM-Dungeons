if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("SacredFlameTrash", "DBM-Party-WarWithin", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true
mod:SetZone(2649)
mod:RegisterZoneCombat(2649)

mod:RegisterEvents(
	"SPELL_CAST_START 424621 424423 424431 448515 424462 424420 427484 427356 427601 427609 462859 446776 448787 448485 448492 427897 427357 464240 448791 435156 444743 435165 427950",
	"SPELL_CAST_SUCCESS 453458 427484 427342 462859 427356 446776 424420 444728 424429 444743 448787 444296 427950",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 426964 424430 427621 444728 424419",
	"SPELL_AURA_APPLIED_DOSE 426964 424419",
	"SPELL_AURA_REMOVED 428150",
	"UNIT_DIED"
)
--TODO, target scan lunging strike?
--TODO, longer pulls for Trusted Guard timers
--TODO, nameplate timer for https://www.wowhead.com/beta/spell=424421/fireball on Taener Duelmal?
--TODO, Add Holy Smite? It's cast every 6 seconds give or take
--TODO, add https://www.wowhead.com/spell=427596/seal-of-lights-fury ? 12 second cd and 8 second duration, so once again it's mostly active
--TODO, reflective shield upgrade to special warning?
--[[
(ability.id = 424420) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 424420
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 221760) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 221760)

ability.id = 427342 and (type = "removebuff" or type = "cast")
--]]
--All normal Trash
--Regular Warnings
local warnThunderclap						= mod:Warning({type = "spell", spellId = 448492, color = 1, legacyOption = "announce448492spell"})
local warnPotShot							= mod:Warning({type = "you", spellId = 462859, color = 2, legacyOption = "announce462859you"})
local warnMortalStrike						= mod:Warning({type = "stack", spellId = 426964, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce426964stack"})
local warnBurstofLight						= mod:Warning({type = "cast", spellId = 427601, color = 3, legacyOption = "announce427601cast"})--SUPER obvious so doesn't need a special warning for now i think
local warnGreaterHeal						= mod:Warning({type = "cast", spellId = 427356, color = 2, legacyOption = "announce427356cast"})--High Prio Interrupt
local warnDefend							= mod:Warning({type = "spell", spellId = 427342, color = 3, voiceVersion = 3, legacyOption = "announce427342spell"})
local warnPounce							= mod:Warning({type = "cast", spellId = 446776, color = 2, optionDefault = false, voiceVersion = 3, legacyOption = "announce446776cast"})
local warnHeatWave							= mod:Warning({type = "cast", spellId = 427897, color = 2, legacyOption = "announce427897cast"})
local warnSacredToll						= mod:Warning({type = "cast", spellId = 448791, color = 2, legacyOption = "announce448791cast"})
local warnLightExpulsion					= mod:Warning({type = "cast", spellId = 435156, color = 2, legacyOption = "announce435156cast"})--On death spell, no CD
local warnBlazingStrike						= mod:Warning({type = "cast", spellId = 435165, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce435165cast"})
local warnSealofFlame						= mod:Warning({type = "cast", spellId = 427950, color = 2, legacyOption = "announce427950cast"})
local warnImpale							= mod:Warning({type = "target", spellId = 427621, color = 2, optionDefault = "Healer|RemoveBleed", noFilter = true, legacyOption = "announce427621target"})
local warnPurification						= mod:Warning({type = "target", spellId = 448787, color = 3, optionDefault = "Healer", noFilter = true, legacyOption = "announce448787target"})
local warnReflectiveShield					= mod:Warning({type = "target", spellId = 464240, color = 2, noFilter = true, legacyOption = "announce464240target"})

--Special Warnings
local warnDisruptingShout				= mod:Warning({type = "stopcast", spellId = 427609, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn427609cast"})
local warnCaltrops						= mod:Warning({type = "dodge", spellId = 453458, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn453458dodge"})
local warnFlamestrike					= mod:Warning({type = "dodge", spellId = 427484, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn427484dodge"})
local warnPurificationYou					= mod:Warning({type = "you", spellId = 448787, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn448787you"})
local warnShieldSlam					= mod:Warning({type = "defensive", spellId = 448485, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn448485defensive"})
--local yellChainLightning					= mod:NewYell(387127)
local warnGreaterHealInterrupt					= mod:Warning({type = "interrupt", spellId = 427356, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn427356interrupt"})
local warnHolySmite						= mod:Warning({type = "interrupt", spellId = 427357, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn427357interrupt2"})--Off by default so as not to interfere with greater heal
local warnFireballVolley				= mod:Warning({type = "interrupt", spellId = 444743, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn444743interrupt"})
local warnTemplarsWrath					= mod:Warning({type = "dispel", spellId = 444728, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn444728dispel"})
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 424430, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn424430gtfo"})

local timerCaltropsCD						= mod:NewCDNPTimer(26.6, 453458, nil, nil, nil, 3)--S3 updated
local timerFlamestrikeCD					= mod:NewCDNPTimer(22.6, 427484, nil, nil, nil, 3)
local timerGreaterHealCD					= mod:NewCDPNPTimer(21.8, 427356, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--S2 Updated (21.8-25.8) (might be 25.1 in S3, needs more data)
local timerDefendCD							= mod:NewCDNPTimer(30.3, 427342, nil, nil, nil, 5)
local timerImpaleCD							= mod:NewCDNPTimer(15.8, 427621, nil, nil, nil, 3)
local timerDisruptingShoutCD				= mod:NewCDNPTimer(23, 427609, nil, nil, nil, 2)
local timerPotShotCD						= mod:NewCDNPTimer(8.1, 462859, nil, nil, nil, 3)--8.1-10
local timerPounceCD							= mod:NewCDNPTimer(16.7, 446776, nil, nil, nil, 3)
local timerPurificationCD					= mod:NewCDNPTimer(17, 448787, nil, nil, nil, 5)
local timerShieldSlamCD						= mod:NewCDNPTimer(9.7, 448485, nil, nil, nil, 5)--9.7-13.8
local timerThunderclapCD					= mod:NewCDNPTimer(15.8, 448492, nil, nil, nil, 2)
local timerHeatWaveCD						= mod:NewCDNPTimer(18.2, 427897, nil, nil, nil, 2)
local timerSealofFlameCD					= mod:NewCDNPTimer(30.3, 427950, nil, nil, nil, 5)--Worth having now that CD was doubled
local timerReflectiveShieldCD				= mod:NewCDNPTimer(20.7, 464240, nil, nil, nil, 5)
local timerTemplarsWrathCD					= mod:NewCDNPTimer(23.1, 444728, nil, nil, nil, 5)
local timerConsecrationCD					= mod:NewCDNPTimer(23, 424429, nil, nil, nil, 3)
local timerSacredtollCD						= mod:NewCDNPTimer(17.2, 448791, nil, nil, nil, 5)--17.2-25.5
local timerFireballVolleyCD					= mod:NewCDNPTimer(26.7, 444743, nil, nil, nil, 4)
local timerBlazingStrikeCD					= mod:NewCDNPTimer(13.4, 435165, nil, nil, nil, 5)

----Everything below here are the adds from Captain Dailcry. treated as trash since they are pulled as trash, just like Court of Stars
--The Trusted Guard
mod:AddTimerLine(DBM:EJ_GetSectionInfo(27840))
--Sergeant Shaynemail
mod:AddTimerLine(DBM:EJ_GetSectionInfo(27825))
local warnBrutalSmash					= mod:Warning({type = "dodge", spellId = 424621, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn424621dodge"})
local warnLungingStrike					= mod:Warning({type = "moveaway", spellId = 424423, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn424423moveaway"})

local timerBrutalSmashCD					= mod:NewCDTimer(29.2, 424621, nil, nil, nil, 3)--Using full timer instead of nameplate only so we can cleaner update it
local timerLungingStrikeCD					= mod:NewCDTimer(14.5, 424423, nil, nil, nil, 3)
--Elaena Emberlanz
mod:AddTimerLine(DBM:EJ_GetSectionInfo(27828))
local warnHolyRadiance					= mod:Warning({type = "spell", spellId = 424431, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn424431spell"})
local warnDivineJudgement				= mod:Warning({type = "defensive", spellId = 448515, color = 2, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn448515defensive"})

local timerHolyRadianceCD					= mod:NewCDTimer(25.5, 424431, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerDivineJudgementCD				= mod:NewCDTimer(14.6, 448515, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

--Taener Duelmal
mod:AddTimerLine(DBM:EJ_GetSectionInfo(27831))
local warnEmberStorm					= mod:Warning({type = "dodge", spellId = 424462, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn424462dodge"})
local warnCinderblast					= mod:Warning({type = "interrupt", spellId = 424420, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn424420interrupt"})--No longer cast in 11.2? nothing on WCL

local timerEmberStormCD						= mod:NewCDTimer(24.3, 424462, nil, nil, nil, 3)--24.3-40
local timerCinderblastCD					= mod:NewCDTimer(15.6, 424420, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Can be MASSIVE delayed by cinderstorm or just rng

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 GTFO

function mod:Pottarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		if self:AntiSpam(4, 6) then
			warnPotShot:Show()
		end
	end
end

function mod:Purtarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnPurificationYou:Show()
		warnPurificationYou:Play("targetyou")
	else
		warnPurification:Show(targetname)
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 424621 then
		timerBrutalSmashCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBrutalSmash:Show()
			warnBrutalSmash:Play("watchstep")
		end
	elseif spellId == 427356 then
		if (warnGreaterHealInterrupt.option and self.Options[warnGreaterHealInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnGreaterHealInterrupt:Show(args.sourceName)
			warnGreaterHealInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnGreaterHeal:Show()
		end
	elseif spellId == 427357 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHolySmite:Show(args.sourceName)
		warnHolySmite:Play("kickcast")
	elseif spellId == 424462 then
		timerEmberStormCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnEmberStorm:Show()
			warnEmberStorm:Play("watchstep")
		end
	elseif spellId == 424423 then
		timerLungingStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnLungingStrike:Show()
			warnLungingStrike:Play("scatter")
		end
	elseif spellId == 424431 then
		timerHolyRadianceCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnHolyRadiance:Show()
			warnHolyRadiance:Play("aesoon")
		end
	elseif spellId == 448515 then
		timerDivineJudgementCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnDivineJudgement:Show()
			warnDivineJudgement:Play("defensive")
		end
	elseif spellId == 424420 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCinderblast:Show(args.sourceName)
			warnCinderblast:Play("kickcast")
		end
	elseif spellId == 427484 then
		if self:AntiSpam(3, 2) then
			warnFlamestrike:Show()
			warnFlamestrike:Play("watchstep")
		end
	elseif spellId == 427601 then
		if self:AntiSpam(3, 6) then
			warnBurstofLight:Show()
		end
	elseif spellId == 427609 then
		timerDisruptingShoutCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 1) then
			warnDisruptingShout:Show()
			warnDisruptingShout:Play("stopcast")
		end
	elseif spellId == 462859 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "Pottarget", 0.1, 8)
	elseif spellId == 446776 then
		if self:AntiSpam(3, 6) then
			warnPounce:Show()
			warnPounce:Play("crowdcontrol")
		end
	elseif spellId == 448787 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "Purtarget", 0.1, 4)
	elseif spellId == 448485 then
		timerShieldSlamCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnShieldSlam:Show()
			warnShieldSlam:Play("carefly")
		end
	elseif spellId == 448492 then
		timerThunderclapCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnThunderclap:Show()
		end
	elseif spellId == 427897 then
		timerHeatWaveCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnHeatWave:Show()
		end
	elseif spellId == 464240 then
		timerReflectiveShieldCD:Start(nil, args.sourceGUID)--Purely for debug purposes
		timerReflectiveShieldCD:Stop(args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnReflectiveShield:Show(args.sourceName)
		end
	elseif spellId == 448791 then
		timerSacredtollCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnSacredToll:Show()
		end
	elseif spellId == 435156 then
		if self:AntiSpam(3, 4) then
			warnLightExpulsion:Show()
		end
	elseif spellId == 444743 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFireballVolley:Show(args.sourceName)
			warnFireballVolley:Play("kickcast")
		end
	elseif spellId == 435165 then
		timerBlazingStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnBlazingStrike:Show()
		end
	elseif spellId == 427950 then
		if self:AntiSpam(3, 4) then
			warnSealofFlame:Show()
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 453458 then
		timerCaltropsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnCaltrops:Show()
			warnCaltrops:Play("watchstep")
		end
	elseif spellId == 427484 then
		timerFlamestrikeCD:Start(18.5, args.sourceGUID)--23-4.5
	elseif spellId == 427342 then
		timerDefendCD:Start(30.3, args.sourceGUID)
		if self:AntiSpam(3.5, 6) then
			warnDefend:Show()
			warnDefend:Play("crowdcontrol")
		end
	elseif spellId == 462859 then
		timerPotShotCD:Start(8.9, args.sourceGUID)--10.9-2
	elseif spellId == 427356 then
		timerGreaterHealCD:Start(21.8, args.sourceGUID)
	elseif spellId == 446776 then
		timerPounceCD:Start(15.2, args.sourceGUID)--16.7-1.5
	elseif spellId == 424420 then
		timerCinderblastCD:Start(15.6, args.sourceGUID)
	elseif spellId == 444728 then
		timerTemplarsWrathCD:Start(23.1, args.sourceGUID)
	elseif spellId == 424429 then
		timerConsecrationCD:Start(23, args.sourceGUID)
	elseif spellId == 444743 then
		timerFireballVolleyCD:Start(22.4, args.sourceGUID)
	elseif spellId == 448787 then
		timerPurificationCD:Start(15, args.sourceGUID)
	elseif spellId == 444296 then
		timerImpaleCD:Start(nil, args.sourceGUID)
	elseif spellId == 427950 then
		timerSealofFlameCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	local spellId = args.extraSpellId
	if spellId == 427356 then
		timerGreaterHealCD:Start(21.8, args.destGUID)
	elseif spellId == 424420 then
		timerCinderblastCD:Start(15.6, args.destGUID)
	elseif spellId == 444743 then
		timerFireballVolleyCD:Start(22.4, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 426964 then
		local amount = args.amount or 1
		if self:AntiSpam(3, 5) then
			warnMortalStrike:Show(args.destName, amount)
		end
	elseif spellId == 424430 and args:IsPlayer() and self:AntiSpam(3, 8) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 427621 then
		warnImpale:CombinedShow(0.5, args.destName)
	elseif spellId == 444728 and args:IsDestTypeHostile() and self:AntiSpam(3, 3) then
		warnTemplarsWrath:Show(args.destName)
		warnTemplarsWrath:Play("dispelboss")
	elseif spellId == 424419 then--Warcry from Captain Dailcry
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 211291 or cid == 239836 then--sergeant-shaynemail (boss/trash)
			timerBrutalSmashCD:RemoveTime(12.5, args.destGUID)
		elseif cid == 211290 or cid == 239833 then--elaena-emberlanz (boss/trash)
			timerDivineJudgementCD:RemoveTime(12.5, args.destGUID)
		elseif cid == 211289 or cid == 239834 then--taener-duelmal (boss/trash)
			timerEmberStormCD:RemoveTime(12.5, args.destGUID)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 428150 then
		timerReflectiveShieldCD:Start(20.7, args.destGUID)
	end
end

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 211291 or cid == 239836 then--sergeant-shaynemail (boss/trash)
		timerBrutalSmashCD:Stop(args.destGUID)
		timerLungingStrikeCD:Stop(args.destGUID)
	elseif cid == 211289 or cid == 239834 then--taener-duelmal (boss/trash)
		timerEmberStormCD:Stop(args.destGUID)
		timerCinderblastCD:Stop(args.destGUID)
	elseif cid == 211290 or cid == 239833 then--elaena-emberlanz (boss/trash)
		timerHolyRadianceCD:Stop(args.destGUID)
		timerDivineJudgementCD:Stop(args.destGUID)
	elseif cid == 206694 then--Fervent Sharpshooter
		timerCaltropsCD:Stop(args.destGUID)
		timerPotShotCD:Stop(args.destGUID)
	elseif cid == 206698 then--Fanatical Mage
		timerFlamestrikeCD:Stop(args.destGUID)
	elseif cid == 206705 then--Arathi Footman
		timerDefendCD:Stop(args.destGUID)
	elseif cid == 206696 then--Arathi Knight
		timerImpaleCD:Stop(args.destGUID)
		timerDisruptingShoutCD:Stop(args.destGUID)
	elseif cid == 206697 then--Devout Priest
		timerGreaterHealCD:Stop(args.destGUID)
	elseif cid == 206699 then--War Lynx
		timerPounceCD:Stop(args.destGUID)
	elseif cid == 206710 then--Lightspawn
		timerPurificationCD:Stop(args.destGUID)
	elseif cid == 212826 then--Guard Captain Suleyman
		timerShieldSlamCD:Stop(args.destGUID)
		timerThunderclapCD:Stop(args.destGUID)
	elseif cid == 212831 then--Forge Master Damian
		timerHeatWaveCD:Stop(args.destGUID)
		timerSealofFlameCD:Stop(args.destGUID)
	elseif cid == 212827 then--High Priest Aemya
		timerReflectiveShieldCD:Stop(args.destGUID)
	elseif cid == 207949 then--Zealous Templar
		timerTemplarsWrathCD:Stop(args.destGUID)
	elseif cid == 206704 then--Ardent Paladin
		timerConsecrationCD:Stop(args.destGUID)
		timerSacredtollCD:Stop(args.destGUID)
	elseif cid == 221760 then--Risen Mage
		timerFireballVolleyCD:Stop(args.destGUID)
	elseif cid == 217658 then--Sir Braunpyke
		timerBlazingStrikeCD:Stop(args.destGUID)
	end
end

--ALL initial timers here will need 1-2 second correction with transcriptor debug
--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay, uID)
	if cid == 211291 then--sergeant-shaynemail (boss)
		timerLungingStrikeCD:Start(20.8-delay, guid)
		timerBrutalSmashCD:Start(41.9, guid)--41.9-49.6???
	elseif cid == 239836 then--sergeant-shaynemail (trash)
--		timerLungingStrikeCD:Start(20.8-delay, guid)
--		timerBrutalSmashCD:Start(41.9, guid)--41.9-49.6???
	elseif cid == 211289 then--taener-duelmal (boss1)
		--timerCinderblastCD:Start(8.4-delay, guid)--8.4-11.8 (Disabled in 11.2?)
		timerEmberStormCD:Start(24.9, guid)
	elseif cid == 239834 then--taener-duelmal (trash)
--		timerCinderblastCD:Start(14-delay, guid)--(Disabled in 11.2?)
		timerEmberStormCD:Start(24.9, guid)
	elseif cid == 239833 then--elaena-emberlanz trash
		timerDivineJudgementCD:Start(9.3-delay, guid)
		timerHolyRadianceCD:Start(27.1, guid)
	elseif cid == 211290 then--elaena-emberlanz Boss
		timerDivineJudgementCD:Start(8.1-delay, guid)
		timerHolyRadianceCD:Start(16.9, guid)--16.9-26.6
	elseif cid == 206694 then--Fervent Sharpshooter
		timerPotShotCD:Start(3.3-delay, guid)
		timerCaltropsCD:Start(9.3-delay, guid)
	elseif cid == 206698 then--Fanatical Conjurer
		timerFlamestrikeCD:Start(9.7-delay, guid)
--	elseif cid == 206705 then--Arathi Footman
--		timerDefendCD:Start(0.5-delay, guid)--Likely has no initial timer, seems quite random. Could be health threshold check
	elseif cid == 206696 then--Arathi Knight
		timerImpaleCD:Start(1.7-delay, guid)
		timerDisruptingShoutCD:Start(19.5-delay, guid)
	--elseif cid == 206697 then--Devout Priest
	--	timerGreaterHealCD:Start(0.5-delay, guid)--Initila has health trigger
	elseif cid == 206699 then--War Lynx
		timerPounceCD:Start(5.6-delay, guid)
	elseif cid == 206710 then--Lightspawn
		timerPurificationCD:Start(6.6-delay, guid)
	elseif cid == 212826 then--Guard Captain Suleyman
		timerShieldSlamCD:Start(2.7-delay, guid)
		timerThunderclapCD:Start(15.8-delay, guid)
	elseif cid == 212831 then--Forge Master Damian
		timerHeatWaveCD:Start(6.2-delay, guid)
		timerSealofFlameCD:Start(16-delay, guid)
	elseif cid == 212827 then--High Priest Aemya
		timerReflectiveShieldCD:Start(4.6-delay, guid)
	elseif cid == 207949 then--Zealous Templar
		timerTemplarsWrathCD:Start(7.6-delay, guid)
	elseif cid == 206704 then
		timerConsecrationCD:Start(10-delay, guid)
		timerSacredtollCD:Start(13.3-delay, guid)
	elseif cid == 221760 then--Risen Mage
		timerFireballVolleyCD:Start(8.3-delay, guid)
	elseif cid == 217658 then--Sir Braunpyke
		timerBlazingStrikeCD:Start(7.3-delay, guid)
	end
end

function mod:LeavingZoneCombat()
	self:Stop(true)
end
