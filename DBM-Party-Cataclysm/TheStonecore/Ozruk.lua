local mod	= DBM:NewMod(112, "DBM-Party-Cataclysm", 7, 67)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetCreatureID(42188)
mod:SetEncounterID(1058)
mod:SetZone(725)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnFixateParasite		= mod:NewSpecialWarningYou(1254112, nil, nil, nil, 1, 2)
	--local timerVoidBreathCD			= mod:NewCDCountTimer(20.5, 1243853, nil, nil, nil, 3)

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
