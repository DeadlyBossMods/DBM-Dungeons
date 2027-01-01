local mod	= DBM:NewMod(2484, "DBM-Party-Dragonflight", 2, 1197)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(184124)
mod:SetEncounterID(2557)
--mod:SetHotfixNoticeRev(20220322000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnCrushingStomp	= mod:Warning({type = "count", spellId = 372701, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnRadiantEjection	= mod:Warning({type = "count", spellId = 1329833, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnUnstablePower	= mod:Warning({type = "count", spellId = 1329758, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnResonatingOrbs	= mod:Warning({type = "count", spellId = 372623, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerCrushingStompCD	= mod:NewCDCountTimer(20.5, 372701, nil, nil, nil, 3)
	--local timerRadiantEjectionCD	= mod:NewCDCountTimer(20.5, 1329833, nil, nil, nil, 3)
	--local timerUnstablePowerCD	= mod:NewCDCountTimer(20.5, 1329758, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerResonatingOrbsCD	= mod:NewCDCountTimer(20.5, 372623, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(1329756, true, 1329758, 1, 1, "placeholder", 2)--Shattered Defense (Unstable Power)
	--mod:AddAuraSoundOption(1329761, true, 1329761, 1, 1, "placeholder", 2)--Sanitizing Pulses

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnCrushingStomp:SetAlert(1227, "placeholder", 2, 2)
			--warnRadiantEjection:SetAlert(1228, "placeholder", 2, 2)
			--warnUnstablePower:SetAlert(1229, "placeholder", 2, 2)
			--warnResonatingOrbs:SetAlert(1230, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerCrushingStompCD:SetTimeline(1227, onlyColor)
		--timerRadiantEjectionCD:SetTimeline(1228, onlyColor)
		--timerUnstablePowerCD:SetTimeline(1229, onlyColor)
		--timerResonatingOrbsCD:SetTimeline(1230, onlyColor)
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

	mod:SetUsedIcons(1, 2, 3)

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 372719 372600 372623 372701",
		"SPELL_CAST_SUCCESS 372718",
		"SPELL_AURA_APPLIED 382071 372718",
		"SPELL_AURA_REMOVED 382071 372600",
		"UNIT_POWER_UPDATE"
	)

	--TODO, review current solution is good enough. there are more elaborate ones but they may not be needed for most part except for niche cases.
	--[[
	(ability.id = 372719 or ability.id = 372600 or ability.id = 372623 or ability.id = 372701) and type = "begincast"
	 or ability.id = 372718 and type = "cast"
	 or ability.id = 372600 or ability.id = 372652 and target.id = 184124
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--Regular Warnings
	local warnInexorable							= mod:Warning({type = "spell", spellId = 372600, color = 1, legacyOption = "announce372600spell"})
	local warnInexorableOver						= mod:Warning({type = "fades", spellId = 372600, color = 0, legacyOption = "announce372600fades"})
	local warnResonatingOrb							= mod:Warning({type = "target", spellId = 382071, color = 2, noFilter = true, legacyOption = "announce382071target"})
	local warnEarthenShards							= mod:Warning({type = "target", spellId = 372718, color = 2, optionDefault = "Healer", noFilter = true, legacyOption = "announce372718target"})

	--Special Warnings
	local warnTitanicEmpowerment				= mod:Warning({type = "spell", spellId = 372719, color = 3, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn372719spell"})
	local warnResonatingOrbYouPos						= mod:Warning({type = "youpos", spellId = 382071, color = 1, special = true, voiceVersion = 2, voice = "mm1", legacyOption = "SpecWarn382071youpos"})
	local yellResonatingOrb							= mod:NewShortPosYell(382071)
	local yellResonatingOrbFades					= mod:NewIconFadesYell(382071)
	local warnCrushingStomp						= mod:Warning({type = "count", spellId = 372701, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn372701count"})

	local timerTitanicEmpowermentCD					= mod:NewCDTimer(35, 372719, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerResonatingOrbCD						= mod:NewCDTimer(25.6, 382071, nil, nil, nil, 3, nil, nil, true)--25-30ish
	local timerCrushingStompCD						= mod:NewCDCountTimer(12.1, 372701, nil, nil, nil, 2, nil, nil, true)
	local timerEarthenShardsCD						= mod:NewCDTimer(6, 372718, nil, nil, nil, 3, nil, DBM_COMMON_L.BLEED_ICON, true)

	mod:AddSetIconOption("SetIconOnOrb", 382071, true, 0, {1, 2, 3})

	mod.vb.orbIcon = 1
	mod.vb.stompCount = 0

	function mod:OnCombatStart(delay)
		self.vb.stompCount = 0
	--	timerResonatingOrbCD:Start(1-delay)--Instantly on pull
		timerEarthenShardsCD:Start(4.5-delay)
		timerCrushingStompCD:Start(5.1-delay, 1)
		if not self:IsMythic() then
			timerTitanicEmpowermentCD:Start(25.4-delay)
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 372719 then
			warnTitanicEmpowerment:Show()
			warnTitanicEmpowerment:Play("specialsoon")
		elseif spellId == 372600 then
			warnInexorable:Show()
			if not self:IsNormal() then
				timerTitanicEmpowermentCD:Stop()
				timerTitanicEmpowermentCD:Start(25)
			end
		elseif spellId == 372623 then
			self.vb.orbIcon = 1
			timerResonatingOrbCD:Start()
		elseif spellId == 372701 then
			self.vb.stompCount = self.vb.stompCount + 1
			warnCrushingStomp:Show(self.vb.stompCount)
			warnCrushingStomp:Play("carefly")
			timerCrushingStompCD:Start(nil, self.vb.stompCount+1)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 372718 then
			timerEarthenShardsCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 382071 then
			local icon = self.vb.orbIcon
			if self.Options.SetIconOnOrb then
				self:SetIcon(args.destName, icon)
			end
			if args:IsPlayer() then
				warnResonatingOrbYouPos:Show(self:IconNumToTexture(icon))
				warnResonatingOrbYouPos:Play("mm"..icon)
				yellResonatingOrb:Yell(icon, icon)
				yellResonatingOrbFades:Countdown(spellId, nil, icon)
			end
			warnResonatingOrb:CombinedShow(0.5, args.destName)
			self.vb.orbIcon = self.vb.orbIcon + 1
		elseif spellId == 372718 then
			warnEarthenShards:CombinedShow(0.3, args.destName)--TODO: Don't combo if it's never more than 1
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 382071 then
			if self.Options.SetIconOnOrb then
				self:SetIcon(args.destName, 0)
			end
			if args:IsPlayer() then
				yellResonatingOrbFades:Cancel()
			end
		elseif spellId == 372600 then
			warnInexorableOver:Show()
		end
	end

	function mod:UNIT_POWER_UPDATE()
		local bossPower = UnitPower("boss1")
		if self.vb.flightActive and bossPower == 0 then--Boss power reset
			timerTitanicEmpowermentCD:Stop()
		end
	end
end
