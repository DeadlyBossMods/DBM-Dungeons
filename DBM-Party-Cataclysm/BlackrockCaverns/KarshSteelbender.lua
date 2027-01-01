local mod	= DBM:NewMod(107, "DBM-Party-Cataclysm", 1, 66)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39698)
mod:SetEncounterID(1039)
mod:SetZone(645)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 75842 75846",
	"SPELL_AURA_APPLIED_DOSE 75846"
)

--Regular Warnings
local warnObsidianArmor		= mod:Warning({type = "spell", spellId = 75842, color = 1, legacyOption = "announce75842spell"})
local warnSuperheated		= mod:Warning({type = "count", spellId = 75846, color = 2, legacyOption = "announce75846count"})

--Special Warnings
local warnSuperheatedStack	= mod:Warning({type = "stackyou", spellId = 75846, color = 1, special = true, optionDefault = "Tank", stacks = 5, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn75846stack"})

local timerSuperheated		= mod:NewTimer(17, "TimerSuperheated", 75846, nil, nil, 5)

function mod:OnCombatStart(delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 75842 then
		warnObsidianArmor:Show()
	elseif args.spellId == 75846 then
		timerSuperheated:Cancel()--Cancel any previous timer before starting new one. No args means it'll cancel any timer with name "timerSuperheated"
		timerSuperheated:Start(17, args.amount or 1)
		if self:AntiSpam(3) then
			warnSuperheated:Show(args.amount or 1)
			if args.amount and args.amount >= 5 then
				warnSuperheatedStack:Show(args.amount)
				warnSuperheatedStack:Play("stackhigh")
			end
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
