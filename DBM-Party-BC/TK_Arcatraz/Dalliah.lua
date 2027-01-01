local mod = DBM:NewMod(549, "DBM-Party-BC", 15, 254)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:SetCreatureID(20885)
mod:SetEncounterID(1913)
mod:SetZone(552)

if not mod:IsRetail() then
	mod:SetModelID(19888)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 39013 36144 36175 36142",
	"SPELL_AURA_APPLIED 39009 36173",
	"SPELL_AURA_REMOVED 39009 36173"
)

--LOG THIS, needs whirlwind CD timer
--Regular Warnings
local warnGift			= mod:Warning({type = "target", spellId = 39009, color = 2, noFilter = true, legacyOption = "announce39009target"})

--Special Warnings
local warnWhirlwind	= mod:Warning({type = "run", spellId = 36175, color = 4, special = true, optionDefault = "Melee", voiceVersion = 6, voice = "whirlwind", legacyOption = "SpecWarn36175run"})
local warnHeal		= mod:Warning({type = "interrupt", spellId = 39013, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn39013interrupt2"})

local timerGift			= mod:NewTargetTimer(10, 39009, nil, nil, 3, 5, nil, DBM_COMMON_L.HEALER_ICON)

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(39013, 36144) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHeal:Show(args.sourceName)
		warnHeal:Play("kickcast")
	elseif args:IsSpellID(36175, 36142) then
		warnWhirlwind:Show()
		warnWhirlwind:Play("whirlwind")--Probably get this sound file renamed to "whirlwind" in 7.0
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(39009, 36173) then
		warnGift:Show(args.destName)
		timerGift:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(39009, 36173) then
		timerGift:Stop(args.destName)
	end
end
