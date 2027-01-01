if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("TirnaScitheTrash", "DBM-Party-Shadowlands", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2290)
mod:RegisterZoneCombat(2290)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
--	"SPELL_CAST_START 321968 324909 324923 324914 324776 340305 340304 340300 340160 340189 326046 460092 463256 463248 340208 340289 326021 463217",--325418 331718 331743
--	"SPELL_CAST_SUCCESS 325418 340544 322938 325223 340279 321968 324923 322486 322557 324914 324776 326046 463248 463256 340160 340208 340189 326021 460092 324987 340300 463217 323043",--331718 331743
--	"SPELL_INTERRUPT",
--	"SPELL_AURA_APPLIED 322557 324914 324776 325224 340288 326046 322486 325021 323043",
--	"SPELL_AURA_APPLIED_DOSE 340288",
--	"SPELL_AURA_REMOVED 325224",
--	"UNIT_DIED",
	"GOSSIP_SHOW"
)

--TODO, adjust triple bite stack warnings? More often, less often?
--TODO, target scan crushing leap? If it can be done, and if the two aoe abilities come from leap target destination, fine tune those warnings too
--TODO, see if Pool of Radiance is too early to warn, might need to warn at 340191/rejuvenating-radiance instead
--TODO, add https://www.wowhead.com/beta/spell=322569/hand-of-thros ? can you really do anything about it though? Guess tank can kite, timer too varaible to add
--TODO, track https://www.wowhead.com/beta/spell=340289/triple-bite cast itself for nameplate timer purposes?
--TODO, dispel warning for https://www.wowhead.com/beta/spell=340283/poisonous-discharge ?
--[[
(ability.id = 321968 or ability.id = 324909 or ability.id = 324923 or ability.id = 324914 or ability.id = 324776 or ability.id = 340305 or ability.id = 340304 or ability.id = 340300 or ability.id = 340160 or ability.id = 340189 or ability.id = 326046 or ability.id = 331718 or ability.id = 331743 or ability.id = 460092 or ability.id = 463256 or ability.id = 463248 or ability.id = 340208 or ability.id = 340289 or ability.id = 326021 or ability.id = 463217) and (type = "begincast" or type = "cast")
 or (ability.id = 325418 or ability.id = 340544 or ability.id = 322938 or ability.id = 325223 or ability.id = 331743 or ability.id = 340279 or ability.id = 321968 or ability.id = 324923 or ability.id = 331718 or ability.id = 322486 or ability.id = 322557 or ability.id = 324914 or ability.id = 324776 or ability.id = 326046) and type = "cast"
 or stoppedAbility.id = 322938 or stoppedAbility.id = 324914 or stoppedAbility.id = 324776 or stoppedAbility.id = 326046 or stoppedAbility.id = 340544
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 165111) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 165111)
--]]
--local warnOvergrowth					= mod:Warning({type = "target", spellId = 322486, color = 3, legacyOption = "announce322486target"})
--local warnFuriousThrashing				= mod:Warning({type = "spell", spellId = 324909, color = 2, legacyOption = "announce324909spell"})--No CD timer because no one has ever seen it cast twice in a row
--local warnTripleBite					= mod:Warning({type = "stack", spellId = 340288, color = 1, optionDefault = "Tank|Healer|RemovePoison", legacyOption = "announce340288stack"})
--local warnCrushingLeap					= mod:Warning({type = "spell", spellId = 340305, color = 2, legacyOption = "announce340305spell"})--Change to target warning if target scan debug checks out
--local warnVolatileAcid					= mod:Warning({type = "target", spellId = 325418, color = 2, legacyOption = "announce325418target"})
--local warnHarvestEssence				= mod:Warning({type = "cast", spellId = 322938, color = 3, castTime = 6, legacyOption = "announce322938cast"})--High Prio off internet
--local warnNourishtheForest				= mod:Warning({type = "cast", spellId = 324914, color = 3, legacyOption = "announce324914cast"})--High Prio off internet
----local warnBuckingRampage				= mod:Warning({type = "spell", spellId = 331743, color = 2, optionDefault = "Melee", legacyOption = "announce331743spell"})--Annoying spell that can do a lot of burst damage to melee that's not interruptable
--local warnMistveilTear					= mod:Warning({type = "target", spellId = 325021, color = 2, optionDefault = "Tank|Healer|RemoveBleed", noFilter = true, legacyOption = "announce325021target"})
--local warnExpel							= mod:Warning({type = "target", spellId = 463248, color = 2, legacyOption = "announce463248target"})
--
----General
----local warnGTFO					= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn257274gtfo"})
--local warnAcidNova					= mod:Warning({type = "spell", spellId = 460092, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn460092spell"})
--local warnBrambleBurst				= mod:Warning({type = "dodge", spellId = 324923, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn324923dodge"})
----local warnSpearFlurry				= mod:Warning({type = "dodge", spellId = 331718, color = 2, special = true, voiceVersion = 15, legacyOption = "SpecWarn331718dodge"})--Retired for now.
--local warnPoisonousSecretions		= mod:Warning({type = "dodge", spellId = 340304, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn340304dodge"})
--local warnTongueLashing				= mod:Warning({type = "dodge", spellId = 340300, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn340300dodge"})
--local warnRadiantBreath				= mod:Warning({type = "dodge", spellId = 340160, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn340160dodge"})
--local warnPoisonousDischarge		= mod:Warning({type = "dodge", spellId = 340279, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn340279dodge"})
--local warnBewilderingPollen			= mod:Warning({type = "dodge", spellId = 321968, color = 1, special = true, voiceVersion = 15, legacyOption = "SpecWarn321968dodge"})
--local warnExpelYou						= mod:Warning({type = "you", spellId = 463248, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn463248you"})
--local warnAcidGlobule				= mod:Warning({type = "dodge", spellId = 326021, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn326021dodge"})
--local warnOvergrowthMoveTo				= mod:Warning({type = "moveto", spellId = 322486, color = 1, special = true, voiceVersion = 11, legacyOption = "SpecWarn322486moveto"})
--local warnShredArmor				= mod:Warning({type = "defensive", spellId = 340208, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn340208defensive"})
--local warnAnimaSlash				= mod:Warning({type = "defensive", spellId = 463217, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn463217defensive"})
--local warnSoulSplit					= mod:Warning({type = "dispel", spellId = 322557, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn322557dispel"})
--local warnNourishtheForestDispel	= mod:Warning({type = "dispel", spellId = 324914, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn324914dispel"})
--local warnBramblethornCoatDispel	= mod:Warning({type = "dispel", spellId = 324776, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn324776dispel"})
--local warnStimulateResistanceDispel	= mod:Warning({type = "dispel", spellId = 326046, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, legacyOption = "SpecWarn326046dispel"})
--local warnBloodlettingDispel		= mod:Warning({type = "dispel", spellId = 323043, color = 1, special = true, optionDefault = "RemoveBleed", voiceVersion = 2, legacyOption = "SpecWarn323043dispel"})
--local warnPoolOfRadiance			= mod:Warning({type = "move", spellId = 340189, color = 1, special = true, voiceVersion = 10, legacyOption = "SpecWarn340189move"})
--local warnMistWard					= mod:Warning({type = "move", spellId = 463256, color = 1, special = true, voiceVersion = 10, legacyOption = "SpecWarn463256move"})
--local warnVolatileAcidMoveAway				= mod:Warning({type = "moveaway", spellId = 325418, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn325418moveaway"})
--local yellVolatileAcid					= mod:NewShortYell(325418)
--local warnAnimaInjection			= mod:Warning({type = "moveaway", spellId = 325224, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn325224moveaway"})
--local yellAnimaInjection				= mod:NewShortYell(325224)
--local yellAnimaInjectionFades			= mod:NewShortFadesYell(325224)
--local warnHarvestEssenceInterrupt			= mod:Warning({type = "interrupt", spellId = 322938, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn322938interrupt"})--High Prio Interrupt
--local warnNourishtheForestInterrupt			= mod:Warning({type = "interrupt", spellId = 324914, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn324914interrupt"})--High Prio Interrupt
--local warnBramblethornCoat			= mod:Warning({type = "interrupt", spellId = 324776, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn324776interrupt"})
--local warnStimulateResistance		= mod:Warning({type = "interrupt", spellId = 326046, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn326046interrupt"})
--local warnStimulateRegeneration		= mod:Warning({type = "interrupt", spellId = 340544, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn340544interrupt"})
--
----Cooldowns only show Recast time after successful interrupt or cast finish
----This means stunned/CCed mobs will not show recast timers since abilities do not go on cooldown
--local timerBloodLettingCD				= mod:NewCDNPTimer(13.1, 323043, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
--local timerBewilderingPollenCD			= mod:NewCDPNPTimer(12.2, 321968, nil, nil, nil, 3)--Valid Aug 8
--local timerOvergrowthCD					= mod:NewCDNPTimer(15.3, 322486, nil, nil, nil, 3)--Valid Aug 8
--local timerBrambleBurstCD				= mod:NewCDNPTimer(13.5, 324923, nil, nil, nil, 3)--Valid Aug 8
----local timerSpearFlurryCD				= mod:NewCDNPTimer(9.3, 331718, nil, false, nil, 3)--Disabled in current season
--local timerAnimaInjectionCD				= mod:NewCDNPTimer(14.1, 325224, nil, nil, nil, 3)--Valid Aug 8
----local timerBuckingRampageCD			= mod:NewCDNPTimer(15.2, 331743, nil, nil, nil, 3)--Disabled in current season
--local timerPoisonousDischargeCD			= mod:NewCDNPTimer(21.2, 340279, nil, nil, nil, 3)--??? not seen in logs, mob avoided?
--local timerSoulSpiritCD					= mod:NewCDNPTimer(13.6, 322557, nil, nil, nil, 5)--Valid Jan 4 25
--local timerVolatileAcidCD				= mod:NewCDNPTimer(11.3, 325418, nil, nil, nil, 3)--Valid Aug 8, HIGHLY variable though (like 12-19)
--local timerNourishtheForestCD			= mod:NewCDPNPTimer(15.9, 324914, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Valid Aug 8
--local timerBramblethornCoatCD			= mod:NewCDPNPTimer(21.6, 324776, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Valid Aug 8, 21.6-24.something
--local timerStimulateResistanceCD		= mod:NewCDPNPTimer(15.8, 326046, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Valid Aug 8
--local timerStimulateRegenerationCD		= mod:NewCDPNPTimer(21.9, 340544, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Valid Aug 8, but could be lower
--local timerAcidNovaCD					= mod:NewCDNPTimer(18, 460092, nil, nil, nil, 3)--Valid Aug 8
--local timerHarvestEssenceCD				= mod:NewCDPNPTimer(13.9, 322938, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)----Valid Jan 4 25. This one does go on CD if stunned because it's channeled not cast start
--local timerExpelCD						= mod:NewCDNPTimer(15.1, 463248, nil, nil, nil, 3)--Valid Aug 8
--local timerMistWardCD					= mod:NewCDNPTimer(22.9, 463256, nil, nil, nil, 5)--Valid Aug 8, One of two creatures has CD, the other does not.
--local timerRadiantBreathCD				= mod:NewCDPNPTimer(10.4, 340160, nil, nil, nil, 3)--Valid Aug 8
--local timerShredArmorCD					= mod:NewCDNPTimer(10.6, 340208, nil, nil, nil, 5)----Valid Aug 8, Possible same as breath
--local timerAnimaSlashCD					= mod:NewCDNPTimer(13, 463217, nil, nil, nil, 5)--Valid Nov 4
--local timerPoolofRadianceCD				= mod:NewCDNPTimer(28, 340189, nil, nil, nil, 5)--Valid Aug 8
--local timerAcidGlobuleCD				= mod:NewCDNPTimer(15.4, 326021, nil, nil, nil, 3)--Valid Nov 3
--local timerMistveilBiteCD				= mod:NewCDNPTimer(14.5, 324987, nil, nil, nil, 5)--Valid Nov 3
--local timerTongueLashingCD				= mod:NewCDPNPTimer(7.7, 340300, nil, nil, nil, 3)--Valid Aug 8

mod:AddGossipOption(true, "Buff")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

--[[
function mod:CrushingLeap(targetname, _, unituid)
	--Now has death check cause it's possible for mob to die before cast finishes and we don't want scan to return target if it won't finish
	if not targetname or (unituid and UnitIsDead(unituid)) then return end
	DBM:Debug("Crushing Leap on "..targetname)
--	warnRicochetingThrow:Show(targetname)
--	if targetname == UnitName("player") then
--		yellRicochetingThrow:Yell()
--	end
end

function mod:ExpelTarget(targetname, _, unituid)
	--Now has death check cause it's possible for mob to die before cast finishes and we don't want scan to return target if it won't finish
	if not targetname or (unituid and UnitIsDead(unituid)) then return end
	DBM:Debug("Crushing Leap on "..targetname)
	if targetname == UnitName("player") then
		warnExpelYou:Show()
		warnExpelYou:Play("targetyou")
		warnExpelYou:ScheduleVoice(1.5, "carefly")
	else
		warnExpel:Show(targetname)
	end
end
--]]

--[[
--About 1 second faster than debuff
function mod:VolatileAcid(targetname, _, unituid)
	--Now has death check cause it's possible for mob to die before cast finishes and we don't want scan to return target if it won't finish
	if not targetname or (unituid and UnitIsDead(unituid)) then return end
	if self:AntiSpam(3, targetname) then
		if targetname == UnitName("player") then
			warnVolatileAcidMoveAway:Show()
			warnVolatileAcidMoveAway:Play("range5")
			yellVolatileAcid:Yell()
		else
			warnVolatileAcid:Show(targetname)
		end
	end
end
--]]

--[[
function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end--Filter all casts done by mobs in combat with npcs/other mobs.
	local spellId = args.spellId
	if spellId == 321968 and self:AntiSpam(3, 2) then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnBewilderingPollen:Show()
			warnBewilderingPollen:Play("frontal")
		end
	elseif spellId == 324909 and self:AntiSpam(3, 4) then
		warnFuriousThrashing:Show()
	elseif spellId == 324923 and self:AntiSpam(3, 2) then
		warnBrambleBurst:Show()
		warnBrambleBurst:Play("watchfeet")
	elseif spellId == 324914 then
		if (warnNourishtheForestInterrupt.option and self.Options[warnNourishtheForestInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnNourishtheForestInterrupt:Show(args.sourceName)
			warnNourishtheForestInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnNourishtheForest:Show()
		end
	elseif spellId == 324776 and self:CheckInterruptFilter(args.sourceGUID, false, true) and self:AntiSpam(2, 5) then
		warnBramblethornCoat:Show(args.sourceName)
		warnBramblethornCoat:Play("kickcast")
	elseif spellId == 326046 and self:CheckInterruptFilter(args.sourceGUID, false, true) and self:AntiSpam(2, 5) then
		warnStimulateResistance:Show(args.sourceName)
		warnStimulateResistance:Play("kickcast")
	elseif spellId == 340305 then
		warnCrushingLeap:Show()
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "CrushingLeap", 0.1, 4)
	elseif spellId == 340304 and self:AntiSpam(3, 2) then
		warnPoisonousSecretions:Show()
		warnPoisonousSecretions:Play("watchstep")
	elseif spellId == 340300 and self:AntiSpam(3, 2) then
		warnTongueLashing:Show()
		warnTongueLashing:Play("frontal")
	elseif spellId == 340160 and self:AntiSpam(3, 2) then
		warnRadiantBreath:Show()
		warnRadiantBreath:Play("breathsoon")

	elseif spellId == 340189 then--No Antispam, not to be throttled against other types
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnPoolOfRadiance:Show()
			warnPoolOfRadiance:Play("mobout")
		end
	elseif spellId == 463256 then--No Antispam, not to be throttled against other types
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnMistWard:Show()
			warnMistWard:Play("mobout")
		end
--	elseif spellId == 325418 then
--		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "VolatileAcid", 0.1, 4)
--	elseif spellId == 331718 and self:AntiSpam(3, 2) then
--		warnSpearFlurry:Show()
--		warnSpearFlurry:Play("frontal")
--	elseif spellId == 331743 then
--		warnBuckingRampage:Show()
	elseif spellId == 460092 then
		if self:AntiSpam(3, 4) then
			warnAcidNova:Show()
			warnAcidNova:Play("aesoon")
		end
	elseif spellId == 463248 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "ExpelTarget", 0.1, 6)
	elseif spellId == 340208 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnShredArmor:Show()
			warnShredArmor:Play("defensive")
		end
	elseif spellId == 326021 then
		if self:AntiSpam(3, 2) then
			warnAcidGlobule:Show()
			warnAcidGlobule:Play("watchstep")
		end
	elseif spellId == 463217 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnAnimaSlash:Show()
			warnAnimaSlash:Play("defensive")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end--Filter all casts done by mobs in combat with npcs/other mobs.
	local spellId = args.spellId
	if spellId == 325418 then
		timerVolatileAcidCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, args.destName) then--Backup, in case no one in party was targetting mob casting Volatile Acid (ie target scanning would fail)
			if args:IsPlayer() then
				warnVolatileAcidMoveAway:Show()
				warnVolatileAcidMoveAway:Play("range5")
				yellVolatileAcid:Yell()
			else
				warnVolatileAcid:Show(args.destName)
			end
		end
	elseif spellId == 340544 then
		timerStimulateRegenerationCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnStimulateRegeneration:Show(args.sourceName)
			warnStimulateRegeneration:Play("kickcast")
		end
	elseif spellId == 322938 then
		timerHarvestEssenceCD:Start(nil, args.sourceGUID)
		if (warnHarvestEssenceInterrupt.option and self.Options[warnHarvestEssenceInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHarvestEssenceInterrupt:Show(args.sourceName)
			warnHarvestEssenceInterrupt:Play("kickcast")
		else
			warnHarvestEssence:Show()
		end
	elseif spellId == 325223 then
		timerAnimaInjectionCD:Start(nil, args.sourceGUID)
--	elseif spellId == 331743 then
--		timerBuckingRampageCD:Start(nil, args.sourceGUID)
	elseif spellId == 340279 then
		timerPoisonousDischargeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnPoisonousDischarge:Show()
			warnPoisonousDischarge:Play("watchstep")
		end
	elseif spellId == 321968 then
		timerBewilderingPollenCD:Start(nil, args.sourceGUID)
	elseif spellId == 324923 then
		timerBrambleBurstCD:Start(nil, args.sourceGUID)
--	elseif spellId == 331718 then
--		timerSpearFlurryCD:Start(nil, args.sourceGUID)
	elseif spellId == 322486 then
		timerOvergrowthCD:Start(nil, args.sourceGUID)
	elseif spellId == 322557 then
		timerSoulSpiritCD:Start(nil, args.sourceGUID)
	elseif spellId == 324914 then
		timerNourishtheForestCD:Start(nil, args.sourceGUID)
	elseif spellId == 324776 then
		timerBramblethornCoatCD:Start(nil, args.sourceGUID)
	elseif spellId == 326046 then
		timerStimulateResistanceCD:Start(nil, args.sourceGUID)
	elseif spellId == 463248 then
		timerExpelCD:Start(nil, args.sourceGUID)
	elseif spellId == 463256 and args:GetSrcCreatureID() == 163058 then
		timerMistWardCD:Start(nil, args.sourceGUID)
	elseif spellId == 340160 then
		timerRadiantBreathCD:Start(nil, args.sourceGUID)
	elseif spellId == 340208 then
		timerShredArmorCD:Start(nil, args.sourceGUID)
	elseif spellId == 340189 then
		timerPoolofRadianceCD:Start(nil, args.sourceGUID)
	elseif spellId == 326021 then
		timerAcidGlobuleCD:Start(nil, args.sourceGUID)
	elseif spellId == 460092 then
		timerAcidNovaCD:Start(nil, args.sourceGUID)
	elseif spellId == 324987 then
		timerMistveilBiteCD:Start(nil, args.sourceGUID)
	elseif spellId == 340300 then
		timerTongueLashingCD:Start(nil, args.sourceGUID)
	elseif spellId == 463217 then
		timerAnimaSlashCD:Start(nil, args.sourceGUID)
	elseif spellId == 323043 then
		timerBloodLettingCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 324914 then
		timerNourishtheForestCD:Start(nil, args.destGUID)
	elseif args.extraSpellId == 324776 then
		timerBramblethornCoatCD:Start(nil, args.destGUID)
	elseif args.extraSpellId == 326046 then
		timerStimulateResistanceCD:Start(nil, args.destGUID)
	elseif args.extraSpellId == 460092 then
		timerAcidNovaCD:Start(nil, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 322557 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 5) then
		warnSoulSplit:Show(args.destName)
		warnSoulSplit:Play("helpdispel")
	elseif spellId == 325224 then
		if args:IsPlayer() then
			warnAnimaInjection:Show()
			warnAnimaInjection:Play("runout")
			yellAnimaInjection:Yell()
			yellAnimaInjectionFades:Countdown(spellId)
		end
	elseif spellId == 322486 then
		if args:IsPlayer() then
			warnOvergrowthMoveTo:Show(DBM_COMMON_L.TANK)
			warnOvergrowthMoveTo:Play("movemelee")
		else
			warnOvergrowth:Show(args.destName)
		end
	elseif spellId == 322557 and self:IsValidWarning(args.destGUID) and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
		warnNourishtheForestDispel:Show(args.destName)
		warnNourishtheForestDispel:Play("helpdispel")
	elseif spellId == 324776 and self:IsValidWarning(args.destGUID) and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
		warnBramblethornCoatDispel:Show(args.destName)
		warnBramblethornCoatDispel:Play("helpdispel")
	elseif spellId == 326046 and self:IsValidWarning(args.destGUID) and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
		warnStimulateResistanceDispel:Show(args.destName)
		warnStimulateResistanceDispel:Play("helpdispel")
	elseif spellId == 340288 and args:IsDestTypePlayer() then
		local amount = args.amount or 1
		if amount % 2 == 0 then
			warnTripleBite:Show(args.destName, args.amount or 1)
		end
	elseif spellId == 325021 then
		warnMistveilTear:Show(args.destName)
	elseif spellId == 323043 and args:IsDestTypePlayer() and self:CheckDispelFilter("bleed") then
		warnBloodlettingDispel:Show(args.destName)
		warnBloodlettingDispel:Play("helpdispel")
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 325224 then
		if args:IsPlayer() then
			yellAnimaInjectionFades:Cancel()
		end
	end
end

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 166304 then--Mistveil Stinger
		timerAnimaInjectionCD:Stop(args.destGUID)
	elseif cid == 166276 then--Mistveil Guardian
		--timerBuckingRampageCD:Stop(args.destGUID)
		timerAnimaSlashCD:Stop(args.destGUID)
	elseif cid == 173714 then--Mistveil Nightblossom
		timerPoisonousDischargeCD:Stop(args.destGUID)
	elseif cid == 164929 then--Tirnenn Villager
		timerBewilderingPollenCD:Stop(args.destGUID)
		timerOvergrowthCD:Stop(args.destGUID)
	elseif cid == 164926 then--Drust Boughbreaker
		timerBrambleBurstCD:Stop(args.destGUID)
	elseif cid == 163058 or cid == 171772 then--Mistveil Defender
--		timerSpearFlurryCD:Stop(args.destGUID)--Removed ability?
		timerExpelCD:Stop(args.destGUID)
		timerMistWardCD:Stop(args.destGUID)
	elseif cid == 164920 or cid == 172991 then--Drust Soulcleaver
		timerSoulSpiritCD:Stop(args.destGUID)
	elseif cid == 166299 then--Mistveil Tender
		timerNourishtheForestCD:Stop(args.destGUID)
	elseif cid == 166275 then--Mistveil Shaper
		timerBramblethornCoatCD:Stop(args.destGUID)
	elseif cid == 167111 then--Spinemaw Staghorn
		timerStimulateResistanceCD:Stop(args.destGUID)
		timerStimulateRegenerationCD:Stop(args.destGUID)
		timerAcidNovaCD:Stop(args.destGUID)
	elseif cid == 167113 then --Spinemaw Acidgullet
		timerVolatileAcidCD:Stop(args.destGUID)
	elseif cid == 164921 then--Drust Harvester
		timerHarvestEssenceCD:Stop(args.destGUID)
	elseif cid == 173655 then--Mistveil Matriarch
		timerRadiantBreathCD:Stop(args.destGUID)
		timerShredArmorCD:Stop(args.destGUID)
		timerPoolofRadianceCD:Stop(args.destGUID)
	elseif cid == 172312 then--Spinemaw Gorger
		timerAcidGlobuleCD:Stop(args.destGUID)
	elseif cid == 166301 then--Mistveil Stalker
		timerMistveilBiteCD:Stop(args.destGUID)
	elseif cid == 173720 then--Mistveil Gorgegullet
		timerTongueLashingCD:Stop(args.destGUID)
	elseif cid == 165111 then--Drust Spiteclaw
		timerBloodLettingCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 166304 then--Mistveil Stinger
		timerAnimaInjectionCD:Start(4-delay, guid)
	elseif cid == 166276 then--Mistveil Guardian
		--timerBuckingRampageCD:Start(1, guid)
		timerAnimaSlashCD:Start(6.4-delay, guid)
	elseif cid == 173714 then--Mistveil Nightblossom
		timerPoisonousDischargeCD:Start(13.1-delay, guid)--Small Sample, could be lower. 13.1-17 confirmed so far
	elseif cid == 164929 then--Tirnenn Villager
		timerBewilderingPollenCD:Start(7.6-delay, guid)
		timerOvergrowthCD:Start(12.5-delay, guid)
	elseif cid == 164926 then--Drust Boughbreaker
		timerBrambleBurstCD:Start(7.8-delay, guid)
	elseif cid == 163058 or cid == 171772 then--Mistveil Defender (171772 is the variant players don't engage with most likely)
		--timerSpearFlurryCD:Start(1, guid)--Removed ability?
		timerExpelCD:Start(4-delay, guid)
		timerMistWardCD:Start(11.1-delay, guid)--11-12
	elseif cid == 164920 or cid == 172991 then--Drust Soulcleaver
		timerSoulSpiritCD:Start(4.7-delay, guid)
	elseif cid == 166299 then--Mistveil Tender
		timerNourishtheForestCD:Start(10-delay, guid)--10-20, might not activate if ally doesn't need healing yet
	elseif cid == 166275 then--Mistveil Shaper
		timerBramblethornCoatCD:Start(7.6-delay, guid)
	elseif cid == 167111 then--Spinemaw Staghorn
		timerStimulateResistanceCD:Start(4.8-delay, guid)
		timerStimulateRegenerationCD:Start(13.9-delay, guid)--Initial cast might not be timer based but health based. Recasts have a CD though
		timerAcidNovaCD:Start(9.3-delay, guid)--9.3-14.2
	elseif cid == 167113 then --Spinemaw Acidgullet
		timerVolatileAcidCD:Start(8.5-delay, guid)
	elseif cid == 164921 then--Drust Harvester
		timerHarvestEssenceCD:Start(6.9-delay, guid)--6.9-20
	elseif cid == 173655 then--Mistveil Matriarch
		timerShredArmorCD:Start(6.9-delay, guid)--6.9-13
		timerRadiantBreathCD:Start(9-delay, guid)--9-16
		timerPoolofRadianceCD:Start(20-delay, guid)--20-27
	elseif cid == 172312 then--Spinemaw Gorger
		timerAcidGlobuleCD:Start(5.3-delay, guid)--5.3-9
	elseif cid == 166301 then--Mistveil Stalker
		timerMistveilBiteCD:Start(6-delay, guid)
	elseif cid == 173720 then--Mistveil Gorgegullet
		timerTongueLashingCD:Start(6-delay, guid)
	elseif cid == 165111 then--Drust Spiteclaw
		timerBloodLettingCD:Start(5-delay, guid)--Poor sample, enemy has problematic pull detection
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end
--]]

function mod:GOSSIP_SHOW()
	local gossipOptionID = self:GetGossipID()
	if gossipOptionID then
		if self.Options.AutoGossipBuff and (gossipOptionID == 52979 or gossipOptionID == 52980) then
			self:SelectGossip(gossipOptionID)
		end
	end
end
