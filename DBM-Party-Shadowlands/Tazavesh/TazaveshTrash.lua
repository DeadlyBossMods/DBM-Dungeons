if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("TazaveshTrash", "DBM-Party-Shadowlands", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2441)
mod:RegisterZoneCombat(2441)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 356548 352390 354297 355930 355934 356001 347775 355057 355225 355584 357226 357260 356407 356404 347903 357229 355048 355464 355429 355577 356133 356843 1244650 357238 357196 353836 352796 356537 355830 356967 1240821 1240912 347721 347716 355477 1244443 355473 355479 357512 357508",
	"SPELL_CAST_SUCCESS 355234 355048 355057 355132 356133 368661 357260 355888 355900 355915 355934 357029 357197 357229 347775 355637 355640 347716 357512",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 355888 355915 355980 357229 357029 355581 356407 356133 355480",
--	"SPELL_AURA_APPLIED_DOSE",
	"SPELL_AURA_REMOVED 357029",
	"UNIT_DIED",
	"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED"
)

--[[
(ability.id = 356967) and (type = "begincast" or type = "cast")
 or stoppedAbility.id = 356967
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 180348) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 180348)
--]]
--TODO improve or clarify proxy strike warning?
--TODO, Veteran Sparkcaster spells (people don't pull this mob in logs I've searched)
--Regular Warnings
local warnHardLightBaton					= mod:Warning({type = "target", spellId = 355888, color = 2, optionDefault = "Tank|MagicDispeller", noFilter = true, legacyOption = "announce355888target"})--(S3 Valid)
local warnHyperlightBomb					= mod:Warning({type = "target", spellId = 357029, color = 2, legacyOption = "announce357029target"})
local warnRadiantPulse						= mod:Warning({type = "spell", spellId = 356548, color = 1, legacyOption = "announce356548spell"})--(S3 Valid)
local warnChronolightEnhancer				= mod:Warning({type = "cast", spellId = 357229, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce357229cast"})
local warnSuperSaison						= mod:Warning({type = "cast", spellId = 356133, color = 2, optionDefault = "Tank|RemoveEnrage", legacyOption = "announce356133cast"})--(S3 Valid)
local warnProxyStrike						= mod:Warning({type = "cast", spellId = 352796, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce352796cast"})--(S3 Valid)
local warnPierce							= mod:Warning({type = "cast", spellId = 1240912, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce1240912cast"})--(S3 Valid)
local warnLetterOpener						= mod:Warning({type = "cast", spellId = 347716, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce347716cast"})--(S3 Valid)
local warnOpenCage							= mod:Warning({type = "cast", spellId = 347721, color = 3, voiceVersion = 3, legacyOption = "announce347721cast"})--( S3 Valid)
local warnPhalanxField						= mod:Warning({type = "spell", spellId = 355640, color = 2, voiceVersion = 3, legacyOption = "announce355640spell"})--(S3 Valid)
local warnForceMultiplier					= mod:Warning({type = "cast", spellId = 1244443, color = 3, voiceVersion = 3, legacyOption = "announce1244443cast"})--(S3 Valid)
local warnQuickblade						= mod:Warning({type = "spell", spellId = 355830, color = 2, legacyOption = "announce355830spell"})--(S3 Valid)
local warnQuellingStrike					= mod:Warning({type = "spell", spellId = 355637, color = 2, legacyOption = "announce355637spell"})--(S3 Valid)
local warnSwordToss							= mod:Warning({type = "spell", spellId = 368661, color = 2, legacyOption = "announce368661spell"})--(S3 Valid)
local warnUnstableRift						= mod:Warning({type = "cast", spellId = 357260, color = 1, legacyOption = "announce357260cast"})
local warnCryofMrrggllrrgg					= mod:Warning({type = "cast", spellId = 355057, color = 1, legacyOption = "announce355057cast"})

--Special Warnings
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 355581, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn355581gtfo"})
local warnTidalStomp					= mod:Warning({type = "spell", spellId = 355429, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn355429spell"})
local yellQuickblade						= mod:NewShortYell(355830)
local warnDisruptionGrenade				= mod:Warning({type = "dodge", spellId = 355900, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn355900dodge"})--(S3 Valid, "watchstep")
local warnRiftBlasts					= mod:Warning({type = "dodge", spellId = 352390, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn352390dodge"})
local warnLightshardRetreat				= mod:Warning({type = "dodge", spellId = 357197, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn357197dodge"})--(S3 Valid, "watchstep")
local warnDriftingStar					= mod:Warning({type = "dodge", spellId = 357226, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn357226dodge"})--(S3 Valid, "watchorb")
local warnVolatilePufferfish			= mod:Warning({type = "dodge", spellId = 355234, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn355234dodge"})--(S3 Valid, "watchstep")
local warnBoulderThrow					= mod:Warning({type = "dodge", spellId = 355464, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn355464dodge"})
local warnCrackle						= mod:Warning({type = "dodge", spellId = 355577, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn355577dodge"})--(S3 Valid, "watchstep")
local warnTidalBurst					= mod:Warning({type = "dodge", spellId = 1244650, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1244650dodge"})--(S3 Valid, "watchstep")
local warnBeamSplicer					= mod:Warning({type = "dodge", spellId = 356001, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn356001dodge"})--(S3 Valid, "watchstep")
local warnFrenziedChargeAvoid			= mod:Warning({type = "dodge", spellId = 357512, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn357512dodge"})
local warnShockMines					= mod:Warning({type = "dodge", spellId = 355473, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn355473dodge"})--(S3 Valid, "watchstep")
local warnWildThrash					= mod:Warning({type = "dodge", spellId = 357508, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn357508dodge"})--(S3 Valid, "watchstep")
local warnLavaBreath					= mod:Warning({type = "dodge", spellId = 356404, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn356404dodge"})--(S3 Valid, "frontal")
local warnEnergizedSlam					= mod:Warning({type = "moveaway", spellId = 1240821, color = 2, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn1240821moveaway"})--(S3 Valid, "runout", "scatter")
local warnChronolightEnhancerRun			= mod:Warning({type = "run", spellId = 357229, color = 4, special = true, optionDefault = false, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn357229run"})--(S3 Valid, "justrun")
local warnChargedPulse					= mod:Warning({type = "run", spellId = 355584, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn355584run"})--(S3 Valid, "justrun")
local warnHyperlightBombMoveAway				= mod:Warning({type = "moveaway", spellId = 357029, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn357029moveaway"})--(S3 Valid, "runout")
local yellHyperlightBomb					= mod:NewShortYell(357029)
local yellHyperlightBombFades				= mod:NewShortFadesYell(357029)
local warnLethalForce					= mod:Warning({type = "you", spellId = 355480, color = 1, special = true, voiceVersion = 2, voice = "lineyou", legacyOption = "SpecWarn355480you"})--(S3 Valid, "lineyou")
local warnFrenziedCharge				= mod:Warning({type = "you", spellId = 357512, color = 1, special = true, voiceVersion = 17, voice = "lineyou", legacyOption = "SpecWarn357512you"})
local yellFrenziedCharge					= mod:NewShortYell(357512)
local warnInvigoratingFishStick			= mod:Warning({type = "switch", spellId = 355132, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn355132switch"})--(S3 Valid, "attacktotem")
local warnWanderingPulsar				= mod:Warning({type = "switch", spellId = 357238, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn357238switch"})
local warnShellcrackerDefensive			= mod:Warning({type = "defensive", spellId = 355048, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn355048defensive"})--(S3 Valid, "defensive")
local warnHyperlightBackhand			= mod:Warning({type = "defensive", spellId = 356967, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn356967defensive"})--(S3 Valid, "carefly")
local warnPowerKick						= mod:Warning({type = "defensive", spellId = 355477, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn355477defensive"})
local warnSparkBurn						= mod:Warning({type = "interrupt", spellId = 355930, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn355930interrupt"})
local warnHardLightBarrier				= mod:Warning({type = "interrupt", spellId = 355934, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn355934interrupt"})--(S3 Valid, "kickcast")
local warnHyperlightBolt				= mod:Warning({type = "interrupt", spellId = 354297, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn354297interrupt2"})--Spammy if interrupt off CD (S3 Valid, "kickcast")
local warnSpamFilter					= mod:Warning({type = "interrupt", spellId = 347775, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn347775interrupt"})
local warnJunkMail						= mod:Warning({type = "interrupt", spellId = 347903, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn347903interrupt"})--spammed, off just in case
local warnCryofMrrggllrrggInterrupt				= mod:Warning({type = "interrupt", spellId = 355057, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn355057interrupt"})--(S3 Valid, "kickcast")
local warnWaterbolt						= mod:Warning({type = "interrupt", spellId = 355225, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn355225interrupt"})--(S3 Valid, "kickcast")
local warnUnstableRiftInterrupt					= mod:Warning({type = "interrupt", spellId = 357260, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn357260interrupt"})
local warnAncientDread					= mod:Warning({type = "interrupt", spellId = 356407, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn356407interrupt"})
local warnBrackishBolt					= mod:Warning({type = "interrupt", spellId = 356843, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn356843interrupt"})--(S3 Valid, "kickcast")
local warnEmpGlyphofRestraint			= mod:Warning({type = "interrupt", spellId = 356537, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn356537interrupt"})--(S3 Valid, "kickcast")
local warnGlyphofRestraint				= mod:Warning({type = "dispel", spellId = 355915, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn355915dispel"})--(S3 Valid, "helpdispel")
local warnRefractionShield				= mod:Warning({type = "dispel", spellId = 355980, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn355980dispel"})--(S3 Valid, "helpdispel")
local warnAncientDreadDispel			= mod:Warning({type = "dispel", spellId = 356407, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn356407dispel"})

local timerVolatilePufferfishCD				= mod:NewCDNPTimer(14.1, 355234, nil, nil, nil, 3)
local timerShellcrackerCD					= mod:NewCDNPTimer(14.3, 355048, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--15.8 minus cast time
local timerCryofMrrggllrrggCD				= mod:NewCDPNPTimer(33.9, 355057, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerInvigoratingFishStickCD			= mod:NewCDPNPTimer(27.9, 355132, nil, nil, nil, 1)
local timerBoulderThrowCD					= mod:NewCDNPTimer(19.4, 355464, nil, nil, nil, 3)--Might still be 23 on M+
local timerTidalStompCD						= mod:NewCDPNPTimer(20, 355429, nil, nil, nil, 2)
local timerChargedPulseCD					= mod:NewCDNPTimer(20.6, 355584, nil, nil, nil, 3)--20.6-26
local timerCrackleCD						= mod:NewCDNPTimer(8.5, 355577, nil, nil, nil, 3)--8.5-20.6
local timerSuperSaisonCD					= mod:NewCDNPTimer(30.3, 356133, nil, nil, nil, 5)--32.8 minus cast time
local timerTidalBurstCD						= mod:NewCDNPTimer(18.2, 1244650, nil, nil, nil, 2)
local timerSwordTossCD						= mod:NewCDNPTimer(14.1, 368661, nil, nil, nil, 3)
local timerDriftingStarCD					= mod:NewCDNPTimer(16.3, 357226, nil, nil, nil, 3)
local timerWanderingPulsarCD				= mod:NewCDNPTimer(26.5, 357238, nil, nil, nil, 1)
local timerUnstableRiftCD					= mod:NewCDPNPTimer(21.5, 357260, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerProxyStrikeCD					= mod:NewCDNPTimer(30.4, 352796, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Multiple enemies and CDs
local timerRadiantPulseCD					= mod:NewCDNPTimer(26.8, 356548, nil, nil, nil, 2)--Multiple enemies and CDs
local timerHardLightBatonCD					= mod:NewCDNPTimer(24.3, 355888, nil, nil, nil, 3)--Multiple enemies and CDs
local timerDisruptionGrenadeCD				= mod:NewCDNPTimer(18.2, 355900, nil, nil, nil, 3)
local timerGlyphofRestraintCD				= mod:NewCDNPTimer(16.2, 355915, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
local timerHardLightBarrierCD				= mod:NewCDNPTimer(21.2, 355934, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBeamSplicerCD					= mod:NewCDNPTimer(22.6, 356001, nil, nil, nil, 3)
local timerEmpGlyphofRestraintCD			= mod:NewCDNPTimer(23.1, 356537, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerRiftBlastsCD						= mod:NewCDNPTimer(23.1, 352390, nil, nil, nil, 3)
local timerQuickbladeCD						= mod:NewCDNPTimer(14.2, 355830, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerHyperlightBombCD					= mod:NewCDNPTimer(18.2, 357029, nil, nil, nil, 3)
local timerLightshardRetreatCD				= mod:NewCDNPTimer(15.8, 357197, nil, nil, nil, 3)
--local timerHyperlightBackhandCD			= mod:NewCDNPTimer(16.2, 356967, nil, "Tank|Healer", nil, 5)--Almost no groups see 1 cast, let alone 2
local timerChronolightEnhancerCD			= mod:NewCDNPTimer(28.2, 357229, nil, nil, nil, 5)
local timerEnergizedSlamCD					= mod:NewCDNPTimer(22.6, 1240821, nil, nil, nil, 5)
local timerPierceCD							= mod:NewCDNPTimer(21.8, 1240912, nil, "Tank|Healer", nil, 5)
local timerLetterOpenerCD					= mod:NewCDNPTimer(25.2, 347716, nil, "Tank|Healer", nil, 5)
local timerSpamFilterCD						= mod:NewCDNPTimer(21, 347775, nil, nil, nil, 4)
local timerQuellingStrikeCD					= mod:NewCDNPTimer(15.4, 355637, nil, nil, nil, 3)
local timerPhalanxFieldCD					= mod:NewCDNPTimer(30.3, 355640, nil, nil, nil, 5)
local timerPowerKickCD						= mod:NewCDNPTimer(9.4, 355477, nil, nil, nil, 5)--Only know Commanders
local timerForceMultiplierCD				= mod:NewCDNPTimer(29.1, 1244443, nil, nil, nil, 5)
local timerShockMinesCD						= mod:NewCDNPTimer(25.4, 355473, nil, nil, nil, 3)
local timerLethalForceCD					= mod:NewCDNPTimer(13.2, 355479, nil, nil, nil, 3)
local timerFrenziedChargeCD					= mod:NewCDNPTimer(14.0, 357512, nil, nil, nil, 3)--17 - 3
local timerWildThrashCD						= mod:NewCDNPTimer(26.7, 357508, nil, nil, nil, 3)
local timerLavaBreathCD						= mod:NewCDNPTimer(19.4, 356404, nil, nil, nil, 3)
local timerAncientDreadCD					= mod:NewCDNPTimer(29.1, 356407, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

local function checkEnergySlam(self)
	if DBM:UnitDebuff("player", 1240820) then
		warnEnergizedSlam:Show()
		warnEnergizedSlam:Play("runout")
	end
end

function mod:FrenziedChargeTarget(targetname, uId)
	if not targetname then return end
	if self:AntiSpam(3, targetname) then
		if targetname == UnitName("player") then
			warnFrenziedCharge:Show()
			warnFrenziedCharge:Play("lineyou")
			yellFrenziedCharge:Yell()
		else
			warnFrenziedChargeAvoid:Show()
			warnFrenziedChargeAvoid:Play("chargemove")
		end
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 356548 then
		local timer = args:GetSrcCreatureID() == 179334 and 26.8 or 30.4 --Portalmancer Zo'honn <Cartel Zo>, Gatewarden Zo'mazz <Cartel Zo>
		if self:AntiSpam(3, 4) then
			warnRadiantPulse:Show()
		end
		timerRadiantPulseCD:Start(timer, args.sourceGUID)
	elseif spellId == 352390 then
		timerRiftBlastsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRiftBlasts:Show()
			warnRiftBlasts:Play("watchstep")
		end
	elseif spellId == 357226 then
		timerDriftingStarCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnDriftingStar:Show()
			warnDriftingStar:Play("watchorb")
		end
	elseif (spellId == 353836 or spellId == 354297 or spellId == 357196) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHyperlightBolt:Show(args.sourceName)
		warnHyperlightBolt:Play("kickcast")
	elseif spellId == 355930 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSparkBurn:Show(args.sourceName)
		warnSparkBurn:Play("kickcast")
	elseif spellId == 355934 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHardLightBarrier:Show(args.sourceName)
		warnHardLightBarrier:Play("kickcast")
	elseif spellId == 347775 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSpamFilter:Show(args.sourceName)
		warnSpamFilter:Play("kickcast")
	elseif spellId == 347903 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnJunkMail:Show(args.sourceName)
		warnJunkMail:Play("kickcast")
	elseif spellId == 355057 then
		if (warnCryofMrrggllrrggInterrupt.option and self.Options[warnCryofMrrggllrrggInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCryofMrrggllrrggInterrupt:Show(args.sourceName)
			warnCryofMrrggllrrggInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnCryofMrrggllrrgg:Show()
		end
	elseif spellId == 355225 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnWaterbolt:Show(args.sourceName)
		warnWaterbolt:Play("kickcast")
	elseif spellId == 357260 then
		if (warnUnstableRiftInterrupt.option and self.Options[warnUnstableRiftInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnUnstableRiftInterrupt:Show(args.sourceName)
			warnUnstableRiftInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnUnstableRift:Show()
		end
	elseif spellId == 356407 then
		timerAncientDreadCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnAncientDread:Show(args.sourceName)
			warnAncientDread:Play("kickcast")
		end
	elseif spellId == 356404 then
		timerLavaBreathCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnLavaBreath:Show()
			warnLavaBreath:Play("frontal")
		end
	elseif spellId == 356843 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBrackishBolt:Show(args.sourceName)
		warnBrackishBolt:Play("kickcast")
	elseif spellId == 356001 then
		timerBeamSplicerCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBeamSplicer:Show()
			warnBeamSplicer:Play("watchstep")
		end
	elseif spellId == 357229 then
		warnChronolightEnhancer:Show()
	elseif spellId == 355584 then
		timerChargedPulseCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 1) then
			warnChargedPulse:Show()
			warnChargedPulse:Play("justrun")
		end
	elseif spellId == 355048 and self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
		warnShellcrackerDefensive:Show()
		warnShellcrackerDefensive:Play("defensive")
	elseif spellId == 355464 then
		if self:AntiSpam(3, 2) then
			warnBoulderThrow:Show()
			warnBoulderThrow:Play("watchstep")
		end
		timerBoulderThrowCD:Start(nil, args.sourceGUID)
	elseif spellId == 355429 then
		if self:AntiSpam(3, 4) then
			warnTidalStomp:Show()
			warnTidalStomp:Play("watchstep")
		end
		timerTidalStompCD:Start(nil, args.sourceGUID)
	elseif spellId == 355577 then
		if self:AntiSpam(3, 2) then
			warnCrackle:Show()
			warnCrackle:Play("watchstep")
		end
		timerCrackleCD:Start(nil, args.sourceGUID)
	elseif spellId == 356133 then
		if self:AntiSpam(3, 5) then
			warnSuperSaison:Show()
		end
	elseif spellId == 357238 then
		timerWanderingPulsarCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnWanderingPulsar:Show()
			warnWanderingPulsar:Play("targetchange")
		end
	elseif spellId == 352796 then
		if self:AntiSpam(3, 5) then
			warnProxyStrike:Show()
		end
		local timer = args:GetSrcCreatureID() == 177808 and 30.4 or 25.5 --Armored Overseer <Cartel Zo>, Gatewarden Zo'mazz <Cartel Zo>
		timerProxyStrikeCD:Start(timer, args.sourceGUID)
	elseif spellId == 356537 then
		timerEmpGlyphofRestraintCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnEmpGlyphofRestraint:Show(args.sourceName)
			warnEmpGlyphofRestraint:Play("kickcast")
		end
	elseif spellId == 355830 then
		timerQuickbladeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnQuickblade:Show()
		end
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			yellQuickblade:Yell()
		end
	elseif spellId == 356967 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnHyperlightBackhand:Show()
			warnHyperlightBackhand:Play("carefly")
		end
	elseif spellId == 1240821 then
		timerEnergizedSlamCD:Start(nil, args.sourceGUID)
		--Energy slam has hidden aura/debuff for victims we have to check manually for
		self:Unschedule(checkEnergySlam)
		self:Schedule(0.5, checkEnergySlam, self)
		--if self:AntiSpam(3, 2) then
		--	warnEnergizedSlam:Show()
		--	warnEnergizedSlam:Play("scatter")
		--end
	elseif spellId == 1240912 then
		timerPierceCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnPierce:Show()
		end
	elseif spellId == 347721 and self:AntiSpam(3, 6) then
		warnOpenCage:Show()
		warnOpenCage:Play("crowdcontrol")
	elseif spellId == 347716 then
		if self:AntiSpam(3, 5) then
			warnLetterOpener:Show()
		end
	elseif spellId == 355477 then
		local timer = args:GetSrcCreatureID() == 179821 and 9.4 or nil--CD for other mob not known
		if timer then
			timerPowerKickCD:Start(timer, args.sourceGUID)
		end
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnPowerKick:Show()
			warnPowerKick:Play("carefly")
		end
	elseif spellId == 1244443 then
		timerForceMultiplierCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnForceMultiplier:Show()
			warnForceMultiplier:Play("crowdcontrol")
		end
	elseif spellId == 355473 then
		timerShockMinesCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnShockMines:Show()
			warnShockMines:Play("watchstep")
		end
	elseif spellId == 355479 then
		timerLethalForceCD:Start(nil, args.sourceGUID)
	elseif spellId == 357512 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "FrenziedChargeTarget", 0.1, 6)
	elseif spellId == 357508 then
		timerWildThrashCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnWildThrash:Show()
			warnWildThrash:Play("watchstep")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 355234 then
		timerVolatilePufferfishCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnVolatilePufferfish:Show()
			warnVolatilePufferfish:Play("watchstep")
		end
	elseif spellId == 355048 then
		timerShellcrackerCD:Start(nil, args.sourceGUID)
	elseif spellId == 355057 then
		timerCryofMrrggllrrggCD:Start(30.9, args.sourceGUID)
	elseif spellId == 355132 then
		timerInvigoratingFishStickCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnInvigoratingFishStick:Show()
			warnInvigoratingFishStick:Play("attacktotem")
		end
	elseif spellId == 356133 then
		timerSuperSaisonCD:Start(nil, args.sourceGUID)
	elseif spellId == 368661 then
		timerSwordTossCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnSwordToss:Show()
		end
	elseif spellId == 357260 then
		timerUnstableRiftCD:Start(nil, args.sourceGUID)
	elseif spellId == 355888 then
		timerHardLightBatonCD:Start(nil, args.sourceGUID)
	elseif spellId == 355900 then
		timerDisruptionGrenadeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnDisruptionGrenade:Show()
			warnDisruptionGrenade:Play("watchstep")
		end
	elseif spellId == 355915 then
		timerGlyphofRestraintCD:Start(nil, args.sourceGUID)
	elseif spellId == 355934 then
		timerHardLightBarrierCD:Start(nil, args.sourceGUID)
	elseif spellId == 357029 then
		timerHyperlightBombCD:Start(nil, args.sourceGUID)
	elseif spellId == 357197 then
		timerLightshardRetreatCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnLightshardRetreat:Show()
			warnLightshardRetreat:Play("watchstep")
		end
	elseif spellId == 357229 then
		timerChronolightEnhancerCD:Start(nil, args.sourceGUID)
	elseif spellId == 347775 then
		timerSpamFilterCD:Start(nil, args.sourceGUID)
	elseif spellId == 355637 then
		if self:AntiSpam(3, 6) then
			warnQuellingStrike:Show()
		end
		timerQuellingStrikeCD:Start(nil, args.sourceGUID)
	elseif spellId == 355640 then
		timerPhalanxFieldCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnPhalanxField:Show()
			warnPhalanxField:Play("crowdcontrol")
		end
	elseif spellId == 347716 then
		timerLetterOpenerCD:Start(nil, args.sourceGUID)
	elseif spellId == 357512 then
		timerFrenziedChargeCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 355057 then
		timerCryofMrrggllrrggCD:Start(30.9, args.destGUID)
	elseif args.extraSpellId == 357260 then
		timerUnstableRiftCD:Start(nil, args.destGUID)
	elseif args.extraSpellId == 355934 then
		timerHardLightBarrierCD:Start(nil, args.destGUID)
	elseif args.extraSpellId == 347775 then
		timerSpamFilterCD:Start(nil, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 355888 then
		warnHardLightBaton:Show(args.destName)
	elseif spellId == 355915 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 5) then
		warnGlyphofRestraint:Show(args.destName)
		warnGlyphofRestraint:Play("helpdispel")
	elseif spellId == 355980 and not args:IsDestTypePlayer() and self:AntiSpam(3, 5) then
		warnRefractionShield:Show(args.destName)
		warnRefractionShield:Play("helpdispel")
	elseif spellId == 356407 and args:IsDestTypePlayer() and self:CheckDispelFilter("curse") and self:AntiSpam(3, 5) then
		warnAncientDreadDispel:Show(args.destName)
		warnAncientDreadDispel:Play("helpdispel")
	elseif spellId == 357229 and self:AntiSpam(3, 1) then
		warnChronolightEnhancerRun:Show()
		warnChronolightEnhancerRun:Play("justrun")
	elseif spellId == 357029 then
		if args:IsPlayer() then
			warnHyperlightBombMoveAway:Show()
			warnHyperlightBombMoveAway:Play("runout")
			yellHyperlightBomb:Yell()
			yellHyperlightBombFades:Countdown(spellId)
		else
			warnHyperlightBomb:Show(args.destName)
		end
	elseif spellId == 355581 and args:IsPlayer() then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 355480 and args:IsPlayer() then
		warnLethalForce:Show()
		warnLethalForce:Play("lineyou")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 357029 and args:IsPlayer() then
		yellHyperlightBombFades:Cancel()
	end
end

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 178142 then--Murkbrine Fishmancer
		timerVolatilePufferfishCD:Stop(args.destGUID)
	elseif cid == 178139 then--Murkbrine Shellcrusher
		timerShellcrackerCD:Stop(args.destGUID)
		timerCryofMrrggllrrggCD:Stop(args.destGUID)
	elseif cid == 178141 then--Murkbrine Scalebinder
		timerInvigoratingFishStickCD:Stop(args.destGUID)
	elseif cid == 178165 then--Coastwalker Goliath
		timerBoulderThrowCD:Stop(args.destGUID)
		timerTidalStompCD:Stop(args.destGUID)
	elseif cid == 178171 then--Stormforged Guardian
		timerChargedPulseCD:Stop(args.destGUID)
		timerCrackleCD:Stop(args.destGUID)
	elseif cid == 180015 then--Burly Deckhand
		timerSuperSaisonCD:Stop(args.destGUID)
	elseif cid == 179388 then--Hourglass Tidesage
		timerTidalBurstCD:Stop(args.destGUID)
	elseif cid == 179386 then--Corsair Officer
		timerSwordTossCD:Stop(args.destGUID)
	elseif cid == 180429 then--AdornedStarseer
		timerDriftingStarCD:Stop(args.destGUID)
		timerWanderingPulsarCD:Stop(args.destGUID)
	elseif cid == 177808 then--Armored Overseer <Cartel Zo>
		timerProxyStrikeCD:Stop(args.destGUID)
		timerBeamSplicerCD:Stop(args.destGUID)
	elseif cid == 178392 then--Gatewarden Zo'mazz <Cartel Zo>
		timerProxyStrikeCD:Stop(args.destGUID)
		timerRadiantPulseCD:Stop(args.destGUID)
	elseif cid == 179334 then--Portalmancer Zo'honn <Cartel Zo>
		timerRadiantPulseCD:Stop(args.destGUID)
		timerEmpGlyphofRestraintCD:Stop(args.destGUID)
		timerRiftBlastsCD:Stop(args.destGUID)
	elseif cid == 177807 then--Customs Security
		timerHardLightBatonCD:Stop(args.destGUID)
		timerDisruptionGrenadeCD:Stop(args.destGUID)
	elseif cid == 177816 then--Interrogation Specialist
		timerGlyphofRestraintCD:Stop(args.destGUID)
	elseif cid == 177817 then--Support Officer
		timerHardLightBarrierCD:Stop(args.destGUID)
	elseif cid == 179893 then--Cartel Skulker
		timerQuickbladeCD:Stop(args.destGUID)
	elseif cid == 180335 then--Cartel Smuggler
		timerHyperlightBombCD:Stop(args.destGUID)
	elseif cid == 180336 then--Cartel Wiseguy
		timerLightshardRetreatCD:Stop(args.destGUID)
	elseif cid == 180348 then--Cartel Muscle
--		timerHyperlightBackhandCD:Stop(args.destGUID)
		timerChronolightEnhancerCD:Stop(args.destGUID)
	elseif cid == 246285 then--Bazaar Overseer
		timerEnergizedSlamCD:Stop(args.destGUID)
		timerPierceCD:Stop(args.destGUID)
	elseif cid == 176394 then--Post Worker
		timerLetterOpenerCD:Stop(args.destGUID)
	elseif cid == 176395 then--Mailemental
		timerSpamFilterCD:Stop(args.destGUID)
	elseif cid == 179840 then--Market Peacekeeper
		timerQuellingStrikeCD:Stop(args.destGUID)
		timerPhalanxFieldCD:Stop(args.destGUID)
	elseif cid == 179842 then--Commerce Enforcer
		timerPowerKickCD:Stop(args.destGUID)
		timerForceMultiplierCD:Stop(args.destGUID)
	elseif cid == 179821 then--Commander Zo'far
		timerShockMinesCD:Stop(args.destGUID)
		timerPowerKickCD:Stop(args.destGUID)
		timerLethalForceCD:Stop(args.destGUID)
	elseif cid == 180495 then--Enraged Direhorn
		timerFrenziedChargeCD:Stop(args.destGUID)
		timerWildThrashCD:Stop(args.destGUID)
	elseif cid == 180091 then--Ancient Core Hound
		timerLavaBreathCD:Stop(args.destGUID)
		timerAncientDreadCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 178142 then--Murkbrine Fishmancer
		timerVolatilePufferfishCD:Start(7.6-delay, guid)--Large variation
	elseif cid == 178139 then--Murkbrine Shellcrusher
		timerShellcrackerCD:Start(9.4-delay, guid)--seems to be possible to massively delay
--		timerCryofMrrggllrrggCD:Start(14-delay, guid)--extremeley variable, likley health based
	elseif cid == 178141 then--Murkbrine Scalebinder
		timerInvigoratingFishStickCD:Start(6.2-delay, guid)--Large variation
	elseif cid == 178165 then--Coastwalker Goliath
		timerTidalStompCD:Start(10.4-delay, guid)--Seems possible to massively delay
		timerBoulderThrowCD:Start(9.3-delay, guid)--Seems possible to massively delay
	elseif cid == 178171 then--Stormforged Guardian
		timerCrackleCD:Start(2-delay, guid)
		timerChargedPulseCD:Start(7.9-delay, guid)
	elseif cid == 180015 then--Burly Deckhand
		timerSuperSaisonCD:Start(8.2-delay, guid)
	elseif cid == 179388 then--Hourglass Tidesage
		timerTidalBurstCD:Start(6-delay, guid)--6-8.5
	elseif cid == 179386 then--Corsair Officer
		timerSwordTossCD:Start(6.8-delay, guid)
	elseif cid == 180429 then--AdornedStarseer
		timerDriftingStarCD:Start(6.2-delay, guid)
		timerWanderingPulsarCD:Start(11.3-delay, guid)
	elseif cid == 177808 then--Armored Overseer <Cartel Zo>
		timerBeamSplicerCD:Start(6.5-delay, guid)
		timerProxyStrikeCD:Start(10.7-delay, guid)
	elseif cid == 178392 then--Gatewarden Zo'mazz <Cartel Zo>
		timerProxyStrikeCD:Start(6-delay, guid)
		timerRadiantPulseCD:Start(12.1-delay, guid)
	elseif cid == 179334 then--Portalmancer Zo'honn <Cartel Zo>
--		timerRadiantPulseCD:Start(14.5-delay, guid)--Used instantly on engage
		timerRiftBlastsCD:Start(7.2-delay, guid)
		timerEmpGlyphofRestraintCD:Start(10.7-delay, guid)
	elseif cid == 177807 then--Customs Security
		timerHardLightBatonCD:Start(2.3-delay, guid)
		timerDisruptionGrenadeCD:Start(6.2-delay, guid)
	elseif cid == 177816 then--Interrogation Specialist
		timerGlyphofRestraintCD:Start(7-delay, guid)
--	elseif cid == 177817 then--Support Officer
--		timerHardLightBarrierCD:Start(11-delay, guid)--Used Instantly on engage
	elseif cid == 179893 then--Cartel Skulker
		timerQuickbladeCD:Start(5-delay, guid)
	elseif cid == 180335 then--Cartel Smuggler
		timerHyperlightBombCD:Start(4-delay, guid)
	elseif cid == 180336 then--Cartel Wiseguy
		timerLightshardRetreatCD:Start(10.4-delay, guid)
--	elseif cid == 180348 then--Cartel Muscle
--		timerChronolightEnhancerCD:Start(12.2-delay, guid)--Most people skip this mobs so logs don't really exist
--		timerHyperlightBackhandCD:Start(16.2-delay, guid)
	elseif cid == 246285 then--Bazaar Overseer
		timerEnergizedSlamCD:Start(8.7-delay, guid)
		timerPierceCD:Start(15.7-delay, guid)
	elseif cid == 176394 then--Post Worker
		timerLetterOpenerCD:Start(6.8-delay, guid)
	elseif cid == 176395 then--Mailemental
		timerSpamFilterCD:Start(11.8-delay, guid)
	elseif cid == 179840 then--Market Peacekeeper
		timerQuellingStrikeCD:Start(2.9-delay, guid)
		timerPhalanxFieldCD:Start(8.3-delay, guid)
	elseif cid == 179842 then--Commerce Enforcer
		timerPowerKickCD:Start(8-delay, guid)--Iffy, bad data
		--timerForceMultiplierCD:Start(7.3-delay, guid)
	elseif cid == 179821 then--Commander Zo'far
		timerShockMinesCD:Start(3-delay, guid)--Iffy, bad data
		timerPowerKickCD:Start(8-delay, guid)--Iffy, bad data
		timerLethalForceCD:Start(6-delay, guid)--Iffy, bad data
	elseif cid == 180495 then--Enraged Direhorn
		timerFrenziedChargeCD:Start(6.5-delay, guid)
		timerWildThrashCD:Start(12.3-delay, guid)
	elseif cid == 180091 then--Ancient Core Hound
		timerLavaBreathCD:Start(8.1-delay, guid)
		timerAncientDreadCD:Start(13-delay, guid)
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end

--Tidal burst is not in combat log
function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId, castGUID, spellId)
	if not self.Options.Enabled then return end
	if spellId == 1244650 and self:AntiSpam(3, castGUID) then
		local guid = UnitGUID(uId)
		if self:AntiSpam(3, 2) then
			warnTidalBurst:Show()
			warnTidalBurst:Play("watchstep")
		end
		timerTidalBurstCD:Start(nil, guid)
	end
end
