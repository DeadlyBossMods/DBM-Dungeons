local mod	= DBM:NewMod(111, "DBM-Party-Cataclysm", 7, 67)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetCreatureID(43214)
mod:SetEncounterID(1059)
mod:SetZone(725)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnFixateParasite		= mod:NewSpecialWarningYou(1254112, nil, nil, nil, 1, 2)
	--local timerVoidBreathCD			= mod:NewCDCountTimer(20.5, 1243853, nil, nil, nil, 3)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then

		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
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

	local warnGroundphase		= mod:NewAnnounce("WarnGroundphase", 2, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp")
	local warnAirphase			= mod:NewAnnounce("WarnAirphase", 2, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp")
	local warnFissure			= mod:NewSpellAnnounce(80803, 3)

	local specWarnEruption 		= mod:NewSpecialWarningMove(80801, nil, nil, nil, 1, 2, nil, nil, "runaway")
	local specWarnCrystalStorm 	= mod:NewSpecialWarning("specWarnCrystalStorm", nil, nil, nil, 2, 2, nil, nil, nil, nil, "findshelter")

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
			specWarnEruption:Show()
			specWarnEruption:Play("runaway")
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE

	function mod:SPELL_CAST_START(args)
		if args.spellId == 92265 then
			specWarnCrystalStorm:Show()
			specWarnCrystalStorm:Play("findshelter")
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
