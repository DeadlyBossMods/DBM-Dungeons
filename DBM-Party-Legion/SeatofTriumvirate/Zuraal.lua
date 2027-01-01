local mod	= DBM:NewMod(1979, "DBM-Party-Legion", 13, 945)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(124871)
mod:SetEncounterID(2065)
mod:SetUsedIcons(1)
mod:SetZone(1753)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(1268916, DBM_COMMON_L.FRONTAL)--Null Palm -> Frontal
	DBM:RegisterAltSpellName(1263304, DBM_COMMON_L.AOEDAMAGE)--Crashing Void -> AOE Damage

	--Regular Warnings
	local warnDecimate					= mod:Warning({type = "count", spellId = 1263282, color = 1, legacyOption = "announce1263282count"})

	--Special Warnings
	local warnNullPalm				= mod:Warning({type = "count", spellId = 1268916, color = 2, special = true, voiceVersion = 2, voice = "frontal", legacyOption = "SpecWarn1268916count"})
	local warnOozingSlam			= mod:Warning({type = "count", spellId = 1263399, color = 2, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn1263399count"})
	local warnVoidSlash				= mod:Warning({type = "count", spellId = 1263440, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1263440count"})
	local warnCrashingVoid			= mod:Warning({type = "count", spellId = 1263304, color = 2, special = true, voiceVersion = 2, voice = "pullin", legacyOption = "SpecWarn1263304count"})

	local timerNullPalmCD				= mod:NewCDCountTimer(20.5, 1268916, nil, nil, nil, 3)
	local timerDecimateCD				= mod:NewCDCountTimer(20.5, 1263282, nil, nil, nil, 3)
	local timerOozingSlamCD				= mod:NewCDCountTimer(20.5, 1263399, nil, nil, nil, 1, nil, DBM_COMMON_L.MYTHIC_ICON)
	local timerVoidSlashCD				= mod:NewCDCountTimer(20.5, 1263440, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerCrashingVoidCD			= mod:NewCDCountTimer(20.5, 1263304, nil, nil, nil, 2)

	mod:AddAuraSoundOption(244588, true, 244588, 2, 1, "watchfeet", 8)--Void Sludge (GTFO)

	mod.vb.nullPalmCount = 0
	mod.vb.decimateCount = 0
	mod.vb.oozingSlamCount = 0
	mod.vb.voidSlashCount = 0
	mod.vb.crashingVoidCount = 0
	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			warnNullPalm:SetAlert(223, "frontal", 15, 2)
			warnOozingSlam:SetAlert(225, "mobsoon", 2, 2)
			warnVoidSlash:SetAlert(226, "defensive", 2, 2)
			warnCrashingVoid:SetAlert(238, "pullin", 12, 2)
		end
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerNullPalmCD:SetTimeline(223, onlyColor)
		timerDecimateCD:SetTimeline(224, onlyColor)
		timerOozingSlamCD:SetTimeline(225, onlyColor)
		timerVoidSlashCD:SetTimeline(226, onlyColor)
		timerCrashingVoidCD:SetTimeline(238, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.nullPalmCount = 1
		self.vb.decimateCount = 1
		self.vb.oozingSlamCount = 1
		self.vb.voidSlashCount = 1
		self.vb.crashingVoidCount = 1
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
			if timer > 60 then return end--Placeholder timers that get overwritten later (such as 103 null palm, 102 oozing slam)
			if timer == 16 then--Null Palm
				timerNullPalmCD:Stop()--Boss does a lot of canceling/restarting of bars to resolve spell queuing
				timerNullPalmCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "nullpalm", "nullPalmCount"))
			elseif timer == 7 or timer == 28 then--Decimate
				timerDecimateCD:Stop()--Boss does a lot of canceling/restarting of bars to resolve spell queuing
				timerDecimateCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "decimate", "decimateCount"))
			elseif timer == 22 then--Oozing Slam
				timerOozingSlamCD:Stop()--Boss does a lot of canceling/restarting of bars to resolve spell queuing
				timerOozingSlamCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "oozingslam", "oozingSlamCount"))
			elseif timer == 4 or timer == 40 then--Void Slash
				timerVoidSlashCD:Stop()--Boss does a lot of canceling/restarting of bars to resolve spell queuing
				timerVoidSlashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidslash", "voidSlashCount"))
			elseif timer == 50 then--Crashing Void
				timerCrashingVoidCD:Stop()--Boss does a lot of canceling/restarting of bars to resolve spell queuing
				timerCrashingVoidCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "crashingvoid", "crashingVoidCount"))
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
					if eventType == "nullpalm" then
						warnNullPalm:Show(eventCount)
						warnNullPalm:Play("frontal")
					elseif eventType == "decimate" then
						warnDecimate:Show(eventCount)
					elseif eventType == "oozingslam" then
						warnOozingSlam:Show(eventCount)
						warnOozingSlam:Play("mobsoon")
					elseif eventType == "voidslash" then
						if self:IsTank() then
							warnVoidSlash:Show(eventCount)
							warnVoidSlash:Play("defensive")
						end
					elseif eventType == "crashingvoid" then
						warnCrashingVoid:Show(eventCount)
						warnCrashingVoid:Play("pullin")
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 246134 244579",
		"SPELL_CAST_SUCCESS 244602",
		"SPELL_AURA_APPLIED 244657 244621",
		"SPELL_AURA_REMOVED 244657 244621",
		"SPELL_DAMAGE 244433",
	--	"CHAT_MSG_RAID_BOSS_EMOTE",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--TODO, more timer updates, warning tweaks, countdowns
	--TODO, personal alternate power and warn when extra action is ready to leave Umbra Shift
	--Void Brute
	--Regular Warnings
	--local warnNullPalm					= mod:Warning({type = "spell", spellId = 246134, color = 1, optionDefault = "Tank"})
	local warnUmbraShift					= mod:Warning({type = "target", spellId = 244433, color = 2, legacyOption = "announce244433target"})
	local warnFixate						= mod:Warning({type = "target", spellId = 244657, color = 2, legacyOption = "announce244657target"})
	local warnVoidTear						= mod:Warning({type = "target", spellId = 244621, color = 0, legacyOption = "announce244621target"})

	--Special Warnings
	local warnNullPalmDodge					= mod:Warning({type = "dodge", spellId = 246134, color = 2, special = true, optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn246134dodge2"})
	local warnCoalescedVoid				= mod:Warning({type = "switch", spellId = 244602, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn244602switch"})
	local warnUmbraShiftYou				= mod:Warning({type = "you", spellId = 244433, color = 1, special = true, voiceVersion = 5, voice = "teleyou", legacyOption = "SpecWarn244433you"})
	local warnFixateRun					= mod:Warning({type = "run", spellId = 244657, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn244657run"})

	local timerNullPalmCD					= mod:NewCDTimer(10.9, 246134, nil, nil, nil, 3)
	local timerDeciminateCD					= mod:NewCDTimer(12.1, 244579, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerCoalescedVoidCD				= mod:NewCDTimer(12.1, 244602, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerUmbraShiftCD					= mod:NewCDTimer(12, 244433, nil, nil, nil, 6)
	local timerVoidTear						= mod:NewBuffActiveTimer(20, 244621, nil, nil, nil, 6)

	mod:AddSetIconOption("SetIconOnFixate", 244657, true, 0, {1})

	function mod:OnCombatStart(delay)
		timerNullPalmCD:Start(10-delay)
		timerDeciminateCD:Start(17.5-delay)
		timerCoalescedVoidCD:Start(19.5-delay)
		timerUmbraShiftCD:Start(40.5-delay)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 246134 then
			warnNullPalmDodge:Show()
			warnNullPalmDodge:Play("shockwave")
			timerNullPalmCD:Start()
		elseif spellId == 244579 then
			timerDeciminateCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 244602 then
			warnCoalescedVoid:Show()
			warnCoalescedVoid:Play("killmob")
			--timerCoalescedVoidCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 244657 then
			if args:IsPlayer() then
				warnFixateRun:Show()
				warnFixateRun:Play("justrun")
				warnFixateRun:ScheduleVoice(1, "keepmove")
			else
				warnFixate:Show(args.destName)
			end
			if self.Options.SetIconOnFixate then
				self:SetIcon(args.destName, 1)
			end
		elseif spellId == 244621 then--Void Tear
			warnVoidTear:Show(args.destName)
			timerVoidTear:Start()
			--Cancel Timers
			timerNullPalmCD:Stop()
			timerDeciminateCD:Stop()
			timerCoalescedVoidCD:Stop()
			timerUmbraShiftCD:Stop()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 244657 then
			if self.Options.SetIconOnFixate then
				self:SetIcon(args.destName, 0)
			end
		elseif spellId == 244621 then--Void Tear
			--Resume timers (TODO, need log, for heroic the boss died with this buff)
			--timerNullPalmCD:Start(10)
			--timerDeciminateCD:Start(17.5)
			--timerCoalescedVoidCD:Start(19.5)
			--timerUmbraShiftCD:Start(40.5)
		end
	end

	function mod:SPELL_DAMAGE(_, _, _, _, destGUID, destName, _, _, spellId)
		if spellId == 244433 then
			if destGUID == UnitGUID("player") then
				warnUmbraShiftYou:Show()
				warnUmbraShiftYou:Play("teleyou")
			else
				warnUmbraShift:Show(destName)
			end
		end
	end

	--[[
	function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
		if msg:find("inv_misc_monsterhorn_03") then

		end
	end
	--]]

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 247576 then--Umbra Shift
			--timerUmbraShiftCD:Start()
		end
	end
end
