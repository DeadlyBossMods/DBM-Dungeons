local mod	= DBM:NewMod(1144, "DBM-Party-Vanilla", 1, 227)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74988)
mod:SetEncounterID(1670)
mod:SetZone(48)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 149955"
)

local warnDevouringBlackness			= mod:Warning({type = "interrupt", spellId = 149955, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn149955interrupt"})

local timerDevouringBlacknessCD			= mod:NewAITimer(180, 149955, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

function mod:OnCombatStart(delay)
	timerDevouringBlacknessCD:Start(1-delay)
end

function mod:SPELL_CAST_START(args)
	timerDevouringBlacknessCD:Start()
	if args.spellId == 149955 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDevouringBlackness:Show(args.sourceName)
		warnDevouringBlackness:Play("kickcast")
	end
end

--[[
function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 32346 then
		warningSoul:Show(args.destName)
	end
end--]]
