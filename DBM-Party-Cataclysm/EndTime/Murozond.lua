local mod	= DBM:NewMod(289, "DBM-Party-Cataclysm", 12, 184)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(54432)
mod:SetEncounterID(1271)
mod:SetZone(938)

mod:RegisterCombat("combat")
mod:RegisterKill("yell", L.Kill)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 101591",
	"SPELL_CAST_START 102381 102569"
)

--Review timers
local warnBlast			= mod:Warning({type = "spell", spellId = 102381, color = 2, legacyOption = "announce102381spell"})
local warnBreath		= mod:Warning({type = "spell", spellId = 102569, color = 3, legacyOption = "announce102569spell"})
local warnRewind		= mod:Warning({type = "spell", spellId = 101591, color = 2, legacyOption = "announce101591spell"})

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 101591 and self:AntiSpam() then
		warnRewind:Show()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 102381 then
		warnBlast:Show()
	elseif args.spellId == 102569 then
		warnBreath:Show()
	end
end
