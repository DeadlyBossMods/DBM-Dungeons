local mod	= DBM:NewMod("DawnoftheInfiniteTrash", "DBM-Party-Dragonflight", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
--mod:SetModelID(47785)
mod:SetZone(2579)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
--	"SPELL_CAST_START 415770 413487 415435 415437 413529 413621 413622 412806 411958 412505 400165 413607 412136 413024 413023 412922 417481 419327 412378 412262 412233 412200 413427 407205 407535 419351 413544 412215 418200 411300 407891 415769 415436 412156",
--	"SPELL_CAST_SUCCESS 411994 412012 418435",
--	"SPELL_AURA_APPLIED 412063 415554 415437 413547",
--	"SPELL_AURA_APPLIED_DOSE",
--	"SPELL_AURA_REMOVED",
--	"UNIT_DIED",
	"GOSSIP_SHOW"
)

--[[

--]]
--TODO, mod should add line separators and actually separate abilities by which half of instance it is for cleaner order
--TODO, add https://www.wowhead.com/ptr-2/spell=411952/millennium-aid ?
--TODO, electro Juiced Gigablast timer still needs data
--TODO, Healing wave timer
--local warnTemposlice						= mod:Warning({type = "spell", spellId = 412012, color = 2, voiceVersion = 3, legacyOption = "announce412012spell"})--High Prio Stun
--local warnElectroJuicedGigablast			= mod:Warning({type = "cast", spellId = 412200, color = 2, voiceVersion = 3, legacyOption = "announce412200cast"})--High Prio Stun
--local warnInfiniteSchism					= mod:Warning({type = "cast", spellId = 419327, color = 2, legacyOption = "announce419327cast"})--, nil, nil, nil, nil, nil, 3
--local warnDeployGoblinSappers				= mod:Warning({type = "cast", spellId = 407535, color = 2, voiceVersion = 3, legacyOption = "announce407535cast"})
--local warnTripleStrike						= mod:Warning({type = "cast", spellId = 413487, color = 2, optionDefault = "Tank", legacyOption = "announce413487cast"})
--local warnRendingCleave						= mod:Warning({type = "cast", spellId = 412505, color = 2, optionDefault = "Tank", legacyOption = "announce412505cast"})--High Prio
--local warnTitanicBulwark					= mod:Warning({type = "cast", spellId = 413024, color = 2, optionDefault = "Tank", legacyOption = "announce413024cast"})
--local warnStatickyPunch						= mod:Warning({type = "cast", spellId = 412262, color = 2, optionDefault = "Tank", legacyOption = "announce412262cast"})
--local warnBloom								= mod:Warning({type = "cast", spellId = 413544, color = 2, legacyOption = "announce413544cast"})
--local warnCorrodingVolley					= mod:Warning({type = "cast", spellId = 413607, color = 3, legacyOption = "announce413607cast"})--High Prio Off Interrupt
--local warnEnervateKick						= mod:Warning({type = "cast", spellId = 415437, color = 3, legacyOption = "announce415437cast"})--High Prio Off Interrupt
--local warnInfiniteBoltVolley				= mod:Warning({type = "cast", spellId = 415770, color = 3, legacyOption = "announce415770cast"})--High Prio Off Interrupt
--local warnDisplacedChronosequence			= mod:Warning({type = "cast", spellId = 417481, color = 3, legacyOption = "announce417481cast"})--High Prio Off Interrupt
--local warnInfiniteBurn						= mod:Warning({type = "cast", spellId = 418200, color = 3, legacyOption = "announce418200cast"})--High Prio Off Interrupt
--local warnFishBoltVolley					= mod:Warning({type = "cast", spellId = 411300, color = 3, legacyOption = "announce411300cast"})--High Prio Off Interrupt
--local warnDizzyingSands						= mod:Warning({type = "cast", spellId = 412378, color = 3, legacyOption = "announce412378cast"})--High Prio Off Interrupt
--local warnRocketBoltVolley					= mod:Warning({type = "cast", spellId = 412233, color = 3, legacyOption = "announce412233cast"})--High Prio Off Interrupt
--local warnHealingWave						= mod:Warning({type = "cast", spellId = 407891, color = 3, legacyOption = "announce407891cast"})--High Prio Off Interrupt
--local warnEnervate							= mod:Warning({type = "target", spellId = 415437, color = 2, legacyOption = "announce415437target"})
--
--local warnInfiniteFury					= mod:Warning({type = "spell", spellId = 413622, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn413622spell"})
--local warnAncientRadiance				= mod:Warning({type = "spell", spellId = 413023, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn413023spell"})
--local warnTemporalStrike				= mod:Warning({type = "dodge", spellId = 412136, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412136dodge"})
--local warnTimerip						= mod:Warning({type = "dodge", spellId = 412063, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412063dodge"})
--local warnUntwist						= mod:Warning({type = "dodge", spellId = 413529, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn413529dodge"})
--local warnTimelessCurse					= mod:Warning({type = "dodge", spellId = 413621, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn413621dodge"})
--local warnBlightSpew					= mod:Warning({type = "dodge", spellId = 412806, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412806dodge"})
--local warnOrbofContemplation			= mod:Warning({type = "dodge", spellId = 412129, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412129dodge"})--High Prio
--local yellOrbofContemplation				= mod:NewShortYell(412129)--targets off a player, but everyone needs to dodge the orb
----local warnElectroJuicedGigablastDodge		= mod:Warning({type = "dodge", spellId = 412200, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412200dodge"})
--local warnVolatileMortar				= mod:Warning({type = "dodge", spellId = 407205, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn407205dodge"})
--local warnBronzeExhalation				= mod:Warning({type = "dodge", spellId = 419351, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn419351dodge"})--High Prio
--local warnShroudingSandstorm			= mod:Warning({type = "dodge", spellId = 412215, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412215dodge"})--High Prio
--local warnBombingRun					= mod:Warning({type = "dodge", spellId = 412156, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn412156dodge"})
--local warnEnervateYou					= mod:Warning({type = "moveaway", spellId = 415437, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn415437moveaway"})
--local yellEnervate							= mod:NewShortYell(415437)
----local yellAstralBombFades					= mod:NewShortFadesYell(387843)
--local warnChronoburst					= mod:Warning({type = "dispel", spellId = 415769, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn415769dispel"})
--local yellChronoburst						= mod:NewShortYell(415769)
--local warnEnervateDispel				= mod:Warning({type = "dispel", spellId = 415437, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn415437dispel"})
--local warnBloomDispel							= mod:Warning({type = "dispel", spellId = 413544, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn413544dispel"})
--local warnInfiniteBoltVolleyInterrupt			= mod:Warning({type = "interrupt", spellId = 415770, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn415770interrupt"})--High Prio
--local warnChronomelt					= mod:Warning({type = "interrupt", spellId = 411994, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn411994interrupt"})
--local warnInfiniteBolt					= mod:Warning({type = "interrupt", spellId = 415435, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn415435interrupt"})
--local warnEnervateInterrupt						= mod:Warning({type = "interrupt", spellId = 415437, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn415437interrupt"})--High Prio
--local warnStonebolt						= mod:Warning({type = "interrupt", spellId = 411958, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn411958interrupt"})
--local warnCorrodingVolleyInterrupt				= mod:Warning({type = "interrupt", spellId = 413607, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn413607interrupt"})
--local warnEpochBolt						= mod:Warning({type = "interrupt", spellId = 400165, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, legacyOption = "SpecWarn400165interrupt2"})--Lower prio over Corroding Volley
--local warnBindingGrasp					= mod:Warning({type = "interrupt", spellId = 412922, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn412922interrupt"})
--local warnDisplacedChronosequenceInterrupt		= mod:Warning({type = "interrupt", spellId = 417481, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn417481interrupt"})--High Prio
--local warnDizzyingSandsInterrupt					= mod:Warning({type = "interrupt", spellId = 412378, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn412378interrupt"})--High Prio
--local warnRocketBoltVolleyInterrupt				= mod:Warning({type = "interrupt", spellId = 412233, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn412233interrupt"})--High Prio
--local warnInfiniteBurnInterrupt					= mod:Warning({type = "interrupt", spellId = 418200, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn418200interrupt"})--High Prio
--local warnFishBoltVolleyInterrupt				= mod:Warning({type = "interrupt", spellId = 411300, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn411300interrupt"})--High Prio
--local warnHealingWaveInterrupt					= mod:Warning({type = "interrupt", spellId = 407891, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn407891interrupt"})--High Prio
--local warnTimebeam						= mod:Warning({type = "interrupt", spellId = 413427, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn413427interrupt"})
--
----First half
--local timerChronomeltCD						= mod:NewCDNPTimer(18.2, 411994, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
----local timerTemposliceCD					= mod:NewCDNPTimer(21.8, 378003, nil, nil, nil, 5)--21-37, disabled for now
--local timerChronoBurstCD					= mod:NewCDNPTimer(20.6, 415769, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
--local timerInfiniteBoltVolleyCD				= mod:NewCDNPTimer(13.3, 415770, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerTripleStrikeCD					= mod:NewCDNPTimer(12.1, 413487, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerTaintedSandsCD					= mod:NewCDNPTimer(13.3, 415436, nil, nil, nil, 3)
--local timerEnervateCD						= mod:NewCDNPTimer(13.3, 415437, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerBloomCD							= mod:NewCDNPTimer(18.2, 413544, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
--local timerUntwistCD						= mod:NewCDNPTimer(13.3, 413529, nil, nil, nil, 3)
--local timerTimelessCurseCD					= mod:NewCDNPTimer(14.6, 413621, nil, nil, nil, 3)
--local timerInfiniteFuryCD					= mod:NewCDNPTimer(19.8, 413622, nil, nil, nil, 2)
--local timerBlightSpewCD						= mod:NewCDNPTimer(13.3, 412806, nil, nil, nil, 3)
--local timerStoneboltCD						= mod:NewCDNPTimer(10.9, 411958, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
----Second half
--local timerRendingCleaveCD					= mod:NewCDNPTimer(8.4, 412505, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--10.5-13.3
--local timerCorrodingVolleyCD				= mod:NewCDNPTimer(18.2, 413607, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerTemporalStrikeCD					= mod:NewCDNPTimer(11.2, 412136, nil, nil, nil, 2)--11.2-18
--local timerTitanticBulwarkCD				= mod:NewCDNPTimer(25.4, 413024, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerAncientRadianceCD				= mod:NewCDNPTimer(9.7, 413023, nil, nil, nil, 2)--9.7-15
--local timerOrbofContemplationCD				= mod:NewCDNPTimer(13.3, 412129, nil, nil, nil, 3)
--local timerShroudingSandstormCD				= mod:NewCDNPTimer(23.1, 412215, nil, nil, nil, 2)--Updated Jan 23rd per hotfixes
--local timerBindingGraspCD					= mod:NewCDNPTimer(19.4, 412922, nil, nil, nil, 3)
--local timerDisplacedChronosequenceCD		= mod:NewCDNPTimer(16.1, 417481, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerInfiniteSchismCD					= mod:NewCDNPTimer(26.7, 419327, nil, nil, nil, 5)
--local timerDizzyingSandsCD					= mod:NewCDNPTimer(16.1, 412378, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerStatickyPunchCD					= mod:NewCDNPTimer(12.1, 412262, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerRocketBoltVolleyCD				= mod:NewCDNPTimer(19.5, 412233, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Subpar data
--local timerInfiniteBurnCD					= mod:NewCDNPTimer(13.3, 418200, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
----local timerElectroJuicedGigablastCD		= mod:NewCDNPTimer(26.7, 412200, nil, nil, nil, 5)--Insuffiicent Data, NYI
--local timerBombingRunCD						= mod:NewCDNPTimer(17, 412156, nil, nil, nil, 3)
--local timerTimeBeamCD						= mod:NewCDNPTimer(7.2, 413427, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerVolatileMortarCD					= mod:NewCDNPTimer(19.5, 407205, nil, nil, nil, 3)
--local timerDeployGoblinSappersCD			= mod:NewCDNPTimer(30.3, 407535, nil, nil, nil, 5)--Poor data
--local timerBronzeExhalationCD				= mod:NewCDNPTimer(19.8, 419351, nil, nil, nil, 3)
--local timerFishBoltVolleyCD					= mod:NewCDNPTimer(10.4, 411300, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

mod:AddGossipOption(true, "Action")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 GTFO

--[[
local function additionalIds(self, args)
	local spellId = args.spellId
	if spellId == 412200 then
		if self:AntiSpam(3, 6) then
			warnElectroJuicedGigablast:Show()
			warnElectroJuicedGigablast:Play("crowdcontrol")
		end
	elseif spellId == 413427 then
		timerTimeBeamCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTimebeam:Show(args.sourceName)
			warnTimebeam:Play("kickcast")
		end
	elseif spellId == 407205 then
		timerVolatileMortarCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnVolatileMortar:Show()
			warnVolatileMortar:Play("watchstep")
		end
	elseif spellId == 407535 then
		timerDeployGoblinSappersCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnDeployGoblinSappers:Show()
			warnDeployGoblinSappers:Play("crowdcontrol")
		end
	elseif spellId == 419351 then
		local cid = self:GetCIDFromGUID(args.sourceGUID)
		if cid == 208438 then--Shorter CD (Infinite Saboteur)
			timerBronzeExhalationCD:Start(17, args.sourceGUID)
		else
			timerBronzeExhalationCD:Start(nil, args.sourceGUID)--20.6
		end
		if self:AntiSpam(3, 2) then
			warnBronzeExhalation:Show()
			warnBronzeExhalation:Play("breathsoon")
		end
	elseif spellId == 413544 then
		timerBloomCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnBloom:Show()
		end
	elseif spellId == 415769 then
		timerChronoBurstCD:Start(nil, args.sourceGUID)
	elseif spellId == 415436 then
		timerTaintedSandsCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 415770 then
		timerInfiniteBoltVolleyCD:Start(nil, args.sourceGUID)
		if (warnInfiniteBoltVolleyInterrupt.option and self.Options[warnInfiniteBoltVolleyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnInfiniteBoltVolleyInterrupt:Show(args.sourceName)
			warnInfiniteBoltVolleyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnInfiniteBoltVolley:Show()
		end
	elseif spellId == 418200 then
		timerInfiniteBurnCD:Start(nil, args.sourceGUID)
		if (warnInfiniteBurnInterrupt.option and self.Options[warnInfiniteBurnInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnInfiniteBurnInterrupt:Show(args.sourceName)
			warnInfiniteBurnInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnInfiniteBurn:Show()
		end
	elseif spellId == 407891 then

		if (warnHealingWaveInterrupt.option and self.Options[warnHealingWaveInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHealingWaveInterrupt:Show(args.sourceName)
			warnHealingWaveInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnHealingWave:Show()
		end
	elseif spellId == 411300 then
		timerFishBoltVolleyCD:Start(nil, args.sourceGUID)
		if (warnFishBoltVolleyInterrupt.option and self.Options[warnFishBoltVolleyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFishBoltVolleyInterrupt:Show(args.sourceName)
			warnFishBoltVolleyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnFishBoltVolley:Show()
		end
	elseif spellId == 413487 then
		timerTripleStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnTripleStrike:Show()
		end
	elseif spellId == 415435 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnInfiniteBolt:Show(args.sourceName)
			warnInfiniteBolt:Play("kickcast")
		end
	elseif spellId == 415437 then
		timerEnervateCD:Start(nil, args.sourceGUID)
		if (warnEnervateInterrupt.option and self.Options[warnEnervateInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnEnervateInterrupt:Show(args.sourceName)
			warnEnervateInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnEnervateKick:Show()
		end
	elseif spellId == 413529 then
		timerUntwistCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnUntwist:Show()
			warnUntwist:Play("shockwave")
		end
	elseif spellId == 412215 then
		timerShroudingSandstormCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnShroudingSandstorm:Show()
			warnShroudingSandstorm:Play("chargemove")
		end
	elseif spellId == 413621 then
		timerTimelessCurseCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnTimelessCurse:Show()
			warnTimelessCurse:Play("watchstep")
		end
	elseif spellId == 412156 then
		timerBombingRunCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBombingRun:Show()
			warnBombingRun:Play("watchstep")
		end
	elseif spellId == 413622 then
		timerInfiniteFuryCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnInfiniteFury:Show()
			warnInfiniteFury:Play("aesoon")
		end
	elseif spellId == 412806 then
		timerBlightSpewCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBlightSpew:Show()
			warnBlightSpew:Play("watchstep")
		end
	elseif spellId == 411958 then
		timerStoneboltCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnStonebolt:Show(args.sourceName)
			warnStonebolt:Play("kickcast")
		end
	elseif spellId == 412505 then
		timerRendingCleaveCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnRendingCleave:Show()
		end
	elseif spellId == 400165 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnEpochBolt:Show(args.sourceName)
			warnEpochBolt:Play("kickcast")
		end
	elseif spellId == 413607 then
		timerCorrodingVolleyCD:Start(nil, args.sourceGUID)
		if (warnCorrodingVolleyInterrupt.option and self.Options[warnCorrodingVolleyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCorrodingVolleyInterrupt:Show(args.sourceName)
			warnCorrodingVolleyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnCorrodingVolley:Show()
		end
	elseif spellId == 412136 then
		timerTemporalStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnTemporalStrike:Show()
			warnTemporalStrike:Play("watchstep")
		end
	elseif spellId == 413024 then
		timerTitanticBulwarkCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnTitanicBulwark:Show()
		end
	elseif spellId == 413023 then
		timerAncientRadianceCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnAncientRadiance:Show()
			warnAncientRadiance:Play("aesoon")
		end
	elseif spellId == 412922 then
		timerBindingGraspCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBindingGrasp:Show(args.sourceName)
			warnBindingGrasp:Play("kickcast")
		end
	elseif spellId == 417481 then
		timerDisplacedChronosequenceCD:Start(nil, args.sourceGUID)
		if (warnDisplacedChronosequenceInterrupt.option and self.Options[warnDisplacedChronosequenceInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDisplacedChronosequenceInterrupt:Show(args.sourceName)
			warnDisplacedChronosequenceInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnDisplacedChronosequence:Show()
		end
	elseif spellId == 419327 then
		timerInfiniteSchismCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnInfiniteSchism:Show()
--			warnInfiniteSchism:Play("crowdcontrol")
		end
	elseif spellId == 412378 then
		timerDizzyingSandsCD:Start(nil, args.sourceGUID)
		if (warnDizzyingSandsInterrupt.option and self.Options[warnDizzyingSandsInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDizzyingSandsInterrupt:Show(args.sourceName)
			warnDizzyingSandsInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnDizzyingSands:Show()
		end
	elseif spellId == 412262 then
		timerStatickyPunchCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnStatickyPunch:Show()
		end
	elseif spellId == 412233 then
		timerRocketBoltVolleyCD:Start(nil, args.sourceGUID)
		if (warnRocketBoltVolleyInterrupt.option and self.Options[warnRocketBoltVolleyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRocketBoltVolleyInterrupt:Show(args.sourceName)
			warnRocketBoltVolleyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnRocketBoltVolley:Show()
		end
	else--Out of upvalues, goes over 60 below here
		additionalIds(self, args)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 411994 then
		timerChronomeltCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnChronomelt:Show(args.sourceName)
			warnChronomelt:Play("kickcast")
		end
	elseif spellId == 412012 then
--		timerHailofStoneCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnTemposlice:Show()
			warnTemposlice:Play("crowdcontrol")
		end
	elseif spellId == 418435 then
		timerOrbofContemplationCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnOrbofContemplation:Show()
			warnOrbofContemplation:Play("watchorb")
		end
		if args:IsPlayer() then
			yellOrbofContemplation:Yell()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 412063 and self:AntiSpam(3, 2) then
		warnTimerip:Show()
		warnTimerip:Play("watchstep")
	elseif spellId == 415554 and args:IsDestTypePlayer() then
		if args:IsPlayer() then
			yellChronoburst:Yell()
		end
		--Multi target, unknown target cap, but one dispel warning is still enough to get message across
		if self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
			warnChronoburst:Show(args.destName)
			warnChronoburst:Play("helpdispel")
		end
	elseif spellId == 415437 then
--		warnViciousAmbush:Show(args.destName)
		if (warnEnervateDispel.option and self.Options[warnEnervateDispel.option]) and self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
			warnEnervateDispel:Show(args.destName)
			warnEnervateDispel:Play("helpdispel")
		elseif args:IsPlayer() then
			warnEnervateYou:Show()
			warnEnervateYou:Play("targetyou")
			yellEnervate:Yell()
		else
			warnEnervate:Show(args.destName)
		end
	elseif spellId == 413547 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
		warnBloomDispel:Show(args.destName)
		warnBloomDispel:Play("helpdispel")
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	--First half mobs
	if cid == 205384 then--infinite-chronoweaver
		timerChronomeltCD:Stop(args.destGUID)
--	elseif cid == 205408 then--infinite-timeslicer
		--Temposlice
--	elseif cid == 205435 then--epoch-ripper
		--Timerip (too varaible)
	elseif cid == 206140 then--coalesced-time
		timerChronoBurstCD:Stop(args.destGUID)
		timerInfiniteBoltVolleyCD:Stop(args.destGUID)
	elseif cid == 206068 then--temporal-fusion
		timerTripleStrikeCD:Stop(args.destGUID)
	elseif cid == 206064 then--Coalesced Moment
		timerTaintedSandsCD:Stop(args.destGUID)
	elseif cid == 206066 then--Timestream Leech
		timerEnervateCD:Stop(args.destGUID)
	elseif cid == 199749 then--Timestream Anomaly
		timerBloomCD:Stop(args.destGUID)
		timerUntwistCD:Stop(args.destGUID)
	elseif cid == 206214 then--Infinite Infiltrator
		timerTimelessCurseCD:Stop(args.destGUID)
		timerInfiniteFuryCD:Stop(args.destGUID)
	elseif cid == 205804 then--Risen Dragon
		timerBlightSpewCD:Stop(args.destGUID)
	elseif cid == 205691 then--Iridikron's Creation
		timerStoneboltCD:Stop(args.destGUID)
	--Mobs below here are second half
	elseif cid == 205151 then--tyrs-vanguard
		timerRendingCleaveCD:Stop(args.destGUID)
	elseif cid == 201223 then--Infinite Twilight Magus
		timerCorrodingVolleyCD:Stop(args.destGUID)
	elseif cid == 201222 then--Valow, Timesworn Keeper
		timerTemporalStrikeCD:Stop(args.destGUID)
		timerTitanticBulwarkCD:Stop(args.destGUID)
	elseif cid == 413023 then--Lerai, Timesworn Maiden
		timerAncientRadianceCD:Stop(args.destGUID)
		timerOrbofContemplationCD:Stop(args.destGUID)
	elseif cid == 412922 then--Binding Grasp
		timerBindingGraspCD:Stop(args.destGUID)
		timerShroudingSandstormCD:Stop(args.destGUID)
	elseif cid == 207177 then--Infinite Watchkeeper
		timerTimelessCurseCD:Stop(args.destGUID)
		timerInfiniteFuryCD:Stop(args.destGUID)
	elseif cid == 199748 then--Timeline Marauder
		timerDisplacedChronosequenceCD:Stop(args.destGUID)
		timerInfiniteSchismCD:Stop(args.destGUID)
	elseif cid == 205337 then--Infinite Timebender
		timerDizzyingSandsCD:Stop(args.destGUID)
	elseif cid == 205727 then--Time-Lost Rocketeer
		timerStatickyPunchCD:Stop(args.destGUID)
		timerRocketBoltVolleyCD:Stop(args.destGUID)
	elseif cid == 205723 then--Time-Lost Aerobot
		timerBombingRunCD:Stop(args.destGUID)
	elseif cid == 206074 then--Pendule
		timerTimeBeamCD:Stop(args.destGUID)
	elseif cid == 203861 then--horde-destroyer
		timerVolatileMortarCD:Stop(args.destGUID)
		timerDeployGoblinSappersCD:Stop(args.destGUID)
	elseif cid == 208440 then--Infinite Slayer
		timerInfiniteFuryCD:Stop(args.destGUID)
		timerTimelessCurseCD:Stop(args.destGUID)--Not seen, but wowhead says it's there, so it's here
		timerBronzeExhalationCD:Stop(args.destGUID)
	elseif cid == 206230 then--Infinite Diversionist
		timerTimelessCurseCD:Stop(args.destGUID)
		timerBronzeExhalationCD:Stop(args.destGUID)
	elseif cid == 208438 then--Infinite Saboteur
		timerBronzeExhalationCD:Stop(args.destGUID)
	elseif cid == 205363 then--Time Lost Waveshaper
		timerFishBoltVolleyCD:Stop(args.destGUID)
	elseif cid == 208698 then--Infinite Riftmage
		timerInfiniteBurnCD:Stop(args.destGUID)
	end
end
--]]

function mod:GOSSIP_SHOW()
	local gossipOptionID = self:GetGossipID()
	if gossipOptionID then
		if self.Options.AutoGossipAction and gossipOptionID == 110513 then
			self:SelectGossip(gossipOptionID)
		end
	end
end
