local mod	= DBM:NewMod(112, "DBM-Party-Cataclysm", 7, 67)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(42188)
mod:SetEncounterID(1058)
mod:SetZone(725)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnElementiumBulwark	= mod:NewSpecialWarningCount(1323840, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnPetrifyingAura		= mod:NewSpecialWarningCount(1230565, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnTectonicStomp		= mod:NewSpecialWarningCount(1323957, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnShatteringSlam		= mod:NewSpecialWarningCount(1324942, nil, nil, nil, 2, 2, nil, nil, "placeholder")

	--Likely primary timers
	--local timerElementiumBulwarkCD	= mod:NewCDCountTimer(20.5, 1323840, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON..DBM_COMMON_L.IMPORTANT_ICON)
	--local timerPetrifyingAuraCD		= mod:NewCDCountTimer(20.5, 1230565, nil, nil, nil, 3)
	--local timerTectonicStompCD		= mod:NewCDCountTimer(20.5, 1323957, nil, nil, nil, 3)
	--local timerShatteringSlamCD		= mod:NewCDCountTimer(20.5, 1324942, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(1323946, true, 1323840, 1, 1, "placeholder", 2)--Broken (Elementium Bulwark)
	--mod:AddAuraSoundOption(1323947, true, 1323840, 1, 1, "placeholder", 2)--Quaking Earth (Elementium Bulwark)
	--mod:AddAuraSoundOption(1228358, true, 1228358, 1, 1, "placeholder", 2)--Elementium Fist
	--mod:AddAuraSoundOption(1324807, true, 1323840, 1, 1, "placeholder", 2)--Falling Boulder (Elementium Bulwark)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--specWarnElementiumBulwark:SetAlert(1126, "placeholder", 2, 2)
			--specWarnPetrifyingAura:SetAlert(1127, "placeholder", 2, 2)
			--specWarnTectonicStomp:SetAlert(1128, "placeholder", 2, 2)
			--specWarnShatteringSlam:SetAlert(1139, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerElementiumBulwarkCD:SetTimeline(1126, onlyColor)
		--timerPetrifyingAuraCD:SetTimeline(1127, onlyColor)
		--timerTectonicStompCD:SetTimeline(1128, onlyColor)
		--timerShatteringSlamCD:SetTimeline(1139, onlyColor)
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
		"SPELL_AURA_APPLIED 80467 78939",
		"SPELL_AURA_REMOVED 78939",
		"SPELL_CAST_START 78807 92426 78903",
		"UNIT_HEALTH boss1"
	)

	local warnShatterSoon		= mod:NewSoonAnnounce(78807, 3)
	local warnBulwark			= mod:NewSpellAnnounce(78939, 3)
	local warnEnrage			= mod:NewSpellAnnounce(80467, 3, nil, "Tank")
	local warnEnrageSoon		= mod:NewSoonAnnounce(80467, 2, nil, "Tank")

	local specWarnGroundSlam	= mod:NewSpecialWarningDodge(78903, "Tank", nil, nil, 1, 2, nil, nil, "shockwave")
	local specWarnShatter		= mod:NewSpecialWarningRun(78807, "Melee", nil, 2, 4, 2, nil, nil, "justrun")

	--local timerShatterCD		= mod:NewCDTimer(19, 78807)
	local timerBulwark			= mod:NewBuffActiveTimer(10, 78939, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerBulwarkCD		= mod:NewCDTimer(20, 78939, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerShatter			= mod:NewCastTimer(3, 78807, nil, "Melee", 2, 2, nil, DBM_COMMON_L.DEADLY_ICON)

	mod.vb.prewarnEnrage = false

	function mod:OnCombatStart(delay)
		self.vb.prewarnEnrage = false
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 80467 then
			warnEnrage:Show()
		elseif args.spellId == 78939 then
			warnBulwark:Show()
			timerBulwark:Start()
			timerBulwarkCD:Start()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args.spellId == 78939 then--This can be dispelled.
			timerBulwark:Cancel()
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 78807 then
			timerShatter:Start()
	--		timerShatterCD:Start()
			specWarnShatter:Show()
			specWarnShatter:Play("justrun")
		elseif args.spellId == 92426 then
			warnShatterSoon:Show()
		elseif args.spellId == 78903 then
			specWarnGroundSlam:Show()
			specWarnGroundSlam:Play("shockwave")
		end
	end

	function mod:UNIT_HEALTH(uId)
		local h = UnitHealth(uId) / UnitHealthMax(uId)
		if h > 75 and self.vb.prewarnEnrage then
			self.vb.prewarnEnrage = false
		elseif h > 33 and h < 37 and not self.vb.prewarnEnrage then
			warnEnrageSoon:Show()
			self.vb.prewarnEnrage = true
		end
	end
end
