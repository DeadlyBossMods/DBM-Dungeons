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
	--local specWarnFlamingSlash						= mod:NewSpecialWarningCount(1321957, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnBombsquad						= mod:NewSpecialWarningCount(1322002, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnSanguineSphere					= mod:NewSpecialWarningCount(1322108, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnBurningBlade						= mod:NewSpecialWarningCount(1321947, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnMalfunctioningJumperCables9000XL	= mod:NewSpecialWarningCount(163376, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnBloodTeleport					= mod:NewSpecialWarningCount(1327301, nil, nil, nil, 2, 2, nil, nil, "placeholder")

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
			--specWarnFlamingSlash:SetAlert(1085, "placeholder", 2, 2)
			--specWarnBombsquad:SetAlert(1086, "placeholder", 2, 2)
			--specWarnSanguineSphere:SetAlert(1087, "placeholder", 2, 2)
			--specWarnBurningBlade:SetAlert(1088, "placeholder", 2, 2)
			--specWarnMalfunctioningJumperCables9000XL:SetAlert(1089, "placeholder", 2, 2)
			--specWarnBloodTeleport:SetAlert(1181, "placeholder", 2, 2)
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
	local warnSphereEnd				= mod:NewEndAnnounce(163689, 1)

	local specWarnSanguineSphere	= mod:NewSpecialWarningReflect(163689, "-Healer", nil, 2, 1, 2, nil, nil, "stopattack")

	local timerSanguineSphere		= mod:NewTargetTimer(15, 163689, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	--Makogg Emberblade
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(10453))
	local specWarnFlamingSlash		= mod:NewSpecialWarningDodge(163665, nil, nil, nil, 3, 2, nil, nil, "chargemove")--Devastating in challenge modes. move or die.
	local specWarnLavaSwipe			= mod:NewSpecialWarningSpell(165152, nil, nil, nil, 2, 2, nil, nil, "shockwave")

	local timerFlamingSlashCD		= mod:NewNextTimer(29, 163665, nil, nil, nil, 3, nil, nil, nil, 1, 4)
	local timerLavaSwipeCD			= mod:NewNextTimer(29, 165152, nil, nil, nil, 3)
	--Neesa Nox
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(10456))
	local warnOgreTraps				= mod:NewCastAnnounce(163390, 3)

	local specWarnBigBoom			= mod:NewSpecialWarningSpell(163379, nil, nil, nil, 2, 2, nil, nil, "watchstep")--maybe use switch.

	local timerOgreTrapsCD			= mod:NewCDTimer(24.4, 163390, nil, nil, nil, 3)--25-30 variation.

	function mod:OnCombatStart(delay)
		timerFlamingSlashCD:Start(4.6-delay)
		timerOgreTrapsCD:Start(11.5-delay)
		timerLavaSwipeCD:Start(14.3 - delay)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 163665 then
			specWarnFlamingSlash:Show()
			specWarnFlamingSlash:Play("chargemove")
			if self:IsNormal() then
				timerFlamingSlashCD:Start(41.5)
			else
				timerFlamingSlashCD:Start()
			end
		elseif spellId == 163390 then
			warnOgreTraps:Show()
			timerOgreTrapsCD:Start()
		elseif spellId == 163379 then
			specWarnBigBoom:Show()
			specWarnBigBoom:Play("watchstep")
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 163689 then
			specWarnSanguineSphere:Show(args.destName)
			specWarnSanguineSphere:Play("stopattack")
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
			specWarnLavaSwipe:Show()
			specWarnLavaSwipe:Play("shockwave")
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
