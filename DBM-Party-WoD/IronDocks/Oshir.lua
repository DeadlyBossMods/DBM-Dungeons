local mod	= DBM:NewMod(1237, "DBM-Party-WoD", 4, 558)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"
mod.upgradedMPlus = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(79852)
mod:SetEncounterID(1750)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnBreakout		= mod:Warning({type = "count", spellId = 1322377, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnRupturingPounce	= mod:Warning({type = "count", spellId = 1327315, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnFeralSwings		= mod:Warning({type = "count", spellId = 161530, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnDeafeningRoar	= mod:Warning({type = "count", spellId = 1322330, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnEruptingStomp	= mod:Warning({type = "count", spellId = 1327307, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerBreakoutCD			= mod:NewCDCountTimer(20.5, 1322377, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerRupturingPounceCD	= mod:NewCDCountTimer(20.5, 1327315, nil, nil, nil, 3, nil, DBM_COMMON_L.BLEED_ICON)
	--local timerDeafeningRoarCD	= mod:NewCDCountTimer(20.5, 1322330, nil, nil, nil, 3)
	--local timerEruptingStompCD	= mod:NewCDCountTimer(20.5, 1327307, nil, nil, nil, 3)

	--Uncertain timer candidates
	--local timerFeralSwingsCD		= mod:NewCDCountTimer(20.5, 161530, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(178155, true, 1322377, 1, 1, "placeholder", 2)--Acid Spit (Breakout)
	--mod:AddAuraSoundOption(178139, true, 1322377, 1, 1, "placeholder", 2)--Fixate (Breakout)
	--mod:AddAuraSoundOption(178156, true, 1322377, 1, 1, "placeholder", 2)--Acid Splash (Breakout)
	--mod:AddAuraSoundOption(1322367, true, 1322377, 1, 1, "placeholder", 2)--Ravenous (Breakout)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnBreakout:SetAlert(1092, "placeholder", 2, 2)
			--warnRupturingPounce:SetAlert(1093, "placeholder", 2, 2)
			--warnFeralSwings:SetAlert(1094, "placeholder", 2, 2)
			--warnDeafeningRoar:SetAlert(1095, "placeholder", 2, 2)
			--warnEruptingStomp:SetAlert(1182, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerBreakoutCD:SetTimeline(1092, onlyColor)
		--timerRupturingPounceCD:SetTimeline(1093, onlyColor)
		--timerDeafeningRoarCD:SetTimeline(1095, onlyColor)
		--timerEruptingStompCD:SetTimeline(1182, onlyColor)

		--Uncertain timer candidates
		--timerFeralSwingsCD:SetTimeline(1094, onlyColor)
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
		"SPELL_CAST_START 163054",
		"SPELL_CAST_SUCCESS 178124",
		"SPELL_AURA_APPLIED 162415 178156",
		"SPELL_AURA_REMOVED 162415",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--[[
	ability.id = 163054 and type = "begincast"
	 or (ability.id = 178124) and type = "cast"
	 or ability.id = 162415 and (type = "applydebuff" or type = "removedebuff")
	 or ability.id = 161309 and type = "applybuff"
	 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--TODO, Roar cd 37 seconds? Verify
	--TODO, time to feed seems MUCH longer CD now, unfortunately because of this, fight too short to get good cooldown data
	local warnTimeToFeed			= mod:Warning({type = "target", spellId = 162415, color = mod:IsHealer() and 1 or 2, special = mod:IsHealer(), voiceVersion = mod:IsHealer() and 2 or nil, noFilter = true})
	--Regular Warnings
	local warnBreakout				= mod:Warning({type = "target", spellId = 178124, color = 1, noFilter = true, legacyOption = "announce178124target"})

	--Special Warnings
	local warnRendingSlashes	= mod:Warning({type = "dodge", spellId = 161239, color = 3, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn161239dodge"})
	local warnRoar				= mod:Warning({type = "spell", spellId = 163054, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn163054spell"})--Did they delete this?
	local warnTimeToFeedYou		= mod:Warning({type = "you", spellId = 162415, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn162415you"})--Can still move and attack during it, a personal warning lets a person immediately hit self heals/damage reduction abilities.
	local warnAcidSplash		= mod:Warning({type = "move", spellId = 178156, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn178156move"})

	--Rending Slashes still too varaible, like 26-40
	local timerTimeToFeedCD			= mod:NewCDTimer(38.1, 162415, nil, nil, nil, 3)--38-50.2 (mostly 38-42 unless delayed by doubble rending slashhes
	local timerBreakoutCD			= mod:NewCDTimer(38.1, 178124, nil, nil, nil, 1)--38-50.2 (mostly 38-42 unless delayed by doubble rending slashhes

	function mod:OnCombatStart(delay)
		timerBreakoutCD:Start(17.8-delay)
		timerTimeToFeedCD:Start(39-delay)
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 162415 then
			if args:IsPlayer() then
				warnTimeToFeedYou:Show()
				warnTimeToFeedYou:Play("defensive")
			else
				warnTimeToFeed:Show(args.destName)
				if self:IsHealer() then
					warnTimeToFeed:Play("healfull")
				end
			end
		elseif args.spellId == 178156 and args:IsPlayer() and self:AntiSpam(2, 1) then
			warnAcidSplash:Show()
			warnAcidSplash:Play("watchfeet")
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args.spellId == 162415 then
			timerTimeToFeedCD:Start()
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 163054 then--he do not target anything. so can't use target scan.
			warnRoar:Show()
			warnRoar:Play("aesoon")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 178124 then
			warnBreakout:Show(args.destName)
			timerBreakoutCD:Start()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 161309 and self:AntiSpam(5, 2) then
			warnRendingSlashes:Show()
			warnRendingSlashes:Play("chargemove")
		end
	end
end
