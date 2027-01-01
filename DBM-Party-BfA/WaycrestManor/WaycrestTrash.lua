if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("WaycrestTrash", "DBM-Party-BfA", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(1862)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 263959 265881 265876 265368 266036 278551 265759 264038 263905 265407 263961 267824 265372 265371 426541 264390 260699 264050 265352 264150 265760 278444 263943 271174 265346 264407",
	"SPELL_CAST_SUCCESS 264556 271175 264105 265880",--257260
	"SPELL_AURA_APPLIED 265880 264105 265368 264390 257260 263943",
	"SPELL_AURA_REMOVED 265880 264105",
	"UNIT_DIED"
)

--[[
(ability.id = 263959 or ability.id = 265881 or ability.id = 265876 or ability.id = 265368 or ability.id = 266036 or ability.id = 278551 or ability.id = 265759 or ability.id = 264038 or ability.id = 263905 or ability.id = 265407 or ability.id = 263961 or ability.id = 267824 or ability.id = 265372 or ability.id = 265371 or ability.id = 426541 or ability.id = 264390 or ability.id = 260699 or ability.id = 264050 or ability.id = 265352 or ability.id = 264150 or ability.id = 265760 or ability.id = 278444 or ability.id = 263943 or ability.id = 271174 or ability.id = 265346 or ability.id = 264407) and type = "begincast"
 or (ability.id = 264556 or ability.id = 271175 or ability.id = 264105 or ability.id = 265880 or ability.id = 257260) and type = "cast"
--]]
--TODO, Ravaging Leap announce? not like target scan is doable since it's instant cast, anyways, and warning who already got hit isn't useful.
--TODO, Dark Leap trash version?
local warnSoulVolley				= mod:Warning({type = "cast", spellId = 263959, color = 3, legacyOption = "announce263959cast"})--Off Interrupt for HIgh prio
local warnRuinousVolley				= mod:Warning({type = "cast", spellId = 265876, color = 3, legacyOption = "announce265876cast"})--Off Interrupt for HIgh prio
local warnSpellbind					= mod:Warning({type = "cast", spellId = 264390, color = 3, legacyOption = "announce264390cast"})--Off Interrupt for HIgh prio
local warnToadBlight				= mod:Warning({type = "cast", spellId = 265352, color = 3, legacyOption = "announce265352cast"})
local warnInfest					= mod:Warning({type = "cast", spellId = 278444, color = 3, legacyOption = "announce278444cast"})--Off Interrupt for HIgh prio
local warnRetch						= mod:Warning({type = "cast", spellId = 271174, color = 3, legacyOption = "announce271174cast"})--Off Interrupt for HIgh prio
local warnPallidGlare				= mod:Warning({type = "cast", spellId = 265346, color = 3, legacyOption = "announce265346cast"})--Off Interrupt for HIgh prio
local warnHorrificVisage			= mod:Warning({type = "cast", spellId = 264407, color = 3, legacyOption = "announce264407cast"})--Off Interrupt for HIgh prio
local warnFocusedStrike				= mod:Warning({type = "spell", spellId = 265371, color = 2, optionDefault = "Tank"})
local warnTearingStrike				= mod:Warning({type = "spell", spellId = 264556, color = 2, optionDefault = "Tank"})
--Regular Warnings
local warnEtch						= mod:Warning({type = "target", spellId = 263943, color = 2, noFilter = true, legacyOption = "announce263943target"})

--Special Warnings
local warnShadowCleave			= mod:Warning({type = "dodge", spellId = 265372, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn265372dodge"})
local warnSplinterSpike			= mod:Warning({type = "dodge", spellId = 265759, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn265759dodge"})
local warnUproot				= mod:Warning({type = "dodge", spellId = 264038, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn264038dodge"})
local warnShatter				= mod:Warning({type = "dodge", spellId = 264150, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn264150dodge"})
local warnMarkingCleave			= mod:Warning({type = "dodge", spellId = 263905, color = 1, special = true, optionDefault = "Tank", optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn263905dodge2"})
local warnWardingCandle			= mod:Warning({type = "move", spellId = 263961, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn263961move"})
local warnDreadMark				= mod:Warning({type = "moveaway", spellId = 265880, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn265880moveaway"})
local yellDreadMark					= mod:NewYell(265880)
local yellDreadMarkFades			= mod:NewShortFadesYell(265880)
local warnRunicMark				= mod:Warning({type = "moveaway", spellId = 264105, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn264105moveaway"})
local yellRunicMark					= mod:NewYell(264105)
local yellRunicMarkFades			= mod:NewShortFadesYell(264105)
local warnSoulVolleyInterrupt			= mod:Warning({type = "interrupt", spellId = 263959, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn263959interrupt"})--High Prio
local warnRuinousVolleyInterrupt			= mod:Warning({type = "interrupt", spellId = 265876, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn265876interrupt"})--High Prio
local warnSpiritedDefense		= mod:Warning({type = "interrupt", spellId = 265368, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn265368interrupt"})
local warnDrainEssence			= mod:Warning({type = "interrupt", spellId = 266036, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn266036interrupt"})
local warnInfectedThorn			= mod:Warning({type = "interrupt", spellId = 264050, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn264050interrupt"})
local warnSoulFetish			= mod:Warning({type = "interrupt", spellId = 278551, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn278551interrupt"})
local warnDinnerBell			= mod:Warning({type = "interrupt", spellId = 265407, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn265407interrupt"})
local warnScarSoul				= mod:Warning({type = "interrupt", spellId = 267824, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn267824interrupt"})
local warnRunicBolt				= mod:Warning({type = "interrupt", spellId = 426541, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn426541interrupt"})--Secondary, spellbind is prio
local warnSpellbindInterrupt				= mod:Warning({type = "interrupt", spellId = 264390, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn264390interrupt"})--High Prio
local warnSoulBolt				= mod:Warning({type = "interrupt", spellId = 260699, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn260699interrupt"})--Secondary, Soul Volley is prio
local warnInfestInterrupt				= mod:Warning({type = "interrupt", spellId = 278444, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn278444interrupt"})--High Prio
local warnRetchInterrupt					= mod:Warning({type = "interrupt", spellId = 271174, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn271174interrupt"})--High Prio
local warnPallidGlareInterrupt			= mod:Warning({type = "interrupt", spellId = 265346, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn265346interrupt"})--High Prio
local warnHorrificVisageInterrupt		= mod:Warning({type = "interrupt", spellId = 264407, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn264407interrupt"})--High Prio
local warnDecayingTouch			= mod:Warning({type = "defensive", spellId = 265881, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn265881defensive"})
local warnThornedBarrage		= mod:Warning({type = "defensive", spellId = 265760, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn265760defensive"})
local warnSpiritedDefenseDispel	= mod:Warning({type = "dispel", spellId = 265368, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn265368dispel"})
local warnRunicMarkDispel		= mod:Warning({type = "dispel", spellId = 264105, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn264105dispel"})
local warnEnrage				= mod:Warning({type = "dispel", spellId = 257260, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn257260dispel"})

local timerScarSoulCD				= mod:NewCDNPTimer(12.2, 267824, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Needs more data
local timerFocusedStrikeCD			= mod:NewCDNPTimer(8.4, 265371, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerShadowCleaveCD			= mod:NewCDNPTimer(12.1, 265372, nil, nil, nil, 3)
local timerSpiritedDefenseCD		= mod:NewCDNPTimer(23, 265368, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerRunicMarkCD				= mod:NewCDNPTimer(12.1, 264105, nil, nil, nil, 3)
local timerEtchCD					= mod:NewCDNPTimer(12.1, 263943, nil, nil, nil, 3)
local timerInfectedThornsCD			= mod:NewCDNPTimer(8.5, 264050, nil, nil, nil, 3)
local timerDrainEssenceCD			= mod:NewCDNPTimer(15.7, 266036, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerTearingStrikeCD			= mod:NewCDNPTimer(10.9, 264556, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerUprootCD					= mod:NewCDNPTimer(15.2, 264038, nil, nil, nil, 3)
local timerSplinterSpikeCD			= mod:NewCDNPTimer(15.7, 265759, nil, nil, nil, 3)
local timerThornedBarrageCD			= mod:NewCDNPTimer(11.7, 265760, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRavagingLeapCD			= mod:NewCDNPTimer(8.5, 271175, nil, nil, nil, 3)
local timerRetchCD					= mod:NewCDNPTimer(20.2, 271174, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerDinnerBellCD				= mod:NewCDNPTimer(16.6, 265407, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerSpellbindCD				= mod:NewCDNPTimer(19.2, 264390, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerSoulVolleyCD				= mod:NewCDNPTimer(17.7, 263959, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerWardingCandleCD			= mod:NewCDNPTimer(18.2, 263961, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRuinousoVolleyCD			= mod:NewCDNPTimer(17, 263959, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerDreadMarkCD				= mod:NewCDNPTimer(18.2, 265880, nil, nil, nil, 3)
local timerHorrificVisageCD			= mod:NewCDNPTimer(24, 264407, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 gtfo

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 263959 then
		timerSoulVolleyCD:Start(nil, args.sourceGUID)
		if (warnSoulVolleyInterrupt.option and self.Options[warnSoulVolleyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSoulVolleyInterrupt:Show(args.sourceName)
			warnSoulVolleyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnSoulVolley:Show()
		end
	elseif spellId == 265876 then
		timerRuinousoVolleyCD:Start(nil, args.sourceGUID)
		if (warnRuinousVolleyInterrupt.option and self.Options[warnRuinousVolleyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRuinousVolleyInterrupt:Show(args.sourceName)
			warnRuinousVolleyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnRuinousVolley:Show()
		end
	elseif spellId == 278444 then
		if (warnInfestInterrupt.option and self.Options[warnInfestInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnInfestInterrupt:Show(args.sourceName)
			warnInfestInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnInfest:Show()
		end
	elseif spellId == 264390 then
		timerSpellbindCD:Start(nil, args.sourceGUID)
		if (warnSpellbindInterrupt.option and self.Options[warnSpellbindInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSpellbindInterrupt:Show(args.sourceName)
			warnSpellbindInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnSpellbind:Show()
		end
	elseif spellId == 271174 then
		timerRetchCD:Start(nil, args.sourceGUID)
		if (warnRetchInterrupt.option and self.Options[warnRetchInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRetchInterrupt:Show(args.sourceName)
			warnRetchInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnRetch:Show()
		end
	elseif spellId == 265346 then
		if (warnPallidGlareInterrupt.option and self.Options[warnPallidGlareInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnPallidGlareInterrupt:Show(args.sourceName)
			warnPallidGlareInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnPallidGlare:Show()
		end
	elseif spellId == 264407 then
		timerHorrificVisageCD:Start(nil, args.sourceGUID)
		if (warnHorrificVisageInterrupt.option and self.Options[warnHorrificVisageInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHorrificVisageInterrupt:Show(args.sourceName)
			warnHorrificVisageInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnHorrificVisage:Show()
		end
	elseif spellId == 265368 then
		timerSpiritedDefenseCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSpiritedDefense:Show(args.sourceName)
			warnSpiritedDefense:Play("kickcast")
		end
	elseif spellId == 260699 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSoulBolt:Show(args.sourceName)
			warnSoulBolt:Play("kickcast")
		end
	elseif spellId == 426541 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRunicBolt:Show(args.sourceName)
			warnRunicBolt:Play("kickcast")
		end
	elseif spellId == 266036 then
		timerDrainEssenceCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDrainEssence:Show(args.sourceName)
			warnDrainEssence:Play("kickcast")
		end
	elseif spellId == 278551 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSoulFetish:Show(args.sourceName)
			warnSoulFetish:Play("kickcast")
		end
	elseif spellId == 265407 then--Can stutter cast (especially if pulled/kited outside), but can't be moved to success cause there may be one (if kicked).
		timerDinnerBellCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDinnerBell:Show(args.sourceName)
			warnDinnerBell:Play("kickcast")
		end
	elseif spellId == 264050 then
		if args:GetSrcCreatureID() == 135474 then--Thistle acolyte has 8.5 CD, coven thornshapder has MUCH shorter CD that we don't track
			timerInfectedThornsCD:Start(nil, args.sourceGUID)
		end
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnInfectedThorn:Show(args.sourceName)
			warnInfectedThorn:Play("kickcast")
		end
	elseif spellId == 265881 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnDecayingTouch:Show()
			warnDecayingTouch:Play("defensive")
		end
	elseif spellId == 265760 then
		timerThornedBarrageCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnThornedBarrage:Show()
			warnThornedBarrage:Play("defensive")
		end
	elseif spellId == 265759 then
		timerSplinterSpikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(5, 2) then
			warnSplinterSpike:Show()
			warnSplinterSpike:Play("watchstep")
		end
	elseif spellId == 264038 then
		timerUprootCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3.5, 2) then
			warnUproot:Show()
			warnUproot:Play("watchstep")
		end
	elseif spellId == 264150 and self:AntiSpam(3.5, 2) then
		warnShatter:Show()
		warnShatter:Play("watchstep")
	elseif spellId == 263905 then
		if self:AntiSpam(2.5, 2) then
			warnMarkingCleave:Show()
			warnMarkingCleave:Play("shockwave")
		end
	elseif spellId == 263961 then
		timerWardingCandleCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(4, 5) then
			warnWardingCandle:Show()
			warnWardingCandle:Play("moveboss")
		end
	elseif spellId == 267824 then
		timerScarSoulCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnScarSoul:Show(args.sourceName)
			warnScarSoul:Play("kickcast")
		end
	elseif spellId == 265372 then
		timerShadowCleaveCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnShadowCleave:Show()
			warnShadowCleave:Play("shockwave")
		end
	elseif spellId == 265371 then
		timerFocusedStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnFocusedStrike:Show()
		end
	elseif spellId == 265352 and self:AntiSpam(3, 6) then
		warnToadBlight:Show()
	elseif spellId == 263943 then
		timerEtchCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 264556 then
		timerTearingStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnTearingStrike:Show()
		end
	elseif spellId == 271175 then
		timerRavagingLeapCD:Start(nil, args.sourceGUID)
	elseif spellId == 264105 then
		timerRunicMarkCD:Start(nil, args.sourceGUID)
	elseif spellId == 265880 then
		timerDreadMarkCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 265880 and args:IsPlayer() then
		warnDreadMark:Show()
		warnDreadMark:Play("runout")
		yellDreadMark:Yell()
		yellDreadMarkFades:Countdown(spellId)
	elseif spellId == 264105 and args:IsPlayer() then
		--Of can dispel, always show dispel warning first even if on self.
		if (warnRunicMarkDispel.option and self.Options[warnRunicMarkDispel.option]) and self:CheckDispelFilter("curse") then
			warnRunicMarkDispel:Show(args.destName)
			warnRunicMarkDispel:Play("helpdispel")
		elseif args:IsPlayer() then
			warnRunicMark:Show()
			warnRunicMark:Play("runout")
		end
		--Always do yell though
		if args:IsPlayer() then
			yellRunicMark:Yell()
			yellRunicMarkFades:Countdown(spellId)
		end
	elseif spellId == 265368 and not args:IsDestTypePlayer() and self:AntiSpam(4, 3) then
		warnSpiritedDefenseDispel:Show(args.destName)
		warnSpiritedDefenseDispel:Play("helpdispel")
	elseif spellId == 257260 and self:AntiSpam(4, 3) then
		warnEnrage:Show(args.destName)
		warnEnrage:Play("enrage")
	elseif spellId == 263943 and args:IsPlayer() or self:IsHealer() then--Antispam if needed
		warnEtch:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 265880 and args:IsPlayer() then
		yellDreadMarkFades:Cancel()
	elseif spellId == 264105 and args:IsPlayer() then
		yellRunicMarkFades:Cancel()
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 135240 then--soul-essence
		timerScarSoulCD:Stop(args.destGUID)
	elseif cid == 131587 then--bewitched-captain
		timerShadowCleaveCD:Stop(args.destGUID)
		timerSpiritedDefenseCD:Stop(args.destGUID)
	elseif cid == 131585 then--enthralled-guard
		timerFocusedStrikeCD:Stop(args.destGUID)
	elseif cid == 131685 then--runic-disciple
		timerSpellbindCD:Stop(args.destGUID)
	elseif cid == 131812 then--heartsbane-soulcharmer
		--Soul Bolt
		timerSoulVolleyCD:Stop(args.destGUID)
		timerWardingCandleCD:Stop(args.destGUID)
	elseif cid == 135474 then--thistle-acolyte
		timerDrainEssenceCD:Stop(args.destGUID)
		timerInfectedThornsCD:Stop(args.destGUID)
--	elseif cid == 131666 then--coven-thornshaper
		--Infected Thorn (2) (CD too short on these mobs)
		timerUprootCD:Stop(args.destGUID)
	elseif cid == 131858 then--thornguard
		timerTearingStrikeCD:Stop(args.destGUID)
		--enrage (not enough data to suggest it has a CD)
	elseif cid == 135329 then--matron-bryndle
		timerSplinterSpikeCD:Stop(args.destGUID)
		timerThornedBarrageCD:Stop(args.destGUID)
	elseif cid == 137830 then--pallid-gorger
		timerRavagingLeapCD:Stop(args.destGUID)
		timerRetchCD:Stop(args.destGUID)
	elseif cid == 131586 then--banquet-steward
		timerDinnerBellCD:Start(args.destGUID)
--	elseif cid == 134024 then--devouring-maggot
		--Infest
	elseif cid == 131677 then--heartsbane-runeweaver
		timerEtchCD:Stop(args.destGUID)
		timerRunicMarkCD:Stop(args.destGUID)
	elseif cid == 135049 then--dreadwing-raven
		--Pallid Glare
	elseif cid == 131821 then--faceless-maiden
		timerHorrificVisageCD:Stop(args.destGUID)
	elseif cid == 135365 then--matron-alma
		timerRuinousoVolleyCD:Stop(args.destGUID)
		--Decaying Touch
		timerDreadMarkCD:Stop(args.destGUID)
	end
end
