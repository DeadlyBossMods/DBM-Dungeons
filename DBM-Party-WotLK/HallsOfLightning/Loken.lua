local mod	= DBM:NewMod(600, "DBM-Party-WotLK", 6, 275)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(28923)
mod:SetEncounterID(1986)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 52960 59835"
)

--Regular Warnings
local warningNova	= mod:Warning({type = "spell", spellId = 52960, color = 2, legacyOption = "announce52960spell"})

--Special Warnings
local warnNova	= mod:Warning({type = "run", spellId = 52960, color = 4, special = true, optionDefault = false, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn52960run"})

--local timerNovaCD	= mod:NewCDTimer(30, 52960, nil, nil, nil, 2)
local timerAchieve	= mod:NewAchievementTimer(120, 1867)

function mod:OnCombatStart(delay)
	if not self:IsDifficulty("normal5") then
		timerAchieve:Start(-delay)
	end
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(52960, 59835) then
		if (warnNova.option and self.Options[warnNova.option]) then
			warnNova:Show()
			warnNova:Play("justrun")
		else
			warningNova:Show()
		end
--		timerNovaCD:Start()
	end
end
