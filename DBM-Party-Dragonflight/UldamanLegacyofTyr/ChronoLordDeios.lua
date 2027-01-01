local mod	= DBM:NewMod(2479, "DBM-Party-Dragonflight", 2, 1197)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(184125)
mod:SetEncounterID(2559)
mod:SetHotfixNoticeRev(20230510000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnEternityOrbs		= mod:Warning({type = "count", spellId = 376292, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnTemporalImplosion	= mod:Warning({type = "count", spellId = 377405, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnWingBuffet			= mod:Warning({type = "count", spellId = 376049, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnRewindTimeflow		= mod:Warning({type = "count", spellId = 376208, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnSandBreath			= mod:Warning({type = "count", spellId = 1330606, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerTemporalImplosionCD	= mod:NewCDCountTimer(20.5, 377405, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	--local timerWingBuffetCD			= mod:NewCDCountTimer(20.5, 376049, nil, nil, nil, 3)
	--local timerRewindTimeflowCD		= mod:NewCDCountTimer(20.5, 376208, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerSandBreathCD			= mod:NewCDCountTimer(20.5, 1330606, nil, nil, nil, 3)

	--Likely secondary timers
	--local timerEternityOrbsCD			= mod:NewCDCountTimer(20.5, 376292, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(376325, true, 376208, 1, 1, "placeholder", 2)--Eternity Zones (Rewind Timeflow)
	--mod:AddAuraSoundOption(1330639, true, 377405, 1, 1, "placeholder", 2)--Time Sink (Temporal Implosion)
	--mod:AddAuraSoundOption(1333121, true, 376049, 1, 1, "placeholder", 2)--Buffeted Sand (Wing Buffet)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnEternityOrbs:SetAlert(1235, "placeholder", 2, 2)
			--warnTemporalImplosion:SetAlert(1236, "placeholder", 2, 2)
			--warnWingBuffet:SetAlert(1237, "placeholder", 2, 2)
			--warnRewindTimeflow:SetAlert(1238, "placeholder", 2, 2)
			--warnSandBreath:SetAlert(1264, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerTemporalImplosionCD:SetTimeline(1236, onlyColor)
		--timerWingBuffetCD:SetTimeline(1237, onlyColor)
		--timerRewindTimeflowCD:SetTimeline(1238, onlyColor)
		--timerSandBreathCD:SetTimeline(1264, onlyColor)

		--Likely secondary timers
		--timerEternityOrbsCD:SetTimeline(1235, onlyColor)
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
		"SPELL_CAST_START 376292 376208 376049 375727",
		"SPELL_AURA_APPLIED 376325 377405",
		"SPELL_PERIODIC_DAMAGE 376325",
		"SPELL_PERIODIC_MISSED 376325"
	)

	--TODO, mark orbs with https://www.wowhead.com/beta/spell=376293/eternity-orb ? Probably impractical
	--TODO, maybe tell players to move to temporal zone? Only if BW does it though, minimizing handholding unless someone else does it first.
	--TODO, does boss reset his CD timers when he he reverses flow? right now it's assumed yes
	--[[
	(ability.id = 376292 or ability.id = 376208 or ability.id = 376049 or ability.id = 375727) and type = "begincast"
	 or ability.id = 377405 and type = "applydebuff"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--Regular Warnings
	local warnEternalOrb							= mod:Warning({type = "count", spellId = 376292, color = 2, optionDefault = false, legacyOption = "announce376292count"})
	local warnRewindTimeflow						= mod:Warning({type = "count", spellId = 376208, color = 0, legacyOption = "announce376208count"})
	local warnTimeSink								= mod:Warning({type = "target", spellId = 377405, color = 0, legacyOption = "announce377405target"})

	--Special Warnings
	local warnWingBuffet						= mod:Warning({type = "count", spellId = 376049, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn376049count"})
	local warnTimeSinkMoveAway							= mod:Warning({type = "moveaway", spellId = 377405, color = 1, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn377405moveaway"})
	local yellTimeSink								= mod:NewYell(377405)
	local warnGTFO								= mod:Warning({type = "gtfo", spellId = 376325, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn376325gtfo"})
	local warnSandBreath						= mod:Warning({type = "defensive", spellId = 375727, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn375727defensive"})

	local timerEternalOrbCD							= mod:NewCDCountTimer(6.8, 376292, nil, false, 2, 3)--3-9
	local timerRewindTimeflowCD						= mod:NewCDCountTimer(42.3, 376208, nil, nil, nil, 6)
	local timerRewindTimeflow						= mod:NewBuffActiveTimer(14, 376208, nil, nil, nil, 5)--12+2sec cast
	local timerWingBuffetCD							= mod:NewCDCountTimer(23, 376049, nil, nil, nil, 2)
	local timerTimeSinkCD							= mod:NewCDTimer(15.7, 377405, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON..DBM_COMMON_L.MAGIC_ICON)
	local timerSandBreathCD							= mod:NewCDCountTimer(18.1, 375727, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	mod.vb.orbSet = 0
	mod.vb.rewindCount = 0
	mod.vb.breathCount = 0
	mod.vb.buffetCount = 0
	--mod.vb.sinkCount = 0--It's only once per rotation, no reason to count that

	function mod:OnCombatStart(delay)
		self.vb.orbSet = 0
		self.vb.rewindCount = 0
		self.vb.breathCount = 0
		self.vb.buffetCount = 0
	--	self.vb.sinkCount = 0
		timerEternalOrbCD:Start(2.1-delay, 1)
		if self:IsHard() then
			timerTimeSinkCD:Start(5.5-delay)
		end
		timerWingBuffetCD:Start(6-delay, 1)
		timerSandBreathCD:Start(12.3-delay, 1)
		timerRewindTimeflowCD:Start(39-delay, 1)
	end


	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 376292 then
			self.vb.orbSet = self.vb.orbSet + 1
			warnEternalOrb:Show(self.vb.orbSet)
			if self.vb.orbSet < 5 then
				timerEternalOrbCD:Start(nil, self.vb.orbSet+1)
			end
		elseif spellId == 376208 then
			self.vb.rewindCount = self.vb.rewindCount + 1
			self.vb.orbSet = 0
			self.vb.breathCount = 0
			self.vb.buffetCount = 0
	--		self.vb.sinkCount = 0
			warnRewindTimeflow:Show(self.vb.rewindCount)
			--Reboot Timers
			timerSandBreathCD:Stop()
			timerSandBreathCD:Start(14.5, 1)
			timerWingBuffetCD:Stop()
			timerWingBuffetCD:Start(18.1, 1)
			timerEternalOrbCD:Stop()
			timerEternalOrbCD:Start(21.8, 1)
			if self:IsHard() then
				timerTimeSinkCD:Stop()
				timerTimeSinkCD:Start(22.8)
			end
			timerRewindTimeflowCD:Start(56.7, self.vb.rewindCount+1)
		elseif spellId == 376049 then
			self.vb.buffetCount = self.vb.buffetCount + 1
			warnWingBuffet:Show(self.vb.buffetCount)
			warnWingBuffet:Play("carefly")
			if self.vb.buffetCount == 1 and self.vb.rewindCount >= 1 then
				timerWingBuffetCD:Start(nil, 2)
			end
		elseif spellId == 375727 then
			self.vb.breathCount = self.vb.breathCount + 1
			if self:IsTanking("player", "boss1", nil, true) then
				warnSandBreath:Show()
				warnSandBreath:Play("defensive")
			end
			local maxBreath = (self.vb.rewindCount == 0) and 2 or 3
			if self.vb.breathCount < maxBreath then
				timerSandBreathCD:Start(nil, self.vb.breathCount+1)
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 376325 and args:IsPlayer() and self:AntiSpam(3, 2) then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		elseif spellId == 377405 then
			warnTimeSink:CombinedShow(0.5, args.destName)
			if args:IsPlayer() then
				warnTimeSinkMoveAway:Show()
				warnTimeSinkMoveAway:Play("range5")
				yellTimeSink:Yell()
			end
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 376325 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
end
