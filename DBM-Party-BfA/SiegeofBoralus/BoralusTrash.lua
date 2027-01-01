if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("BoralusTrash", "DBM-Party-BfA", 5)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true
mod:SetZone(1822)
mod:RegisterZoneCombat(1822)

mod:RegisterEvents(
	"SPELL_CAST_START 275826 256627 256957 256709 257170 272546 257169 272713 274569 272571 272888 272711 268260 257288 454440 272662 257732",
	"SPELL_CAST_SUCCESS 256627 256640 257170 256709 257288 272422 454437 275826 275835 272888 272546 454440 272711 257169 272571 256957 268260",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 256957 257168 272421 272571 272888 454437",
	"UNIT_DIED"
)

--TODO, heavy slash tank only?
--TODO, target scan Ricochet (272542)? (does it even still exist?)
--TODO, https://www.wowhead.com/beta/spell=275836/stinging-venom stack announcer for tank/healer?
--TODO, nameplate timer for Watertight shell. it has a really long CD (or is health based) and I haven't been able to find a shitter enough group to see two casts on a single mob yet
--[[
(ability.id = 275826 or ability.id = 256627 or ability.id = 256957 or ability.id = 256709 or ability.id = 257170 or ability.id = 272546 or ability.id = 257169 or ability.id = 272713 or ability.id = 274569 or ability.id = 272571 or ability.id = 272888 or ability.id = 257288 or ability.id = 268260 or ability.id = 272711 or ability.id = 275835 or ability.id = 454440 or ability.id = 272874) and type = "begincast"
 or (ability.id = 256640 or ability.id = 272422 or ability.id = 454437) and type = "cast"
 or (stoppedAbility.id = 256957 or stoppedAbility.id = 274569 or stoppedAbility.id = 272571 or stoppedAbility.id = 454440 or stoppedability.id = 275826)
 or (ability.id = 275826 or ability.id = 256627 or ability.id = 256957 or ability.id = 256709 or ability.id = 257170 or ability.id = 272546 or ability.id = 257169 or ability.id = 272713 or ability.id = 274569 or ability.id = 272571 or ability.id = 272888 or ability.id = 257288 or ability.id = 268260 or ability.id = 272711 or ability.id = 275835 or ability.id = 454440 or ability.id = 272874) and type = "cast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 211261) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 211261)
--]]
--Regular Warnings
local warnBananaRampage				= mod:Warning({type = "spell", spellId = 272546, color = 1, legacyOption = "announce272546spell"})
local warnBolsteringShout			= mod:Warning({type = "cast", spellId = 275826, color = 3, legacyOption = "announce275826cast"})--High Prio Interrupt
local warnWatertightShell			= mod:Warning({type = "cast", spellId = 256957, color = 3, legacyOption = "announce256957cast"})--High Prio Interrupt
local warnChoakingWaters			= mod:Warning({type = "cast", spellId = 272571, color = 3, legacyOption = "announce272571cast"})--High Prio Interrupt
local warnStinkyVomit				= mod:Warning({type = "cast", spellId = 454440, color = 3, legacyOption = "announce454440cast"})--High Prio Interrupt
local warnFerocity					= mod:Warning({type = "cast", spellId = 272888, color = 2, legacyOption = "announce272888cast"})
local warnAzeriteCharge				= mod:Warning({type = "target", spellId = 454437, color = 1, legacyOption = "announce454437target"})
local warnBurningTar				= mod:Warning({type = "spell", spellId = 256640, color = 1, legacyOption = "announce256640spell"})
local warnIronHook					= mod:Warning({type = "spell", spellId = 272662, color = 3, voiceVersion = 12, legacyOption = "announce272662spell"})

--Special Warnings
local warnSingingSteel			= mod:Warning({type = "defensive", spellId = 256709, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn256709defensive"})
local warnSlobberKnocker		= mod:Warning({type = "dodge", spellId = 256627, color = 1, special = true, optionVersion = 2, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn256627dodge2"})
local warnHeavySlash			= mod:Warning({type = "dodge", spellId = 257288, color = 1, special = true, optionDefault = "Tank", voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn257288dodge"})
local warnCrushingSlam			= mod:Warning({type = "spell", spellId = 272711, color = 2, special = true, voiceVersion = 2, voice = "frontal", legacyOption = "SpecWarn272711spell"})
--local warnTrample				= mod:Warning({type = "dodge", spellId = 272874, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn272874dodge"})
local warnBroadside				= mod:Warning({type = "dodge", spellId = 268260, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn268260dodge"})
local warnSavageTempest			= mod:Warning({type = "run", spellId = 257170, color = 4, special = true, voiceVersion = 2, voice = "whirlwind", legacyOption = "SpecWarn257170run"})--can tank run out too? or does it follow tank
local warnSightedArt			= mod:Warning({type = "you", spellId = 272421, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn272421you"})
local yellSightedArt				= mod:NewYell(272421)
local warnAzeriteChargeMoveAway			= mod:Warning({type = "moveaway", spellId = 454437, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn454437moveaway"})
local yellAzeriteCharge				= mod:NewYell(454437)
local warnBolsteringShoutInterrupt		= mod:Warning({type = "interrupt", spellId = 275826, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn275826interrupt"})--High Prio
local warnWatertightShellInterrupt		= mod:Warning({type = "interrupt", spellId = 256957, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn256957interrupt"})--High Prio (50 sec CD?, "kickcast")
local warnRevitalizingMist		= mod:Warning({type = "interrupt", spellId = 274569, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn274569interrupt"})--Same mob as choking waters, but also important
local warnChokingWaters			= mod:Warning({type = "interrupt", spellId = 272571, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn272571interrupt"})--High Prio
local warnStinkyVomitInterrupt			= mod:Warning({type = "interrupt", spellId = 454440, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn454440interrupt"})--High Prio
local warnWatertightShellDispel	= mod:Warning({type = "dispel", spellId = 256957, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn256957dispel"})
local warnCursedSlash			= mod:Warning({type = "dispel", spellId = 257168, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn257168dispel"})
local warnFerocityDispel				= mod:Warning({type = "dispel", spellId = 272888, color = 1, special = true, optionDefault = "RemoveEnrage", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn272888dispel2"})
local warnChokingWatersDispel	= mod:Warning({type = "dispel", spellId = 272571, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn272571dispel2"})
local warnFear					= mod:Warning({type = "spell", spellId = 257169, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn257169spell"})
local warnShatteringBellow		= mod:Warning({type = "stopcast", spellId = 257732, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 1, voice = "stopcast", legacyOption = "SpecWarn257732cast"})

local timerSlobberknockerCD			= mod:NewCDPNPTimer(18.8, 256627, nil, nil, nil, 5)--18.8-20.6
local timerBurningTarCD				= mod:NewCDNPTimer(20.1, 256640, nil, nil, nil, 3)
local timerSavageTempestCD			= mod:NewCDNPTimer(19.1, 257170, nil, nil, nil, 3)
local timerSavageTempest			= mod:NewCastNPTimer(3, 257170, nil, nil, nil, 5)
local timerSingSteelCD				= mod:NewCDNPTimer(16.5, 256709, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerHeavySlashCD				= mod:NewCDPNPTimer(20.6, 257288, nil, nil, nil, 5)
local timerSightedArtCD				= mod:NewCDNPTimer(12.1, 272421, nil, nil, nil, 3)
local timerAzeriteChargeCD			= mod:NewCDNPTimer(15.7, 454437, nil, nil, nil, 3)
local timerWatertightShellCD		= mod:NewCDPNPTimer(50, 256957, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Poor sample
local timerBolsteringShoutCD		= mod:NewCDPNPTimer(18.1, 275826, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerStingingVenomCoatingCD	= mod:NewCDNPTimer(16.9, 275835, nil, nil, nil, 5)--Lasts 10 seconds, recast time is 17 so has a high uptime
local timerFerocityCD				= mod:NewCDNPTimer(38.9, 272888, nil, nil, nil, 5)--Small sample, but it seems like a very long cooldown
local timerBananaRampageCD			= mod:NewCDNPTimer(16.9, 272546, nil, nil, nil, 3)
local timerBananaRampage			= mod:NewCastNPTimer(1.5, 272546, nil, false, nil, 5)
local timerStinkyVomitCD			= mod:NewCDPNPTimer(16.1, 454440, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--16.1-19.4
local timerCrushingSlamCD			= mod:NewCDNPTimer(20.6, 272711, nil, nil, nil, 2)
local timerTerrifyingRoarCD			= mod:NewCDNPTimer(31.6, 257169, nil, nil, nil, 2)
local timerChoakingWatersCD			= mod:NewCDPNPTimer(26.7, 272571, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--26.7-31.6
local timerIronHookCD				= mod:NewCDNPTimer(22.6, 272662, nil, nil, nil, 3)
local timerBroadsideCD				= mod:NewCDPNPTimer(11.5, 268260, nil, nil, nil, 3)--Boss version is 9.1 from previous cast finish, but this one is 11.5

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 275826 then
		if (warnBolsteringShoutInterrupt.option and self.Options[warnBolsteringShoutInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBolsteringShoutInterrupt:Show(args.sourceName)
			warnBolsteringShoutInterrupt:Play("kickcast")
		elseif self:AntiSpam(4, 7) then
			warnBolsteringShout:Show()
		end
	elseif spellId == 256627 and self:AntiSpam(3, 2) then
		warnSlobberKnocker:Show()
		warnSlobberKnocker:Play("frontal")
	elseif spellId == 256709 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnSingingSteel:Show()
			warnSingingSteel:Play("defensive")
		end
	elseif spellId == 257170 then
		timerSavageTempest:Start(nil, args.sourceGUID)
		if self:AntiSpam(4, 1) then
			warnSavageTempest:Show()
			warnSavageTempest:Play("whirlwind")
		end
	elseif spellId == 272546 then
		timerBananaRampage:Start(nil, args.sourceGUID)
		if self:AntiSpam(4, 6) then
			warnBananaRampage:Show()
		end
	elseif spellId == 257169 and self:AntiSpam(4, 5) then
		warnFear:Show()
		warnFear:Play("fearsoon")
	elseif spellId == 256957 then
		if (warnWatertightShellInterrupt.option and self.Options[warnWatertightShellInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnWatertightShellInterrupt:Show(args.sourceName)
			warnWatertightShellInterrupt:Play("kickcast")
		elseif self:AntiSpam(4, 7) then
			warnWatertightShell:Show()
		end
	elseif spellId == 274569 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRevitalizingMist:Show(args.sourceName)
		warnRevitalizingMist:Play("kickcast")
	elseif spellId == 272571 then
		if (warnChokingWaters.option and self.Options[warnChokingWaters.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnChokingWaters:Show(args.sourceName)
			warnChokingWaters:Play("kickcast")
		elseif self:AntiSpam(4, 7) then
			warnChoakingWaters:Show()
		end
	elseif spellId == 272888 and self:AntiSpam(4, 6) then
		warnFerocity:Show()
	elseif spellId == 272711 and self:AntiSpam(3, 4) then
		warnCrushingSlam:Show()
		warnCrushingSlam:Play("aesoon")
	elseif spellId == 268260 and args:GetSrcCreatureID() == 138465 then--Trash version
		if self:AntiSpam(3, 2) then
			warnBroadside:Show()
			warnBroadside:Play("watchstep")
		end
	elseif spellId == 257288 and args:GetSrcCreatureID() == 129879 and self:AntiSpam(3, 2) then--Trash version
		warnHeavySlash:Show()
		warnHeavySlash:Play("frontal")
	elseif spellId == 454440 then
		if (warnStinkyVomitInterrupt.option and self.Options[warnStinkyVomitInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnStinkyVomitInterrupt:Show(args.sourceName)
			warnStinkyVomitInterrupt:Play("kickcast")
		elseif self:AntiSpam(4, 7) then
			warnStinkyVomit:Show()
		end
	elseif spellId == 272662 and args:GetSrcCreatureID() == 129369 then
		warnIronHook:Show()
		warnIronHook:Play("pullin")
		timerIronHookCD:Start(nil, args.sourceGUID)
	elseif spellId == 257732 then
		warnShatteringBellow:Show()
		warnShatteringBellow:Play("stopcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 256627 then
		timerSlobberknockerCD:Start(16.8, args.sourceGUID)--18.8 - 2
	elseif spellId == 256640 then
		warnBurningTar:Show()
		timerBurningTarCD:Start(19.3, args.sourceGUID)
	elseif spellId == 257170 then
		timerSavageTempestCD:Start(16.1, args.sourceGUID)--19.1 - 3
	elseif spellId == 256709 then
		timerSingSteelCD:Start(14.1, args.sourceGUID)--16.6 - 2
	elseif spellId == 257288 then
		timerHeavySlashCD:Start(17.8, args.sourceGUID)--20.6 - 2.8
	elseif spellId == 272422 then--No filter needed, boss version doesn't fire this spellID
		timerSightedArtCD:Start(12.1, args.sourceGUID)
	elseif spellId == 454437 then
		timerAzeriteChargeCD:Start(15.7, args.sourceGUID)
	elseif spellId == 275826 then
		timerBolsteringShoutCD:Start(15.6, args.sourceGUID)--18.1 - 2.5
	elseif spellId == 275835 then
		timerStingingVenomCoatingCD:Start(15.4, args.sourceGUID)--16.9 - 1.5
	elseif spellId == 272888 then
		timerFerocityCD:Start(35.9, args.sourceGUID)--38.9 - 3
	elseif spellId == 272546 then
		timerBananaRampageCD:Start(15.4, args.sourceGUID)
	elseif spellId == 454440 then
		timerStinkyVomitCD:Start(15.2, args.sourceGUID)
	elseif spellId == 272711 then
		timerCrushingSlamCD:Start(17.1, args.sourceGUID)--20.6 - 3.5
	elseif spellId == 257169 then
		timerTerrifyingRoarCD:Start(28.6, args.sourceGUID)--31.6 - 3
	elseif spellId == 272571 then
		timerChoakingWatersCD:Start(24.2, args.destGUID)--26.7 - 2.5
	elseif spellId == 256957 then
		timerWatertightShellCD:Start(50, args.sourceGUID)
	elseif spellId == 268260 and args:GetSrcCreatureID() == 138465 then--Trash version
		timerBroadsideCD:Start(11.5, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 275826 then
		timerBolsteringShoutCD:Start(15.6, args.destGUID)--18.1 - 2.5
	elseif args.extraSpellId == 454440 then
		timerStinkyVomitCD:Start(15.2, args.destGUID)
	elseif args.extraSpellId == 272571 then
		timerChoakingWatersCD:Start(24.2, args.destGUID)--26.7 - 2.5
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 256957 and self:IsValidWarning(args.sourceGUID) and not args:IsDestTypePlayer() then
		warnWatertightShellDispel:CombinedShow(1, args.destName)
		warnWatertightShellDispel:ScheduleVoice(1, "helpdispel")
	elseif spellId == 257168 and self:IsValidWarning(args.sourceGUID) and self:CheckDispelFilter("curse") then
		warnCursedSlash:Show(args.destName)
		warnCursedSlash:Play("helpdispel")
	elseif spellId == 272421 and args:IsPlayer() and args:GetSrcCreatureID() ~= 129208 then--Want to filter it from firing on boss fight
		warnSightedArt:Show()
		warnSightedArt:Play("targetyou")
		yellSightedArt:Yell()
	elseif spellId == 272571 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") then
		warnChokingWatersDispel:Show(args.destName)
		warnChokingWatersDispel:Play("helpdispel")
	elseif spellId == 272888 and self:IsValidWarning(args.sourceGUID) then
		warnFerocityDispel:Show(args.destName)
		warnFerocityDispel:Play("helpdispel")
	elseif spellId == 454437 and args:IsDestTypePlayer() then
		if args:IsPlayer() then
			warnAzeriteChargeMoveAway:Show()
			warnAzeriteChargeMoveAway:Play("runout")
			yellAzeriteCharge:Yell()
		else
			warnAzeriteCharge:Show(args.destName)
		end
	end
end

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 129374 then--Scrimshaw Enforcer
		timerSlobberknockerCD:Stop(args.destGUID)
	elseif cid == 129372 then--Blacktar Bomber
		timerBurningTarCD:Stop(args.destGUID)
	elseif cid == 129369 then--Irontide Raider
		timerSavageTempestCD:Stop(args.destGUID)
		timerSavageTempest:Stop(args.destGUID)
		timerIronHookCD:Stop(args.destGUID)
	elseif cid == 129371 then--Riptide Shredder
		timerSingSteelCD:Stop(args.destGUID)
	elseif cid == 129879 or cid == 129996 then--Irontide Cleaver (Trash version)
		timerHeavySlashCD:Stop(args.destGUID)
	elseif cid == 141939 or cid == 138255 or cid == 135263 then--Ashvane Spotter
		timerSightedArtCD:Stop(args.destGUID)
	elseif cid == 128969 then--Ashvane Commander
		timerAzeriteChargeCD:Stop(args.destGUID)
		timerBolsteringShoutCD:Stop(args.destGUID)
	elseif cid == 137516 then--Ashvane Invader
		timerStingingVenomCoatingCD:Stop(args.destGUID)
	elseif cid == 137517 then--Ashvane Destroyer
		timerFerocityCD:Stop(args.destGUID)
	elseif cid == 129366 then--Bilge Rat Buccaneer
		timerBananaRampageCD:Stop(args.destGUID)
		timerBananaRampage:Stop(args.destGUID)
	elseif cid == 135241 then--Bilge Rat Pillager
		timerStinkyVomitCD:Stop(args.destGUID)
	elseif cid == 135245 then--Billage Rat Demolisher
		timerCrushingSlamCD:Stop(args.destGUID)
		timerTerrifyingRoarCD:Stop(args.destGUID)
	elseif cid == 129367 then--Bilge Rat Tempest
		timerChoakingWatersCD:Stop(args.destGUID)
	elseif cid == 129370 or cid == 144071 then--Ironhull WaveShaper
		timerWatertightShellCD:Stop(args.destGUID)
	end
end

--Spells not in combat log what so ever, so this relies on unit event off a users target or nameplate unit IDs, then syncing to group
--In combat log in TWW+, but keeping code around in case we get a classic BfA for some insane reason
--[[
function mod:UNIT_SPELLCAST_START(uId, _, spellId)
	if spellId == 272874 then
		local guid = UnitGUID(uId)
		if guid and self:IsValidWarning(guid, uId) then
			self:SendSync("Trample")
		end
	elseif spellId == 272711 then
		local guid = UnitGUID(uId)
		if guid and self:IsValidWarning(guid, uId) then
			self:SendSync("CrushingSlam")
		end
	elseif spellId == 268260 then
		local guid = UnitGUID(uId)
		if guid and self:IsValidWarning(guid, uId) then
			self:SendSync("Broadside")
		end
	end
end

function mod:OnSync(msg)
	if msg == "Trample" and self:AntiSpam(4, 10) then
		warnTrample:Show()
		warnTrample:Play("chargemove")
	elseif msg == "CrushingSlam" and self:AntiSpam(2.5, 2) then
		warnCrushingSlam:Show()
		warnCrushingSlam:Play("frontal")
	elseif msg == "Broadside" then
		warnBroadside:Show()
		warnBroadside:Play("watchstep")
	end
end
--]]

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 129374 then--Scrimshaw Enforcer
--		timerSlobberknockerCD:Start(16.8-delay, guid)--Might be 10ish, wait for improved logs
	elseif cid == 129372 then--Blacktar Bomber
		timerBurningTarCD:Start(8-delay, guid)--They use fire bomb instantly
	elseif cid == 129369 then--Irontide Raider
		timerSavageTempestCD:Start(11-delay, guid)
	elseif cid == 129371 then--Riptide Shredder
		timerSingSteelCD:Start(3.5-delay, guid)
	elseif cid == 129879 or cid == 129996 then--Irontide Cleaver (Trash and Boss version, which both now only spawn on boss)
		timerHeavySlashCD:Start(4.2-delay, guid)
--	elseif cid == 141939 or cid == 138255 or cid == 135263 then--Ashvane Spotter
--		timerSightedArtCD:Start(12.1-delay, guid)
	elseif cid == 128969 then--Ashvane Commander
		timerAzeriteChargeCD:Start(1-delay, guid)
		timerBolsteringShoutCD:Start(7.5-delay, guid)
--	elseif cid == 137516 then--Ashvane Invader
--		timerStingingVenomCoatingCD:Start(15.4-delay, guid)--Used near instantly
	elseif cid == 137517 then--Ashvane Destroyer
		timerFerocityCD:Start(4.2-delay, guid)
	elseif cid == 129366 then--Bilge Rat Buccaneer
		timerBananaRampageCD:Start(1.7-delay, guid)
	elseif cid == 135241 then--Bilge Rat Pillager
		timerStinkyVomitCD:Start(4-delay, guid)
	elseif cid == 135245 then--Billage Rat Demolisher
		timerCrushingSlamCD:Start(5.5-delay, guid)
		timerTerrifyingRoarCD:Start(14-delay, guid)
	elseif cid == 129367 then--Bilge Rat Tempest
		timerChoakingWatersCD:Start(5.0-delay, guid)
--	elseif cid == 129370 or cid == 144071 then--Ironhull WaveShaper
--		timerWatertightShellCD:Start(50-delay, guid)--Too mcuh variance, might be health based for initial cast
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end
