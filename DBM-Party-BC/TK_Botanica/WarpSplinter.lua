local mod = DBM:NewMod(562, "DBM-Party-BC", 14, 257)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17977)
mod:SetEncounterID(1929)
mod:SetZone(553)

if not mod:IsRetail() then
	mod:SetModelID(19438)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 34716",
	"SPELL_SUMMON 34727"
)

local warnTreants    = mod:Warning({type = "spell", spellId = 34727, color = 2, legacyOption = "announce34727spell"})
local warnStomp      = mod:Warning({type = "spell", spellId = 34716, color = 3, legacyOption = "announce34716spell"})

local timerTreants   = mod:NewNextTimer(45, 34727, nil, nil, nil, 1)
local timerStomp     = mod:NewBuffActiveTimer(5, 34716, nil, nil, nil, 3)

function mod:OnCombatStart(delay)
    timerTreants:Start(15-delay)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 34716 then
		warnStomp:Show()
		timerStomp:Start()
	end
end

function mod:SPELL_SUMMON(args)
	if args.spellId == 34727 then
		warnTreants:Show()
		timerTreants:Start()
	end
end
