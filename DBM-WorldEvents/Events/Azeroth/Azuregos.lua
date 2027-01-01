local mod	= DBM:NewMod("Azuregos", "DBM-WorldEvents", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(121820)--121820 TW ID, 6109 classic ID
--mod:SetModelID(17887)

mod:RegisterCombat("combat_yell", L.Pull)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 243784 243789",
	"SPELL_CAST_SUCCESS 243835"
)

--TODO, maybe add yells for classic version, for timewalking version, it just doens't matter if marks don't run out
--Regular Warnings
local warningFrostBreath		= mod:Warning({type = "spell", spellId = 243789, color = 2, legacyOption = "announce243789spell"})

--Special Warnings
local warnArcaneVacuum		= mod:Warning({type = "spell", spellId = 243784, color = 2, special = true, voiceVersion = 5, voice = "teleyou", legacyOption = "SpecWarn243784spell"})
local warnReflection		= mod:Warning({type = "spell", spellId = 243835, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn243835spell"})--Change to CasterDps after next core release

local timerReflectionCD			= mod:NewCDTimer(15.7, 243835, nil, "SpellCaster", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)--15.7-30
local timerFrostBreathCD		= mod:NewCDTimer(5, 243789, nil, nil, nil, 3)--8.5-20.1
--local timerArcaneVacuumCD		= mod:NewCDTimer(19.8, 243784, nil, nil, nil, 2)

--mod:AddReadyCheckOption(48620, false)

function mod:OnCombatStart(delay, yellTriggered)
	if yellTriggered then
		timerFrostBreathCD:Start(5.8-delay)
		--timerArcaneVacuumCD:Start(5.7-delay)--5.7-12
		timerReflectionCD:Start(24.4-delay)--Recheck
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 243784  and self:AntiSpam(5, 1) then
		warnArcaneVacuum:Show()
		warnArcaneVacuum:Play("teleyou")
		--timerArcaneVacuumCD:Start()
	elseif args.spellId == 243789 and self:AntiSpam(3, 2) then
		warningFrostBreath:Show()
		--timerFrostBreathCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 243835 then
		warnReflection:Show()
		warnReflection:Play("stilldanger")
		--pull:176.7, 31.3, 23.1, 20.8, 30.6, 26.2, 25.5, 15.7, 33.1, 30.1
		timerReflectionCD:Start()
	end
end
