local mod	= DBM:NewMod(966, "DBM-Party-WoD", 7, 476)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(76141)
mod:SetEncounterID(1699)
mod:SetZone(1209)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(154162, DBM_COMMON_L.GROUPSOAKS)--Energize -> Group Soaks

	local warnFierySmash	= mod:Warning({type = "count", spellId = 154115, color = 1, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn154115count"})
	local warnEnergizeCount		= mod:Warning({type = "count", spellId = 154162, color = 1, special = true, voiceVersion = 17, voice = "soakbeam", legacyOption = "SpecWarn154162count"})
	local warnSupernova		= mod:Warning({type = "count", spellId = 154135, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn154135count"})

	local timerSmashCD			= mod:NewCDCountTimer(20.5, 154115, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerEnergizeCD		= mod:NewCDCountTimer(20.5, 154162, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)
	local timerSupernovaCD		= mod:NewCDCountTimer(20.5, 154135, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)

	mod:AddAuraSoundOption(154132, true, 154115, 1, 3, "screwup", 18)--Failing at smash

	mod.vb.smashCount = 0
	mod.vb.energizeCount = 0
	mod.vb.supernovaCount = 0
	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		if not dontSetAlerts then
			if self:IsTank() then
				warnFierySmash:SetAlert(302, "frontal", 15, 1)
			end
			if not self:IsTank() then
				--Tank frontals are cast during soak
				--so do NOT tell tank to help with the soaking
				warnEnergizeCount:SetAlert(303, "soakbeam", 17, 1)
			end
			warnSupernova:SetAlert(304, "aesoon", 2, 2)
		end
		timerSmashCD:SetTimeline(302, onlyColor)
		timerEnergizeCD:SetTimeline(303, onlyColor)
		timerSupernovaCD:SetTimeline(304, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.smashCount = 1
		self.vb.energizeCount = 1
		self.vb.supernovaCount = 1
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
			if timer == 5 or timer == 10 or timer == 15 then--Fiery Smash
				timerSmashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "smash", "smashCount"))
			elseif timer == 6 or timer == 24 then--Energize
				timerEnergizeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "energize", "energizeCount"))
			elseif timer == 50 then--Supernova
				timerSupernovaCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "supernova", "supernovaCount"))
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
					if eventType == "smash" then
						if self:IsTank() then
							warnFierySmash:Show(eventCount)
							warnFierySmash:Play("frontal")
						end
					elseif eventType == "energize" then
						if not self:IsTank() then
							warnEnergizeCount:Show(eventCount)
							warnEnergizeCount:Play("soakbeam")
						end
					elseif eventType == "supernova" then
						warnSupernova:Show(eventCount)
						warnSupernova:Play("aesoon")
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 154110 154113 154135",
		"SPELL_AURA_APPLIED 154159"
	)


	--Add smash? it's a 1 sec cast, can it be dodged?
	--Regular Warnings
	local warnEnergize		= mod:Warning({type = "spell", spellId = 154159, color = 2, legacyOption = "announce154159spell"})

	--Special Warnings
	local warnBurst		= mod:Warning({type = "count", spellId = 154135, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn154135count"})
	local warnSmash		= mod:Warning({type = "dodge", spellId = 154110, color = 1, special = true, optionDefault = "Tank", optionVersion = 2, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn154110dodge2"})

	local timerEnergozeCD	= mod:NewNextTimer(20, 154159, nil, nil, nil, 5)
	local timerBurstCD		= mod:NewCDCountTimer(23, 154135, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)

	mod.vb.burstCount = 0

	function mod:OnCombatStart(delay)
		self.vb.burstCount = 0
		timerBurstCD:Start(20-delay, 1)
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 154135 then
			self.vb.burstCount = self.vb.burstCount + 1
			warnBurst:Show(self.vb.burstCount)
			warnBurst:Play("aesoon")
			timerBurstCD:Start(nil, self.vb.burstCount+1)
		elseif args:IsSpellID(154110, 154113) then
			warnSmash:Show()
			warnSmash:Play("watchstep")
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 154159 and self:AntiSpam(2, 1) then
			warnEnergize:Show()
			timerEnergozeCD:Start()
		end
	end
end
