local mod	= DBM:NewMod(2415, "DBM-Party-Shadowlands", 8, 1189)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(162103)
mod:SetEncounterID(2361)
mod:SetZone(2284)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local warnCastigate				= mod:Warning({type = "count", spellId = 1321786, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
	--local warnCoalesceManifestation	= mod:Warning({type = "count", spellId = 1331437, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

	--Likely primary timers
	--local timerCastigateCD				= mod:NewCDCountTimer(20.5, 1321786, nil, nil, nil, 3)
	--local timerCoalesceManifestationCD	= mod:NewCDCountTimer(20.5, 1331437, nil, nil, nil, 3)

	--mod:AddAuraSoundOption(1320913, true, 1331437, 1, 1, "placeholder", 2)--Residue (Coalesce Manifestation)
	--mod:AddAuraSoundOption(1320909, true, 1331437, 1, 1, "placeholder", 2)--Overflowing Pride (Coalesce Manifestation)
	--mod:AddAuraSoundOption(328494, true, 328494, 1, 1, "placeholder", 2)--Sintouched Anima
	--mod:AddAuraSoundOption(1321905, true, 1321905, 1, 1, "placeholder", 2)--Executioner's Pursuit

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnCastigate:SetAlert(1067, "placeholder", 2, 2)
			--warnCoalesceManifestation:SetAlert(1068, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerCastigateCD:SetTimeline(1067, onlyColor)
		--timerCoalesceManifestationCD:SetTimeline(1068, onlyColor)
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
		"SPELL_CAST_START 322554",
	--	"SPELL_CAST_SUCCESS 322574",
		"SPELL_AURA_APPLIED 323548 328494",
	--	"SPELL_PERIODIC_DAMAGE",
	--	"SPELL_PERIODIC_MISSED",
		"UNIT_DIED"
	--	"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--[[
	ability.id = 322554 and type = "begincast"
	 or ability.id = 323548 and type = "applydebuff"
	--]]
	--Regular Warnings
	local warnCastigate					= mod:Warning({type = "target", spellId = 322554, color = 3, noFilter = true, legacyOption = "announce322554target"})

	--Special Warnings
	local warnCastigateMoveAway				= mod:Warning({type = "moveaway", spellId = 322554, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn322554moveaway"})
	local yellCastigate					= mod:NewYell(322554)
	local warnCoalesceManifestation	= mod:Warning({type = "switch", spellId = 322574, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn322574switch"})
	local warnSintouchedAnima		= mod:Warning({type = "dispel", spellId = 328494, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn328494dispel"})
	--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn257274gtfo"})

	local timerCastigateCD				= mod:NewNextTimer(20.5, 322554, nil, nil, nil, 3)
	local timerCoalesceManifestationCD	= mod:NewCDTimer(29.5, 322574, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)--30 with a standard variationn of 1

	mod:AddNamePlateOption("NPAuraOnEnergy", 323548)

	mod.vb.AddsActive = 0
	local unitTracked = {}

	function mod:CastigateTarget(targetname, uId, bossuid, scanningTime)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnCastigateMoveAway:Show()
			warnCastigateMoveAway:Play("targetyou")
			yellCastigate:Yell()
		else
			warnCastigate:Show(targetname)
		end
	end

	function mod:OnCombatStart(delay)
		self.vb.AddsActive = 0
		table.wipe(unitTracked)
		timerCastigateCD:Start(3.7-delay)
		timerCoalesceManifestationCD:Start(14.6-delay)
		if self.Options.NPAuraOnEnergy then
			DBM:FireEvent("BossMod_EnableHostileNameplates")
		end
	end

	function mod:OnCombatEnd()
		if self.Options.NPAuraOnEnergy then
			DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
		end
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 322554 then
			timerCastigateCD:Start()
			self:BossTargetScanner(args.sourceGUID, "CastigateTarget", 0.1, 8)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 323548 then
			self.vb.AddsActive = self.vb.AddsActive + 1
			warnCoalesceManifestation:Show()
			warnCoalesceManifestation:Play("killmob")
			timerCoalesceManifestationCD:Start()
			if self.Options.NPAuraOnEnergy and self.vb.AddsActive == 1 then
				self:RegisterOnUpdateHandler(function(self)
					for i = 1, 40 do
						local UnitID = "nameplate"..i
						local GUID = UnitGUID(UnitID)
						if GUID then
							local cid = self:GetCIDFromGUID(GUID) or 0
							if cid == 168882 then
								local unitPower = UnitPower(UnitID)
								if not unitTracked[GUID] then unitTracked[GUID] = "None" end
								if (unitPower < 30) then
									if unitTracked[GUID] ~= "Green" then
										unitTracked[GUID] = "Green"
										DBM.Nameplate:Show(true, GUID, 276299, 463281)
									end
								elseif (unitPower < 60) then
									if unitTracked[GUID] ~= "Yellow" then
										unitTracked[GUID] = "Yellow"
										DBM.Nameplate:Hide(true, GUID, 276299, 463281)
										DBM.Nameplate:Show(true, GUID, 276299, 460954)
									end
								elseif (unitPower < 90) then
									if unitTracked[GUID] ~= "Red" then
										unitTracked[GUID] = "Red"
										DBM.Nameplate:Hide(true, GUID, 276299, 460954)
										DBM.Nameplate:Show(true, GUID, 276299, 463282)
									end
								elseif (unitPower < 100) then
									if unitTracked[GUID] ~= "Critical" then
										unitTracked[GUID] = "Critical"
										DBM.Nameplate:Hide(true, GUID, 276299, 463282)
										DBM.Nameplate:Show(true, GUID, 276299, 237521)
									end
								end
							end
						end
					end
				end, 1)
			end
		elseif spellId == 328494 and args:IsDestTypePlayer() and self:CheckDispelFilter("curse") then
			warnSintouchedAnima:Show(args.destName)
			warnSintouchedAnima:Play("helpdispel")
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 168882 then
			DBM.Nameplate:Hide(true, args.destGUID)
			unitTracked[args.destGUID] = nil
			self.vb.AddsActive = self.vb.AddsActive - 1
			if self.vb.AddsActive == 0 then
				self:UnregisterOnUpdateHandler()--Kill scanner, no adds left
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
