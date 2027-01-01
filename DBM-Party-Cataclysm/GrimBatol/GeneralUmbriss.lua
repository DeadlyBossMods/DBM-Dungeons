local mod	= DBM:NewMod(131, "DBM-Party-Cataclysm", 3, 71)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
	mod.upgradedMPlus = true
else
	mod.statTypes = "normal,heroic"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39625)
mod:SetEncounterID(1051)
mod:SetHotfixNoticeRev(20240812000000)
--mod:SetMinSyncRevision(20230929000000)
mod:SetZone(670)

mod:RegisterCombat("combat")

if mod:IsRetail() then
	--Retail version of mod
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 448847 448877 447261",
		"UNIT_AURA player"
	)

	--[[
	(ability.id = 448847 or ability.id = 448877 or ability.id = 447261) and type = "begincast"
	or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	local warnCommandingRoar	= mod:Warning({type = "count", spellId = 448847, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn448847count"})
	local warnRockSpike			= mod:Warning({type = "count", spellId = 448877, color = 2, special = true, voiceVersion = 2, voice = "bait", legacyOption = "SpecWarn448877count"})
	local warnSkullsplitter		= mod:Warning({type = "defensive", spellId = 447261, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn447261defensive"})

	local timerCommandingRoarCD		= mod:NewNextCountTimer(25, 448847, nil, nil, nil, 3)
	local timerRockSpikeCD			= mod:NewNextCountTimer(25, 448877, nil, nil, nil, 3)
	local timerSkullsplitterCD		= mod:NewNextCountTimer(25, 447261, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	local yellRockSpike				= mod:NewShortYell(448877)
	local yellRockSpikeFades		= mod:NewShortFadesYell(448877)

	mod.vb.roarCount = 0
	mod.vb.spikeCount = 0
	mod.vb.skullCount = 0

	function mod:OnCombatStart(delay)
		self.vb.roarCount = 0
		self.vb.spikeCount = 0
		self.vb.skullCount = 0
		timerCommandingRoarCD:Start(6, 1)
		timerRockSpikeCD:Start(16, 1)
		timerSkullsplitterCD:Start(24, 1)
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 448847 then
			self.vb.roarCount = self.vb.roarCount + 1
			warnCommandingRoar:Show(self.vb.roarCount)
			warnCommandingRoar:Play("aesoon")
			warnCommandingRoar:ScheduleVoice(3, "breathsoon")
			timerCommandingRoarCD:Start(nil, self.vb.roarCount+1)
		elseif args.spellId == 448877 then
			self.vb.spikeCount = self.vb.spikeCount + 1
			warnRockSpike:Show(self.vb.spikeCount)
			warnRockSpike:Play("bait")
			timerRockSpikeCD:Start(nil, self.vb.spikeCount+1)
		elseif args.spellId == 447261 then
			self.vb.skullCount = self.vb.skullCount + 1
			if self:IsTanking("player", "boss1", nil, true) then
				warnSkullsplitter:Show()
				warnSkullsplitter:Play("defensive")
			end
			timerSkullsplitterCD:Start(nil, self.vb.skullCount+1)
		end
	end

	do
		local warnedRockSpike = false
		function mod:UNIT_AURA(uId)
			local hasRockSpike = DBM:UnitDebuff("player", 448870)
			if hasRockSpike and not warnedRockSpike then
				warnedRockSpike = true
				yellRockSpike:Yell()
				yellRockSpikeFades:Countdown(4)
			elseif not hasRockSpike and warnedRockSpike then
				warnedRockSpike = false
				yellRockSpikeFades:Cancel()
			end
		end
	end
else
	--Classic version of mod
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 74846 74853 74837 90170",
		"SPELL_CAST_START 74634",
		"CHAT_MSG_RAID_BOSS_EMOTE",
		"UNIT_HEALTH boss1",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--TODO, ground siege? 21-31 variation, too much to add timer at this time
	--TODO, review start timer placement for wound
	--Regular Warnings
	local warnBleedingWound		= mod:Warning({type = "target", spellId = 74846, color = 3, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce74846target"})
	local warnMalady			= mod:Warning({type = "target", spellId = 74837, color = 1, legacyOption = "announce74837target"})
	local warnFrenzySoon		= mod:Warning({type = "soon", spellId = 74853, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce74853soon"})
	local warnFrenzy			= mod:Warning({type = "spell", spellId = 74853, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce74853spell"})
	local warnBlitz				= mod:Warning({type = "target", spellId = 74670, color = 2, noFilter = true, legacyOption = "announce74670target"})

	--Special Warnings
	local warnMalice		= mod:Warning({type = "defensive", spellId = 90170, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn90170defensive"})
	local warnGroundSiege	= mod:Warning({type = "dodge", spellId = 74634, color = 2, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn74634dodge"})
	local warnBlitzYou			= mod:Warning({type = "you", spellId = 74670, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn74670you"})
	local yellBlitz				= mod:NewYell(74670)

	local warnSummonSkardyn	= mod:Warning({type = "adds", spellId = 74859, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn74859adds"})--Seems health based, pull,and 50%?

	local timerBleedingWoundCD	= mod:NewCDCountTimer(20.5, 74846, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerBlitz			= mod:NewCDCountTimer(21.8, 74670, nil, nil, nil, 3)
	local timerMalice			= mod:NewBuffActiveTimer(20, 90170, nil, "Tank|Healer", 2, 5)

	mod.vb.warnedFrenzy = false
	mod.vb.blitzCount = 0
	mod.vb.woundCount = 0

	function mod:OnCombatStart(delay)
		self.vb.warnedFrenzy = false
		self.vb.blitzCount = 0
		self.vb.woundCount = 0
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 74846 then
			self.vb.woundCount = self.vb.woundCount + 1
			warnBleedingWound:Show(args.destName)
			timerBleedingWoundCD:Start(nil, self.vb.woundCount+1)--Is this really best place to start this CD? what if a DK can AMS it or something
		elseif spellId == 74853 then
			warnFrenzy:Show()
		elseif spellId == 74837 then
			warnMalady:CombinedShow(0.3, args.destName)
		elseif spellId == 90170 then
			if self:IsTanking("player", "boss1", nil, true) then
				warnMalice:Show()
				warnMalice:Play("defensive")
			end
			timerMalice:Start()
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 74634 then
			warnGroundSiege:Show()
			warnGroundSiege:Play("watchstep")
		end
	end

	function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg, _, _, _, target)
		if msg:find("spell:74670") then
			self.vb.blitzCount = self.vb.blitzCount + 1
			timerBlitz:Start(nil, self.vb.blitzCount+1)
			if not target then return end
			target = DBM:GetUnitFullName(target) or target
			if target == UnitName("player") then
				warnBlitzYou:Show()
				warnBlitzYou:Play("targetyou")
				yellBlitz:Yell()
			else
				warnBlitz:Show(target)
			end
		end
	end

	function mod:UNIT_HEALTH(uId)
		local h = UnitHealth(uId) / UnitHealthMax(uId) * 100
		if h > 33 and h < 38 and not self.vb.warnedFrenzy then
			warnFrenzySoon:Show()
			self.vb.warnedFrenzy = true
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 74859 then
			warnSummonSkardyn:Show()
			warnSummonSkardyn:Play("killmob")
		end
	end
end
