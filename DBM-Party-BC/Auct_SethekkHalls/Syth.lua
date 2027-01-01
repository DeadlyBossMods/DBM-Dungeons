local mod = DBM:NewMod(541, "DBM-Party-BC", 9, 252)
local L = mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:SetCreatureID(18472)
mod:SetEncounterID(1903)
mod:SetZone(556)

if not mod:IsRetail() then
	mod:SetModelID(20599)
	mod:SetModelScale(0.9)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_SUMMON 33537 33538 33539 33540"
)

local warnSummon   = mod:Warning({type = "text", text = "warnSummon", color = 2})--(-5235)

function mod:SPELL_SUMMON(args)
	if args:IsSpellID(33537, 33538, 33539, 33540) and self:AntiSpam() then
		warnSummon:Show()
	end
end
