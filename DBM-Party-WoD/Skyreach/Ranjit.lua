local mod	= DBM:NewMod(965, "DBM-Party-WoD", 7, 476)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(75964)
mod:SetEncounterID(1698)
mod:SetZone(1209)

mod:RegisterCombat("combat")

DBM:RegisterAltSpellName(1252733, 28405)--Gale Surge -> Knockback
DBM:RegisterAltSpellName(153757, DBM_COMMON_L.AOEDAMAGE)--Fan of Blades -> AOE Damage
DBM:RegisterAltSpellName(1258148, DBM_COMMON_L.FRONTAL)--Wind Chakram -> Frontal

if DBM:IsRestricted() then
	--Regular Warnings
	local warnGaleSurge				= mod:Warning({type = "count", spellId = 1252733, color = 1, legacyOption = "announce1252733count"})

	--Special Warnings
	local warnFanofBlades		= mod:Warning({type = "count", spellId = 153757, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn153757count"})
	local warnWindChakram		= mod:Warning({type = "count", spellId = 1258148, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn1258148count"})
	local warnChakramVortex		= mod:Warning({type = "count", spellId = 156793, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn156793count"})

	local timerGaleSurgeCD			= mod:NewCDCountTimer(20.5, 1252733, nil, nil, nil, 3)
	local timerFanofBladesCD		= mod:NewCDCountTimer(20.5, 153757, nil, nil, nil, 2, nil, DBM_COMMON_L.BLEED_ICON..DBM_COMMON_L.HEALER_ICON)
	local timerWindChakramCD		= mod:NewCDCountTimer(20.5, 1258148, nil, nil, nil, 3)
	local timerChakramVortexCD		= mod:NewCDCountTimer(20.5, 156793, nil, nil, nil, 6, nil, DBM_COMMON_L.IMPORTANT_ICON)

	--Custom Aura Sounds
	mod:AddAuraSoundOption(1252733, true, 1252733, 1, 1, "debuffyou", 17)--Gale Surge

	mod.vb.galeSurgeCount = 0
	mod.vb.fanofBladesCount = 0
	mod.vb.windChakramCount = 0
	mod.vb.chakramVortexCount = 0
	local badStateDetected = false

	---@param self DBMMod
	---@param dontSetAlerts boolean? Called on engage when we only want to set timeline parameters and not touch encounter alerts
	local function setFallback(self, dontSetAlerts)
		--If user has DBM bars enabled, we only want to register colors to the blizz api so that the blizz bars are also colorized.
	--If user has bars disabled, or we are in a bad state, onlyColor is false and we register countdowns as well.
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		if not dontSetAlerts then
			warnFanofBlades:SetAlert(299, "aesoon", 2, 2)
			warnWindChakram:SetAlert(300, "frontal", 15, 2)
			warnChakramVortex:SetAlert(301, "watchstep", 2, 2)
		end
		timerGaleSurgeCD:SetTimeline(298, onlyColor)
		timerFanofBladesCD:SetTimeline(299, onlyColor)
		timerWindChakramCD:SetTimeline(300, onlyColor)
		timerChakramVortexCD:SetTimeline(301, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		self.vb.galeSurgeCount = 1
		self.vb.fanofBladesCount = 1
		self.vb.windChakramCount = 1
		self.vb.chakramVortexCount = 1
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
			if timer == 5 then--Gale Surge
				timerGaleSurgeCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "galeSurge", "galeSurgeCount"))
			elseif timer == 12 or timer == 20 then--Fan of Blades
				timerFanofBladesCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "fanofBlades", "fanofBladesCount"))
			elseif timer == 10 or timer == 18 then--Wind Chakram
				timerWindChakramCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "windChakram", "windChakramCount"))
			elseif timer == 35 then--Chakram Vortex
				timerChakramVortexCD:TLStart(timerExact, eventID, self:TLCountStart(eventID, "chakramVortex", "chakramVortexCount"))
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
					if eventType == "galeSurge" then
						warnGaleSurge:Show(eventCount)
					elseif eventType == "fanofBlades" then
						warnFanofBlades:Show(eventCount)
						warnFanofBlades:Play("aesoon")
					elseif eventType == "windChakram" then
						warnWindChakram:Show(eventCount)
						warnWindChakram:Play("frontal")
					elseif eventType == "chakramVortex" then
						warnChakramVortex:Show(eventCount)
						warnChakramVortex:Play("watchstep")
					end
				end
			elseif eventState == 3 then
				self:TLCountCancel(eventID)
			end
		end
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 153544 156793 153315",
		"SPELL_CAST_SUCCESS 165731",
		"SPELL_PERIODIC_DAMAGE 154043 153759",
		"SPELL_ABSORBED 154043 153759",
		"RAID_BOSS_EMOTE"
	)

	--Regular Warnings
	local warnSpinningBlade		= mod:Warning({type = "spell", spellId = 153544, color = 2, legacyOption = "announce153544spell"})
	local warnWindFall			= mod:Warning({type = "spell", spellId = 153315, color = 1, legacyOption = "announce153315spell"})
	local warnPiercingRush		= mod:Warning({type = "target", spellId = 165731, color = 1, noFilter = true, legacyOption = "announce165731target"})--EJ shows tank warning but in my encounter it could target anyone. If this changes I'll tweak the default to tank/healer
	local warnLensFlare			= mod:Warning({type = "spell", spellId = 154043, color = 2})

	--Special Warnings
	local warnFourWinds		= mod:Warning({type = "spell", spellId = 156793, color = 2, special = true, voiceVersion = 2, voice = "wwsoon", legacyOption = "SpecWarn156793spell"})
	local warnWindFallMove	= mod:Warning({type = "move", spellId = 153315, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn153315move"})
	local warnLensFlareMove	= mod:Warning({type = "move", spellId = 154043, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn154043move"})

	local timerFourWinds		= mod:NewBuffActiveTimer(18, 156793)
	local timerFourWindsCD		= mod:NewCDTimer(30, 156793)

	local skyTrashMod = DBM:GetModByName("SkyreachTrash")

	function mod:OnCombatStart(delay)
		timerFourWindsCD:Start(-delay)
		if skyTrashMod and skyTrashMod.Options.RangeFrame and skyTrashMod.vb.debuffCount ~= 0 then--In case of bug where range frame gets stuck open from trash pulls before this boss.
			skyTrashMod.vb.debuffCount = 0--Fix variable
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 153544 then
			warnSpinningBlade:Show()
		elseif spellId == 156793 then
			warnFourWinds:Show()
			timerFourWinds:Start()
			timerFourWindsCD:Start()
			warnFourWinds:Play("wwsoon")
		elseif spellId == 153315 then
			warnWindFall:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 165731 then
			warnPiercingRush:Show(args.destName)
		end
	end

	function mod:RAID_BOSS_EMOTE(msg)
		warnLensFlare:Show()
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, _, _, _, overkill)
		if spellId == 154043 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
			warnLensFlareMove:Show()
			warnLensFlareMove:Play("watchfeet")
		elseif spellId == 153759 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
			warnWindFallMove:Show()
			warnWindFallMove:Play("watchfeet")
		end
	end
	mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE
end
