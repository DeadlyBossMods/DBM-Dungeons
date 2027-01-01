if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("MechagonTrash", "DBM-Party-BfA", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2097)
mod:RegisterZoneCombat(2097)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 300687 300764 300777 300650 300159 300177 300171 300087 300188 300207 299475 300414 300514 300436 300424 301681 301667 301629 284219 301088 294290 294349 293986 1215409 293827 1215411 1215412 297128",--294324
	"SPELL_CAST_SUCCESS 299525 295169 301088 1217819 293683 293729 294103 294073 1215412 293854 294195 293930",--294015
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 300650 299588 293930 300414 301629 284219 303941 294195 297133",--294180
	"SPELL_AURA_APPLIED_DOSE 299438 299474 299502 293670",
	"SPELL_AURA_REMOVED 284219",
	"UNIT_DIED"
)

--https://www.wowhead.com/guides/operation-mechagon-megadungeon-strategy-guide
--TODO, target scan https://www.wowhead.com/spell=299525/scrap-grenade used by Pistonhead Blaster? Cast is a bit short so it's more iffy
--TODO, add https://www.wowhead.com/spell=301689/charged-coil ?
--TODO, verify target scans on Scrap Cannon and B.O.R.K.
--TODO, https://www.wowhead.com/spell=301712/pounce is instant cast, can we scan target and is it worth it on something that probably isn't avoidable?
--TODO, https://www.wowhead.com/spell=282945/buzz-saw is environmental and probably not detectable, but add of it is
--TODO, find possible CDs for defensive measures, right now it's still iffy
--TODO, prio nameplate setup
--[[
(ability.id = 293930) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 12345
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 144295) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 144295)
--]]
local warnExhaust					= mod:Warning({type = "spell", spellId = 300177, color = 1, legacyOption = "announce300177spell"})--Heavy Scrapbot
local warnScrapGrenade				= mod:Warning({type = "spell", spellId = 299525, color = 2, legacyOption = "announce299525spell"})--Pistonhead Blaster (upgrade to specwarn/yell if target scan possible)
local warnFlyingPeck				= mod:Warning({type = "spell", spellId = 294073, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce294073spell"})
--Regular Warnings
local warnSquirrel					= mod:Warning({type = "spell", spellId = 293854, color = 1, legacyOption = "announce293854spell"})
local warnCharge					= mod:Warning({type = "cast", spellId = 301681, color = 2, legacyOption = "announce301681cast"})--Mechagon Cavalry
local warnVolatileWaste				= mod:Warning({type = "cast", spellId = 294349, color = 3, legacyOption = "announce294349cast"})--Living Waste
local warnPuncture					= mod:Warning({type = "cast", spellId = 1215411, color = 2, legacyOption = "announce1215411cast"})
local warnSledgehammer				= mod:Warning({type = "stack", spellId = 299438, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce299438stack"})--Pistonhead Scrapper
local warnRippingSlash				= mod:Warning({type = "stack", spellId = 299474, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce299474stack"})--Saurolisk Bonenipper
local warnNanoslicer				= mod:Warning({type = "stack", spellId = 299502, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce299502stack"})--Mechagon Trooper
local warnChainblade				= mod:Warning({type = "stack", spellId = 293670, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce293670stack"})--Workshop Defender
local warnShrunk					= mod:Warning({type = "target", spellId = 284219, color = 0, noFilter = true, legacyOption = "announce284219target"})
local FieryJaws						= mod:Warning({type = "target", spellId = 1217819, color = 1, optionDefault = false, optionVersion = 2, noFilter = true, legacyOption = "announce1217819target2"})--(S2 confirmed). Spammy so off by default
local warnCorrosiveGunk				= mod:Warning({type = "spell", spellId = 1215412, color = 1, legacyOption = "announce1215412spell"})--(S2 confirmed)

--Special Warnings
local warnMegaDrill				= mod:Warning({type = "spell", spellId = 1215409, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1215409spell"})--Waste Processing Unit (294324 old version) (S2 confirmed, "aesoon")
local warnProcessWaste			= mod:Warning({type = "spell", spellId = 294290, color = 1, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn294290spell"})--Waste Processing Unit
local warnShockCoil				= mod:Warning({type = "spell", spellId = 300207, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn300207spell"})--Weaponized Crawler
local warnShortOut				= mod:Warning({type = "spell", spellId = 297128, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn297128spell"})--(S2 confirmed, "aesoon")
local warnSlimewave				= mod:Warning({type = "dodge", spellId = 300777, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn300777dodge"})--Slime Elemental
local warnScrapCannon			= mod:Warning({type = "dodge", spellId = 300188, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn300188dodge"})--Weaponized Crawler
local yellScrapCannon				= mod:NewYell(300188)--Weaponized Crawler
local warnBORK					= mod:Warning({type = "dodge", spellId = 299475, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn299475dodge"})--Scraphound
local yellBORK						= mod:NewYell(299475)--Scraphound
local warnShockwave				= mod:Warning({type = "dodge", spellId = 300424, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn300424dodge"})--Scrapbone Bully
local warnRapidFire				= mod:Warning({type = "dodge", spellId = 301667, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn301667dodge"})--Mechagon Cavalry
local warnRocketBarrage			= mod:Warning({type = "dodge", spellId = 294103, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn294103dodge"})--Rocket Tonk
local warnSonicPulse			= mod:Warning({type = "dodge", spellId = 293986, color = 2, special = true, voiceVersion = 2, voice = "farfromline", legacyOption = "SpecWarn293986dodge"})--Blastatron X-80/Spider Tank (S2 confirmed, "farfromline")
--local warnLaunchHERockets		= mod:Warning({type = "dodge", spellId = 294015, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn294015dodge"})--Blastatron X-80/Spider Tank (S2 confirmed, but not logged, passive 4 second repeater)
local warnCapacitorDischarge	= mod:Warning({type = "dodge", spellId = 295169, color = 3, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn295169dodge"})--Blastatron X-80 (S2 confirmed, "watchstep")
local warnConsume				= mod:Warning({type = "run", spellId = 300687, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn300687run"})--Toxic Monstrosity
local warnGyroScrap				= mod:Warning({type = "run", spellId = 300159, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn300159run"})--Heavy Scrapbot
local warnShrinkYou				= mod:Warning({type = "you", spellId = 284219, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn284219you"})
local yellShrunk					= mod:NewShortYell(284219)--Shrunk will just say with white letters
local yellShrunkRepeater			= mod:NewPlayerRepeatYell(284219)
local warnShieldGenerator		= mod:Warning({type = "move", spellId = 293683, color = 1, special = true, voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn293683move"})
local warnSlimeBolt				= mod:Warning({type = "interrupt", spellId = 300764, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300764interrupt"})--Slime Elemental
local warnSuffocatingSmog		= mod:Warning({type = "interrupt", spellId = 300650, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300650interrupt"})--Toxic Lurker
local warnRepairProtocol		= mod:Warning({type = "interrupt", spellId = 300171, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300171interrupt"})--Heavy Scrapbot
local warnRepair				= mod:Warning({type = "interrupt", spellId = 300087, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300087interrupt"})--Pistonhead Mechanic
local warnEnrage				= mod:Warning({type = "interrupt", spellId = 300414, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300414interrupt"})--Scrapbone Grinder/Scrapbone Bully
local warnStoneskin				= mod:Warning({type = "interrupt", spellId = 300514, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300514interrupt"})--Scrapbone Shaman
local warnGraspingHex			= mod:Warning({type = "interrupt", spellId = 300436, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn300436interrupt"})--Scrapbone Shaman
local warnEnlarge				= mod:Warning({type = "interrupt", spellId = 301629, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn301629interrupt"})--Mechagon Renormalizer
local warnShrink				= mod:Warning({type = "interrupt", spellId = 284219, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn284219interrupt"})--Mechagon Renormalizer
local warnDetonate				= mod:Warning({type = "interrupt", spellId = 301088, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn301088interrupt"})--Bomb Tonk (High Prio) (S2 confirmed, "kickcast")
local warnTuneUp				= mod:Warning({type = "interrupt", spellId = 293729, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn293729interrupt"})
local warnGigaWallop			= mod:Warning({type = "interrupt", spellId = 293827, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn293827interrupt"})--No cooldown, so no nampelate timer (S2 confirmed, "kickcast")
local warnSuffocatingSmogDispel	= mod:Warning({type = "dispel", spellId = 300650, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn300650dispel"})--Toxic Lurker
local warnOverclockDispel		= mod:Warning({type = "dispel", spellId = 293930, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn293930dispel"})--Pistonhead Mechanic/Mechagon Mechanic
local warnEnlargeDispel			= mod:Warning({type = "dispel", spellId = 301629, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn301629dispel"})--Mechagon Renormalizer
local warnDefensiveCounter		= mod:Warning({type = "dispel", spellId = 297133, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn297133dispel"})--Anodized Coilbearer/Defense Bot Mk III
--local warnShrinkDispel		= mod:Warning({type = "dispel", spellId = 284219, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn284219dispel"})--Mechagon Renormalizer
--local warnFlamingRefuseDispel	= mod:Warning({type = "dispel", spellId = 294180, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn294180dispel"})--Junkyard D.0.G. (Likely Deprecated)
local warnArcingZap				= mod:Warning({type = "dispel", spellId = 294195, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn294195dispel"})--Defense Bot Mk I/Defense Bot Mk III (S2 confirmed)
local warnEnrageDispel			= mod:Warning({type = "dispel", spellId = 300414, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn300414dispel"})--Scrapbone Grinder/Scrapbone Bully
--local warnRiotShield			= mod:Warning({type = "reflect", spellId = 258317, color = 1, special = true, optionDefault = "CasterDps", voiceVersion = 2})

local timerConsumeCD				= mod:NewCDNPTimer(20, 300687, nil, nil, nil, 2)--Toxic Monstrosity. 20 second based on guide, not actual log. might need fixing
local timerDetonateCD				= mod:NewCDPNPTimer(22.5, 301088, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Small sample
local timerMegaDrillCD				= mod:NewCDNPTimer(23.4, 1215409, nil, nil, nil, 2)
local timerFieryJawsCD				= mod:NewCDNPTimer(18.4, 1217819, nil, nil, nil, 3)--18.4-21.9
local timerSonicPulseCD				= mod:NewCDNPTimer(13.3, 293986, nil, nil, nil, 3)--6.0 for Blastatron X-80, 13.3 for Spider Tank
local timerCapacitorDischargeCD		= mod:NewCDNPTimer(27.9, 295169, nil, nil, nil, 3)
local timerShieldGeneratorCD		= mod:NewCDNPTimer(21.9, 293683, nil, nil, nil, 5)
local timerTuneUpCD					= mod:NewCDNPTimer(20.6, 293729, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerRocketBarrageCD			= mod:NewCDNPTimer(16.6, 294103, nil, nil, nil, 3)
local timerFlyingPeckCD				= mod:NewCDNPTimer(15.8, 294073, nil, nil, nil, 5)
local timerPunctureCD				= mod:NewCDNPTimer(19.3, 1215411, nil, nil, nil, 5)
local timerCorrosiveGunkCD			= mod:NewCDNPTimer(20.1, 1215412, nil, nil, nil, 2)
local timerSquirrelCD				= mod:NewCDNPTimer(14.6, 293854, nil, nil, nil, 1)
local timerArcingZapCD				= mod:NewCDNPTimer(20.9, 294195, nil, nil, nil, 5)
local timerShortOutCD				= mod:NewCDNPTimer(26.7, 297128, nil, nil, nil, 2)
local timerOverclockCD				= mod:NewCDNPTimer(15, 293930, nil, nil, nil, 5)--15-20.6

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 GTFO

local function shrunkYellRepeater(self)
	yellShrunkRepeater:Yell()
	self:Schedule(2, shrunkYellRepeater, self)
end

function mod:Scraptarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") and self:AntiSpam(4, 6, targetname) then
		yellScrapCannon:Yell()
	end
end

function mod:BORKtarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") and self:AntiSpam(4, 6, targetname) then
		yellBORK:Yell()
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 300687 and self:IsValidWarning(args.sourceGUID) then
		if self:AntiSpam(3, 1) then
			warnConsume:Show()
			warnConsume:Play("justrun")
		end
		timerConsumeCD:Start(20, args.sourceGUID)
	elseif spellId == 300159 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 1) then
		warnGyroScrap:Show()
		warnGyroScrap:Play("justrun")
	elseif spellId == 300777 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 2) then
		warnSlimewave:Show()
		warnSlimewave:Play("chargemove")
	elseif spellId == 300764 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSlimeBolt:Show(args.sourceName)
		warnSlimeBolt:Play("kickcast")
	elseif spellId == 300650 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSuffocatingSmog:Show(args.sourceName)
		warnSuffocatingSmog:Play("kickcast")
	elseif spellId == 300171 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRepairProtocol:Show(args.sourceName)
		warnRepairProtocol:Play("kickcast")
	elseif spellId == 300087 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRepair:Show(args.sourceName)
		warnRepair:Play("kickcast")
	elseif spellId == 300414 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnEnrage:Show(args.sourceName)
		warnEnrage:Play("kickcast")
	elseif spellId == 300514 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnStoneskin:Show(args.sourceName)
		warnStoneskin:Play("kickcast")
	elseif spellId == 300436 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnGraspingHex:Show(args.sourceName)
		warnGraspingHex:Play("kickcast")
	elseif spellId == 301629 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnEnlarge:Show(args.sourceName)
		warnEnlarge:Play("kickcast")
	elseif spellId == 293827 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnGigaWallop:Show(args.sourceName)
		warnGigaWallop:Play("kickcast")
	elseif spellId == 284219 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnShrink:Show(args.sourceName)
		warnShrink:Play("kickcast")
	elseif spellId == 301088 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDetonate:Show(args.sourceName)
			warnDetonate:Play("kickcast")
		end
	elseif spellId == 300177 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 6) then
		warnExhaust:Show()
	elseif spellId == 300188 and self:IsValidWarning(args.sourceGUID) then
		if self:AntiSpam(3, 2) then
			warnScrapCannon:Show()
			warnScrapCannon:Play("frontal")
		end
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "Scraptarget", 0.1, 8)
	elseif spellId == 299475 and self:IsValidWarning(args.sourceGUID) then
		if self:AntiSpam(3, 2) then
			warnBORK:Show()
			warnBORK:Play("frontal")
		end
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "BORKtarget", 0.1, 8)
	elseif spellId == 300424 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 2) then
		warnShockwave:Show()
		warnShockwave:Play("frontal")
	elseif spellId == 300207 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 4) then
		warnShockCoil:Show()
		warnShockCoil:Play("aesoon")
	elseif spellId == 301681 and self:AntiSpam(3, 6) then
		warnCharge:Show()
	elseif spellId == 301667 and self:AntiSpam(3, 2) then
		warnRapidFire:Show()
		warnRapidFire:Play("frontal")--Or watchstep?
	elseif spellId == 1215409 then
		timerMegaDrillCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnMegaDrill:Show()
			warnMegaDrill:Play("aesoon")
		end
	elseif spellId == 294290 and self:AntiSpam(3, 5) then
		warnProcessWaste:Show()
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnProcessWaste:Play("defensive")
		else
			warnProcessWaste:Play("frontal")
		end
	elseif spellId == 294349 and self:AntiSpam(5, 4) then
		warnVolatileWaste:Show()
	elseif spellId == 293986 then
		local cid = self:GetCIDFromGUID(args.sourceGUID)
		local timer = (cid == 144296) and 13.3 or 6.0
		timerSonicPulseCD:Start(timer, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnSonicPulse:Show()
			warnSonicPulse:Play("farfromline")
		end
	elseif spellId == 1215411 then
		timerPunctureCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnPuncture:Show()
		end
	elseif spellId == 1215412 then
		if self:AntiSpam(3, 6) then
			warnCorrosiveGunk:Show()
		end
	elseif spellId == 297128 then
		timerShortOutCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnShortOut:Show()
			warnShortOut:Play("aesoon")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 299525 and self:AntiSpam(3, 2) then
		warnScrapGrenade:Show()--SUCCESS, because this needs to be dodged when it hits ground, not when it's traveling toward a target that's moving
	--elseif spellId == 294015 and self:AntiSpam(3, 2) then
	--	warnLaunchHERockets:Show()
	--	warnLaunchHERockets:Play("watchstep")
	elseif spellId == 295169 then
		timerCapacitorDischargeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnCapacitorDischarge:Show()
			warnCapacitorDischarge:Play("watchstep")
		end
	elseif spellId == 301088 then
		timerDetonateCD:Start(22.5, args.sourceGUID)
	elseif spellId == 1217819 then
		timerFieryJawsCD:Start(nil, args.sourceGUID)
		FieryJaws:Show(args.destName)
	elseif spellId == 293683 then
		timerShieldGeneratorCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnShieldGenerator:Show()
			warnShieldGenerator:Play("moveboss")
		end
	elseif spellId == 293729 then
		timerTuneUpCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTuneUp:Show(args.sourceName)
			warnTuneUp:Play("kickcast")
		end
	elseif spellId == 294103 then
		timerRocketBarrageCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRocketBarrage:Show()
			warnRocketBarrage:Play("watchstep")
		end
	elseif spellId == 294073 then--Other spellids are just duplicate events, not needed
		timerFlyingPeckCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnFlyingPeck:Show()
		end
	elseif spellId == 1215412 then
		timerCorrosiveGunkCD:Start(nil, args.sourceGUID)
	elseif spellId == 293854 then
		timerSquirrelCD:Start(nil, args.sourceGUID)
		warnSquirrel:Show()--no antispam FOR NOW
	elseif spellId == 294195 then
		timerArcingZapCD:Start(nil, args.sourceGUID)
	elseif spellId == 293930 and self:AntiSpam(3, args.sourceGUID) then--Mob fires 2 success events per cast
		timerOverclockCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 301088 then
		timerDetonateCD:Start(22.5, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 300650 and args:IsDestTypePlayer() and self:CheckDispelFilter("disease") and self:AntiSpam(5, 3) then
		warnSuffocatingSmogDispel:Show(args.destName)
		warnSuffocatingSmogDispel:Play("helpdispel")
	elseif (spellId == 299588 or spellId == 293930) and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
		warnOverclockDispel:Show(args.destName)
		warnOverclockDispel:Play("helpdispel")
	elseif spellId == 301629 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
		warnEnlargeDispel:Show(args.destName)
		warnEnlargeDispel:Play("helpdispel")
	elseif (spellId == 303941 or spellId == 297133) and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
		warnDefensiveCounter:Show(args.destName)
		warnDefensiveCounter:Play("helpdispel")
	elseif spellId == 300414 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
		warnEnrageDispel:Show(args.destName)
		warnEnrageDispel:Play("enrage")
	elseif spellId == 284219 then
		if args:IsPlayer() then
			warnShrinkYou:Show()
			warnShrinkYou:Play("targetyou")
			yellShrunk:Yell()
			if self:IsMythic() then--Only repeat yell on mythic and mythic+
				self:Unschedule(shrunkYellRepeater)
				self:Schedule(2, shrunkYellRepeater, self)
			end
--		elseif (warnShrinkDispel.option and self.Options[warnShrinkDispel.option]) and self:CheckDispelFilter() then
--			warnShrinkDispel:Show(args.destName)
--			warnShrinkDispel:Play("helpdispel")
		else
			warnShrunk:Show(args.destName)
		end
	--elseif spellId == 294180 and self:CheckDispelFilter("magic") then
	--	warnFlamingRefuseDispel:Show(args.destName)
	--	warnFlamingRefuseDispel:Play("helpdispel")
	elseif spellId == 294195 and self:CheckDispelFilter("magic") then
		warnArcingZap:CombinedShow(1, args.destName)
		warnArcingZap:ScheduleVoice(1, "helpdispel")
	end
end

function mod:SPELL_AURA_APPLIED_DOSE(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 299438 and args:IsDestTypePlayer() then
		local amount = args.amount or 1
		if (amount >= 3) and self:AntiSpam(3, 5) then
			warnSledgehammer:Show(args.destName, amount)
		end
	elseif spellId == 299474 then
		local amount = args.amount or 1
		if (amount >= 3) and self:AntiSpam(3, 5) then
			warnRippingSlash:Show(args.destName, amount)
		end
	elseif spellId == 299502 then
		local amount = args.amount or 1
		if (amount >= 3) and self:AntiSpam(3, 5) then
			warnNanoslicer:Show(args.destName, amount)
		end
	elseif spellId == 293670 then
		local amount = args.amount or 1
		if (amount >= 3) and self:AntiSpam(3, 5) then
			warnChainblade:Show(args.destName, amount)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 284219 then
		if args:IsPlayer() then
			self:Unschedule(shrunkYellRepeater)
		end
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 154744 or cid == 154758 or cid == 150168 then--Toxic Monstrosity
		timerConsumeCD:Stop(args.destGUID)
	elseif cid == 151657 then--Bomb Tonk
		timerDetonateCD:Stop(args.destGUID)
	elseif cid == 144293 then--Waste Processing Unit
		timerMegaDrillCD:Stop(args.destGUID)
		timerPunctureCD:Stop(args.destGUID)
	elseif cid == 151773 then--Junkyard D.0.G.
		timerFieryJawsCD:Stop(args.destGUID)
	elseif cid == 144296 then--Spider Tank
		timerSonicPulseCD:Stop(args.destGUID)
	elseif cid == 151476 then--Blastatron X-80
		timerSonicPulseCD:Stop(args.destGUID)
		timerCapacitorDischargeCD:Stop(args.destGUID)
	elseif cid == 144299 then--Workshop Defender
		timerShieldGeneratorCD:Stop(args.destGUID)
	elseif cid == 144295 then--Mechagon Mechanic
		timerTuneUpCD:Stop(args.destGUID)
		timerOverclockCD:Stop(args.destGUID)
	elseif cid == 151659 then--Rocket Tonk
		timerRocketBarrageCD:Stop(args.destGUID)
	elseif cid == 151658 then--Strider Tonk
		timerFlyingPeckCD:Stop(args.destGUID)
	elseif cid == 236033 then--Metal Gunk
		timerCorrosiveGunkCD:Stop(args.destGUID)
	elseif cid == 144294 then--Mechagon Tinkerer
		timerSquirrelCD:Stop(args.destGUID)
	elseif cid == 144298 or cid == 151649 then--Defense Bot Mk3 and Mk1
		timerArcingZapCD:Stop(args.destGUID)
		if cid == 144298 then--Mk3 only
			timerShortOutCD:Stop(args.destGUID)
		end
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 154744 then--Toxic Monstrosity
--		timerConsumeCD:Start(20-delay, guid)
	elseif cid == 151657 then--Bomb Tonk
		timerDetonateCD:Start(9.8-delay, guid)
	elseif cid == 144293 then--Waste Processing Unit
		timerPunctureCD:Start(7.1-delay, guid)
		timerMegaDrillCD:Start(13.1-delay, guid)
	elseif cid == 151773 then--Junkyard D.0.G.
		timerFieryJawsCD:Start(8.4-delay, guid)
	elseif cid == 144296 then--Spider Tank
		timerSonicPulseCD:Start(5.1-delay, guid)
	elseif cid == 151476 then--Blastatron X-80
		--timerSonicPulseCD:Start(1.2-delay, guid)--Not worth showing a 1.2 timer
		timerCapacitorDischargeCD:Start(17.8-delay, guid)
--	elseif cid == 144299 then--Workshop Defender
--		timerShieldGeneratorCD:Start(13.2-delay, guid)--Used instantly on engage now
	elseif cid == 151659 then--Rocket Tonk
		timerRocketBarrageCD:Start(3.2-delay, guid)
	elseif cid == 144295 then--Mechagon Mechanic
	--	timerTuneUpCD:Start(10-delay, guid)--IFFY, heals usually don't get cast until healthholds THEN go on cooldown
		timerOverclockCD:Start(8-delay, guid)
	elseif cid == 151658 then--Strider Tonk
		timerFlyingPeckCD:Start(8.5-delay, guid)
	elseif cid == 236033 then--Metal Gunk
		timerCorrosiveGunkCD:Start(11-delay, guid)
	elseif cid == 144294 then--Mechagon Tinkerer
		timerSquirrelCD:Start(4.7-delay, guid)
	elseif cid == 144298 or cid == 151649 then--Defense Bot Mk1 and Mk3
		--timerArcingZapCD:Start(9.5-delay, guid)--Used on engage now
		if cid == 144298 then--Mk3 only
			timerShortOutCD:Start(10.7-delay, guid)
		end
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end
