local mod	= DBM:NewMod(89, "DBM-Party-Cataclysm", 2, 63)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,duos"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(47162)
mod:SetEncounterID(1064, 2976, 2981)
mod:SetZone(36, 1688, 2849)--OG Deadmines, Cata Deadmines, Duos

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 87859 87861 88009",
	"SPELL_CAST_SUCCESS 59304"
)

local warnFistsFlame		= mod:Warning({type = "spell", spellId = 87859, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce87859spell"})
local warnFistsFrost		= mod:Warning({type = "spell", spellId = 87861, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce87861spell"})
local warnArcanePower		= mod:Warning({type = "spell", spellId = 88009, color = 2, legacyOption = "announce88009spell"})
local warnSpiritStrike		= mod:Warning({type = "spell", spellId = 59304, color = 2, legacyOption = "announce59304spell"})

local timerFistsFlame		= mod:NewBuffActiveTimer(10, 87859, nil, "Tank|Healer", nil, 5)
local timerFistsFrost		= mod:NewBuffActiveTimer(10, 87861, nil, "Tank|Healer", nil, 5)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 87859 and args.destName == args.sourceName then
		warnFistsFlame:Show()
		timerFistsFlame:Start()
	elseif args.spellId == 87861 and args.destName == args.sourceName then
		warnFistsFrost:Show()
		timerFistsFrost:Start()
	elseif args.spellId == 88009 then
		warnArcanePower:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 59304 then
		warnSpiritStrike:Show()
	end
end
