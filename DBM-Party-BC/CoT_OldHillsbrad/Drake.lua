local mod	= DBM:NewMod(538, "DBM-Party-BC", 11, 251)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17848)
mod:SetEncounterID(1905)
mod:SetZone(560)

if not mod:IsRetail() then
	mod:SetModelID(17386)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 31909 21910",
	"SPELL_AURA_APPLIED 33792 31911",
	"SPELL_AURA_REMOVED 33792"
)

--Regular Warnings
local warnShot				= mod:Warning({type = "target", spellId = 33792, color = 2, noFilter = true, legacyOption = "announce33792target"})
local warningMortalStrike	= mod:Warning({type = "target", spellId = 31911, color = 0, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce31911target"})

--Special Warnings
local warnWhirlwind		= mod:Warning({type = "run", spellId = 31909, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn31909run"})

local timerShot				= mod:NewTargetTimer(6, 33792, nil, nil, nil, 3)

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 31909 or args.spellId == 21910 then
		warnWhirlwind:Show()
		warnWhirlwind:Play("justrun")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 33792 then
		warnShot:Show(args.destName)
		timerShot:Start(args.destName)
	elseif args.spellId == 31911 then
		warningMortalStrike:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 33792 then
		timerShot:Stop(args.destName)
	end
end
