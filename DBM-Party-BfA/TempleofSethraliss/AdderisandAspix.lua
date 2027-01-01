local mod	= DBM:NewMod(2142, "DBM-Party-BfA", 6, 1030)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(133379, 133944)
mod:SetEncounterID(2124)
mod:SetUsedIcons(8)
mod:SetZone(1877)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(1288049, DBM_COMMON_L.GROUPSOAK)--Thunder and Lightning --> Help Soak
	DBM:RegisterAltSpellName(1311805, DBM_COMMON_L.POOLS)--Tempest Winds --> Pools
	DBM:RegisterAltSpellName(1289059, DBM_COMMON_L.PUSHBACK)--Gale Force --> Pushback
	--General
	local warnSwitchToAdderis			= mod:Warning({type = "switch", spellId = -18485, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn-18485switch"})
	local warnSwitchToAspix				= mod:Warning({type = "switch", spellId = -18484, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn-18484switch"})

	--Aspix
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(18484))

	local warnThunderandLightning	= mod:Warning({type = "blizztarget", spellId = 1288049, color = 1, special = true, voiceVersion = 2, voice = "helpsoak", legacyOption = "SpecWarn1288049blizztarget"})
	local warnOverload				= mod:Warning({type = "defensive", spellId = 1311804, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1311804defensive"})

	local timerThunderandLightningCD	= mod:NewCDCountTimer(30, 1288049, nil, nil, nil, 3)
	local timerOverloadCD				= mod:NewCDCountTimer(30, 1311804, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	mod:AddAuraSoundOption(1288074, true, 1288049, 1, 1, "gathershare", 2, 0)--Thunder and Lightning

	--Adderis
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(18485))

	local warnTempestWinds				= mod:Warning({type = "blizzyou", spellId = 1311805, color = 2, special = true, voiceVersion = 18, voice = "poolyou", legacyOption = "SpecWarn1311805blizzyou"})
	local warnGaleForce					= mod:Warning({type = "blizzyou", spellId = 1289059, color = 1, special = true, voiceVersion = 13, voice = "pushbackincoming", legacyOption = "SpecWarn1289059blizzyou"})

	local timerTempestWindsCD				= mod:NewCDCountTimer(30, 1311805, nil, nil, nil, 3)
	local timerGaleForceCD					= mod:NewCDCountTimer(30, 1289059, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(1289754, true, 1311805, 1, 1, "poolyou", 18, 0)--Tempest Winds (iffy, wasn't combat logged)

	mod.vb.thunderAndLightningCount = 0
	mod.vb.overloadCount = 0
	mod.vb.tempestWindsCount = 0
	mod.vb.galeForceCount = 0
	local badStateDetected = false
	local nextFortyFiveTimer = 1
	local nextNineteenTimer = 1
	local adderisDead = false
	local aspixDead = false
	local boss2Seen = false
	local bossDeathTime = 0
	local bossDeathDetected = false
	local attackingAdderis = true
	local transitionPaused = false
	local batchTimerValues = {
		[1] = true,
		[5] = true,
		[9] = true,
		[12] = true,
		[15] = true,
		[22] = true,
		[25] = true,
		[29] = true,
		[35] = true,
		[39] = true,
		[45] = true,
	}

	local function detectBossDeath()
		--The death rebuild can arrive before INSTANCE_ENCOUNTER_ENGAGE_UNIT reports that boss2 disappeared.
		if not bossDeathDetected and boss2Seen and not UnitExists("boss2") then
			bossDeathDetected = true
			bossDeathTime = GetTime()
		end
	end

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			warnThunderandLightning:SetAlert({689,720}, "helpsoak", 2, 2)--Group notifier?
			--warnThunderandLightning:SetAlert(720, "gathershare", 2, 4, 0)--Personal notifier?
			if self:IsTank() then
				warnOverload:SetAlert(690, "defensive", 2, 2)
			end
			warnTempestWinds:SetAlert({691,713}, "poolyou", 18, 2, 0)
			warnGaleForce:SetAlert({692,718}, "pushbackincoming", 2, 3, 0)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerThunderandLightningCD:SetTimeline({689,720}, onlyColor)
		timerOverloadCD:SetTimeline(690, onlyColor)
		timerTempestWindsCD:SetTimeline({691,713}, onlyColor)
		timerGaleForceCD:SetTimeline({692,718}, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self:TLBatchReset()
		self:TLActiveEventReset()
		self.vb.thunderAndLightningCount = 1
		self.vb.overloadCount = 1
		self.vb.tempestWindsCount = 1
		self.vb.galeForceCount = 1
		nextFortyFiveTimer = 1
		nextNineteenTimer = 1
		adderisDead = false
		aspixDead = false
		boss2Seen = false
		bossDeathTime = 0
		bossDeathDetected = false
		attackingAdderis = true
		transitionPaused = false
		if DBM.Options.HardcodedTimer and not badStateDetected then
			self:IgnoreBlizzardAPI()
			self:RegisterShortTermEvents("ENCOUNTER_TIMELINE_EVENT_ADDED", "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED", "INSTANCE_ENCOUNTER_ENGAGE_UNIT")
			setFallback(self, true)
		else
			setFallback(self)
		end
		--Adderis is always one NOT affected by https://www.wowhead.com/spell=1310311/storm-blessed on pull
		warnSwitchToAdderis:Show()
		warnSwitchToAdderis:Play("targetchange")
	end

	function mod:OnCombatEnd()
		self:TLCountReset()
		self:TLBatchReset()
		self:TLActiveEventReset()
		self:UnregisterShortTermEvents()
	end

	do
		local fortyFiveTimers = {
			"galeForce",
			"thunderAndLightning",
			"tempestWinds",
			"overload",
		}

		local function startTimer(self, timerObject, timerExact, eventID, eventType, countKey)
			timerObject:TLStart(timerExact, eventID, self:TLCountStart(eventID, eventType, countKey))
		end

		local function startBatchTimer(self, timer, timerObject, timerExact, eventID, eventType, countKey)
			self:TLBatchStart(timer, timerObject, timerExact, eventID, eventType, countKey, batchTimerValues)
		end

		local function getFortyFiveTimer()
			local eventType = fortyFiveTimers[nextFortyFiveTimer]
			nextFortyFiveTimer = nextFortyFiveTimer % #fortyFiveTimers + 1
			if eventType == "galeForce" then
				return timerGaleForceCD, eventType, "galeForceCount"
			elseif eventType == "thunderAndLightning" then
				return timerThunderandLightningCD, eventType, "thunderAndLightningCount"
			elseif eventType == "tempestWinds" then
				return timerTempestWindsCD, eventType, "tempestWindsCount"
			end
			return timerOverloadCD, eventType, "overloadCount"
		end

		local function getTwelveTimer()
			--A surviving 12-second row identifies the Adderis-death survivor schedule.
			adderisDead = true
			return timerTempestWindsCD, "tempestWinds", "tempestWindsCount"
		end

		local function getFiveTimer(self)
			if adderisDead or self.vb.galeForceCount == 1 then
				return timerGaleForceCD, "galeForce", "galeForceCount"
			end
			return timerThunderandLightningCD, "thunderAndLightning", "thunderAndLightningCount"
		end

		local function timersAll(self, timer, timerExact, eventID, bossJustDied)
			if bossJustDied and timer ~= 5 and timer ~= 12 and timer ~= 15 and timer ~= 22 then
				--A boss death re-adds the survivor's active bars with arbitrary remaining times before canceling them.
				return true
			elseif timer == 45 then
				--Canceled rebuild rows must not consume a slot in the recurring schedule.
				self:TLBatchStart(timer, getFortyFiveTimer, timerExact, eventID, nil, nil, batchTimerValues)
			elseif timer == 9 then
				adderisDead = false
				startBatchTimer(self, timer, timerThunderandLightningCD, timerExact, eventID, "thunderAndLightning", "thunderAndLightningCount")
			elseif timer == 39 or timer == 35 then
				adderisDead = false
				startBatchTimer(self, timer, timerOverloadCD, timerExact, eventID, "overload", "overloadCount")
			elseif timer == 29 or timer == 25 then
				aspixDead = false
				startBatchTimer(self, timer, timerTempestWindsCD, timerExact, eventID, "tempestWinds", "tempestWindsCount")
			elseif timer == 1 then
				aspixDead = false
				startBatchTimer(self, timer, timerGaleForceCD, timerExact, eventID, "galeForce", "galeForceCount")
			elseif timer == 5 then
				--Resolve after a concurrent 12-second survivor marker, if any, has settled.
				self:TLBatchStart(timer, getFiveTimer, timerExact, eventID, nil, nil, batchTimerValues)
			elseif timer == 12 then
				self:TLBatchStart(timer, getTwelveTimer, timerExact, eventID, nil, nil, batchTimerValues)
			elseif bossJustDied and timer == 15 then
				aspixDead = true
				startBatchTimer(self, timer, timerOverloadCD, timerExact, eventID, "overload", "overloadCount")
			elseif bossJustDied and timer == 22 then
				aspixDead = true
				startBatchTimer(self, timer, timerThunderandLightningCD, timerExact, eventID, "thunderAndLightning", "thunderAndLightningCount")
			elseif timer == 19 then
				if not aspixDead then
					--Adderis died: Gale Force then Tempest Winds.
					if nextNineteenTimer == 1 then
						startTimer(self, timerGaleForceCD, timerExact, eventID, "galeForce", "galeForceCount")
					else
						startTimer(self, timerTempestWindsCD, timerExact, eventID, "tempestWinds", "tempestWindsCount")
					end
				elseif not adderisDead then
					--Aspix died: Thunder and Lightning then Overload.
					if nextNineteenTimer == 1 then
						startTimer(self, timerThunderandLightningCD, timerExact, eventID, "thunderAndLightning", "thunderAndLightningCount")
					else
						startTimer(self, timerOverloadCD, timerExact, eventID, "overload", "overloadCount")
					end
				end
				nextNineteenTimer = nextNineteenTimer % 2 + 1
			else
				return
			end
			return true
		end

		function mod:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
			if UnitExists("boss2") then
				boss2Seen = true
			else
				detectBossDeath()
			end
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
			if eventInfo.source ~= 0 then return end
			local eventID = eventInfo.id
			if C_EncounterTimeline.GetEventState(eventID) ~= 0 then return end
			--Blizzard can resend an active event with its remaining duration during an empowerment transfer.
			if not self:TLTrackActiveEvent(eventID) then return end
			detectBossDeath()
			local timerExact = eventInfo.duration
			local bossJustDied = bossDeathTime > 0 and GetTime() - bossDeathTime <= 1
			if not timersAll(self, math.floor(timerExact + 0.5), timerExact, eventID, bossJustDied) and not badStateDetected then
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
			if not eventID then return end
			local eventState = C_EncounterTimeline.GetEventState(eventID)
			if not eventState then return end
			if eventState == 1 and not transitionPaused then
				transitionPaused = true
				if attackingAdderis then
					attackingAdderis = false
					warnSwitchToAspix:Show()
					warnSwitchToAspix:Play("targetchange")
				else
					attackingAdderis = true
					warnSwitchToAdderis:Show()
					warnSwitchToAdderis:Play("targetchange")
				end
			elseif eventState == 0 then
				--The first resumed event ends the transfer batch and arms the next switch warning.
				transitionPaused = false
			end
			local batchTimer = self:TLBatchUntrack(eventID)
			if eventState == 1 and batchTimer == 45 then
				--A legitimate recurrence can pause before its queued start; it still owns a schedule slot.
				getFortyFiveTimer()
			end
			if eventState >= 2 then
				self:TLReleaseActiveEvent(eventID)
			end
			if eventState == 2 then
				local eventType, eventCount = self:TLCountFinish(eventID)
				if eventType and eventCount then
					if eventType == "thunderAndLightning" then
						warnThunderandLightning:Show(eventCount, "helpsoak")
					elseif eventType == "overload" and self:IsTank() then
						warnOverload:Show()
						warnOverload:Play("defensive")
					elseif eventType == "tempestWinds" then
						warnTempestWinds:Show(eventCount, "poolyou")
					elseif eventType == "galeForce" then
						warnGaleForce:Show(eventCount, "pushbackincoming")
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 263246 263371",
		"SPELL_AURA_REMOVED 263246 263371",
		"SPELL_CAST_START 263257 263318 263775 263234 263309 263365",
		"SPELL_CAST_SUCCESS 263371 263424 263425",
		"UNIT_DIED",
		"UNIT_SPELLCAST_SUCCEEDED boss1 boss2",
		"UNIT_TARGET_UNFILTERED"
	)

	--TODO, target scan/warn Gale Force target if possible
	--TODO, get a LONG pull so timer work can be actually figured out. VIDEO too
	--General
	local warnLightningShield			= mod:Warning({type = "target", spellId = 263246, color = 2, noFilter = true, voiceVersion = 2, legacyOption = "announce263246target"})

	mod:AddInfoFrameOption(263246, true)
	mod:AddSetIconOption("SetIconOnNoLit", 263246, true, 5, {8})
	--Aspix
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(18484))
	----Lighting
	--Regular Warnings
	local warnConduction				= mod:Warning({type = "target", spellId = 263371, color = 1, legacyOption = "announce263371target"})

	--Special Warnings
	local warnJolt					= mod:Warning({type = "interrupt", spellId = 263318, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn263318interrupt"})
	local warnConductionMoveAway			= mod:Warning({type = "moveaway", spellId = 263371, color = 3, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn263371moveaway"})
	local yellConduction				= mod:NewYell(263371)
	local yellConductionFades			= mod:NewShortFadesYell(263371)
	local warnStaticShock			= mod:Warning({type = "spell", spellId = 263257, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn263257spell"})

	local timerConductionCD				= mod:NewCDTimer(13, 263371, nil, nil, nil, 3)--NYI
	local timerStaticShockCD			= mod:NewCDTimer(13, 263257, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
	----Wind
	local warnGust					= mod:Warning({type = "interrupt", spellId = 263775, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn263775interrupt"})
	local warnGaleForce				= mod:Warning({type = "spell", spellId = 263776, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn263776spell"})

	local timerGaleForceCD				= mod:NewCDTimer(14.5, 263776, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)
	--Adderis
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(18485))
	----Lightning
	local warnPearlofThunder		= mod:Warning({type = "run", spellId = 263365, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn263365run"})

	local timerArcDashCD				= mod:NewCDTimer(23, 263424, nil, nil, nil, 3)
	----Wind
	local warnCycloneStrike			= mod:Warning({type = "you", spellId = 263573, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn263573you"})
	local warnCycloneStrikeOther	= mod:Warning({type = "dodge", spellId = 263573, color = 3, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn263573dodge"})
	local yellCycloneStrike				= mod:NewYell(263573)

	local timerArcingBladeCD			= mod:NewCDTimer(13.4, 263234, nil, nil, nil, 5, nil, DBM_COMMON_L.HEROIC_ICON)
	local timerCycloneStrikeCD			= mod:NewCDTimer(13.3, 263573, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)

	mod.vb.noLitShield = nil

	function mod:CycloneTarget(targetname)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnCycloneStrike:Show()
			warnCycloneStrike:Play("targetyou")
			yellCycloneStrike:Yell()
		else
			warnCycloneStrikeOther:Show()
			warnCycloneStrikeOther:Play("shockwave")
		end
	end

	function mod:OnCombatStart(delay)
		self.vb.noLitShield = nil
		--Adderis should be in winds, Aspix timers started by Lightning Shield buff
		timerCycloneStrikeCD:Start(8.5-delay)
		if not self:IsNormal() then
			timerArcingBladeCD:Start(7.3-delay)
		end
		--Aspix
	--	timerArcDashCD:Start(14-delay)--Can be used instantly on pull, so no timer
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(DBM_CORE_L.INFOFRAME_POWER)
			DBM.InfoFrame:Show(3, "enemypower", 10)
		end
	end

	function mod:OnCombatEnd()
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 263246 then--Lightning Shield
			warnLightningShield:Show(args.destName)
			warnLightningShield:Play("targetchange")
			local cid = self:GetCIDFromGUID(args.destGUID)
			--Start lightning timers and stop wind
			if cid == 133379 then--Adderis
				timerArcingBladeCD:Stop()
				timerCycloneStrikeCD:Stop()
				--timerArcDashCD:Start(11.2)
			elseif cid == 133944 then--Aspix
				timerConductionCD:Start(11.6)
				timerStaticShockCD:Start(20)
				if not self:IsNormal() then
					--No Doubt wrong
					timerGaleForceCD:Stop()
					timerGaleForceCD:Start(26)
				end
			end
		elseif spellId == 263371 then
			if args:IsPlayer() then
				warnConductionMoveAway:Show()
				warnConductionMoveAway:Play("runout")
				yellConduction:Yell()
				yellConductionFades:Countdown(5)
			else
				warnConduction:Show(args.destName)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 263246 then--Lightning Shield
			self.vb.noLitShield = args.destGUID
			local cid = self:GetCIDFromGUID(args.destGUID)
			--Start wind timers and stop lightning
			if cid == 133379 then--Adderis
				--timerArcDashCD:Stop()
				--timerCycloneStrikeCD:Start(2)
				if not self:IsNormal() then
					--timerArcingBladeCD:Start(2)
				end
			elseif cid == 133944 then--Aspix
				timerConductionCD:Stop()
				timerStaticShockCD:Stop()
			end
		elseif spellId == 263371 then
			if args:IsPlayer() then
				yellConductionFades:Cancel()
			end
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 263257 then
			warnStaticShock:Show()
			warnStaticShock:Play("aesoon")
			--timerStaticShockCD:Start()
		elseif spellId == 263318 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnJolt:Show(args.sourceName)
			warnJolt:Play("kickcast")
		elseif spellId == 263775 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnGust:Show(args.sourceName)
			warnGust:Play("kickcast")
		elseif spellId == 263234 then
			timerArcingBladeCD:Start()
		elseif spellId == 263309 then
			timerCycloneStrikeCD:Start()
			self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "CycloneTarget", 0.04, 16)--give 0.2 delay before scan start.
		elseif spellId == 263365 then
			warnPearlofThunder:Show()
			warnPearlofThunder:Play("justrun")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 263371 then
			--timerConductionCD:Start()
		elseif spellId == 263425 and self:AntiSpam(3, 1) then--263424?
			timerArcDashCD:Start()
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 133379 then--Adderis
			timerArcDashCD:Stop()
			timerCycloneStrikeCD:Stop()
			timerArcingBladeCD:Stop()
		elseif cid == 133944 then--Aspix
			timerConductionCD:Stop()
			timerStaticShockCD:Stop()
			timerGaleForceCD:Stop()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 263776 then--Gale Force
			warnGaleForce:Show()
			warnGaleForce:Play("specialsoon")
			timerGaleForceCD:Start()
		end
	end

	do
		local function TrySetTarget(self)
			if DBM:GetRaidRank() >= 1 then
				for uId in DBM:GetGroupMembers() do
					if UnitGUID(uId.."target") == self.vb.noLitShield then
						self.vb.noLitShield = nil
						local icon = GetRaidTargetIndex(uId)
						if not icon then
							self:SetIcon(uId.."target", 8)
							break
						end
					end
					if not (self.vb.noLitShield) then
						break
					end
				end
			end
		end

		function mod:UNIT_TARGET_UNFILTERED()
			if self.Options.SetIconOnNoLit and self.vb.noLitShield then
				TrySetTarget(self)
			end
		end
	end
end
