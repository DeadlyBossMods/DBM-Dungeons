local mod	= DBM:NewMod(529, "DBM-Party-BC", 1, 248)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17537, 17307)
mod:SetEncounterID(1892)
mod:SetBossHPInfoToHighest()
mod:SetZone(543)

if not mod:IsRetail() then
	mod:SetModelID(18407)
	mod:SetModelOffset(-0.2, 0, -0.3)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 30689",
	"SPELL_AURA_REMOVED 30689"
)

--Regular Warnings
local warnMark      = mod:Warning({type = "target", spellId = 30689, color = 2, noFilter = true, legacyOption = "announce30689target"})

--Special Warnings
local warnMarkYou  = mod:Warning({type = "you", spellId = 30689, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn30689you"})
local yellMark		= mod:NewYell(30689)

local timerMark     = mod:NewTargetTimer(6, 30689, nil, nil, nil, 3)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 30689 then
		timerMark:Start(args.destName)
		if args:IsPlayer() then
            warnMarkYou:Show()
            warnMarkYou:Play("targetyou")
            yellMark:Yell()
        else
			warnMark:Show(args.destName)
        end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 30689 then
		timerMark:Stop(args.destName)
	end
end
