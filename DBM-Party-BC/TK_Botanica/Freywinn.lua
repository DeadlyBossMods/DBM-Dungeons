local mod = DBM:NewMod(559, "DBM-Party-BC", 14, 257)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:SetCreatureID(17975)
mod:SetEncounterID(1926)
mod:SetZone(553)

if not mod:IsRetail() then
	mod:SetModelID(19045)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 34557",
	"SPELL_AURA_APPLIED 34752"
)

local warnFreezingTouch	= mod:Warning({type = "dispel", spellId = 34752, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn34752dispel"})
local warnAdds			= mod:Warning({type = "adds", spellId = 34557, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn34557adds"})

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 34557 then --Summon Frayer Protector
		warnAdds:Show()
		warnAdds:Play("killmob")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 34752 then
		warnFreezingTouch:Show(args.destName)
		warnFreezingTouch:Play("dispelboss")
	end
end
