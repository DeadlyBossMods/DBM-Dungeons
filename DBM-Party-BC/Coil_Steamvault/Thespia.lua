local mod	= DBM:NewMod(573, "DBM-Party-BC", 6, 261)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,duos"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17797)
mod:SetEncounterID(1942)
mod:SetModelScale(0.95)
mod:SetModelID(11268)--Custom ID for a reason on retail?
mod:SetZone(545, 2849)--Steamvault, Duos

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 25033",
	"SPELL_AURA_APPLIED 31718 31481",
	"SPELL_AURA_REMOVED 31718 31481"
)

local warningCloud		= mod:Warning({type = "spell", spellId = 25033, color = 1, legacyOption = "announce25033spell"})
local warningWinds		= mod:Warning({type = "target", spellId = 31718, color = 1, noFilter = true, legacyOption = "announce31718target"})
local warningBurst		= mod:Warning({type = "target", spellId = 31481, color = 2, noFilter = true, legacyOption = "announce31481target"})

local timerWinds		= mod:NewTargetTimer(6, 31718, nil, nil, nil, 3)
local timerBurst		= mod:NewTargetTimer(10, 31481, nil, nil, nil, 3)

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 25033 then
		warningCloud:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 31718 then
		warningWinds:Show(args.destName)
		timerWinds:Start(args.destName)
	elseif args.spellId == 31481 then
		warningBurst:Show(args.destName)
		timerBurst:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 31718 then
		timerWinds:Stop(args.destName)
	elseif args.spellId == 31481 then
		timerBurst:Stop(args.destName)
	end
end
