local mod	= DBM:NewMod(106, "DBM-Party-Cataclysm", 1, 66)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39679)
mod:SetEncounterID(1038)
mod:SetZone(645)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 75823 75697",
	"SPELL_AURA_APPLIED_DOSE 75697",
	"SPELL_AURA_REMOVED 75608",
	"SPELL_CAST_START 75823 82362"
)

--Regular Warnings
local warnDarkCommand		= mod:Warning({type = "target", spellId = 75823, color = 3, noFilter = true, legacyOption = "announce75823target"})
local warnAdd				= mod:Warning({type = "text", text = "WarnAdd", color = 3})

--Special Warnings
local warnShadowStrike	= mod:Warning({type = "interrupt", spellId = 82362, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn82362interrupt"})
local warnDarkCommandInterrupt	= mod:Warning({type = "interrupt", spellId = 75823, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn75823interrupt"})
local warnEvolution		= mod:Warning({type = "stackyou", spellId = 75697, color = 1, special = true, optionDefault = true, stacks = 80, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn75697stack"})

local timerDarkCommand		= mod:NewTargetTimer(4, 75823, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
local timerDarkCommandCD	= mod:NewCDTimer(23, 75823, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerEvolution		= mod:NewBuffFadesTimer(15, 75697, nil, nil, nil, 5)

function mod:OnCombatStart(delay)
	timerDarkCommandCD:Start(22-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 75823 then
		warnDarkCommand:Show(args.destName)
		timerDarkCommand:Start(args.destName)
	elseif args.spellId == 75697 and args:IsPlayer() then
		timerEvolution:Start()
		if (args.amount or 1) >= 80 and self:AntiSpam(5) then
			warnEvolution:Show(args.amount)
			warnEvolution:Play("stackhigh")
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 75608 then
		warnAdd:Show()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 75823 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDarkCommandInterrupt:Show(args.sourceName)
			warnDarkCommandInterrupt:Play("kickcast")
		end
		timerDarkCommandCD:Start()
	elseif args.spellId == 82362 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnShadowStrike:Show(args.sourceName)
			warnShadowStrike:Play("kickcast")
		end
	end
end
