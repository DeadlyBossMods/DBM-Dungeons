local mod	= DBM:NewMod(127, "DBM-Party-Cataclysm", 4, 70)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39587)
mod:SetEncounterID(1077)
mod:SetZone(644)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED",
	"SPELL_CAST_START",
	"UNIT_HEALTH"
)

--Regular Warnings
local warnAstralRain	= mod:Warning({type = "spell", spellId = 74134, color = 2, legacyOption = "announce74134spell"})
local warnVeilSky		= mod:Warning({type = "spell", spellId = 74133, color = 2, legacyOption = "announce74133spell"})
local warnSplitSoon		= mod:Warning({type = "text", text = "WarnSplitSoon", color = 2})

--Special Warnings
local warnSupernova	= mod:Warning({type = "lookaway", spellId = 74136, color = 1, special = true, voiceVersion = 2, voice = "turnaway", legacyOption = "SpecWarn74136lookaway"})

local timerAstralRain	= mod:NewBuffActiveTimer(8, 74134, nil, nil, nil, 2)
local timerSupernova	= mod:NewCastTimer(3, 74136, nil, nil, nil, 2)

local warnedSplit

function mod:OnCombatStart(delay)
	warnedSplit = false
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 74134 then--74365?
		warnAstralRain:Show()
		timerAstralRain:Start()
	elseif args.spellId == 74133 then
		warnVeilSky:Show()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 74136 then
		warnSupernova:Show(args.sourceName)
		warnSupernova:Play("turnaway")
		timerSupernova:Start()
	end
end

function mod:UNIT_HEALTH(uId)
	if UnitName(uId) == L.name then
		local h = UnitHealth(uId) / UnitHealthMax(uId) * 100
		if (h > 80) or (h > 45 and h < 60) then
			warnedSplit = false
		elseif (h < 75 and h > 72 or h < 41 and h > 38) and not warnedSplit then
			warnedSplit = true
			warnSplitSoon:Show()
		end
	end
end
