if DBM:GetTOC() < 110005 then return end
local mod	= DBM:NewMod(2633, "DBM-Party-Vanilla", 10, 236)--236 Main Gate, 1292 Service Entrance
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(11143)--Double check
mod:SetEncounterID(1885)
mod:SetModelID(10669)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
	--	"SPELL_CAST_START"
	)

	--Regular Warnings
	--local warningSoul	= mod:Warning({type = "target", spellId = 32346, color = 1, legacyOption = "announce32346target"})

	--Special Warnings
	--local warnMaddeningCall			= mod:Warning({type = "interrupt", spellId = 86620, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn86620interrupt"})

	--local timerMaddeningCallCD			= mod:NewAITimer(180, 86620, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	--[[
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

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 32346 then
			warningSoul:Show(args.destName)
		end
	end--]]
end
