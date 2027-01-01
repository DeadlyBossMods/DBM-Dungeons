local mod	= DBM:NewMod(2778, "DBM-Party-Midnight", 5, 1311)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
--mod:SetCreatureID()--TOO many IDs to guess
mod:SetEncounterID(3209)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2825)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--mod:RegisterEventsInCombat(

--)

--NOTE, https://www.wowhead.com/spell=1262846/spirit-thrash seems to be older version of fury of the war god
--NOTE, 909-911 are 12.1 versions of spells, likely custom alert texts added to fill void of private aura alert removals
DBM:RegisterAltSpellName(1243011, DBM_COMMON_L.GROUPSOAKS)--Fury of the War God --> Soaks
DBM:RegisterAltSpellName(1243569, DBM_COMMON_L.TANKCOMBO)--Overwhelming Onslaught --> Tank Combo
DBM:RegisterAltSpellName(1242860, DBM_COMMON_L.SPREADDEBUFFS)--Echoing Maul --> Spread Debuffs
--Regular Warnings
local warnEchoingMaul						= mod:Warning({type = "count", spellId = 1242860, color = 2, legacyOption = "announce1242860count"})

--Special Warnings
local warnFuryoftheWarGod				= mod:Warning({type = "count", spellId = 1243011, color = 2, special = true, voiceVersion = 3, voice = "specialsoon", legacyOption = "SpecWarn1243011count"})
local warnOverwhelmingOnslaught			= mod:Warning({type = "count", spellId = 1243569, color = 2, special = true, voiceVersion = 2, voice = "findshield", legacyOption = "SpecWarn1243569count"})

local timerEchoingMaulCD					= mod:NewCDCountTimer(20.5, 1242860, nil, nil, nil, 3)
local timerFuryoftheWarGodCD				= mod:NewCDCountTimer(20.5, 1243011, nil, nil, nil, 5)
local timerOverwhelmingOnslaughtCD			= mod:NewCDCountTimer(20.5, 1243569, nil, nil, nil, 5)

--Custom Aura Sounds
mod:AddAuraSoundOption(1242869, true, 1242869, 1, 1, "scatter", 2)--Echoing Maul
mod:AddAuraSoundOption(1261781, true, 1261781, 1, 1, "safenow", 2)--Defensive Stance

mod.vb.maulCount = 0
mod.vb.furyCount = 0
mod.vb.onslaughtCount = 0
local next25IsMaul = true
local timerTypeByEventID = {}
local replacementTimersByEventID = {}
local badStateDetected = false
local replacementTimerValues = {
	--Blizzard first sends bad timers, then replaces and cancels them in a later dispatch.
	[5] = true,
	[13] = true,
	[54] = true,
}
local batchTimerValues = {
	--25-second Maul/Onslaught events can be legitimate overlaps, so only suppress same-dispatch batches.
	[25] = true,
}

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		warnFuryoftheWarGod:SetAlert({91, 910}, "specialsoon", 2, 3)
		if self:IsTank() then
			warnOverwhelmingOnslaught:SetAlert(92, "findshield", 2, 2)
		end
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerEchoingMaulCD:SetTimeline({90, 909, 911}, onlyColor)
	timerFuryoftheWarGodCD:SetTimeline({91, 910}, onlyColor)
	timerOverwhelmingOnslaughtCD:SetTimeline(92, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self:TLBatchReset()
	self:TLActiveEventReset()
	self.vb.maulCount = 1
	self.vb.furyCount = 1
	self.vb.onslaughtCount = 1
	next25IsMaul = true
	timerTypeByEventID = {}
	replacementTimersByEventID = {}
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
	self:TLActiveEventReset()
	replacementTimersByEventID = {}
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timer, timerExact, eventID)
		local timerObj, eventType, countKey
		if timer == 5 or timer == 10 then
			timerObj = timerEchoingMaulCD
			eventType = "maul"
			countKey = "maulCount"
		elseif timer == 13 then
			timerObj = timerOverwhelmingOnslaughtCD
			eventType = "onslaught"
			countKey = "onslaughtCount"
		elseif timer == 20 or timer == 54 or (timer == 25 and self:IsFollower()) then
			timerObj = timerFuryoftheWarGodCD
			eventType = "fury"
			countKey = "furyCount"
		elseif timer == 25 then
			self:TLBatchStart(timer, function(_, survivingEventID)
				local eventType = next25IsMaul and "maul" or "onslaught"
				next25IsMaul = not next25IsMaul
				timerTypeByEventID[survivingEventID] = eventType .. "25"
				if eventType == "maul" then
					return timerEchoingMaulCD, eventType, "maulCount"
				end
				return timerOverwhelmingOnslaughtCD, eventType, "onslaughtCount"
			end, timerExact, eventID, nil, nil, batchTimerValues)
			return true
		else
			return
		end
		timerTypeByEventID[eventID] = timerTypeByEventID[eventID] or eventType
		local replacedEventID = self:TLBatchTrackLatest(timer, eventID, replacementTimerValues)
		if replacedEventID == eventID then return true end
		if replacedEventID then
			local replacedTimer = replacementTimersByEventID[replacedEventID]
			if replacedTimer then
				replacedTimer.timerObj:Stop(replacedTimer.count)
				replacementTimersByEventID[replacedEventID] = nil
			end
		end
		local eventCount = self:TLCountStart(eventID, eventType, countKey)
		timerObj:TLStart(timerExact, eventID, eventCount)
		replacementTimersByEventID[eventID] = {timerObj = timerObj, count = eventCount}
		return true
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 then return end
		local eventID = eventInfo.id
		if C_EncounterTimeline.GetEventState(eventID) ~= 0 then return end
		local timerExact = eventInfo.duration
		if timerExact == 0 then return end
		if not self:TLTrackActiveEvent(eventID) then return end
		local handled = timersAll(self, math.floor(timerExact + 0.5), timerExact, eventID)
		if not handled and not badStateDetected then
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState, eventType, eventCount = self:TLHandleStateChanged(eventID)
		if eventState >= 2 then
			replacementTimersByEventID[eventID] = nil
		end
		if eventState == 2 then
			timerTypeByEventID[eventID] = nil
			if eventType and eventCount then
				if eventType == "maul" then
					warnEchoingMaul:Show(eventCount)
				elseif eventType == "onslaught" and self:IsTank() then
					warnOverwhelmingOnslaught:Show(eventCount)
					warnOverwhelmingOnslaught:Play("findshield")
				elseif eventType == "fury" then
					warnFuryoftheWarGod:Show(eventCount)
					warnFuryoftheWarGod:Play("specialsoon")
				end
			end
		elseif eventState == 3 then
			if timerTypeByEventID[eventID] == "maul25" and not next25IsMaul then
				next25IsMaul = true
			elseif timerTypeByEventID[eventID] == "onslaught25" and next25IsMaul then
				next25IsMaul = false
			end
			timerTypeByEventID[eventID] = nil
		end
	end
end
