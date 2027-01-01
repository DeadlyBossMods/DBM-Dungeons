local mod	= DBM:NewMod(586, "DBM-Party-WotLK", 2, 272)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(28921)
mod:SetEncounterID(1972)
mod:DisableESCombatDetection()
mod:SetHotfixNoticeRev(20220119000000)
mod:SetMinSyncRevision(20220119000000)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 53030 59417 53400 59419"
)

local warningCloud	= mod:Warning({type = "spell", spellId = 53400, color = 2, legacyOption = "announce53400spell"})
local warningLeech	= mod:Warning({type = "spell", spellId = 53030, color = 0, legacyOption = "announce53030spell"})

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(53030, 59417) then
		warningLeech:Show()
	elseif args:IsSpellID(53400, 59419) then
		warningCloud:Show()
	end
end
