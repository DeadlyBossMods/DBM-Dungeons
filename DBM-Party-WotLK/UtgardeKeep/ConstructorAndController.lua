local mod	= DBM:NewMod(639, "DBM-Party-WotLK", 10, 285)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(24200, 24201)
mod:SetEncounterID(2024)
mod:SetModelID(26349)

mod:RegisterCombat("combat")
--mod:RegisterKill("kill")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 43650",
	"SPELL_SUMMON 52611"
)

local warningEnfeeble	= mod:Warning({type = "target", spellId = 43650, color = 1, noFilter = true, legacyOption = "announce43650target"})
local warningSummon		= mod:Warning({type = "spell", spellId = 52611, color = 2, legacyOption = "announce52611spell"})

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 43650 then
		warningEnfeeble:Show(args.destName)
	end
end

function mod:SPELL_SUMMON(args)
	if args.spellId == 52611 and self:AntiSpam() then
		warningSummon:Show()
	end
end
