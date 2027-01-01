local mod	= DBM:NewMod(624, "DBM-Party-WotLK", 9, 282)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(27655)
mod:SetEncounterID(2014)

mod:RegisterCombat("yell", L.CombatStart)--Why using yell instead of "Combat". I do not remember.

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 51121 59376",
	"SPELL_CAST_START 51110 59377"
)

--Regular Warnings
local warningTimeBomb		= mod:Warning({type = "target", spellId = 51121, color = 3, noFilter = true, legacyOption = "announce51121target"})

--Special Warnings
local warnExplosion		= mod:Warning({type = "moveto", spellId = 51110, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn51110moveto"})

local timerTimeBomb			= mod:NewTargetTimer(6, 51121, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
local timerExplosion		= mod:NewCastTimer(8, 51110, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(51110, 59377) then
		warnExplosion:Show(DBM_COMMON_L.BREAK_LOS)
		warnExplosion:Play("findshelter")
		timerExplosion:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(51121, 59376) then
		warningTimeBomb:Show(args.destName)
		timerTimeBomb:Start(args.destName)
	end
end
