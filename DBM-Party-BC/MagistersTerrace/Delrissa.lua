local mod = DBM:NewMod(532, "DBM-Party-BC", 16, 249)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(24560)--24560 is main boss.
mod:SetEncounterID(1895)
mod:SetZone(585)

if not mod:IsRetail() then
	mod:SetModelID(22596)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 17843 44256 46181",
	"SPELL_CAST_SUCCESS 27621 44178 46195",
	"SPELL_AURA_APPLIED 13323 44141 44175 44291 46193 44174 46192"
)

--TODO, maybe more anti spam or tweaks and some timers?
--TODO, GTFO for blizzard?
--Regular Warnings
local warnWindFury		= mod:Warning({type = "spell", spellId = 27621, color = 1, optionDefault = false, legacyOption = "announce27621spell"})
local warnBlizzard		= mod:Warning({type = "spell", spellId = 46195, color = 1, legacyOption = "announce46195spell"})
local warnRenew         = mod:Warning({type = "target", spellId = 46192, color = 2, optionDefault = false, optionVersion = 2, legacyOption = "announce46192target2"})
local warnSoC           = mod:Warning({type = "target", spellId = 44141, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce44141target2"})
local warnPolymorph     = mod:Warning({type = "target", spellId = 13323, color = 3, legacyOption = "announce13323target"})

--Special Warnings
local warnFlashHeal	= mod:Warning({type = "interrupt", spellId = 17843, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 3, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn17843interrupt3"})
local warnLHW		= mod:Warning({type = "interrupt", spellId = 46181, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 3, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn46181interrupt3"})
local warnPWS		= mod:Warning({type = "dispel", spellId = 44175, color = 1, special = true, optionDefault = "MagicDispeller", optionVersion = 2, voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn44175dispel2"})

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 17843 and self:CheckInterruptFilter(args.sourceGUID, false, true) then		-- Delrissa's Flash Heal
		warnFlashHeal:Show(args.sourceName)
		warnFlashHeal:Play("kickcast")
	elseif args:IsSpellID(44256, 46181) and self:CheckInterruptFilter(args.sourceGUID, false, true) then					-- Apoko's LHW
		warnLHW:Show(args.sourceName)
		warnLHW:Play("kickcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 27621 and self:IsInCombat() then                                -- Apoko's Windfury Totem
		warnWindFury:Show()
	elseif args:IsSpellID(44178, 46195) then                                           -- Yazzai's Blizzard
		warnBlizzard:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 13323 then                                -- Yazzai's Polymorph
		warnPolymorph:Show(args.destName)
	elseif spellId == 44141 then                                                  -- Ellrys SoC
		warnSoC:Show(args.destName)
	elseif args:IsSpellID(44175, 44291, 46193) and not args:IsDestTypePlayer() then    -- Delrissa's PWShield
		warnPWS:Show(args.destName)
		warnPWS:Play("dispelboss")
	elseif args:IsSpellID(44174, 46192) and not args:IsDestTypePlayer() then           -- Delrissa's Renew
		warnRenew:Show(args.destName)
	end
end
