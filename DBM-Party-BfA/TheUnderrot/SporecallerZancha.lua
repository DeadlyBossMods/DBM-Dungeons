local mod	= DBM:NewMod(2130, "DBM-Party-BfA", 8, 1022)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(131383)
mod:SetEncounterID(2112)
mod:SetHotfixNoticeRev(20230520000000)
mod:SetZone(1841)
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnBoundlessRot	= mod:Warning({type = "count", spellId = 259830, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnVolatilePods	= mod:Warning({type = "count", spellId = 273271, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Heroic+Mythic only
	--local warnShockwave		= mod:Warning({type = "count", spellId = 272457, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnUpheaval		= mod:Warning({type = "count", spellId = 259717, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerBoundlessRotCD		= mod:NewCDCountTimer(20.5, 259830, nil, nil, nil, 3)
	--local timerVolatilePodsCD		= mod:NewCDCountTimer(20.5, 273271, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)--Heroic+Mythic only
	--local timerShockwaveCD		= mod:NewCDCountTimer(20.5, 272457, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	--local timerUpheavalCD		= mod:NewCDCountTimer(20.5, 259717, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)

	--mod:AddAuraSoundOption(259732, true, 259732, 1, 1, "placeholder", 2)--Festering Harvest
	--mod:AddAuraSoundOption(273226, true, 273226, 1, 1, "placeholder", 2)--Decaying Spores

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnBoundlessRot:SetAlert(1196, "placeholder", 2, 2)
			--warnVolatilePods:SetAlert({1197, 1198}, "placeholder", 2, 2)
			--warnShockwave:SetAlert(1199, "placeholder", 2, 2)
			--warnUpheaval:SetAlert(1200, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerBoundlessRotCD:SetTimeline(1196, onlyColor)
		--timerVolatilePodsCD:SetTimeline({1197, 1198}, onlyColor)
		--timerShockwaveCD:SetTimeline(1199, onlyColor)
		--timerUpheavalCD:SetTimeline(1200, onlyColor)
	end
	--]]

	function mod:OnLimitedCombatStart()
		--self:TLCountReset()
		--[[
		if DBM.Options.HardcodedTimer and not badStateDetected then
			self:IgnoreBlizzardAPI()
			self:RegisterShortTermEvents(
				"ENCOUNTER_TIMELINE_EVENT_ADDED",
				"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
			)
			setFallback(self, true)
		else
			setFallback(self)
		end
		--]]
	end

	function mod:OnCombatEnd()
		--self:TLCountReset()
		--self:UnregisterShortTermEvents()
	end

	--[[
	do
		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		end
	end
	--]]

else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 259732 272457",
		"SPELL_CAST_SUCCESS 259830 259718 259732",--273285
		"SPELL_AURA_APPLIED 259718",
		"SPELL_AURA_REMOVED 259718",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--TODO, re-evalulate all timers from DF M+ logs
	--[[
	(ability.id = 259732 or ability.id = 272457) and type = "begincast"
	 or (ability.id = 259830 or ability.id = 259718 or ability.id = 259732 or ability.id = 273285) and type = "cast"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--local warnBoundlessrot				= mod:Warning({type = "spell", spellId = 259830, color = 2})--Use if too spammy as special warning
	--Regular Warnings
	local warnUpheaval					= mod:Warning({type = "target", spellId = 259718, color = 2, legacyOption = "announce259718target"})
	local warnVolatilePods				= mod:Warning({type = "spell", spellId = 273271, color = 2, legacyOption = "announce273271spell"})

	--Special Warnings
	local warnFesteringHarvest		= mod:Warning({type = "dodgecount", spellId = 259732, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn259732dodgecount"})
	local warnShockwave				= mod:Warning({type = "spell", spellId = 272457, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn272457spell"})
	local warnUpheavalMoveAway				= mod:Warning({type = "moveaway", spellId = 259718, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn259718moveaway"})
	local yellUpheaval					= mod:NewYell(259718)
	local yellUpheavalFades				= mod:NewShortFadesYell(259718)

	local timerFesteringHarvestCD		= mod:NewCDCountTimer(50.9, 259732, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerBoundlessRotCD			= mod:NewCDTimer(13, 259830, nil, nil, nil, 3)
	local timerVolatilePodsCD			= mod:NewCDTimer(25.1, 273271, nil, nil, nil, 3)
	local timerShockwaveCD				= mod:NewCDTimer(14.6, 272457, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerUpheavalCD				= mod:NewCDTimer(15.8, 259718, nil, nil, nil, 3)--15.8-20

	mod.vb.festeringCount = 0

	function mod:OnCombatStart(delay)
		self.vb.festeringCount = 0
		--timerBoundlessRotCD:Start(1-delay)--Immediately on pull
		timerShockwaveCD:Start(10-delay)
		timerUpheavalCD:Start(16.7-delay)
		if not self:IsNormal() then
			timerVolatilePodsCD:Start(15.7-delay)
		end
		timerFesteringHarvestCD:Start(45.8-delay, 1)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 259732 then
			self.vb.festeringCount = self.vb.festeringCount + 1
			warnFesteringHarvest:Show(self.vb.festeringCount)
			warnFesteringHarvest:Play("watchorb")
			timerFesteringHarvestCD:Start(nil, self.vb.festeringCount+1)
			timerShockwaveCD:Stop()
			timerUpheavalCD:Stop()
			timerBoundlessRotCD:Start(8.5)
		elseif spellId == 272457 then
			warnShockwave:Show()
			warnShockwave:Play("shockwave")
			timerShockwaveCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 259830 then
			--timerBoundlessRotCD:Start()
		elseif spellId == 259718 and self:AntiSpam(3, 1) then
			timerUpheavalCD:Start(self:IsMythicPlus() and 20.6 or 15.7)
			if timerShockwaveCD:GetRemaining() < 8.5 then
				local elapsed, total = timerShockwaveCD:GetTime()
				local extend = 8.5 - (total-elapsed)
				DBM:Debug("timerShockwaveCD extended by: "..extend, 2)
				timerShockwaveCD:Update(elapsed, total+extend)
			end
		elseif spellId == 259732 then--Festering Harvvest
			timerUpheavalCD:Start(10.5)
			timerShockwaveCD:Start(19)
	--	elseif spellId == 273285 then
	--		specWarnVolatilePods:Show()
	--		specWarnVolatilePods:Play("watchstep")
	--		timerVolatilePodsCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 259718 then
			if args:IsPlayer() then
				warnUpheavalMoveAway:Show()
				warnUpheavalMoveAway:Play("runout")
				yellUpheaval:Yell()
				yellUpheavalFades:Countdown(6)
			else
				warnUpheaval:CombinedShow(0.3, args.destName)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 259718 and args:IsPlayer() then
			yellUpheavalFades:Cancel()
		end
	end

	--Singular event, vs throttling success casts
	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 273271 then--Volatile Pods
			warnVolatilePods:Show()
			timerVolatilePodsCD:Start()
		end
	end
end
