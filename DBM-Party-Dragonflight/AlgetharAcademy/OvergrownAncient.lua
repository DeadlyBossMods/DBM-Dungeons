local mod	= DBM:NewMod(2512, "DBM-Party-Dragonflight", 5, 1201)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(186951)
mod:SetEncounterID(2563)
mod:SetHotfixNoticeRev(20230103000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2526)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

do
	--Allowed in both
	mod:RegisterSafeEvents(
		"CHAT_MSG_MONSTER_SAY"
	)

	--<38.95 21:51:16> [CHAT_MSG_MONSTER_SAY] Perfect, we are just about--wait, Ichistrasz! There is too much life magic! What are you doing?#Professor Mystakria###Omegal##0#0##0#3723#nil#0#fa
	--<56.01 21:51:33> [DBM_Debug] ENCOUNTER_START event fired: 2563 Overgrown Ancient 8 5#nil", -- [250]
	local timerRP = mod:NewRPTimer(17)
	function mod:CHAT_MSG_MONSTER_SAY(msg)
		if self:issecretvalue(msg) then return end
		if (msg == L.TreeRP or msg:find(L.TreeRP)) then
			self:SendSync("TreeRP")--Syncing to help unlocalized clients
		end
	end
	function mod:OnSync(msg)
		if msg == "TreeRP" and self:AntiSpam(10, 2) then
			timerRP:Start()
		end
	end
end

if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(388796, DBM_COMMON_L.SWIRLS)--Germinate -> Swirls
	DBM:RegisterAltSpellName(388923, DBM_COMMON_L.ADDS)--Burst Forth -> Adds
	DBM:RegisterAltSpellName(388623, DBM_COMMON_L.BIG_ADD)--Branch Out -> Big Add

	--Note, no eventID for healing touch so no timer or alert for it sadly
	--Custom Aura Sounds
--	mod:AddAuraSoundOption(433740, true, 433740, 1)

	local warnGerminate				= mod:Warning({type = "count", spellId = 388796, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn388796count"})
	local warnBurstForth			= mod:Warning({type = "count", spellId = 388923, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn388923count"})
	local warnBranchOut				= mod:Warning({type = "count", spellId = 388623, color = 1, special = true, voiceVersion = 2, voice = "bigmob", legacyOption = "SpecWarn388623count"})
	local warnBarkbreaker			= mod:Warning({type = "count", spellId = 388544, color = 1, special = true, optionDefault = "Tank|Healer", voiceVersion = 2, voice = "defensive", legacyOption = "Tank|Healer"})

	local timerGerminateCD				= mod:NewCDCountTimer(20.5, 388796, nil, nil, nil, 3)
	local timerBurstForthCD				= mod:NewCDCountTimer(20.5, 388923, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
	local timerBranchOutCD				= mod:NewCDCountTimer(20.5, 388623, nil, nil, nil, 1)
	local timerBarkbreakerCD			= mod:NewCDCountTimer(20.5, 388544, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	mod.vb.germinateCount = 0
	mod.vb.burstForthCount = 0
	mod.vb.branchOutCount = 0
	mod.vb.barkCount = 0

	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			if self:IsTank() then
				warnBarkbreaker:SetAlert(282, "defensive", 2)
			end
			warnBranchOut:SetAlert(283, "bigmob", 2)
			warnGerminate:SetAlert(284, "watchstep", 2)
			warnBurstForth:SetAlert(285, "aesoon", 2)
		end
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerBarkbreakerCD:SetTimeline(282, onlyColor)
		timerBranchOutCD:SetTimeline(283, onlyColor)
		timerGerminateCD:SetTimeline(284, onlyColor)
		timerBurstForthCD:SetTimeline(285, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.germinateCount = 1
		self.vb.burstForthCount = 1
		self.vb.branchOutCount = 1
		self.vb.barkCount = 1
		badStateDetected = false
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
			--Logic confirmed against OvergrownAncientKill1/OvergrownAncientKill2 M+ pulls.
			if timer == 9 then--Barkbreaker first of pair (9s)
				timerBarkbreakerCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "bark", "barkCount"))
			elseif timer == 18 then--Germinate odd casts (18s)
				timerGerminateCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "germinate", "germinateCount"))
			elseif timer == 28 then--Barkbreaker second of pair (28s)
				timerBarkbreakerCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "bark", "barkCount"))
			elseif timer == 30 then--Branch Out
				timerBranchOutCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "branchOut", "branchOutCount"))
			elseif timer == 33 then--Germinate even casts (33s)
				timerGerminateCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "germinate", "germinateCount"))
			elseif timer == 55 then--Burst Forth
				timerBurstForthCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "burstForth", "burstForthCount"))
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
					if eventType == "germinate" then
						warnGerminate:Show(eventCount)
						warnGerminate:Play("watchstep")
					elseif eventType == "burstForth" then
						warnBurstForth:Show(eventCount)
						warnBurstForth:Play("aesoon")
					elseif eventType == "branchOut" then
						warnBranchOut:Show(eventCount)
						warnBranchOut:Play("bigmob")
					elseif eventType == "bark" then
						if self:IsTank() then
							warnBarkbreaker:Show(eventCount)
							warnBarkbreaker:Play("defensive")
						end
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 388923 388623 396640 388544",
		"SPELL_AURA_APPLIED 388796 389033",
		"SPELL_AURA_APPLIED_DOSE 389033",
		"SPELL_AURA_REMOVED 389033",
		"SPELL_AURA_REMOVED_DOSE 389033",
		"UNIT_DIED"
	)


	--TODO, do stuff with Splinterbark/Abunance mythic mechanic? Seems self explanatory. You get a bleedd on spawn, and clear it on death with target goal to be "don't ignore adds"
	--[[
	(ability.id = 388923 or ability.id = 388623 or ability.id = 396640 or ability.id = 388544) and type = "begincast"
	 or ability.id = 388796 and type = "applybuff"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--Regular Warnings
	local warnHealingTouch							= mod:Warning({type = "cast", spellId = 396640, color = 2, legacyOption = "announce396640cast"})
	local warnLasherToxin							= mod:Warning({type = "stack", spellId = 389033, color = 1, optionDefault = "Tank|Healer|RemoveDisease", legacyOption = "announce389033stack"})

	--Special Warnings
	local warnGerminate							= mod:Warning({type = "dodge", spellId = 388796, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn388796dodge"})
	local warnLasherToxinStack						= mod:Warning({type = "stackyou", spellId = 389033, color = 1, special = true, stacks = 12, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn389033stack"})
	local warnBurstForth						= mod:Warning({type = "spell", spellId = 388923, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn388923spell"})
	local warnBranchOut							= mod:Warning({type = "dodge", spellId = 388623, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn388623dodge"})
	local warnHealingTouchInterrupt						= mod:Warning({type = "interrupt", spellId = 396640, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn396640interrupt"})
	local warnBarkbreaker						= mod:Warning({type = "defensive", spellId = 388544, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn388544defensive"})

	local timerGerminateCD							= mod:NewCDCountTimer(29.1, 388796, nil, nil, nil, 3)
	local timerBurstForthCD							= mod:NewCDTimer(58.2, 388923, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)--Assumed it's on same cycle as branch out, CD not confirmed
	local timerBranchOutCD							= mod:NewCDTimer(58.2, 388623, nil, nil, nil, 3)
	local timerHealingTouchCD						= mod:NewCDTimer(12, 396640, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--First cast only, after that it's iffy
	local timerBarkbreakerCD						= mod:NewCDCountTimer(27.9, 388544, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.HEALER_ICON)

	mod:AddInfoFrameOption(389033, "Tank|Healer|RemovePoison")

	local toxinStacks = {}
	mod.vb.germinateCount = 0
	mod.vb.barkCount = 0

	function mod:OnCombatStart(delay)
		table.wipe(toxinStacks)
		self.vb.germinateCount = 0
		self.vb.barkCount = 0
		timerBarkbreakerCD:Start(9.3-delay, 1)
		timerGerminateCD:Start(18.2-delay, 1)
		timerBranchOutCD:Start(30-delay)
		timerBurstForthCD:Start(56-delay)
		if self.Options.InfoFrame and self:IsMythic() then
			DBM.InfoFrame:SetHeader(DBM:GetSpellName(389033))
			DBM.InfoFrame:Show(5, "table", toxinStacks, 1)
		end
	end

	function mod:OnCombatEnd()
		table.wipe(toxinStacks)
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 388923 then
			warnBurstForth:Show()
			warnBurstForth:Play("aesoon")
			timerBurstForthCD:Start()

			--The other possible timer explanation
			--timerBarkbreakerCD:Restart(6, self.vb.barkCount+1)
			--timerGerminateCD:Restart(15.7, self.vb.germinateCount+1)
		elseif spellId == 388623 then
			warnBranchOut:Show()
			warnBranchOut:Play("watchstep")
			warnBranchOut:ScheduleVoice(2.5, "bigmob")
			timerBranchOutCD:Start()
			timerHealingTouchCD:Start(5)--Add guid not known yet here, so it'll assign first timer to boss1 :\
		elseif spellId == 396640 then
			timerHealingTouchCD:Start(nil, args.sourceGUID)
			if (warnHealingTouchInterrupt.option and self.Options[warnHealingTouchInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHealingTouchInterrupt:Show(args.sourceName)
				warnHealingTouchInterrupt:Play("kickcast")
			else
				warnHealingTouch:Show()
			end
		elseif spellId == 388544 then
			self.vb.barkCount = self.vb.barkCount + 1
			timerBarkbreakerCD:Start(27.9, self.vb.barkCount+1)
			if self:IsTanking("player", "boss1", nil, true) then
				warnBarkbreaker:Show()
				warnBarkbreaker:Play("defensive")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 388796 then
			self.vb.germinateCount = self.vb.germinateCount + 1
			warnGerminate:Show()
			warnGerminate:Play("watchstep")
			if self.vb.germinateCount % 2 == 0 then
				timerGerminateCD:Start(25, self.vb.germinateCount+1)
			else
				timerGerminateCD:Start(33.6, self.vb.germinateCount+1)
			end
		elseif spellId == 389033 then
			local amount = args.amount or 1
			toxinStacks[args.destName] = amount
			if self.Options.InfoFrame then
				DBM.InfoFrame:UpdateTable(toxinStacks, 0.2)
			end
			if args:IsPlayer() and amount >= (self:IsTank() and 20 or 12) and self:AntiSpam(3.5, 1) then
				warnLasherToxinStack:Show(amount)
				warnLasherToxinStack:Play("stackhigh")
			elseif amount % 8 == 0 then
				warnLasherToxin:Show(args.destName, amount)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 389033 then
			toxinStacks[args.destName] = nil
			if self.Options.InfoFrame then
				DBM.InfoFrame:UpdateTable(toxinStacks, 0.2)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED_DOSE(args)
		local spellId = args.spellId
		if spellId == 389033 then
			toxinStacks[args.destName] = args.amount or 1
			if self.Options.InfoFrame then
				DBM.InfoFrame:UpdateTable(toxinStacks, 0.2)
			end
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 196548 then--Ancient Branch
			timerHealingTouchCD:Stop(args.destGUID)
		end
	end
end
