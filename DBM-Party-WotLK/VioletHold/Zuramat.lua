local mod	= DBM:NewMod(631, "DBM-Party-WotLK", 12, 283)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(29314)
mod:SetEncounterID(2663)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED"
)

--Regular Warnings
local warningVoidShift			= mod:Warning({type = "target", spellId = 59743, color = 1, noFilter = true, legacyOption = "announce59743target"})
local warningShroudofDarkness	= mod:Warning({type = "target", spellId = 59745, color = 2, noFilter = true, legacyOption = "announce59745target"})

--Special Warnings
local warnVoidShifted		= mod:Warning({type = "you", spellId = 54343, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn54343you"})
local warnShroud			= mod:Warning({type = "dispel", spellId = 59745, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn59745dispel"})

local timerVoidShifted			= mod:NewTargetTimer(15, 54343, nil, nil, nil, 5)

--mod:GroupSpells(59743, 54343)

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(59743, 54361) then			-- Void Shift            59743 (HC)  54361 (nonHC)
		warningVoidShift:Show(args.destName)
	elseif args.spellId == 54343 then
		if args:IsPlayer() then
			warnVoidShifted:Show()
			warnVoidShifted:Play("targetyou")
		end
		timerVoidShifted:Start(args.destName)
	elseif args:IsSpellID(59745, 54524) then		-- Shroud of Darkness    59745 (HC)   54524 (nonHC)
		if (warnShroud.option and self.Options[warnShroud.option]) then
			warnShroud:Show(args.destName)
			warnShroud:Play("dispelboss")
		else
			warningShroudofDarkness:Show(args.destName)
		end
	end
end
