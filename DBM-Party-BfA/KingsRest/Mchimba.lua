local mod	= DBM:NewMod(2171, "DBM-Party-BfA", 3, 1041)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(134993)
mod:SetEncounterID(2142)
mod:SetZone(1762)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(267618, DBM_COMMON_L.DEBUFFS)--Drain Fluids --> Debuffs
	DBM:RegisterAltSpellName(267639, DBM_COMMON_L.POOLS)--Burn Corruption --> Pools
	DBM:RegisterAltSpellName(1312146, DBM_COMMON_L.AOEDAMAGE)--Awakening Slam --> AoE
	--Regular Warnings
	local warnDrainFluids				= mod:Warning({type = "count", spellId = 267618, color = 1, legacyOption = "announce267618count"})--Cast count for use in hardode only
	local warnBurnCorruption			= mod:Warning({type = "count", spellId = 267639, color = 1, legacyOption = "announce267639count"})--Cast count for use in hardode only

	--Special Warnings
	--local warnBurnCorruptionBlizzYou		= mod:Warning({type = "blizzyou", spellId = 1311956, color = 1, special = true, voiceVersion = 2, voice = "poolyou", legacyOption = "SpecWarn1311956blizzyou"})
	local warnEntomb				= mod:Warning({type = "blizztarget", spellId = 267702, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn267702blizztarget"})
	local warnAwakeningSlam			= mod:Warning({type = "count", spellId = 1312146, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1312146count"})

	local timerBurnCorruptionCD			= mod:NewCDCountTimer(0, 1311956, nil, nil, nil, 3)
	local timerDrainFluidsCD			= mod:NewCDCountTimer(0, 267618, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
	local timerEntombCD					= mod:NewCDCountTimer(0, 267702, nil, nil, nil, 3)
	local timerAwakeningSlamCD			= mod:NewCDCountTimer(0, 1312146, nil, nil, nil, 2)

	mod:AddAuraSoundOption(1311956, true, 1311956, 1, 1, "poolyou", 18, 0)--Burn Corruption (switch to ENCOUNTER_WARNING intercept if confirmed to have one)
	mod:AddAuraSoundOption(267618, true, 267618, 1, 1, "debuffyou", 17, 0)--Drain Fluids

	mod.vb.burnCorruptionCount = 0
	mod.vb.drainFluidsCount = 0
	mod.vb.entombCount = 0
	mod.vb.awakeningSlamCount = 0
	local badStateDetected = false
	local thirtyTimerCycle = {
		"awakeningSlam",
		"burnCorruption",
		"burnCorruption",
	}
	local nextThirtyTimer = 1
	local batchTimerValues = {
		[5] = true,
		[20] = true,
		[30] = true,
		[32] = true,
		[60] = true,
	}

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnBurnCorruptionBlizzYou:SetAlert(878, "poolyou", 18, 2, 0)
			warnEntomb:SetAlert(879, "targetchange", 2, 3, 0)
			warnAwakeningSlam:SetAlert(973, "aesoon", 2, 2)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerBurnCorruptionCD:SetTimeline(878, onlyColor)
		timerDrainFluidsCD:SetTimeline(880, onlyColor)
		timerEntombCD:SetTimeline(879, onlyColor)
		timerAwakeningSlamCD:SetTimeline(973, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self:TLBatchReset()
		self.vb.burnCorruptionCount = 1
		self.vb.drainFluidsCount = 1
		self.vb.entombCount = 1
		self.vb.awakeningSlamCount = 1
		nextThirtyTimer = 1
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
		self:TLBatchReset()
		self:UnregisterShortTermEvents()
	end

	do
		local function resolveThirtyTimer()
			local eventType = thirtyTimerCycle[nextThirtyTimer]
			nextThirtyTimer = nextThirtyTimer % #thirtyTimerCycle + 1
			if eventType == "awakeningSlam" then
				return timerAwakeningSlamCD, eventType, "awakeningSlamCount"
			end
			return timerBurnCorruptionCD, eventType, "burnCorruptionCount"
		end

		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
			--Confirmed against the 12.1 M+ PTR pull.
			--102-second Awakening Slam and 63-second Entomb placeholders pause then cancel instead of completing.
			if timer == 102 or timer == 63 then
				return true
			end
			if timer == 20 then
				self:TLBatchStart(timer, timerBurnCorruptionCD, timerExact, eventID, "burnCorruption", "burnCorruptionCount", batchTimerValues)
			elseif timer == 5 or timer == 32 then
				self:TLBatchStart(timer, timerDrainFluidsCD, timerExact, eventID, "drainFluids", "drainFluidsCount", batchTimerValues)
			elseif timer == 60 then
				self:TLBatchStart(timer, timerEntombCD, timerExact, eventID, "entomb", "entombCount", batchTimerValues)
			elseif timer == 30 then
				--The live 30-second sequence is Awakening Slam, Burn Corruption, Burn Corruption.
				--Resolve after the batch window so canceled duplicates do not advance this cycle.
				self:TLBatchStart(timer, resolveThirtyTimer, timerExact, eventID, "deferred", nil, batchTimerValues)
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
			if not eventID then return end
			local eventState = C_EncounterTimeline.GetEventState(eventID)
			self:TLBatchUntrack(eventID)
			if not eventState then return end
			if eventState == 2 then
				local eventType, eventCount = self:TLCountFinish(eventID)
				if eventType == "burnCorruption" and eventCount then
					warnBurnCorruption:Show(eventCount)
				elseif eventType == "drainFluids" and eventCount then
					warnDrainFluids:Show(eventCount)
				elseif eventType == "entomb" and eventCount then
					warnEntomb:Show(eventCount, "targetchange")
				elseif eventType == "awakeningSlam" and eventCount then
					warnAwakeningSlam:Show(eventCount)
					warnAwakeningSlam:Play("aesoon")
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 267618 267702",
		"SPELL_AURA_REMOVED 267702",
		"SPELL_CAST_START 267639 267763 267702",
		"SPELL_CAST_SUCCESS 267618",
		"SPELL_PERIODIC_DAMAGE 267874",
		"SPELL_PERIODIC_MISSED 267874",
		"CHAT_MSG_RAID_BOSS_EMOTE"
	)

	local warnBurnCorruption		= mod:Warning({type = "run", spellId = 267639, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn267639run"})
	local warnDrainFluidsYou			= mod:Warning({type = "you", spellId = 267618, color = 1, special = true, optionVersion = 2, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn267618you2"})
	local warnDrainFluidsTarget		= mod:Warning({type = "target", spellId = 267618, color = 1, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "healfull", legacyOption = "SpecWarn267618target"})
	local warnEntomb				= mod:Warning({type = "you", spellId = 267702, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn267702you"})
	local yellEntomb					= mod:NewYell(267702)
	local warnEntombOther			= mod:Warning({type = "switch", spellId = 267702, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn267702switch"})
	local warnWretchedDischarge		= mod:Warning({type = "interrupt", spellId = 267763, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn267763interrupt"})
	local warnGTFO					= mod:Warning({type = "gtfo", spellId = 267874, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn267874gtfo"})

	local timerBurnCorruptionCD			= mod:NewCDTimer(15.5, 267639, nil, "Melee", nil, 2, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.DEADLY_ICON)
	local timerDrainFluidsCD			= mod:NewCDTimer(16.8, 267618, nil, nil, nil, 3)
	local timerEntombCD					= mod:NewCDTimer(60, 267702, nil, nil, nil, 3)


	function mod:OnCombatStart(delay)
		timerBurnCorruptionCD:Start(10.8-delay)
		timerDrainFluidsCD:Start(17.6-delay)--SUCCESS
		timerEntombCD:Start(26.5-delay)
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 267618 then
			if args:IsPlayer() then
				warnDrainFluidsYou:Show()
				warnDrainFluidsYou:Play("targetyou")
			else
				warnDrainFluidsTarget:Show(args.destName)
				warnDrainFluidsTarget:Play("healfull")
			end
		elseif spellId == 267702 then
			--Boss stops casting stuff and opens tombs until phase ends
			timerBurnCorruptionCD:Stop()
			timerDrainFluidsCD:Stop()
			timerEntombCD:Stop()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 267702 then
			--Resume normal boss behavior
			timerBurnCorruptionCD:Start(10)
			timerDrainFluidsCD:Start(17)--SUCCESS
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 267639 then
			warnBurnCorruption:Show()
			warnBurnCorruption:Play("justrun")
			timerBurnCorruptionCD:Start()
		elseif spellId == 267763 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnWretchedDischarge:Show(args.sourceName)
			warnWretchedDischarge:Play("kickcast")
		elseif spellId == 267702 then
			timerEntombCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 267618 and self:AntiSpam(3, 1) then
			timerDrainFluidsCD:Start()
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
		if spellId == 267874 and destGUID == UnitGUID("player") and self:AntiSpam(2, 4) then
			warnGTFO:Show()
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg, _, _, _, targetname)
		if msg:find("spell:267702") then
			if targetname and self:AntiSpam(5, targetname) then
				if targetname == UnitName("player") then
					warnEntomb:Show()
					warnEntomb:Play("targetyou")
					yellEntomb:Yell()
				else
					warnEntombOther:Show()
					warnEntombOther:Play("targetchange")
				end
			end
		end
	end
end
