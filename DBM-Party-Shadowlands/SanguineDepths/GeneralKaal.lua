local mod	= DBM:NewMod(2407, "DBM-Party-Shadowlands", 8, 1189)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(162099)
mod:SetEncounterID(2363)
mod:SetZone(2284)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnWickedRush		= mod:Warning({type = "count", spellId = 323845, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnPiercingBlur	= mod:Warning({type = "count", spellId = 323821, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnGloomSquall	= mod:Warning({type = "count", spellId = 322895, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerWickedRushCD		= mod:NewCDCountTimer(20.5, 323845, nil, nil, nil, 3)
	--local timerPiercingBlurCD		= mod:NewCDCountTimer(20.5, 323821, nil, nil, nil, 3)
	--local timerGloomSquallCD		= mod:NewCDCountTimer(20.5, 322895, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON..DBM_COMMON_L.IMPORTANT_ICON)

	--mod:AddAuraSoundOption(324086, true, 322895, 1, 1, "placeholder", 2)--Shining Radiance (Gloom Squall)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnWickedRush:SetAlert({1062, 1076}, "placeholder", 2, 2)
			--warnPiercingBlur:SetAlert(1077, "placeholder", 2, 2)
			--warnGloomSquall:SetAlert(1078, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerWickedRushCD:SetTimeline({1062, 1076}, onlyColor)
		--timerPiercingBlurCD:SetTimeline(1077, onlyColor)
		--timerGloomSquallCD:SetTimeline(1078, onlyColor)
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
		"SPELL_CAST_START 323821 322903",
		"SPELL_CAST_SUCCESS 323845 324086",
		"SPELL_AURA_APPLIED 323845",
		"SPELL_AURA_REMOVED 323845"
	--	"SPELL_PERIODIC_DAMAGE",
	--	"SPELL_PERIODIC_MISSED",
	--	"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--Infoframe tracking extra action button usage/CDs of Shining Radiance?
	--[[
	(ability.id = 323821 or ability.id = 322903) and type = "begincast"
	 or ability.id = 323845 and type = "cast"
	--]]
	--Regular Warnings
	local warnWickedRush				= mod:Warning({type = "target", spellId = 323845, color = 2, legacyOption = "announce323845target"})
	local warnShiningRadiance			= mod:Warning({type = "target", spellId = 324086, color = 0, noFilter = true, legacyOption = "announce324086target"})

	--Special Warnings
	local warnWickedRushMoveAway			= mod:Warning({type = "moveaway", spellId = 323845, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn323845moveaway"})
	local yellWickedRush				= mod:NewYell(323845)
	local yellWickedRushFades			= mod:NewShortFadesYell(323845)
	local yellShiningRadiance			= mod:NewYell(324086, nil, nil, nil, "YELL")
	local warnPiercingBlur			= mod:Warning({type = "dodge", spellId = 323810, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn323810dodge"})
	local warnGloomSquall			= mod:Warning({type = "moveto", spellId = 322903, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn322903moveto"})--Trash version, boss version is 324103
	--local warnGTFO					= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn257274gtfo"})

	local timerWickedRushCD				= mod:NewCDTimer(15.8, 323845, nil, nil, nil, 3)--5.7, 15.8, 20.7, 15.8
	local timerPiercingBlurCD			= mod:NewCDTimer(9.3, 323810, nil, nil, nil, 3)--9.3 now? (17-25.4 old)
	local timerGloomSquallCD			= mod:NewCDTimer(37.7, 322903, nil, nil, nil, 2, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerShiningRadiance			= mod:NewCDTimer(35, 324086, nil, nil, nil, 5)

	mod.vb.rushCast = 0
	mod.vb.blurCast = 1
	local shelter = DBM:GetSpellName(324086)

	function mod:OnCombatStart(delay)
		self.vb.rushCast = 0
		self.vb.blurCast = 1--Sequence starts 1 on engage, only 1 cast
		timerWickedRushCD:Start(5.7-delay)
		timerPiercingBlurCD:Start(10.6-delay)
		timerGloomSquallCD:Start(34.5-delay)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 323821 then
			self.vb.blurCast = self.vb.blurCast + 1
			warnPiercingBlur:Show()
			warnPiercingBlur:Play("watchstep")
			timerPiercingBlurCD:Start()
		elseif spellId == 322903 then
			--Each ability cast twice between glooms, then sequence starts over
			self.vb.rushCast = 0
			self.vb.blurCast = 0
			warnGloomSquall:Show(shelter)
			warnGloomSquall:Play("findshelter")
			timerGloomSquallCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 323845 then
			self.vb.rushCast = self.vb.rushCast + 1
			timerWickedRushCD:Start(self.vb.rushCast == 2 and 19.2 or 15.8)
		elseif spellId == 324086 then
			warnShiningRadiance:Show(args.sourceName)
	--		timerShiningRadiance:Start()
			if args:IsPlayerSource() then
				yellShiningRadiance:Yell()
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 323845 then
			warnWickedRush:CombinedShow(0.3, args.destName)
			if args:IsPlayer() then
				warnWickedRushMoveAway:Show()
				warnWickedRushMoveAway:Play("runout")
				yellWickedRush:Yell()
				yellWickedRushFades:Countdown(spellId)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 323845 then
			if args:IsPlayer() then
				yellWickedRushFades:Cancel()
			end
		end
	end

	--[[
	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 309991 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 257453  then

		end
	end
	--]]
end
