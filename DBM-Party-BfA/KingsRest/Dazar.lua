local mod	= DBM:NewMod(2172, "DBM-Party-BfA", 3, 1041)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(136160)
mod:SetEncounterID(2143)
mod:SetZone(1762)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(269369, DBM_COMMON_L.INTERRUPT)--Deadly Roar --> Interrupt
	DBM:RegisterAltSpellName(268586, DBM_COMMON_L.TANKBUSTER)--Blade Combo --> Tank Buster
	DBM:RegisterAltSpellName(1303267, DBM_COMMON_L.AOEDAMAGE)--Gilded Destruction --> AoE Damage
	DBM:RegisterAltSpellName(1303327, DBM_COMMON_L.SPREADDEBUFFS)--Quaking Leap --> Spread Debuffs
	DBM:RegisterAltSpellName(1303115, DBM_COMMON_L.SPREADDEBUFFS)--Aerial Smash --> Spread Debuffs
	--Hardcode Note. Boss phases at 80% health and changes attack pattern. Signal for this is hunting leap being canceled (replaced by quaking leap in stage 2)
	--Regular Warnings
	local warnAerialSmash				= mod:Warning({type = "count", spellId = 1303115, color = 2, legacyOption = "announce1303115count"})--Upgrade to generic special warning if aura sound doesn't work
	local warnHuntingLeap				= mod:Warning({type = "count", spellId = 269230, color = 2, legacyOption = "announce269230count"})--Upgrade to generic special warning if aura sound doesn't work
	local warnSavageMaul				= mod:Warning({type = "count", spellId = 1303488, color = 2, legacyOption = "announce1303488count"})--Upgrade to generic special warning if aura sound doesn't work

	--Special Warnings
	local warnBladeCombo			= mod:Warning({type = "defensive", spellId = 268586, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn268586defensive"})
	local warnGildedDestruction		= mod:Warning({type = "count", spellId = 1303267, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1303267count"})
	local warnDeadlyRoar			= mod:Warning({type = "count", spellId = 269369, color = 2, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn269369count"})
	local warnQuakingLeap			= mod:Warning({type = "blizzyou", spellId = 1303327, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn1303327blizzyou"})

	local timerAerialSmashCD			= mod:NewCDCountTimer(0, 1303115, nil, nil, nil, 3)
	local timerBladeComboCD				= mod:NewCDCountTimer(0, 268586, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerGildedDestructionCD		= mod:NewCDCountTimer(0, 1303267, nil, nil, nil, 2)
	local timerHuntingLeapCD			= mod:NewCDCountTimer(0, 269230, nil, nil, nil, 3)
	local timerDeadlyRoarCD				= mod:NewCDCountTimer(0, 269369, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerQuakingLeapCD			= mod:NewCDCountTimer(0, 1303327, nil, nil, nil, 3)
	local timerSavageMaulCD				= mod:NewCDCountTimer(0, 1303488, nil, nil, nil, 3)

	mod:AddAuraSoundOption(1303101, nil, 1303115, 1, 1, "runout", 2, 0)--Aerial Smash (iffy, it wasn't in combat log)
	mod:AddAuraSoundOption(1303039, nil, 269230, 1, 3, "bleedyou", 19, 0)--Hunting Leap

	mod.vb.aerialSmashCount = 0
	mod.vb.bladeComboCount = 0
	mod.vb.gildedDestructionCount = 0
	mod.vb.huntingLeapCount = 0
	mod.vb.deadlyRoarCount = 0
	mod.vb.quakingLeapCount = 0
	mod.vb.savageMaulCount = 0
	--The 10-second bucket repeats Hunting Leap, then Deathly Roar; stage 2 contains both.
	local nextTenIsHuntingLeap = true
	local badStateDetected = false
	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			if self:IsTank() then
				warnBladeCombo:SetAlert(832, "defensive", 2, 2)
			end
			warnGildedDestruction:SetAlert(833, "aesoon", 2, 2)
			warnDeadlyRoar:SetAlert(835, "fearsoon", 2, 2)
			warnQuakingLeap:SetAlert(836, "scatter", 2, 2)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerAerialSmashCD:SetTimeline(831, onlyColor)
		timerBladeComboCD:SetTimeline(832, onlyColor)
		timerGildedDestructionCD:SetTimeline(833, onlyColor)
		timerHuntingLeapCD:SetTimeline(834, onlyColor)
		timerDeadlyRoarCD:SetTimeline(835, onlyColor)
		timerQuakingLeapCD:SetTimeline(836, onlyColor)
		timerSavageMaulCD:SetTimeline(837, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self:TLActiveEventReset()
		self:SetStage(1)
		self.vb.aerialSmashCount = 1
		self.vb.bladeComboCount = 1
		self.vb.gildedDestructionCount = 1
		self.vb.huntingLeapCount = 1
		self.vb.deadlyRoarCount = 1
		self.vb.quakingLeapCount = 1
		self.vb.savageMaulCount = 1
		nextTenIsHuntingLeap = true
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
		self:TLActiveEventReset()
		nextTenIsHuntingLeap = true
		self:UnregisterShortTermEvents()
	end

	do
		local function QuakingLeapCheck(self, eventCount)
			warnQuakingLeap:Show(eventCount, "scatter", 3)
		end

		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
			--Confirmed against the 12.1 M+ PTR pull.
			if timer == 15 then
				timerAerialSmashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "aerialSmash", "aerialSmashCount"))
			elseif timer == 23 or timer == 38 then
				timerBladeComboCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "bladeCombo", "bladeComboCount"))
			elseif timer == 30 or timer == 24 then
				timerGildedDestructionCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gildedDestruction", "gildedDestructionCount"))
			elseif timer == 8 or timer == 28 then
				timerHuntingLeapCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "huntingLeap", "huntingLeapCount"))
			elseif timer == 10 then
				--All 12.1 M+ pulls alternate the ambiguous 10-second bucket: Hunting Leap, then Deathly Roar.
				if nextTenIsHuntingLeap then
					timerHuntingLeapCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "huntingLeap", "huntingLeapCount"))
				else
					timerDeadlyRoarCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deadlyRoar", "deadlyRoarCount"))
				end
				nextTenIsHuntingLeap = not nextTenIsHuntingLeap
			elseif timer == 14 then
				timerDeadlyRoarCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deadlyRoar", "deadlyRoarCount"))
			elseif timer == 9 then
				local eventCount = self:TLCountStart(eventID, "quakingLeap", "quakingLeapCount")
				timerQuakingLeapCD:TLStart(timerExact, eventID, eventCount)
				--The bar is correct, but state 2 is about 4.5 seconds late; arm the ENCOUNTER_WARNING intercept one second before expiry.
				self:Schedule(timerExact - 1, QuakingLeapCheck, self, eventCount)
			elseif timer == 36 then
				timerSavageMaulCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "savageMaul", "savageMaulCount"))
			else
				return
			end
			return true
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
			if eventInfo.source ~= 0 then return end
			local eventID = eventInfo.id
			if C_EncounterTimeline.GetEventState(eventID) ~= 0 then return end
			--Blizzard can resend a still-active event ID with its remaining duration.
			--Keep the original routing until its state transition releases this ID.
			if not self:TLTrackActiveEvent(eventID) then return end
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
			if not eventID then return end
			local eventState = C_EncounterTimeline.GetEventState(eventID)
			if not eventState then return end
			if eventState >= 2 then
				self:TLReleaseActiveEvent(eventID)
			end
			if eventState == 2 then
				local eventType, eventCount = self:TLCountFinish(eventID)
				if eventType == "aerialSmash" and eventCount then
					warnAerialSmash:Show(eventCount)
				elseif eventType == "bladeCombo" then
					if self:IsTanking("player", "boss1", nil, true) then
						warnBladeCombo:Show()
						warnBladeCombo:Play("defensive")
					end
				elseif eventType == "gildedDestruction" and eventCount then
					warnGildedDestruction:Show(eventCount)
					warnGildedDestruction:Play("aesoon")
				elseif eventType == "huntingLeap" and eventCount then
					warnHuntingLeap:Show(eventCount)
				elseif eventType == "deadlyRoar" and eventCount then
					warnDeadlyRoar:Show(eventCount)
					warnDeadlyRoar:Play("kickcast")
				elseif eventType == "savageMaul" and eventCount then
					warnSavageMaul:Show(eventCount)
				end
			elseif eventState == 3 then
				local eventType = self:TLCountCancel(eventID)
				if eventType == "quakingLeap" then
					self:Unschedule(QuakingLeapCheck)
				elseif eventType == "huntingLeap" and not self:GetStage(2) then
					self:SetStage(2)
				end
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 268403 268932 268586 269369",
		"SPELL_CAST_SUCCESS 269231",
		"UNIT_DIED",
		"INSTANCE_ENCOUNTER_ENGAGE_UNIT",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--(ability.id = 268932 or ability.id = 268403 or ability.id = 268586) and type = "begincast"
	--TODO:  pull:12.0, 42.3, 19.7, 23.2 (wtf?)
	--Regular Warnings
	local warnGaleSlash					= mod:Warning({type = "spell", spellId = 268403, color = 1, legacyOption = "announce268403spell"})
	local warnQuakingLeap				= mod:Warning({type = "target", spellId = 268932, color = 1, legacyOption = "announce268932target"})

	--Special Warnings
	local warnQuakingLeapYou			= mod:Warning({type = "you", spellId = 268932, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn268932you"})
	local yellQuakingLeap				= mod:NewYell(268932)
	local warnBladeCombo			= mod:Warning({type = "defensive", spellId = 268586, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn268586defensive"})
	local warnImpalingSpear			= mod:Warning({type = "dodge", spellId = 268796, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn268796dodge"})
	----ADDS
	local warnHuntingLeapYou			= mod:Warning({type = "you", spellId = 269231, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn269231you"})
	local yellHuntingLeap				= mod:NewYell(269231)
	local warnDeadlyRoar			= mod:Warning({type = "spell", spellId = 269369, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn269369spell"})
	--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 238028, color = 1, special = true, voiceVersion = 8})

	local timerGaleSlashCD				= mod:NewCDTimer(13, 268403, nil, nil, nil, 3)
	local timerQuakingLeapCD			= mod:NewCDTimer(19.3, 268932, nil, nil, nil, 3)
	local timerBladeComboCD				= mod:NewCDTimer(14.5, 268586, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	--Adds
	local timerHuntingLeapCD			= mod:NewCDTimer(12.8, 269231, nil, nil, nil, 3)
	local timerDeathlyRoarCD			= mod:NewCDTimer(13.6, 269369, nil, nil, nil, 2)


	local seenMobs = {}

	--Handles the ICD that Boss triggers on other abilities
	local function updateAllTimers(_, ICD)
		DBM:Debug("updateAllTimers running", 3)
		if timerGaleSlashCD:GetRemaining() < ICD then
			local elapsed, total = timerGaleSlashCD:GetTime()
			local extend = ICD - (total-elapsed)
			DBM:Debug("timerGaleSlashCD extended by: "..extend, 2)
			timerGaleSlashCD:Stop()
			timerGaleSlashCD:Update(elapsed, total+extend)
		end
		if timerQuakingLeapCD:GetRemaining() < ICD then
			local elapsed, total = timerQuakingLeapCD:GetTime()
			local extend = ICD - (total-elapsed)
			DBM:Debug("timerQuakingLeapCD extended by: "..extend, 2)
			timerQuakingLeapCD:Stop()
			timerQuakingLeapCD:Update(elapsed, total+extend)
		end
		if timerBladeComboCD:GetRemaining() < ICD then
			local elapsed, total = timerBladeComboCD:GetTime()
			local extend = ICD - (total-elapsed)
			DBM:Debug("timerBladeComboCD extended by: "..extend, 2)
			timerBladeComboCD:Stop()
			timerBladeComboCD:Update(elapsed, total+extend)
		end
	end

	function mod:LeapTarget(targetname)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnQuakingLeapYou:Show()
			warnQuakingLeapYou:Play("targetyou")
			yellQuakingLeap:Yell()
		else
			warnQuakingLeap:Show(targetname)
		end
	end

	function mod:OnCombatStart(delay)
		timerGaleSlashCD:Start(8.4-delay)
		timerQuakingLeapCD:Start(12-delay)
		timerBladeComboCD:Start(18-delay)
	end

	function mod:OnCombatEnd()
		table.wipe(seenMobs)

	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 268403 then
			warnGaleSlash:Show()
			timerGaleSlashCD:Start()
			--updateAllTimers(self, 4.5)--Not confirmed
		elseif spellId == 268932 then
			timerQuakingLeapCD:Stop()
			timerQuakingLeapCD:Start()
			self:BossTargetScanner(args.sourceGUID, "LeapTarget", 0.05, 12, true)--0.2 seconds faster than emote still
			updateAllTimers(self, 4.5)
		elseif spellId == 268586 then
			if self:IsTanking("player", "boss1", nil, true) and self:AntiSpam(3, 1) then
				warnBladeCombo:Show()
				warnBladeCombo:Play("defensive")
			end
			timerBladeComboCD:Stop()
			timerBladeComboCD:Start()
			updateAllTimers(self, 5)
		elseif spellId == 269369 then
			warnDeadlyRoar:Show()
			warnDeadlyRoar:Play("fearsoon")
			timerDeathlyRoarCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 269231 then
			if args:IsPlayer() then
				warnHuntingLeapYou:Show()
				warnHuntingLeapYou:Play("runaway")
				yellHuntingLeap:Yell()
			end
			timerHuntingLeapCD:Start()
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 136984 then--Reban
			timerHuntingLeapCD:Stop()
		elseif cid == 136976 then--T'zala
			timerDeathlyRoarCD:Stop()
		end
	end

	function mod:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
		for i = 1, 3 do
			local unitID = "boss"..i
			local GUID = UnitGUID(unitID)
			if GUID and not seenMobs[GUID] then
				seenMobs[GUID] = true
				local cid = self:GetCIDFromGUID(GUID)
				if cid == 136984 then--Reban
					timerHuntingLeapCD:Start(5)
				elseif cid == 136976 then--T'zala
					timerDeathlyRoarCD:Start(8)
				end
			end
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 269377 then--Spokey Pattern Controller
			warnImpalingSpear:Show()
			warnImpalingSpear:Play("watchstep")
		end
	end
end
