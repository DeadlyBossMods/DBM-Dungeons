local mod	= DBM:NewMod(2661, "DBM-Party-Midnight", 3, 1300)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(231863)
mod:SetEncounterID(3072)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2811)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--Regular Warnings
local warnRunicMark						= mod:Warning({type = "count", spellId = 1225787, color = 2, legacyOption = "announce1225787count"})

--Special Warnings
local warnSuppressionZone			= mod:Warning({type = "count", spellId = 1224903, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1224903count"})
local warnHasteningWard				= mod:Warning({type = "count", spellId = 1248689, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn1248689count"})
local warnWaveOfSilence				= mod:Warning({type = "count", spellId = 1225193, color = 2, special = true, voiceVersion = 15, voice = "findshield", legacyOption = "SpecWarn1225193count"})
local warnRunicMarkBlizzYou					= mod:Warning({type = "blizzyou", spellId = 1225787, color = 1, special = true, voiceVersion = 17, voice = "debuffyou", legacyOption = "SpecWarn1225787blizzyou"})

local timerSuppressionZoneCD			= mod:NewCDCountTimer(20.5, 1224903, nil, nil, nil, 3)
local timerHasteningWardCD				= mod:NewCDCountTimer(20.5, 1248689, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON..DBM_COMMON_L.TANK_ICON)
local timerRunicMarkCD					= mod:NewCDCountTimer(20.5, 1225787, nil, nil, nil, 3)
local timerWaveOfSilenceCD				= mod:NewCDCountTimer(20.5, 1225193, nil, nil, nil, 2, nil, DBM_COMMON_L.IMPORTANT_ICON)

--mod:AddAuraSoundOption({1225787,1225792}, true, 1225787, 1, 1, "scatter", 2)--Runic Mark (handled by ENCOUNTER_WARNING intercept)
--mod:AddAuraSoundOption(1225135, true, 1224903, 1, 1, "placeholder", 2)--Feedback (Suppression Zone)
--mod:AddAuraSoundOption(1246446, true, 1224903, 1, 1, "placeholder", 2)--Null Reaction (Suppression Zone)

local badStateDetected = DBM:GetTOC() >= 120200--Set to false for 12.2 when hardcoded routing is supported

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		warnSuppressionZone:SetAlert(93, "watchstep", 2)
		warnHasteningWard:SetAlert(94, "dispelboss", 2)
		warnWaveOfSilence:SetAlert(96, "findshield", 15)
		warnRunicMarkBlizzYou:SetAlert(95, "debuffyou", 17, 2, 0)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerSuppressionZoneCD:SetTimeline(93, onlyColor)
	timerHasteningWardCD:SetTimeline(94, onlyColor)
	timerRunicMarkCD:SetTimeline({95, 513}, onlyColor)
	timerWaveOfSilenceCD:SetTimeline(96, onlyColor)
end

if DBM:GetTOC() >= 120200 then
	function mod:OnLimitedCombatStart()
		setFallback(self)
	end
else
	mod.vb.zoneCount = 0
	mod.vb.wardCount = 0
	mod.vb.markCount = 0
	mod.vb.waveCount = 0
	local lastRunicMarkDuration = 0

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.zoneCount = 1
		self.vb.wardCount = 1
		self.vb.markCount = 1
		self.vb.waveCount = 1
		lastRunicMarkDuration = 0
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
		lastRunicMarkDuration = 0
		self:UnregisterShortTermEvents()
	end

	do
		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
			--Logic confirmed against M+ logs. Cycle opener: Runic Mark(7)/Suppression Zone(17)/Hastening Ward(26)/Wave of Silence(51), then recurring Runic Mark(29). Bars >60 are placeholders always canceled.
			if timer > 80 then return end--Placeholder bars, always canceled
			if timer == 7 or timer == 29 then--Runic Mark (7 = cycle opener, 29 = second cast. Repeating)
				if timer == lastRunicMarkDuration then
					return -- It alternates 7/29; duplicate duration (the second 29) is bad timeline data.
				end
				lastRunicMarkDuration = timer
				timerRunicMarkCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "mark", "markCount"))
			elseif timer == 17 then--Suppression Zone
				timerSuppressionZoneCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "zone", "zoneCount"))
			elseif timer == 26 then--Hastening Ward
				timerHasteningWardCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "ward", "wardCount"))
			elseif timer == 51 then--Wave of Silence
				timerWaveOfSilenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "wave", "waveCount"))
			else--Reached end of chain without finding a valid timer, this means hardcode mod has failed, so we need to disable hardcoded features and fall back to blizz API
				badStateDetected = true
				self:ResumeBlizzardAPI()
				self:UnregisterShortTermEvents()
				setFallback(self)
				DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
			end
		end

		--Note, bar state changing and canceling is handled by core
		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
			if eventInfo.source ~= 0 then return end
			local eventID = eventInfo.id
			local timerExact = eventInfo.duration
			local timer = math.floor(timerExact + 0.5)
			if not badStateDetected then
				timersAll(self, timer, timerExact, eventID)
			end
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
			local eventState, eventType, eventCount = self:TLHandleStateChanged(eventID)
			if eventState == 2 then
				if eventType and eventCount then
					if eventType == "mark" then
						warnRunicMark:Show(eventCount)
						warnRunicMarkBlizzYou:Show(eventCount, "debuffyou")
					elseif eventType == "zone" then
						warnSuppressionZone:Show(eventCount)
						warnSuppressionZone:Play("watchstep")
					elseif eventType == "ward" then
						warnHasteningWard:Show(eventCount)
						warnHasteningWard:Play("dispelboss")
					elseif eventType == "wave" then
						warnWaveOfSilence:Show(eventCount)
						warnWaveOfSilence:Play("findshield")
					end
				end
			end
		end
	end
end
