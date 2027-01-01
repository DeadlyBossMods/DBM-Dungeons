local mod	= DBM:NewMod(555, "DBM-Party-BC", 2, 256)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17381)
mod:SetEncounterID(1922)
mod:SetZone(542)

if not mod:IsRetail() then
	mod:SetModelID(18369)
	mod:SetModelOffset(-4, 0, -0.4)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 30923",
	"SPELL_AURA_REMOVED 30923"
)

local warnMindControl      = mod:Warning({type = "target", spellId = 30923, color = 3, noFilter = true, legacyOption = "announce30923target"})

local timerMindControl     = mod:NewTargetTimer(10, 30923, nil, nil, nil, 3)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 30923 then
		warnMindControl:Show(args.destName)
		timerMindControl:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 30923 then
		timerMindControl:Stop(args.destName)
	end
end
