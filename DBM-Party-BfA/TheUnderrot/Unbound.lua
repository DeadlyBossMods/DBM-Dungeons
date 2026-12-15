local mod	= DBM:NewMod(2158, "DBM-Party-BfA", 8, 1022)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(133007)
mod:SetEncounterID(2123)
mod:SetHotfixNoticeRev(20230528000000)
mod:SetZone(1841)
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnVileExpulsion	= mod:NewSpecialWarningCount(269842, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnCleansingLight	= mod:NewSpecialWarningCount(1331874, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnBloodVisages	= mod:NewSpecialWarningCount(269292, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnWaveOfDecay		= mod:NewSpecialWarningCount(1331889, nil, nil, nil, 2, 2, nil, nil, "placeholder")

	--Likely primary timers
	--local timerVileExpulsionCD	= mod:NewCDCountTimer(20.5, 269842, nil, nil, nil, 3)
	--local timerCleansingLightCD	= mod:NewCDCountTimer(20.5, 1331874, nil, nil, nil, 3)
	--local timerWaveOfDecayCD		= mod:NewCDCountTimer(20.5, 1331889, nil, nil, nil, 3)

	--Uncertain timer candidates
	--local timerBloodVisagesCD		= mod:NewCDCountTimer(20.5, 269292, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(269301, true, 269301, 1, 1, "placeholder", 2)--Putrid Blood
	--mod:AddAuraSoundOption(1331894, true, 1331894, 1, 1, "placeholder", 2)--Purging Slam
	--mod:AddAuraSoundOption(1331900, true, 1331900, 1, 1, "placeholder", 2)--Purification Beam
	--mod:AddAuraSoundOption(1331891, true, 1331889, 1, 1, "placeholder", 2)--Rotting Spore (Wave of Decay)
	--mod:AddAuraSoundOption(1331886, true, 1331889, 1, 1, "placeholder", 2)--Rot Eruption (Wave of Decay)
	--mod:AddAuraSoundOption(269838, true, 269842, 1, 1, "placeholder", 2)--Lingering Corruption (Vile Expulsion)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--specWarnVileExpulsion:SetAlert(1218, "placeholder", 2, 2)
			--specWarnCleansingLight:SetAlert(1219, "placeholder", 2, 2)
			--specWarnBloodVisages:SetAlert(1220, "placeholder", 2, 2)
			--specWarnWaveOfDecay:SetAlert(1253, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerVileExpulsionCD:SetTimeline(1218, onlyColor)
		--timerCleansingLightCD:SetTimeline(1219, onlyColor)
		--timerWaveOfDecayCD:SetTimeline(1253, onlyColor)

		--Uncertain timer candidates
		--timerBloodVisagesCD:SetTimeline(1220, onlyColor)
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
		"SPELL_CAST_START 269843 269310",
		"SPELL_PERIODIC_DAMAGE 269838",
		"SPELL_PERIODIC_MISSED 269838",
		"UNIT_DIED",
		"UNIT_SPELLCAST_SUCCEEDED boss1 boss2 boss3"
	)

	--TODO, target scanning cleansing light?
	--TODO, verify GTFO
	--[[
	(ability.id = 269843 or ability.id = 269310) and type = "begincast"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	local warnVisage					= mod:NewAddsLeftAnnounce(-18312, 2, 269692)

	local specWarnBloodVisage			= mod:NewSpecialWarningSwitch(-18312, "-Healer", nil, nil, 1, 2, nil, nil, "killmob")
	local specWarnVileExpulsion			= mod:NewSpecialWarningDodge(269843, nil, nil, nil, 2, 2, nil, nil, "watchwave")
	local specWarnCleansingLight		= mod:NewSpecialWarningSpell(269310, nil, nil, nil, 1, 2, nil, nil, "gathershare")
	local specWarnGTFO					= mod:NewSpecialWarningGTFO(269838, nil, nil, nil, 1, 8, nil, nil, "watchfeet")

	local timerBloodVisageCD			= mod:NewCDTimer(15.7, -18312, nil, nil, nil, 1, 269692)
	local timerVileExpulsionCD			= mod:NewNextTimer(15.7, 269843, nil, nil, nil, 3)
	local timerCleansingLightCD			= mod:NewCDTimer(15.7, 269310, nil, nil, nil, 5)--21.8-37 pre 10.1, 15.7-18 now

	mod:AddInfoFrameOption(269301, "Healer")

	mod.vb.remainingAdds = 6

	function mod:OnCombatStart(delay)
		self.vb.remainingAdds = 6
		timerVileExpulsionCD:Start(8.2-delay)
		timerCleansingLightCD:Start(18.2-delay)
		timerBloodVisageCD:Start(22.3-delay)
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(DBM:GetSpellName(269301))
			DBM.InfoFrame:Show(5, "playerdebuffstacks", 269301, 1)
		end
	end

	function mod:OnCombatEnd()
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 269843 then
			specWarnVileExpulsion:Show()
			specWarnVileExpulsion:Play("watchwave")
			timerVileExpulsionCD:Start()
		elseif spellId == 269310 then
			specWarnCleansingLight:Show()
			specWarnCleansingLight:Play("gathershare")
			timerCleansingLightCD:Start()
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 269838 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
			specWarnGTFO:Show(spellName)
			specWarnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 137103 then--Visage
			self.vb.remainingAdds = self.vb.remainingAdds - 1
			warnVisage:Show(self.vb.remainingAdds)
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 272663 and self:AntiSpam(2, 1) then--Blood Clone Cosmetic
			specWarnBloodVisage:Show()
			specWarnBloodVisage:Play("killmob")
			timerBloodVisageCD:Start(31.5)
		end
	end
end
