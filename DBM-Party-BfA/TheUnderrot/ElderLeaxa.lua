local mod	= DBM:NewMod(2157, "DBM-Party-BfA", 8, 1022)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(131318)
mod:SetEncounterID(2111)
mod:SetZone(1841)
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnTaintOfGhuun	= mod:Warning({type = "count", spellId = 1328533, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnCreepingShadow	= mod:Warning({type = "count", spellId = 1328541, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnBloodMirror		= mod:Warning({type = "count", spellId = 264603, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Mythic only
	--local warnSanguineFeast	= mod:Warning({type = "count", spellId = 264747, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerTaintOfGhuunCD		= mod:NewCDCountTimer(20.5, 1328533, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerBloodMirrorCD		= mod:NewCDCountTimer(20.5, 264603, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)--Mythic only

	--Uncertain timer candidates
	--local timerCreepingShadowCD	= mod:NewCDCountTimer(20.5, 1328541, nil, nil, nil, 3)
	--local timerSanguineFeastCD		= mod:NewCDCountTimer(20.5, 264747, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(1328538, true, 1328538, 1, 1, "placeholder", 2)--Corrupted Blood Pool
	--mod:AddAuraSoundOption(1328540, true, 1328533, 1, 1, "placeholder", 2)--Tainted Explosion (Taint of G'huun)
	--mod:AddAuraSoundOption(1328539, true, 1328538, 1, 1, "placeholder", 2)--Corrupted Blood (Corrupted Blood Pool)
	--mod:AddAuraSoundOption(1328535, true, 1328533, 1, 1, "placeholder", 2)--Sanguine Rupture (Taint of G'huun)
	--mod:AddAuraSoundOption(1335550, true, 264603, 1, 1, "placeholder", 2)--Piercing Blood (Blood Mirror)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnTaintOfGhuun:SetAlert(1189, "placeholder", 2, 2)
			--warnCreepingShadow:SetAlert(1190, "placeholder", 2, 2)
			--warnBloodMirror:SetAlert(1191, "placeholder", 2, 2)
			--warnSanguineFeast:SetAlert(1192, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerTaintOfGhuunCD:SetTimeline(1189, onlyColor)
		--timerBloodMirrorCD:SetTimeline(1191, onlyColor)

		--Uncertain timer candidates
		--timerCreepingShadowCD:SetTimeline(1190, onlyColor)
		--timerSanguineFeastCD:SetTimeline(1192, onlyColor)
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
		"SPELL_CAST_START 260879 260894 264757 264603"
	)

	--TODO, Blood mirror timer
	local warnBloodBolt				= mod:Warning({type = "interrupt", spellId = 260879, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn260879interrupt"})
	local warnCreepingRot			= mod:Warning({type = "dodge", spellId = 260894, color = 2, special = true, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn260894dodge"})
	local warnSanguineFeast			= mod:Warning({type = "dodge", spellId = 264757, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn264757dodge"})
	--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 238028, color = 1, special = true, voiceVersion = 8})

	--TODO: Use NewNextSourceTimer to split adds from boss
	local timerBloodBoltCD				= mod:NewCDTimer(6.1, 260879, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerCreepingRotCD			= mod:NewNextTimer(15.8, 260894, nil, nil, nil, 3)
	local timerSanguineFeastCD			= mod:NewNextTimer(30, 264757, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)
	local timerBloodMirrorCD			= mod:NewCDTimer(47.4, 264603, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)--47.4-49.8

	mod:AddInfoFrameOption(260685, "Healer")

	function mod:OnCombatStart(delay)
		--timerBloodBoltCD:Start(1-delay)--Instantly
		timerCreepingRotCD:Start(10.8-delay)
		timerBloodMirrorCD:Start(15.8-delay)
		if not self:IsNormal() then--Exclude normal, but allow heroic/mythic/mythic+
			timerSanguineFeastCD:Start(6.8-delay)
		end
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(DBM:GetSpellName(260685))
			DBM.InfoFrame:Show(5, "playerdebuffstacks", 260685, 1)
		end
	end

	function mod:OnCombatEnd()
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 260879 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBloodBolt:Show(args.sourceName)
			warnBloodBolt:Play("kickcast")
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			if cid == 131318 then--Main boss
				timerBloodBoltCD:Start()
			else

			end
		elseif spellId == 260894 and self:AntiSpam(3, 1) then
			warnCreepingRot:Show()
			warnCreepingRot:Play("watchwave")
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			if cid == 131318 then--Main boss
				timerCreepingRotCD:Start()
			else

			end
		elseif spellId == 264757 then
			warnSanguineFeast:Show()
			warnSanguineFeast:Play("watchstep")
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			if cid == 131318 then--Main boss
				timerSanguineFeastCD:Start()
			else

			end
		elseif spellId == 264603 then
			timerBloodMirrorCD:Start()
		end
	end
end
