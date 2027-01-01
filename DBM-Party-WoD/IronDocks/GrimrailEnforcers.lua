local mod	= DBM:NewMod(1236, "DBM-Party-WoD", 4, 558)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"
mod.upgradedMPlus = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(80805, 80816, 80808)
mod:SetEncounterID(1748)
mod:SetBossHPInfoToHighest()

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnFlamingSlash						= mod:Warning({type = "count", spellId = 1321957, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnBombsquad						= mod:Warning({type = "count", spellId = 1322002, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnSanguineSphere					= mod:Warning({type = "count", spellId = 1322108, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnBurningBlade						= mod:Warning({type = "count", spellId = 1321947, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnMalfunctioningJumperCables9000XL	= mod:Warning({type = "count", spellId = 163376, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnBloodTeleport					= mod:Warning({type = "count", spellId = 1327301, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerFlamingSlashCD						= mod:NewCDCountTimer(20.5, 1321957, nil, nil, nil, 3)
	--local timerBombsquadCD							= mod:NewCDCountTimer(20.5, 1322002, nil, nil, nil, 3)
	--local timerSanguineSphereCD					= mod:NewCDCountTimer(20.5, 1322108, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON..DBM_COMMON_L.IMPORTANT_ICON)
	--local timerBurningBladeCD						= mod:NewCDCountTimer(20.5, 1321947, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	--local timerMalfunctioningJumperCables9000XLCD	= mod:NewCDCountTimer(20.5, 163376, nil, nil, nil, 3)
	--local timerBloodTeleportCD						= mod:NewCDCountTimer(20.5, 1327301, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(163740, true, 163740, 1, 1, "placeholder", 2)--Tainted Blood
	--mod:AddAuraSoundOption(1321997, true, 1322002, 1, 1, "placeholder", 2)--Targeted Destruction (Bombsquad)
	--mod:AddAuraSoundOption(165122, true, 165122, 1, 1, "placeholder", 2)--Blood Bolt
	--mod:AddAuraSoundOption(1321987, true, 1321957, 1, 1, "placeholder", 2)--Fiery Cyclone (Flaming Slash)
	--mod:AddAuraSoundOption(1324121, true, 1324121, 1, 1, "placeholder", 2)--Empowered

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnFlamingSlash:SetAlert(1085, "placeholder", 2, 2)
			--warnBombsquad:SetAlert(1086, "placeholder", 2, 2)
			--warnSanguineSphere:SetAlert(1087, "placeholder", 2, 2)
			--warnBurningBlade:SetAlert(1088, "placeholder", 2, 2)
			--warnMalfunctioningJumperCables9000XL:SetAlert(1089, "placeholder", 2, 2)
			--warnBloodTeleport:SetAlert(1181, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerFlamingSlashCD:SetTimeline(1085, onlyColor)
		--timerBombsquadCD:SetTimeline(1086, onlyColor)
		--timerSanguineSphereCD:SetTimeline(1087, onlyColor)
		--timerBurningBladeCD:SetTimeline(1088, onlyColor)
		--timerMalfunctioningJumperCables9000XLCD:SetTimeline(1089, onlyColor)
		--timerBloodTeleportCD:SetTimeline(1181, onlyColor)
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
		"SPELL_CAST_START 163665 163390 163379",
		"SPELL_AURA_APPLIED 163689 181089",
		"SPELL_AURA_REMOVED 163689",
		"UNIT_DIED"
	)

	--[[
	(ability.id = 163390 or ability.id = 163379 or ability.id = 163665) and type = "begincast"
	 or (ability.id = 163689 or ability.id = 181089) and type = "applybuff"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--Ahri'ok Dugru
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(10449))
	--Regular Warnings
	local warnSphereEnd				= mod:Warning({type = "ends", spellId = 163689, color = 0, legacyOption = "announce163689ends"})

	--Special Warnings
	local warnSanguineSphere	= mod:Warning({type = "reflect", spellId = 163689, color = 1, special = true, optionDefault = "-Healer", optionVersion = 2, voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn163689reflect2"})

	local timerSanguineSphere		= mod:NewTargetTimer(15, 163689, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	--Makogg Emberblade
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(10453))
	local warnFlamingSlash		= mod:Warning({type = "dodge", spellId = 163665, color = 3, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn163665dodge"})--Devastating in challenge modes. move or die.
	local warnLavaSwipe			= mod:Warning({type = "spell", spellId = 165152, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn165152spell"})

	local timerFlamingSlashCD		= mod:NewNextTimer(29, 163665, nil, nil, nil, 3, nil, nil, nil, 1, 4)
	local timerLavaSwipeCD			= mod:NewNextTimer(29, 165152, nil, nil, nil, 3)
	--Neesa Nox
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(10456))
	--Regular Warnings
	local warnOgreTraps				= mod:Warning({type = "cast", spellId = 163390, color = 2, legacyOption = "announce163390cast"})

	--Special Warnings
	local warnBigBoom			= mod:Warning({type = "spell", spellId = 163379, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn163379spell"})--maybe use switch.

	local timerOgreTrapsCD			= mod:NewCDTimer(24.4, 163390, nil, nil, nil, 3)--25-30 variation.

	function mod:OnCombatStart(delay)
		timerFlamingSlashCD:Start(4.6-delay)
		timerOgreTrapsCD:Start(11.5-delay)
		timerLavaSwipeCD:Start(14.3 - delay)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 163665 then
			warnFlamingSlash:Show()
			warnFlamingSlash:Play("chargemove")
			if self:IsNormal() then
				timerFlamingSlashCD:Start(41.5)
			else
				timerFlamingSlashCD:Start()
			end
		elseif spellId == 163390 then
			warnOgreTraps:Show()
			timerOgreTrapsCD:Start()
		elseif spellId == 163379 then
			warnBigBoom:Show()
			warnBigBoom:Play("watchstep")
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 163689 then
			warnSanguineSphere:Show(args.destName)
			warnSanguineSphere:Play("stopattack")
			local unitid
			for i = 1, 3 do
				if UnitGUID("boss"..i) == args.destGUID then
					unitid = "boss"..i
				end
			end
			if unitid then
				local _, _, _, _, duration, expires = DBM:UnitBuff(unitid, args.spellName)
				if expires then
					timerSanguineSphere:Start(expires-GetTime(), args.destName)
				end
			end
		elseif args.spellId == 181089 then--Encounter event
			warnLavaSwipe:Show()
			warnLavaSwipe:Play("shockwave")
			if self:IsHard() then
				timerLavaSwipeCD:Start()--29
			else
				timerLavaSwipeCD:Start(41.5)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args.spellId == 163689 then
			timerSanguineSphere:Cancel(args.destName)
			warnSphereEnd:Show()
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 80805 then--Makogg Emberblade
			timerFlamingSlashCD:Cancel()
			timerLavaSwipeCD:Cancel()
		elseif cid == 80808 then--Neesa Nox
			timerOgreTrapsCD:Cancel()
		elseif cid == 80816 then
			timerSanguineSphere:Cancel()
		end
	end
end
