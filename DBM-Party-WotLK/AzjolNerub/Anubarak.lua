local mod	= DBM:NewMod(587, "DBM-Party-WotLK", 2, 272)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(29120)
mod:SetEncounterID(1973)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 53472 59433"
)

local warningPound		= mod:Warning({type = "spell", spellId = 53472, color = 2, legacyOption = "announce53472spell"})

local timerAchieve		= mod:NewAchievementTimer(240, 1860)

function mod:OnCombatStart(delay)
	if not self:IsDifficulty("normal5") then
		timerAchieve:Start(-delay)
	end
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(53472, 59433) then
		warningPound:Show()
	end
end
