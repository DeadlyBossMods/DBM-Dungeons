local mod	= DBM:NewMod(2488, "DBM-Party-Dragonflight", 7, 1202)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(188252)
mod:SetEncounterID(2609)
mod:SetZone(2521)
mod:SetHotfixNoticeRev(20221126000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	local warnHailburst							= mod:Warning({type = "dodge", spellId = 1307297, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1307297dodge"})
	local warnChillStorm						= mod:Warning({type = "blizzyou", spellId = 1307308, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn1307308blizzyou"})
	--local warnFrostOverload						= mod:Warning({type = "switch", spellId = 373686, color = 1, special = true, voiceVersion = 2, difficulty = 4, voice = "attackshield", legacyOption = "SpecWarn373686switch"})--Seems unused
	local warnAwakenWhelps						= mod:Warning({type = "count", spellId = 373046, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn373046count"})

	local timerChillstormCD							= mod:NewCDCountTimer(30, 1307308, nil, nil, nil, 3)
	local timerHailburstCD							= mod:NewCDCountTimer(30, 1307297, nil, nil, nil, 3)
	--local timerFrostOverloadCD					= mod:NewCDTimer(8.5, 373686, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Cast after each whelps, which is health based

	mod:AddAuraSoundOption(372963, true, 1307308, 1, 2, "watchfeet", 8, 0)--Storm's Eye

	local badStateDetected = false
	local nextTwentyFourIsHailburst = true
	local batchTimerValues = {
		[24] = true,
	}
	---@param self DBMMod
	---@param eventID number
	local function resolveTwentyFourTimer(self, eventID)
		if nextTwentyFourIsHailburst then
			nextTwentyFourIsHailburst = false
			return timerHailburstCD, "hailburst", "hailburstCount"
		else
			nextTwentyFourIsHailburst = true
			return timerChillstormCD, "chillstorm", "chillstormCount"
		end
	end
	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			warnHailburst:SetAlert(866, "watchstep", 2)
			warnChillStorm:SetAlert(867, "runout", 2, 2, 0)
	--		warnFrostOverload:SetAlert(868, "attackshield", 2, 2, 0)
			warnAwakenWhelps:SetAlert(869, "mobsoon", 2, 3, 0)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerChillstormCD:SetTimeline(867, onlyColor)
		timerHailburstCD:SetTimeline(866, onlyColor)
		--timerFrostOverloadCD:SetTimeline(0, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self:TLBatchReset()
		self.vb.hailburstCount = 1
		self.vb.chillstormCount = 1
		nextTwentyFourIsHailburst = true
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
		self:TLBatchReset()
		self:UnregisterShortTermEvents()
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		if eventInfo.source ~= 0 or eventInfo.duration == 0 or badStateDetected then return end
		local eventID = eventInfo.id
		local eventState = C_EncounterTimeline.GetEventState(eventID)
		if eventState ~= 0 then return end
		local timerExact = eventInfo.duration
		local timer = math.floor(timerExact + 0.5)
		if timer == 5 then
			timerHailburstCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "hailburst", "hailburstCount"))
		elseif timer == 15 then
			timerChillstormCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "chillstorm", "chillstormCount"))
		elseif timer == 24 then
			--Blizzard emits a false 24-second Hailburst in the same frame as the Awaken Whelps cancel batch.
			--Defer routing so its state-3 callback can discard it without advancing the alternating 24-second slot.
			self:TLBatchStart(timer, resolveTwentyFourTimer, timerExact, eventID, nil, nil, batchTimerValues)
		elseif timer == 12 then--Frost Overload cancels the unfinished Hailburst/Chillstorm batch
			self:TLCountReset()
			nextTwentyFourIsHailburst = true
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
		self:TLBatchUntrack(eventID)
		if eventState == 2 then
			local eventType, eventCount = self:TLCountFinish(eventID)
			if eventType == "hailburst" and eventCount then
				warnHailburst:Show()
				warnHailburst:Play("watchstep")
			elseif eventType == "chillstorm" and eventCount then
				warnChillStorm:Show(eventCount, "runout")
			end
		elseif eventState == 3 then
			self:TLCountCancel(eventID)
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 372851 396044 373046",
		"SPELL_AURA_APPLIED 372682 373022 372988 373680 385518",
		"SPELL_AURA_APPLIED_DOSE 372682",
		"SPELL_AURA_REMOVED 372682 372988 373680",
		"SPELL_AURA_REMOVED_DOSE 372682",
		"SPELL_PERIODIC_DAMAGE 372963",
		"SPELL_PERIODIC_MISSED 372963"
	)

	--TODO, target scan Chillstorm if boss looks at victim
	--[[
	(ability.id = 372851 or ability.id = 396044 or ability.id = 373046) and type = "begincast"
	 or ability.id = 373680 and (type = "applybuff" or type = "removebuff")
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	 or ability.id = 385518
	--]]
	--Regular Warnings
	local warnFrozenSolid							= mod:Warning({type = "target", spellId = 373022, color = 3, optionDefault = "Healer", noFilter = true, legacyOption = "announce373022target"})
	local warnChillstorm							= mod:Warning({type = "target", spellId = 372851, color = 2, noFilter = true, legacyOption = "announce372851target"})
	local warnIceBulwark							= mod:Warning({type = "spell", spellId = 372988, color = 3, legacyOption = "announce372988spell"})

	--Special Warnings
	local warnPrimalChill						= mod:Warning({type = "stackyou", spellId = 372682, color = 1, special = true, stacks = 8, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn372682stack"})
	local warnHailbombs							= mod:Warning({type = "dodge", spellId = 396044, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn396044dodge"})
	local warnChillStorm						= mod:Warning({type = "moveaway", spellId = 372851, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn372851moveaway"})
	local yellChillstorm							= mod:NewYell(372851)
	local yellChillstormFades						= mod:NewShortFadesYell(372851)
	local warnFrostOverload						= mod:Warning({type = "interrupt", spellId = 373680, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, difficulty = 4, voice = "kickcast", legacyOption = "SpecWarn373680interrupt2"})
	local warnAwakenWhelps						= mod:Warning({type = "switch", spellId = 373046, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn373046switch"})
	local warnGTFO								= mod:Warning({type = "gtfo", spellId = 372851, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn372851gtfo"})

	local timerChillstormCD							= mod:NewCDTimer(23, 372851, nil, nil, nil, 3)
	local timerHailbombsCD							= mod:NewCDTimer(23, 396044, nil, nil, nil, 3)
	local timerFrostOverloadCD						= mod:NewCDTimer(8.5, 373680, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Cast after each whelps, which is health based

	mod:AddInfoFrameOption(372682, true)

	local chillStacks = {}

	function mod:OnCombatStart(delay)
		table.wipe(chillStacks)
		timerHailbombsCD:Start(4.7-delay)
		timerChillstormCD:Start(11.9-delay)
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(DBM:GetSpellName(372682))
			DBM.InfoFrame:Show(5, "table", chillStacks, 1)
		end
	end

	function mod:OnCombatEnd()
		table.wipe(chillStacks)
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 372851 then
			timerChillstormCD:Start()
		elseif spellId == 396044 then
			warnHailbombs:Show()
			warnHailbombs:Play("watchstep")
			timerHailbombsCD:Start()
		elseif spellId == 373046 then
			warnAwakenWhelps:Show()
			warnAwakenWhelps:Play("killmob")
			if self:IsMythic() then
				timerFrostOverloadCD:Start()
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 372682 then
			local amount = args.amount or 1
			chillStacks[args.destName] = amount
			if self.Options.InfoFrame then
				DBM.InfoFrame:UpdateTable(chillStacks, 0.2)
			end
			if args:IsPlayer() and amount >= 8 then
				warnPrimalChill:Cancel()--Possible to get multiple applications at once so we throttle by scheduling
				warnPrimalChill:Schedule(0.2, amount)
				warnPrimalChill:ScheduleVoice(0.2, "stackhigh")
			end
		elseif spellId == 373022 then
			warnFrozenSolid:CombinedShow(1, args.destName)--Slower aggregation to reduce spam
		elseif spellId == 373680 then
			if not self:IsMythic() then--Interruptable at any time on non mythic
				warnFrostOverload:Show(args.destName)
				warnFrostOverload:Play("kickcast")
			end
			timerHailbombsCD:Stop()
			timerChillstormCD:Stop()
		elseif spellId == 372988 then
			warnIceBulwark:Show()
		elseif spellId == 385518 then
			if args:IsPlayer() then
				warnChillStorm:Show()
				warnChillStorm:Play("runout")
				yellChillstorm:Yell()
				yellChillstormFades:Countdown(3.5, 2)--Debuff says 1sec but combat log shows 3.5 on M+ at least, not checked lower difficulties since harder to search on WCL
			else
				warnChillstorm:Show(args.destName)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 372682 then
			chillStacks[args.destName] = nil
			if self.Options.InfoFrame then
				DBM.InfoFrame:UpdateTable(chillStacks, 0.2)
			end
		elseif spellId == 372988 then--Ice Bulwark Removed, now can interrupt on mythic and mythic+
			warnFrostOverload:Show(args.destName)
			warnFrostOverload:Play("kickcast")
		elseif spellId == 373680 then--Frost Overload
			--True, at least in M+
			timerHailbombsCD:Start(4.1)
			timerChillstormCD:Start(13.3)
		end
	end

	function mod:SPELL_AURA_REMOVED_DOSE(args)
		local spellId = args.spellId
		if spellId == 372682 then
			chillStacks[args.destName] = args.amount or 1
			if self.Options.InfoFrame then
				DBM.InfoFrame:UpdateTable(chillStacks, 0.2)
			end
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 372963 and destGUID == UnitGUID("player") and self:AntiSpam(2, 4) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
end
