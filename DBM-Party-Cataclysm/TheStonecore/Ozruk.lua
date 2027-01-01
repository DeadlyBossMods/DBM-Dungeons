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
	--local warnElementiumBulwark	= mod:Warning({type = "count", spellId = 1323840, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnPetrifyingAura		= mod:Warning({type = "count", spellId = 1230565, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnTectonicStomp		= mod:Warning({type = "count", spellId = 1323957, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnShatteringSlam		= mod:Warning({type = "count", spellId = 1324942, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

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
			--warnElementiumBulwark:SetAlert(1126, "placeholder", 2, 2)
			--warnPetrifyingAura:SetAlert(1127, "placeholder", 2, 2)
			--warnTectonicStomp:SetAlert(1128, "placeholder", 2, 2)
			--warnShatteringSlam:SetAlert(1139, "placeholder", 2, 2)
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

	--Regular Warnings
	local warnShatterSoon		= mod:Warning({type = "soon", spellId = 78807, color = 2, legacyOption = "announce78807soon"})
	local warnBulwark			= mod:Warning({type = "spell", spellId = 78939, color = 2, legacyOption = "announce78939spell"})
	local warnEnrage			= mod:Warning({type = "spell", spellId = 80467, color = 2, optionDefault = "Tank", legacyOption = "announce80467spell"})
	local warnEnrageSoon		= mod:Warning({type = "soon", spellId = 80467, color = 1, optionDefault = "Tank", legacyOption = "announce80467soon"})

	--Special Warnings
	local warnGroundSlam	= mod:Warning({type = "dodge", spellId = 78903, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn78903dodge"})
	local warnShatter		= mod:Warning({type = "run", spellId = 78807, color = 4, special = true, optionDefault = "Melee", optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn78807run2"})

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
			warnShatter:Show()
			warnShatter:Play("justrun")
		elseif args.spellId == 92426 then
			warnShatterSoon:Show()
		elseif args.spellId == 78903 then
			warnGroundSlam:Show()
			warnGroundSlam:Play("shockwave")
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
