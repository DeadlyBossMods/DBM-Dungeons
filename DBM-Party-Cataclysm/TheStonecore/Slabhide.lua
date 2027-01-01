local mod	= DBM:NewMod(111, "DBM-Party-Cataclysm", 7, 67)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(43214)
mod:SetEncounterID(1059)
mod:SetZone(725)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnCrystallineFracture	= mod:Warning({type = "count", spellId = 1324993, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnEruptingRoar		= mod:Warning({type = "count", spellId = 1324990, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnWingsOfRuin			= mod:Warning({type = "count", spellId = 1326268, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnStoneBreath			= mod:Warning({type = "count", spellId = 1329822, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerCrystallineFractureCD	= mod:NewCDCountTimer(20.5, 1324993, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerEruptingRoarCD			= mod:NewCDCountTimer(20.5, 1324990, nil, nil, nil, 3)
	--local timerWingsOfRuinCD			= mod:NewCDCountTimer(20.5, 1326268, nil, nil, nil, 3)
	--local timerStoneBreathCD			= mod:NewCDCountTimer(20.5, 1329822, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	--mod:AddAuraSoundOption(1325001, true, 1324993, 1, 1, "placeholder", 2)--Rupture (Crystalline Fracture)
	--mod:AddAuraSoundOption(1323138, true, 1324990, 1, 1, "placeholder", 2)--Stalagmite (Erupting Roar)
	--mod:AddAuraSoundOption(1329932, true, 1326268, 1, 1, "placeholder", 2)--Shattered Stalagmite (Wings of Ruin)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnCrystallineFracture:SetAlert(1104, "placeholder", 2, 2)
			--warnEruptingRoar:SetAlert({1105, 1106}, "placeholder", 2, 2)
			--warnWingsOfRuin:SetAlert(1164, "placeholder", 2, 2)
			--warnStoneBreath:SetAlert(1226, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerCrystallineFractureCD:SetTimeline(1104, onlyColor)
		--timerEruptingRoarCD:SetTimeline({1105, 1106}, onlyColor)
		--timerWingsOfRuinCD:SetTimeline(1164, onlyColor)
		--timerStoneBreathCD:SetTimeline(1226, onlyColor)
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
		"SPELL_CAST_START 92265",
		"SPELL_CAST_SUCCESS 92265",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--Regular Warnings
	local warnGroundphase		= mod:Warning({type = "text", text = "WarnGroundphase", color = 1, icon = "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp"})
	local warnAirphase			= mod:Warning({type = "text", text = "WarnAirphase", color = 1, icon = "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp"})
	local warnFissure			= mod:Warning({type = "spell", spellId = 80803, color = 2, legacyOption = "announce80803spell"})

	--Special Warnings
	local warnEruption 		= mod:Warning({type = "move", spellId = 80801, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn80801move"})
	local warnCrystalStorm 		= mod:Warning({type = "text", text = "specWarnCrystalStorm", color = 2, special = true, voiceVersion = 2, voice = "findshelter"})

	local timerFissureCD		= mod:NewCDTimer(6.2, 80803, nil, nil, nil, 3)
	local timerCrystalStorm		= mod:NewBuffActiveTimer(8.5, 92265, nil, nil, nil, 2)
	local timerAirphase			= mod:NewTimer(50, "TimerAirphase", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp", nil, nil, 6)
	local timerGroundphase		= mod:NewTimer(10, "TimerGroundphase", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp", nil, nil, 6)

	function mod:groundphase()
		warnGroundphase:Show()
	--	timerFissureCD:Start()
		timerAirphase:Start()
		self:ScheduleMethod(50, "airphase")
	end

	function mod:airphase()
		timerFissureCD:Cancel()
		warnAirphase:Show()
		timerGroundphase:Start()
		self:ScheduleMethod(10, "groundphase")
	end

	function mod:OnCombatStart(delay)
	--	timerFissureCD:Start(-delay)
		timerAirphase:Start(12.5-delay)
		self:ScheduleMethod(12.5-delay, "airphase")
		if not self:IsTrivial() then
			self:RegisterShortTermEvents(
				"SPELL_DAMAGE 80800 80801",
				"SPELL_MISSED 80800 80801"
			)
		end
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
		if (spellId == 80800 or spellId == 80801) and destGUID == UnitGUID("player") and self:AntiSpam() then
			warnEruption:Show()
			warnEruption:Play("runaway")
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE

	function mod:SPELL_CAST_START(args)
		if args.spellId == 92265 then
			warnCrystalStorm:Show()
			warnCrystalStorm:Play("findshelter")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 92265 then
			timerCrystalStorm:Start()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 80803 then--Lava Fissure
			warnFissure:Show()
			timerFissureCD:Start()
		end
	end
end
