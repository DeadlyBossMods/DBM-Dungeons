local mod	= DBM:NewMod("CinderbrewMeaderyTrash", "DBM-Party-WarWithin", 7)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
--mod:SetModelID(47785)
mod:SetZone(2661)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true
mod:SetZone(2661)
--mod:RegisterZoneCombat(2661)

mod:RegisterEvents(
--	"SPELL_CAST_START 434706 437721 434756 434998 448619 441627 442589 439467 463218 463206 441242 441410 443487 441351 441119 442995 440687",
--	"SPELL_CAST_SUCCESS 437721 441627 441214 441434 434998 434756 434706 437956 434773 441242 441410 441351 441119 440687 440876",
--	"SPELL_INTERRUPT",
--	"SPELL_AURA_APPLIED 437956 441627 441214",
--	"SPELL_AURA_APPLIED_DOSE",
--	"SPELL_AURA_REMOVED",
--	"UNIT_DIED",
	"GOSSIP_SHOW"
)

--TODO, see if you can target scan downward trend
--TODO, add Blazing Blelch Frontal?
--TODO, add https://www.wowhead.com/spell=441408/thirsty ?
--TODO, add stack counter for https://www.wowhead.com/ptr-2/spell=441397/bee-venom ?
--[[
(ability.id = 440687) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 440687
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 220141) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 220141)
 --]]
--local warnCinderBrewToss					= mod:Warning({type = "target", spellId = 434706, color = 2, legacyOption = "announce434706target"})
--local warnThrowChair						= mod:Warning({type = "target", spellId = 434756, color = 1, noFilter = true, legacyOption = "announce434756target"})
--local warnRejuvenatingHoney					= mod:Warning({type = "cast", spellId = 441627, color = 2, legacyOption = "announce441627cast"})--High Prio Interrupt
--local warnFinalString						= mod:Warning({type = "cast", spellId = 443487, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce443487cast"})--Cast at 20% health, so no timers
--local warnSwarmingSurprise					= mod:Warning({type = "cast", spellId = 442995, color = 2, legacyOption = "announce442995cast"})
--local warnShreddingStink					= mod:Warning({type = "target", spellId = 441410, color = 1, optionDefault = false, noFilter = true, legacyOption = "announce441410target"})--Might be spammy, off by default
--
--local warnVolatileKeg					= mod:Warning({type = "spell", spellId = 463218, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn463218spell"})
--local warnTenderize						= mod:Warning({type = "spell", spellId = 463206, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn463206spell"})
--local warnEruptingInferno				= mod:Warning({type = "moveaway", spellId = 437956, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn437956moveaway"})
--local yellEruptingInferno					= mod:NewShortYell(437956)
--local warnEruptingInfernoDispel			= mod:Warning({type = "dispel", spellId = 437956, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn437956dispel"})
--local warnCinderbrewToss				= mod:Warning({type = "moveaway", spellId = 434706, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn434706moveaway"})
--local yellCinderbrewToss					= mod:NewShortYell(434706)
--local warnFailedBatch					= mod:Warning({type = "switch", spellId = 441434, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, legacyOption = "SpecWarn441434switch"})
--local warnBoilingFlames					= mod:Warning({type = "interrupt", spellId = 437721, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn437721interrupt"})
--local warnHighSteaks					= mod:Warning({type = "dodge", spellId = 434998, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn434998dodge"})
--local warnRecklessDelivery				= mod:Warning({type = "dodge", spellId = 448619, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn448619dodge"})
--local yellRecklessDelivery					= mod:NewShortYell(448619)
--local warnBeesWax						= mod:Warning({type = "dodge", spellId = 442589, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn442589dodge"})
--local warnDownwardtrend					= mod:Warning({type = "dodge", spellId = 439467, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn439467dodge"})
--local warnRainOfHoney					= mod:Warning({type = "dodge", spellId = 440876, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn440876dodge"})
--local warnBeezooka						= mod:Warning({type = "you", spellId = 441119, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn441119you"})
--local yellBeezooka							= mod:NewShortYell(441119)
--local warnRejuvenatingHoneyInterrupt				= mod:Warning({type = "interrupt", spellId = 441627, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn441627interrupt"})--High Prio Interrupt
--local warnFreeSamples					= mod:Warning({type = "interrupt", spellId = 441242, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn441242interrupt"})
--local warnBeastialWrath					= mod:Warning({type = "interrupt", spellId = 441351, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn441351interrupt"})
--local warnHoneyVolley					= mod:Warning({type = "interrupt", spellId = 440687, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn440687interrupt"})
--local warnRejuvenatingHoneyDispel		= mod:Warning({type = "dispel", spellId = 441627, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn441627dispel"})
--local warnSpillDrink					= mod:Warning({type = "dispel", spellId = 441214, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, legacyOption = "SpecWarn441214dispel"})
--
----All timers need rechecking, but can't use public WCL to fix this since all logs short
--local timerEruptingInfernoCD				= mod:NewCDNPTimer(17.1, 437956, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--S2 updated
--local timerBoilingFlamesCD					= mod:NewCDPNPTimer(22.7, 437721, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--S2 updated
--local timerCinderbrewTossCD					= mod:NewCDNPTimer(11.8, 434706, nil, nil, nil, 3)--S2 updated
--local timerThrowChairCD						= mod:NewCDNPTimer(15.8, 434756, nil, nil, nil, 3)--S2 Updated
--local timerHighSteaksCD						= mod:NewCDNPTimer(20.3, 434998, nil, nil, nil, 3)--S2 Updated
--local timerRecklessDeliveryCD				= mod:NewCDPNPTimer(30.3, 448619, nil, nil, nil, 3)--S2 Updated
--local timerFailedBatchCD					= mod:NewCDNPTimer(22.2, 441434, nil, nil, nil, 5)--22.6-25.6 --S2 Updated
--local timerSpillDrinkCD						= mod:NewCDNPTimer(20, 441214, nil, nil, nil, 5)--S2 confirmed
--local timerBeesWaxCD						= mod:NewCDNPTimer(25.1, 442589, nil, nil, nil, 3)--S2 confirmed
--local timerDownwardTrendCD					= mod:NewCDNPTimer(12.1, 439467, nil, nil, nil, 3)--S2 confirmed
--local timerRejuvenatingHoneyCD				= mod:NewCDPNPTimer(24.2, 441627, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--S2 Updated
--local timerMeanMugCD						= mod:NewCDNPTimer(15.8, 434773, nil, nil, nil, 5)--S2 Updated
--local timerVolatileKegCD					= mod:NewCDNPTimer(24.1, 463218, nil, nil, nil, 2)--S2 Updated
--local timerTenderizeCD						= mod:NewCDNPTimer(18.2, 463206, nil, nil, nil, 2)--S2 Updated
--local timerFreeSamplesCD					= mod:NewCDNPTimer(16.6, 441242, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--S2 Updated
--local timerShreddingStingCD					= mod:NewCDNPTimer(12.1, 441410, nil, nil, nil, 3)--S2 Updated
--local timerBeastialWrathCD					= mod:NewCDNPTimer(18.4, 441351, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--S2 Updated (good 4 sec of variance)
--local timerBeezookaCD						= mod:NewCDNPTimer(18.2, 441119, nil, nil, nil, 3)--S2 Updated
--local timerSwarmingSurpriseCD				= mod:NewCDNPTimer(23.1, 442995, nil, nil, nil, 2)--S2 Updated
--local timerHoneyVolleyCD					= mod:NewCDNPTimer(24.1, 440687, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--S2 Updated
--local timerRainofHoneyCD					= mod:NewCDNPTimer(16.6, 440876, nil, nil, nil, 3)--S2 Updated

mod:AddGossipOption(true, "Buff")

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

--[[
function mod:CinderbrewTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		if self:AntiSpam(4, 5) then
			warnCinderbrewToss:Show()
			warnCinderbrewToss:Play("range5")
			yellCinderbrewToss:Yell()
		end
	else
		warnCinderBrewToss:Show(targetname)
	end
end

function mod:ThrowChair(targetname)
	if not targetname then return end
	--if targetname == UnitName("player") then
	--	if self:AntiSpam(4, 5) then
	--		warnCinderbrewToss:Show()
	--		warnCinderbrewToss:Play("range5")
	--		yellCinderbrewToss:Yell()
	--	end
	--else
		warnThrowChair:Show(targetname)
	--end
end

function mod:DeliveryTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		if self:AntiSpam(4, 5) then
			yellRecklessDelivery:Yell()
		end
	end
end

function mod:ShreddingTarget(targetname)
	if not targetname then return end
	warnShreddingStink:Show(targetname)
end

function mod:BeezookaTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnBeezooka:Show()
		warnBeezooka:Play("lineyou")
		yellBeezooka:Yell()
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 434706 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "CinderbrewTarget", 0.1, 6)
		timerCinderbrewTossCD:Start(nil, args.sourceGUID)
	elseif spellId == 434756 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "ThrowChair", 0.1, 6)
	elseif spellId == 437721 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBoilingFlames:Show(args.sourceName)
			warnBoilingFlames:Play("kickcast")
		end
	elseif spellId == 441242 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFreeSamples:Show(args.sourceName)
		warnFreeSamples:Play("kickcast")
	elseif spellId == 441627 then
		if (warnRejuvenatingHoneyInterrupt.option and self.Options[warnRejuvenatingHoneyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRejuvenatingHoneyInterrupt:Show(args.sourceName)
			warnRejuvenatingHoneyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnRejuvenatingHoney:Show()
		end
	elseif spellId == 434998 then
		if self:AntiSpam(3, 2) then
			warnHighSteaks:Show()
			warnHighSteaks:Play("watchstep")
		end
	elseif spellId == 448619 then
		timerRecklessDeliveryCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRecklessDelivery:Show()
			warnRecklessDelivery:Play("chargemove")
		end
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "DeliveryTarget", 0.1, 6)
	elseif spellId == 442589 then
		timerBeesWaxCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBeesWax:Show()
			warnBeesWax:Play("watchstep")
		end
	elseif spellId == 439467 then
		timerDownwardTrendCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnDownwardtrend:Show()
			warnDownwardtrend:Play("watchstep")
		end
	elseif spellId == 463218 then
		timerVolatileKegCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnVolatileKeg:Show()
			warnVolatileKeg:Play("aesoon")
		end
	elseif spellId == 463206 then
		timerTenderizeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnTenderize:Show()
			warnTenderize:Play("carefly")
		end
	elseif spellId == 441410 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "ShreddingTarget", 0.1, 6)
	elseif spellId == 443487 and self:AntiSpam(3, 5) then
		warnFinalString:Show()
	elseif spellId == 441351 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBeastialWrath:Show(args.sourceName)
		warnBeastialWrath:Play("kickcast")
	elseif spellId == 441119 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "BeezookaTarget", 0.1, 6)
	elseif spellId == 442995 then
		timerSwarmingSurpriseCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnSwarmingSurprise:Show()
		end
	elseif spellId == 440687 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHoneyVolley:Show(args.sourceName)
		warnHoneyVolley:Play("kickcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 437721 then
		timerBoilingFlamesCD:Start(24.3, args.sourceGUID)
	elseif spellId == 441627 then
		timerRejuvenatingHoneyCD:Start(24.2, args.sourceGUID)
	elseif spellId == 441214 then
		timerSpillDrinkCD:Start(20, args.sourceGUID)
	elseif spellId == 441434 then
		timerFailedBatchCD:Start(22, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnFailedBatch:Show()
			warnFailedBatch:Play("targetchange")
		end
	elseif spellId == 434998 then
		timerHighSteaksCD:Start(20.3, args.sourceGUID)
	elseif spellId == 437956 then
		timerEruptingInfernoCD:Start(16.1, args.sourceGUID)--17.1-1
	elseif spellId == 434773 then
		timerMeanMugCD:Start(14.8, args.sourceGUID)--15.8-1
	elseif spellId == 441242 then
		timerFreeSamplesCD:Start(17.1, args.sourceGUID)
	elseif spellId == 441410 then
		timerShreddingStingCD:Start(14.3, args.sourceGUID)--15.8-1.5
	elseif spellId == 441351 then
		timerBeastialWrathCD:Start(18.4, args.sourceGUID)
	elseif spellId == 441119 then
		timerBeezookaCD:Start(15.2, args.sourceGUID)
	elseif spellId == 440687 then
		timerHoneyVolleyCD:Start(24.1, args.sourceGUID)
	elseif spellId == 440876 then
		timerRainofHoneyCD:Start(17, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRainOfHoney:Show()
			warnRainOfHoney:Play("watchstep")
		end
	elseif spellId == 434756 then
		timerThrowChairCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	local spellId = args.extraSpellId
	if spellId == 441627 then
		timerRejuvenatingHoneyCD:Start(24.2, args.destGUID)
	elseif spellId == 441242 then
		timerFreeSamplesCD:Start(17.1, args.destGUID)
	elseif spellId == 441351 then
		timerBeastialWrathCD:Start(18.4, args.destGUID)
	elseif spellId == 440687 then
		timerHoneyVolleyCD:Start(24.1, args.destGUID)
	--elseif spellId == 437721 then
	--	timerBoilingFlamesCD:Start(24.3, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 437956 then
		--Always prio dispel over runout, even if on self cause can just dispel self
		if (warnEruptingInfernoDispel.option and self.Options[warnEruptingInfernoDispel.option]) and self:CheckDispelFilter("magic") then
			warnEruptingInfernoDispel:Show(args.destName)
			warnEruptingInfernoDispel:Play("helpdispel")
			--Still do yell
			if args:IsPlayer() then
				yellEruptingInferno:Yell()
			end
		elseif args:IsPlayer() then
			warnEruptingInferno:Show()
			warnEruptingInferno:Play("runout")
			yellEruptingInferno:Yell()
		end
	elseif spellId == 441627 and args:IsDestTypeHostile() then
		warnRejuvenatingHoneyDispel:Show(args.destName)
		warnRejuvenatingHoneyDispel:Play("helpdispel")
	elseif spellId == 441214 and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
		warnSpillDrink:Show(args.destName)
		warnSpillDrink:Play("enrage")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 218671 then--Venture Co Pyromaniac
		timerEruptingInfernoCD:Stop(args.destGUID)
		timerBoilingFlamesCD:Stop(args.destGUID)
	elseif cid == 210269 then--Hired Muscle
		timerThrowChairCD:Stop(args.destGUID)
		timerVolatileKegCD:Stop(args.destGUID)
	elseif cid == 214920 then--Tasting Room Agent
		timerCinderbrewTossCD:Stop(args.destGUID)
	elseif cid == 214697 then--Chef Chewie
		timerHighSteaksCD:Stop(args.destGUID)
		timerTenderizeCD:Stop(args.destGUID)
	elseif cid == 223423 then--Careless Hobgoblin
		timerRecklessDeliveryCD:Stop(args.destGUID)
	elseif cid == 222964 then--Flavor Scientist
		timerFailedBatchCD:Stop(args.destGUID)
		timerRejuvenatingHoneyCD:Stop(args.destGUID)
	elseif cid == 220060 then--Taste Tester
		timerSpillDrinkCD:Stop(args.destGUID)
		timerFreeSamplesCD:Stop(args.destGUID)
	elseif cid == 220946 then--Venture Co Honey Harvester
		timerBeesWaxCD:Stop(args.destGUID)
		timerSwarmingSurpriseCD:Stop(args.destGUID)
	elseif cid == 219588 then--Yes Man
		timerDownwardTrendCD:Stop(args.destGUID)
	elseif cid == 214668 then--Venture Co. Patron
		timerMeanMugCD:Stop(args.destGUID)
	elseif cid == 218016 or cid == 210265 then--Worker Bee
		timerShreddingStingCD:Stop(args.destGUID)
	elseif cid == 210264 then--Bee Wrangler
		timerBeastialWrathCD:Stop(args.destGUID)
		timerBeezookaCD:Stop(args.destGUID)
	elseif cid == 220141 then--Royal Jelly Purveyor
		timerHoneyVolleyCD:Stop(args.destGUID)
		timerRainofHoneyCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 218671 then--Venture Co Pyromaniac
		timerEruptingInfernoCD:Start(6.6-delay, guid)
		timerBoilingFlamesCD:Start(10.7-delay, guid)
	elseif cid == 210269 then--Hired Muscle
		timerVolatileKegCD:Start(8.1-delay, guid)
		timerThrowChairCD:Start(12-delay, guid)
	elseif cid == 214920 then--Tasting Room Agent
		timerCinderbrewTossCD:Start(11.2-delay, guid)
	elseif cid == 214697 then--Chef Chewie
		timerTenderizeCD:Start(8.2-delay, guid)
		timerHighSteaksCD:Start(12.3-delay, guid)
	elseif cid == 223423 then--Careless Hobgoblin
		timerRecklessDeliveryCD:Start(8.7-delay, guid)
	elseif cid == 222964 then--Flavor Scientist
		timerFailedBatchCD:Start(8.5-delay, guid)
		timerRejuvenatingHoneyCD:Start(14.5-delay, guid)--Super iffy, most heals don't have initial CDs just initial threshold of health
	elseif cid == 220060 then--Taste Tester
		timerSpillDrinkCD:Start(9.5-delay, guid)
		timerFreeSamplesCD:Start(6.2-delay, guid)--6.2-15.4
	elseif cid == 220946 then--Venture Co Honey Harvester
		timerSwarmingSurpriseCD:Start(4.5-delay, guid)--4.5-10
		timerBeesWaxCD:Start(10.6-delay, guid)--10.6--17
	elseif cid == 219588 then--Yes Man
		timerDownwardTrendCD:Start(5-delay, guid)
	elseif cid == 214668 then--Venture Co. Patron
		timerMeanMugCD:Start(7.1-delay, guid)
	elseif cid == 218016 or cid == 210265 then--Worker Bee
		timerShreddingStingCD:Start(9.4-delay, guid)
	elseif cid == 210264 then--Bee Wrangler
		timerBeezookaCD:Start(7-delay, guid)
		timerBeastialWrathCD:Start(3.7-delay, guid)--3.7-11.4
	elseif cid == 220141 then--Royal Jelly Purveyor
		timerHoneyVolleyCD:Start(4.8-delay, guid)--4.8-10.1
		timerRainofHoneyCD:Start(13.8-delay, guid)
	end
end

function mod:LeavingZoneCombat()
	self:Stop(true)
end
--]]

--121211 cooking pot, 121320 flamethrower
function mod:GOSSIP_SHOW()
	local gossipOptionID = self:GetGossipID()
	if gossipOptionID then
		if self.Options.AutoGossipBuff and (gossipOptionID == 121211 or gossipOptionID == 121320) then
			self:SelectGossip(gossipOptionID)
		end
	end
end
