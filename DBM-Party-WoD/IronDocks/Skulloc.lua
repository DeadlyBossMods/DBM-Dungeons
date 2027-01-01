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
	--local warnFocusedFire	= mod:Warning({type = "count", spellId = 1322510, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnIronSiegeBomb	= mod:Warning({type = "count", spellId = 1324696, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Mythic only
	--local warnRive			= mod:Warning({type = "count", spellId = 1322566, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnCannonBarrage	= mod:Warning({type = "count", spellId = 168927, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnCrushingSlam	= mod:Warning({type = "count", spellId = 1327396, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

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
			--warnFocusedFire:SetAlert(1096, "placeholder", 2, 2)
			--warnIronSiegeBomb:SetAlert(1097, "placeholder", 2, 2)
			--warnRive:SetAlert(1098, "placeholder", 2, 2)
			--warnCannonBarrage:SetAlert(1099, "placeholder", 2, 2)
			--warnCrushingSlam:SetAlert(1138, "placeholder", 2, 2)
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
	--Regular Warnings
	local warnRapidFire			= mod:Warning({type = "target", spellId = 168398, color = 2, noFilter = true, legacyOption = "announce168398target"})
	local warnBackdraft			= mod:Warning({type = "cast", spellId = 169129, color = 3, legacyOption = "announce169129cast"})
	local warnCannonBarrageEnd	= mod:Warning({type = "ends", spellId = 168929, color = 0, legacyOption = "announce168929ends"})

	--Special Warnings
	local warnRapidFireMoveAway		= mod:Warning({type = "moveaway", spellId = 168398, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn168398moveaway"})
	local yellRapidFire			= mod:NewYell(168398)
	local warnGronSmash		= mod:Warning({type = "spell", spellId = 168227, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn168227spell"})
	local warnCannonBarrage	= mod:Warning({type = "spell", spellId = 168929, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn168929spell"})--Use the one time cast trigger instead of drycode when relogging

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
				warnRapidFireMoveAway:Show()
				warnRapidFireMoveAway:Play("runout")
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
			warnGronSmash:Show()
			warnGronSmash:Play("carefly")
			if self:IsHard() then
				timerBackdraftCD:Start(13.3)
			end
			self.vb.smashActive = true
		elseif spellId == 168929 then
			warnCannonBarrage:Show()
			warnCannonBarrage:Play("findshelter")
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
