local mod	= DBM:NewMod(620, "DBM-Party-WotLK", 8, 281)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(26794)
mod:SetEncounterID(2012)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 47958 57082 57083 48017 57086",
	"SPELL_AURA_APPLIED 47981",
	"SPELL_AURA_REMOVED 47981",
	"SPELL_SUMMON 61564"
)

--Regular Warnings
local warningFrenzy			= mod:Warning({type = "spell", spellId = 48017, color = 2, optionDefault = "Tank|Healer", optionVersion = 2, legacyOption = "announce48017spell2"})
local warningAdd			= mod:Warning({type = "spell", spellId = 61564, color = 1, legacyOption = "announce61564spell"})

--Special Warnings
local warnReflection	= mod:Warning({type = "reflect", spellId = 47981, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn47981reflect"})
local warnSpikes		= mod:Warning({type = "dodge", spellId = 47958, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn47958dodge"})

local timerReflection		= mod:NewBuffActiveTimer(15, 47981, nil, "SpellCaster", 2, 5, nil, DBM_COMMON_L.DEADLY_ICON)
local timerReflectionCD		= mod:NewCDTimer(30, 47981, nil, "SpellCaster", 2, 5, nil, DBM_COMMON_L.DEADLY_ICON)
local timerSpikesCD			= mod:NewCDTimer(12.1, 47958, nil, nil, nil, 3)--Health based or CD?

function mod:OnCombatStart(delay)
	timerSpikesCD:Start(10-delay)
	timerReflectionCD:Start(20-delay)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(47958, 57082, 57083) then
		warnSpikes:Show()
		warnSpikes:Play("watchstep")
		timerSpikesCD:Start()
	elseif args:IsSpellID(48017, 57086) then
		warningFrenzy:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 47981 then
		warnReflection:Show(args.sourceName)
		warnReflection:Play("stopattack")
		timerReflection:Start()
		timerReflectionCD:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 47981 then
		timerReflection:Cancel()
	end
end

function mod:SPELL_SUMMON(args)
	if args.spellId == 61564 then
		warningAdd:Show()
	end
end
