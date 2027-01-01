if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("SotSTrash", "DBM-Party-BfA", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(1864)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 268030 267973 268391 268239 268309 276268 267977 268050 268027 274437 268184 276292 268211 268273 268322 268317 268375 276767",
	"SPELL_AURA_APPLIED 268375 268322 268214 276297 276767 274631",
	"SPELL_AURA_REMOVED 276297"
)

--TODO, Colossal Slam-268348? START
--TODO, Tempest-274437-npc:139800 target scan (START)?
--Find slicing hurricane
local warnCarvedFlesh				= mod:Warning({type = "target", spellId = 268214, color = 1, legacyOption = "announce268214target"})

--local yellArrowBarrage				= mod:NewYell(200343)
local warnRisingTides			= mod:Warning({type = "spell", spellId = 268027, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn268027spell"})
local warnShipbreakerStorm		= mod:Warning({type = "spell", spellId = 268239, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn268239spell"})--Can be interrupted by stuns, but not interrupts
local warnWashAway				= mod:Warning({type = "dodge", spellId = 267973, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn267973dodge"})
local warnDeepSmash				= mod:Warning({type = "dodge", spellId = 268273, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn268273dodge"})
local warnWhirlingSlam			= mod:Warning({type = "dodge", spellId = 276292, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn276292dodge"})
local warnMentalAssault			= mod:Warning({type = "dodge", spellId = 268391, color = 1, special = true, optionDefault = "Tank", optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn268391dodge2"})
local warnHeavingBlow			= mod:Warning({type = "dodge", spellId = 276268, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn276268dodge"})
local warnBlessingofIrontides	= mod:Warning({type = "run", spellId = 274631, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn274631run"})
local warnMinorSwiftness		= mod:Warning({type = "move", spellId = 268184, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn268184move"})
local warnMinorReinforcement	= mod:Warning({type = "move", spellId = 268211, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn268211move"})
local warnAnchorofBinding		= mod:Warning({type = "interrupt", spellId = 268050, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268050interrupt"})--Off by default, should only be interrupted if group has enough for this and mending and purging swiftness
local warnMendingRapids			= mod:Warning({type = "interrupt", spellId = 268030, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268030interrupt"})
local warnUnendingDarkness		= mod:Warning({type = "interrupt", spellId = 268309, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268309interrupt"})
local warnTidalSurge			= mod:Warning({type = "interrupt", spellId = 267977, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn267977interrupt"})
local warnTempest				= mod:Warning({type = "interrupt", spellId = 274437, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn274437interrupt"})
local warnRipMind				= mod:Warning({type = "interrupt", spellId = 268317, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268317interrupt"})--Let tank handle this interrupt
local warnTouchofDrownedKick	= mod:Warning({type = "interrupt", spellId = 268322, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268322interrupt"})--Let everyone else get this one (or healers can dispel it, "kickcast")
local warnDetectThoughtsKick	= mod:Warning({type = "interrupt", spellId = 268375, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268375interrupt"})
local warnConsumingVoidKick		= mod:Warning({type = "interrupt", spellId = 276767, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn276767interrupt"})
local warnDetectThoughts		= mod:Warning({type = "dispel", spellId = 268375, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn268375dispel"})
local warnConsumingVoid			= mod:Warning({type = "dispel", spellId = 276767, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn276767dispel"})
local warnTouchofDrowned		= mod:Warning({type = "dispel", spellId = 268322, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn268322dispel2"})
local warnConsumingVoidStop		= mod:Warning({type = "reflect", spellId = 276767, color = 1, special = true, optionDefault = "CasterDps", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn276767reflect"})
local warnCarveFlesh			= mod:Warning({type = "moveto", spellId = 268214, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn268214moveto"})
local warnVoidSeed				= mod:Warning({type = "moveaway", spellId = 276297, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn276297moveaway"})
local yellVoidSeed					= mod:NewShortFadesYell(276297)

local MinorReinforcement = DBM:GetSpellName(268211)

--1: Dodge Shit on ground, 2: Shockwaves, 4: AoEs, 5: Run Away, 6: Role

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 268030 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnMendingRapids:Show(args.sourceName)
		warnMendingRapids:Play("kickcast")
	elseif spellId == 268309 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnUnendingDarkness:Show(args.sourceName)
		warnUnendingDarkness:Play("kickcast")
	elseif spellId == 267973 and self:AntiSpam(5, 1) then
		warnWashAway:Show()
		warnWashAway:Play("watchstep")
	elseif spellId == 268391 and self:AntiSpam(3, 2) then
		warnMentalAssault:Show()
		warnMentalAssault:Play("shockwave")
	elseif spellId == 268239 and self:AntiSpam(5, 4) then
		warnShipbreakerStorm:Show()
		warnShipbreakerStorm:Play("aesoon")
	elseif spellId == 276268 and self:AntiSpam(3, 2) then
		warnHeavingBlow:Show()
		warnHeavingBlow:Play("shockwave")
	elseif spellId == 267977 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTidalSurge:Show(args.sourceName)
		warnTidalSurge:Play("kickcast")
	elseif spellId == 268050 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnAnchorofBinding:Show(args.sourceName)
		warnAnchorofBinding:Play("kickcast")
	elseif spellId == 268027 and self:AntiSpam(4, 4) then
		warnRisingTides:Show()
		warnRisingTides:Play("aesoon")
	elseif spellId == 274437 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTempest:Show(args.sourceName)
		warnTempest:Play("kickcast")
	elseif spellId == 268184 and self:AntiSpam(4, 6) then
		warnMinorSwiftness:Show()
		warnMinorSwiftness:Play("moveboss")
	elseif spellId == 276292 and self:AntiSpam(5, 5) then
		warnWhirlingSlam:Show()
		warnWhirlingSlam:Play("justrun")
	elseif spellId == 268211 and self:AntiSpam(4, 6) then
		warnMinorReinforcement:Show()
		warnMinorReinforcement:Play("moveboss")
	elseif spellId == 268273 and self:AntiSpam(4, 1) then
		warnDeepSmash:Show()
		warnDeepSmash:Play("watchstep")
	elseif spellId == 268322 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTouchofDrownedKick:Show(args.sourceName)
		warnTouchofDrownedKick:Play("kickcast")
	elseif spellId == 268317 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRipMind:Show(args.sourceName)
		warnRipMind:Play("kickcast")
	elseif spellId == 268375 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDetectThoughtsKick:Show(args.sourceName)
		warnDetectThoughtsKick:Play("kickcast")
	elseif spellId == 276767 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnConsumingVoidKick:Show(args.sourceName)
		warnConsumingVoidKick:Play("kickcast")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 268375 and self:AntiSpam(2, 6) then
		warnDetectThoughts:Show(args.destName)
		warnDetectThoughts:Play("helpdispel")
	elseif spellId == 276767 and self:AntiSpam(2, 6) then
		if (warnConsumingVoid.option and self.Options[warnConsumingVoid.option]) then
			warnConsumingVoid:Show(args.destName)
			warnConsumingVoid:Play("helpdispel")
		else
			warnConsumingVoidStop:Show(args.destName)
			warnConsumingVoidStop:Play("stopattack")
		end
	elseif spellId == 268322 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(2, 3) then
		warnTouchofDrowned:Show(args.destName)
		warnTouchofDrowned:Play("helpdispel")
	elseif spellId == 268214 then
		if args:IsPlayer() then
			warnCarveFlesh:Show(MinorReinforcement)
			warnCarveFlesh:Play("targetyou")
		else
			warnCarvedFlesh:Show(args.destName)
		end
	elseif spellId == 276297 then
		if args:IsPlayer() then
			warnVoidSeed:Schedule(8)
			warnVoidSeed:ScheduleVoice(8, "runout")
			yellVoidSeed:Countdown(12)
		end
	elseif spellId == 274631 and self:AntiSpam(4, 5) then
		warnBlessingofIrontides:Show()
		warnBlessingofIrontides:Play("justrun")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 276297 then
		if args:IsPlayer() then
			warnVoidSeed:Cancel()
			warnVoidSeed:CancelVoice()
			yellVoidSeed:Cancel()
		end
	end
end
