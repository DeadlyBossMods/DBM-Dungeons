local mod	= DBM:NewMod(99, "DBM-Party-Cataclysm", 6, 64)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,duos"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(46963)
mod:SetEncounterID(1073)
mod:SetZone(33, 2849)--SFK, Duos

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 93505 93697",
	"SPELL_AURA_APPLIED 93527 93689 93617",
	"SPELL_AURA_APPLIED_DOSE 93527 93689 93617"
)

--Regular Warnings
local warnFrostMix		= mod:Warning({type = "spell", spellId = 93505, color = 2, legacyOption = "announce93505spell"})
local warnIceShards		= mod:Warning({type = "spell", spellId = 93527, color = 2, legacyOption = "announce93527spell"})
local warnPoisonMix		= mod:Warning({type = "spell", spellId = 93697, color = 2, legacyOption = "announce93697spell"})

--Special Warnings
local warnGreenMix	= mod:Warning({type = "text", text = "specWarnCoagulant", color = 1, special = true, optionName = false, voiceVersion = 2, voice = "keepmove"})
local warnRedMix	= mod:Warning({type = "text", text = "specWarnRedMix", color = 1, special = true, optionName = false, voiceVersion = 2, voice = "stopmove"})
mod:AddBoolOption("RedLightGreenLight", true, "announce")

local timerIceShards	= mod:NewBuffActiveTimer(5, 93527)
local timerRedMix		= mod:NewBuffActiveTimer(10, 93689, nil, nil, nil, 6)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 93527 and not self:IsDuo() then--Inconsiquential in duos
		warnIceShards:Show()
		timerIceShards:Start()
	elseif args.spellId == 93689 and self:AntiSpam(4, 1) then--Red Light
		timerRedMix:Start()
		if self.Options.RedLightGreenLight then
			warnRedMix:Show()
			warnRedMix:Play("stopmove")
		end
	elseif args.spellId == 93617 and self:AntiSpam(10, 2) then--Green Light
		if self.Options.RedLightGreenLight then
			warnGreenMix:Show()
			warnGreenMix:Play("keepmove")
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_CAST_START(args)
	if args.spellId == 93505 and not self:IsDuo() then
		warnFrostMix:Show()
	elseif args.spellId == 93697 and not self:IsDuo() then
		warnPoisonMix:Show()
	end
end
