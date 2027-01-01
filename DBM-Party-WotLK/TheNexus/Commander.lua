local mod = DBM:NewMod("Commander", "DBM-Party-WotLK", 8)
local L = mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
--mod:SetEncounterID(519)--FIXME in 7.1

if UnitFactionGroup("player") == "Alliance" then
	mod:SetCreatureID(26798)
	mod:SetModelID(24352)
else
	mod:SetCreatureID(26796)
	mod:SetModelID(24366)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 19134",
	"SPELL_CAST_START 38619 38618"
)

--Regular Warnings
local warningFear		= mod:Warning({type = "spell", spellId = 19134, color = 2, legacyOption = "announce19134spell"})
local warningWhirlwind	= mod:Warning({type = "spell", spellId = 38619, color = 2, legacyOption = "announce38619spell"})

--Special Warnings
local warnWW		= mod:Warning({type = "run", spellId = 38619, color = 4, special = true, optionDefault = "MeleeDps", voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn38619run"})

local timerFearCD		= mod:NewCDTimer(20, 19134, nil, nil, nil, 2)--Correct?
local timerWhirlwindCD	= mod:NewCDTimer(15, 38619, nil, nil, nil, 2)--Correct?

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 19134 then
		warningFear:Show()
		timerFearCD:Start()
	end
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(38619, 38618) then
		if (warnWW.option and self.Options[warnWW.option]) then
			warnWW:Show()
			warnWW:Play("runaway")
		else
			warningWhirlwind:Show()
		end
		timerWhirlwindCD:Start()
	end
end
