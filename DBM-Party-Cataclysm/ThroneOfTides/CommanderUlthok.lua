local mod	= DBM:NewMod(102, "DBM-Party-Cataclysm", 9, 65)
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
mod:SetCreatureID(40765)
mod:SetEncounterID(1044)
mod:SetZone(643)

mod:RegisterCombat("combat")

if (wowToc >= 100200) then
	--Patch 10.2 or later
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 427672 427456 427668 427670",
		"SPELL_AURA_APPLIED 427559"
	)

	--[[
(ability.id = 427672 or ability.id = 427456 or ability.id = 427668 or ability.id = 427670) and type = "begincast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
	--]]
	--TODO, more timer data needed (longer pulls)
	--Regular Warnings
	local warnAwakenOoze								= mod:Warning({type = "count", spellId = 427456, color = 2, legacyOption = "announce427456count"})

	--Special Warnings
	local warnBubblingFissure						= mod:Warning({type = "dodge", spellId = 427672, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn427672dodge"})
	local warnFesteringShockwave					= mod:Warning({type = "count", spellId = 427668, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn427668count"})
	local warnCrushingClaw							= mod:Warning({type = "defensive", spellId = 427670, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn427670defensive"})
	local warnGTFO									= mod:Warning({type = "gtfo", spellId = 427559, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn427559gtfo"})

	local timerBubblingFissureCD						= mod:NewCDTimer(32.3, 427672, nil, nil, nil, 3)--32-34
	local timerAwakenOozeCD								= mod:NewCDCountTimer(48.5, 427456, nil, nil, nil, 1)
	local timerFesteringShockwaveCD						= mod:NewCDCountTimer(32.7, 427668, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
	local timerCrushingClawCD							= mod:NewCDCountTimer(26.7, 427670, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	mod.vb.oozeCount = 0
	mod.vb.festeringCount = 0
	mod.vb.clawCount = 0
	--Delays usually caused by a 6 second lockout from Festering shockwave on just the tank ability
	--likely a protection to keep healer from having to heal shockwave and tank at same time
	--With more data, i'll be able to scrap table and just dynamically apply timer updates automatically, but I want to confirm theory first
	local clawTimers = {8.2, 26.7, 27.9, 32.7}

	function mod:OnCombatStart(delay)
		self.vb.oozeCount = 0
		self.vb.festeringCount = 0
		self.vb.clawCount = 0
		timerCrushingClawCD:Start(8.2-delay, 1)
		timerBubblingFissureCD:Start(15.5-delay)
		timerFesteringShockwaveCD:Start(25.2-delay, 1)
		timerAwakenOozeCD:Start(30.1-delay, 1)
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 427672 then
			warnBubblingFissure:Show()
			warnBubblingFissure:Play("watchstep")
			timerBubblingFissureCD:Start()
		elseif spellId == 427456 then
			self.vb.oozeCount = self.vb.oozeCount + 1
			warnAwakenOoze:Show(self.vb.oozeCount)
			timerAwakenOozeCD:Start(nil, self.vb.oozeCount+1)
		elseif spellId == 427668 then
			self.vb.festeringCount = self.vb.festeringCount + 1
			warnFesteringShockwave:Show(self.vb.festeringCount)
			warnFesteringShockwave:Play("carefly")
			timerFesteringShockwaveCD:Start(nil, self.vb.festeringCount+1)
		elseif spellId == 427670 then
			self.vb.clawCount = self.vb.clawCount + 1
			if self:IsTanking("player", "boss1", nil, true) then
				warnCrushingClaw:Show()
				warnCrushingClaw:Play("defensive")
			end
			local timer = clawTimers[self.vb.clawCount+1] or 26.7
			timerCrushingClawCD:Start(timer, self.vb.clawCount+1)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 427559 and args:IsPlayer() and self:AntiSpam(3, 1) then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		end
	end
else
	--10.1.7 on retail, and Cataclysm classic if it happens (if it doesn't happen old version of mod will be retired)
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 76094 76100 76026",
		"SPELL_CAST_START 76047 76100"
	)

	--TODO, GTFO for void zones
	--Regular Warnings
	local warnDarkFissure		= mod:Warning({type = "spell", spellId = 76047, color = 3, legacyOption = "announce76047spell"})
	local warnSqueeze			= mod:Warning({type = "target", spellId = 76026, color = 2, noFilter = true, legacyOption = "announce76026target"})
	local warnEnrage			= mod:Warning({type = "spell", spellId = 76100, color = 1, optionDefault = "Tank", legacyOption = "announce76100spell"})

	--Special Warnings
	local warnCurse			= mod:Warning({type = "dispel", spellId = 76094, color = 1, special = true, optionDefault = "RemoveCurse", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn76094dispel2"})
	local warnFissure		= mod:Warning({type = "dodge", spellId = 76047, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn76047dodge"})

	local timerDarkFissureCD	= mod:NewCDTimer(18.4, 76047, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerSqueeze			= mod:NewTargetTimer(6, 76026, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerSqueezeCD		= mod:NewCDTimer(29, 76026, nil, nil, nil, 3)
	local timerEnrage			= mod:NewBuffActiveTimer(10, 76100, nil, "Tank|Healer", 2, 5)

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 76094 and self:CheckDispelFilter("curse") then
			warnCurse:Show(args.destName)
			warnCurse:Play("helpdispel")
		elseif args.spellId == 76100 then
			timerEnrage:Start()
		elseif args.spellId == 76026 then
			warnSqueeze:Show(args.destName)
			timerSqueeze:Start(args.destName)
			timerSqueezeCD:Start()
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 76047 then
			if (warnFissure.option and self.Options[warnFissure.option]) then
				warnFissure:Show()
				warnFissure:Play("shockwave")
			else
				warnDarkFissure:Show()
			end
			timerDarkFissureCD:Start()
		elseif args.spellId == 76100 then
			warnEnrage:Show()
		end
	end
end
