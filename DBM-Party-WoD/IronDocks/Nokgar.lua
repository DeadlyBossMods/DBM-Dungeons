local mod	= DBM:NewMod(1235, "DBM-Party-WoD", 4, 558)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"
mod.upgradedMPlus = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(81297, 81305)
mod:SetEncounterID(1749)
mod:SetBossHPInfoToHighest(false)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnViciousSwing		= mod:NewSpecialWarningCount(1321891, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnBurningArrows	= mod:NewSpecialWarningCount(164635, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnMassiveCleave	= mod:NewSpecialWarningCount(1321875, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnFerociousHowl	= mod:NewSpecialWarningCount(1321898, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnSavageLeap		= mod:NewSpecialWarningCount(1321893, nil, nil, nil, 2, 2, nil, nil, "placeholder")

	--Likely primary timers
	--local timerViciousSwingCD		= mod:NewCDCountTimer(20.5, 1321891, nil, nil, nil, 3)
	--local timerBurningArrowsCD	= mod:NewCDCountTimer(20.5, 164635, nil, nil, nil, 3)
	--local timerMassiveCleaveCD	= mod:NewCDCountTimer(20.5, 1321875, nil, nil, nil, 3)
	--local timerFerociousHowlCD	= mod:NewCDCountTimer(20.5, 1321898, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	--local timerSavageLeapCD		= mod:NewCDCountTimer(20.5, 1321893, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.BLEED_ICON)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--specWarnViciousSwing:SetAlert(1079, "placeholder", 2, 2)
			--specWarnBurningArrows:SetAlert(1080, "placeholder", 2, 2)
			--specWarnMassiveCleave:SetAlert(1081, "placeholder", 2, 2)
			--specWarnFerociousHowl:SetAlert(1082, "placeholder", 2, 2)
			--specWarnSavageLeap:SetAlert(1083, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerViciousSwingCD:SetTimeline(1079, onlyColor)
		--timerBurningArrowsCD:SetTimeline(1080, onlyColor)
		--timerMassiveCleaveCD:SetTimeline(1081, onlyColor)
		--timerFerociousHowlCD:SetTimeline(1082, onlyColor)
		--timerSavageLeapCD:SetTimeline(1083, onlyColor)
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
		"SPELL_CAST_START 164426",
		"SPELL_CAST_SUCCESS 164835 175755 164635",
		"SPELL_AURA_APPLIED 164426 164632",
		"SPELL_AURA_REMOVED 164426"
	)

	--TODO, see if boss is missing UnitID in stage 1 in M+ version
	--[[
	(ability.id = 164635 or ability.id = 175755 or ability.id = 164835) and type = "cast"
	 or ability.id = 164426 and type = "begincast"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
	--]]
	local warnBloodLettingHowl				= mod:NewSpellAnnounce(164835, 3)
	local warnNokgar						= mod:NewSpellAnnounce(-10433, 3, "134170")

	local specWarnBurningArrows				= mod:NewSpecialWarningSpell(164635, nil, nil, nil, 2, 2, nil, nil, "watchfeet")
	local specWarnBurningArrowsMove			= mod:NewSpecialWarningMove(164635, nil, nil, nil, 1, 8, nil, nil, "watchfeet")
	local specWarnRecklessProvocation		= mod:NewSpecialWarningReflect(164426, nil, nil, nil, 1, 2, nil, nil, "stopattack")
	local specWarnRecklessProvocationEnd	= mod:NewSpecialWarningEnd(164426, nil, nil, nil, 1, 2, nil, nil, "safenow")

	local timerRecklessProvocationCD		= mod:NewCDTimer(42.5, 164426, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerRecklessProvocation			= mod:NewBuffActiveTimer(5, 164426, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerBurningArrowsCD				= mod:NewCDTimer(25, 164635, nil, nil, nil, 3)--25~42 variable
	local timerBloodlettingHowlCD			= mod:NewCDTimer(25, 164835, nil, nil, nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)

	function mod:OnCombatStart(delay)
		self:SetStage(1)
		timerBurningArrowsCD:Start(15-delay)
		--timerBloodlettingHowlCD:Start(33.9-delay)--Iffy
		--timerRecklessProvocationCD:Start(43.7-delay)--Iffy
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 164426 then
			timerRecklessProvocationCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 164835 then
			warnBloodLettingHowl:Show()
			timerBloodlettingHowlCD:Start()
		elseif args.spellId == 175755 then--Discmount
			self:SetStage(2)
			warnNokgar:Show()
			timerRecklessProvocationCD:Stop()
			timerBurningArrowsCD:Stop()
			timerBloodlettingHowlCD:Stop()
			timerBloodlettingHowlCD:Start(4.8)
			timerBurningArrowsCD:Start(15.7)--15.7-18.2 depending on whether it gets spell queued behind Reckless
			timerRecklessProvocationCD:Start(15.8)
		elseif args.spellId == 164635 then
			specWarnBurningArrows:Show()
			specWarnBurningArrows:Play("watchfeet")
			timerBurningArrowsCD:Start(self:GetStage(1) and 30 or 40)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 164426 then
			specWarnRecklessProvocation:Show(args.destName)
			specWarnRecklessProvocation:Play("stopattack")
			timerRecklessProvocation:Start()
		elseif args.spellId == 164632 and args:IsPlayer() and self:AntiSpam(2, 2) then
			specWarnBurningArrowsMove:Show()
			specWarnBurningArrowsMove:Play("watchfeet")
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args.spellId == 164426 then
			specWarnRecklessProvocationEnd:Show()
			specWarnRecklessProvocationEnd:Play("safenow")
		end
	end
end
