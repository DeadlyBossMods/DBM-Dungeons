local mod	= DBM:NewMod(579, "DBM-Party-BC", 5, 262)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17882)
mod:SetEncounterID(1948)
mod:SetZone(546)

if not mod:IsRetail() then
	mod:SetModelID(18194)
	mod:SetModelOffset(-0.4, 1.5, -0.3)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 31704 31715"
)

--Regular Warnings
local warnStaticCharge		= mod:Warning({type = "target", spellId = 31715, color = 2, legacyOption = "announce31715target"})
local warnLevitate			= mod:Warning({type = "target", spellId = 31704, color = 1, optionDefault = "RemoveMagic|Healer", noFilter = true, legacyOption = "announce31704target"})

--Special Warnings
local warnStaticChargeMoveAway	= mod:Warning({type = "moveaway", spellId = 31715, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn31715moveaway"})

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 31704 then
		warnLevitate:Show(args.destName)
	elseif args.spellId == 31715 then
		if args:IsPlayer() then
			warnStaticChargeMoveAway:Show()
			warnStaticChargeMoveAway:Play("runout")
		else
			warnStaticCharge:Show(args.destName)
		end
	end
end
