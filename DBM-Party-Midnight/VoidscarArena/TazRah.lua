local mod	= DBM:NewMod(2791, "DBM-Party-Midnight", 6, 1313)
--local L		= mod:GetLocalizedStrings()--Nothing to localize for blank mods

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(238887)
mod:SetEncounterID(3285)
--mod:SetHotfixNoticeRev(20250823000000)
--mod:SetMinSyncRevision(20250823000000)
mod:SetZone(2923)
mod.respawnTime = 29

mod:RegisterCombat("combat")

--mod:RegisterEventsInCombat(

--)
DBM:RegisterAltSpellName(1297017, DBM_COMMON_L.TANKBUSTER)--Void Blast --> Tank Buster
DBM:RegisterAltSpellName(1300259, DBM_COMMON_L.ORBS)--Black Hole --> Orbs
DBM:RegisterAltSpellName(1222098, DBM_COMMON_L.LINES)--Nether Dash --> Lines
DBM:RegisterAltSpellName(1296963, DBM_COMMON_L.POOLS)--Umbral Rupture --> Pools
local warnVoidBlast						= mod:Warning({type = "defensive", spellId = 1297017, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1297017defensive"})
local warnBlackHole						= mod:Warning({type = "count", spellId = 1300259, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn1300259count"})
local warnUmbralRupture					= mod:Warning({type = "count", spellId = 1296963, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1296963count"})
local warnNetherDash					= mod:Warning({type = "blizzyou", spellId = 1222098, color = 2, special = true, voiceVersion = 2, voice = "lineyou", legacyOption = "SpecWarn1222098blizzyou"})

local timerVoidBlastCD						= mod:NewCDCountTimer(20.5, 1297017, nil, nil, nil, 5)
local timerBlackHoleCD						= mod:NewCDCountTimer(20.5, 1300259, nil, nil, nil, 2)
local timerUmbralRuptureCD					= mod:NewCDCountTimer(20.5, 1296963, nil, nil, nil, 3)
local timerNetherDashCD						= mod:NewCDCountTimer(20.5, 1222098, nil, nil, nil, 3)
--Custom Aura Sounds
mod:AddAuraSoundOption(1225011, true, 1225011, 1, 1, "debuffyou", 17)--Ethereal Shards
--mod:AddAuraSoundOption(1222098, true, 1222098, 1, 1, "chargemove", 2)--Nether Dash

mod.vb.voidBlastCount = 0
mod.vb.blackHoleCount = 0
mod.vb.umbralRuptureCount = 0
mod.vb.netherDashCount = 0
local badStateDetected = false
local netherDashFinishTimes = {}
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		if self:IsTank() then warnVoidBlast:SetAlert(39, "defensive", 2, 2) end
		warnNetherDash:SetAlert(558, "lineyou", 17, 2, 0)
		warnBlackHole:SetAlert(41, "watchorb", 2, 2)
		warnUmbralRupture:SetAlert(782, "watchstep", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerVoidBlastCD:SetTimeline(39, onlyColor)
	timerBlackHoleCD:SetTimeline(41, onlyColor)
	timerNetherDashCD:SetTimeline(558, onlyColor)
	timerUmbralRuptureCD:SetTimeline(782, onlyColor)
end

function mod:OnLimitedCombatStart()
	self:TLCountReset()
	netherDashFinishTimes = {}
	self.vb.voidBlastCount = 1
	self.vb.blackHoleCount = 1
	self.vb.umbralRuptureCount = 1
	self.vb.netherDashCount = 1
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
	netherDashFinishTimes = {}
	self:UnregisterShortTermEvents()
end

do

	local function DashCheck(self, count)
		warnNetherDash:Show(count, "lineyou", 3)
	end

	local function timersAll(self, timer, timerExact, eventID)
		if timer == 31 then
			timerBlackHoleCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "blackHole", "blackHoleCount"))
		elseif timer == 16 then
			timerUmbralRuptureCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "umbralRupture", "umbralRuptureCount"))
		elseif timer == 25 then
			timerVoidBlastCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidBlast", "voidBlastCount"))
		elseif timer == 6 then
			timerNetherDashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "netherDash", "netherDashCount"))
			netherDashFinishTimes[eventID] = GetTime() + timerExact
			self:Schedule(timerExact, DashCheck, self, self.vb.netherDashCount)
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
			netherDashFinishTimes[eventID] = nil
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType and eventCount then
				if eventType == "voidBlast" then
					if self:IsTanking("player", "boss1", nil, true) then
						warnVoidBlast:Show()
						warnVoidBlast:Play("defensive")
					end
				elseif eventType == "blackHole" then
					warnBlackHole:Show(eventCount)
					warnBlackHole:Play("watchorb")
				elseif eventType == "umbralRupture" then
					warnUmbralRupture:Show(eventCount)
					warnUmbralRupture:Play("watchstep")
--				elseif eventType == "netherDash" then
					--Intercept has to be scheduled becuse ENCOUNETR_WARNING fires BEFORE bugged timer finished fires
--					warnNetherDash:Show(eventCount, "chargemove")
				end
			end
		elseif eventState == 3 then
			local expectedFinishTime = netherDashFinishTimes[eventID]
			netherDashFinishTimes[eventID] = nil
			if expectedFinishTime and GetTime() >= expectedFinishTime then
				--Blizzard reports completed Netherdash timers as state 3 after their expected expiry.
				self:TLCountFinish(eventID)
			else
				self:TLCountCancel(eventID)
			end
		end
	end
end
