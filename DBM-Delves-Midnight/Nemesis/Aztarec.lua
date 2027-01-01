local mod	= DBM:NewMod("Aztarec", "DBM-Delves-Midnight", 1)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,mythic"
mod.soloChallenge = true

mod:SetRevision("@file-date-integer@")
--mod:SetCreatureID(244752)--Not known which 2 are nemesis boss yet and which 2 are random spawns
mod:SetEncounterID(3508, 3525)
mod:SetHotfixNoticeRev(20250220000000)
mod:SetMinSyncRevision(20250220000000)
mod:SetZone(3079)

mod:RegisterCombat("combat")

--UNIT events always used even in non hardcode, no ambiguity to them
mod:RegisterSafeEventsInCombat(
	"UNIT_SPELLCAST_CHANNEL_START boss1",
	"UNIT_SPELLCAST_CHANNEL_STOP boss1",
	"UNIT_SPELLCAST_START boss1"
)

DBM:RegisterAltSpellName(1294963, DBM_COMMON_L.INTERRUPT)--Soul Extinction
DBM:RegisterAltSpellName(1293825, DBM_COMMON_L.TANKBUSTER)
DBM:RegisterAltSpellName(1293824, DBM_COMMON_L.DEBUFF)

--Regular Warnings
local warnVoidToxin							= mod:Warning({type = "count", spellId = 1293824, color = 1, legacyOption = "announce1293824count"})--Hardcode Only
local warnEchoCast							= mod:Warning({type = "count", spellId = 1288125, color = 2, legacyOption = "announce1288125count"})

--Special Warnings
--Memory Game/intermission
local warnSermonofUlatek				= mod:Warning({type = "count", spellId = 1309375, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn1309375count"})
local warnEchoofUlatek					= mod:Warning({type = "begincount", spellId = 1288125, color = 2, special = true, voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn1288125count"})

--reg Abilities
local warnNoxiousBile					= mod:Warning({type = "dodgecount", spellId = 1291555, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn1291555dodgecount"})
local warnSerpentsStrike				= mod:Warning({type = "defensive", spellId = 1293825, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1293825defensive"})
local warnSoulExtinction				= mod:Warning({type = "interruptcount", spellId = 1294963, color = 3, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1294963interruptcount"})
local warnVenomStorm					= mod:Warning({type = "dodgecount", spellId = 1309418, color = 2, special = true, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn1309418dodgecount"})

--All bars need allow double because on mythic difficulty boss clones itself and abilities for clone AND boss both have own bars
local timerNoxiousBileCD					= mod:NewCDCountTimer("d20.5", 1291555, nil, nil, nil, 3)
local timerVoidToxinCD						= mod:NewCDCountTimer("d20.5", 1293824, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
local timerSerpentsStrikeCD					= mod:NewCDCountTimer("d20.5", 1293825, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerSoulExtinctionCD					= mod:NewCDCountTimer("d20.5", 1294963, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerVenomStormCD						= mod:NewCDCountTimer("d20.5", 1309418, nil, nil, nil, 3)

mod:AddAuraSoundOption(1298887, true, 1298887, 1, 2, "watchfeet", 8, 0)

local badStateDetected = false
local timelineEvents = {}

mod.vb.sermonCount = 0
mod.vb.echoFinished = true
mod.vb.echoCount = 1
mod.vb.noxiousBileCount = 0
mod.vb.voidToxinCount = 0
mod.vb.serpentsStrikeCount = 0
mod.vb.soulExtinctionCount = 0
mod.vb.venomStormCount = 0
mod.vb.expectedWaves = 5

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	--Blizz API fallbacks
	if not dontSetAlerts then
		warnNoxiousBile:SetAlert({978, 983}, "frontal", 15, 2)
		warnVoidToxin:SetAlert({979, 984}, "incomingdebuff", 15, 2)
		warnSerpentsStrike:SetAlert({980, 985}, "defensive", 2, 2)
		warnSoulExtinction:SetAlert({981, 986}, "kickcast", 2, 2)
		warnVenomStorm:SetAlert({982, 987}, "watchwave", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerNoxiousBileCD:SetTimeline({978, 983}, onlyColor)
	timerVoidToxinCD:SetTimeline({979, 984}, onlyColor)
	timerSerpentsStrikeCD:SetTimeline({980, 985}, onlyColor)
	timerSoulExtinctionCD:SetTimeline({981, 986}, onlyColor)
	timerVenomStormCD:SetTimeline({982, 987}, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	timelineEvents = {}
	self.vb.echoFinished = true
	self.vb.echoCount = 1
	self.vb.sermonCount = 0
	self.vb.noxiousBileCount = 1
	self.vb.voidToxinCount = 1
	self.vb.serpentsStrikeCount = 1
	self.vb.soulExtinctionCount = 1
	self.vb.venomStormCount = 1
	self.vb.expectedWaves = 5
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
	--Not known yet
	--if self:IsMythic() then
	--	self:SetCreatureID(252892)
	--else
	--	self:SetCreatureID(244752)
	--end
end

function mod:OnCombatEnd()
	self:TLCountReset()
	timelineEvents = {}
	self:UnregisterShortTermEvents()
end

function mod:UNIT_SPELLCAST_CHANNEL_START()
	self.vb.sermonCount = self.vb.sermonCount + 1
	warnSermonofUlatek:Show(self.vb.sermonCount)
	warnSermonofUlatek:Play("phasechange")
	if self.vb.sermonCount == 1 then
		self.vb.expectedWaves = self:IsMythic() and 5 or 3
	elseif self.vb.sermonCount == 2 then
		self.vb.expectedWaves = self:IsMythic() and 6 or 4
	else
		self.vb.expectedWaves = self:IsMythic() and 7 or 5
	end
	self.vb.echoFinished = false
	self.vb.echoCount = 0
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP()
	warnEchoofUlatek:Show(self.vb.sermonCount)
	warnEchoofUlatek:Play("stilldanger")
end

--Needs more work, it's not a fixed count
function mod:UNIT_SPELLCAST_START()
	if not self.vb.echoFinished then
		self.vb.echoCount = self.vb.echoCount + 1
		warnEchoCast:Show(self.vb.echoCount .. "/" .. self.vb.expectedWaves)
		if self.vb.echoCount == self.vb.expectedWaves then
			self.vb.echoFinished = true
		end
	end
end

do
	---@param self DBMMod
	local function failHardcode(self)
		badStateDetected = true
		if DBM.Options.IgnoreBlizzAPI then
			DBM.Options.IgnoreBlizzAPI = false
			DBM:FireEvent("DBM_ResumeBlizzAPI")
		end
		self:UnregisterShortTermEvents()
		setFallback(self)
		DBM:Debug("|cffff0000Aztarec: Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, nil, nil, true)
	end

	---@param self DBMMod
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timerExact, eventID)
		--These buckets cover the observed Monk and Shadow Priest role variants.
		--Timings are role-specific; Mythic clones can create parallel same-ability bars, so route solely by duration.
		if self:IsRoundedTimer(timerExact, 15, 0.6)
			or self:IsRoundedTimer(timerExact, 17.5, 0.24) then
			local count = self:TLCountStart(eventID, "serpentsStrike", "serpentsStrikeCount")
			timerSerpentsStrikeCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "serpentsStrike", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 18, 0.24)
			or self:IsRoundedTimer(timerExact, 20, 0.24)
			or self:IsRoundedTimer(timerExact, 20.42, 0.02)
			or self:IsRoundedTimer(timerExact, 35.5, 0.75) then
			local count = self:TLCountStart(eventID, "soulExtinction", "soulExtinctionCount")
			timerSoulExtinctionCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "soulExtinction", timer = timerExact, startedAt = GetTime()}
		elseif not self:IsMythic() and self:IsRoundedTimer(timerExact, 20.5, 0.2) then
			local count = self:TLCountStart(eventID, "soulExtinction", "soulExtinctionCount")
			timerSoulExtinctionCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "soulExtinction", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 6, 0.5) then
			local count = self:TLCountStart(eventID, "noxiousBile", "noxiousBileCount")
			timerNoxiousBileCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "noxiousBile", timer = timerExact, startedAt = GetTime()}
		elseif (not self:IsMythic() and self:IsRoundedTimer(timerExact, 21, 0.31))
			or (self:IsMythic() and self:IsRoundedTimer(timerExact, 20.75, 0.3)) then
			local count = self:TLCountStart(eventID, "noxiousBile", "noxiousBileCount")
			timerNoxiousBileCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "noxiousBile", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 10, 0.5) then
			local count = self:TLCountStart(eventID, "voidToxin", "voidToxinCount")
			timerVoidToxinCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "voidToxin", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 21.5, 0.05) then
			local count = self:TLCountStart(eventID, "voidToxin", "voidToxinCount")
			timerVoidToxinCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "voidToxin", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 21.63, 0.01) then
			local count = self:TLCountStart(eventID, "noxiousBile", "noxiousBileCount")
			timerNoxiousBileCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "noxiousBile", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 21.65, 0.2) then
			local count = self:TLCountStart(eventID, "voidToxin", "voidToxinCount")
			timerVoidToxinCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "voidToxin", timer = timerExact, startedAt = GetTime()}
		elseif self:IsRoundedTimer(timerExact, 23, 0.5)
			or self:IsRoundedTimer(timerExact, 25.65, 0.5)
			or self:IsRoundedTimer(timerExact, 28.575, 0.5)
			or self:IsRoundedTimer(timerExact, 31.5, 0.6) then
			local count = self:TLCountStart(eventID, "venomStorm", "venomStormCount")
			timerVenomStormCD:TLStart(timerExact, eventID, count)
			timelineEvents[eventID] = {eventType = "venomStorm", timer = timerExact, startedAt = GetTime()}
		else--Hardcode failed; disable and fall back to Blizzard API
			failHardcode(self)
		end
	end

	---@param eventType string?
	---@param eventCount number?
	local function showTimelineWarning(eventType, eventCount)
		if not eventType or not eventCount then return end
		if eventType == "noxiousBile" then
			warnNoxiousBile:Show(eventCount)
			warnNoxiousBile:Play("frontal")
		elseif eventType == "voidToxin" then
			warnVoidToxin:Show(eventCount)
		elseif eventType == "serpentsStrike" then
			warnSerpentsStrike:Show()
			warnSerpentsStrike:Play("defensive")
		elseif eventType == "soulExtinction" then
			warnSoulExtinction:Show(L.name, eventCount)
			warnSoulExtinction:Play("kickcast")
		elseif eventType == "venomStorm" then
			warnVenomStorm:Show(eventCount)
			warnVenomStorm:Play("watchwave")
		end
	end

	---@param self DBMMod
	---@param eventID number
	local function finishTimelineEvent(self, eventID)
		timelineEvents[eventID] = nil
		local eventType, eventCount = self:TLCountFinish(eventID)
		showTimelineWarning(eventType, eventCount)
	end

	--Note, bar state changing and canceling is handled by core
	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 then return end
		local eventID = eventInfo.id
		local timerExact = eventInfo.duration
		if not badStateDetected then
			timersAll(self, timerExact, eventID)
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		if not eventID then return end
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventState then return end
		local eventInfo = timelineEvents[eventID]
		if eventState == 1 and eventInfo then
			eventInfo.pausedAt = GetTime()
		elseif eventState == 0 and eventInfo and eventInfo.pausedAt then
			eventInfo.startedAt = eventInfo.startedAt + GetTime() - eventInfo.pausedAt
			eventInfo.pausedAt = nil
		elseif eventState == 2 then--Finished
			finishTimelineEvent(self, eventID)
		elseif eventState == 3 then--Canceled
			--Blizzard can report a completed cast as canceled near its natural expiry.
			--Do not treat paused/intermission timers or out-of-range clone cancellations as finishes.
			if eventInfo and not eventInfo.pausedAt and math.abs(GetTime() - eventInfo.startedAt - eventInfo.timer) <= 3 then
				finishTimelineEvent(self, eventID)
			else
				timelineEvents[eventID] = nil
				self:TLCountCancel(eventID)
			end
		end
	end
end
