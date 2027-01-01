local mod	= DBM:NewMod(2879, "DBM-Party-Midnight", 9, 1322)
local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
--mod:SetCreatureID(231631)
mod:SetEncounterID(3457)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2993)
mod.respawnTime = 29

mod:RegisterCombat("combat")

DBM:RegisterAltSpellName(1310547, DBM_COMMON_L.INTERRUPTS)--Toxic Atrophy --> Interrupts
DBM:RegisterAltSpellName(1299053, DBM_COMMON_L.LINES)--Death Rattle --> Lines
DBM:RegisterAltSpellName(1299940, DBM_COMMON_L.FRONTAL)--Vindictive Onslaught --> Frontal
DBM:RegisterAltSpellName(1298949, DBM_COMMON_L.TANKBUSTER)--Tail Scythe --> Tank Buster
--NOTE, toxic barrage is actually pointless, but since blizzard sends it anyways, we still have to have an option to control it
--Regular Warnings
local warnSynchonizedVenom			= mod:Warning({type = "count", spellId = 1299154, color = 2, legacyOption = "announce1299154count"})

--Special Warnings
local warnTailScythe			= mod:Warning({type = "defensive", spellId = 1298949, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1298949defensive"})
local warnVindictiveOnslaught	= mod:Warning({type = "count", spellId = 1299940, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn1299940count"})
local warnDeathRattle			= mod:Warning({type = "count", spellId = 1299053, color = 2, special = true, voiceVersion = 14, voice = "breakvine", legacyOption = "SpecWarn1299053count"})--Verify audio
local warnSpitefulHunt			= mod:Warning({type = "you", spellId = 1300503, color = 2, special = true, voiceVersion = 19, voice = "fixateyou", legacyOption = "SpecWarn1300503you"})--Change to blizzyou?
local warnAssimilation			= mod:Warning({type = "switchcount", spellId = 1300686, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn1300686switchcount"})
local warnToxicAtrophy			= mod:Warning({type = "interruptcount", spellId = 1310547, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1310547interruptcount"})

local timerSynchonizedVenomCD		= mod:NewCDCountTimer(8, 1299154, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerTailScytheCD				= mod:NewCDCountTimer(8, 1298949, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerVindictiveOnslaughtCD	= mod:NewCDCountTimer(8, 1299940, nil, nil, nil, 3)
local timerDeathRattleCD			= mod:NewCDCountTimer(8, 1299053, nil, nil, nil, 3)
local timerToxicBarrageCD			= mod:NewCDCountTimer(8, 1310357, nil, nil, nil, 5)
local timerToxicAtrophyCD			= mod:NewCDCountTimer(8, 1310547, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerAssimilationCD			= mod:NewCDCountTimer(8, 1300686, nil, nil, nil, 6)

--mod:AddAuraSoundOption(470966, true, 470966, 4, 1, "justrun", 2)

local badStateDetected = false
local nextTenIsToxicAtrophy = true
mod.vb.SynchonizedVenomCount = 0
mod.vb.TailScytheCount = 0
mod.vb.VindictiveOnslaughtCount = 0
mod.vb.DeathRattleCount = 0
mod.vb.AssimilationCount = 0
mod.vb.ToxicAtrophyCount = 0
mod.vb.ToxicBarrageCount = 0

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		if self:IsTank() then
			warnTailScythe:SetAlert(814, "defensive", 2)
		end
		warnSynchonizedVenom:SetAlert(813, "aesoon", 2, 3)
		warnVindictiveOnslaught:SetAlert(815, "frontal", 15, 2)
		warnDeathRattle:SetAlert(816, "breakvine", 14, 2)
		warnSpitefulHunt:SetAlert(817, "fixateyou", 19, 2, 0)
		warnAssimilation:SetAlert(818, "targetchange", 2, 2, 0)
		warnToxicAtrophy:SetAlert(939, "kickcast", 2, 2, 0)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerSynchonizedVenomCD:SetTimeline(813, onlyColor)
	timerTailScytheCD:SetTimeline(814, onlyColor)
	timerVindictiveOnslaughtCD:SetTimeline(815, onlyColor)
	timerDeathRattleCD:SetTimeline(816, onlyColor)
	timerToxicBarrageCD:SetTimeline(938, onlyColor)
	timerToxicAtrophyCD:SetTimeline(939, onlyColor)
	timerAssimilationCD:SetTimeline(818, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	badStateDetected = false
	self.vb.SynchonizedVenomCount = 1
	self.vb.TailScytheCount = 1
	self.vb.VindictiveOnslaughtCount = 1
	self.vb.DeathRattleCount = 1
	self.vb.AssimilationCount = 1
	self.vb.ToxicAtrophyCount = 1
	self.vb.ToxicBarrageCount = 1
	nextTenIsToxicAtrophy = true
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
	nextTenIsToxicAtrophy = true
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timer, timerExact, eventID)
		--Confirmed against M+ PTR log. After the opener, 10-second events alternate Toxic Atrophy then Synchronized Venom.
		if timer == 1 then
			timerSynchonizedVenomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "synchonizedVenom", "SynchonizedVenomCount"))
		elseif timer == 7 or timer == 16 then
			timerTailScytheCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "tailScythe", "TailScytheCount"))
		elseif timer == 10 then
			if nextTenIsToxicAtrophy then
				nextTenIsToxicAtrophy = false
				timerToxicAtrophyCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "toxicAtrophy", "ToxicAtrophyCount"))
			else
				nextTenIsToxicAtrophy = true
				timerSynchonizedVenomCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "synchonizedVenom", "SynchonizedVenomCount"))
			end
		elseif timer == 14 or timer == 23 then
			timerToxicBarrageCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "toxicBarrage", "ToxicBarrageCount"))
		elseif timer == 25 then
			timerAssimilationCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "assimilation", "AssimilationCount"))
		elseif timer == 30 or timer == 39 then
			timerVindictiveOnslaughtCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "vindictiveOnslaught", "VindictiveOnslaughtCount"))
		elseif timer == 44 or timer == 53 then
			timerDeathRattleCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "deathRattle", "DeathRattleCount"))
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
				if eventType == "synchonizedVenom" then
					warnSynchonizedVenom:Show(eventCount)
				elseif eventType == "tailScythe" and self:IsTanking("player", "boss1", nil, true) then
					warnTailScythe:Show()
					warnTailScythe:Play("defensive")
				elseif eventType == "vindictiveOnslaught" then
					warnVindictiveOnslaught:Show(eventCount)
					warnVindictiveOnslaught:Play("frontal")
				elseif eventType == "deathRattle" then
					warnDeathRattle:Show(eventCount)
					warnDeathRattle:Play("breakvine")
				elseif eventType == "assimilation" then
					warnAssimilation:Show(eventCount)
					warnAssimilation:Play("targetchange")
				elseif eventType == "toxicAtrophy" then
					warnToxicAtrophy:Show(L.name, eventCount)
					warnToxicAtrophy:Play("kickcast")
				end
			end
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
end
