local mod	= DBM:NewMod(539, "DBM-Party-BC", 11, 251)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17862)
mod:SetEncounterID(1907)
mod:SetZone(560)

mod:RegisterCombat("combat")

if not mod:IsRetail() then
	mod:SetModelID(17387)
end

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 29427",
	"SPELL_AURA_APPLIED 13005",
	"SPELL_AURA_REMOVED 13005",
	"SPELL_PERIODIC_DAMAGE 38385",
	"SPELL_PERIODIC_MISSED 38385"
)

--Regular Warnings
local warnHammer                = mod:Warning({type = "target", spellId = 13005, color = 1, noFilter = true, legacyOption = "announce13005target"})

--Special Warnings
local warnHeal				= mod:Warning({type = "interrupt", spellId = 29427, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn29427interrupt"})
local warnConsecration		= mod:Warning({type = "move", spellId = 38385, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn38385move"})

local timerHammer               = mod:NewTargetTimer(6, 13005, nil, nil, nil, 3)

function mod:SPELL_CAST_START(args)
	if args.spellId == 29427 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHeal:Show(args.sourceName)
		warnHeal:Play("kickcast")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 13005 then
		warnHammer:Show(args.destName)
		timerHammer:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 13005 then
		timerHammer:Stop(args.destName)
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 38385 and destGUID == UnitGUID("player") and self:AntiSpam() then
		warnConsecration:Show()
		warnConsecration:Play("runaway")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
