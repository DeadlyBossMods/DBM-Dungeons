local mod	= DBM:NewMod(2771, "DBM-Party-Midnight", 4, 1309)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(245912)
mod:SetEncounterID(3201)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2859)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--mod:RegisterEventsInCombat(

--)
--NOTE https://www.wowhead.com/ptr/spell=1296871/power-surge has an ID of 780 but is not in the journal

DBM:RegisterAltSpellName(1240222, DBM_COMMON_L.LINES)--Pulverizing Strikes --> Lines
DBM:RegisterAltSpellName(1241058, DBM_COMMON_L.DEBUFFS)--Grievous Thrash --> Debuffs
DBM:RegisterAltSpellName(1239825, DBM_COMMON_L.POOLS)--Lightfire --> Pools
--local warnLightfire							= mod:Warning({type = "count", spellId = 1239825, color = 1})
--Regular Warnings
local warnPulverizingStrikes				= mod:Warning({type = "count", spellId = 1240222, color = 1, legacyOption = "announce1240222count"})

--Special Warnings
local warnLightfall						= mod:Warning({type = "count", spellId = 1240098, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1240098count"})
local warnGrievousThrash				= mod:Warning({type = "count", spellId = 1241058, color = 2, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "healfull", legacyOption = "SpecWarn1241058count"})
local warnMoonkinForm					= mod:Warning({type = "count", spellId = 1239882, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn1239882count"})
local warnBearForm						= mod:Warning({type = "count", spellId = 1239885, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn1239885count"})
local warnHaranirForm					= mod:Warning({type = "count", spellId = 1239883, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn1239883count"})
local warnSpiritsOfTheVale				= mod:Warning({type = "count", spellId = 1241067, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn1241067count"})
local warnLightfireBlizzYou						= mod:Warning({type = "blizzyou", spellId = 1239825, color = 2, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn1239825blizzyou"})

local timerLightfireCD						= mod:NewCDCountTimer(20.5, 1239825, nil, nil, nil, 3)
local timerLightfallCD						= mod:NewCDCountTimer(20.5, 1240098, nil, nil, nil, 3)
local timerPulverizingStrikesCD				= mod:NewCDCountTimer(20.5, 1240222, nil, nil, nil, 3)
local timerGrievousThrashCD					= mod:NewCDCountTimer(20.5, 1241058, nil, "Healer", nil, 5)

--Custom Aura Sounds
--mod:AddAuraSoundOption(1239825, true, 1239825, 1, 1, "runout", 2)--Lightfire
mod:AddAuraSoundOption(1240222, true, 1240222, 1, 1, "lineyou", 17)--Pulverizing Strikes

mod.vb.lightfireCount = 0
mod.vb.lightfallCount = 0
mod.vb.grievousThrashCount = 0
mod.vb.pulverizingStrikesCount = 0
local badStateDetected = false
local stageOneAlternation = 1
local stageTwoAlternation = 1
local stageThreeAlternation = 1

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		warnLightfall:SetAlert(182, "watchstep", 2, 3)
		warnGrievousThrash:SetAlert(184, "healfull", 2, 3)
		warnBearForm:SetAlert(185, "phasechange", 2, 2)
		warnMoonkinForm:SetAlert(186, "phasechange", 2, 2)
		warnHaranirForm:SetAlert(187, "phasechange", 2, 2)
		warnSpiritsOfTheVale:SetAlert(188, "specialsoon", 2, 4, 0)
		warnLightfireBlizzYou:SetAlert(181, "runout", 2, 2, 0)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerLightfireCD:SetTimeline(181, onlyColor)
	timerLightfallCD:SetTimeline(182, onlyColor)
	timerPulverizingStrikesCD:SetTimeline(183, onlyColor)
	timerGrievousThrashCD:SetTimeline(184, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	self:SetStage(1)
	self.vb.lightfireCount = 1
	self.vb.lightfallCount = 1
	self.vb.grievousThrashCount = 1
	self.vb.pulverizingStrikesCount = 1
	stageOneAlternation = 1
	stageTwoAlternation = 1
	stageThreeAlternation = 1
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
	local function startLightfire(self, timerExact, eventID)
		timerLightfireCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lightfire", "lightfireCount"))
	end
	local function startLightfall(self, timerExact, eventID)
		timerLightfallCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lightfall", "lightfallCount"))
	end
	local function startGrievousThrash(self, timerExact, eventID)
		if self:GetStage(1) then
			self:SetStage(2)
			stageTwoAlternation = 1
			warnBearForm:Show(1)
			warnBearForm:Play("phasechange")
		end
		timerGrievousThrashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "grievousThrash", "grievousThrashCount"))
	end
	local function startPulverizingStrikes(self, timerExact, eventID)
		timerPulverizingStrikesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "pulverizingStrikes", "pulverizingStrikesCount"))
	end

	local function timersAll(self, timer, timerExact, eventID)
		if timerExact == 0.5 then
			warnMoonkinForm:Show(1)
			warnMoonkinForm:Play("phasechange")
			return true
		elseif timerExact == 2.5 then
			if not self:GetStage(3) then
				self:SetStage(3)
				stageThreeAlternation = 1
				warnSpiritsOfTheVale:Show(1)
				warnSpiritsOfTheVale:Play("specialsoon")
				warnHaranirForm:Show(1)
				warnHaranirForm:Play("phasechange")
			end
			return true
		elseif timer == 3 then
			startGrievousThrash(self, timerExact, eventID)--Stage-two transition
		elseif self:GetStage(3) then
			if timer == 7 then
				startLightfire(self, timerExact, eventID)
			elseif timer == 15 then
				startGrievousThrash(self, timerExact, eventID)
			elseif timer == 23 then
				startLightfall(self, timerExact, eventID)
			elseif timer == 31 then
				startPulverizingStrikes(self, timerExact, eventID)
			elseif timer == 32 then
				if stageThreeAlternation == 1 then
					startLightfire(self, timerExact, eventID)
				elseif stageThreeAlternation == 2 then
					startGrievousThrash(self, timerExact, eventID)
				elseif stageThreeAlternation == 3 then
					startLightfall(self, timerExact, eventID)
				else
					startPulverizingStrikes(self, timerExact, eventID)
				end
				stageThreeAlternation = stageThreeAlternation % 4 + 1
			else
				return
			end
		elseif self:GetStage(1) then
			if timer == 5 then
				startLightfire(self, timerExact, eventID)
			elseif timer == 18 then
				startLightfall(self, timerExact, eventID)
			elseif timer >= 20 and timer <= 21 then
				if stageOneAlternation == 1 then
					startLightfire(self, timerExact, eventID)
				else
					startLightfall(self, timerExact, eventID)
				end
				stageOneAlternation = stageOneAlternation % 2 + 1
			else
				return
			end
		else
			if timer == 9 then
				startPulverizingStrikes(self, timerExact, eventID)
			elseif timer >= 20 and timer <= 21 then
				if stageTwoAlternation == 1 then
					startGrievousThrash(self, timerExact, eventID)
				else
					startPulverizingStrikes(self, timerExact, eventID)
				end
				stageTwoAlternation = stageTwoAlternation % 2 + 1
			else
				return
			end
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
		if eventState == 2 then
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "lightfire" then
					warnLightfireBlizzYou:Show(eventCount, "runout")
				elseif eventType == "lightfall" then
					warnLightfall:Show(eventCount)
					warnLightfall:Play("watchstep")
				elseif eventType == "grievousThrash" then
					if self:IsHealer() then
						warnGrievousThrash:Show(eventCount)
						warnGrievousThrash:Play("healfull")
					end
				elseif eventType == "pulverizingStrikes" then
					warnPulverizingStrikes:Show(eventCount)
				end
			end
		elseif eventState == 1 or eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
end
