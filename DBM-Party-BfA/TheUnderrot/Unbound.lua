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
	--local warnVileExpulsion	= mod:Warning({type = "count", spellId = 269842, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnCleansingLight	= mod:Warning({type = "count", spellId = 1331874, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnBloodVisages	= mod:Warning({type = "count", spellId = 269292, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnWaveOfDecay		= mod:Warning({type = "count", spellId = 1331889, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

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
			--warnVileExpulsion:SetAlert(1218, "placeholder", 2, 2)
			--warnCleansingLight:SetAlert(1219, "placeholder", 2, 2)
			--warnBloodVisages:SetAlert(1220, "placeholder", 2, 2)
			--warnWaveOfDecay:SetAlert(1253, "placeholder", 2, 2)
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
	--Regular Warnings
	local warnVisage					= mod:Warning({type = "addsleft", spellId = -18312, color = 1, icon = 269692, legacyOption = "announce-18312addsleft"})

	--Special Warnings
	local warnBloodVisage			= mod:Warning({type = "switch", spellId = -18312, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn-18312switch"})
	local warnVileExpulsion			= mod:Warning({type = "dodge", spellId = 269843, color = 2, special = true, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn269843dodge"})
	local warnCleansingLight		= mod:Warning({type = "spell", spellId = 269310, color = 1, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn269310spell"})
	local warnGTFO					= mod:Warning({type = "gtfo", spellId = 269838, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn269838gtfo"})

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
			warnVileExpulsion:Show()
			warnVileExpulsion:Play("watchwave")
			timerVileExpulsionCD:Start()
		elseif spellId == 269310 then
			warnCleansingLight:Show()
			warnCleansingLight:Play("gathershare")
			timerCleansingLightCD:Start()
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 269838 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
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
			warnBloodVisage:Show()
			warnBloodVisage:Play("killmob")
			timerBloodVisageCD:Start(31.5)
		end
	end
end
