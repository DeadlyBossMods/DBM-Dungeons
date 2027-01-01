local mod	= DBM:NewMod(968, "DBM-Party-WoD", 7, 476)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(76266)
mod:SetEncounterID(1701)
mod:SetUsedIcons(1)
mod:SetZone(1209)

mod:RegisterCombat("combat")

--NOTE: Solar Blast alternates between 12 and 27 second cd
if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(1253998, DBM_COMMON_L.ADD)--Cast Down -> Add

	--Regular Warnings
	local warnScorchingRay			= mod:Warning({type = "count", spellId = 1253538, color = 1, legacyOption = "announce1253538count"})
	local warnLensFlare				= mod:Warning({type = "count", spellId = 1253531, color = 1, legacyOption = "announce1253531count"})
	local warnCastDown				= mod:Warning({type = "blizztarget", spellId = 1253998, color = 3, noFilter = true, legacyOption = "announce1253998blizztarget"})

	--Special Warnings
	local warnCastDownCount			= mod:Warning({type = "count", spellId = 1253998, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn1253998count"})
	local warnSolarBlast		= mod:Warning({type = "interruptcount", spellId = 154396, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn154396interruptcount"})

	local timerScorchingRayCD		= mod:NewCDCountTimer(20.5, 1253538, nil, nil, nil, 3)
	local timerCastDownCD			= mod:NewCDCountTimer(20.5, 1253998, nil, nil, nil, 1, nil, DBM_COMMON_L.IMPORTANT_ICON..DBM_COMMON_L.DAMAGE_ICON)
	local timerSolarBlastCD			= mod:NewCDCountTimer(20.5, 154396, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerLensFlareCD			= mod:NewCDCountTimer(20.5, 1253531, nil, nil, nil, 3)

	--Custom Aura Sounds
	mod:AddAuraSoundOption(1253541, true, 1253541, 1, 1, "debuffyou", 17)--Scorching Ray
	--mod:AddAuraSoundOption(153954, true, 1253998, 1, 1, "targetyou", 2)--Cast Down (no longer a private aura post 4-14-26 hotfixes
	mod:AddAuraSoundOption(1253531, true, 1253531, 1, 1, "laserrun", 2)--Lens Flare

	mod.vb.scorchingRayCount = 0
	mod.vb.castDownCount = 0
	mod.vb.solarBlastCount = 0
	mod.vb.lensFlareCount = 0
	local nextTwelveIsCastDown = true
	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		if not dontSetAlerts then
			warnCastDownCount:SetAlert(310, "targetchange", 2, 2)
			warnSolarBlast:SetAlert(311, "kickcast", 2, 2)
		end
		timerScorchingRayCD:SetTimeline(309, onlyColor)
		timerCastDownCD:SetTimeline(310, onlyColor)
		timerSolarBlastCD:SetTimeline(311, onlyColor)
		timerLensFlareCD:SetTimeline(312, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.scorchingRayCount = 1
		self.vb.castDownCount = 1
		self.vb.solarBlastCount = 1
		self.vb.lensFlareCount = 1
		nextTwelveIsCastDown = true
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
			if timer == 5 or timer == 10 then--Scorching Ray
				timerScorchingRayCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "scorchingRay", "scorchingRayCount"))
			elseif timer == 8 then--Solar Blast
				timerSolarBlastCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "solarBlast", "solarBlastCount"))
			elseif timer == 30 then--Lens Flare
				timerLensFlareCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "lensFlare", "lensFlareCount"))
			elseif timer == 12 then--Cast Down or Solar Blast
				if nextTwelveIsCastDown then
					timerCastDownCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "castDown", "castDownCount"))
				else
					timerSolarBlastCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "solarBlast", "solarBlastCount"))
				end
				nextTwelveIsCastDown = not nextTwelveIsCastDown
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
					if eventType == "scorchingRay" then
						warnScorchingRay:Show(eventCount)
					elseif eventType == "castDown" then
						warnCastDown:Show(eventCount)
						warnCastDownCount:Show(eventCount)
						warnCastDownCount:Play("targetchange")
					elseif eventType == "solarBlast" then
						warnSolarBlast:Show(L.name, eventCount)
						warnSolarBlast:Play("kickcast")
					elseif eventType == "lensFlare" then
						warnLensFlare:Show(eventCount)
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 154055",
		"SPELL_CAST_START 154055",
		"SPELL_PERIODIC_DAMAGE 154043",
		"SPELL_ABSORBED 154043",
		"UNIT_DIED",
		"UNIT_SPELLCAST_SUCCEEDED boss1 boss2 boss3 boss4 boss5"--On a bad pull you can very much have 3-4 adds.
	)

	--TODO, had bugged transcriptor so no IEEU events. See if IEEU is better for adds joining fight.
	--Regular Warnings
	local warnCastDown			= mod:Warning({type = "target", spellId = 153954, color = 3, noFilter = true, legacyOption = "announce153954target"})
	local warnShielding			= mod:Warning({type = "target", spellId = 154055, color = 1, noFilter = true, legacyOption = "announce154055target"})

	--Special Warnings
	local warnCastDownSoon	= mod:Warning({type = "soon", spellId = 153954, color = 1, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn153954soon"})--Everyone, becaus it can grab healer too, which affects healer/tank
	local warnCastDownSwitch		= mod:Warning({type = "switch", spellId = 153954, color = 3, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "helpme", legacyOption = "SpecWarn153954switch"})--Only dps, because it's their job to stop it.
	local warnLensFlareCast	= mod:Warning({type = "spell", spellId = 154043, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn154043spell"})--If there is any way to find actual target, like maybe target scanning, this will be changed.
	local warnLensFlareGTFO		= mod:Warning({type = "gtfo", spellId = 154043, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn154043gtfo"})
	local warnAdd				= mod:Warning({type = "text", text = "specWarnAdd", color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob"})
	local warnShieldingInterrupt		= mod:Warning({type = "interrupt", spellId = 154055, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn154055interrupt2"})

	local timerLenseFlareCD		= mod:NewCDTimer(38, 154043, nil, nil, nil, 3)
	local timerCastDownCD		= mod:NewCDTimer(28, 153954, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

	mod:AddSetIconOption("SetIconOnCastDown", 153954, true, 0, {1})

	mod.vb.lastGrab = nil
	local skyTrashMod = DBM:GetModByName("SkyreachTrash")

	function mod:CastDownTarget(targetname, uId)
		if not targetname then return end
		self.vb.lastGrab = targetname
		warnCastDown:Show(self.vb.lastGrab)
		if self.Options.SetIconOnCastDown then
			self:SetIcon(self.vb.lastGrab, 1)
		end
	end

	function mod:OnCombatStart(delay)
		self.vb.lastGrab = nil
		timerCastDownCD:Start(15-delay)
		timerLenseFlareCD:Start(27.3-delay)
		if skyTrashMod and skyTrashMod.Options.RangeFrame and skyTrashMod.vb.debuffCount ~= 0 then--In case of bug where range frame gets stuck open from trash pulls before this boss.
			skyTrashMod.vb.debuffCount = 0--Fix variable
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 154055 then
			warnShielding:Show(args.destName)
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 154055 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnShieldingInterrupt:Show(args.sourceName)
			warnShieldingInterrupt:Play("kickcast")
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 154043 and destGUID == UnitGUID("player") and self:AntiSpam(2) then
			warnLensFlareGTFO:Show(spellName)
			warnLensFlareGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 76267 then--Solar Zealot
			if self.Options.SetIconOnCastDown and self.vb.lastGrab then
				self:SetIcon(self.vb.lastGrab, 0)
				self.vb.lastGrab = nil
			end
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 153954 then--Cast Down (4-5 sec before pre warning)
			warnCastDownSoon:Show()
			self:BossTargetScanner(76266, "CastDownTarget", 0.05, 15)
			warnCastDownSoon:Play("mobsoon")
		elseif spellId == 165834 then--Force Demon Creator to Ride Me
			--TODO, see if victom detectable here instead
			timerCastDownCD:Start()
			if self.vb.lastGrab and self.vb.lastGrab ~= UnitName("player") then
				warnCastDownSwitch:Show()
				warnCastDownSwitch:Play("helpme")
				warnCastDownSwitch:ScheduleVoice(2, "helpme2")
			end
		elseif spellId == 154049 then-- Call Adds
			warnAdd:Show()
			warnAdd:Play("killmob")
		elseif spellId == 154032 then--Actual Lens Flare cast. 154043 is not cast, despite SUCCESS event. It only fires if beam makes contact with a player. Then SPELL_CAST_SUCCESS and SPELL_AURA_APPLIED fire
			warnLensFlareCast:Show()
			warnLensFlareCast:Play("watchstep")
			timerLenseFlareCD:Start()
		end
	end
end
