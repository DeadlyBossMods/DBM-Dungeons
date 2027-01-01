local mod	= DBM:NewMod(464, "DBM-Party-Vanilla", 11, 238)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(46254)
mod:SetEncounterID(1144)
mod:SetZone(34)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 86620"
)

--Regular Warnings
--local warningSoul	= mod:Warning({type = "target", spellId = 32346, color = 1, legacyOption = "announce32346target"})

--Special Warnings
local warnMaddeningCall			= mod:Warning({type = "interrupt", spellId = 86620, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn86620interrupt"})

local timerMaddeningCallCD			= mod:NewAITimer(180, 86620, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

function mod:OnCombatStart(delay)
	timerMaddeningCallCD:Start(1-delay)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 86620 then
		timerMaddeningCallCD:Start()
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMaddeningCall:Show(args.sourceName)
			warnMaddeningCall:Play("kickcast")
		end
	end
end

--[[
function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 32346 then
		warningSoul:Show(args.destName)
	end
end--]]
