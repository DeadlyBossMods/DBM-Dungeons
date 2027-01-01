local mod	= DBM:NewMod("TheAzurevaultTrash", "DBM-Party-Dragonflight", 6)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
--mod:SetModelID(47785)
mod:SetZone(2515)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
--	"SPELL_CAST_START 391136 370764 386526 387564 377105 370766 386546 387067 377488 396991 389804 374885 375652",
--	"SPELL_CAST_SUCCESS 374885 371358 375652 375596 391136",
--	"SPELL_AURA_APPLIED 371007 395492 375596 374778",
--	"SPELL_AURA_APPLIED_DOSE 339528",
--	"SPELL_AURA_REMOVED 339525",
--	"UNIT_DIED",
	"GOSSIP_SHOW"
)

--TODO, I don't think shoulder slam target scan worked, maybe try again though.
--TODO, add erratic growth interrupt?
--[[
(ability.id = 391136 or ability.id = 370764 or ability.id = 386526 or ability.id = 387564 or ability.id = 377105 or ability.id = 370766 or ability.id = 386546 or ability.id = 387067 or ability.id = 377488 or ability.id = 396991 or ability.id = 389804) and type = "begincast"
 or (ability.id = 374885 or ability.id = 371358 or ability.id = 375652 or ability.id = 375596 or ability.id = 391136) and type = "cast"
--]]
--local warnNullStomp							= mod:Warning({type = "cast", spellId = 386526, color = 1, legacyOption = "announce386526cast"})
--local warnShoulderSlam						= mod:Warning({type = "cast", spellId = 391136, color = 1, legacyOption = "announce391136cast"})
--local warnPiercingShards					= mod:Warning({type = "cast", spellId = 370764, color = 3, legacyOption = "announce370764cast"})
--local warnIceCutter							= mod:Warning({type = "cast", spellId = 377105, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce377105cast"})
--local warnIcyBindings						= mod:Warning({type = "cast", spellId = 377488, color = 2, legacyOption = "announce377488cast"})
--local warnWakingBane						= mod:Warning({type = "cast", spellId = 386546, color = 2, legacyOption = "announce386546cast"})
--local warnBestialRoar						= mod:Warning({type = "cast", spellId = 396991, color = 2, legacyOption = "announce396991cast"})
--local warnSplinteringShards					= mod:Warning({type = "target", spellId = 371007, color = 1, legacyOption = "announce371007target"})
--local warScornfulHaste						= mod:Warning({type = "target", spellId = 395492, color = 1, noFilter = true, legacyOption = "announce395492target"})
--local warnErraticGrowth						= mod:Warning({type = "target", spellId = 375596, color = 1, noFilter = true, legacyOption = "announce375596target"})
--
--local warnUnstablePower					= mod:Warning({type = "dodge", spellId = 374885, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn374885dodge"})
--local warnForbiddenKnowledge			= mod:Warning({type = "dodge", spellId = 371358, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn371358dodge"})
--local warnNullStompDodge						= mod:Warning({type = "dodge", spellId = 386526, color = 2, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, legacyOption = "SpecWarn386526dodge2"})
--local warnShoulderSlamDodge					= mod:Warning({type = "dodge", spellId = 391136, color = 2, special = true, optionDefault = false, voiceVersion = 2, legacyOption = "SpecWarn391136dodge"})
--local warnCrystallineRupture			= mod:Warning({type = "dodge", spellId = 370766, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn370766dodge"})
--local warnWildEruption					= mod:Warning({type = "dodge", spellId = 375652, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn375652dodge"})
--local warnArcaneBash					= mod:Warning({type = "dodge", spellId = 387067, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn387067dodge"})
--local warnSplinteringShardsMoveAway				= mod:Warning({type = "moveaway", spellId = 371007, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn371007moveaway"})
--local yellSplinteringShards					= mod:NewYell(371007)
--local yellErraticGrowth						= mod:NewYell(375596)
--local warnIcyBindingsInterrupt					= mod:Warning({type = "interrupt", spellId = 377488, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn377488interrupt"})
--local warnMysticVapors					= mod:Warning({type = "interrupt", spellId = 387564, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn387564interrupt"})
--local warnWakingBaneInterrupt					= mod:Warning({type = "interrupt", spellId = 386546, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn386546interrupt"})
--local warnHeavyTome						= mod:Warning({type = "interrupt", spellId = 389804, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn389804interrupt"})
--local warnBrilliantScales				= mod:Warning({type = "dispel", spellId = 374778, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn374778dispel"})
--
--local timerIcyBindingsCD					= mod:NewCDNPTimer(14, 377488, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--16.6 now?
--local timerWakingBaneCD						= mod:NewCDNPTimer(18.2, 386546, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerMysticVaporsCD					= mod:NewCDNPTimer(23.1, 387564, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerHeavyTomeCD						= mod:NewCDNPTimer(14.6, 389804, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerErraticGrowthCD					= mod:NewCDNPTimer(21.5, 375596, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
--local timerShoulderSlamCD					= mod:NewCDNPTimer(12.1, 391136, nil, nil, nil, 3)
--local timerArcaneBashCD						= mod:NewCDNPTimer(18.2, 387067, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerNullStompCD						= mod:NewCDNPTimer(8.1, 386526, nil, nil, nil, 3)
--local timerPiercingShardsCD					= mod:NewCDNPTimer(15.4, 370764, nil, nil, 2, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerBestialRoarCD					= mod:NewCDNPTimer(17, 396991, nil, nil, nil, 2)
--local timerUnstablePowerCD					= mod:NewCDNPTimer(7.3, 374885, nil, nil, nil, 3)
--local timerWildEruptionCD					= mod:NewCDNPTimer(12.1, 375652, nil, nil, nil, 3)

mod:AddGossipOption(true, "Action")

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc

--[[
function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 391136 then
		if self:AntiSpam(3, 2) then
			if (warnShoulderSlamDodge.option and self.Options[warnShoulderSlamDodge.option]) then
				warnShoulderSlamDodge:Show()
				warnShoulderSlamDodge:Play("watchstep")
			else
				warnShoulderSlam:Show()
			end
		end
	elseif spellId == 370764 then
		timerPiercingShardsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(5, 4) then
			warnPiercingShards:Show()
		end
	elseif spellId == 396991 then
		timerBestialRoarCD:Start(nil, args.sourceGUID)
		if  self:AntiSpam(4, 3) then
			warnBestialRoar:Show()
		end
	elseif spellId == 377105 and self:AntiSpam(3, 4) then
		warnIceCutter:Show()
	elseif spellId == 386526 then
		timerNullStompCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			if warnNullStompDodge.option and self.Options[warnNullStompDodge.option] then
				warnNullStompDodge:Show()
				warnNullStompDodge:Play("watchstep")
			else
				warnNullStomp:Show()
			end
		end
	elseif spellId == 370766 and self:AntiSpam(3, 2) then
		warnCrystallineRupture:Show()
		warnCrystallineRupture:Play("watchstep")
	elseif spellId == 387564 then
		timerMysticVaporsCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMysticVapors:Show(args.sourceName)
			warnMysticVapors:Play("kickcast")
		end
	elseif spellId == 389804 then
		timerHeavyTomeCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHeavyTome:Show(args.sourceName)
			warnHeavyTome:Play("kickcast")
		end
	elseif spellId == 386546 then
		timerWakingBaneCD:Start(nil, args.sourceGUID)
		if (warnWakingBaneInterrupt.option and self.Options[warnWakingBaneInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnWakingBaneInterrupt:Show(args.sourceName)
			warnWakingBaneInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 5) then
			warnWakingBane:Show()
		end
	elseif spellId == 377488 then
		timerIcyBindingsCD:Start(20, args.sourceGUID)
		if (warnIcyBindingsInterrupt.option and self.Options[warnIcyBindingsInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnIcyBindingsInterrupt:Show(args.sourceName)
			warnIcyBindingsInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 5) then
			warnIcyBindings:Show()
		end
	elseif spellId == 387067 then
		timerArcaneBashCD:Start(18.2, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnArcaneBash:Show()
			warnArcaneBash:Play("shockwave")
		end
	elseif spellId == 374885 then
		timerUnstablePowerCD:Start(nil, args.sourceGUID)
	elseif spellId == 375652 then
		timerWildEruptionCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 374885 and self:AntiSpam(3, 2) then
		warnUnstablePower:Show()
		warnUnstablePower:Play("watchstep")
	elseif spellId == 371358 and self:AntiSpam(3, 2) then
		warnForbiddenKnowledge:Show()
		warnForbiddenKnowledge:Play("watchstep")
	elseif spellId == 375652 and self:AntiSpam(3, 2) then
		warnWildEruption:Show()
		warnWildEruption:Play("watchstep")
	elseif spellId == 375596 then
		timerErraticGrowthCD:Start(21.5, args.sourceGUID)
	elseif spellId == 391136 then
		timerShoulderSlamCD:Start(8.9, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 371007 then
		warnSplinteringShards:CombinedShow(0.5, args.destName)
		if args:IsPlayer() then
			warnSplinteringShardsMoveAway:Show()
			warnSplinteringShardsMoveAway:Play("runout")
			yellSplinteringShards:Yell()
		end
	elseif spellId == 395492 then
		warScornfulHaste:CombinedShow(0.3, args.destName)
	elseif spellId == 375596 then
		warnErraticGrowth:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			yellErraticGrowth:Yell()
		end
	elseif spellId == 374778 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
		warnBrilliantScales:Show(args.destName)
		warnBrilliantScales:Play("helpdispel")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
--]]

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 339525 and args:IsPlayer() then

	end
end
--]]

--[[
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 186740 then--Arcane Construct
		timerArcaneBashCD:Stop(args.destGUID)
	elseif cid == 187240 then--Drakonid Breaker
		timerShoulderSlamCD:Stop(args.destGUID)
		timerBestialRoarCD:Stop(args.destGUID)
	elseif cid == 186741 then--Drakonid Breaker
		timerWakingBaneCD:Stop(args.destGUID)
	elseif cid == 196115 or cid == 191164 then--Arcane Tender (one by entrance is diff id than ones before boss)
		timerErraticGrowthCD:Stop(args.destGUID)
		timerWildEruptionCD:Stop(args.destGUID)
	elseif cid == 187155 then--Rune Seal Keeper
		timerIcyBindingsCD:Stop(args.destGUID)
	elseif cid == 196102 then--Conjured Lasher
		timerMysticVaporsCD:Stop(args.destGUID)
	elseif cid == 187154 then--Unstable Curator
		timerHeavyTomeCD:Stop(args.destGUID)
	elseif cid == 187246 then--The frogs (too lazy to look up mob name)
		timerNullStompCD:Stop(args.destGUID)
	elseif cid == 196116 then--Another mob name I didn't look up
		timerPiercingShardsCD:Stop(args.destGUID)
	elseif cid == 189555 then--Yet another i didn't look up
		timerUnstablePowerCD:Stop(args.destGUID)
	end
end
--]]

--[[
56056 Book 1
56057 book 1 return
56247 book 2
56379 book 2 return
56248 book 3
56378 book 3 return
56250 book 4
107756 book 4 return
56251 book 5
? Book 5 return
--]]
function mod:GOSSIP_SHOW()
	local gossipOptionID = self:GetGossipID()
	if gossipOptionID then
		if self.Options.AutoGossipAction and (gossipOptionID == 56056 or gossipOptionID == 56057 or gossipOptionID == 56247 or gossipOptionID == 56379 or gossipOptionID == 56248 or gossipOptionID == 56378 or gossipOptionID == 56250 or gossipOptionID == 107756 or gossipOptionID == 56251) then -- Books
			self:SelectGossip(gossipOptionID)
		end
	end
end
