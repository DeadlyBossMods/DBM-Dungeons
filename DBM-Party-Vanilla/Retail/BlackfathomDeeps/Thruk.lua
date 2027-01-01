local mod	= DBM:NewMod(1145, "DBM-Party-Vanilla", 1, 227)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74505)
mod:SetEncounterID(1675)
mod:SetZone(48)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 149913"
)

local warnFillet			= mod:Warning({type = "run", spellId = 149955, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn149955run"})

local timerFilletCD				= mod:NewAITimer(180, 149955, nil, nil, nil, 2)

function mod:OnCombatStart(delay)
	timerFilletCD:Start(1-delay)
end


function mod:SPELL_CAST_START(args)
	if args.spellId == 149913 then
		if not DBM:UnitDebuff("player", 149910) then
			warnFillet:Show()
			warnFillet:Play("justrun")
		end
		timerFilletCD:Start()
	end
end

--[[
function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 32346 then
		warningSoul:Show(args.destName)
	end
end--]]
