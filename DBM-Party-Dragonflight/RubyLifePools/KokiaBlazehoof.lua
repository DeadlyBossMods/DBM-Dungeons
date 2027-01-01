local mod	= DBM:NewMod(2485, "DBM-Party-Dragonflight", 7, 1202)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(189232)
mod:SetEncounterID(2606)
mod:SetZone(2521)
--mod:SetHotfixNoticeRev(20220322000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

DBM:RegisterAltSpellName(372864, DBM_COMMON_L.BIG_ADD)--Ritual of Blazebinding --> Big Add
DBM:RegisterAltSpellName(372110, DBM_COMMON_L.FRONTAL)--Molten Boulder --> Frontal
DBM:RegisterAltSpellName(372858, DBM_COMMON_L.TANKBUSTER)--Searing Blows --> Tank Buster
if DBM:IsRestricted() then
	--Regular Warnings
	--local warnBaitBoulder							= mod:Warning({type = "bait", spellId = 372107, color = 2, preWarnTime = 8})--Hardcode later
	--local warnBaitAdd								= mod:Warning({type = "bait", spellId = 372863, color = 2, optionDefault = false, optionVersion = 2, preWarnTime = 8})--Hardcode later

	--Special Warnings
	local warnSearingBlows						= mod:Warning({type = "defensive", spellId = 372858, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn372858defensive"})
	local warnMoltenBoulder						= mod:Warning({type = "dodgecount", spellId = 372110, color = 1, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn372110dodgecount"})
	local warnRitualofBlazebinding				= mod:Warning({type = "blizztarget", spellId = 372864, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn372864blizztarget"})
	--local warnBurnout							= mod:Warning({type = "run", spellId = 373087, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun"})

	local timerSearingBlowsCD						= mod:NewCDCountTimer(30, 372858, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)
	local timerMoltenBoulderCD						= mod:NewCDCountTimer(30, 372110, nil, nil, nil, 3)
	local timerRitualofBlazebindingCD				= mod:NewCDCountTimer(30, 372864, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

	mod:AddAuraSoundOption(372865, true, 372864, 1, 1, "targetyou", 2, 0)--Ritual of Blazebinding
	mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)--Scorched Earth

	local badStateDetected = false
	local nextFortyIsRitual = true
	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			if self:IsTank() then
				warnSearingBlows:SetAlert(884, "defensive", 2)
			end
			warnMoltenBoulder:SetAlert(883, "frontal", 15)
			warnRitualofBlazebinding:SetAlert(882, "killmob", 2)
			--warnBurnout:SetAlert(0, "justrun", 2)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerSearingBlowsCD:SetTimeline(884, onlyColor)
		timerMoltenBoulderCD:SetTimeline(883, onlyColor)
		timerRitualofBlazebindingCD:SetTimeline(882, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.searingCount = 1
		self.vb.boulderCount = 1
		self.vb.ritualCount = 1
		nextFortyIsRitual = true
		if DBM.Options.HardcodedTimer and not badStateDetected then
			self:IgnoreBlizzardAPI()
			self:RegisterShortTermEvents("ENCOUNTER_TIMELINE_EVENT_ADDED", "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED")
			setFallback(self, true)
		else
			setFallback(self)
		end
	end

	function mod:OnCombatEnd()
		self:TLCountReset()
		self:UnregisterShortTermEvents()
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 or badStateDetected then return end
		local eventID = eventInfo.id
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		if timer == 8 then
			timerRitualofBlazebindingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "ritual", "ritualCount"))
		elseif timer == 19 or timer == 20 then
			timerMoltenBoulderCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "boulder", "boulderCount"))
		elseif timer == 28 then
			timerSearingBlowsCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "searing", "searingCount"))
		elseif timer == 40 then
			if nextFortyIsRitual then
				timerRitualofBlazebindingCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "ritual", "ritualCount"))
			else
				timerSearingBlowsCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "searing", "searingCount"))
			end
			nextFortyIsRitual = not nextFortyIsRitual
		else
			badStateDetected = true
			self:ResumeBlizzardAPI()
			self:UnregisterShortTermEvents()
			setFallback(self)
			DBM:Debug("|cffff0000Failed to match encounter timeline events to expected timers, falling back to Blizzard API|r", nil, true, nil, true)
		end
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if not eventState then return end
		if eventState == 2 then
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType == "searing" and eventCount then
				if self:IsTanking("player", "boss1", nil, true) then
					warnSearingBlows:Show()
					warnSearingBlows:Play("defensive")
				end
			elseif eventType == "boulder" and eventCount then
				warnMoltenBoulder:Show(eventCount)
				warnMoltenBoulder:Play("frontal")
			elseif eventType == "ritual" and eventCount then
				warnRitualofBlazebinding:Show(eventCount, "killmob")
			end
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 372107 372863 373017 373087 384823",
		"SPELL_CAST_SUCCESS 372858",
		"SPELL_AURA_APPLIED 372858",
	--	"SPELL_AURA_REMOVED"
		"SPELL_PERIODIC_DAMAGE 372820",
		"SPELL_PERIODIC_MISSED 372820",
		"UNIT_DIED"
	--	"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--TODO, track https://www.wowhead.com/beta/spell=372860/searing-wounds stacks? there isn't a tank swap so it feels like something that naturally falls off somehow
	--TODO, verify Molten Boulder target scan
	--[[
	(ability.id = 372107 or ability.id = 372863) and type = "begincast"
	 or ability.id = 372858 and type = "cast"
	 or (ability.id = 373017 or ability.id = 373087) and type = "begincast"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--Regular Warnings
	local warnBurnout								= mod:Warning({type = "cast", spellId = 373087, color = 3, legacyOption = "announce373087cast"})
	local warnInferno								= mod:Warning({type = "cast", spellId = 384823, color = 2, legacyOption = "announce384823cast"})
	local warnBaitBoulder							= mod:Warning({type = "bait", spellId = 372107, color = 2, preWarnTime = 8, voiceVersion = 2, legacyOption = "announce372107bait"})
	local warnBaitAdd								= mod:Warning({type = "bait", spellId = 372863, color = 2, optionDefault = false, optionVersion = 2, preWarnTime = 8, voiceVersion = 2, legacyOption = "announce372863bait2"})

	--Special Warnings
	local warnSearingBlows						= mod:Warning({type = "defensive", spellId = 372858, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn372858defensive"})
	local warnMoltenBoulder						= mod:Warning({type = "dodgecount", spellId = 372107, color = 1, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn372107dodgecount"})
	local yellMoltenBoulder							= mod:NewYell(372107)
	local warnRitualofBlazebinding				= mod:Warning({type = "switchcount", spellId = 372863, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn372863switchcount"})
	local warnRoaringBlaze						= mod:Warning({type = "interruptcount", spellId = 373017, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kick2r", legacyOption = "SpecWarn373017interruptcount2"})
	local warnBurnoutRun							= mod:Warning({type = "run", spellId = 373087, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn373087run"})
	local warnGTFO								= mod:Warning({type = "gtfo", spellId = 372820, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn372820gtfo"})

	local timerSearingBlowsCD						= mod:NewCDTimer(32.7, 372858, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)
	local timerMoltenBoulderCD						= mod:NewCDCountTimer(16.9, 372107, nil, nil, nil, 3)
	local timerRitualofBlazebindingCD				= mod:NewCDCountTimer(33.9, 372863, nil, nil, nil, 1)

	local castsPerGUID = {}

	mod.vb.ritualCount = 0
	mod.vb.boulderCount = 0
	mod.vb.addsAlive = 0

	function mod:BoulderTarget(targetname)
		if not targetname then return end
		if targetname == UnitName("player") then
			yellMoltenBoulder:Yell()
		end
	end

	function mod:OnCombatStart(delay)
		self.vb.ritualCount = 0
		self.vb.boulderCount = 0
		self.vb.addsAlive = 0
		table.wipe(castsPerGUID)
		timerRitualofBlazebindingCD:Start(6.9-delay, 1)
		timerMoltenBoulderCD:Start(14.2-delay, 1)
		timerSearingBlowsCD:Start(21.4-delay)
	end

	function mod:OnCombatEnd()
		table.wipe(castsPerGUID)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 372107 then
			self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "BoulderTarget", 0.1, 8, true)
			self.vb.boulderCount = self.vb.boulderCount + 1
			warnMoltenBoulder:Show(self.vb.boulderCount)
			warnMoltenBoulder:Play("shockwave")
			timerMoltenBoulderCD:Start(nil, self.vb.boulderCount+1)
			warnBaitBoulder:ScheduleVoice(13.4, "bait")--3.5 seconds before
		elseif spellId == 372863 then
			self.vb.ritualCount = self.vb.ritualCount + 1
			warnRitualofBlazebinding:Show(self.vb.ritualCount)
			warnRitualofBlazebinding:Play("killmob")
			timerRitualofBlazebindingCD:Start(nil, self.vb.ritualCount+1)
			warnBaitAdd:ScheduleVoice(29.2, "bait")--3.5 seconds before
		elseif spellId == 373017 then
			if not castsPerGUID[args.sourceGUID] then
				castsPerGUID[args.sourceGUID] = 0
				self.vb.addsAlive = self.vb.addsAlive + 1
			end
			castsPerGUID[args.sourceGUID] = castsPerGUID[args.sourceGUID] + 1
			local count = castsPerGUID[args.sourceGUID]
			--Scope it to only target/focus if more than 1 add is up else no scoping
			if self.vb.addsAlive <= 1 or self:CheckInterruptFilter(args.sourceGUID, false, false) then
				warnRoaringBlaze:Show(args.sourceName, count)
				if count == 1 then
					warnRoaringBlaze:Play("kick1r")
				elseif count == 2 then
					warnRoaringBlaze:Play("kick2r")
				elseif count == 3 then
					warnRoaringBlaze:Play("kick3r")
				elseif count == 4 then
					warnRoaringBlaze:Play("kick4r")
				elseif count == 5 then
					warnRoaringBlaze:Play("kick5r")
				else
					warnRoaringBlaze:Play("kickcast")
				end
			end
		elseif spellId == 373087 then
			if (warnBurnoutRun.option and self.Options[warnBurnoutRun.option]) then
				warnBurnoutRun:Show()
				warnBurnoutRun:Play("justrun")
			else
				warnBurnout:Show()
			end
		elseif spellId == 384823 then
			warnInferno:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 372858 then
			timerSearingBlowsCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 372858 then
			if self:IsTanking("player", "boss1", nil, true) then
				warnSearingBlows:Show()
				warnSearingBlows:Play("defensive")
			end
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 372820 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 189886 then--Blazebound Firestorm
			if self.vb.addsAlive > 0 then
				self.vb.addsAlive = self.vb.addsAlive - 1
			end
		end
	end
end
