if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("BrackenhideHollowTrash", "DBM-Party-Dragonflight", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 382555 367500 388060 388046 382474 382787 374544 385029 383062 367503 373897 382712 373943 374569 385832 384961",
	"SPELL_CAST_SUCCESS 382555 368287 383385 382435 384930 372711",
	"SPELL_SUMMON 374057",
	"SPELL_AURA_APPLIED 383087 383399 385058 385827 384974 367484 368081",
--	"SPELL_AURA_APPLIED_DOSE 339528",
--	"SPELL_AURA_REMOVED 339525",
	"SPELL_PERIODIC_DAMAGE 383399",
	"SPELL_PERIODIC_MISSED 383399",
	"UNIT_DIED"
)

--TODO, half the mobs in zone cast Bloody Bite, is it worth having a Cd bar? cause it's pretty hard to vet for so many diff mobs
--TODO: can https://www.wowhead.com/ptr/spell=383385/rotting-surge can be stunned (but not interrupted)
--TODO, can burst of decay be interrupted/stunned or target scanned?
--TODO, Add https://www.wowhead.com/spell=382593/crushing-smash?
--TODO, add https://www.wowhead.com/spell=382410/witherbolt interrupt warning?
--TODO, ragestorm cd might not start til last one is stopped? need more data
--TODO, auto detect and correct CD timers if mob affected by https://www.wowhead.com/spell=367510/pack-tactics ?
--TODO, add https://www.wowhead.com/spell=384899/bone-bolt-volley
--TODO, add https://www.wowhead.com/spell=382883/siphon-decay ?
--TODO, add Rotten Meat timer?
--[[
(ability.id = 384899 or ability.id = 367481 or ability.id = 382555 or ability.id = 367500 or ability.id = 388060 or ability.id = 388046 or ability.id = 382474 or ability.id = 382787 or ability.id = 374544 or ability.id = 385029 or ability.id = 383062 or ability.id = 367503 or ability.id = 373897 or ability.id = 382712 or ability.id = 373943 or ability.id = 374569 or ability.id = 385832 or ability.id = 384961) and type = "begincast"
 or (ability.id = 368287 or ability.id = 383385 or ability.id = 382435 or ability.id = 384930 or ability.id = 372711) and type = "cast"
 or ability.id = 374057
--]]
--Regular Warnings
local warnBurstofDecay						= mod:Warning({type = "cast", spellId = 374544, color = 3, legacyOption = "announce374544cast"})--Change to target scan?
local warnHidiousCackle						= mod:Warning({type = "cast", spellId = 367500, color = 3, legacyOption = "announce367500cast"})
local warnScreech							= mod:Warning({type = "cast", spellId = 385029, color = 3, legacyOption = "announce385029cast"})
local warnDecayClaws						= mod:Warning({type = "cast", spellId = 382787, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce382787cast"})
local warnSummonLashers						= mod:Warning({type = "cast", spellId = 383062, color = 1, optionDefault = "Tank", legacyOption = "announce383062cast"})
local warnDecayingRoots						= mod:Warning({type = "cast", spellId = 373897, color = 2, legacyOption = "announce373897cast"})
local warnBurst								= mod:Warning({type = "cast", spellId = 374569, color = 3, legacyOption = "announce374569cast"})
local warnWitheringContagion				= mod:Warning({type = "target", spellId = 383087, color = 2, legacyOption = "announce383087target"})
local warnWitheringBurst					= mod:Warning({type = "target", spellId = 367503, color = 2, legacyOption = "announce367503target"})
local warnInfuseCorruption					= mod:Warning({type = "target", spellId = 372711, color = 2, noFilter = true, legacyOption = "announce372711target"})--Used as target warning but is off interrupt too
local warnStealth							= mod:Warning({type = "spell", spellId = 384930, color = 2, legacyOption = "announce384930spell"})
--local warnSummontotem						= mod:Warning({type = "spell", spellId = 374057, color = 3})--Despite tooltip showing cast time, only event in log is SPELL_SUMMON

--Special Warnings
local warnViolentWhirlwind				= mod:Warning({type = "run", spellId = 388046, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn388046run"})
local warnRottenMeatYou					= mod:Warning({type = "run", spellId = 384974, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn384974run"})
local warnViciousClawmangle				= mod:Warning({type = "run", spellId = 367484, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn367484run"})
local warnRagestorm						= mod:Warning({type = "run", spellId = 382555, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn382555run"})
local warnRagestormDispel				= mod:Warning({type = "dispel", spellId = 382555, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn382555dispel"})
local warnBloodyRage					= mod:Warning({type = "dispel", spellId = 385827, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn385827dispel"})
local warnWitheringPoison				= mod:Warning({type = "dispel", spellId = 385058, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn385058dispel"})
local warnRottenMeat					= mod:Warning({type = "dispel", spellId = 384974, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn384974dispel"})
local warnWithering						= mod:Warning({type = "dispel", spellId = 368081, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn368081dispel"})
local warnWitheringContagionMoveAway			= mod:Warning({type = "moveaway", spellId = 383087, color = 1, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn383087moveaway"})
local warnStinkBreath					= mod:Warning({type = "dodge", spellId = 388060, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn388060dodge"})
local warnToxicTrap						= mod:Warning({type = "dodge", spellId = 368287, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn368287dodge"})
local warnRottingSurge					= mod:Warning({type = "dodge", spellId = 383385, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn383385dodge"})
local warnStomp							= mod:Warning({type = "dodge", spellId = 373943, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn373943dodge"})
local warnBloodthirstyCharge			= mod:Warning({type = "dodge", spellId = 385832, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn385832dodge"})
local warnSummontotemSwitch					= mod:Warning({type = "switch", spellId = 374057, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn374057switch"})
local warnRotchantingTotem				= mod:Warning({type = "switch", spellId = 382435, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn382435switch"})
local yellWitheringContagion				= mod:NewYell(383087)
local warnWitheringBurstYou				= mod:Warning({type = "you", spellId = 367503, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn367503you"})
local yellWitheringBurst					= mod:NewYell(367503)
local warnBurstofDecayInterrupt					= mod:Warning({type = "interrupt", spellId = 374544, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn374544interrupt"})
local warnHidiousCackleInterrupt					= mod:Warning({type = "interrupt", spellId = 367500, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn367500interrupt"})--46?
local warnDecaySurge					= mod:Warning({type = "interrupt", spellId = 382474, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn382474interrupt"})
local warnScreechInterrupt						= mod:Warning({type = "interrupt", spellId = 385029, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn385029interrupt"})
local warnNecroticBreath				= mod:Warning({type = "spell", spellId = 382712, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn382712spell"})--26.7-40?
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 383399, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn383399gtfo"})

local timerDecayClawsCD						= mod:NewCDNPTimer(10.2, 382787, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerWitheringBurstCD					= mod:NewCDNPTimer(19.4, 367503, nil, nil, nil, 3)--19-26
local timerSummonLashersCD					= mod:NewCDNPTimer(12.2, 383062, nil, nil, nil, 1)--12-15
local timerStinkBreathCD					= mod:NewCDNPTimer(15.8, 388060, nil, nil, nil, 3)
local timerViolentWhirlwindCD				= mod:NewCDNPTimer(17, 388046, nil, nil, nil, 2)
local timerStompCD							= mod:NewCDNPTimer(17, 373943, nil, nil, nil, 2)
local timerRottingSurgeCD					= mod:NewCDNPTimer(21.8, 383385, nil, nil, nil, 3)
--local timerRottenMeatCD						= mod:NewCDNPTimer(23, 384974, nil, nil, nil, 3, nil, DBM_COMMON_L.POISON_ICON)
local timerHidousCackleCD					= mod:NewCDNPTimer(36.4, 367500, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerNecroticBreathCD					= mod:NewCDNPTimer(31.58, 382712, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 gtfo

function mod:BurstTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		if self:AntiSpam(4, 5) then
			warnWitheringBurstYou:Show()
			warnWitheringBurstYou:Play("targetyou")
		end
		yellWitheringBurst:Yell()
	else
		warnWitheringBurst:Show(targetname)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 382555 and self:AntiSpam(3, 1) then
		warnRagestorm:Show()
		warnRagestorm:Play("justrun")
	elseif spellId == 367500 then
		--38.815, 36.455, 42.439, 41.232, 41.273
		timerHidousCackleCD:Start(nil, args.sourceGUID)
		if (warnHidiousCackleInterrupt.option and self.Options[warnHidiousCackleInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHidiousCackleInterrupt:Show(args.sourceName)
			warnHidiousCackleInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnHidiousCackle:Show()
		end
	elseif spellId == 382474 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDecaySurge:Show(args.sourceName)
			warnDecaySurge:Play("kickcast")
		end
	elseif spellId == 382712 then
		timerNecroticBreathCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnNecroticBreath:Show()
			warnNecroticBreath:Play("breathsoon")
		end
	elseif spellId == 388060 then
		if self:AntiSpam(3, 2) then
			warnStinkBreath:Show()
			warnStinkBreath:Play("breathsoon")
		end
		timerStinkBreathCD:Start(nil, args.sourceGUID)
	elseif spellId == 373943 then
		if self:AntiSpam(3, 2) then
			warnStomp:Show()
			warnStomp:Play("watchstep")
		end
		timerStompCD:Start(nil, args.sourceGUID)
	elseif spellId == 388046 then
		if self:AntiSpam(3, 1) then
			warnViolentWhirlwind:Show()
			warnViolentWhirlwind:Play("justrun")
		end
		timerViolentWhirlwindCD:Start(nil, args.sourceGUID)
	elseif spellId == 385832 and self:AntiSpam(3, 2) then
		warnBloodthirstyCharge:Show()
		warnBloodthirstyCharge:Play("chargemove")
	elseif spellId == 382787 then
		timerDecayClawsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 7) then
			warnDecayClaws:Show()
		end
	elseif spellId == 374544 then
		if (warnBurstofDecayInterrupt.option and self.Options[warnBurstofDecayInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBurstofDecayInterrupt:Show(args.sourceName)
			warnBurstofDecayInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnBurstofDecay:Show()
		end
	elseif spellId == 385029 then
		if (warnScreechInterrupt.option and self.Options[warnScreechInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnScreechInterrupt:Show(args.sourceName)
			warnScreechInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnScreech:Show()
		end
	elseif spellId == 383062 then
		if self:AntiSpam(3, 5) then
			warnSummonLashers:Show()
		end
		if args:GetSrcCreatureID() == 186229 then--Wilted Oak
			timerSummonLashersCD:Start(46, args.sourceGUID)
		else--Decayed Elder (189531)
			timerSummonLashersCD:Start(12.2, args.sourceGUID)
		end
	elseif spellId == 367503 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "BurstTarget", 0.1, 8)
		timerWitheringBurstCD:Start(nil, args.sourceGUID)
	elseif spellId == 373897 and self:AntiSpam(3, 5) then
		warnDecayingRoots:Show()
	elseif spellId == 374569 and self:AntiSpam(3, 6) then
		warnBurst:Show()
	elseif spellId == 384961 then
--		timerRottenMeatCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 368287 and self:AntiSpam(3, 2) then
		warnToxicTrap:Show()
		warnToxicTrap:Play("watchstep")
	elseif spellId == 383385 then
		timerRottingSurgeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRottingSurge:Show()
			warnRottingSurge:Play("watchstep")
		end
	elseif spellId == 382435 and self:AntiSpam(3, 5) then
		warnRotchantingTotem:Show()
		warnRotchantingTotem:Play("attacktotem")
	elseif spellId == 384930 and self:AntiSpam(3, 5) then
		warnStealth:Show()
	elseif spellId == 372711 and self:AntiSpam(3, 7) then
		warnInfuseCorruption:Show(args.destName)
	elseif spellId == 382555 and self:AntiSpam(3, 3) then--Buff not in combat log, so success is used to assume buff went up
		warnRagestormDispel:Show(args.sourceName)
		warnRagestormDispel:Play("enrage")
	end
end

function mod:SPELL_SUMMON(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 374057 and self:AntiSpam(3, 5) then
		warnSummontotemSwitch:Show()
		warnSummontotemSwitch:Play("attacktotem")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 385827 and self:AntiSpam(3, 3) then
		warnBloodyRage:Show(args.destName)
		warnBloodyRage:Play("enrage")
	elseif spellId == 383087 then
		warnWitheringContagion:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnWitheringContagionMoveAway:Show()
			warnWitheringContagionMoveAway:Play("range5")
			yellWitheringContagion:Yell()
		end
	elseif spellId == 383399 and args:IsPlayer() and self:AntiSpam(3, 8) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 385058 and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") and self:AntiSpam(3, 3) then
		warnWitheringPoison:Show(args.destName)
		warnWitheringPoison:Play("helpdispel")
	elseif spellId == 368081 and args:IsDestTypePlayer() and self:CheckDispelFilter("disease") and self:AntiSpam(3, 3) then
		warnWithering:Show(args.destName)
		warnWithering:Play("helpdispel")
	elseif spellId == 384974 and args:IsDestTypePlayer() then
		if (warnRottenMeat.option and self.Options[warnRottenMeat.option]) and self:CheckDispelFilter("poison") and self:AntiSpam(3, 3) then
			warnRottenMeat:Show(args.destName)
			warnRottenMeat:Play("helpdispel")
		elseif args:IsPlayer() and self:AntiSpam(4, 1) then
			warnRottenMeatYou:Show()
			warnRottenMeatYou:Play("justrun")
		end
	elseif spellId == 367484 and args:IsPlayer() and self:AntiSpam(4, 1) then
		warnViciousClawmangle:Show()
		warnViciousClawmangle:Play("justrun")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 339525 and args:IsPlayer() then

	end
end
--]]

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 383399 and destGUID == UnitGUID("player") and self:AntiSpam(2, 8) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 186191 then--Decay Speaker
		timerWitheringBurstCD:Stop(args.destGUID)
	elseif cid == 189531 then--Decay Elder
		timerSummonLashersCD:Stop(args.destGUID)
	elseif cid == 187033 then--Stink Breath
		timerStinkBreathCD:Stop(args.destGUID)
		timerViolentWhirlwindCD:Stop(args.destGUID)
	elseif cid == 187315 then--Disease Slasher
		timerDecayClawsCD:Stop(args.destGUID)
	elseif cid == 186229 then--Wilted Oak
		timerStompCD:Stop(args.destGUID)
		timerSummonLashersCD:Stop(args.destGUID)
		timerNecroticBreathCD:Stop(args.destGUID)
	elseif cid == 185656 then--Filth Caller
		timerRottingSurgeCD:Stop(args.destGUID)
	elseif cid == 186208 then--rotbow ranger
		--timerRottenMeatCD:Stop(args.destGUID)
	elseif cid == 185529 then--Bracken Warscourge
		timerHidousCackleCD:Stop(args.destGUID)
	end
end
