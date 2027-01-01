local mod	= DBM:NewMod(2658, "DBM-Party-Midnight", 1, 1299)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(231636)
mod:SetEncounterID(3059)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2805)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--NOTE: maybe also add a Bolt Gale general cast sound if the cone is large
--Regular Warnings
local warnBoltGale					= mod:Warning({type = "count", spellId = 474528, color = 2, legacyOption = "announce474528count"})
local warnGustShot					= mod:Warning({type = "count", spellId = 1253979, color = 2, legacyOption = "announce1253979count"})

--Special Warnings
local warnBullseyeWindblast		= mod:Warning({type = "count", spellId = 468429, color = 1, special = true, voiceVersion = 15, voice = "getknockedup", legacyOption = "SpecWarn468429count"})
local warnArrowRain				= mod:Warning({type = "dodgecount", spellId = 472556, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn472556dodgecount"})
local warnTempestSlash			= mod:Warning({type = "count", spellId = 472662, color = 3, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn472662count"})

local timerBullseyeWindblastCD		= mod:NewCDCountTimer(24, 468429, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerBoltGaleCD				= mod:NewCDCountTimer(39, 474528, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
local timerArrowRainCD				= mod:NewCDCountTimer(9, 472556, nil, nil, nil, 3)
local timerTempestSlashCD			= mod:NewCDCountTimer(21, 472662, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerGustShotCD				= mod:NewCDCountTimer(23.5, 1253979, nil, nil, nil, 3)

--Custom Aura Sounds
mod:AddAuraSoundOption(1282911, true, 474528, 1, 1, "lineyou", 17)--Bolt Gale
mod:AddAuraSoundOption(1253979, true, 1253979, 1, 1, "movetopool", 15)--Gust Shot
mod:AddAuraSoundOption(472662, true, 472662, 1, 1, "movetoarrow", 19)--Tempest Slash
mod:AddAuraSoundOption(1216042, true, 1216042, 1, 1, "movetoarrow", 19)--Squall Leap

mod.vb.bullseyeWindblastCount = 0
mod.vb.boltGaleCount = 0
mod.vb.arrowRainCount = 0
mod.vb.tempestSlashCount = 0
mod.vb.gustShotCount = 0

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	if not dontSetAlerts then
		warnBullseyeWindblast:SetAlert(21, "getknockedup", 15)
		warnArrowRain:SetAlert(23, "watchstep", 2)
		if self:IsTank() then
			warnTempestSlash:SetAlert(24, "defensive", 2)
		end
	end
	timerBullseyeWindblastCD:SetTimeline(21, onlyColor)
	timerBoltGaleCD:SetTimeline(22, onlyColor)
	timerArrowRainCD:SetTimeline(23, onlyColor)
	timerTempestSlashCD:SetTimeline(24, onlyColor)
	timerGustShotCD:SetTimeline(538, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self.vb.bullseyeWindblastCount = 1
	self.vb.boltGaleCount = 1
	self.vb.arrowRainCount = 1
	self.vb.tempestSlashCount = 1
	self.vb.gustShotCount = 1
	badStateDetected = false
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
		--Logic confirmed against M+ only.
		if timer == 9 or timer == 11 then--Arrow Rain (9 opener, 11 steady)
			timerArrowRainCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "arrowRain", "arrowRainCount"))
		elseif timer == 21 then--Tempest Slash
			timerTempestSlashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "tempestSlash", "tempestSlashCount"))
		elseif timer == 24 then--Bullseye Windblast opener (24.0) or Gust Shot (23.5)
			if timerExact < 23.75 then--Gust Shot at 23.5
				timerGustShotCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "gustShot", "gustShotCount"))
			else--Bullseye Windblast opener at 24.0
				timerBullseyeWindblastCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "bullseyeWindblast", "bullseyeWindblastCount"))
			end
		elseif timer == 39 then--Bolt Gale
			timerBoltGaleCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "boltGale", "boltGaleCount"))
		elseif timer == 53 then--Bullseye Windblast steady
			timerBullseyeWindblastCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "bullseyeWindblast", "bullseyeWindblastCount"))
		else
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
		end
	end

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
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventID or not eventState then return end
		if eventState == 2 then
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "arrowRain" then
					warnArrowRain:Show(eventCount)
					warnArrowRain:Play("watchstep")
				elseif eventType == "tempestSlash" then
					if self:IsTank() then
						warnTempestSlash:Show(eventCount)
						warnTempestSlash:Play("defensive")
					end
				elseif eventType == "bullseyeWindblast" then
					warnBullseyeWindblast:Show(eventCount)
					warnBullseyeWindblast:Play("getknockedup")
				elseif eventType == "boltGale" then
					warnBoltGale:Show(eventCount)
				elseif eventType == "gustShot" then
					warnGustShot:Show(eventCount)
				end
			end
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
end
