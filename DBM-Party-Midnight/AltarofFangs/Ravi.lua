local mod	= DBM:NewMod(2878, "DBM-Party-Midnight", 9, 1322)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
--mod:SetCreatureID(231631)
mod:SetEncounterID(3456)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2993)
mod.respawnTime = 29

mod:RegisterCombat("combat")

mod:RegisterSafeEventsInCombat(
	"ENCOUNTER_WARNING"
)

DBM:RegisterAltSpellName(1296220, DBM_COMMON_L.SPREADDEBUFFS)--Triple Shot -- > Spread Debuffs
DBM:RegisterAltSpellName(1307894, DBM_COMMON_L.CIRCLES)--Ravenous Stomp --> Circles
--https://www.wowhead.com/ptr/spell=1296219/fetid-roar isn't in journal but has encounter event
--Regular Warnings
local warnTripleShot				= mod:Warning({type = "count", spellId = 1296220, color = 1, legacyOption = "announce1296220count"})

--Special Warnings
local warnSsscavenging			= mod:Warning({type = "count", spellId = 1309522, color = 1, special = true, voiceVersion = 2, voice = "attackshield", legacyOption = "SpecWarn1309522count"})
local warnFeedingFrenzy			= mod:Warning({type = "count", spellId = 1307765, color = 3, special = true, voiceVersion = 2, voice = "attackshield", legacyOption = "SpecWarn1307765count"})--Empowered version of Ssscavenging (from fresh meat)
--local warnFetidRoar				= mod:Warning({type = "count", spellId = 1296219, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1296219count"})--Possibly not needed
local warnRegurgitate			= mod:Warning({type = "count", spellId = 1296050, color = 2, special = true, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn1296050count"})
local warnRavenousStomp			= mod:Warning({type = "count", spellId = 1307894, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1307894count"})
local warnTripleShotYou			= mod:Warning({type = "you", spellId = 1296220, color = 1, special = true, voiceVersion = 17, voice = "debuffyou", legacyOption = "SpecWarn1296220you"})
local warnFreshMeat				= mod:Warning({type = "move", spellId = 1307921, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn1307921move"})

local timerSsscavengingCD			= mod:NewCDCountTimer(8, 1309522, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerTripleShotCD				= mod:NewCDCountTimer(8, 1296220, nil, nil, nil, 3)
local timerRegurgitateCD			= mod:NewCDCountTimer(8, 1296050, nil, nil, nil, 3)
local timerRavenousStompCD			= mod:NewCDCountTimer(8, 1307894, nil, nil, nil, 3)

--mod:AddAuraSoundOption(470966, true, 470966, 4, 1, "justrun", 2)

local badStateDetected = false
local nextTwentyFourIsStomp = false
mod.vb.SsscavengingCount = 0
mod.vb.TripleShotCount = 0
mod.vb.RegurgitateCount = 0
mod.vb.RavenousStompCount = 0

---@param self DBMMod
---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
local function setFallback(self, dontSetAlerts)
	--warnFetidRoar:SetAlert(796, "aesoon", 2, 2, 0)
	if not dontSetAlerts then
		if self:IsTank() then
			warnFreshMeat:SetAlert(901, "moveboss", 2, 2, 0)
		end
		warnSsscavenging:SetAlert(795, "attackshield", 2, 3)
		warnTripleShotYou:SetAlert(797, "incomingdebuff", 17, 2, 0)
		warnRegurgitate:SetAlert(798, "watchwave", 2, 2, 0)
		warnRavenousStomp:SetAlert(899, "watchstep", 2, 2, 0)
		warnFeedingFrenzy:SetAlert(902, "attackshield", 2, 3, 0)
	end
	--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerSsscavengingCD:SetTimeline(795, onlyColor)
	timerTripleShotCD:SetTimeline(797, onlyColor)
	timerRegurgitateCD:SetTimeline(798, onlyColor)
	timerRavenousStompCD:SetTimeline(899, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	badStateDetected = false
	self.vb.SsscavengingCount = 1
	self.vb.TripleShotCount = 1
	self.vb.RegurgitateCount = 1
	self.vb.RavenousStompCount = 1
	nextTwentyFourIsStomp = false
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
	nextTwentyFourIsStomp = false
	self:UnregisterShortTermEvents()
end

do
	---@param self DBMMod
	---@param timer number
	---@param timerExact number
	---@param eventID number
	local function timersAll(self, timer, timerExact, eventID)
		local handled = false
		if timer == 8 then--Triple Shot opener and post-Ssscavenging batch
			timerTripleShotCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "tripleShot", "TripleShotCount"))
			handled = true
		elseif timer == 13 then--Regurgitate
			timerRegurgitateCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "regurgitate", "RegurgitateCount"))
			handled = true
		elseif timer == 25 or timer == 45 then--Ssscavenging opener and repeat
			timerSsscavengingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "ssscavenging", "SsscavengingCount"))
			handled = true
		elseif timer == 23 or timer == 24 then--Ssscavenging completion starts the ordered Stomp -> Triple Shot pair; either event can vary between 23 and 24 seconds
			if nextTwentyFourIsStomp then
				nextTwentyFourIsStomp = false
				timerRavenousStompCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "ravenousStomp", "RavenousStompCount"))
			else
				timerTripleShotCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "tripleShot", "TripleShotCount"))
			end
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
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if eventState ~= 0 then return end
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		if not badStateDetected then
			timersAll(self, timer, timerExact, eventID)
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState, eventType, eventCount = self:TLHandleStateChanged(eventID)
		if eventState == 2 then
			if eventType == "ssscavenging" then
				nextTwentyFourIsStomp = true
			end
			if eventType and eventCount then
				if eventType == "tripleShot" then
					warnTripleShot:Show(eventCount)
				elseif eventType == "ssscavenging" then
					warnSsscavenging:Show(eventCount)
					warnSsscavenging:Play("attackshield")
				elseif eventType == "regurgitate" then
					warnRegurgitate:Show(eventCount)
					warnRegurgitate:Play("watchwave")
				elseif eventType == "ravenousStomp" then
					warnRavenousStomp:Show(eventCount)
					warnRavenousStomp:Play("watchstep")
				end
			end
		end
	end
end

--This module has to hardcode ENCOUNTER_WARNING instead of using our auto capture methods like BlizzYou and BlizzTarget
--This is because Fresh meat and triple shot can fire at same time. However we can disambiguate the two using non secret "severity" field
function mod:ENCOUNTER_WARNING(eventInfo)
    if eventInfo.severity == 0 then -- Triple Shot (LOW) (Always personal)
		warnTripleShotYou:Show()
		warnTripleShotYou:Play("debuffyou")
    elseif eventInfo.severity == 1 then -- Fresh Meat (MEDIUM)
		warnFreshMeat:Show()
		warnFreshMeat:Play("moveboss")
    end
end
