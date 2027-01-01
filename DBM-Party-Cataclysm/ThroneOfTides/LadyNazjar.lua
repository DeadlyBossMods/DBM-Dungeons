local mod	= DBM:NewMod(101, "DBM-Party-Cataclysm", 9, 65)
local L		= mod:GetLocalizedStrings()
local wowToc = DBM:GetTOC()

if (wowToc >= 100200) then
	mod.statTypes = "normal,heroic,challenge,timewalker"
	mod.upgradedMPlus = true
	mod.sendMainBossGUID = true
else
	mod.statTypes = "normal,heroic"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(40586)
mod:SetEncounterID(1045)
mod:SetZone(643)

mod:RegisterCombat("combat")

if (wowToc >= 100200) then
	--Patch 10.2 or later
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 75683 428054 427771 428374 428263 428293 428103",
		"SPELL_AURA_APPLIED 428329",
		"SPELL_AURA_REMOVED 75683",
		"UNIT_DIED"
	)

	--[[
(ability.id = 75683 or ability.id = 428054 or ability.id = 427771 or ability.id = 428374 or ability.id = 428293) and type = "begincast"
 or ability.id = 75683 and type = "removebuff"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (ability.id = 428263 or ability.id = 428103) and type = "begincast"
	--]]
	--TODO, CD of honor guards Trident Flurry for nameplate timers
	--TODO, add auto marking?
	--TODO, longer pulls, boss feels kinda undertuned even on 20s to even see geyers or shock blast get used twice
	--Regular Warnings
	local warnShockBlast								= mod:Warning({type = "target", spellId = 428054, color = 2, noFilter = true, legacyOption = "announce428054target"})
	local warnGeyser									= mod:Warning({type = "spell", spellId = 427771, color = 1, legacyOption = "announce427771spell"})
	local warnFocusedTempest							= mod:Warning({type = "target", spellId = 428374, color = 2, noFilter = true, legacyOption = "announce428374target"})

	--Special Warnings
	local warnShockBlastMoveAway						= mod:Warning({type = "moveaway", spellId = 428054, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn428054moveaway"})
	local yellShockBlast								= mod:NewShortYell(428054)
	local warnFocusedTempestCount						= mod:Warning({type = "count", spellId = 428374, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn428374count"})
	local warnWaterbolt								= mod:Warning({type = "interrupt", spellId = 428263, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn428263interrupt"})
	local warnTridentFlurry							= mod:Warning({type = "dodge", spellId = 428293, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn428293dodge"})
	local warnFrostbolt								= mod:Warning({type = "interrupt", spellId = 428103, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn428103interrupt"})
	local warnIcyVeins								= mod:Warning({type = "dispel", spellId = 428329, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn428329dispel"})
	--local warnGTFO								= mod:Warning({type = "gtfo", spellId = 409058, color = 1, special = true, voiceVersion = 8})

	local timerShockBlastCD								= mod:NewCDTimer(49, 428054, nil, nil, nil, 3)
	local timerGeyserCD									= mod:NewCDTimer(49, 427771, nil, nil, nil, 3)
	local timerFocusedTempestCD							= mod:NewCDTimer(14.5, 428374, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)--14.5-16.9
	--local timerTridentFlurryCD							= mod:NewAITimer(49, 428293, nil, nil, nil, 3)

	--mod:AddSetIconOption("SetIconOnSinSeeker", 335114, true, false, {1, 2, 3})

	mod.vb.tempestCount = 0

	function mod:ShockBlastTarget(targetname, uId)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnShockBlastMoveAway:Show()
			warnShockBlastMoveAway:Play("runout")
			yellShockBlast:Yell()
		else
			warnShockBlast:Show(targetname)
		end
	end

	function mod:OnCombatStart(delay)
		self:SetStage(1)
		self.vb.tempestCount = 0
		timerFocusedTempestCD:Start(7.2-delay)
		timerGeyserCD:Start(16.1-delay)
		timerShockBlastCD:Start(19.7-delay)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 75683 then
			self:SetStage(2)
			timerShockBlastCD:Stop()
			timerGeyserCD:Stop()
			timerFocusedTempestCD:Stop()
		elseif spellId == 428054 then
--			self:BossUnitTargetScanner("boss1", "DisgorgeTarget", 1.1, true)--Allow tank true (use this maybe instead of legacy scanner?
			self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "ShockBlastTarget", 0.1, 5, true)
--			timerShockBlastCD:Start()
		elseif spellId == 427771 then
			warnGeyser:Show()
--			timerGeyserCD:Start()
		elseif spellId == 428374 then
			self.vb.tempestCount = self.vb.tempestCount + 1
			warnFocusedTempestCount:Show(self.vb.tempestCount)
			warnFocusedTempestCount:Play("aesoon")
			timerFocusedTempestCD:Start()
		elseif spellId == 428263 then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnWaterbolt:Show(args.sourceName)
				warnWaterbolt:Play("kickcast")
			end
		elseif spellId == 428103 then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFrostbolt:Show(args.sourceName)
				warnFrostbolt:Play("kickcast")
			end
		elseif spellId == 428293 then
			warnTridentFlurry:Show()
			warnTridentFlurry:Play("shockwave")
			--timerTridentFlurryCD:Start(nil, args.sourceGUID)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 428329 and not args:IsDestTypePlayer() and self:AntiSpam(3, 1) then
			warnIcyVeins:Show(args.destName)
			warnIcyVeins:Play("helpdispel")
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 75683 then
			self:SetStage(1)
			timerFocusedTempestCD:Start(2.4)
			timerShockBlastCD:Start(24.2)
			timerGeyserCD:Start(27.9)
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 40633 then--Honor Guard
			--timerTridentFlurryCD:Stop(args.destGUID)
		end
	end
else
	--10.1.7 on retail, and Cataclysm classic if it happens (if it doesn't happen old version of mod will be retired)
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 80564",
		"SPELL_AURA_REMOVED 75690 80564",
		"SPELL_CAST_START 75863 76008",
		"SPELL_CAST_SUCCESS 75700 75722",
		"UNIT_HEALTH boss1"
	)

	--Regular Warnings
	local warnWaterspout		= mod:Warning({type = "spell", spellId = 75863, color = 2, legacyOption = "announce75863spell"})
	local warnWaterspoutSoon	= mod:Warning({type = "soon", spellId = 75863, color = 1, legacyOption = "announce75863soon"})
	local warnGeyser			= mod:Warning({type = "spell", spellId = 75722, color = 2, legacyOption = "announce75722spell"})
	local warnFungalSpores		= mod:Warning({type = "target", spellId = 80564, color = 2, optionDefault = "RemoveDisease", optionVersion = 2, noFilter = true, legacyOption = "announce80564target2"})

	--Special Warnings
	local warnShockBlast		= mod:Warning({type = "interrupt", spellId = 76008, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn76008interrupt"})

	local timerWaterspout		= mod:NewBuffActiveTimer(60, 75863, nil, nil, nil, 6)
	local timerShockBlastCD		= mod:NewCDTimer(13, 76008, nil, "HasInterrupt", 2, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerGeyser			= mod:NewCastTimer(5, 75722, nil, nil, nil, 3)
	local timerFungalSpores		= mod:NewBuffFadesTimer(15, 80564, nil, "RemoveDisease", 2, 5, nil, DBM_COMMON_L.DISEASE_ICON)

	local sporeTargets = {}
	mod.vb.sporeCount = 0
	local preWarnedWaterspout = false

	function mod:OnCombatStart()
		table.wipe(sporeTargets)
		self.vb.sporeCount = 0
		preWarnedWaterspout = false
	end

	local function showSporeWarning()
		warnFungalSpores:Show(table.concat(sporeTargets, "<, >"))
		table.wipe(sporeTargets)
		timerFungalSpores:Start()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 80564 then
			self.vb.sporeCount = self.vb.sporeCount + 1
			sporeTargets[#sporeTargets + 1] = args.destName
			self:Unschedule(showSporeWarning)
			self:Schedule(0.3, showSporeWarning)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args.spellId == 75690 then
			timerWaterspout:Cancel()
			timerShockBlastCD:Start(13)
		elseif args.spellId == 80564 then
			self.vb.sporeCount = self.vb.sporeCount - 1
			if self.vb.sporeCount == 0 then
				timerFungalSpores:Cancel()
			end
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 75863 then
			warnWaterspout:Show()
			timerWaterspout:Start()
			timerShockBlastCD:Cancel()
		elseif args.spellId == 76008 then
			if self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
				warnShockBlast:Show(args.sourceName)
				warnShockBlast:Play("kickcast")
			end
			timerShockBlastCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpellID(75700, 75722) then
			warnGeyser:Show()
			timerGeyser:Start()
		end
	end

	function mod:UNIT_HEALTH(uId)
		local h = UnitHealth(uId) / UnitHealthMax(uId) * 100
		if (h > 80) or (h > 45 and h < 60) then
			preWarnedWaterspout = false
		elseif (h < 75 and h > 72 or h < 41 and h > 38) and not preWarnedWaterspout then
			preWarnedWaterspout = true
			warnWaterspoutSoon:Show()
		end
	end
end
