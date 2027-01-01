local mod	= DBM:NewMod("UldamanLegacyofTyrTrash", "DBM-Party-Dragonflight", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	--mod:AddAuraSoundOption(269936, true, 269936, 1, 1, "fixateyou", 19, 0)
else
	mod:RegisterEvents(
		"SPELL_CAST_START 369811 382578 369674 369823 369675 369806 377732 369399 369335 369400 369365 369423 369411 381593 382696 377500 369409",
		"SPELL_CAST_SUCCESS 377738 369465 369328 377732 382696 369811",
		"SPELL_AURA_APPLIED 369365 369828 369823 369818 369400 369366 377500",
		"SPELL_AURA_APPLIED_DOSE 369828 377738 369419",
	--	"SPELL_AURA_REMOVED 339525",
		"UNIT_DIED"
	)

	--TODO, check target scanning of chain lightning
	--TODO, add throw rock even though it's spammy? maybe off by default?
	--TODO, dispel warning for https://www.wowhead.com/spell=377510/stolen-time ?
	--[[
	(ability.id = 369811 or ability.id = 382578 or ability.id = 369674 or ability.id = 369823 or ability.id = 369675 or ability.id = 369806 or ability.id = 377732 or ability.id = 369399 or ability.id = 369335 or ability.id = 369400 or ability.id = 369365 or ability.id = 369423 or ability.id = 369411 or ability.id = 381593 or ability.id = 382696 or ability.id = 377500) and type = "begincast"
	 or (ability.id = 377738 or ability.id = 369465 or ability.id = 369328) and type = "cast"
	--]]
	--Regular Warnings
	local warnBlessingofTyr						= mod:Warning({type = "cast", spellId = 382578, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce382578cast"})
	local warnChainLightning					= mod:Warning({type = "cast", spellId = 369675, color = 2, legacyOption = "announce369675cast"})
	local warnChomp								= mod:Warning({type = "stack", spellId = 369828, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce369828stack"})
	local warnAncientPower						= mod:Warning({type = "stack", spellId = 377738, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce377738stack"})
	local warnVenomousFangs						= mod:Warning({type = "stack", spellId = 369419, color = 1, optionDefault = "Tank|Healer|RemovePoison", legacyOption = "announce369419stack"})
	local warnRecklessRage						= mod:Warning({type = "cast", spellId = 369806, color = 2, optionDefault = "Tank|Healer|RemoveEnrage", legacyOption = "announce369806cast"})
	local warnCleave							= mod:Warning({type = "cast", spellId = 369409, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce369409cast"})
	local warnJaggedBite						= mod:Warning({type = "cast", spellId = 377732, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce377732cast"})
	local warnHailofStone						= mod:Warning({type = "cast", spellId = 369465, color = 3, voiceVersion = 3, legacyOption = "announce369465cast"})
	local warnEarthenWard						= mod:Warning({type = "cast", spellId = 369400, color = 2, legacyOption = "announce369400cast"})
	local warnPounce							= mod:Warning({type = "cast", spellId = 369423, color = 2, legacyOption = "announce369423cast"})
	local warnSonicBurst						= mod:Warning({type = "cast", spellId = 369411, color = 3, legacyOption = "announce369411cast"})
	local warnThunderousClap					= mod:Warning({type = "cast", spellId = 381593, color = 2, legacyOption = "announce381593cast"})
	local warnBulwarkSlam						= mod:Warning({type = "cast", spellId = 382696, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce382696cast"})
	local warnHasten							= mod:Warning({type = "cast", spellId = 377500, color = 2, legacyOption = "announce377500cast"})

	--Special Warnings
	local warnBrutalSlam					= mod:Warning({type = "run", spellId = 369811, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn369811run"})
	local warnFissuringSlam					= mod:Warning({type = "dodge", spellId = 369335, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn369335dodge"})
	local warnEarthquake					= mod:Warning({type = "spell", spellId = 369328, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn369328spell"})
	--local warnChainLitYou					= mod:Warning({type = "moveaway", spellId = 369675, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn369675moveaway"})
	local yellTrappedInStone					= mod:NewYell(369366)
	local warnCurseofStone					= mod:Warning({type = "dispel", spellId = 369365, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn369365dispel"})
	local warnTrappedinStone				= mod:Warning({type = "dispel", spellId = 369366, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn369366dispel"})
	local warnDiseasedbite					= mod:Warning({type = "dispel", spellId = 369818, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn369818dispel"})
	local warnSpikedCarapaceDispel			= mod:Warning({type = "dispel", spellId = 369823, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn369823dispel"})
	local warnEarthenWardDispel					= mod:Warning({type = "dispel", spellId = 369400, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn369400dispel"})
	local warnHastenDispel					= mod:Warning({type = "dispel", spellId = 377500, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn377500dispel"})
	local warnChainLightningInterrupt				= mod:Warning({type = "interrupt", spellId = 369675, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369675interrupt"})
	local warnStoneSpike					= mod:Warning({type = "interrupt", spellId = 369674, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369674interrupt"})
	local warnSpikedCarapace				= mod:Warning({type = "interrupt", spellId = 369823, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369823interrupt"})
	local warnStoneBolt						= mod:Warning({type = "interrupt", spellId = 369399, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369399interrupt"})
	local warnCurseofStoneKick				= mod:Warning({type = "interrupt", spellId = 369365, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369365interrupt"})
	local warnSonicBurstInterrupt					= mod:Warning({type = "interrupt", spellId = 369411, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369411interrupt"})
	local warnHastenInterrupt						= mod:Warning({type = "interrupt", spellId = 377500, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn377500interrupt"})

	local timerBrutalSlamCD						= mod:NewCDNPTimer(20.1, 369811, nil, nil, nil, 3)
	local timerSpikedCarapaceCD					= mod:NewCDNPTimer(18.2, 369823, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerStoneSpikeCD						= mod:NewCDNPTimer(6, 369674, nil, false, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Short CD, may interfere with Chain LIghting CD timer, opt in
	local timerChainLightningCD					= mod:NewCDNPTimer(25.5, 369675, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerJaggedBiteCD						= mod:NewCDNPTimer(11.8, 377732, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerAncientPowerCD					= mod:NewCDNPTimer(6, 377738, nil, nil, nil, 5)
	local timerHailofStoneCD					= mod:NewCDNPTimer(21.8, 369465, nil, nil, nil, 5)
	local timerStoneBoltCD						= mod:NewCDNPTimer(7.2, 369399, nil, false, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--7-11, off by default to giev prio to Hail of stone
	local timerEarthquakeCD						= mod:NewCDNPTimer(25.4, 369328, nil, nil, nil, 2)
	local timerFissuringSlamCD					= mod:NewCDNPTimer(9.7, 369335, nil, nil, nil, 2)--9.7-15
	local timerCleaveCD							= mod:NewCDNPTimer(15, 369409, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerPounceCD							= mod:NewCDNPTimer(15, 369423, nil, nil, nil, 3)
	local timerThunderousClapCD					= mod:NewCDNPTimer(19, 381593, nil, nil, nil, 2)
	local timerBulwarkSlamCD					= mod:NewCDNPTimer(10.6, 382696, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerHastenCD							= mod:NewCDNPTimer(23, 377500, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	--local playerName = UnitName("player")

	--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 off dodge (can't be interrupted/CCed and too spammy to be special warning)

	--[[
	function mod:LitTarget(targetname)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnChainLitYou:Show()
			warnChainLitYou:Play("runout")
			yellChainLit:Yell()
		end
	end
	--]]

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if not self:IsValidWarning(args.sourceGUID) then return end
		if spellId == 369811 then
			if self:AntiSpam(3, 1) then
				warnBrutalSlam:Show()
				warnBrutalSlam:Play("justrun")
			end
		elseif spellId == 381593 then
			timerThunderousClapCD:Start(nil, args.sourceGUID)
			if self:AntiSpam(3, 8) then
				warnThunderousClap:Show()
			end
		elseif spellId == 382578 and self:AntiSpam(3, 5) then
			warnBlessingofTyr:Show()
		elseif spellId == 369674 then
			timerStoneSpikeCD:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnStoneSpike:Show(args.sourceName)
				warnStoneSpike:Play("kickcast")
			end
		elseif spellId == 369399 then
			timerStoneBoltCD:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnStoneBolt:Show(args.sourceName)
				warnStoneBolt:Play("kickcast")
			end
		elseif spellId == 369823 then
			timerSpikedCarapaceCD:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnSpikedCarapace:Show(args.sourceName)
				warnSpikedCarapace:Play("kickcast")
			end
		elseif spellId == 369675 and args:GetSrcCreatureID() == 184022 then--184022 is trash version of mob (186658 is boss version)FUCK
	--		self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "LitTarget", 0.1, 8, true)
			timerChainLightningCD:Start(nil, args.sourceGUID)
			if (warnChainLightningInterrupt.option and self.Options[warnChainLightningInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnChainLightningInterrupt:Show(args.sourceName)
				warnChainLightningInterrupt:Play("kickcast")
			elseif self:AntiSpam(3, 7) then
				warnChainLightning:Show()
			end
		elseif spellId == 369806 and self:AntiSpam(3, 5) then
			warnRecklessRage:Show()
		elseif spellId == 377732 then
			if self:AntiSpam(3, 5) then
				warnJaggedBite:Show()
			end
		elseif spellId == 369409 then
			timerCleaveCD:Start(nil, args.sourceGUID)
			if self:AntiSpam(3, 5) then
				warnCleave:Show()
			end
		elseif spellId == 369335 then
			if timerEarthquakeCD:GetRemaining(args.sourceGUID) < 10 then
				timerFissuringSlamCD:Start(15.7, args.sourceGUID)
			else
				timerFissuringSlamCD:Start(9.7, args.sourceGUID)
			end
			if self:AntiSpam(3, 2) then
				warnFissuringSlam:Show()
				warnFissuringSlam:Play("watchstep")
			end
		elseif spellId == 369400 and self:AntiSpam(3, 6) then
			warnEarthenWard:Show()
		elseif spellId == 369365 then
			if (warnCurseofStoneKick.option and self.Options[warnCurseofStoneKick.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnCurseofStoneKick:Show(args.sourceName)
				warnCurseofStoneKick:Play("kickcast")
	--		elseif self:AntiSpam(3, 7) then
	--			warnChainLightning:Show()
			end
		elseif spellId == 369423 then
			timerPounceCD:Start(nil, args.sourceGUID)
			if self:AntiSpam(3, 6) then
				warnPounce:Show()
			end
		elseif spellId == 369411 then
			if (warnSonicBurstInterrupt.option and self.Options[warnSonicBurstInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnSonicBurstInterrupt:Show(args.sourceName)
				warnSonicBurstInterrupt:Play("kickcast")
			elseif self:AntiSpam(3, 7) then
				warnSonicBurst:Show()
			end
		elseif spellId == 382696 then
			if self:AntiSpam(3, 5) then
				warnBulwarkSlam:Show()
			end
		elseif spellId == 377500 then
			timerHastenCD:Start(nil, args.sourceGUID)
			if (warnHastenInterrupt.option and self.Options[warnHastenInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHastenInterrupt:Show(args.sourceName)
				warnHastenInterrupt:Play("kickcast")
			elseif self:AntiSpam(3, 7) then
				warnHasten:Show()
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if not self:IsValidWarning(args.sourceGUID) then return end
		if spellId == 377738 then
			timerAncientPowerCD:Start(nil, args.sourceGUID)
		elseif spellId == 369465 then
			timerHailofStoneCD:Start(nil, args.sourceGUID)
			if self:AntiSpam(3, 6) then
				warnHailofStone:Show()
				warnHailofStone:Play("crowdcontrol")
			end
		elseif spellId == 369328 then
			timerEarthquakeCD:Start(nil, args.sourceGUID)
			if self:AntiSpam(3, 4) then
				warnEarthquake:Show()
				warnEarthquake:Play("aesoon")
			end
		elseif spellId == 377732 then
			timerJaggedBiteCD:Start(nil, args.sourceGUID)
		elseif spellId == 382696 then
			timerBulwarkSlamCD:Start(nil, args.sourceGUID)
		elseif spellId == 369811 then
			timerBrutalSlamCD:Start(18.1, args.sourceGUID)--20.1 - 2
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 369365 and args:IsDestTypePlayer() and self:CheckDispelFilter("curse") and self:AntiSpam(3, 3) then
			warnCurseofStone:Show(args.destName)
			warnCurseofStone:Play("helpdispel")
		elseif spellId == 369828 then
			local amount = args.amount or 1
			if self:AntiSpam(3, 5) then
				warnChomp:Show(args.destName, amount)
			end
		elseif spellId == 377738 then
			local amount = args.amount or 1
			if amount >= 3 and self:AntiSpam(3, 5) then
				warnAncientPower:Show(args.destName, amount)
			end
		elseif spellId == 369823 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
			warnSpikedCarapaceDispel:Show(args.destName)
			warnSpikedCarapaceDispel:Play("helpdispel")
		elseif spellId == 369818 and self:CheckDispelFilter("disease") and args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
			warnDiseasedbite:Show(args.destName)
			warnDiseasedbite:Play("helpdispel")
		elseif spellId == 369400 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
			warnEarthenWardDispel:Show(args.destName)
			warnEarthenWardDispel:Play("helpdispel")
		elseif spellId == 369366 then
			if self:CheckDispelFilter("curse") and self:AntiSpam(3, 3) then
				warnTrappedinStone:Show(args.destName)
				warnTrappedinStone:Play("helpdispel")
			end
			if args:IsPlayer() then
				yellTrappedInStone:Yell()
			end
		elseif spellId == 369419 then
			local amount = args.amount or 1
			if amount >= 3 and self:AntiSpam(3, 5) then
				warnVenomousFangs:Show(args.destName, amount)
			end
		elseif spellId == 377500 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
			warnHastenDispel:Show(args.destName)
			warnHastenDispel:Play("helpdispel")
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	--[[
	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 339525 and args:IsPlayer() then

		end
	end
	--]]

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 184022 then--Stonevault Geomancer (Trash Version)
			timerChainLightningCD:Stop(args.destGUID)
			timerStoneSpikeCD:Stop(args.destGUID)
		elseif cid == 184130 then--Earthen Custodian
			timerCleaveCD:Stop(args.destGUID)
		elseif cid == 184319 then--Refti Custodian
			timerAncientPowerCD:Stop(args.destGUID)
			timerJaggedBiteCD:Stop(args.destGUID)
		elseif cid == 184303 then--Skittering Crawler
			timerPounceCD:Stop(args.destGUID)
		elseif cid == 184131 then--Earthen Guardian
			timerBulwarkSlamCD:Stop(args.destGUID)
		elseif cid == 184020 then--Hulking Berserker
			timerBrutalSlamCD:Stop(args.destGUID)
		elseif cid == 184023 then--Vicious Basilisk
			timerSpikedCarapaceCD:Stop(args.destGUID)
		elseif cid == 186420 then--Earthen Weaver
			timerHailofStoneCD:Stop(args.destGUID)
			timerStoneBoltCD:Stop(args.destGUID)
		elseif cid == 184107 then--Runic Protector
			timerEarthquakeCD:Stop(args.destGUID)
			timerFissuringSlamCD:Stop(args.destGUID)
		elseif cid == 184300 then--Ebonstone Golem
			timerThunderousClapCD:Stop(args.destGUID)
		elseif cid == 184335 then--Infinite Agent
			timerHastenCD:Stop(args.destGUID)
		end
	end
end
