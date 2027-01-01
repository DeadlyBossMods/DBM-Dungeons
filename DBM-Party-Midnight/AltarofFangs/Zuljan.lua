local mod	= DBM:NewMod(2880, "DBM-Party-Midnight", 9, 1322)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
--mod:SetCreatureID(231631)
mod:SetEncounterID(3458)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2993)
mod.respawnTime = 29

mod:RegisterCombat("combat")

DBM:RegisterAltSpellName(1300876, DBM_COMMON_L.LINE .. " " .. DBM_COMMON_L.GROUPSOAKS)--Ritual of the Fang --> Line Soaks
DBM:RegisterAltSpellName(1301413, DBM_COMMON_L.LINE .. " " .. DBM_COMMON_L.AVOID)--Boneslicer --> Line Avoid
DBM:RegisterAltSpellName(1301111, DBM_COMMON_L.FRONTAL)--Axegrinder --> Frontal
DBM:RegisterAltSpellName(1301350, DBM_COMMON_L.TANKBUSTER)--Chop Down --> Tank Buster
--Regular Warnings
--local warnRecklessLeap			= mod:Warning({type = "count", spellId = 1283247, color = 1})

--Special Warnings
local warnBoneslicer			= mod:Warning({type = "count", spellId = 1301413, color = 2, special = true, voiceVersion = 2, voice = "farfromline", legacyOption = "SpecWarn1301413count"})
local warnRitualoftheFang		= mod:Warning({type = "soakcount", spellId = 1300876, color = 2, special = true, voiceVersion = 17, voice = "soakbeam", legacyOption = "SpecWarn1300876soakcount"})
local warnAxegrinder			= mod:Warning({type = "count", spellId = 1301111, color = 2, special = true, voiceVersion = 3, voice = "watchstep", legacyOption = "SpecWarn1301111count"})
local warnChopDown				= mod:Warning({type = "defensive", spellId = 1301350, color = 1, special = true, voiceVersion = 3, voice = "defensive", legacyOption = "SpecWarn1301350defensive"})

local timerBoneslicerCD				= mod:NewCDCountTimer(8, 1301413, nil, nil, nil, 3)
local timerRitualoftheFangCD		= mod:NewCDCountTimer(8, 1300876, nil, nil, nil, 5)
local timerAxegrinderCD				= mod:NewCDCountTimer(8, 1301111, nil, nil, nil, 3)
local timerChopDownCD				= mod:NewCDCountTimer(8, 1301350, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

--mod:AddAuraSoundOption(470966, true, 470966, 4, 1, "justrun", 2)
mod:AddAuraSoundOption(1301231, true, 1301231, 1, 2, "watchfeet", 8, 0)--Bloodletting

local badStateDetected = false
mod.vb.BoneslicerCount = 0
mod.vb.RitualoftheFangCount = 0
mod.vb.AxegrinderCount = 0
mod.vb.ChopDownCount = 0

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		if self:IsTank() then
			warnChopDown:SetAlert(824, "defensive", 2)
		end
		warnBoneslicer:SetAlert(821, "farfromline", 2, 3)
		warnRitualoftheFang:SetAlert(822, "soakbeam", 17, 3)
		warnAxegrinder:SetAlert(823, "watchstep", 2, 3)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerBoneslicerCD:SetTimeline(821, onlyColor)
	timerRitualoftheFangCD:SetTimeline(822, onlyColor)
	timerAxegrinderCD:SetTimeline(823, onlyColor)
	timerChopDownCD:SetTimeline(824, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	badStateDetected = false
	self.vb.BoneslicerCount = 1
	self.vb.RitualoftheFangCount = 1
	self.vb.AxegrinderCount = 1
	self.vb.ChopDownCount = 1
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
		--Confirmed against the M+ Week 1 log after Blizzard's 12.1 timer redesign.
		if timer == 16 or timer == 36 then
			timerBoneslicerCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "boneslicer", "BoneslicerCount"))
		elseif timer == 18 then
			timerAxegrinderCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "axegrinder", "AxegrinderCount"))
		elseif timer == 30 then
			timerChopDownCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "chopDown", "ChopDownCount"))
		elseif timer == 3 then
			--Blizzard emits this transient timer before the real 65-second Ritual timer; it must not increment the count.
		elseif timer == 65 then
			timerRitualoftheFangCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "ritualoftheFang", "RitualoftheFangCount"))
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
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 then
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "boneslicer" then
					warnBoneslicer:Show(eventCount)
					warnBoneslicer:Play("farfromline")
				elseif eventType == "ritualoftheFang" then
					warnRitualoftheFang:Show(eventCount)
					warnRitualoftheFang:Play("soakbeam")
				elseif eventType == "axegrinder" then
					warnAxegrinder:Show(eventCount)
					warnAxegrinder:Play("watchstep")
				elseif eventType == "chopDown" and self:IsTanking("player", "boss1", nil, true) then
					warnChopDown:Show()
					warnChopDown:Play("defensive")
				end
			end
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
end
