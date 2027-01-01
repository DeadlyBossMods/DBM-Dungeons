if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("FreeholdTrash", "DBM-Party-BfA", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(1754)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 257732 257397 257899 257736 258777 257784 257756 274860 257426 274383 258199 272402 257870 274400 257436 258672 258181 274507 257908",
	"SPELL_CAST_SUCCESS 257747 258777 257272 257908",
	"SPELL_AURA_APPLIED 257274 257476 258323 257739 257908 257397 257775 274507",
	"SPELL_AURA_APPLIED_DOSE 274555",
	"UNIT_DIED",
	"UNIT_SPELLCAST_START_UNFILTERED",
	"ENCOUNTER_START"
)

--TODO, poision Strikes dispel/stack warning?
--TODO, Reverify dash target scan on 10.1, before re-enabling it
--TODO, alert for https://www.wowhead.com/spell=272413/dragging-harpoon ?
--TODO, Healing Balm CD? can't find any logs it was cast twice by single mob
--[[
(ability.id = 257732 or ability.id = 257397 or ability.id = 257899 or ability.id = 257736 or ability.id = 258777 or ability.id = 257784 or ability.id = 257756 or ability.id = 274860 or ability.id = 257426 or ability.id = 274383 or ability.id = 258199 or ability.id = 272402 or ability.id = 257870 or ability.id = 274400 or ability.id = 257436 or ability.id = 258672 or ability.id = 258181 or ability.id = 274507 or ability.id = 257908) and type = "begincast"
 or (ability.id = 257747 or ability.id = 258777 or ability.id = 257272 or ability.id = 274400) and type = "cast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--local warnDuelistDash					= mod:Warning({type = "target", spellId = 274400, color = 3, noFilter = true, legacyOption = "announce274400target"})
--local warnRatTrap						= mod:Warning({type = "cast", spellId = 274383, color = 1, legacyOption = "announce274383cast"})
local warnPoisoningStrike				= mod:Warning({type = "cast", spellId = 257436, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce257436cast"})
local warnHealingBalm					= mod:Warning({type = "cast", spellId = 257397, color = 2, legacyOption = "announce257397cast"})
local warnShatteringBellow				= mod:Warning({type = "cast", spellId = 257732, color = 3, legacyOption = "announce257732cast"})
local warnPainfulMotivation				= mod:Warning({type = "cast", spellId = 257899, color = 3, legacyOption = "announce257899cast"})
local warnThunderingSquall				= mod:Warning({type = "cast", spellId = 257736, color = 2, legacyOption = "announce257736cast"})
local warnSlipperySuds					= mod:Warning({type = "cast", spellId = 274507, color = 2, legacyOption = "announce274507cast"})
local warnFrostBlast					= mod:Warning({type = "cast", spellId = 257784, color = 2, legacyOption = "announce257784cast"})
local warnRicochetingThrow				= mod:Warning({type = "target", spellId = 272402, color = 1, legacyOption = "announce272402target"})
local warnSabrousBite					= mod:Warning({type = "stack", spellId = 274555, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce274555stack"})

local yellRicochetingThrow				= mod:NewYell(272402)
local yellDuelistDash					= mod:NewYell(274400)
local warnOiledBladeSelf			= mod:Warning({type = "defensive", spellId = 257908, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn257908defensive"})
local warnVileBombardment			= mod:Warning({type = "dodge", spellId = 257272, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn257272dodge"})
local warnBrutalBackhand			= mod:Warning({type = "dodge", spellId = 257426, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn257426dodge"})
local warnAzeriteGrenade			= mod:Warning({type = "dodge", spellId = 258672, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn258672dodge"})
local warnDuelistDashDodge				= mod:Warning({type = "dodge", spellId = 274400, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn274400dodge"})
local warnSeaSpout					= mod:Warning({type = "dodge", spellId = 258777, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn258777dodge"})
local warnRatTrapDodge					= mod:Warning({type = "dodge", spellId = 274383, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn274383dodge"})
local warnBoulderThrow				= mod:Warning({type = "dodge", spellId = 258181, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn258181dodge"})
local warnBladeBarrage				= mod:Warning({type = "dodge", spellId = 257870, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn257870dodge"})
local warnShatteringToss			= mod:Warning({type = "spell", spellId = 274860, color = 1, special = true, optionDefault = "Tank", voiceVersion = 12, voice = "tosscoming", legacyOption = "SpecWarn274860spell"})
local warnGoinBan					= mod:Warning({type = "run", spellId = 257756, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn257756run"})
local warnGroundShatter				= mod:Warning({type = "run", spellId = 258199, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn258199run"})
local warnBlindRagePlayer			= mod:Warning({type = "run", spellId = 257739, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn257739run"})
local warnSlipperySudsYou			= mod:Warning({type = "you", spellId = 274507, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn274507you"})
local warnHealingBalmInterrupt				= mod:Warning({type = "interrupt", spellId = 257397, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn257397interrupt"})
local warnPainfulMotivationInterrupt			= mod:Warning({type = "interrupt", spellId = 257899, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn257899interrupt"})
local warnThunderingSquallInterrupt			= mod:Warning({type = "interrupt", spellId = 257736, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn257736interrupt"})
--local warnSeaSpoutKick				= mod:Warning({type = "interrupt", spellId = 258777, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn258777interrupt"})
local warnFrostBlastInterrupt				= mod:Warning({type = "interrupt", spellId = 257784, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn257784interrupt"})--Might prune or disable by default if it conflicts with higher priority interrupts in area
local warnSlipperySudsInterrupt				= mod:Warning({type = "interrupt", spellId = 274507, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn274507interrupt"})
local warnBestialWrath				= mod:Warning({type = "dispel", spellId = 257476, color = 1, special = true, optionDefault = "RemoveEnrage", optionVersion = 2, voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn257476dispel2"})
local warnBlindRage					= mod:Warning({type = "dispel", spellId = 257739, color = 1, special = true, optionDefault = "RemoveEnrage", optionVersion = 2, voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn257739dispel2"})
local warnInfectedWound				= mod:Warning({type = "dispel", spellId = 258323, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn258323dispel"})
local warnPlagueStep				= mod:Warning({type = "dispel", spellId = 257775, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn257775dispel"})
local warnOiledBlade				= mod:Warning({type = "dispel", spellId = 257908, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn257908dispel2"})
local warnHealingBalmDispel			= mod:Warning({type = "dispel", spellId = 257397, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn257397dispel"})
local warnGTFO						= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn257274gtfo"})

local timerVileBombardmentCD			= mod:NewCDTimer(16, 257272, nil, nil, nil, 3)--Non nameplate on purpose, needs actual timer since bird way in sky
local timerShatteringBellowCD			= mod:NewCDNPTimer(27.8, 257732, nil, nil, nil, 2)
local timerBrutalBackhandCD				= mod:NewCDNPTimer(18.2, 257426, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerSeaSpoutCD					= mod:NewCDNPTimer(17, 258777, nil, nil, nil, 3)
local timerRatTrapsCD					= mod:NewCDNPTimer(20.6, 274383, nil, nil, nil, 3)
local timerRicochetingThrowCD			= mod:NewCDNPTimer(8.1, 272402, nil, nil, nil, 3)
local timerEarthShakerCD				= mod:NewCDNPTimer(8.4, 257747, nil, nil, nil, 3)--Instance cast, not really worth announcing every 8 sec, but def worth having a timer for
local timerGoinBanCD					= mod:NewCDNPTimer(17, 257756, nil, nil, nil, 3)
local timerSlipperySudsCD				= mod:NewCDNPTimer(20.6, 274507, nil, nil, nil, 3)
local timerGroundShatterCD				= mod:NewCDNPTimer(19.3, 258199, nil, nil, nil, 3)
local timerBoulderThrowCD				= mod:NewCDNPTimer(19.3, 258181, nil, nil, nil, 3)
local timerPainfulMotivationCD			= mod:NewCDNPTimer(18.1, 257899, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBladeBarrageCD				= mod:NewCDNPTimer(18.2, 257870, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerThunderingSquallCD			= mod:NewCDNPTimer(27.8, 257736, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerOiledBladeCD					= mod:NewCDNPTimer(12.4, 257908, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerFrostBlastCD					= mod:NewCDNPTimer(31.5, 257784, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 extremely unique but unthrottled (except with itself)

function mod:RicochetingTarget(targetname)
	if not targetname then return end
	if self:AntiSpam(3, targetname) then
		warnRicochetingThrow:CombinedShow(0.5, targetname)
		if targetname == UnitName("player") then
			yellRicochetingThrow:Yell()
		end
	end
end

function mod:DashTarget(targetname)
	if not targetname then return end
--	warnDuelistDash:Show(targetname)
	if targetname == UnitName("player") then
		yellDuelistDash:Yell()
	end
end

function mod:SPELL_CAST_START(args)
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 257397 then
		if (warnHealingBalmInterrupt.option and self.Options[warnHealingBalmInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHealingBalmInterrupt:Show(args.sourceName)
			warnHealingBalmInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnHealingBalm:Show()
		end
	elseif spellId == 257899 then
		timerPainfulMotivationCD:Start(nil, args.sourceGUID)
		if (warnPainfulMotivationInterrupt.option and self.Options[warnPainfulMotivationInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnPainfulMotivationInterrupt:Show(args.sourceName)
			warnPainfulMotivationInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnPainfulMotivation:Show()
		end
	elseif spellId == 257736 then
		timerThunderingSquallCD:Start(nil, args.sourceGUID)
		if (warnThunderingSquallInterrupt.option and self.Options[warnThunderingSquallInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnThunderingSquallInterrupt:Show(args.sourceName)
			warnThunderingSquallInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnThunderingSquall:Show()
		end
	elseif spellId == 258777 then
		timerSeaSpoutCD:Start(nil, args.sourceGUID)
		--if self:CheckInterruptFilter(args.sourceGUID, false, true) then
		--	warnSeaSpoutKick:Show(args.sourceName)
		--	warnSeaSpoutKick:Play("kickcast")
		--end
	elseif spellId == 257784 then
		timerFrostBlastCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) and (warnFrostBlastInterrupt.option and self.Options[warnFrostBlastInterrupt.option]) then
			warnFrostBlastInterrupt:Show(args.sourceName)
			warnFrostBlastInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnFrostBlast:Show()
		end
	elseif spellId == 257732 then
		timerShatteringBellowCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 7) then
			warnShatteringBellow:Show()
		end
	elseif spellId == 274507 then
		timerSlipperySudsCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) and (warnSlipperySudsInterrupt.option and self.Options[warnSlipperySudsInterrupt.option]) then
			warnSlipperySudsInterrupt:Show(args.sourceName)
			warnSlipperySudsInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnSlipperySuds:Show()
		end
	elseif spellId == 257756 then
		timerGoinBanCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(4, 1) then
			warnGoinBan:Show()
			warnGoinBan:Play("justrun")
		end
	elseif spellId == 257870 then
		timerBladeBarrageCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(2, 2) then
			warnBladeBarrage:Show()
			warnBladeBarrage:Play("shockwave")
		end
	elseif spellId == 274860 and self:AntiSpam(3, 5) then
		warnShatteringToss:Show()
		warnShatteringToss:Play("tosscoming")
	elseif spellId == 257426 then
		timerBrutalBackhandCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(2, 2) then
			warnBrutalBackhand:Show()
			warnBrutalBackhand:Play("shockwave")
		end
	elseif spellId == 258181 then
		timerBoulderThrowCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBoulderThrow:Show()
			warnBoulderThrow:Play("watchstep")
		end
--	elseif spellId == 274400 then
--		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "DashTarget", 0.1, 8)
--		if self:AntiSpam(3, 2) then
--			warnDuelistDashDodge:Show()
--			warnDuelistDashDodge:Play("chargemove")
--		end
	elseif spellId == 274383 then
		timerRatTrapsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRatTrapDodge:Show()
			warnRatTrapDodge:Play("watchstep")
		end
	elseif spellId == 258199 then
		timerGroundShatterCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 1) then
			warnGroundShatter:Show()
			warnGroundShatter:Play("justrun")
		end
	elseif spellId == 272402 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "RicochetingTarget", 0.1, 4)
		timerRicochetingThrowCD:Start(nil, args.sourceGUID)
	elseif spellId == 257436 and self:AntiSpam(3, 5) then
		warnPoisoningStrike:Show()
	elseif spellId == 258672 and self:AntiSpam(3, 2) then
		warnAzeriteGrenade:Show()
		warnAzeriteGrenade:Play("watchstep")
	elseif spellId == 257908 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnOiledBladeSelf:Show()
			warnOiledBladeSelf:Play("defensive")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 257747 then
		timerEarthShakerCD:Start(nil, args.sourceGUID)
	elseif spellId == 258777 and self:AntiSpam(3, 2) then
		warnSeaSpout:Show()
		warnSeaSpout:Play("watchstep")
	elseif spellId == 257272 and self:AntiSpam(3, 2) then
		warnVileBombardment:Show()
		warnVileBombardment:Play("watchstep")
		timerVileBombardmentCD:Start()--No GUID needed, SharkBait isn't in nameplate range at this time
	elseif spellId == 257908 then
		timerOiledBladeCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 257274 and args:IsPlayer() and self:AntiSpam(2, 2) then--Vile Coating
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 257476 and self:AntiSpam(4, 3) then
		warnBestialWrath:Show(args.destName)
		warnBestialWrath:Play("enrage")
	elseif spellId == 257739 and self:AntiSpam(4, 3) then
		--If it can be dispelled by affected player, no reason to tell them to run away, dispel is priority
		if warnBlindRage.option and self.Options[warnBlindRage.option] then
			warnBlindRage:Show(args.sourceName)
			warnBlindRage:Play("enrage")
		elseif args:IsPlayer() and not self:IsTank() then
			warnBlindRagePlayer:Show()
			warnBlindRagePlayer:Play("justrun")
		end
	elseif spellId == 257908 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
		warnOiledBlade:Show(args.destName)
		warnOiledBlade:Play("helpdispel")
	elseif spellId == 258323 and args:IsDestTypePlayer() and self:CheckDispelFilter("disease") and self:AntiSpam(3, 3) then
		warnInfectedWound:Show(args.destName)
		warnInfectedWound:Play("helpdispel")
	elseif spellId == 257397 and not args:IsDestTypePlayer() and self:AntiSpam(4, 3) then
		warnHealingBalmDispel:Show(args.destName)
		warnHealingBalmDispel:Play("helpdispel")
	elseif spellId == 257775 and args:IsDestTypePlayer() and self:CheckDispelFilter("disease") and self:AntiSpam(3, 3) then
		warnPlagueStep:Show(args.destName)
		warnPlagueStep:Play("helpdispel")
	elseif spellId == 274555 then
		local amount = args.amount or 1
		if amount >= 3 and self:AntiSpam(3, 5) then
			warnSabrousBite:Show(args.destName, amount)
		end
	elseif spellId == 274507 and args:IsPlayer() and self:AntiSpam(3, 8) then
		warnSlipperySudsYou:Show()
		warnSlipperySudsYou:Play("targetyou")
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 129548 then--Blacktooth Brute
		timerEarthShakerCD:Stop(args.destGUID)
	elseif cid == 129602 then--Irontide Enforcer
		timerShatteringBellowCD:Stop(args.destGUID)
		timerBrutalBackhandCD:Stop(args.destGUID)
	elseif cid == 127111 then--Irontide Oarsman
		timerSeaSpoutCD:Stop(args.destGUID)
	elseif cid == 130404 then--Vermin Trapper
		timerRatTrapsCD:Stop(args.destGUID)
	elseif cid == 129599 then--Cutthroat Knife Juggler
		timerRicochetingThrowCD:Stop(args.destGUID)
	elseif cid == 129527 then--Bilge Rat Buccaneer
		timerGoinBanCD:Stop(args.destGUID)
	elseif cid == 129526 then--Bilge Rat Swabby
		timerSlipperySudsCD:Stop(args.destGUID)
	elseif cid == 130400 then--Irontide Crusher
		timerGroundShatterCD:Stop(args.destGUID)
		timerBoulderThrowCD:Stop(args.destGUID)
	elseif cid == 130012 or cid == 130012 then--Irontide Ravager
		timerPainfulMotivationCD:Stop(args.destGUID)
	elseif cid == 130011 then--Irontide Buccaneer
		timerBladeBarrageCD:Stop(args.destGUID)
	elseif cid == 126919 then--Irontide Stormcaller
		timerThunderingSquallCD:Stop(args.destGUID)
	elseif cid == 127106 then--Irontide Officer
		timerOiledBladeCD:Stop(args.destGUID)
		timerPainfulMotivationCD:Stop(args.destGUID)
	elseif cid == 129600 then--Bilge Rat Brinescale
		timerFrostBlastCD:Stop(args.destGUID)
	end
end

--in 10.1 for some reason blizzard removed start from combat log, even though it existed in BFA
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId, _, spellId)
	if spellId == 274400 then
		local guid = UnitGUID(uId)
		self:ScheduleMethod(0.1, "BossTargetScanner", guid, "DashTarget", 0.1, 8)
		if self:AntiSpam(3, 2) then
			warnDuelistDashDodge:Show()
			warnDuelistDashDodge:Play("chargemove")
		end
	end
end

function mod:ENCOUNTER_START(eID)
	if eID == 2093 then--Skycap'n Kragg
		timerVileBombardmentCD:Stop()
	end
end
