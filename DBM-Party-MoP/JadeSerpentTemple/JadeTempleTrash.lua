if DBM:IsRestricted() then return end
if not DBM:IsRetail() then return end
local mod	= DBM:NewMod("JadeTempleTrash", "DBM-Party-MoP", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 398300 395859 397899 397881 397889 396001 395872 396073 396018 397931 114646 397914 397878",
	"SPELL_AURA_APPLIED 396020 396018",
--	"SPELL_AURA_APPLIED_DOSE",
--	"SPELL_AURA_REMOVED",
	"UNIT_DIED",
	"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED"
)
--[[
(ability.id = 395872 or ability.id = 395859 or ability.id = 397914 or ability.id = 397889 or ability.id = 398300) and type = "begincast"
--]]
--TODO, add https://www.wowhead.com/spell=110125/shattered-resolve when i better understand if ground stuff is on applied or removed
--Regular Warnings
local warnSurgingDeluge						= mod:Warning({type = "spell", spellId = 397881, color = 1, legacyOption = "announce397881spell"})
local warnTidalburst						= mod:Warning({type = "cast", spellId = 397889, color = 2, legacyOption = "announce397889cast"})
local warnHauntingScream					= mod:Warning({type = "cast", spellId = 395859, color = 3, legacyOption = "announce395859cast"})
local warnSleepySililoquy					= mod:Warning({type = "cast", spellId = 395872, color = 2, legacyOption = "announce395872cast"})
local warnCatNap							= mod:Warning({type = "cast", spellId = 396073, color = 2, legacyOption = "announce396073cast"})
local warnFitofRage							= mod:Warning({type = "cast", spellId = 396018, color = 2, legacyOption = "announce396018cast"})
local warnDefilingMists						= mod:Warning({type = "cast", spellId = 397914, color = 2, legacyOption = "announce397914cast"})
local warnHauntingGaze						= mod:Warning({type = "cast", spellId = 114646, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce114646cast"})
local warnDarkClaw							= mod:Warning({type = "cast", spellId = 397931, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce397931cast"})
local warnGoldenBarrier						= mod:Warning({type = "target", spellId = 396020, color = 1, noFilter = true, legacyOption = "announce396020target"})

--Special Warnings
local warnTaintedRipple					= mod:Warning({type = "moveto", spellId = 397878, color = 2, special = true, voiceVersion = 13, voice = "breaklos", legacyOption = "SpecWarn397878moveto"})
local warnFlamesofDoubt					= mod:Warning({type = "dodge", spellId = 398300, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn398300dodge"})
local warnLegSweep						= mod:Warning({type = "dodge", spellId = 397899, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn397899dodge"})
local warnTerritorialDisplay			= mod:Warning({type = "dodge", spellId = 396001, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn396001dodge"})
local warnShatterResolve				= mod:Warning({type = "dodge", spellId = 110125, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn110125dodge"})
--local yellConcentrateAnima					= mod:NewYell(339525)
--local yellConcentrateAnimaFades				= mod:NewShortFadesYell(339525)
local warnFitOfRage						= mod:Warning({type = "dispel", spellId = 396018, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn396018dispel"})
local warnHauntingScreamInterrupt				= mod:Warning({type = "interrupt", spellId = 395859, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn395859interrupt"})
local warnSleepySililoquyInterrupt				= mod:Warning({type = "interrupt", spellId = 395872, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn395872interrupt"})
local warnDefilingMistsInterrupt					= mod:Warning({type = "interrupt", spellId = 397914, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn397914interrupt"})
local warnTidalburstInterrupt					= mod:Warning({type = "interrupt", spellId = 397889, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn397889interrupt"})

local timerTaintedRippleCD					= mod:NewCDNPTimer(14.5, 397878, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerTidalburstCD						= mod:NewCDNPTimer(16.6, 397889, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerDarkClawCD						= mod:NewCDNPTimer(9.7, 397931, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--9.7-14.5
local timerHauntingScreamCD					= mod:NewCDNPTimer(18.2, 395859, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerSleepySililoquyCD				= mod:NewCDNPTimer(10.9, 395872, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--10.9-12
local timerFlamesofDoubtCD					= mod:NewCDNPTimer(15.3, 398300, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerDefilingMistsCD					= mod:NewCDNPTimer(10.9, 397914, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 398300 then
		timerFlamesofDoubtCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnFlamesofDoubt:Show()
			warnFlamesofDoubt:Play("shockwave")
		end
	elseif spellId == 397899 and self:AntiSpam(3, 2) then
		warnLegSweep:Show()
		warnLegSweep:Play("watchstep")
	elseif spellId == 396001 and self:AntiSpam(3, 2) then
		warnTerritorialDisplay:Show()
		warnTerritorialDisplay:Play("watchstep")
	elseif spellId == 395859 then
		timerHauntingScreamCD:Start(nil, args.sourceGUID)
		if (warnHauntingScreamInterrupt.option and self.Options[warnHauntingScreamInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHauntingScreamInterrupt:Show(args.sourceName)
			warnHauntingScreamInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnHauntingScream:Show()
		end
	elseif spellId == 395872 then
		timerSleepySililoquyCD:Start(nil, args.sourceGUID)
		if (warnSleepySililoquyInterrupt.option and self.Options[warnSleepySililoquyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSleepySililoquyInterrupt:Show(args.sourceName)
			warnSleepySililoquyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnSleepySililoquy:Show()
		end
	elseif spellId == 397881 and self:AntiSpam(3, 6) then--Basically de-emphasized dodge warnings but using diff antispam so they don't squelch emphasized dodge warnings
		warnSurgingDeluge:Show()
	elseif spellId == 397889 then
		timerTidalburstCD:Start(nil, args.sourceGUID)
		if (warnTidalburstInterrupt.option and self.Options[warnTidalburstInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTidalburstInterrupt:Show(args.sourceName)
			warnTidalburstInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnTidalburst:Show()
		end
	elseif spellId == 397914 then
		timerDefilingMistsCD:Start(nil, args.sourceGUID)
		if (warnDefilingMistsInterrupt.option and self.Options[warnDefilingMistsInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDefilingMistsInterrupt:Show(args.sourceName)
			warnDefilingMistsInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnDefilingMists:Show()
		end
	elseif spellId == 396073 and self:AntiSpam(3, 5) then
		warnCatNap:Show()
	elseif spellId == 396018 and self:AntiSpam(3, 5) then
		warnFitofRage:Show()
	elseif spellId == 397931 then
		timerDarkClawCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnDarkClaw:Show()
		end
	elseif spellId == 114646 and self:AntiSpam(3, 5) then
		warnHauntingGaze:Show()
	elseif spellId == 397878 then
		timerTaintedRippleCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnTaintedRipple:Show(DBM_COMMON_L.BREAK_LOS)
			warnTaintedRipple:Play("breaklos")
		end
	end
end


function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 396020 then
		warnGoldenBarrier:Show(args.destName)
	elseif spellId == 396018 and self:AntiSpam(3, 3) then
		warnFitOfRage:Show(args.destName)
		warnFitOfRage:Play("enrage")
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

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 200126 then--Fallen Waterspeaker
		timerTidalburstCD:Stop(args.destGUID)
	elseif cid == 59555 then--Haunting Sha
		timerHauntingScreamCD:Stop(args.destGUID)
	elseif cid == 59546 then--The Talking Fish
		timerSleepySililoquyCD:Stop(args.destGUID)
	elseif cid == 200387 then--Shambling Infester
		timerFlamesofDoubtCD:Stop(args.destGUID)
	elseif cid == 200137 then--Depraved mistweaver
		timerDefilingMistsCD:Stop(args.destGUID)
	elseif cid == 57109 or cid == 65362 then--Minion of Doubt
		timerDarkClawCD:Stop(args.destGUID)
	elseif cid == 59873 then--Corrupted Living Water
		timerTaintedRippleCD:Stop(args.destGUID)
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId, _, spellId)
	if spellId == 397928 and self:AntiSpam(3, 2) then
		warnShatterResolve:Show()
		warnShatterResolve:Play("watchstep")
	end
end
