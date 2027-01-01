local mod	= DBM:NewMod(967, "DBM-Party-WoD", 7, 476)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(76143)
mod:SetEncounterID(1700)
mod:SetZone(1209)

mod:RegisterCombat("combat")

--TODO, some actual custom sounds and timer disables when apis added
if DBM:IsRestricted() then
	DBM:RegisterAltSpellName(1253510, DBM_COMMON_L.ADD)--Sunbreak -> Add

	local warnSunbreak			= mod:Warning({type = "count", spellId = 1253510, color = 1, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn1253510count"})
	local warnBurningClaws		= mod:Warning({type = "count", spellId = 1253519, color = 2, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn1253519count"})
	local warnSearingQuills		= mod:Warning({type = "count", spellId = 1253527, color = 2, special = true, voiceVersion = 12, voice = "breaklos", legacyOption = "SpecWarn1253527count"})

	local timerSunbreakCD			= mod:NewCDCountTimer(20.5, 1253510, nil, nil, nil, 1)
	local timerBurningClawsCD		= mod:NewCDCountTimer(20.5, 1253519, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerSearingQuillsCD		= mod:NewCDCountTimer(20.5, 1253527, nil, nil, nil, 2, nil, DBM_COMMON_L.IMPORTANT_ICON)

	--Custom Aura Sounds
	mod:AddAuraSoundOption(1253511, true, 1253511, 1, 1, "targetyou", 2)--Burning Pursuit
	mod:AddCustomAlertSoundOption(1253511, true, 2)--Using old object because it has no timer thus no hardcode

	mod.vb.sunbreakCount = 0
	mod.vb.burningClawsCount = 0
	mod.vb.searingQuillsCount = 0
	mod.vb.twelveSecondCount = 0
	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		if not dontSetAlerts then
			warnSunbreak:SetAlert(305, "mobsoon", 2, 2)
			if self:IsTank() then
				warnBurningClaws:SetAlert(306, "defensive", 2, 2)
			end
			warnSearingQuills:SetAlert(308, "breaklos", 12, 2)
			self:EnableAlertOptions(1253511, 603, "mobsoon", 2, 2, 0)--Using old object because it has no timer thus no hardcode
		end
		timerSunbreakCD:SetTimeline(305, onlyColor)
		timerBurningClawsCD:SetTimeline(306, onlyColor)
		timerSearingQuillsCD:SetTimeline(308, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.sunbreakCount = 1
		self.vb.burningClawsCount = 1
		self.vb.searingQuillsCount = 1
		self.vb.twelveSecondCount = 0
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
			if timer == 5 then--Burning Claws
				timerBurningClawsCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "burningClaws", "burningClawsCount"))
			elseif timer == 21 then--Sunbreak
				timerSunbreakCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "sunbreak", "sunbreakCount"))
			elseif timer == 38 then--Searing Quills
				timerSearingQuillsCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "searingQuills", "searingQuillsCount"))
			elseif timer == 12 then--Alternates: Sunbreak then Burning Claws
				self.vb.twelveSecondCount = self.vb.twelveSecondCount + 1
				if self.vb.twelveSecondCount % 2 == 1 then
					timerSunbreakCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "sunbreak", "sunbreakCount"))
				else
					timerBurningClawsCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "burningClaws", "burningClawsCount"))
				end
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
					if eventType == "sunbreak" then
						warnSunbreak:Show(eventCount)
						warnSunbreak:Play("mobsoon")
					elseif eventType == "burningClaws" then
						if self:IsTank() then
							warnBurningClaws:Show(eventCount)
							warnBurningClaws:Play("defensive")
						end
					elseif eventType == "searingQuills" then
						warnSearingQuills:Show(eventCount)
						warnSearingQuills:Play("breaklos")
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_AURA_REMOVED 159382",
		"SPELL_CAST_START 153810 153794 159382",
		"RAID_BOSS_WHISPER"
	)

	--Regular Warnings
	local warnSolarFlare			= mod:Warning({type = "spell", spellId = 153810, color = 2, voiceVersion = 2, legacyOption = "announce153810spell"})

	--Special Warnings
	local warnPierceArmor		= mod:Warning({type = "defensive", spellId = 153794, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn153794defensive"})
	local warnFixate			= mod:Warning({type = "you", spellId = 176544, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn176544you"})
	local warnQuills			= mod:Warning({type = "moveto", spellId = 159382, color = 2, special = true, voiceVersion = 13, voice = "breaklos", legacyOption = "SpecWarn159382moveto"})
	local warnQuillsEnd			= mod:Warning({type = "ends", spellId = 159382, color = 1, special = true, voiceVersion = 2, voice = "safenow", legacyOption = "SpecWarn159382ends"})

	local timerSolarFlareCD			= mod:NewCDTimer(17, 153810, nil, nil, nil, 3)
	local timerQuills				= mod:NewBuffActiveTimer(17, 159382, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)

	local skyTrashMod = DBM:GetModByName("SkyreachTrash")

	function mod:OnCombatStart(delay)
		timerSolarFlareCD:Start(11-delay)
	--	if self:IsHard() then
			--timerQuillsCD:Start(33-delay)--Needs review
	--	end
		if skyTrashMod and skyTrashMod.Options.RangeFrame and skyTrashMod.vb.debuffCount ~= 0 then--In case of bug where range frame gets stuck open from trash pulls before this boss.
			skyTrashMod.vb.debuffCount = 0--Fix variable
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 159382 then
			warnQuillsEnd:Show()
			warnQuillsEnd:Play("safenow")
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 153810 then
			warnSolarFlare:Show()
			timerSolarFlareCD:Start()
			warnSolarFlare:Play("mobsoon")
			if self:IsDps() then
				warnSolarFlare:ScheduleVoice(2, "mobkill")
			end
		elseif spellId == 153794 then
			if self:IsTanking("player", "boss1", nil, true) then
				warnPierceArmor:Show()
				warnPierceArmor:Play("defensive")
			end
		elseif spellId == 159382 then
			warnQuills:Show(DBM_COMMON_L.BREAK_LOS)
			warnQuills:Play("breaklos")
			timerQuills:Start()
		end
	end

	function mod:RAID_BOSS_WHISPER()
		warnFixate:Show()
		warnFixate:Play("targetyou")
	end
end
