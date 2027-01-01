local mod	= DBM:NewMod(1686, "DBM-Party-Legion", 9, 777)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(101950)
mod:SetEncounterID(1846)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
--	"SPELL_AURA_APPLIED 201146",
	"SPELL_CAST_START 201920 201153 201148"
)

--TODO: review timers for hysteria and Doom later, right now they are all over place and unreliable
--NOTE: Even more data, i'm confident everything he does is based on health, no timers.
--Regular Warnings
local warnShadowCrash				= mod:Warning({type = "spell", spellId = 201920, color = 2, legacyOption = "announce201920spell"})

--Special Warnings
local warnDoom					= mod:Warning({type = "defensive", spellId = 201148, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn201148defensive"})
--local warnHysteria				= mod:Warning({type = "dispel", spellId = 201146, color = 1, special = true, optionDefault = "Healer", voiceVersion = 2, legacyOption = "SpecWarn201146dispel"})
local warnEternalDarkness		= mod:Warning({type = "switch", spellId = 201153, color = 3, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobkill", legacyOption = "SpecWarn201153switch"})

--local timerShadowCrashCD			= mod:NewCDTimer(8.7, 201920, nil, nil, nil, 3)--8-23 second variation, no thank you.
--local timerEternalDarknessCD		= mod:NewCDTimer(37.5, 201153, nil, nil, nil, 1)

function mod:OnCombatStart(delay)
--	timerEternalDarknessCD:Start(14-delay)--Maybe not a timer?
end

--[[
function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 201146 then
		warnHysteria:Show(args.destName)
		warnHysteria:Play("dispelnow")
	end
end
--]]

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 201920 then
		warnShadowCrash:Show()
--		timerShadowCrashCD:Start()
	elseif spellId == 201153 then
		warnEternalDarkness:Show()
		warnEternalDarkness:Play("mobkill")
--		timerEternalDarknessCD:Start()
	elseif spellId == 201148 then
		if self:IsTanking("player", "boss1", nil, true) then
			warnDoom:Show()
			warnDoom:Play("defensive")
		end
	end
end
