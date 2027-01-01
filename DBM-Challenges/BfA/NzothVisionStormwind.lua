local mod	= DBM:NewMod("d1993", "DBM-Challenges", 2)--1993 Stormwind 1995 Org
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:RegisterCombat("scenario", 2213, 2827)
mod:RegisterZoneCombat(2827)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 308278 309819 309648 298691 308669 308366 308406 311456 296911 296537 308481 308575 298033 308375 309882 309671 308305 311399 297315 308998 308265 296669 307870 296718 1231047 1223112 308801",
	"SPELL_AURA_APPLIED 311390 315385 311641 308380 308366 308265 308998",--316481
	"SPELL_AURA_APPLIED_DOSE 311390",
	"SPELL_AURA_REMOVED 308998 298033",
	"SPELL_CAST_SUCCESS 309035 1223112 1223111 308308 308865 298033",
	"SPELL_PERIODIC_DAMAGE 312121 296674 308807 313303",
	"SPELL_PERIODIC_MISSED 312121 296674 308807 313303",
	"SPELL_INTERRUPT",
	"UNIT_DIED",
	"ENCOUNTER_START",
	"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
	"UNIT_SPELLCAST_INTERRUPTED_UNFILTERED",
	"UNIT_AURA player",
	"UNIT_POWER_UPDATE player"
)

--TODO, maybe add https://ptr.wowhead.com/spell=292021/madness-leaden-foot#see-also-other affix? just depends on warning to stop moving can be counter to a stacked affix
--TODO, see if target scanning will work on Entropic Leap
--TODO, Brutal Smash CD is a prioroty but needs more data
--TODO, Touch of the Abyss CD is prioirty but needs more data
--TODO, mental assault CD? also needs more data
--NOTE: Alleria does not have RP timer because it has early termination based on proximity. Full rp is 14.4 seconds, but she'll end it early if you're in melee range (takes about 2 sec to trigger)
--General
local warnSanity				= mod:Warning({type = "count", spellId = 307831, color = 2, legacyOption = "announce307831count"})
local warnSanityOrb				= mod:Warning({type = "cast", spellId = 307870, color = 0, legacyOption = "announce307870cast"})
local warnGiftoftheTitans		= mod:Warning({type = "spell", spellId = 313698, color = 0, legacyOption = "announce313698spell"})
local warnScorchedFeet			= mod:Warning({type = "spell", spellId = 315385, color = 3, legacyOption = "announce315385spell"})
--Extra Abilities (used by main boss and the area LTs)
local warnTaintedPolymorph		= mod:Warning({type = "cast", spellId = 309648, color = 2, legacyOption = "announce309648cast"})
local warnEntropicMissiles		= mod:Warning({type = "spell", spellId = 309373, color = 2, legacyOption = "announce309373spell"})
local warnExplosiveOrdnance		= mod:Warning({type = "spell", spellId = 305672, color = 2, legacyOption = "announce305672spell"})
local warnSeekAndDestroy		= mod:Warning({type = "spell", spellId = 311570, color = 2, legacyOption = "announce311570spell"})
local warnSummonEyeofChaos		= mod:Warning({type = "spell", spellId = 308681, color = 1, legacyOption = "announce308681spell"})
local warnCorruptedBlight		= mod:Warning({type = "cast", spellId = 308265, color = 2, legacyOption = "announce308265cast"})
local warnLurkingAppendage		= mod:Warning({type = "cast", spellId = 296669, color = 2, legacyOption = "announce296669cast"})
--Other notable abilities by mini bosses/trash
local warnEntropicLeap			= mod:Warning({type = "cast", spellId = 308406, color = 2, legacyOption = "announce308406cast"})
local warnConvert				= mod:Warning({type = "target", spellId = 308380, color = 2, noFilter = true, legacyOption = "announce308380target"})
local warnImprovedMorale		= mod:Warning({type = "target", spellId = 308998, color = 2, noFilter = true, legacyOption = "announce308998target"})
local warnTouchoftheAbyss		= mod:Warning({type = "cast", spellId = 298033, color = 3, legacyOption = "announce298033cast"})
local warnViciousSlice			= mod:Warning({type = "spell", spellId = 1223111, color = 2, legacyOption = "announce1223111spell"})
local warnTwistedSummons		= mod:Warning({type = "spell", spellId = 308865, color = 2, legacyOption = "announce308865spell"})

--General (GTFOs and Affixes)
local warnSanityLow			= mod:Warning({type = "count", spellId = 307831, color = 1, special = true, optionVersion = 2, voiceVersion = 10, voice = "lowsanity", legacyOption = "SpecWarn307831count"})
local warnGTFO				= mod:Warning({type = "gtfo", spellId = 312121, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn312121gtfo"})
local warnEntomophobia		= mod:Warning({type = "jump", spellId = 311389, color = 1, special = true, voiceVersion = 6, voice = "keepjump", legacyOption = "SpecWarn311389jump"})
--local warnHauntingShadows	= mod:Warning({type = "dodge", spellId = 306545, color = 1, special = true, optionDefault = false, optionVersion = 4, voiceVersion = 2})
local warnScorchedFeetYou		= mod:Warning({type = "you", spellId = 315385, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn315385you2"})
local yellScorchedFeet			= mod:NewYell(315385, nil, false, 2)
--local warnSplitPersonality	= mod:Warning({type = "you", spellId = 316481, color = 1, special = true, voiceVersion = 2})
local warnWaveringWill		= mod:Warning({type = "reflect", spellId = 311641, color = 1, special = true, optionDefault = "false", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn311641reflect"})--Off by default, it's only 5%, but that might matter to some classes
--Alleria Windrunner
local warnDarkenedSky		= mod:Warning({type = "dodge", spellId = 308278, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn308278dodge"})
local warnVoidEruption		= mod:Warning({type = "moveto", spellId = 309819, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn309819moveto"})
--Extra Abilities (used by Alleria and the area LTs)
local warnChainsofServitude	= mod:Warning({type = "run", spellId = 298691, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn298691run"})--Health based, no CD. 66% and 33% on LT and 50% on alleria
local warnDarkGaze			= mod:Warning({type = "lookaway", spellId = 308669, color = 2, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "turnaway", legacyOption = "SpecWarn308669lookaway2"})
local warnForgeBreath		= mod:Warning({type = "dodge", spellId = 309671, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn309671dodge"})
local warnTaintedPolymorphInterrupt	= mod:Warning({type = "interrupt", spellId = 309648, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn309648interrupt"})
--Other notable abilities by mini bosses/trash
local warnAgonizingTorment	= mod:Warning({type = "interrupt", spellId = 308366, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn308366interrupt"})
local warnEntropicMissilesInterrupt	= mod:Warning({type = "interrupt", spellId = 309035, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn309035interrupt"})
local warnMentalAssault		= mod:Warning({type = "interrupt", spellId = 296537, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn296537interrupt"})
local warnShadowShift		= mod:Warning({type = "interrupt", spellId = 308575, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn308575interrupt"})
local warnTouchoftheAbyssInterrupt	= mod:Warning({type = "interrupt", spellId = 298033, color = 3, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn298033interrupt2"})
local warnPsychicScream		= mod:Warning({type = "interrupt", spellId = 308375, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn308375interrupt"})
local warnImproveMorale		= mod:Warning({type = "interrupt", spellId = 308998, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn308998interrupt"})--possibly 9.7 CD
local warnVoidBuffet		= mod:Warning({type = "interrupt", spellId = 297315, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn297315interrupt"})
local warnBladeFlourish		= mod:Warning({type = "run", spellId = 311399, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn311399run"})
local warnRoaringBlast		= mod:Warning({type = "dodge", spellId = 311456, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn311456dodge"})
local warnChaosBreath		= mod:Warning({type = "dodge", spellId = 296911, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn296911dodge"})
local warnAgonizingTormentD	= mod:Warning({type = "dispel", spellId = 308366, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn308366dispel"})
local warnCorruptedBlightDispel	= mod:Warning({type = "dispel", spellId = 308265, color = 1, special = true, optionDefault = "RemoveDisease", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn308265dispel2"})
local warnBlightEruption	= mod:Warning({type = "moveaway", spellId = 308305, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn308305moveaway"})
local yellBlightEruption		= mod:NewYell(308305)
local warnRiftStrike		= mod:Warning({type = "dodge", spellId = 308481, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn308481dodge"})
local warnDarkSmash			= mod:Warning({type = "dodge", spellId = 296718, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn296718dodge"})
local warnBrutalSmash		= mod:Warning({type = "dodge", spellId = 309882, color = 2, special = true, voiceVersion = 2, voice = "frontal", legacyOption = "SpecWarn309882dodge"})
local warnRainofFire		= mod:Warning({type = "dodge", spellId = 308801, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn308801dodge"})
--Hogger
local warnMaddeningCall		= mod:Warning({type = "interrupt", spellId = 1223112, color = 3, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1223112interrupt2"})

--General
local timerGiftoftheTitan		= mod:NewBuffFadesTimer(20, 313698, nil, nil, nil, 5)
--Affixes/Masks
local timerDarkImaginationCD	= mod:NewCDTimer(60, 315976, nil, nil, nil, 1, 296733)
--Alleria Windrunner
local timerDarkenedSkyCD		= mod:NewCDTimer(13.3, 308278, nil, nil, nil, 3)
local timerVoidEruptionCD		= mod:NewVarTimer("v27.9-31.6", 309819, nil, nil, nil, 2)
local timerVoidEruption			= mod:NewCastTimer(7, 309819, nil, nil, nil, 5)
--Extra Abilities (used by Alleria and the area LTs)
local timerTaintedPolymorphCD	= mod:NewVarTimer("v22.3-30.4", 309648, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--22.3-30.4 on alleria, unknown on LT without way more data
local timerExplosiveOrdnanceCD	= mod:NewVarTimer("v20.6-29.1", 305672, nil, nil, nil, 3)--20-29.1 on alleria, 12.1 on LT
local timerForgeBreathCD		= mod:NewCDTimer(13.3, 309671, nil, nil, nil, 3)--13.3-14.6
local timerEntropicMissilesCD	= mod:NewCDTimer(10.1, 309035, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--10.1-17.1
--Other notable abilities for trash
local timerEntropicLeapCD		= mod:NewCDTimer(10.1, 308406, nil, nil, nil, 3, nil, nil, nil, nil, nil, nil, nil, nil, nil, true)--Priority CD--Unknown recast time, even with 8 masks this guy usually doesn't live long enough to cast it again
local timerTouchoftheAbyssCD	= mod:NewCDPNPTimer(12, 298033, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Insuffiicent data
local timerTouchoftheAbyss		= mod:NewCastNPTimer(2, 298033, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBladeFlourishCD		= mod:NewCDTimer(14.6, 311399, nil, nil, nil, 3, nil, nil, nil, nil, nil, nil, nil, nil, nil, true)--Priority CD / 14.6-15.8
local timerRoaringBlastCD		= mod:NewCDTimer(17, 311456, nil, nil, nil, 3)
local timerDarkSmashCD			= mod:NewCDNPTimer(7.3, 296718, nil, nil, nil, 3)
local timerMaddeningCallCD		= mod:NewCDNPTimer(20.7, 1223112, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Insufficient Data to determine if it goes on CD on cast or cast finish/interrupt
local timerViciousSliceCD		= mod:NewCDNPTimer(10.9, 1223111, nil, nil, nil, 5)
local timerPiercingShotCD		= mod:NewCDNPTimer(12.1, 308308, nil, nil, nil, 3)--12.1-13.4
local timerRiftStrikeCD			= mod:NewCDNPTimer(14.6, 308481, nil, nil, nil, 3)
local timerChaosBreathCD		= mod:NewCDTimer(13.4, 296911, nil, nil, nil, 3, nil, nil, nil, nil, nil, nil, nil, nil, nil, true)--Priority CD / 13.4-14.6
local timerRainofFireCD			= mod:NewCDTimer(10.9, 308801, nil, nil, nil, 3)--10.9-13
local timerTwistedSummonsCD		= mod:NewCDTimer(16.6, 308865, nil, nil, nil, 1)

mod:AddInfoFrameOption(307831, true)
mod:AddNamePlateOption("NPAuraOnMorale", 308998)

--Antispam 1: Boss throttles, 2: GTFOs, 3: Dodge stuff on ground. 4: Face Away/special action. 5: Dodge Shockwaves

local playerName = UnitName("player")
mod.vb.TherumCleared = false
mod.vb.UmbricCleared = false
local warnedGUIDs = {}
local lastSanity = 1000

function mod:OnCombatStart(delay)
	self.vb.TherumCleared = false
	self.vb.UmbricCleared = false
	table.wipe(warnedGUIDs)
	lastSanity = 1000
	if self.Options.NPAuraOnMorale then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
	end
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(DBM:GetSpellName(307831))
		DBM.InfoFrame:Show(5, "playerpower", 1, ALTERNATE_POWER_INDEX, nil, nil, 2)--Sorting lowest to highest
	end
end

function mod:OnCombatEnd()
	table.wipe(warnedGUIDs)
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
	if self.Options.NPAuraOnMorale then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, self.Options.NPAuraOnMorale, self.Options.CVAR1)--isGUID, unit, spellId, texture, force, isHostile, isFriendly
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 308278 then
		warnDarkenedSky:Show()
		warnDarkenedSky:Play("watchstep")
		timerDarkenedSkyCD:Start()
	elseif spellId == 309819 then
		warnVoidEruption:Show(DBM_COMMON_L.BREAK_LOS)
		warnVoidEruption:Play("findshelter")
		timerVoidEruptionCD:Start()
		timerVoidEruption:Start()
	elseif spellId == 309648 then
		if (warnTaintedPolymorphInterrupt.option and self.Options[warnTaintedPolymorphInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTaintedPolymorphInterrupt:Show(args.sourceName)
			warnTaintedPolymorphInterrupt:Play("kickcast")
		else
			warnTaintedPolymorph:Show()
		end
		if args:GetSrcCreatureID() == 233675 then--Alleria
			timerTaintedPolymorphCD:Start()--too dirty right now to do LTs timer due to his phases delaying his casts
		end
	elseif spellId == 298691 then
		warnChainsofServitude:Show()
		warnChainsofServitude:Play("justrun")
	elseif spellId == 308669 and self:AntiSpam(5, 4) then
		warnDarkGaze:Show(args.sourceName)
		warnDarkGaze:Play("turnaway")
	elseif spellId == 308366 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnAgonizingTorment:Show(args.sourceName)
		warnAgonizingTorment:Play("kickcast")
	elseif spellId == 296537 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnMentalAssault:Show(args.sourceName)
		warnMentalAssault:Play("kickcast")
	elseif spellId == 308575 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnShadowShift:Show(args.sourceName)
		warnShadowShift:Play("kickcast")
	elseif spellId == 308375 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnPsychicScream:Show(args.sourceName)
		warnPsychicScream:Play("kickcast")
	elseif spellId == 297315 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnVoidBuffet:Show(args.sourceName)
		warnVoidBuffet:Play("kickcast")
	elseif (spellId == 308998 or spellId == 1231047) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnImproveMorale:Show(args.sourceName)
		warnImproveMorale:Play("kickcast")
	elseif spellId == 298033 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTouchoftheAbyssInterrupt:Show(args.sourceName)
			warnTouchoftheAbyssInterrupt:Play("kickcast")
		else
			warnTouchoftheAbyss:Show()
		end
		timerTouchoftheAbyss:Start(nil, args.sourceGUID)
	elseif spellId == 308406 then
		warnEntropicLeap:Show()
		timerEntropicLeapCD:Start(30, args.sourceGUID)--Placeholder number so we can at least trigger refresh alert on first cast if we need to
	elseif spellId == 311456 then
		timerRoaringBlastCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnRoaringBlast:Show()
			warnRoaringBlast:Play("frontal")
		end
	elseif spellId == 296911 then
		timerChaosBreathCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnChaosBreath:Show()
			warnChaosBreath:Play("frontal")
		end
	elseif spellId == 309671 and self:AntiSpam(3, 5) then
		warnForgeBreath:Show()
		warnForgeBreath:Play("frontal")
		timerForgeBreathCD:Start()
	elseif spellId == 308481 then
		timerRiftStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(5, 3) then
			warnRiftStrike:Show()
			warnRiftStrike:Play("watchstep")
		end
	elseif spellId == 309882 then
		if self:AntiSpam(3, 5) then
			warnBrutalSmash:Show()
			warnBrutalSmash:Play("frontal")
		end
	elseif spellId == 308305 and GetNumGroupMembers() > 1 and DBM:UnitDebuff("player", 308265) then
		warnBlightEruption:Show()
		warnBlightEruption:Play("runout")
		yellBlightEruption:Yell()
	elseif spellId == 311399 then
		warnBladeFlourish:Show()
		warnBladeFlourish:Play("justrun")
		timerBladeFlourishCD:Start(nil, args.sourceGUID)
	elseif spellId == 308265 then
		warnCorruptedBlight:Show()
	elseif spellId == 296669 then
		warnLurkingAppendage:Show()
	elseif spellId == 307870 then
		warnSanityOrb:Show()
	elseif spellId == 296718 then
		timerDarkSmashCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 3) then
			warnDarkSmash:Show()
			warnDarkSmash:Play("watchstep")
		end
	elseif spellId == 1223112 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMaddeningCall:Show(args.sourceName)
			warnMaddeningCall:Play("kickcast")
		end
		--timerMaddeningCallCD:Start(nil, args.sourceGUID)
	elseif spellId == 308801 then
		timerRainofFireCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 3) then
			warnRainofFire:Show()
			warnRainofFire:Play("watchstep")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 309035 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnEntropicMissilesInterrupt:Show(args.sourceName)
		warnEntropicMissilesInterrupt:Play("kickcast")
	elseif spellId == 1223112 then
		timerMaddeningCallCD:Start(17.7, args.sourceGUID)--20.7-3
	elseif spellId == 1223111 then
		warnViciousSlice:Show()
		timerViciousSliceCD:Start(nil, args.sourceGUID)
	elseif spellId == 308308 then
		timerPiercingShotCD:Start(nil, args.sourceGUID)
	elseif spellId == 308865 then
		warnTwistedSummons:Show()
		timerTwistedSummonsCD:Start(nil, args.sourceGUID)
	elseif spellId == 298033 then
		timerTouchoftheAbyssCD:Start(18.6, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if type(args.extraSpellId) == "number" and args.extraSpellId == 298033 then
		timerTouchoftheAbyss:Stop(args.destGUID)
		timerTouchoftheAbyssCD:Start(18.6, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 311390 and args:IsPlayer() then
		local amount = args.amount or 1
		if amount >= 4 then
			warnEntomophobia:Show()
			warnEntomophobia:Play("keepjump")
		end
	elseif spellId == 315385 and args:IsPlayer() then
		if warnScorchedFeetYou.option and self.Options[warnScorchedFeetYou.option] then
			warnScorchedFeetYou:Show()
			warnScorchedFeetYou:Play("targetyou")
		else
			warnScorchedFeet:Show()
		end
		if GetNumGroupMembers() > 1 then--Warn allies if in scenario with others
			yellScorchedFeet:Yell()
		end
--	elseif spellId == 316481 and args:IsPlayer() then
--		warnSplitPersonality:Show()
--		warnSplitPersonality:Play("targetyou")
	elseif spellId == 311641 and args:IsPlayer() then
		warnWaveringWill:Show(playerName)
		warnWaveringWill:Play("stopattack")
	elseif spellId == 308380 then
		warnConvert:Show(args.destName)
	elseif spellId == 308366 and self:CheckDispelFilter("curse") then
		warnAgonizingTormentD:Show(args.destName)
		warnAgonizingTormentD:Play("helpdispel")
	elseif spellId == 308265 then
		if self:CheckDispelFilter("disease") then
			warnCorruptedBlightDispel:Show(args.destName)
			warnCorruptedBlightDispel:Play("helpdispel")
		end
	elseif spellId == 308998 then
		warnImprovedMorale:CombinedShow(0.5, args.destName)
		if self.Options.NPAuraOnMorale then
			DBM.Nameplate:Show(true, args.destGUID, spellId, nil, 12)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 308998 then
		if self.Options.NPAuraOnMorale then
			DBM.Nameplate:Hide(true, args.destGUID, spellId)
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if (spellId == 296674 or spellId == 312121 or spellId == 308807 or spellId == 313303) and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 152718 or cid == 233675 then--Alleria Windrunner
		timerDarkenedSkyCD:Stop()
		timerVoidEruptionCD:Stop()
		timerTaintedPolymorphCD:Stop()
		timerExplosiveOrdnanceCD:Stop()
		DBM:EndCombat(self)
	elseif cid == 156577 or cid == 233679 then--Therum Deepforge
		timerExplosiveOrdnanceCD:Stop()
		timerForgeBreathCD:Stop()
		self.vb.TherumCleared = true
--	elseif cid == 153541 or cid == 233685 then--Slavemaster Ul'rok

--	elseif cid == 158157 or cid == 233684 then--Overlord Mathias Shaw

	elseif cid == 158035 or cid == 233681 then--Magister Umbric
		--timerTaintedPolymorphCD:Stop()
		timerEntropicMissilesCD:Stop()
		self.vb.UmbricCleared = true
	elseif cid == 156795 then--S.I. Informant (Unknownn variant ID for TWW)
		timerTouchoftheAbyss:Stop(args.destGUID)
		timerTouchoftheAbyssCD:Stop(args.destGUID)
	elseif cid == 156949 then--Armsmaster Terenson
		timerBladeFlourishCD:Stop(args.destGUID)
		timerRoaringBlastCD:Stop(args.destGUID)
	elseif cid == 152987 then
		timerDarkSmashCD:Stop(args.destGUID)
	elseif cid == 239437 then--Hogger
		timerMaddeningCallCD:Stop(args.destGUID)
		timerViciousSliceCD:Stop(args.destGUID)
	elseif cid == 158158 then--Forge-Guard Hurrul
		timerEntropicLeapCD:Stop(args.destGUID)
	elseif cid == 158092 then--Fallen Heartpiercer
		timerPiercingShotCD:Stop(args.destGUID)
	elseif cid == 158146 then--Fallen Riftwalker
		timerRiftStrikeCD:Stop(args.destGUID)
	elseif cid == 152939 then--Boundless Corruption
		timerChaosBreathCD:Stop(args.destGUID)
	elseif cid == 158371 then--Zardeth of the Black Claw
		timerRainofFireCD:Stop(args.destGUID)
		timerTwistedSummonsCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 156949 then--Armsmaster Terenson
		timerBladeFlourishCD:Start(3.7-delay, guid)
		timerRoaringBlastCD:Start(9.7-delay, guid)
--	elseif cid == 152987 then
--		timerDarkSmashCD:Start(10.8-delay, guid)
	elseif cid == 156795 then
		timerTouchoftheAbyssCD:Start(12-delay, guid)
	elseif (cid == 164189 or cid == 164188) and self:AntiSpam(5, 8) then--Horrific Fragment
		timerDarkImaginationCD:Start()
	elseif cid == 239437 then
		timerViciousSliceCD:Start(6-delay, guid)
		timerMaddeningCallCD:Start(10-delay, guid)
	elseif cid == 158158 then--Forge-Guard Hurrul
		timerEntropicLeapCD:Start(10-delay, guid)
	elseif cid == 158092 then--Fallen Heartpiercer
		timerPiercingShotCD:Start(6.6-delay, guid)--6.6-12 (could be even sooner or later too?)
	elseif cid == 158146 then--Fallen Riftwalker
		timerRiftStrikeCD:Start(4.8-delay, guid)
	elseif cid == 152939 then--Boundless Corruption
		timerChaosBreathCD:Start(6-delay, guid)
	elseif cid == 158371 then--Zardeth of the Black Claw
		timerRainofFireCD:Start(7.2-delay, guid)
		timerTwistedSummonsCD:Start(9.7-delay, guid)
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end


function mod:ENCOUNTER_START(encounterID)
	if (encounterID == 2338 or encounterID == 3081) and self:IsInCombat() then--Alleria Windrunner
		timerDarkenedSkyCD:Start(4.9)
		timerVoidEruptionCD:Start(20.5)
		if self.vb.TherumCleared then
			timerExplosiveOrdnanceCD:Start(9.7)
		end
		if self.vb.UmbricCleared then
			timerTaintedPolymorphCD:Start(14.8)
		end
	elseif encounterID == 2374 or encounterID == 3082 then--Therum Deepforge
		local unitID, GUID = DBM:GetUnitIdFromCID(233679)--Therum Deepforge
		if unitID then
			timerExplosiveOrdnanceCD:Start(2.4, GUID)
			timerForgeBreathCD:Start(8.5, GUID)
		else
			timerExplosiveOrdnanceCD:Start(2.4)
			timerForgeBreathCD:Start(8.5)
		end
	end
end

--None of these boss abilities are in combat log
function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId, _, spellId)
	if (spellId == 305708 or spellId == 312260) and self:AntiSpam(2, 1) then--First one is mini boss second is alleria
		local cid, guid = self:GetUnitCreatureId(uId)
		self:SendSync("ExplosiveOrd", cid, guid)
	elseif spellId == 309035 and self:AntiSpam(2, 1) then
		self:SendSync("EntropicMissiles")
	elseif spellId == 311530 and self:AntiSpam(2, 1) then
		self:SendSync("SeekandDestroy")
	elseif spellId == 308681 and self:AntiSpam(2, 1) then
		self:SendSync("SummonEye")
	--elseif spellId == 18950 and self:AntiSpam(2, 6) then
	--	local cid = self:GetUnitCreatureId(uId)
	--	if cid == 164189 or cid == 164188 then
	--		self:SendSync("DarkImagination")
	--	end
	end
end

function mod:UNIT_SPELLCAST_INTERRUPTED_UNFILTERED(uId, _, spellId)
	if spellId == 298033 then
		local guid = UnitGUID(uId)
		timerTouchoftheAbyss:Stop(guid)
	end
end

do
	--Gift of the Titans isn't in combat log either
	local titanWarned = false
	function mod:UNIT_AURA(uId)
		local hasTitan = DBM:UnitBuff("player", 313698)
		if hasTitan and not titanWarned then
			warnGiftoftheTitans:Show()
			timerGiftoftheTitan:Start()
			titanWarned = true
		elseif not hasTitan and titanWarned then
			titanWarned = false
		end
	end
end

function mod:UNIT_POWER_UPDATE(uId)
	local currentSanity = UnitPower(uId, ALTERNATE_POWER_INDEX)
	if currentSanity > lastSanity then
		lastSanity = currentSanity
		return
	end
	if self:AntiSpam(5, 6) then--Additional throttle in case you lose sanity VERY rapidly with increased ICD for special warning
		if currentSanity < 40 and lastSanity > 40 then
			lastSanity = currentSanity
			warnSanityLow:Show(lastSanity)
			warnSanityLow:Play("lowsanity")
		elseif currentSanity < 80 and lastSanity > 80 then
			lastSanity = currentSanity
			warnSanityLow:Show(lastSanity)
			warnSanityLow:Play("lowsanity")
		end
	elseif self:AntiSpam(3, 7) then--Additional throttle in case you lose sanity VERY rapidly
		if currentSanity < 120 and lastSanity > 120 then
			lastSanity = currentSanity
			warnSanity:Show(lastSanity)
		elseif currentSanity < 160 and lastSanity > 160 then
			lastSanity = currentSanity
			warnSanity:Show(lastSanity)
		end
	end
end

function mod:OnSync(msg, creatureId, guid)
	if not self:IsInCombat() then return end
	if msg == "ExplosiveOrd" then
		creatureId = tonumber(creatureId)
		warnExplosiveOrdnance:Show()
		if creatureId then
			local timer = (creatureId == 233679 or creatureId == 156577) and 12.1 or 29.1
			if guid then
				timerExplosiveOrdnanceCD:Start(timer, guid)
			else
				timerExplosiveOrdnanceCD:Start(timer)
			end
		end
	elseif msg == "EntropicMissiles" then
		warnEntropicMissiles:Show()
		timerEntropicMissilesCD:Start()
	elseif msg == "SeekandDestroy" then
		warnSeekAndDestroy:Show()
	elseif msg == "SummonEye" then
		warnSummonEyeofChaos:Show()
	--elseif msg == "DarkImagination" then
	--	timerDarkImaginationCD:Start()
	end
end
