local mod	= DBM:NewMod("d1963", "DBM-Challenges", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:RegisterCombat("scenario", 2162)--1911-1912 are outdoor areas
mod.noStatistics = true

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 288210 292903 295985 296748 295001 294362 318995 304075 296523 270248 270264 270348 263085 215710 294526 294533 298844 297018 295942 294165 330118 258935 308026 335528 277040 329608 330438 330471 294401 294517 296839 297020 242391 330573 332165 258938 329422 329423 329930 329908 329909 81008 351931 353769 353573 354490 351090",
	"SPELL_AURA_APPLIED 304093 277040 294526",
	"SPELL_AURA_APPLIED_DOSE 303678",
	"SPELL_AURA_REMOVED 277040",
	"SPELL_PERIODIC_DAMAGE 294607",
	"SPELL_PERIODIC_MISSED 294607"
)

--TODO, verifying howling souls spellId, user submitted and unverified from logs. SpellId given is used in eye of azshara. Can use torghast reusuing it though.
--TODO https://shadowlands.wowhead.com/spell=303678/bone-shrapnel? not sure what i can do about it in a mod though, it's instant cast on death. warn when they are getting low if melee?
--TODO https://shadowlands.wowhead.com/spell=299150/unnatural-power? boss buff stacks, basic DPS check
--TODO, alert when a deadsoul scavenger is nearby?
--TODO, 352215 cries of tormented fear interruptable?
--TODO, right event for https://www.wowhead.com/spell=354493/soul-breaker#used-by-npc
--TODO, is https://www.wowhead.com/spell=351621/impaling-spikes#guides the one with bone spikes coming out of ground that do massive damage? I need to get right spell for that and add a dodge/interrrupt to it
local warnMightySlam				= mod:Warning({type = "cast", spellId = 296748, color = 2, legacyOption = "announce296748cast"})--Cast time to short to really dodge, this is just alert to at least mentally prepare for damage spike

--The Maw (WIP, current combat handling doesn't permit this yet)
--local warnMagmaWave				= mod:Warning({type = "dodge", spellId = 345454, color = 2, special = true, voiceVersion = 2})--SPELL_CAST_START
--Torghast
local warnHowlingSouls			= mod:Warning({type = "spell", spellId = 215710, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn215710spell"})
local warnMassiveStrike			= mod:Warning({type = "dodge", spellId = 292903, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn292903dodge"})
local warnMeteor				= mod:Warning({type = "dodge", spellId = 270264, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn270264dodge"})
local warnRatTrap				= mod:Warning({type = "dodge", spellId = 295942, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn295942dodge"})
local warnFanningtheFlames		= mod:Warning({type = "dodge", spellId = 308026, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn308026dodge"})
local warnCrushingSlam			= mod:Warning({type = "dodge", spellId = 329908, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn329908dodge"})
local warnProphecyOfDeath		= mod:Warning({type = "dodge", spellId = 330471, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn330471dodge"})
local warnDiscordantBarrage		= mod:Warning({type = "dodge", spellId = 294401, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn294401dodge"})
local warnBindSouls				= mod:Warning({type = "dodge", spellId = 297020, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn297020dodge"})
local warnInferno				= mod:Warning({type = "dodge", spellId = 335528, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn335528dodge"})
local warnCarrionSwarm			= mod:Warning({type = "dodge", spellId = 353573, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn353573dodge"})
local warnTorturingSwipe		= mod:Warning({type = "dodge", spellId = 354490, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn354490dodge"})
local warnQuake					= mod:Warning({type = "jump", spellId = 81008, color = 2, special = true, voiceVersion = 2, voice = "jumpnow", legacyOption = "SpecWarn81008jump"})

local warnGroundCrush			= mod:Warning({type = "run", spellId = 295985, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn295985run"})
--local warnMightySlamRun			= mod:Warning({type = "run", spellId = 296748, color = 4, special = true, voiceVersion = 2, legacyOption = "SpecWarn296748run"})
local warnWhirlwind				= mod:Warning({type = "run", spellId = 295001, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn295001run"})
local warnSoulblastNova			= mod:Warning({type = "run", spellId = 294533, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn294533run"})
local warnCrushingStomp			= mod:Warning({type = "run", spellId = 329909, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn329909run"})
local warnPainBringer			= mod:Warning({type = "run", spellId = 351931, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn351931run"})
local warnDeafeningHowl			= mod:Warning({type = "stopcast", spellId = 296523, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn296523cast"})
local warnBoneShrapnel			= mod:Warning({type = "stackyou", spellId = 303678, color = 1, special = true, stacks = 4, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn303678stack"})
local warnMassCripple			= mod:Warning({type = "dispel", spellId = 304093, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn304093dispel"})
local warnCurseofFrailtyDispel	= mod:Warning({type = "dispel", spellId = 294526, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn294526dispel"})
--local yellScorchedFeet			= mod:NewYell(315385)
local warnNecroticBolt			= mod:Warning({type = "interrupt", spellId = 288210, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn288210interrupt"})
local warnShadowBoltVolley		= mod:Warning({type = "interrupt", spellId = 294362, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn294362interrupt"})
local warnBindofFallen			= mod:Warning({type = "interrupt", spellId = 304075, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn304075interrupt2"})
local warnConflagrate			= mod:Warning({type = "interrupt", spellId = 270248, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn270248interrupt"})
local warnFireballVolley		= mod:Warning({type = "interrupt", spellId = 270348, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn270348interrupt"})
local warnTerrifyingRoar		= mod:Warning({type = "interrupt", spellId = 263085, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn263085interrupt"})
local warnCurseofFrailty		= mod:Warning({type = "interrupt", spellId = 294526, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn294526interrupt"})
local warnFearsomeHowl			= mod:Warning({type = "interrupt", spellId = 298844, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn298844interrupt2"})
local warnFearsomeShriek		= mod:Warning({type = "interrupt", spellId = 332165, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn332165interrupt"})
local warnTerrifyingScreech		= mod:Warning({type = "interrupt", spellId = 329930, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn329930interrupt"})
local warnPhasingRoar			= mod:Warning({type = "interrupt", spellId = 294517, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn294517interrupt"})
local warnDeathBlast			= mod:Warning({type = "interrupt", spellId = 296839, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn296839interrupt"})
local warnAccursedStrength		= mod:Warning({type = "interrupt", spellId = 294165, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn294165interrupt"})
local warnWitheringRoar			= mod:Warning({type = "interrupt", spellId = 330118, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn330118interrupt"})
local warnInnerFlames			= mod:Warning({type = "interrupt", spellId = 258935, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258935interrupt"})
local warnSoulofMist			= mod:Warning({type = "interrupt", spellId = 277040, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn277040interrupt"})
local warnTerror				= mod:Warning({type = "interrupt", spellId = 242391, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn242391interrupt"})
local warnBountyOfTheForest		= mod:Warning({type = "interrupt", spellId = 330573, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn330573interrupt"})
local warnShadowboltVolley		= mod:Warning({type = "interrupt", spellId = 353769, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn353769interrupt"})
local warnPersecute				= mod:Warning({type = "interrupt", spellId = 351090, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn351090interrupt"})
local warnSoulofMistDispel		= mod:Warning({type = "dispel", spellId = 277040, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn277040dispel"})
local warnGTFO					= mod:Warning({type = "gtfo", spellId = 303594, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn303594gtfo"})

mod:AddNamePlateOption("NPAuraOnSoulofMist", 277040)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 GTFO, 7 misc
local warnedGUIDs = {}

--[[
function mod:DefiledGroundTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		yellDefiledGround:Yell()
	end
end
--]]

function mod:OnCombatStart(delay)
	table.wipe(warnedGUIDs)
	if self.Options.NPAuraOnSoulofMist then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
	end
end

function mod:OnCombatEnd()
	table.wipe(warnedGUIDs)
	if self.Options.NPAuraOnSoulofMist then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)--isGUID, unit, spellId, texture, force, isHostile, isFriendly
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID, nil, true) then return end--Filter all casts done by mobs in combat with npcs/other mobs.
	if spellId == 292903 and self:AntiSpam(3, 2) then
		warnMassiveStrike:Show()
		warnMassiveStrike:Play("shockwave")
	elseif spellId == 308026 and self:AntiSpam(3, 2) then
		warnFanningtheFlames:Show()
		warnFanningtheFlames:Play("shockwave")
	elseif spellId == 329908 and self:AntiSpam(3, 2) then
		warnCrushingSlam:Show()
		warnCrushingSlam:Play("shockwave")
	elseif spellId == 353573 and self:AntiSpam(3, 2) then
		warnCarrionSwarm:Show()
		warnCarrionSwarm:Play("shockwave")
	elseif spellId == 354490 and self:AntiSpam(3, 2) then
		warnTorturingSwipe:Show()
		warnTorturingSwipe:Play("shockwave")
	elseif spellId == 215710 and self:AntiSpam(4, 4) then
		warnHowlingSouls:Show()
		warnHowlingSouls:Play("aesoon")
	elseif spellId == 270264 and self:AntiSpam(3, 2) then
		warnMeteor:Show()
		warnMeteor:Play("watchstep")
	elseif spellId == 295942 and self:AntiSpam(3, 2) then
		warnRatTrap:Show()
		warnRatTrap:Play("watchstep")
	elseif spellId == 330471 and self:AntiSpam(3, 2) then
		warnProphecyOfDeath:Show()
		warnProphecyOfDeath:Play("watchstep")
	elseif spellId == 294401 and self:AntiSpam(3, 2) then
		warnDiscordantBarrage:Show()
		warnDiscordantBarrage:Play("watchstep")
	elseif spellId == 297020 and self:AntiSpam(3, 2) then
		warnBindSouls:Show()
		warnBindSouls:Play("watchstep")
	elseif spellId == 335528 and self:AntiSpam(3, 7) then
		warnInferno:Show()
		warnInferno:Play("watchstep")
	elseif spellId == 81008 and self:AntiSpam(3, 7) then
		warnQuake:Schedule(0.75)
		warnQuake:ScheduleVoice(0.75, "jumpnow")
	elseif spellId == 295985 then
		if self:AntiSpam(4, 1) then
			warnGroundCrush:Show()
			warnGroundCrush:Play("justrun")
		end
	elseif spellId == 296748 and self:AntiSpam(4, 7) then
		warnMightySlam:Show()
	elseif spellId == 295001 and self:AntiSpam(4, 1) then
		warnWhirlwind:Show()
		warnWhirlwind:Play("justrun")
	elseif spellId == 294533 and self:AntiSpam(4, 1) then
		warnSoulblastNova:Show()
		warnSoulblastNova:Play("justrun")
	elseif spellId == 329909 and self:AntiSpam(4, 1) then
		warnCrushingStomp:Show()
		warnCrushingStomp:Play("justrun")
	elseif spellId == 351931 and self:AntiSpam(4, 1) then
		warnPainBringer:Show()
		warnPainBringer:Play("justrun")
	elseif (spellId == 296523 or spellId == 318995) and self:AntiSpam(4, 5) then
		warnDeafeningHowl:Show()
		warnDeafeningHowl:Play("stopcast")
	elseif spellId == 288210 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnNecroticBolt:Show(args.sourceName)
		warnNecroticBolt:Play("kickcast")
	elseif spellId == 294362 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnShadowBoltVolley:Show(args.sourceName)
		warnShadowBoltVolley:Play("kickcast")
	elseif spellId == 304075 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBindofFallen:Show(args.sourceName)
		warnBindofFallen:Play("kickcast")
	elseif spellId == 270248 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnConflagrate:Show(args.sourceName)
		warnConflagrate:Play("kickcast")
	elseif spellId == 270348 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFireballVolley:Show(args.sourceName)
		warnFireballVolley:Play("kickcast")
	elseif (spellId == 329608 or spellId == 263085) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTerrifyingRoar:Show(args.sourceName)
		warnTerrifyingRoar:Play("kickcast")
	elseif spellId == 294526 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnCurseofFrailty:Show(args.sourceName)
		warnCurseofFrailty:Play("kickcast")
	elseif spellId == 294165 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnAccursedStrength:Show(args.sourceName)
		warnAccursedStrength:Play("kickcast")
	elseif spellId == 277040 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSoulofMist:Show(args.sourceName)
		warnSoulofMist:Play("kickcast")
	elseif spellId == 330118 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnWitheringRoar:Show(args.sourceName)
		warnWitheringRoar:Play("kickcast")
	elseif (spellId == 258935 or spellId == 258938 or spellId == 329422 or spellId == 329423) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnInnerFlames:Show(args.sourceName)
		warnInnerFlames:Play("kickcast")
	elseif (spellId == 297018 or spellId == 298844 or spellId == 330438) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFearsomeHowl:Show(args.sourceName)
		warnFearsomeHowl:Play("kickcast")
	elseif spellId == 298844 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnPhasingRoar:Show(args.sourceName)
		warnPhasingRoar:Play("kickcast")
	elseif spellId == 296839 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDeathBlast:Show(args.sourceName)
		warnDeathBlast:Play("kickcast")
	elseif spellId == 242391 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTerror:Show(args.sourceName)
		warnTerror:Play("kickcast")
	elseif spellId == 332165 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFearsomeShriek:Show(args.sourceName)
		warnFearsomeShriek:Play("kickcast")
	elseif spellId == 329930 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTerrifyingScreech:Show(args.sourceName)
		warnTerrifyingScreech:Play("kickcast")
	elseif spellId == 330573 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBountyOfTheForest:Show(args.sourceName)
		warnBountyOfTheForest:Play("kickcast")
	elseif spellId == 353769 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnShadowboltVolley:Show(args.sourceName)
		warnShadowboltVolley:Play("kickcast")
	elseif spellId == 351090 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnPersecute:Show(args.sourceName)
		warnPersecute:Play("kickcast")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 303678 and args:IsPlayer() then
		local amount = args.amount or 1
		if amount >= 4 and self:AntiSpam(3, 5) then
			warnBoneShrapnel:Show(amount)
			warnBoneShrapnel:Play("stackhigh")
		end
	elseif spellId == 304093 and self:IsValidWarning(args.destGUID) and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") then
		warnMassCripple:CombinedShow(0.5, args.destName)
		warnMassCripple:ScheduleVoice(0.5, "helpdispel")
	elseif spellId == 294526 and self:IsValidWarning(args.destGUID) and args:IsDestTypePlayer() and self:CheckDispelFilter("curse") then
		warnCurseofFrailtyDispel:CombinedShow(0.5, args.destName)
		warnCurseofFrailtyDispel:ScheduleVoice(0.5, "helpdispel")
	elseif spellId == 277040 then
		if self:IsValidWarning(args.destGUID) and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
			warnSoulofMistDispel:Show(args.destName)
			warnSoulofMistDispel:Play("helpdispel")
		end
		if self.Options.NPAuraOnSoulofMist then
			DBM.Nameplate:Show(true, args.sourceGUID, spellId, nil, 9)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 277040 then
		if self.Options.NPAuraOnSoulofMist then
			DBM.Nameplate:Hide(true, args.sourceGUID, spellId)
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 294607 and destGUID == UnitGUID("player") and self:AntiSpam(2, 6) then -- Death Pool
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
