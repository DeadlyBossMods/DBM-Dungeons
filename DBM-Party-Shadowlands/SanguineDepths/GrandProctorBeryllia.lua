local mod	= DBM:NewMod(2421, "DBM-Party-Shadowlands", 8, 1189)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(162102)
mod:SetEncounterID(2362)
mod:SetZone(2284)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnIronSpikes		= mod:Warning({type = "count", spellId = 325254, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnRiteOfSupremacy	= mod:Warning({type = "count", spellId = 325791, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnAgonize			= mod:Warning({type = "count", spellId = 328593, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnEndlessTorment	= mod:Warning({type = "count", spellId = 326039, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerIronSpikesCD		= mod:NewCDCountTimer(20.5, 325254, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	--local timerRiteOfSupremacyCD	= mod:NewCDCountTimer(20.5, 325791, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerAgonizeCD			= mod:NewCDCountTimer(20.5, 328593, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
	--local timerEndlessTormentCD	= mod:NewCDCountTimer(20.5, 326039, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(325885, true, 326039, 1, 1, "placeholder", 2)--Anguished Cries (Endless Torment)
	--mod:AddAuraSoundOption(328737, true, 325791, 1, 1, "placeholder", 2)--Fragment of Radiance (Rite of Supremacy)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnIronSpikes:SetAlert(1069, "placeholder", 2, 2)
			--warnRiteOfSupremacy:SetAlert(1070, "placeholder", 2, 2)
			--warnAgonize:SetAlert(1071, "placeholder", 2, 2)
			--warnEndlessTorment:SetAlert(1072, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerIronSpikesCD:SetTimeline(1069, onlyColor)
		--timerRiteOfSupremacyCD:SetTimeline(1070, onlyColor)
		--timerAgonizeCD:SetTimeline(1071, onlyColor)
		--timerEndlessTormentCD:SetTimeline(1072, onlyColor)
	end
	--]]

	function mod:OnLimitedCombatStart()
		--self:TLCountReset()
		--[[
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
		--]]
	end

	function mod:OnCombatEnd()
		--self:TLCountReset()
		--self:UnregisterShortTermEvents()
	end

	--[[
	do
		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		end
	end
	--]]

else

	mod:RegisterEventsInCombat(
	--	"SPELL_AURA_APPLIED",
		"SPELL_CAST_START 325254 325360 326039"
	--	"SPELL_CAST_SUCCESS",
	--	"SPELL_PERIODIC_DAMAGE",
	--	"SPELL_PERIODIC_MISSED",
	--	"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--[[
	(ability.id = 325254 or ability.id = 325360 or ability.id = 326039) and type = "begincast"
	--]]
	--TODO, more info needed, like how many people can get protection and how much, and how to show it, infoframe?
	--TODO, fine tune range frame to not show when endless torment isn't being cast
	--TODO, more timer data verification
	--Regular Warnings
	local warnRiteofSupremacy			= mod:Warning({type = "cast", spellId = 325360, color = 3, legacyOption = "announce325360cast"})

	--Special Warnings
	local warnIronSpikes			= mod:Warning({type = "defensive", spellId = 325254, color = 1, special = true, optionVersion = 2, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn325254defensive2"})
	local warnEndlessTorment		= mod:Warning({type = "moveaway", spellId = 326039, color = 2, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn326039moveaway"})
	--local warnGTFO					= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8})

	local timerIronSpikesCD				= mod:NewCDTimer(31.6, 325254, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Change to next if the custom rule for 2nd cast works out good
	local timerRiteofSupremacyCD		= mod:NewNextCountTimer(34.5, 325360, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerRiteofSupremacy			= mod:NewCastTimer(10, 325360, nil, nil, nil, 5, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerEndlessTormentCD			= mod:NewNextTimer(38.8, 326039, nil, nil, nil, 2)


	mod.vb.spikesCast = 0
	mod.vb.tormentCast = 0
	mod.vb.riteCast = 0
	local tormentTimers = {24.2, 11.3, 32.7, 39.7, 11.3, 31.1}
	local spikesTimers = {3.5, 44.1, 32.7, 50.6}
	local riteTimers = {11, 38.9, 40, 42.5}

	function mod:OnCombatStart(delay)
		self.vb.spikesCast = 0
		self.vb.tormentCast = 0
		self.vb.riteCast = 0
		timerIronSpikesCD:Start(3.5-delay)
		timerRiteofSupremacyCD:Start(11-delay, 1)
		timerEndlessTormentCD:Start(24.2-delay)
	end


	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 325254 then
			self.vb.spikesCast = self.vb.spikesCast + 1
			if self:IsTanking("player", "boss1", nil, true) then
				warnIronSpikes:Show()
				warnIronSpikes:Play("defensive")
			end
			local timer = spikesTimers[self.vb.spikesCast+1] or 32.7
			timerIronSpikesCD:Start(timer)
		elseif spellId == 325360 then
			self.vb.riteCast = self.vb.riteCast + 1
			warnRiteofSupremacy:Show()
			timerRiteofSupremacy:Start()
			local timer = riteTimers[self.vb.riteCast+1] or 38.9
			timerRiteofSupremacyCD:Start(timer, self.vb.riteCast + 1)
		elseif spellId == 326039 then
			self.vb.tormentCast = self.vb.tormentCast + 1
			warnEndlessTorment:Show()
			warnEndlessTorment:Play("range5")
			local timer = tormentTimers[self.vb.tormentCast+1] or 11.3
			timerEndlessTormentCD:Start(timer)
		end
	end
end
