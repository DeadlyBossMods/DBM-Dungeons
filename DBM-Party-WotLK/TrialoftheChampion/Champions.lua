local mod	= DBM:NewMod(634, "DBM-Party-WotLK", 13, 284)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(34657, 34701, 34702, 34703, 34705, 35569, 35570, 35571, 35572, 35617)
mod:SetEncounterID(2022)

mod:RegisterCombat("combat")
mod:SetWipeTime(60)--prevent wipe for no vehicle user
mod:SetDetectCombatInVehicle(false)

mod:RegisterKill("yell", L.YellCombatEnd)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 67528",
	"SPELL_CAST_SUCCESS 66045",
	"SPELL_AURA_APPLIED 66043 67534 67594"
)

--Regular Warnings
local warnHealingWave		= mod:Warning({type = "spell", spellId = 67528, color = 1, legacyOption = "announce67528spell"})
local warnPolymorph			= mod:Warning({type = "target", spellId = 66043, color = 1, noFilter = true, legacyOption = "announce66043target"})

--Special Warnings
local warnPoison		= mod:Warning({type = "move", spellId = 67594, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn67594move"})
local warnHaste			= mod:Warning({type = "dispel", spellId = 66045, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn66045dispel"})
local warnHex			= mod:Warning({type = "dispel", spellId = 67534, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn67534dispel"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 67528 then								-- Healing Wave
		warnHealingWave:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 66045 and not args:IsDestTypePlayer() then-- Haste
		warnHaste:Show(args.destName)
		warnHaste:Play("dispelboss")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 66043 then								-- Polymorph on <x>
		warnPolymorph:Show(args.destName)
	elseif args.spellId == 67534 and self:CheckDispelFilter("curse") then							-- Hex of Mending on <x>
		warnHex:Show(args.destName)
		warnHex:Play("helpdispel")
	elseif args.spellId == 67594 and args:IsPlayer() then		-- Standing in Poison Bottle.
		warnPoison:Show()
		warnPoison:Play("watchfeet")
	end
end

