local mod	= DBM:NewMod(113, "DBM-Party-Cataclysm", 7, 67)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(42333)
mod:SetEncounterID(1057)
mod:SetZone(725)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnShadowflameConflagration	= mod:NewSpecialWarningCount(1323532, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnSearingCurse				= mod:NewSpecialWarningCount(1323573, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Mythic only
	--local specWarnMoltenMeteor				= mod:NewSpecialWarningCount(1323323, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnTwilightFanatics			= mod:NewSpecialWarningCount(1323672, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnShadowflameBlast			= mod:NewSpecialWarningCount(1326283, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnFlamesOfAscension			= mod:NewSpecialWarningCount(1323704, nil, nil, nil, 2, 2, nil, nil, "placeholder")

	--Likely primary timers
	--local timerShadowflameConflagrationCD	= mod:NewCDCountTimer(20.5, 1323532, nil, nil, nil, 3)
	--local timerSearingCurseCD				= mod:NewCDCountTimer(20.5, 1323573, nil, nil, nil, 5, nil, DBM_COMMON_L.MYTHIC_ICON..DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.CURSE_ICON)--Mythic only
	--local timerMoltenMeteorCD				= mod:NewCDCountTimer(20.5, 1323323, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerShadowflameBlastCD			= mod:NewCDCountTimer(20.5, 1326283, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	--local timerFlamesOfAscensionCD			= mod:NewCDCountTimer(20.5, 1323704, nil, nil, nil, 3)

	--Uncertain timer candidates
	--local timerTwilightFanaticsCD			= mod:NewCDCountTimer(20.5, 1323672, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(1323344, true, 1323323, 1, 1, "placeholder", 2)--Searing Shards (Molten Meteor)
	--mod:AddAuraSoundOption(1323559, true, 1323532, 1, 1, "placeholder", 2)--Raging Shadowflame (Shadowflame Conflagration)
	--mod:AddAuraSoundOption(1323695, true, 1323695, 1, 1, "placeholder", 2)--Ascension
	--mod:AddAuraSoundOption(1323693, true, 1323695, 1, 1, "placeholder", 2)--Scorching Heat (Ascension)
	--mod:AddAuraSoundOption(1324784, true, 1324784, 1, 1, "placeholder", 2)--Twilight Barrier
	--mod:AddAuraSoundOption(1323494, true, 1323494, 1, 1, "placeholder", 2)--Scorch

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--specWarnShadowflameConflagration:SetAlert(1118, "placeholder", 2, 2)
			--specWarnSearingCurse:SetAlert(1119, "placeholder", 2, 2)
			--specWarnMoltenMeteor:SetAlert(1120, "placeholder", 2, 2)
			--specWarnTwilightFanatics:SetAlert(1121, "placeholder", 2, 2)
			--specWarnShadowflameBlast:SetAlert(1165, "placeholder", 2, 2)
			--specWarnFlamesOfAscension:SetAlert(1166, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerShadowflameConflagrationCD:SetTimeline(1118, onlyColor)
		--timerSearingCurseCD:SetTimeline(1119, onlyColor)
		--timerMoltenMeteorCD:SetTimeline(1120, onlyColor)
		--timerShadowflameBlastCD:SetTimeline(1165, onlyColor)
		--timerFlamesOfAscensionCD:SetTimeline(1166, onlyColor)

		--Uncertain timer candidates
		--timerTwilightFanaticsCD:SetTimeline(1121, onlyColor)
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
		"SPELL_AURA_APPLIED 79351 79345",
		"SPELL_CAST_START 82858 79351",
		"SPELL_CAST_SUCCESS 79340 79002 79021 86856 86858 86860"
	)

	local warnShield	= mod:NewSpellAnnounce(82858, 2)
	local warnGrip		= mod:NewTargetNoFilterAnnounce(79351, 3)
	local warnWell		= mod:NewSpellAnnounce(79340, 2)
	local warnShard		= mod:NewSpellAnnounce(79002, 2)

	local specWarnGrip	= mod:NewSpecialWarningInterrupt(79351, "HasInterrupt", nil, nil, 1, 2, nil, nil, "kickcast")
	local specWarnCurse	= mod:NewSpecialWarningDispel(79345, "RemoveCurse", nil, 2, 1, 2, nil, nil, "helpdispel")

	local timerGrip		= mod:NewTargetTimer(5, 79351, nil, nil, nil, 3)

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 79351 and args:IsDestTypePlayer() then
			warnGrip:Show(args.destName)
			timerGrip:Start(args.destName)
		elseif args.spellId == 79345 and self:CheckDispelFilter("curse") then
			specWarnCurse:Show(args.destName)
			specWarnCurse:Play("helpdispel")
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 82858 then
			warnShield:Show()
		elseif args.spellId == 79351 and self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
			specWarnGrip:Show(args.sourceName)
			specWarnGrip:Play("kickcast")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 79340 then
			warnWell:Show()
		elseif args:IsSpellID(79002, 79021, 86856, 86858, 86860) then -- not comfirmed
			warnShard:Show()
		end
	end
end
