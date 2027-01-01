local mod	= DBM:NewMod(2662, "DBM-Party-Midnight", 3, 1300)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(231865)
mod:SetEncounterID(3074)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2811)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--Regular Warnings
local warnDevouringEntropy				= mod:Warning({type = "count", spellId = 1215897, color = 2, legacyOption = "announce1215897count"})

--Special Warnings
local warnUnstableVoidEssence		= mod:Warning({type = "count", spellId = 1215087, color = 2, special = true, voiceVersion = 12, voice = "catchballs", legacyOption = "SpecWarn1215087count"})
local warnHulkingFragment			= mod:Warning({type = "count", spellId = 1280113, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1280113count"})
--12.2 only
--local warnVoidRay				= mod:Warning({type = "count", spellId = 1332555, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

local timerDevouringEntropyCD			= mod:NewCDCountTimer(20.5, 1215897, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
local timerUnstableVoidEssenceCD		= mod:NewCDCountTimer(20.5, 1215087, nil, nil, nil, 5)
local timerHulkingFragmentCD			= mod:NewCDCountTimer(20.5, 1280113, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

--12.2 only
--Uncertain timer candidates
--local timerVoidRayCD				= mod:NewCDCountTimer(20.5, 1332555, nil, nil, nil, 3)

mod:AddAuraSoundOption(1215897, true, 1215897, 1, 1, "scatter", 2)--Devouring Entropy
--12.2 review candidates
--mod:AddAuraSoundOption(1215161, true, 1215087, 1, 1, "placeholder", 2)--Void Destruction (Unstable Void Essence)
--mod:AddAuraSoundOption(1214714, true, 1214714, 1, 1, "placeholder", 2)--Void Torrent
--mod:AddAuraSoundOption(1271066, true, 1271066, 1, 1, "placeholder", 2)--Entropy Blast
--mod:AddAuraSoundOption(1269631, true, 1269631, 1, 1, "placeholder", 2)--Entropy Orb

local badStateDetected = DBM:GetTOC() >= 120200--Set to false for 12.2 when hardcoded routing is supported

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		warnUnstableVoidEssence:SetAlert(292, "catchballs", 12, 2)
		if self:IsTank() then
			warnHulkingFragment:SetAlert(420, "defensive", 2, 1)
		end
		--12.2 only
		--warnVoidRay:SetAlert(1255, "placeholder", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerDevouringEntropyCD:SetTimeline(290, onlyColor)
	timerUnstableVoidEssenceCD:SetTimeline(292, onlyColor)
	timerHulkingFragmentCD:SetTimeline(420, onlyColor)

	--12.2 only
	--Uncertain timer candidates
	--timerVoidRayCD:SetTimeline(1255, onlyColor)
end

if DBM:GetTOC() >= 120200 then
	function mod:OnLimitedCombatStart()
		setFallback(self)
	end
else
	mod.vb.entropyCount = 0
	mod.vb.essenceCount = 0
	mod.vb.fragmentCount = 0
	local recurringTwentyTwoCount = 0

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
						warnUnstableVoidEssence:Show(eventCount)
						warnUnstableVoidEssence:Play("catchballs")
					elseif eventType == "fragment" then
						if self:IsTank() then
							warnHulkingFragment:Show(eventCount)
							warnHulkingFragment:Play("defensive")
						end
					end
				end
			end
		end
	end
end
