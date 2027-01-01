local mod	= DBM:NewMod(2475, "DBM-Party-Dragonflight", 2, 1197)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(184580, 184581, 184582)
mod:SetEncounterID(2555)
mod:SetBossHPInfoToHighest()
mod:SetHotfixNoticeRev(20230508000000)
mod:SetMinSyncRevision(20230508000000)
--mod.respawnTime = 29

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnFixateParasite		= mod:Warning({type = "you", spellId = 1254112, color = 1, special = true, voiceVersion = 2})
	--local timerVoidBreathCD			= mod:NewCDCountTimer(20.5, 1243853, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(375286, true, 375286, 1, 1, "placeholder", 2)--Searing Cannonfire
	--mod:AddAuraSoundOption(369563, true, 369563, 1, 1, "placeholder", 2)--Wild Cleave
	--mod:AddAuraSoundOption({369573, 455242}, true, 369573, 1, 1, "placeholder", 2)--Heavy Arrow
	--mod:AddAuraSoundOption(369603, true, 369603, 1, 1, "placeholder", 2)--Defensive Bulwark
	--mod:AddAuraSoundOption(369677, true, 369677, 1, 1, "placeholder", 2)--Ricocheting Shield
	--mod:AddAuraSoundOption(369791, true, 369791, 1, 1, "placeholder", 2)--Skullcracker
	--mod:AddAuraSoundOption(369781, true, 369781, 1, 1, "placeholder", 2)--Dagger Throw
	--mod:AddAuraSoundOption(375398, true, 375398, 1, 1, "placeholder", 2)--Hasty Rearming
	--mod:AddAuraSoundOption(377825, true, 375286, 1, 1, "placeholder", 2)--Burning Pitch (Searing Cannonfire)
	--mod:AddAuraSoundOption(395647, true, 395647, 1, 1, "placeholder", 2)--Fiery Surge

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
		"SPELL_CAST_START 369573 369563 369791 369677 375924",
		"SPELL_CAST_SUCCESS 369677",
		"SPELL_AURA_APPLIED 369602 377825",
		"SPELL_PERIODIC_DAMAGE 377825",
		"SPELL_PERIODIC_MISSED 377825"
	)

	--TODO, verify target scanners. If they work, maybe upgrade it to UNIT_TARGET method
	--TODO, can wild cleave be dodged? Once known, create special warning to dodge it or defensive it.
	--TODO, verify defensive bulwark and if it's actually interruptable
	--https://www.warcraftlogs.com/reports/wjYgPmDaLMxqJWFN#fight=last&pins=2%24Off%24%23244F4B%24expression%24(ability.id%20%3D%20369573%20or%20ability.id%20%3D%20369563%20or%20ability.id%20%3D%20369791%20or%20ability.id%20%3D%20369677%20or%20ability.id%20%3D%20375924)%20and%20type%20%3D%20%22begincast%22%20%20or%20ability.id%20%3D%20369602%20%20or%20type%20%3D%20%22dungeonencounterstart%22%20or%20type%20%3D%20%22dungeonencounterend%22&view=events
	--[[
	(ability.id = 369573 or ability.id = 369563 or ability.id = 369791 or ability.id = 369677 or ability.id = 375924) and type = "begincast"
	 or ability.id = 369602
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--Baelog
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(24740))
	--Regular Warnings
	local warnWildCleave							= mod:Warning({type = "spell", spellId = 369563, color = 2, optionDefault = "Tank", legacyOption = "announce369563spell"})

	--Special Warnings
	local warnHeavyArrow						= mod:Warning({type = "dodge", spellId = 369573, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn369573dodge"})

	local timerHeavyArrowCD							= mod:NewCDTimer(20.6, 369573, nil, nil, nil, 3)
	local timerWildCleaveCD							= mod:NewCDTimer(17, 369563, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Council fights can be messy, on for everyone for now

	--Eric "The Swift"
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(24781))
	local warnSkullcracker						= mod:Warning({type = "dodge", spellId = 369791, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn369791dodge"})

	local timerSkullcrackerCD						= mod:NewCDTimer(25.5, 369791, nil, nil, nil, 3)
	--Olaf
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(24782))
	--Regular Warnings
	local warnRicochetingShield						= mod:Warning({type = "target", spellId = 369677, color = 2, noFilter = true, legacyOption = "announce369677target"})

	--Special Warnings
	local warnRicochetingShieldYou					= mod:Warning({type = "you", spellId = 369677, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn369677you"})
	local yellRicochetingShield						= mod:NewYell(369677)
	local warnDefensiveBulwark					= mod:Warning({type = "interrupt", spellId = 369602, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn369602interrupt"})

	local timerRicochetingShieldCD					= mod:NewCDTimer(16.9, 369677, nil, nil, nil, 3)
	local timerDefensiveBulwarkCD					= mod:NewCDTimer(32.4, 369602, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	--Longboat Raid!
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(24783))
	local timerLongboatRaidCD						= mod:NewCDTimer(27.4, 375924, nil, nil, nil, 6)

	local warnGTFO								= mod:Warning({type = "gtfo", spellId = 377825, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn377825gtfo"})


	function mod:ShieldTarget(targetname)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnRicochetingShieldYou:Show()
			warnRicochetingShieldYou:Play("targetyou")
			yellRicochetingShield:Yell()
		else
			warnRicochetingShield:Show(targetname)
		end
	end

	local function scanBosses(self, delay)
		for i = 1, 3 do
			local unitID = "boss"..i
			if UnitExists(unitID) then
				local cid = self:GetUnitCreatureId(unitID)
				local bossGUID = UnitGUID(unitID)
				if cid == 184581 then--Baelog
					timerWildCleaveCD:Start(7.1-delay, bossGUID)
					timerHeavyArrowCD:Start(19.6-delay, bossGUID)
				elseif cid == 184580 then--Olaf
					timerRicochetingShieldCD:Start(11.1-delay, bossGUID)
					timerDefensiveBulwarkCD:Start(16.2-delay, bossGUID)
				elseif cid == 184582 then--Eric "The Swift"
					timerSkullcrackerCD:Start(5-delay, bossGUID)
				end
			end
		end
	end

	function mod:OnCombatStart(delay)
		self:Schedule(1, scanBosses, self, delay)--1 second delay to give IEEU time to populate boss guids
	end


	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 369573 then
			warnHeavyArrow:Show()
			warnHeavyArrow:Play("shockwave")
			timerHeavyArrowCD:Start(nil, args.sourceGUID)
		elseif spellId == 369563 then
			warnWildCleave:Show()
			timerWildCleaveCD:Start(nil, args.sourceGUID)
		elseif spellId == 369791 then
			warnSkullcracker:Show()
			warnSkullcracker:Play("chargemove")
			timerSkullcrackerCD:Start(nil, args.sourceGUID)
		elseif spellId == 369677 then
			self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "ShieldTarget", 0.1, 8, true)
		elseif spellId == 375924 then
			local bossUid = DBM:GetUnitIdFromGUID(args.sourceGUID)
			if not bossUid then return end--Won't happen but satisfies LuaLS
			local bossPower = UnitPower(bossUid)--If boss power is ever less than 100 when this is cast, they're defeated
			if bossPower == 100 and self:AntiSpam(8, 1) then--at least one caster is alive, start next timer
				timerLongboatRaidCD:Start(77.7)
			end
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			if cid == 184581 then--Baelog
				timerHeavyArrowCD:Stop(args.sourceGUID)
				timerWildCleaveCD:Stop(args.sourceGUID)
				if bossPower == 100 then--Alive, restart timers
					timerWildCleaveCD:Start(23.8, args.sourceGUID)
					timerHeavyArrowCD:Start(35, args.sourceGUID)
				end
			elseif cid == 184580 then--Olaf
				timerRicochetingShieldCD:Stop(args.sourceGUID)
				timerDefensiveBulwarkCD:Stop(args.sourceGUID)
				if bossPower == 100 then--Alive, restart timers
					timerRicochetingShieldCD:Start(29.8)
					timerDefensiveBulwarkCD:Start(34.1, args.sourceGUID)
				end
			elseif cid == 184582 then--Eric "The Swift"
				timerSkullcrackerCD:Stop(args.sourceGUID)
				if bossPower == 100 then--Alive, restart timers
					timerSkullcrackerCD:Start(23.7, args.sourceGUID)
				end
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 369677 then
			--Doesn't go on CD unless cast finishes, if boss is kited around or LOSed he recasts it on someone else
			timerRicochetingShieldCD:Start(12.9, args.sourceGUID)--16.9 - 4
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 369602 then
			timerDefensiveBulwarkCD:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnDefensiveBulwark:Show(args.sourceName)
				warnDefensiveBulwark:Play("kickcast")
			end
		elseif spellId == 377825 and args:IsPlayer() and self:AntiSpam(3, 2) then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 377825 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
end
