local mod	= DBM:NewMod(90, "DBM-Party-Cataclysm", 2, 63)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(47296, 47297)
mod:SetEncounterID(1065, 2977, 2982)
mod:SetZone(36, 1688)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 88352",
	"SPELL_CAST_SUCCESS 59304"
)

--Regular Warnings
local warnChestBomb			= mod:Warning({type = "target", spellId = 88352, color = 3, noFilter = true, legacyOption = "announce88352target"})
local warnSpiritStrike		= mod:Warning({type = "spell", spellId = 59304, color = 2, legacyOption = "announce59304spell"})

--Special Warnings
local warnChestBombMoveAway		= mod:Warning({type = "moveaway", spellId = 88352, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn88352moveaway"})

local timerChestBomb		= mod:NewTargetTimer(10, 88352, nil, nil, nil, 3)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 88352 then
		timerChestBomb:Start(args.destName)
		if args:IsPlayer() then
			warnChestBombMoveAway:Show()
			warnChestBombMoveAway:Play("runout")
		else
			warnChestBomb:Show(args.destName)
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 59304 then
		warnSpiritStrike:Show()
	end
end
