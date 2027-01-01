local mod	= DBM:NewMod(1512, "DBM-Party-Legion", 8, 727)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(96754)
mod:SetEncounterID(1823)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 194327",
--	"SPELL_AURA_REMOVED 194327",
	"SPELL_CAST_START 194231 194266 194216",
	"SPELL_CAST_SUCCESS 194325"
)

--Regular Warnings
local warnFragment				= mod:Warning({type = "target", spellId = 194327, color = 2, legacyOption = "announce194327target"})

--Special Warnings
local warnFragmentSwitch			= mod:Warning({type = "switch", spellId = 194327, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "mobkill", legacyOption = "SpecWarn194327switch"})
local warnServitor			= mod:Warning({type = "switch", spellId = 194231, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "bigmob", legacyOption = "SpecWarn194231switch"})
local warnVoidSnap			= mod:Warning({type = "interrupt", spellId = 194266, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn194266interrupt"})
local warnScythe			= mod:Warning({type = "dodge", spellId = 194216, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn194216dodge"})

local timerFragmentCD			= mod:NewCDTimer(30, 194327, nil, nil, nil, 3)
local timerServitorCD			= mod:NewCDTimer(23, 194231, nil, nil, nil, 1)--23-30

function mod:OnCombatStart(delay)
	timerServitorCD:Start(7-delay)
	timerFragmentCD:Start(19-delay)
end

function mod:OnCombatEnd()

end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 194327 then
		warnFragment:Show(args.destName)
		warnFragmentSwitch:Show()
		warnFragmentSwitch:Play("mobkill")
	end
end

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 194327 then

	end
end
--]]

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 194231 then
		warnServitor:Show()
		warnServitor:Play("bigmob")
		timerServitorCD:Start()
	elseif spellId == 194266 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnVoidSnap:Show(args.sourceName)
		warnVoidSnap:Play("kickcast")
	elseif spellId == 194216 then
		warnScythe:Show()
		warnScythe:Play("shockwave")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 194325 then
		timerFragmentCD:Start()
	end
end
