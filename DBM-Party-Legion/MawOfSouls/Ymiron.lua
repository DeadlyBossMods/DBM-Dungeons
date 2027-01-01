local mod	= DBM:NewMod(1502, "DBM-Party-Legion", 8, 727)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(96756)
mod:SetEncounterID(1822)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 193211 193364 193977 193460 193566"
)

--Regular Warnings
local warnBane						= mod:Warning({type = "spell", spellId = 193460, color = 2, legacyOption = "announce193460spell"})

--Special Warnings
local warnDarkSlash				= mod:Warning({type = "defensive", spellId = 193211, color = 3, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn193211defensive"})
local warnScreams				= mod:Warning({type = "run", spellId = 193364, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn193364run"})
local warnWinds					= mod:Warning({type = "spell", spellId = 193977, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn193977spell"})
local specAriseFallen				= mod:Warning({type = "switch", spellId = 193566, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobkill", legacyOption = "SpecWarn193566switch"})

local timerDarkSlashCD				= mod:NewCDTimer(14.6, 193211, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerScreamsCD				= mod:NewCDTimer(23, 193364, nil, "Melee", nil, 2)
local timerWindsCD					= mod:NewCDTimer(24, 193977, nil, nil, nil, 2)
local timerBaneCD					= mod:NewCDTimer(49.5, 193460, nil, nil, nil, 2)
local timerAriseFallenCD			= mod:NewCDTimer(18, 193566, nil, nil, nil, 1, nil, DBM_COMMON_L.HEROIC_ICON)

function mod:OnCombatStart(delay)
	timerDarkSlashCD:Start(3.5-delay)
	timerScreamsCD:Start(5.9-delay)
	timerWindsCD:Start(15-delay)
	timerBaneCD:Start(21-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 193211 then
		if self:IsTanking("player", "boss1", nil, true) then
			warnDarkSlash:Show()
			warnDarkSlash:Play("defensive")
		end
		timerDarkSlashCD:Start()
	elseif spellId == 193364 then
		warnScreams:Show()
		warnScreams:Play("runout")
		timerScreamsCD:Start()
	elseif spellId == 193977 then
		warnWinds:Show()
		warnWinds:Play("carefly")
		timerWindsCD:Start()
	elseif spellId == 193460 then
		warnBane:Show()
		timerBaneCD:Start()
		if not self:IsNormal() then
			timerAriseFallenCD:Start()
		end
	elseif spellId == 193566 then
		specAriseFallen:Show()
		specAriseFallen:Play("mobkill")
	end
end
