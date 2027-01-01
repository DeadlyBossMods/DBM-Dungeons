local mod = DBM:NewMod(543, "DBM-Party-BC", 9, 252)
local L = mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:SetCreatureID(18473)
mod:SetEncounterID(1902)
mod:SetZone(556)

if not mod:IsRetail() then
	mod:SetModelID(18636)
	mod:SetModelScale(0.85)
end
mod:SetModelSound(10557, 10557)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 38197 40425",
	"SPELL_AURA_APPLIED 38245 43309"
)

--Regular Warnings
local warnSheep					= mod:Warning({type = "target", spellId = 38245, color = 2, legacyOption = "announce38245target"})

--Special Warnings
local warnArcaneExplosion	= mod:Warning({type = "spell", spellId = 38197, color = 3, special = true, optionVersion = 2, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn38197spell2"})

local timerArcaneExplosion		= mod:NewCastTimer(5, 38197, nil, nil, nil, 2)

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(38197, 40425) then
		warnArcaneExplosion:Show()
		warnArcaneExplosion:Play("findshelter")
		timerArcaneExplosion:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(38245, 43309) then
		warnSheep:Show(args.destName)
	end
end
