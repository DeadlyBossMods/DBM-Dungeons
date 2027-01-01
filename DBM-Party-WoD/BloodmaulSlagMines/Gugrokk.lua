local mod	= DBM:NewMod(889, "DBM-Party-WoD", 2, 385)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74790)
mod:SetEncounterID(1654)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 150677 150784 150755",
	"SPELL_AURA_APPLIED 150678",
	"SPELL_PERIODIC_DAMAGE 150784",
	"SPELL_ABSORBED 150784"
)

--TODO, Add heroic ability "Flame Buffet"? Seems to just stack up over time and not really need warnings.
--Regular Warnings
local warnMoltenCore			= mod:Warning({type = "target", spellId = 150678, color = 1, legacyOption = "announce150678target"})

--Special Warnings
local warnMoltenBlast		= mod:Warning({type = "interrupt", spellId = 150677, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 3, voiceVersion = 2, voice = "helpkick", legacyOption = "SpecWarn150677interrupt3"})
local warnUnstableSlag		= mod:Warning({type = "switch", spellId = 150755, color = 1, special = true, optionDefault = "Dps", optionVersion = 2, voiceVersion = 2, voice = "mobkill", legacyOption = "SpecWarn150755switch2"})
local warnMagmaEruptionCast	= mod:Warning({type = "spell", spellId = 150784, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn150784spell"})
local warnMagmaEruption		= mod:Warning({type = "move", spellId = 150784, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn150784move"})
local warnMoltenCoreDispel		= mod:Warning({type = "dispel", spellId = 150678, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn150678dispel"})

local timerMagmaEruptionCD		= mod:NewCDTimer(20, 150784)
local timerUnstableSlagCD		= mod:NewCDTimer(20, 150755, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON, nil, 1, 4)

function mod:OnCombatStart(delay)
--	timerMagmaEruptionCD:Start(8-delay)--Poor sample size
	timerUnstableSlagCD:Start(-delay)--Also poor sample size but more likely to be correct.
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 150677 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnMoltenBlast:Show(args.sourceName)
		if self:IsTank() then
			warnMoltenBlast:Play("kickcast")
		else
			warnMoltenBlast:Play("helpkick")
		end
	elseif spellId == 150784 then
		warnMagmaEruptionCast:Show()
		warnMagmaEruptionCast:Play("watchstep")
		timerMagmaEruptionCD:Start()
	elseif spellId == 150755 then
		warnUnstableSlag:Show()
		timerUnstableSlagCD:Start()
		warnUnstableSlag:Play("mobkill")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 150678 and not args:IsDestTypePlayer() then
		if (warnMoltenCoreDispel.option and self.Options[warnMoltenCoreDispel.option]) then
			warnMoltenCoreDispel:Show(args.destName)
			warnMoltenCoreDispel:Play("dispelboss")
		else
			warnMoltenCore:Show(args.destName)
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 150784 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnMagmaEruption:Show()
		warnMagmaEruption:Play("watchfeet")
	end
end
mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE
