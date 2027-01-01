local mod	= DBM:NewMod("ArtifactTwins", "DBM-Challenges", 3)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(116409, 116410)--Raest Magespear, Karam Magespear
mod:SetEncounterID(3614)
mod:SetBossHPInfoToHighest()
mod.soloChallenge = true

mod:RegisterCombat("combat")
mod:SetReCombatTime(20, 5)--Basically killing of recombat restriction. mage tower lets you spam retry, we want the mod to let you

if DBM:IsRestricted() then
	--Regular Warnings
	--local warnPhase				= mod:Warning({type = "stagechange", spellId = 0, color = 1})
	--local warnRisingDragon		= mod:Warning({type = "spell", spellId = 235426, color = 2})

	--Special Warnings
	--local warnFixate			= mod:Warning({type = "run", spellId = 202081, color = 4, special = true, voiceVersion = 2, voice = "justrun"})
	--local warnGrasp			= mod:Warning({type = "interrupt", spellId = 235578, color = 1, special = true, voiceVersion = 2, voice = "kickcast"})
	--local warnRift			= mod:Warning({type = "switch", spellId = 235446, color = 1, special = true, voiceVersion = 2, voice = "killmob"})
	--local warnRune			= mod:Warning({type = "moveto", spellId = 236460, color = 1, special = true, voiceVersion = 12, voice = "getinyellowrunes"})

	--local timerRisingDragonCD		= mod:NewCDCountTimer(0, 235426, nil, nil, nil, 2)
	--local timerHandCD				= mod:NewCDCountTimer(0, 235580, nil, nil, nil, 1, 235578, DBM_COMMON_L.DAMAGE_ICON)
	--local timerGraspCD			= mod:NewCDCountTimer(0, 235578, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	--local timerRuneCD				= mod:NewCDCountTimer(0, 236460, nil, nil, nil, 5)
	local badStateDetected = false
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnFixate:SetAlert(0, "justrun", 2)
			--warnGrasp:SetAlert(0, "kickcast", 2)
			--warnRift:SetAlert(0, "killmob", 2)
			--warnRune:SetAlert(0, "getinyellowrunes", 2)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--timerRisingDragonCD:SetTimeline(0, onlyColor)
		--timerHandCD:SetTimeline(0, onlyColor)
		--timerGraspCD:SetTimeline(0, onlyColor)
		--timerRuneCD:SetTimeline(0, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		badStateDetected = true
		if DBM.Options.HardcodedTimer and not badStateDetected then
			self:IgnoreBlizzardAPI()
			self:RegisterShortTermEvents("ENCOUNTER_TIMELINE_EVENT_ADDED", "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED")
			setFallback(self, true)
		else
			setFallback(self)
		end
	end

	function mod:OnCombatEnd()
		self:TLCountReset()
		self:UnregisterShortTermEvents()
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		--Timeline routing will be added after event durations are verified.
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		--Timeline completion handling will be added with the event routing.
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 235317 235578",
		"SPELL_CAST_SUCCESS 235426",
		"UNIT_DIED",
		"UNIT_SPELLCAST_SUCCEEDED boss1 boss2"
	)

	--General
	local warnPhase					= mod:Warning({type = "stagechange", spellId = 0, color = 1, legacyOption = "announce0stagechange"})
	--Karam
	local warnRisingDragon			= mod:Warning({type = "spell", spellId = 235426, color = 2, legacyOption = "announce235426spell"})

	--Karam
	local warnFixate			= mod:Warning({type = "run", spellId = 202081, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn202081run"})
	--Raest
	local warnGrasp				= mod:Warning({type = "interrupt", spellId = 235578, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn235578interrupt"})
	local warnRift				= mod:Warning({type = "switch", spellId = 235446, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn235446switch"})
	local warnRune				= mod:Warning({type = "moveto", spellId = 236460, color = 1, special = true, voiceVersion = 12, voice = "getinyellowrunes", legacyOption = "SpecWarn236460moveto"})

	--Karam
	local timerRisingDragonCD		= mod:NewCDTimer(35, 235426, nil, nil, nil, 2)
	--Raest
	local timerHandCD				= mod:NewNextTimer(28, 235580, nil, nil, nil, 1, 235578, DBM_COMMON_L.DAMAGE_ICON, nil, 1, 4)
	local timerGraspCD				= mod:NewCDTimer(15, 235578, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerRuneCD				= mod:NewCDTimer(35, 236460, nil, nil, nil, 5, nil, nil, nil, 2, 4)

	mod.vb.phase = 1

	function mod:OnCombatStart(delay)
		self.vb.phase = 1
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 235317 then--Dismiss (cast by Raest Magespear for phase 2 and phase 4 start)
			self.vb.phase = self.vb.phase + 1
			if self.vb.phase == 2 then
				warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(2))
			else--4
				warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(4))
				timerHandCD:Stop()
			end
		elseif spellId == 235578 then--Grasp from Beyond
			warnGrasp:Show(args.sourceName)
			warnGrasp:Play("kickcast")
			timerGraspCD:Start(15, args.sourceGUID)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 235426 then
			warnRisingDragon:Show()
		end
	end

	function mod:UNIT_DIED(args)
		if args.destGUID == UnitGUID("player") then--Solo scenario, a player death is a wipe
			DBM:EndCombat(self, true)
		end
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 116409 then--Raest
			DBM:EndCombat(self)
		elseif cid == 118698 then--Hand
			timerGraspCD:Stop(args.destGUID)
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 202081 then--Fixate (Karam Magespear returning in phase 3 and 5)
			warnFixate:Show()
			warnFixate:Play("justrun")
			warnFixate:ScheduleVoice(1.5, "keepmove")
			if self.vb.phase >= 2 then--Should filter fixate done on pull
				self.vb.phase = self.vb.phase + 1
				timerHandCD:Start(9)
				if self.vb.phase == 3 then
					warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(3))
				else--5
					warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(5))
					timerRuneCD:Start(18.2)
					timerRisingDragonCD:Start(25)--Only one time? need more data to be sure
				end
			end
		elseif spellId == 235580 then--Hand from Beyond
			timerHandCD:Start()
		elseif spellId == 236468 then--Rune of Summoning
			warnRune:Show(RUNES)
			warnRune:Play("getinyellowrunes")
			timerRuneCD:Start()
		elseif spellId == 235525 then--Tear Rift (about 3 seconds after Dismiss)
			warnRift:Show()
			warnRift:Play("killmob")
		end
	end

	--[[
	--"<53.75 21:03:46> [CHAT_MSG_MONSTER_EMOTE] |TInterface\\Icons\\spell_shaman_earthquake:20|t%s readies itself to charge!#Jormog the Behemoth###Kylistà##0#0##0#12#nil#0#false#false#false#false", -- [133]
	function mod:CHAT_MSG_MONSTER_EMOTE(msg)
		if msg:find("Interface\\Icons\\spell_shaman_earthquake") then
			specWarnCharge:Show()
			specWarnCharge:Play("chargemove")
		end
	end
	--]]
end
