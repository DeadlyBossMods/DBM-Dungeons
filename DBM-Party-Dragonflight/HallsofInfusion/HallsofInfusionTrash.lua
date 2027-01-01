local mod	= DBM:NewMod("HallsofInfusionTrash", "DBM-Party-Dragonflight", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
--mod:SetModelID(47785)
--mod:SetZone(1234)--FIXME RIGHT ID
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
--	"SPELL_CAST_START 390290 374080 375351 375348 375327 375384 374563 374045 374339 374066 374020 395694 374699 374706 375079 374823 385141 377341 377402 376171 437719",
--	"SPELL_CAST_SUCCESS 374073",
--	"SPELL_AURA_APPLIED 374724 374615 391610 391613 377384 377402 437717",
--	"SPELL_AURA_APPLIED_DOSE 374389",
--	"SPELL_AURA_REMOVED 437717",
--	"UNIT_DIED",
	"GOSSIP_SHOW"
)

--NOTE: A lot of this is drycoded off of https://www.wowhead.com/guide/dungeons/halls-of-infusion-strategy and subject to needed adjustments/corrections
--TODO, who does dazzle target? just the tank, everyone?
--TODO, should rumbling earth be a dodge or interrupt?
--TODO, tweak thunderstorm alert sound/text?
--TODO, verify Thunderstrike debuff ID is visible, else use target scanning?
--[[
(ability.id = 390290 or ability.id = 374080 or ability.id = 375351 or ability.id = 375348 or ability.id = 375327 or ability.id = 375384 or ability.id = 374563 or ability.id = 374045 or ability.id = 374339 or ability.id = 374066 or ability.id = 374020 or ability.id = 395694 or ability.id = 374699 or ability.id = 374706 or ability.id = 375079 or ability.id = 374823 or ability.id = 385141 or ability.id = 377341 or ability.id = 377402 or ability.id = 437719) and type = "begincast"
 or ability.id = 374724 and type = "applydebuff"
--]]
--local warnBlastingGust						= mod:Warning({type = "cast", spellId = 374080, color = 3, legacyOption = "announce374080cast"})
--local warnContainmentBeam					= mod:Warning({type = "cast", spellId = 374020, color = 1, optionDefault = false, legacyOption = "announce374020cast"})--Can be spammy, it's kind of sort of a passive constant cast of these mobs, so opt in
--local warnExpulse							= mod:Warning({type = "cast", spellId = 374045, color = 2, legacyOption = "announce374045cast"})
--local warnDemoralizingShout					= mod:Warning({type = "cast", spellId = 374339, color = 1, legacyOption = "announce374339cast"})
--local warnElementalFocus					= mod:Warning({type = "cast", spellId = 395694, color = 3, legacyOption = "announce395694cast"})
--local warnCauterize							= mod:Warning({type = "cast", spellId = 374699, color = 2, legacyOption = "announce374699cast"})--20.6?
--local warnWhirlingFury						= mod:Warning({type = "cast", spellId = 375079, color = 2, legacyOption = "announce375079cast"})
--local warnZephyrsCall						= mod:Warning({type = "cast", spellId = 374823, color = 1, legacyOption = "announce374823cast"})
--local warnTidalDivergence					= mod:Warning({type = "cast", spellId = 377341, color = 2, legacyOption = "announce377341cast"})
--local warnAqueousBarrier					= mod:Warning({type = "cast", spellId = 377402, color = 3, legacyOption = "announce377402cast"})
--local warnRefreshingTides					= mod:Warning({type = "cast", spellId = 376171, color = 2, legacyOption = "announce376171cast"})
--local warnCheapShot							= mod:Warning({type = "target", spellId = 374615, color = 3, noFilter = true, legacyOption = "announce374615target"})
--local warnMoltenSubduction					= mod:Warning({type = "target", spellId = 374724, color = 2, noFilter = true, legacyOption = "announce374724target"})
--local warnThunderstrike						= mod:Warning({type = "target", spellId = 437719, color = 1, legacyOption = "announce437719target"})
--
--local warnGulpSwogToxin					= mod:Warning({type = "stackyou", spellId = 374389, color = 1, special = true, stacks = 8, voiceVersion = 6, legacyOption = "SpecWarn374389stack"})
--local warnOceanicBreath					= mod:Warning({type = "dodge", spellId = 375351, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn375351dodge"})
--local warnGustingBreath					= mod:Warning({type = "dodge", spellId = 375348, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn375348dodge"})
--local warnTectonicBreath				= mod:Warning({type = "dodge", spellId = 375327, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn375327dodge"})
--local warnRumblingEarth					= mod:Warning({type = "dodge", spellId = 375384, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn375384dodge"})
--local warnDazzle						= mod:Warning({type = "dodge", spellId = 374563, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn374563dodge"})
--local warnFlashFlood					= mod:Warning({type = "dodge", spellId = 390290, color = 3, special = true, voiceVersion = 2, legacyOption = "SpecWarn390290dodge"})
--local warnThunderstorm					= mod:Warning({type = "you", spellId = 385141, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn385141you"})
--local warnCreepingMold					= mod:Warning({type = "you", spellId = 391613, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn391613you"})
--local warnThunderstrikeMoveAway					= mod:Warning({type = "moveaway", spellId = 437719, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn437719moveaway"})
--local yellThunderstrike						= mod:NewYell(437719)
--local warnCreepingMoldDispel			= mod:Warning({type = "dispel", spellId = 391613, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, legacyOption = "SpecWarn391613dispel"})
--local warnBindingWinds					= mod:Warning({type = "dispel", spellId = 391610, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn391610dispel"})
--local warnBoilingRage					= mod:Warning({type = "dispel", spellId = 377384, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, legacyOption = "SpecWarn377384dispel"})
--local warnAqueousBarrierDispel			= mod:Warning({type = "dispel", spellId = 377402, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn377402dispel"})
--local yellThunderstorm						= mod:NewYell(385141)
----local yellConcentrateAnimaFades				= mod:NewShortFadesYell(339525)
--local warnBlastingGustInterrupt					= mod:Warning({type = "interrupt", spellId = 374080, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn374080interrupt"})
--local warnExpulseInterrupt						= mod:Warning({type = "interrupt", spellId = 374045, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn374045interrupt"})
--local warnDemoShout						= mod:Warning({type = "interrupt", spellId = 374339, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn374339interrupt"})
--local warnEarthShield					= mod:Warning({type = "interrupt", spellId = 374066, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn374066interrupt"})
--local warnElementalFocusInterrupt				= mod:Warning({type = "interrupt", spellId = 395694, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn395694interrupt"})
--local warnCauterizeInterrupt						= mod:Warning({type = "interrupt", spellId = 374699, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn374699interrupt"})
--local warnPyreticBurst					= mod:Warning({type = "interrupt", spellId = 374706, color = 1, special = true, optionDefault = false, voiceVersion = 2, legacyOption = "SpecWarn374706interrupt"})
--local warnTidalDivergenceInterrupt				= mod:Warning({type = "interrupt", spellId = 377341, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn377341interrupt"})
--local warnAqueousBarrierInterrupt				= mod:Warning({type = "interrupt", spellId = 377402, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn377402interrupt"})
--local warnRefreshingTidesInterrupt				= mod:Warning({type = "interrupt", spellId = 376171, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn376171interrupt"})
--
--local timerDemoShoutCD						= mod:NewCDNPTimer(30, 374339, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerDazzleCD							= mod:NewCDNPTimer(17, 374563, nil, nil, nil, 3)
--local timerZephyrsCallCD					= mod:NewCDNPTimer(23.1, 374823, nil, nil, nil, 1)
--local timerWhirlingFuryCD					= mod:NewCDNPTimer(16.2, 375079, nil, nil, nil, 2)
--local timerMoltenSubductionCD				= mod:NewCDNPTimer(20.6, 374724, nil, nil, nil, 3)
--local timerOceanicBreathCD					= mod:NewCDNPTimer(18.1, 375351, nil, nil, nil, 3)
--local timerGustingBreathCD					= mod:NewCDNPTimer(19.3, 375348, nil, nil, nil, 3)--Could also be 18.1, but need bigger sample
--local timerTectonicBreathCD					= mod:NewCDNPTimer(18.1, 375327, nil, nil, nil, 3)
--local timerThunderstormCD					= mod:NewCDNPTimer(19.4, 385141, nil, nil, nil, 3)
--local timerAqueousBarrierCD					= mod:NewCDNPTimer(17.3, 377402, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerFlashFloodCD						= mod:NewCDNPTimer(23, 390290, nil, nil, nil, 2)
--local timerRefreshingTidesCD				= mod:NewCDNPTimer(30, 376171, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerThunderstrikeCD					= mod:NewCDNPTimer(23.1, 437719, nil, nil, nil, 3)
--local timerSeismicSlamCD					= mod:NewCDNPTimer(17, 374073, nil, nil, nil, 3)

mod:AddGossipOption(true, "Buff")

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

--[[
function mod:ThunderstormTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnThunderstorm:Show()
		warnThunderstorm:Play("targetyou")
		yellThunderstorm:Yell()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 390290 then
		timerFlashFloodCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnFlashFlood:Show()
			warnFlashFlood:Play("justrun")
			warnFlashFlood:ScheduleVoice(1.2, "carefly")
		end
	elseif spellId == 374080 then
		if (warnBlastingGustInterrupt.option and self.Options[warnBlastingGustInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBlastingGustInterrupt:Show(args.sourceName)
			warnBlastingGustInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnBlastingGust:Show()
		end
	elseif spellId == 374045 then
		if (warnExpulseInterrupt.option and self.Options[warnExpulseInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnExpulseInterrupt:Show(args.sourceName)
			warnExpulseInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnExpulse:Show()
		end
	elseif spellId == 374339 then
		timerDemoShoutCD:Start(nil, args.sourceGUID)
		if (warnDemoShout.option and self.Options[warnDemoShout.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDemoShout:Show(args.sourceName)
			warnDemoShout:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnDemoralizingShout:Show()
		end
	elseif spellId == 374066 then
		if (warnEarthShield.option and self.Options[warnEarthShield.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnEarthShield:Show(args.sourceName)
			warnEarthShield:Play("kickcast")
--		elseif self:AntiSpam(3, 7) then
--			warnDemoralizingShout:Show()
		end
	elseif spellId == 395694 then
		if (warnElementalFocusInterrupt.option and self.Options[warnElementalFocusInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnElementalFocusInterrupt:Show(args.sourceName)
			warnElementalFocusInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnElementalFocus:Show()
		end
	elseif spellId == 374699 then
		if (warnCauterizeInterrupt.option and self.Options[warnCauterizeInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCauterizeInterrupt:Show(args.sourceName)
			warnCauterizeInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnCauterize:Show()
		end
	elseif spellId == 374706 then
		if (warnPyreticBurst.option and self.Options[warnPyreticBurst.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnPyreticBurst:Show(args.sourceName)
			warnPyreticBurst:Play("kickcast")
--		elseif self:AntiSpam(3, 7) then
--			warnDemoralizingShout:Show()
		end
	elseif spellId == 377341 then
		if (warnTidalDivergenceInterrupt.option and self.Options[warnTidalDivergenceInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTidalDivergenceInterrupt:Show(args.sourceName)
			warnTidalDivergenceInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnTidalDivergence:Show()
		end
	elseif spellId == 377402 then
		timerAqueousBarrierCD:Start(nil, args.sourceGUID)
		if (warnAqueousBarrierInterrupt.option and self.Options[warnAqueousBarrierInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnAqueousBarrierInterrupt:Show(args.sourceName)
			warnAqueousBarrierInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnAqueousBarrier:Show()
		end
	elseif spellId == 376171 then
		timerRefreshingTidesCD:Start(nil, args.sourceGUID)
		if (warnDemoShout.option and self.Options[warnDemoShout.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRefreshingTidesInterrupt:Show(args.sourceName)
			warnRefreshingTidesInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnRefreshingTides:Show()
		end
	elseif spellId == 374020 and self:AntiSpam(3, 6) then
		warnContainmentBeam:Show()
	elseif spellId == 375351 then
		timerOceanicBreathCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnOceanicBreath:Show()
			warnOceanicBreath:Play("breathsoon")
		end
	elseif spellId == 375348 then
		timerGustingBreathCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnGustingBreath:Show()
			warnGustingBreath:Play("breathsoon")
		end
	elseif spellId == 375327 then
		timerTectonicBreathCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnTectonicBreath:Show()
			warnTectonicBreath:Play("breathsoon")
		end
	elseif spellId == 375384 and self:AntiSpam(3, 2) then
		warnRumblingEarth:Show()
		warnRumblingEarth:Play("watchstep")
	elseif spellId == 374563 then
		timerDazzleCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnDazzle:Show()
			warnDazzle:Play("shockwave")
		end
	elseif spellId == 375079 then
		timerWhirlingFuryCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnWhirlingFury:Show()
		end
	elseif spellId == 374823 then
		timerZephyrsCallCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnZephyrsCall:Show()
		end
	elseif spellId == 385141 then
		timerThunderstormCD:Start(nil, args.sourceGUID)
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "ThunderstormTarget", 0.1, 8)
	elseif spellId == 437719 then
		timerThunderstrikeCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 374073 then--If ability doesn't finish casting, it doesn't go on cooldown
		timerSeismicSlamCD:Start(16, args.sourceGUID)--17 - 1s cast time
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 374389 and args:IsPlayer()then
		local amount = args.amount or 1
		if amount >= 8 and self:AntiSpam(3, 5) then
			warnGulpSwogToxin:Show(amount)
			warnGulpSwogToxin:Play("stackhigh")
		end
	elseif spellId == 374724 then
		warnMoltenSubduction:Show(args.destName)
		timerMoltenSubductionCD:Start(nil, args.sourceGUID)
	elseif spellId == 374615 then
		warnCheapShot:Show(args.destName)
	elseif spellId == 391610 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
		warnBindingWinds:Show(args.destName)
		warnBindingWinds:Play("helpdispel")
	elseif spellId == 391613 then
		if args:IsPlayer() then
			warnCreepingMold:Show()
			warnCreepingMold:Play("targetyou")
		elseif self:CheckDispelFilter("disease") and self:AntiSpam(3, 3) then
			warnCreepingMoldDispel:Show(args.destName)
			warnCreepingMoldDispel:Play("helpdispel")
		end
	elseif spellId == 377384 and self:AntiSpam(3, 3) then
		warnBoilingRage:Show(args.destName)
		warnBoilingRage:Play("enrage")
	elseif spellId == 377402 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
		warnAqueousBarrierDispel:Show(args.destName)
		warnAqueousBarrierDispel:Play("helpdispel")
	elseif spellId == 437717 then
		if args:IsPlayer() then
			warnThunderstrikeMoveAway:Show()
			warnThunderstrikeMoveAway:Play("runout")
			yellThunderstrike:Yell()
		else
			warnThunderstrike:Show(args.destName)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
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
	if cid == 190340 then--Refi Defender
		timerDemoShoutCD:Stop(args.destGUID)
	elseif cid == 190362 then--Dazzling Dragonfly
		timerDazzleCD:Stop(args.destGUID)
	elseif cid == 190370 then--Spellcaller Cryaz
		timerZephyrsCallCD:Stop(args.destGUID)
		timerWhirlingFuryCD:Stop(args.destGUID)
	elseif cid == 190403 then--Glacial Proto-Dragon
		timerOceanicBreathCD:Stop(args.destGUID)
	elseif cid == 190405 then--Infuser Sariya
		timerAqueousBarrierCD:Stop(args.destGUID)
		timerFlashFloodCD:Stop(args.destGUID)
	elseif cid == 190368 then--Flamecaller Aymi
		timerMoltenSubductionCD:Stop(args.destGUID)
	elseif cid == 190401 then--Gusting Proto-Dragon
		timerGustingBreathCD:Stop(args.destGUID)
	elseif cid == 190373 then--Primalist Galesinger
		timerThunderstormCD:Stop(args.destGUID)
		timerThunderstrikeCD:Stop(args.destGUID)
	elseif cid == 190404 then
		timerTectonicBreathCD:Stop(args.destGUID)
	elseif cid == 190377 then--Primalist Icecaller
		timerRefreshingTidesCD:Stop(args.destGUID)
	elseif cid == 190345 then--Primalist Geomancer
		timerSeismicSlamCD:Stop(args.destGUID)
	end
end
--]]

function mod:GOSSIP_SHOW()
	local gossipOptionID = self:GetGossipID()
	if gossipOptionID then
		if self.Options.AutoGossipBuff and (gossipOptionID == 107192 or gossipOptionID == 107206) then -- Engineer/Herb Buff
			self:SelectGossip(gossipOptionID)
		end
	end
end
