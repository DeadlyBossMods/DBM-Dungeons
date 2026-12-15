local mod	= DBM:NewMod(1238, "DBM-Party-WoD", 4, 558)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"
mod.upgradedMPlus = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(83612)
mod:SetEncounterID(1754)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnFocusedFire	= mod:NewSpecialWarningCount(1322510, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnIronSiegeBomb	= mod:NewSpecialWarningCount(1324696, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Mythic only
	--local specWarnRive			= mod:NewSpecialWarningCount(1322566, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnCannonBarrage	= mod:NewSpecialWarningCount(168927, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnCrushingSlam	= mod:NewSpecialWarningCount(1327396, nil, nil, nil, 2, 2, nil, nil, "placeholder")

	--Likely primary timers
	--local timerFocusedFireCD		= mod:NewCDCountTimer(20.5, 1322510, nil, nil, nil, 3)
	--local timerIronSiegeBombCD	= mod:NewCDCountTimer(20.5, 1324696, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON..DBM_COMMON_L.IMPORTANT_ICON)--Mythic only
	--local timerRiveCD			= mod:NewCDCountTimer(20.5, 1322566, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	--local timerCannonBarrageCD	= mod:NewCDCountTimer(20.5, 168927, nil, nil, nil, 3)
	--local timerCrushingSlamCD		= mod:NewCDCountTimer(20.5, 1327396, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(169129, true, 168927, 1, 1, "placeholder", 2)--Backdraft (Cannon Barrage)
	--mod:AddAuraSoundOption(1322584, true, 1322584, 1, 1, "placeholder", 2)--Frenzy
	--mod:AddAuraSoundOption(1322479, true, 1322479, 1, 1, "placeholder", 2)--Massive Fists
	--mod:AddAuraSoundOption(1324703, true, 1324696, 1, 1, "placeholder", 2)--Triggered Explosion (Iron Siege Bomb)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--specWarnFocusedFire:SetAlert(1096, "placeholder", 2, 2)
			--specWarnIronSiegeBomb:SetAlert(1097, "placeholder", 2, 2)
			--specWarnRive:SetAlert(1098, "placeholder", 2, 2)
			--specWarnCannonBarrage:SetAlert(1099, "placeholder", 2, 2)
			--specWarnCrushingSlam:SetAlert(1138, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerFocusedFireCD:SetTimeline(1096, onlyColor)
		--timerIronSiegeBombCD:SetTimeline(1097, onlyColor)
		--timerRiveCD:SetTimeline(1098, onlyColor)
		--timerCannonBarrageCD:SetTimeline(1099, onlyColor)
		--timerCrushingSlamCD:SetTimeline(1138, onlyColor)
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
		"SPELL_AURA_APPLIED 168398 181089",
		"SPELL_CAST_START 168929 168227 169129",
		"UNIT_DIED"
	)

	--[[
	(ability.id = 168227 or ability.id = 168929 or ability.id = 169129) and type = "begincast"
	 or ability.id = 168398 and type = "applydebuff"
	 or ability.id = 181089
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	local warnRapidFire			= mod:NewTargetNoFilterAnnounce(168398, 3)
	local warnBackdraft			= mod:NewCastAnnounce(169129, 4)
	local warnCannonBarrageEnd	= mod:NewEndAnnounce(168929, 1)

	local specWarnRapidFire		= mod:NewSpecialWarningMoveAway(168398, nil, nil, nil, 1, 2, nil, nil, "runout")
	local yellRapidFire			= mod:NewYell(168398)
	local specWarnGronSmash		= mod:NewSpecialWarningSpell(168227, nil, nil, nil, 2, 2, nil, nil, "carefly")
	local specWarnCannonBarrage	= mod:NewSpecialWarningSpell(168929, nil, nil, nil, 3, 2, nil, nil, "findshelter")--Use the one time cast trigger instead of drycode when relogging

	local timerRapidFireCD		= mod:NewCDTimer(11.5, 168398, nil, nil, nil, 3)
	local timerRapidFire		= mod:NewTargetTimer(5, 168398, nil, "-Tank", nil, 5)
	local timerGronSmashCD		= mod:NewCDTimer(40.1, 168227, nil, nil, nil, 2)
	local timerBackdraftCD		= mod:NewCDTimer(13.3, 169129, nil, nil, nil, 3)
	mod.vb.smashActive = false

	function mod:OnCombatStart(delay)
		self.vb.smashActive = false
		timerGronSmashCD:Start(30-delay)
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 168398 then
			timerRapidFire:Start(args.destName)
			timerRapidFireCD:Start()
			if args:IsPlayer() then
				specWarnRapidFire:Show()
				specWarnRapidFire:Play("runout")
				yellRapidFire:Yell()
			else
				warnRapidFire:Show(args.destName)
			end
		elseif args.spellId == 181089 then--Encounter Event
			self.vb.smashActive = false
			warnCannonBarrageEnd:Show()
			timerBackdraftCD:Stop()
			timerGronSmashCD:Start(40.1)
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 168227 then
			timerRapidFireCD:Stop()
			specWarnGronSmash:Show()
			specWarnGronSmash:Play("carefly")
			if self:IsHard() then
				timerBackdraftCD:Start(13.3)
			end
			self.vb.smashActive = true
		elseif spellId == 168929 then
			specWarnCannonBarrage:Show()
			specWarnCannonBarrage:Play("findshelter")
		elseif spellId == 169129 then
			warnBackdraft:Show()
			if self.vb.smashActive then--Only start timer if smash active, sometimes it can go off on transition but it won't be cast again
				timerBackdraftCD:Start(6.5)
			end
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 83613 then
			timerRapidFireCD:Cancel()
			timerRapidFire:Cancel()
		end
	end
end
