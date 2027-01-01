local mod	= DBM:NewMod(2815, "DBM-Party-Midnight", 8, 1316)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(241546)
mod:SetEncounterID(3333)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2915)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--Regular Warnings
local warnBrilliantRadiance			= mod:Warning({type = "count", spellId = 1255503, color = 1, legacyOption = "announce1255503count"})

--Special Warnings
local warnSearingRend			= mod:Warning({type = "count", spellId = 1255335, color = 1, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "frontal", legacyOption = "SpecWarn1255335count"})
local warnDivineGuile			= mod:Warning({type = "count", spellId = 1257567, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn1257567count"})
local warnFlicker				= mod:Warning({type = "dodgecount", spellId = 1255531, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1255531dodgecount"})
local warnBrilliantDispersion	= mod:Warning({type = "blizzyou", spellId = 1255503, color = 1, special = true, voiceVersion = 18, voice = "poolyou", legacyOption = "SpecWarn1255503blizzyou"})

local timerSearingRendCD			= mod:NewCDCountTimer(26, 1255335, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerBrilliantDispersionCD	= mod:NewCDCountTimer(25, 1255503, nil, nil, nil, 3)
local timerDivineGuileCD			= mod:NewCDCountTimer(52, 1257567, nil, nil, nil, 6, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerFlickerCD				= mod:NewCDCountTimer(10, 1255531, nil, nil, nil, 3)

--Auras
--mod:AddAuraSoundOption(1255503, true, 1255503, 1, 1, "poolyou", 18)--Brilliant Dispersion (handled by ENCOUNTER_WARNING intercept)
--mod:AddAuraSoundOption(1255335, false, 1255335, 1, 1)--Searing Rend
mod:AddAuraSoundOption(1255310, true, 1255310, 1, 2, "watchfeet", 8)--Radiant Scar
--mod:AddAuraSoundOption(1271956, false, 1271956, 1, 1)--Mirrored Rend

mod.vb.searingRendCount = 0
mod.vb.brilliantDispersionCount = 0
mod.vb.divineGuileCount = 0
mod.vb.flickerCount = 0

local badStateDetected = false

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		warnBrilliantRadiance:SetAlert(109, "scattersoon", 2)
		warnDivineGuile:SetAlert(110, "phasechange", 2)
		if self:IsMelee() then
			warnSearingRend:SetAlert(111, "frontal", 15)
		end
		warnFlicker:SetAlert(112, "watchstep", 2)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerBrilliantDispersionCD:SetTimeline(109, onlyColor)
	timerDivineGuileCD:SetTimeline(110, onlyColor)
	timerSearingRendCD:SetTimeline(111, onlyColor)
	timerFlickerCD:SetTimeline(112, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self.vb.searingRendCount = 1
	self.vb.brilliantDispersionCount = 1
	self.vb.divineGuileCount = 1
	self.vb.flickerCount = 1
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
		local handled = false
		if timer == 2 or timer == 26 then--Searing Rend (2=opener/re-opener, 26=post-opener repeat)
			timerSearingRendCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "searingRend", "searingRendCount"))
			handled = true
		elseif timer == 11 or timer == 25 then--Brilliant Dispersion (11=opener/re-opener, 25=post-opener repeat)
			timerBrilliantDispersionCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "brilliantDispersion", "brilliantDispersionCount"))
			handled = true
		elseif timer == 10 or timer == 24 then--Flicker (24=opener/re-opener, 10=post-opener repeat)
			timerFlickerCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "flicker", "flickerCount"))
			handled = true
		elseif timer == 52 then--Divine Guile
			timerDivineGuileCD:Stop()--Boss randomly resends this timer, leanest way to silence annoying debug
			timerDivineGuileCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "divineGuile", "divineGuileCount"))
			handled = true
		end
		if not handled then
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
				if eventType == "searingRend" then
					warnSearingRend:Show(eventCount)
					warnSearingRend:Play("frontal")
				elseif eventType == "brilliantDispersion" then
					warnBrilliantRadiance:Show(eventCount)
					warnBrilliantDispersion:Show(eventCount, "poolyou")
				elseif eventType == "divineGuile" then
					warnDivineGuile:Show(eventCount)
					warnDivineGuile:Play("phasechange")
				elseif eventType == "flicker" then
					warnFlicker:Show(eventCount)
					warnFlicker:Play("watchstep")
				end
			end
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
end
