local mod	= DBM:NewMod("ArtifactHealer", "DBM-Challenges", 3)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(118488)--Lord Erdris Thorn
mod:SetEncounterID(3598)--Iffy, this id could belong to queen if designers forgot she aleady had one
mod.soloChallenge = true

mod:RegisterCombat("combat")
mod:SetWipeTime(600)--This mod lets you leave combat for as long as you want, so basically have to hard disable auto wipe detection
mod:SetReCombatTime(20, 5)--Basically killing of recombat restriction. mage tower lets you spam retry, we want the mod to let you
mod:SetZone(1220, 1710)--doesn't need fully disabled zone detection, can only be queued from broken shore

if DBM:IsRestricted() then
	--NOTE: boss mod api only supports 2 spells, the rest were not added so they can't be supported here either
	--TODO, FelStomp alert?.
	local warnIgniteSoul		= mod:Warning({type = "you", spellId = 237188, color = 3, special = true, voiceVersion = 17, voice = "debuffyou", legacyOption = "SpecWarn237188you"})

	local timerIgniteSoulCD			= mod:NewCDCountTimer(30, 237188, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerFelStompCD			= mod:NewCDCountTimer(30, 237190, nil, nil, nil, 3)

	local badStateDetected = false
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			warnIgniteSoul:SetAlert(940, "targetyou", 2)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		timerIgniteSoulCD:SetTimeline(940, onlyColor)
		timerFelStompCD:SetTimeline(941, onlyColor)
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
	mod:RegisterEvents(
		"ZONE_CHANGED_NEW_AREA",
		"LOADING_SCREEN_DISABLED"
	)

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 235823",
		"SPELL_AURA_APPLIED 235984 237188",
		"SPELL_AURA_APPLIED_DOSE 235833",
		"UNIT_DIED"
	)
	--Notes:
	--TODO, all. mapids, mob iDs, win event to stop timers (currently only death event stops them)
	--TODO, stage 2 detection
	--TODO< probably won't need both LSD and ZCNA, just gotta fix core before testing which one is ideal
	--Healer
	-- Need ignite soul equiv name/ID.
	-- Need fear name/Id

	--Regular Warnings
	local warnArcaneBlitz		= mod:Warning({type = "stack", spellId = 235833, color = 1, legacyOption = "announce235833stack"})

	--Special Warnings
	local warnManaSting		= mod:Warning({type = "moveto", spellId = 235984, color = 1, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn235984moveto"})
	local warnArcaneBlitzStack	= mod:Warning({type = "stackyou", spellId = 235833, color = 1, special = true, stacks = 4, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn235833stack"})--Fine tune the numbers
	local warnIgniteSoul	= mod:Warning({type = "you", spellId = 237188, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn237188you"})
	local warnKnifeDance	= mod:Warning({type = "interrupt", spellId = 235823, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn235823interrupt"})

	--local timerEarthquakeCD	= mod:NewNextTimer(60, 237950, nil, nil, nil, 2)
	local timerIgniteSoulCD		= mod:NewAITimer(18, 237188, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON, nil, 3, 4)

	function mod:OnCombatStart(delay)
		self:SetStage(1)
	end

	--Fix for not starting combat on initial mod load
	--local currentZoneID = select(8, GetInstanceInfo())
	--if currentZoneID == 1710 then
	--	DBM:Schedule(1, DBM.StartCombat, DBM, mod, 0, "Hack")
	--end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 235833 then
			local amount = args.amount or 1
			if amount % 2 == 0 then
				if amount >= 4 then
					warnArcaneBlitzStack:Show(amount)
					warnArcaneBlitzStack:Play("stackhigh")
				else
					warnArcaneBlitz:Show(args.destName, amount)
				end
			end
		elseif spellId == 235984 and args:IsPlayer() then
			warnManaSting:Show(DBM_COMMON_L.ALLY)
			warnManaSting:Play("findshelter")
		elseif spellId == 237188 then
			warnIgniteSoul:Show()
			warnIgniteSoul:Play("targetyou")
			timerIgniteSoulCD:Start()
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_CAST_START(args)
		if args.spellId == 235823 then
			warnKnifeDance:Show(args.sourceName)
			warnKnifeDance:Play("kickcast")
		end
	end

	do
		local friendlyNPCS = {
			[118447] = true,--Commander Jarod Shadowsong
			[118448] = true,--Granny Marl
			[118451] = true--Callie Carrington
		}

		function mod:UNIT_DIED(args)
			local cid = self:GetCIDFromGUID(args.destGUID)
			if friendlyNPCS[cid] then
				DBM:EndCombat(self, true)
			end
		end
	end

	do
		local function delayedZoneCheck(self)
			if DBM:GetCurrentArea() == 1710 then
				DBM:StartCombat(self, 0, "Hack")
			elseif DBM:GetCurrentArea() ~= 1710 then
				DBM:EndCombat(self, true)
			end
		end
		function mod:LOADING_SCREEN_DISABLED()
			self:Unschedule(delayedZoneCheck)
			self:Schedule(1, delayedZoneCheck, self)
			self:Schedule(3, delayedZoneCheck, self)
		end
		mod.OnInitialize = mod.LOADING_SCREEN_DISABLED
		mod.ZONE_CHANGED_NEW_AREA	= mod.LOADING_SCREEN_DISABLED
	end
end
