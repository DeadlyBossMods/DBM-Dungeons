local mod	= DBM:NewMod("Gyrokill", "DBM-Party-BC", 13)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(19218)
mod:SetEncounterID(1933)
mod:SetZone(554)

--if not mod:IsRetail() then
--	mod:SetModelID(19045)
--end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 39193 35322",
	"SPELL_AURA_REMOVED 39193 35322"
)

--Regular Warnings
local warnShadowpower       = mod:Warning({type = "target", spellId = 35322, color = 2, noFilter = true, legacyOption = "announce35322target"})

--Special Warnings
local warnShadowpowerDispel = mod:Warning({type = "dispel", spellId = 35322, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn35322dispel"})

local timerShadowpower      = mod:NewBuffActiveTimer(15, 35322, nil, "Tank|MagicDispeller", 2, 5, nil, DBM_COMMON_L.TANK_ICON)

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(39193, 35322) and not args:IsDestTypePlayer() then     --Shadow Power
		timerShadowpower:Start(args.destName)
		if warnShadowpowerDispel.option and self.Options[warnShadowpowerDispel.option] then
			warnShadowpowerDispel:Show(args.destName)
			warnShadowpowerDispel:Play("dispelboss")
		else
			warnShadowpower:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(39193, 35322) and not args:IsDestTypePlayer() then     --Shadow Power
		timerShadowpower:Stop(args.destName)
	end
end
