local mod	= DBM:NewMod("CataEvent", "DBM-WorldEvents", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52409, 41376, 43324)
mod:SetEncounterID(2320)
mod:SetBossHPInfoToHighest()
--mod:SetModelSound("Sound\\Creature\\RAGNAROS\\VO_FL_RAGNAROS_AGGRO.ogg", "Sound\\Creature\\RAGNAROS\\VO_FL_RAGNAROS_KILL_03.ogg")
--Long: blah blah blah (didn't feel like transcribing it)
--Short: This is my realm

mod:RegisterCombat("combat")
mod:SetWipeTime(60)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 98710 98951 98952 98953 99172 99235 99236 80734 81713 81628",
	"SPELL_CAST_SUCCESS 100460 99268",
	"SPELL_AURA_APPLIED 99399 82518",
	"SPELL_AURA_APPLIED_DOSE 99399 82518",
	"UNIT_AURA player",
	"UNIT_SPELLCAST_SUCCEEDED boss1",
	"UNIT_DIED",
	"INSTANCE_ENCOUNTER_ENGAGE_UNIT",
	"ZONE_CHANGED_NEW_AREA"
)

--Chogal
local warnFury					= mod:Warning({type = "stack", spellId = 82524, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce82524stack"})
--Ragnaros
local warnBurningWound			= mod:Warning({type = "stack", spellId = 99399, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce99399stack"})
local warnSulfurasSmash			= mod:Warning({type = "spell", spellId = 98710, color = 3, legacyOption = "announce98710spell"})--Phase 1-3 ability.
local warnSonsLeft				= mod:Warning({type = "addsleft", spellId = -2637, color = 1, icon = 99014, legacyOption = "announce-2637addsleft"})
local warnBlazingHeat			= mod:Warning({type = "target", spellId = 100460, color = 3, legacyOption = "announce100460target"})
local warnSplittingBlow			= mod:Warning({type = "text", text = "warnSplittingBlow", color = 2, icon = 98951})
local warnEngulfingFlame		= mod:Warning({type = "text", text = "warnEngulfingFlame", color = 3, icon = 99171})
local warnLivingMeteor			= mod:Warning({type = "target", spellId = 99268, color = 3, noFilter = true, legacyOption = "announce99268target"})--Phase 3 only ability

--Chogal
local warnFuryStack				= mod:Warning({type = "stackyou", spellId = 82524, color = 1, special = true, stacks = 2, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn82524stack"})
local warnFuryTaunt			= mod:Warning({type = "taunt", spellId = 82524, color = 1, special = true, voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn82524taunt"})
local warnAdherent			= mod:Warning({type = "switch", spellId = 81628, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn81628switch"})
local warnDepravity			= mod:Warning({type = "interrupt", spellId = 81713, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn81713interrupt"})
local warnSickness			= mod:Warning({type = "moveaway", spellId = 82235, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn82235moveaway"})
local yellSickness				= mod:NewYell(82235, nil, false)
--Nef
local warnBlastsNova		= mod:Warning({type = "interrupt", spellId = 80734, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn80734interrupt"})
--Ragnaros
local warnBurningWoundStack		= mod:Warning({type = "stackyou", spellId = 99399, color = 1, special = true, stacks = 4, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn99399stack"})
local warnBurningWoundTaunt	= mod:Warning({type = "taunt", spellId = 99399, color = 1, special = true, voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn99399taunt"})
local warnSplittingBlowSpell		= mod:Warning({type = "spell", spellId = 98951, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn98951spell"})
local warnBlazingHeatYou		= mod:Warning({type = "you", spellId = 100460, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn100460you"})--Debuff on you
local yellBlazingHeat			= mod:NewYell(100460)
local warnMoltenSeed		= mod:Warning({type = "run", spellId = 98495, color = 3, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn98495run2"})
local warnEngulfing			= mod:Warning({type = "dodge", spellId = 99171, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn99171dodge"})
local warnMeteor			= mod:Warning({type = "dodge", spellId = 99268, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn99268dodge"})--Spawning on you
local yellMeteor				= mod:NewYell(99268)
local warnFixate			= mod:Warning({type = "run", spellId = 99849, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn99849run"})--Chasing you after it spawned
local yellFixate				= mod:NewYell(99849)

local timerMoltenSeedCD			= mod:NewCDTimer(60, 98495, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON, nil, 1, 5)--60-63
local timerFlamesCD				= mod:NewNextTimer(40, 99171, nil, nil, nil, 3, nil, nil, nil, 2, 4)
local timerLivingMeteorCD		= mod:NewNextTimer(45, 99268, nil, nil, nil, 1, nil, nil, nil, 3, 4)

mod:AddInfoFrameOption(99849, true)
mod:GroupSpells(99268, 99849)--Living Meteor with Fixate

local meteorWarned = false
local meteorTarget = DBM:GetSpellName(99849)
local seenAdds = {}
mod.vb.seedsActive = false
mod.vb.meteorSpawned = 0
mod.vb.sonsLeft = 0
mod.vb.postSons = false
mod.vb.phase = 0

function mod:LivingMeteorTarget(targetname)
	if targetname == UnitName("player") then
		warnMeteor:Show()
		warnMeteor:Play("targetyou")
		yellMeteor:Yell()
	else
		warnLivingMeteor:Show(targetname)
	end
end

function mod:OnCombatStart()
	table.wipe(seenAdds)
	self.vb.seedsActive = false
	self.vb.meteorSpawned = 0
	self.vb.sonsLeft = 0
	self.vb.postSons = false
	self.vb.phase = 0
	self.vb.bossLeft = 4--Because we change it to 3 right away
	self.numBoss = 3
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 98710 then
		warnSulfurasSmash:Show()
	elseif args:IsSpellID(98951, 98952, 98953) then--This has 3 spellids, 1 for each possible location for hammer.
		self.vb.sonsLeft = 8
		timerMoltenSeedCD:Stop()
		timerFlamesCD:Stop()
		warnSplittingBlowSpell:Show()
		warnSplittingBlowSpell:Play("phasechange")
		if spellId == 98951 then--West
			warnSplittingBlow:Show(args.spellName, DBM_COMMON_L.WEST)
		elseif spellId == 98952 then--Middle
			warnSplittingBlow:Show(args.spellName, DBM_COMMON_L.MIDDLE)
		elseif spellId == 98953 then--East
			warnSplittingBlow:Show(args.spellName, DBM_COMMON_L.EAST)
		end
	elseif args:IsSpellID(99172, 99235, 99236) then--Another scripted spell with a ton of spellids based on location of room.
		--North: 99172
		--Middle: 99235
		--South: 99236
		if self.vb.postSons then
			timerFlamesCD:Start(30)--30 second CD in phase 3 (phase 2 with how this event is scripted)
		else
			timerFlamesCD:Start()--40 second CD in phase 2 (phase 1 with how this event is scripted)
		end
		if spellId == 99172 then--North
			warnEngulfingFlame:Show(args.spellName, DBM_COMMON_L.NORTH)
			warnEngulfing:Show()
			warnEngulfing:Play("watchstep")
		elseif spellId == 99235 then--Middle
			warnEngulfingFlame:Show(args.spellName, DBM_COMMON_L.MIDDLE)
		elseif spellId == 99236 then--South
			warnEngulfingFlame:Show(args.spellName, DBM_COMMON_L.SOUTH)
		end
	elseif spellId == 80734 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBlastsNova:Show(args.sourceName)
		warnBlastsNova:Play("kickcast")
	elseif spellId == 81713 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDepravity:Show(args.sourceName)
		warnDepravity:Play("kickcast")
	elseif spellId == 81628 then
		warnAdherent:Show()
		warnAdherent:Play("killmob")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 100460 then	-- Blazing heat
		if args:IsPlayer() then
			warnBlazingHeatYou:Show()
			warnBlazingHeatYou:Play("targetyou")
			yellBlazingHeat:Yell()
		else
			warnBlazingHeat:Show(args.destName)
		end
	elseif spellId == 99268 then
		self.vb.meteorSpawned = self.vb.meteorSpawned + 1
		if self.vb.meteorSpawned == 1 or self.vb.meteorSpawned % 2 == 0 then--Spam filter, announce at 1, 2, 4, 6, 8, 10 etc. The way that they spawn
			self:BossTargetScanner(args.sourceGUID, "LivingMeteorTarget", 0.025, 12)
			timerLivingMeteorCD:Start(45)
		end
		if self.Options.InfoFrame and self.vb.meteorSpawned == 1 then--Show meteor frame and clear any health or aggro frame because nothing is more important then meteors.
			DBM.InfoFrame:SetHeader(meteorTarget)
			DBM.InfoFrame:Show(6, "playerbaddebuff", meteorTarget)--If you get more then 6 chances are you're screwed unless it's normal mode and he's at like 11%. Really anything more then 4 is chaos and wipe waiting to happen.
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 99399 then
		local amount = args.amount or 1
		if amount >= 4 then
			if args:IsPlayer() then
				warnBurningWoundStack:Show(amount)
				warnBurningWoundStack:Play("stackhigh")
			else
				if not UnitIsDeadOrGhost("player") and not DBM:UnitDebuff("player", spellId) then
					warnBurningWoundTaunt:Show(args.destName)
					warnBurningWoundTaunt:Play("tauntboss")
				else
					warnBurningWound:Show(args.destName, amount)
				end
			end
		else
			warnBurningWound:Show(args.destName, amount)
		end
	elseif args.spellId == 82518 then
		local uId = DBM:GetRaidUnitId(args.destName, true)
		if self:IsTanking(uId) then
			local amount = args.amount or 1
			if amount >= 2 then
				if args:IsPlayer() then
					warnFuryStack:Show(amount)
					warnFuryStack:Play("stackhigh")
				else
					if not UnitIsDeadOrGhost("player") and not DBM:UnitDebuff("player", spellId) then--Can't taunt less you've dropped yours off, period.
						warnFuryTaunt:Show(args.destName)
						warnFuryTaunt:Play("tauntboss")
					else
						warnFury:Show(args.destName, amount)
					end
				end
			else
				warnFury:Show(args.destName, amount)
			end
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:UNIT_AURA()
	if DBM:UnitDebuff("player", meteorTarget) and not meteorWarned then--Warn you that you have a meteor
		warnFixate:Show()
		warnFixate:Play("justrun")
		yellFixate:Yell()
		meteorWarned = true
	elseif not DBM:UnitDebuff("player", meteorTarget) and meteorWarned then--reset warned status if you don't have debuff
		meteorWarned = false
	elseif DBM:UnitDebuff("player", 82235) and self:AntiSpam(7, 2) then
		warnSickness:Show()
		warnSickness:Play("scatter")
		yellSickness:Yell()
	end
end

local function clearSeedsActive(self)
	self.vb.seedsActive = false
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	if spellId == 98333 then -- The true molten seeds cast.
		self.vb.seedsActive = true
		warnMoltenSeed:Show()
		warnMoltenSeed:Play("justrun")
		timerMoltenSeedCD:Start()
		self:Schedule(17.5, clearSeedsActive, self)--Clear active/warned seeds after they have all blown up.
	elseif spellId == 98860 then--Base Visual
		self.vb.postSons = true
		timerLivingMeteorCD:Start(9)
		timerFlamesCD:Start(30)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 53140 then--Son of Flame
		self.vb.sonsLeft = self.vb.sonsLeft - 1
		if self.vb.sonsLeft < 3 then
			warnSonsLeft:Show(self.vb.sonsLeft)
		end
	elseif cid == 53500 then--Meteors
		self.vb.meteorSpawned = self.vb.meteorSpawned - 1
		if self.vb.meteorSpawned == 0 and self.Options.InfoFrame then--Meteors all gone, hide info frame
			DBM.InfoFrame:Hide()
		end
	end
end

function mod:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
	for i = 1, 5 do
		local unitID = "boss"..i
		local GUID = UnitGUID(unitID)
		if GUID and not seenAdds[GUID] then
			seenAdds[GUID] = true
			local cid = self:GetCIDFromGUID(GUID)
			if cid == 52409 then--Ragnaros
				self.vb.phase = self.vb.phase + 1
				self.vb.bossLeft = self.vb.bossLeft - 1
				--Seems to activate timers as if P2 just started
				timerMoltenSeedCD:Start(21.5)
				timerFlamesCD:Start(40)
			elseif cid == 41376 then--Nefarian
				self.vb.phase = self.vb.phase + 1
				self.vb.bossLeft = self.vb.bossLeft - 1
			elseif cid == 43324 then--Chogal
				self.vb.phase = self.vb.phase + 1
				self.vb.bossLeft = self.vb.bossLeft - 1
			end
		end
	end
end

function mod:ZONE_CHANGED_NEW_AREA()
	--Cleanup timers and scheduled events
	timerMoltenSeedCD:Stop()
	timerFlamesCD:Stop()
	timerLivingMeteorCD:Stop()
end
