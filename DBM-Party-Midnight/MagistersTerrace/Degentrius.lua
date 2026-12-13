local mod	= DBM:NewMod(2662, "DBM-Party-Midnight", 3, 1300)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetCreatureID(231865)
mod:SetEncounterID(3074)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2811)
mod.respawnTime = 29

mod:RegisterCombat("combat")

local warnDevouringEntropy				= mod:NewCountAnnounce(1215897, 3)

local specWarnUnstableVoidEssence		= mod:NewSpecialWarningCount(1215087, nil, nil, nil, 2, 12, nil, nil, "catchballs")
local specWarnHulkingFragment			= mod:NewSpecialWarningCount(1280113, nil, nil, nil, 1, 2, nil, nil, "defensive")

local timerDevouringEntropyCD			= mod:NewCDCountTimer(20.5, 1215897, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
local timerUnstableVoidEssenceCD		= mod:NewCDCountTimer(20.5, 1215087, nil, nil, nil, 5)
local timerHulkingFragmentCD			= mod:NewCDCountTimer(20.5, 1280113, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

--Custom Aura Sounds
mod:AddAuraSoundOption(1215897, true, 1215897, 1, 1, "scatter", 2)--Devouring Entropy

mod.vb.entropyCount = 0
mod.vb.essenceCount = 0
mod.vb.fragmentCount = 0
local badStateDetected = false
local recurringTwentyTwoCount = 0

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	--Blizz API fallbacks
	if not dontSetAlerts then
		specWarnUnstableVoidEssence:SetAlert(292, "catchballs", 12, 2)
		if self:IsTank() then
			specWarnHulkingFragment:SetAlert(420, "defensive", 2, 1)
		end
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerDevouringEntropyCD:SetTimeline(290, onlyColor)
	timerUnstableVoidEssenceCD:SetTimeline(292, onlyColor)
	timerHulkingFragmentCD:SetTimeline(420, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self.vb.entropyCount = 1
	self.vb.essenceCount = 1
	self.vb.fragmentCount = 1
	recurringTwentyTwoCount = 0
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
	recurringTwentyTwoCount = 0
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timer, timerExact, eventID)
		--Logic confirmed against M+ logs. Opener is 3/9/15, then a repeating 22-second Fragment -> Entropy -> Essence loop.
		if timer > 900 then--Ignored long placeholder artifacts seen in logged pulls
		elseif timer == 3 or timer == 7 then--Hulking Fragment opener (M+, follower)
			timerHulkingFragmentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fragment", "fragmentCount"))
		elseif timer == 9 or timer == 13 then--Devouring Entropy opener (M+, follower)
			timerDevouringEntropyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "entropy", "entropyCount"))
		elseif timer == 15 then
			if self:IsFollower() or self:IsNormal() then--Normal assumed, but it typically mirrors follower
				--Hulking Fragment recast
				timerHulkingFragmentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fragment", "fragmentCount"))
			else
				--Unstable Void Essence opener
				timerUnstableVoidEssenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "essence", "essenceCount"))
			end
		elseif timer == 16 then--Unstable Void Essence opener (M+, follower)
			timerUnstableVoidEssenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "essence", "essenceCount"))
		elseif timer == 20 then--Devouring Entropy (follower)
			timerDevouringEntropyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "entropy", "entropyCount"))
		elseif timer == 24 then--Recurring Fragment -> Entropy -> Essence rotation
			recurringTwentyTwoCount = recurringTwentyTwoCount + 1
			if recurringTwentyTwoCount % 3 == 1 then
				timerHulkingFragmentCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fragment", "fragmentCount"))
			elseif recurringTwentyTwoCount % 3 == 2 then
				timerDevouringEntropyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "entropy", "entropyCount"))
			else
				timerUnstableVoidEssenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "essence", "essenceCount"))
			end
		elseif timer == 31 then--Unstable Void Essence (follower)
			timerUnstableVoidEssenceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "essence", "essenceCount"))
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
				if eventType == "entropy" then
					warnDevouringEntropy:Show(eventCount)
				elseif eventType == "essence" then
					specWarnUnstableVoidEssence:Show(eventCount)
					specWarnUnstableVoidEssence:Play("catchballs")
				elseif eventType == "fragment" then
					if self:IsTank() then
						specWarnHulkingFragment:Show(eventCount)
						specWarnHulkingFragment:Play("defensive")
					end
				end
			end
		end
	end
end
