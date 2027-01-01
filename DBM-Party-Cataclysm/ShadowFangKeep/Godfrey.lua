local mod	= DBM:NewMod(100, "DBM-Party-Cataclysm", 6, 64)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(46964)
mod:SetEncounterID(1072)
mod:SetZone(33)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 93675 93707 93629",
	"SPELL_AURA_APPLIED_DOSE 93675",
	"SPELL_CAST_START 93520"
)

--Regular Warnings
local warnMortalWound			= mod:Warning({type = "stack", spellId = 93675, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce93675stack"})
local warnGhouls				= mod:Warning({type = "spell", spellId = 93707, color = 3, legacyOption = "announce93707spell"})
local warnPistolBarrage			= mod:Warning({type = "spell", spellId = 93520, color = 3, legacyOption = "announce93520spell"})

--Special Warnings
local warnMortalWoundStack		= mod:Warning({type = "stackyou", spellId = 93675, color = 1, special = true, stacks = 5, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn93675stack"})
local warnCursedBullets		= mod:Warning({type = "dispel", spellId = 93629, color = 1, special = true, optionDefault = "RemoveCurse", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn93629dispel2"})

local timerGhouls				= mod:NewNextTimer(30, 93707, nil, nil, nil, 1)
local timerPistolBarrage		= mod:NewBuffActiveTimer(6, 93520, nil, nil, nil, 3)
local timerPistolBarrageNext	= mod:NewNextTimer(30, 93520, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 93675 then
		warnMortalWound:Show(args.destName, args.amount or 1)
		if args:IsPlayer() and (args.amount or 1) >= 5 then
			warnMortalWoundStack:Show(args.amount)
			warnMortalWoundStack:Play("stackhigh")
		end
	elseif args.spellId == 93707 then
		warnGhouls:Show()
		timerGhouls:Start()
	elseif args.spellId == 93629 and self:CheckDispelFilter("curse") then
		warnCursedBullets:Show(args.destName)
		warnCursedBullets:Play("helpdispel")
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_CAST_START(args)
	if args.spellId == 93520 then
		warnPistolBarrage:Show()
		timerPistolBarrage:Start()
		timerPistolBarrageNext:Start()
	end
end
