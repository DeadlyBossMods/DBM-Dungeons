local mod	= DBM:NewMod(95, "DBM-Party-Cataclysm", 2, 63)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(49541)
mod:SetEncounterID(1081)
mod:SetZone(36, 1688)

mod:RegisterCombat("combat")

mod:RegisterEvents(
	"SPELL_CAST_SUCCESS 92100"
)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 92614 92622"
)

--Regular Warnings
local warnDeflection	= mod:Warning({type = "spell", spellId = 92614, color = 2, legacyOption = "announce92614spell"})
local warnDeadlyBlades	= mod:Warning({type = "spell", spellId = 92622, color = 2, legacyOption = "announce92622spell"})

--Special Warnings
local warnDeflectionReflect	= mod:Warning({type = "reflect", spellId = 92614, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn92614reflect"})

local timerDeflection	= mod:NewBuffActiveTimer(10, 92614, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerDeadlyBlades	= mod:NewBuffActiveTimer(5, 92622, nil, nil, nil, 3)

local timerGauntlet		= mod:NewAchievementTimer(300, 5371, "achievementGauntlet")

function mod:OnCombatStart(delay)
	timerGauntlet:Cancel()
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 92614 then
		timerDeflection:Start()
		if (warnDeflectionReflect.option and self.Options[warnDeflectionReflect.option]) then
			warnDeflectionReflect:Show(args.destName)
			warnDeflectionReflect:Play("stopattack")
		else
			warnDeflection:Show()
		end
	elseif args.spellId == 92622 then
		warnDeadlyBlades:Show()
		timerDeadlyBlades:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 92100 then
		timerGauntlet:Start()
	end
end
