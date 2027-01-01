local mod	= DBM:NewMod(1980, "DBM-Party-Legion", 13, 945)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(124872)
mod:SetEncounterID(2066)
mod:SetZone(1753)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--Regular Warnings
	local warnPhaseDash					= mod:Warning({type = "count", spellId = 1280064, color = 1, legacyOption = "announce1280064count"})
	local warnShadowPounce				= mod:Warning({type = "count", spellId = 245738, color = 1, legacyOption = "announce245738count"})

	--Special Warnings
	local warnVoidBomb				= mod:Warning({type = "count", spellId = 247175, color = 1, special = true, voiceVersion = 2, voice = "bombsoon", legacyOption = "SpecWarn247175count"})
	local warnOverload				= mod:Warning({type = "count", spellId = 1263523, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1263523count"})

	local timerVoidBombCD				= mod:NewCDCountTimer(20.5, 247175, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	local timerPhaseDashCD				= mod:NewCDCountTimer(20.5, 1280064, nil, nil, nil, 3)
	local timerShadowPounceCD			= mod:NewCDCountTimer(20.5, 245738, nil, nil, nil, 3)
	local timerOverloadCD				= mod:NewCDCountTimer(20.5, 1263523, nil, nil, nil, 2)

	mod:AddCustomAlertSoundOption(248831, "HasInterrupt", 2)--Dread Screech
	mod:AddAuraSoundOption(1280064, true, 1280064, 1, 1, "lineyou", 17)--Phase Dash
	--mod:AddAuraSoundOption(245742, true, 245742, 2, 1, "targetyou", 2)--Shadow Pounce

	mod.vb.voidBombCount = 0
	mod.vb.phaseDashCount = 0
	mod.vb.shadowPounceCount = 0
	mod.vb.overloadCount = 0
	local overloadBuggedEventIDs = {}
	local state3FinishTolerance = 2
	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			warnVoidBomb:SetAlert(234, "bombsoon", 1, 2)
			warnOverload:SetAlert(243, "aesoon", 2, 2)
		end
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerVoidBombCD:SetTimeline(234, onlyColor)
		timerPhaseDashCD:SetTimeline(235, onlyColor)
		timerShadowPounceCD:SetTimeline(237, onlyColor)
		timerOverloadCD:SetTimeline(243, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		-- No timeline event exists for Dread Screech; keep legacy warning object
		self:EnableAlertOptions(248831, 236, "kickcast", 2, 2, 0)

		self:TLCountReset()
		overloadBuggedEventIDs = {}
		self.vb.voidBombCount = 1
		self.vb.phaseDashCount = 1
		self.vb.shadowPounceCount = 1
		self.vb.overloadCount = 1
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
		overloadBuggedEventIDs = {}
		self:UnregisterShortTermEvents()
	end

	do
		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
			--Logic confirmed against M+ only
			if timer == 4 or timer == 12 then--Shadow Pounce (opener 4s, regular 12s)
				timerShadowPounceCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "shadowpounce", "shadowPounceCount"))
			elseif timer == 6 or timer == 10 then--Void Bomb (short 6s, long 10s)
				timerVoidBombCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "voidbomb", "voidBombCount"))
			elseif timer == 20 then--Phase Dash
				timerPhaseDashCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "phasedash", "phaseDashCount"))
			elseif timer == 32 then--Overload
				overloadBuggedEventIDs[eventID] = GetTime() + timerExact
				timerOverloadCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "overload", "overloadCount"))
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
				overloadBuggedEventIDs[eventID] = nil
				local eventType, eventCount = self:TLCountFinish(eventID)
				if eventType and eventCount then
					if eventType == "voidbomb" then
						warnVoidBomb:Show(eventCount)
						warnVoidBomb:Play("bombsoon")
					elseif eventType == "phasedash" then
						warnPhaseDash:Show(eventCount)
					elseif eventType == "shadowpounce" then
						warnShadowPounce:Show(eventCount)
					elseif eventType == "overload" then
						warnOverload:Show(eventCount)
						warnOverload:Play("aesoon")
					end
				end
			elseif eventState == 3 then
				local expectedOverloadEnd = overloadBuggedEventIDs[eventID]
				if expectedOverloadEnd and math.abs(GetTime() - expectedOverloadEnd) <= state3FinishTolerance then
					overloadBuggedEventIDs[eventID] = nil
					local eventType, eventCount = self:TLCountFinish(eventID)
					if eventType == "overload" and eventCount then
						warnOverload:Show(eventCount)
						warnOverload:Play("aesoon")
					end
				else
					self:TLCountCancel(eventID)
				end
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 245802 248831",
		"SPELL_CAST_SUCCESS 247245",
		"SPELL_AURA_APPLIED 247245",
	--	"SPELL_AURA_REMOVED 247245",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--TODO, see if swoop/screech target can be identified
	--Void Hunter
	--Regular Warnings
	local warnUmbralFlanking				= mod:Warning({type = "target", spellId = 247245, color = 2, legacyOption = "announce247245target"})
	local warnVoidTrap						= mod:Warning({type = "spell", spellId = 246026, color = 2, voiceVersion = 2, legacyOption = "announce246026spell"})
	--local warnDreadScreech					= mod:Warning({type = "cast", spellId = 248831, color = 1, legacyOption = "announce248831cast"})

	--Special Warnings
	--local warnHuntersRush				= mod:Warning({type = "defensive", spellId = 247145, color = 1, special = true, voiceVersion = 2})
	local warnOverloadTrap				= mod:Warning({type = "dodge", spellId = 247206, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn247206dodge"})
	local warnUmbralFlankingMoveAway			= mod:Warning({type = "moveaway", spellId = 247245, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn247245moveaway"})
	local yellUmbralFlanking				= mod:NewYell(247245)
	local warnRavagingDarkness			= mod:Warning({type = "dodge", spellId = 245802, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn245802dodge"})
	local warnDreadScreechInterrupt				= mod:Warning({type = "interrupt", spellId = 248831, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn248831interrupt"})

	local timerVoidTrapCD					= mod:NewCDTimer(15.8, 246026, nil, nil, nil, 3)
	local timerOverloadTrapCD				= mod:NewCDTimer(20.6, 247206, nil, nil, nil, 3)
	local timerRavagingDarknessCD			= mod:NewCDTimer(8.8, 245802, nil, nil, nil, 3)
	local timerUmbralFlankingCD				= mod:NewCDTimer(35.2, 247245, nil, nil, nil, 3)
	local timerScreechCD					= mod:NewCDTimer(15.4, 248831, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)

	function mod:OnCombatStart(delay)
		timerRavagingDarknessCD:Start(5.5-delay)
		timerVoidTrapCD:Start(8.8-delay)
		timerOverloadTrapCD:Start(12.5-delay)
		timerUmbralFlankingCD:Start(20.4-delay)
		if self:IsHard() then
			--Stuff
			timerScreechCD:Start(6.2-delay)
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 245802 then
			warnRavagingDarkness:Show()
			warnRavagingDarkness:Play("watchstep")
			timerRavagingDarknessCD:Start()
		elseif spellId == 248831 then
			warnDreadScreechInterrupt:Show(args.sourceName)
			warnDreadScreechInterrupt:Play("kickcast")
			timerScreechCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 247245 then
			timerUmbralFlankingCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 247245 then
			warnUmbralFlanking:CombinedShow(0.3, args.destName)
			if args:IsPlayer() then
				warnUmbralFlankingMoveAway:Show()
				warnUmbralFlankingMoveAway:Play("scatter")
				yellUmbralFlanking:Yell()
			end
	--	elseif spellId == 247145 then
	--		if self:IsTanking("player", "boss1", nil, true) then
	--			warnHuntersRush:Show()
	--			warnHuntersRush:Play("defensive")
	--		end
		end
	end

	--[[
	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 247245 then

		end
	end

	function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
		if msg:find("inv_misc_monsterhorn_03") then

		end
	end
	--]]

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 247175 then--Void Trap
			warnVoidTrap:Show()
			warnVoidTrap:Play("watchstep")
			timerVoidTrapCD:Start()
		elseif spellId == 247206 then--Overload Trap
			warnOverloadTrap:Show()
			warnOverloadTrap:Play("watchstep")
			timerOverloadTrapCD:Start()
		end
	end
end
