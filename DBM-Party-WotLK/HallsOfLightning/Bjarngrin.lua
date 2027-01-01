local mod	= DBM:NewMod(597, "DBM-Party-WotLK", 6, 275)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(28586)
mod:SetEncounterID(1987)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 52027 52028"
)

--Regular Warnings
local warningWhirlwind		= mod:Warning({type = "spell", spellId = 52027, color = 2, legacyOption = "announce52027spell"})

--Special Warnings
local warnWhirlwind		= mod:Warning({type = "run", spellId = 52027, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn52027run"})

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(52027, 52028) then
		if warnWhirlwind.option and self.Options[warnWhirlwind.option] then
			warnWhirlwind:Show()
			warnWhirlwind:Play("runout")
		else
			warningWhirlwind:Show()
		end
	end
end
