local mod	= DBM:NewMod(635, "DBM-Party-WotLK", 13, 284)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(35119)
--mod:SetEncounterID(2023)--DO NOT ENABLE. Confessor and Eadric are both flagged as same encounterid ("Argent Champion")
--
mod:RegisterCombat("combat")
mod:RegisterKill("yell", L.YellCombatEnd)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 66935 66867",
	"SPELL_AURA_APPLIED 66940 66889 66905"
)


--Regular Warnings
local warnHammerofRighteous		= mod:Warning({type = "spell", spellId = 66867, color = 2, legacyOption = "announce66867spell"})
local warnVengeance             = mod:Warning({type = "target", spellId = 66889, color = 2, noFilter = true, legacyOption = "announce66889target"})

--Special Warnings
local warnRadiance			= mod:Warning({type = "lookaway", spellId = 66935, color = 2, special = true, voiceVersion = 2, voice = "turnaway", legacyOption = "SpecWarn66935lookaway"})
local warnHammerofJustice	= mod:Warning({type = "dispel", spellId = 66940, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn66940dispel2"})
local warnHammerofRighteousYou	= mod:Warning({type = "you", spellId = 66905, color = 1, special = true, voiceVersion = 8, voice = "useitem", legacyOption = "SpecWarn66905you"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 66935 then
		warnRadiance:Show(args.sourceName)
		warnRadiance:Play("turnaway")
	elseif args.spellId == 66867 then
		warnHammerofRighteous:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 66940 and self:CheckDispelFilter("magic") then
		warnHammerofJustice:Show(args.destName)
		warnHammerofJustice:Play("helpdispel")
	elseif args.spellId == 66889 then
		warnVengeance:Show(args.destName)
	elseif args.spellId == 66905 and args:IsPlayer() then
		warnHammerofRighteousYou:Show()
		warnHammerofRighteousYou:Play("useitem")
	end
end
