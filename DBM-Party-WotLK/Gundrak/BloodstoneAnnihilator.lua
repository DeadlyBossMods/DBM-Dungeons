local mod	= DBM:NewMod(593, "DBM-Party-WotLK", 5, 274)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(29307)
mod:SetEncounterID(1983)
--
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 54850 54878",
	"SPELL_PERIODIC_DAMAGE 59451"
)

--Regular Warnings
local warningStone			= mod:Warning({type = "spell", spellId = 54878, color = 2, legacyOption = "announce54878spell"})
local warningElemental		= mod:Warning({type = "spell", spellId = 54850, color = 2, legacyOption = "announce54850spell"})

--Special Warnings
local warnPurpleShit	= mod:Warning({type = "gtfo", spellId = 59451, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn59451gtfo"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 54850 then
		warningElemental:Show()
	elseif args.spellId == 54878 then
		warningStone:Show()
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 59451 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) and not self:IsTrivial() then
		warnPurpleShit:Show(spellName)
		warnPurpleShit:Play("watchfeet")
	end
end
