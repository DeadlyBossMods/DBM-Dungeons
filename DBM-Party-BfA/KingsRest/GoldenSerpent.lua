local mod	= DBM:NewMod(2165, "DBM-Party-BfA", 3, 1041)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(135322)
mod:SetEncounterID(2139)
mod:SetZone(1762)

mod:RegisterCombat("combat")

DBM:RegisterAltSpellName(265773, DBM_COMMON_L.POOLS)--Spit Gold --> Pools
DBM:RegisterAltSpellName(265910, DBM_COMMON_L.TANKBUSTER)--Tail Thrash --> Tank Buster
DBM:RegisterAltSpellName(265923, DBM_COMMON_L.ADDS)--Lucre Call --> Kill Mob
if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(1311987, DBM_COMMON_L.PUSHBACK)--Serpentine --> Pushback
	--Regular Warnings
	local warnSpitGold					= mod:Warning({type = "count", spellId = 265773, color = 1, legacyOption = "announce265773count"})--Cast count for use in hardode only

	--Special Warnings
	local warnTailThrash			= mod:Warning({type = "defensive", spellId = 265910, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn265910defensive"})
	local warnSpitGoldYou				= mod:Warning({type = "blizzyou", spellId = 265773, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn265773blizzyou"})
	local warnLucreCallCount			= mod:Warning({type = "count", spellId = 265923, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn265923count"})
	local warnSerpentine				= mod:Warning({type = "count", spellId = 1311987, color = 2, special = true, voiceVersion = 13, voice = "pushbackincoming", legacyOption = "SpecWarn1311987count"})

	local timerTailThrashCD				= mod:NewCDCountTimer(0, 265910, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.DEADLY_ICON)
	local timerSpitGoldCD				= mod:NewCDCountTimer(0, 265773, nil, nil, nil, 3)
	local timerLucreCallCD				= mod:NewCDCountTimer(0, 265923, nil, nil, nil, 3)
	local timerSerpentineCD				= mod:NewCDCountTimer(0, 1311987, nil, nil, nil, 2)

	--mod:AddAuraSoundOption(1306736, true, 1306736, 1, 1, "poolyou", 18, 0)--Spit Gold (uses ENCOUNTER_WARNING intercept)
	mod:AddAuraSoundOption(265914, true, 1306736, 1, 2, "watchfeet", 8, 0)--Molten Gold

	mod.vb.tailThrashCount = 0
	mod.vb.spitGoldCount = 0
	mod.vb.lucreCallCount = 0
	mod.vb.serpentineCount = 0
	local badStateDetected = false
	local nextTwentyFiveTimer = 1

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			warnTailThrash:SetAlert(891, "defensive", 2, 2)
			--warnSpitGoldYou:SetAlert(767, "runout", 2, 2, 0)--Use only after confirming. commented for now
			if self:IsTank() then
				warnLucreCallCount:SetAlert(893, "kite", 2)
			else
				warnLucreCallCount:SetAlert(893, "killmob", 2)
			end
			warnSerpentine:SetAlert(892, "pushbackincoming", 13)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerTailThrashCD:SetTimeline(891, onlyColor)
		timerSpitGoldCD:SetTimeline(767, onlyColor)
		timerLucreCallCD:SetTimeline(893, onlyColor)
		timerSerpentineCD:SetTimeline(892, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.tailThrashCount = 1
		self.vb.spitGoldCount = 1
		self.vb.lucreCallCount = 1
		self.vb.serpentineCount = 1
		nextTwentyFiveTimer = 1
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
	end

	function mod:OnCombatEnd()
		self:TLCountReset()
		self:UnregisterShortTermEvents()
	end

	do
		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
			--Confirmed against the 12.1 M+ PTR pull.
			if timer == 8 then
				timerTailThrashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "tailThrash", "tailThrashCount"))
			elseif timer == 5 then
				timerSpitGoldCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "spitGold", "spitGoldCount"))
			elseif timer == 54 then
				timerLucreCallCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lucreCall", "lucreCallCount"))
			elseif timer == 14 or timer == 28 then
				timerSerpentineCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "serpentine", "serpentineCount"))
			elseif timer == 25 then
				--The repeating 25-second entries are Spit Gold, then Tail Thrash.
				if nextTwentyFiveTimer == 1 then
					timerSpitGoldCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "spitGold", "spitGoldCount"))
				else
					timerTailThrashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "tailThrash", "tailThrashCount"))
				end
				nextTwentyFiveTimer = nextTwentyFiveTimer % 2 + 1
			else
				return
			end
			return true
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
			if eventInfo.source ~= 0 then return end
			local eventID = eventInfo.id
			if C_EncounterTimeline.GetEventState(eventID) ~= 0 then return end
			local timerExact = eventInfo.duration
			if not timersAll(self, math.floor(timerExact + 0.5), timerExact, eventID) and not badStateDetected then
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
			local eventState = C_EncounterTimeline.GetEventState(eventID)
			if not eventState then return end
			if eventState == 2 then
				local eventType, eventCount = self:TLCountFinish(eventID)
				if eventType == "tailThrash" then
					if self:IsTanking("player", "boss1", nil, true) then
						warnTailThrash:Show()
						warnTailThrash:Play("defensive")
					end
				elseif eventType == "spitGold" and eventCount then
					warnSpitGold:Show(eventCount)
					warnSpitGoldYou:Show(eventCount, "runout")
				elseif eventType == "lucreCall" and eventCount then
					warnLucreCallCount:Show(eventCount)
					if self:IsTank() then
						warnLucreCallCount:Play("kite")
					else
						warnLucreCallCount:Play("killmob")
					end
				elseif eventType == "serpentine" and eventCount then
					warnSerpentine:Show(eventCount)
					warnSerpentine:Play("pushbackincoming")
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 265773",
		"SPELL_AURA_REMOVED 265773",
		"SPELL_CAST_START 265773 265923 265781 265910",
		"SPELL_PERIODIC_DAMAGE 265914",
		"SPELL_PERIODIC_MISSED 265914"
	)

	--(ability.id = 265923 or ability.id = 265773 or ability.id = 265781 or ability.id = 265910) and type = "begincast"
	--Regular Warnings
	local warnSpitGold					= mod:Warning({type = "target", spellId = 265773, color = 1, legacyOption = "announce265773target"})

	--Special Warnings
	local warnTailThrash			= mod:Warning({type = "defensive", spellId = 265910, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn265910defensive"})
	local warnSpitGoldMoveAway			= mod:Warning({type = "moveaway", spellId = 265773, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn265773moveaway"})
	local yellSpitGold					= mod:NewYell(265773)
	local yellSpitGoldFades				= mod:NewShortFadesYell(265773)
	local warnLucreCallSwitch			= mod:Warning({type = "switch", spellId = 265923, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn265923switch"})--Only non Tank
	local warnLucreCallTank			= mod:Warning({type = "move", spellId = 265923, color = 1, special = true, voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn265923move"})--Only Tank
	local warnSerpentine				= mod:Warning({type = "run", spellId = 265781, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn265781run"})
	local warnGTFO					= mod:Warning({type = "gtfo", spellId = 265914, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn265914gtfo"})

	local timerTailThrashCD				= mod:NewCDTimer(16.6, 265910, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.DEADLY_ICON)
	local timerSpitGoldCD				= mod:NewCDTimer(10.9, 265773, nil, nil, nil, 3)
	local timerLucreCallCD				= mod:NewCDTimer(37.6, 265923, nil, nil, nil, 3)
	local timerSerpentineCD				= mod:NewCDTimer(21.8, 265781, nil, nil, nil, 2)

	function mod:OnCombatStart(delay)
		timerSpitGoldCD:Start(8.3-delay, 1)
		timerSerpentineCD:Start(13.1-delay)
		timerTailThrashCD:Start(16.8-delay)
		timerLucreCallCD:Start(41.2-delay)
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 265773 then
			warnSpitGold:CombinedShow(0.3, args.destName)
			if args:IsPlayer() then
				warnSpitGoldMoveAway:Show()
				warnSpitGoldMoveAway:Play("runout")
				yellSpitGold:Yell()
				yellSpitGoldFades:Countdown(9)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 265773 then
			if args:IsPlayer() then
				yellSpitGoldFades:Cancel()
			end
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 265773 then
			timerSpitGoldCD:Start(10.9)
		elseif spellId == 265923 then
			if self:IsTank() then
				warnLucreCallSwitch:Show()
				warnLucreCallSwitch:Play("killmob")
			else
				warnLucreCallTank:Show()
				warnLucreCallTank:Play("moveboss")
			end
			timerLucreCallCD:Start()--Probably wrong, didn't get to log this far, but guessed similar to pull on 3x gold rule
			if timerSpitGoldCD:GetRemaining() < 3.6 then
				local elapsed, total = timerSpitGoldCD:GetTime()
				local extend = 3.6 - (total-elapsed)
				DBM:Debug("timerSpitGoldCD extended by: "..extend, 2)
				timerSpitGoldCD:Stop()
				timerSpitGoldCD:Update(elapsed, total+extend)
			end
		elseif spellId == 265781 then
			warnSerpentine:Show()
			warnSerpentine:Play("justrun")
			timerSerpentineCD:Start(21.9)
		elseif spellId == 265910 then
			if self:IsTanking("player", "boss1", nil, true) then
				warnTailThrash:Show()
				warnTailThrash:Play("defensive")
			end
			timerTailThrashCD:Start()
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
		if spellId == 265914 and destGUID == UnitGUID("player") and self:AntiSpam(2, 4) then
			warnGTFO:Show()
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
end
