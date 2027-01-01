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
	--local warnShadowflameConflagration	= mod:Warning({type = "count", spellId = 1323532, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnSearingCurse				= mod:Warning({type = "count", spellId = 1323573, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Mythic only
	--local warnMoltenMeteor				= mod:Warning({type = "count", spellId = 1323323, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnTwilightFanatics			= mod:Warning({type = "count", spellId = 1323672, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnShadowflameBlast			= mod:Warning({type = "count", spellId = 1326283, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnFlamesOfAscension			= mod:Warning({type = "count", spellId = 1323704, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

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
			--warnShadowflameConflagration:SetAlert(1118, "placeholder", 2, 2)
			--warnSearingCurse:SetAlert(1119, "placeholder", 2, 2)
			--warnMoltenMeteor:SetAlert(1120, "placeholder", 2, 2)
			--warnTwilightFanatics:SetAlert(1121, "placeholder", 2, 2)
			--warnShadowflameBlast:SetAlert(1165, "placeholder", 2, 2)
			--warnFlamesOfAscension:SetAlert(1166, "placeholder", 2, 2)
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

	--Regular Warnings
	local warnShield	= mod:Warning({type = "spell", spellId = 82858, color = 1, legacyOption = "announce82858spell"})
	local warnGrip		= mod:Warning({type = "target", spellId = 79351, color = 2, noFilter = true, legacyOption = "announce79351target"})
	local warnWell		= mod:Warning({type = "spell", spellId = 79340, color = 1, legacyOption = "announce79340spell"})
	local warnShard		= mod:Warning({type = "spell", spellId = 79002, color = 1, legacyOption = "announce79002spell"})

	--Special Warnings
	local warnGripInterrupt	= mod:Warning({type = "interrupt", spellId = 79351, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn79351interrupt"})
	local warnCurse	= mod:Warning({type = "dispel", spellId = 79345, color = 1, special = true, optionDefault = "RemoveCurse", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn79345dispel2"})

	local timerGrip		= mod:NewTargetTimer(5, 79351, nil, nil, nil, 3)

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 79351 and args:IsDestTypePlayer() then
			warnGrip:Show(args.destName)
			timerGrip:Start(args.destName)
		elseif args.spellId == 79345 and self:CheckDispelFilter("curse") then
			warnCurse:Show(args.destName)
			warnCurse:Play("helpdispel")
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 82858 then
			warnShield:Show()
		elseif args.spellId == 79351 and self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
			warnGripInterrupt:Show(args.sourceName)
			warnGripInterrupt:Play("kickcast")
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
